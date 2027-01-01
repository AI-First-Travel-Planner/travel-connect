// RD-63 dải gợi ý, hàng nút dưới các ngày, thanh trên giữ ảnh bìa (journal 2026-12-29-rd-63-dai-goi-y).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/design_system/tokens/app_overlay.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/domain/community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/schedule/schedule_sheet.dart';
import 'package:travel_connect/core/shared/stay_choices/domain/stay_choices.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/assistant/state/assistant_chat_controller.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';
import 'package:travel_connect/features/itinerary/domain/place_suggestions.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_plan_days.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/state/itinerary_optimize_controller.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';
import 'package:travel_connect/features/tour/presentation/tour_detail_screen.dart';
import 'package:travel_connect/features/tour/presentation/tour_list_screen.dart';
import 'package:travel_connect/features/tour/state/tour_controllers.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_tour_repository.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripId = '01900000-0000-7000-8000-0000000b0001';

ActivityPlace _place(
  String name, {
  ActivityKind type = ActivityKind.attraction,
  MapLatLng? position,
  PlaceOrigin origin = PlaceOrigin.catalog,
  double? rating,
  int? ratingCount,
  String? address,
}) => ActivityPlace(
  id: 'p-$name',
  origin: origin,
  type: type,
  name: name,
  destinationId: 'dn',
  openingHours: const OpeningHours(status: DataStatus.unknown),
  price: const PlacePrice(status: DataStatus.unknown),
  position: position,
  rating: rating,
  ratingCount: ratingCount,
  address: address,
);

ItineraryActivity _act(ActivityPlace place, DateTime date, int hour) => ItineraryActivity(
  id: 'a-${place.name}',
  version: 1,
  position: 1,
  kind: place.type,
  date: date,
  startTime: hour * 60,
  endTime: hour * 60 + 60,
  durationMinutes: 60,
  place: place,
  isPinned: false,
  warnings: const [],
);

final _d1 = DateTime(2026, 12, 1);
final _d2 = DateTime(2026, 12, 2);

/// Ngày 1: Chùa Linh Ứng rồi Cầu Rồng (có toạ độ), Nhà cô Ba tự nhập ở cuối. Ngày 2 trống.
Itinerary _itinerary({List<StayChoice> dining = const []}) => Itinerary(
  tripId: _tripId,
  version: 1,
  days: [
    ItineraryDay(
      date: _d1,
      dayIndex: 1,
      destinationId: 'dn',
      activities: [
        _act(_place('Chùa Linh Ứng', position: const MapLatLng(16.1, 108.27)), _d1, 8),
        _act(_place('Cầu Rồng', position: const MapLatLng(16.06, 108.22)), _d1, 10),
        _act(
          _place('Nhà cô Ba', position: const MapLatLng(16.05, 108.21), origin: PlaceOrigin.userManual),
          _d1,
          15,
        ),
      ],
      legs: const [],
      diningOptions: dining,
    ),
    ItineraryDay(date: _d2, dayIndex: 2, destinationId: 'dn', activities: const [], legs: const []),
  ],
);

/// La Cà chưa có tin nào: các ca ở đây chỉ kiểm đường mở RD-28 (TASK-208).
class _EmptyAssistant implements AssistantRepository {
  @override
  Future<Result<AssistantHistory>> fetchHistory(String tripId, {String? before}) async => const Ok(AssistantHistory());
  @override
  Future<Result<AssistantReply>> fetchReply(String messageId) => throw UnimplementedError();
  @override
  Future<Result<AssistantSendReceipt>> send({
    String? conversationId,
    String? tripId,
    required String text,
    required String idempotencyKey,
  }) => throw UnimplementedError();
}

class _Repo implements ItineraryRepository, ItinerarySaveRepository, PlaceSearchRepository {
  _Repo([this.itinerary, this.saveFailure]);
  final Itinerary? itinerary;
  final Failure? saveFailure;
  final saved = <ItinerarySaveDraft>[];

  /// Có thì lần lưu chờ tới khi xong.
  Completer<void>? gate;

  /// Có thì lần đọc lại (từ lần thứ hai) chờ tới khi xong.
  Completer<void>? reloadGate;
  var _loads = 0;

  /// Lịch máy chủ trả sau khi lưu; vắng thì trả đúng lịch cũ, chỉ tăng `version`.
  List<ItineraryDay>? daysAfter;

  /// Kết quả tìm ở RD-18.
  List<ActivityPlace> found = const [];

  @override
  Future<Result<Itinerary>> saveActivities(String tripId, ItinerarySaveDraft draft) async {
    saved.add(draft);
    await gate?.future;
    if (saveFailure case final failure?) return Err(failure);
    final base = itinerary ?? _itinerary();
    return Ok(Itinerary(tripId: base.tripId, version: draft.version + 1, days: daysAfter ?? base.days));
  }

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    if (_loads++ > 0) await reloadGate?.future;
    return Ok(itinerary ?? _itinerary());
  }

  @override
  Future<Result<List<ActivityPlace>>> search(String destinationId, {ActivityKind? type, String? q}) async =>
      Ok(found);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Places implements PlaceSuggestionRepository {
  _Places({this.fail = false, this.around});
  final bool fail;

  /// Thay danh sách quanh mốc, cho mọi loại.
  final List<SuggestedPlace>? around;
  final calls = <String>[];

  Result<List<SuggestedPlace>> _reply(List<SuggestedPlace> places) => fail ? const Err(ServerFailure()) : Ok(places);

  @override
  Future<Result<List<SuggestedPlace>>> nearPlace(String placeId, ActivityKind type) async {
    calls.add('near:$placeId:${type.name}');
    if (around case final places?) return _reply(places);
    return _reply(
      type == ActivityKind.dining
          ? [SuggestedPlace(place: _place('Bún chả cá Hờn', type: type), distanceMeters: 1200)]
          : [
              SuggestedPlace(place: _place('Chùa Linh Ứng'), distanceMeters: 90),
              SuggestedPlace(
                place: _place('Bãi biển Mỹ Khê', rating: 4.4, ratingCount: 13547, address: 'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng'),
                distanceMeters: 277,
              ),
            ],
    );
  }

  @override
  Future<Result<List<SuggestedPlace>>> inDestination(String destinationId, ActivityKind type) async {
    calls.add('all:$destinationId:${type.name}');
    return _reply([SuggestedPlace(place: _place('Nơi ${type.name}', type: type))]);
  }
}

SharedTripPost _trip(String id, {bool isMine = false}) => SharedTripPost(
  SharedTripSummary(
    id: id,
    author: AuthorRef(accountId: 'u-$id', displayName: 'Hiên'),
    destinationNames: const ['Đà Nẵng'],
    dayCount: 2,
    activityCount: 9,
    travelerCount: 3,
    isMine: isMine,
    caption: 'Chuyến của $id',
    publishedAt: DateTime.utc(2026, 11, 7, 5),
  ),
);

class _Feed implements FeedRepository {
  _Feed(this.reply);
  final Result<List<SharedTripPost>> reply;
  final destinations = <String>[];

  @override
  Future<Result<List<SharedTripPost>>> fetchTripsTo(String destinationId, {int limit = 10}) async {
    destinations.add(destinationId);
    return reply;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host(
  Widget home, {
  required _Places places,
  FakeTourRepository? tours,
  _Feed? feed,
  FakeCommunityNavigator? navigator,
  double textScale = 1,
  Itinerary? itinerary,
  _Repo? repo,
}) => ProviderScope(
  retry: (_, _) => null,
  overrides: [
    assistantRepositoryProvider.overrideWithValue(_EmptyAssistant()),
    itineraryRepositoryProvider.overrideWithValue(repo ?? _Repo(itinerary)),
    itineraryClockProvider.overrideWithValue(() => _d1),
    itinerarySaveRepositoryProvider.overrideWithValue(repo ?? _Repo()),
    placeSearchRepositoryProvider.overrideWithValue(repo ?? _Repo()),
    placeSuggestionRepositoryProvider.overrideWithValue(places),
    feedRepositoryProvider.overrideWithValue(feed ?? _Feed(const Ok([]))),
    communityNavigatorProvider.overrideWithValue(navigator ?? FakeCommunityNavigator()),
    tourRepositoryProvider.overrideWithValue(tours ?? FakeTourRepository()),
  ],
  child: AppScope(
    state: AppState(),
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: home,
    ),
  ),
);

const _screen = ItineraryScreen.server(tripId: _tripId, title: 'Đà Nẵng 2 ngày', city: 'Đà Nẵng');

void _test(String name, Future<void> Function(WidgetTester) body, {Size size = const Size(400, 2600)}) =>
    testWidgets(name, (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await body(tester);
    });

void main() {
  _test('AC-1, AC-3: hai dải quanh nơi cuối có toạ độ trong danh mục; bỏ nơi đã có trong lịch; thiếu thì không ghi', (
    tester,
  ) async {
    final places = _Places();
    await tester.pumpWidget(_host(_screen, places: places));
    await tester.pumpAndSettle();

    // Nhà cô Ba là nơi tự nhập, máy chủ không tìm quanh được: mốc là Cầu Rồng.
    expect(places.calls, unorderedEquals(['near:p-Cầu Rồng:attraction', 'near:p-Cầu Rồng:dining']));
    expect(find.text(_vi.suggestAttractionTitle('Đà Nẵng')), findsOneWidget);
    expect(find.text(_vi.suggestAttractionNear('Cầu Rồng')), findsOneWidget);
    expect(find.text(_vi.suggestDiningTitle('Đà Nẵng')), findsOneWidget);
    expect(find.text(_vi.suggestDiningNear('Cầu Rồng')), findsOneWidget);

    expect(find.byKey(const ValueKey('rd63-suggest-p-Chùa Linh Ứng')), findsNothing);
    final beach = find.byKey(const ValueKey('rd63-suggest-p-Bãi biển Mỹ Khê'));
    Finder inBeach(String text) => find.descendant(of: beach, matching: find.textContaining(text));
    expect(inBeach('4.4'), findsOneWidget);
    expect(inBeach('(13.547)'), findsOneWidget);
    expect(inBeach('277 m'), findsOneWidget);
    expect(inBeach('Võ Nguyên Giáp, Sơn Trà'), findsOneWidget);

    final bun = find.byKey(const ValueKey('rd63-suggest-p-Bún chả cá Hờn'));
    expect(find.descendant(of: bun, matching: find.text('1.2 km')), findsOneWidget);
    expect(find.descendant(of: bun, matching: find.byIcon(AppIcons.starFill)), findsNothing);
    expect(find.descendant(of: bun, matching: find.byIcon(AppIcons.forkKnife)), findsOneWidget);
  });

  _test('AC-1: quán đang ghi trên dòng thời gian không gợi ý lại; quán chỉ nằm trong danh sách của bữa thì vẫn có', (
    tester,
  ) async {
    final places = _Places(
      around: [
        for (final name in ['Quán trưa', 'Quán khác', 'Quán mới'])
          SuggestedPlace(place: _place(name, type: ActivityKind.dining), distanceMeters: 300),
      ],
    );
    final itinerary = _itinerary(
      dining: const [
        StayChoice(id: 'p-Quán trưa', name: 'Quán trưa', meal: DiningMeal.lunch, isUsedForCost: true),
        StayChoice(id: 'p-Quán khác', name: 'Quán khác', meal: DiningMeal.lunch),
      ],
    );
    await tester.pumpWidget(_host(_screen, places: places, itinerary: itinerary));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('rd63-suggest-p-Quán trưa')), findsNothing);
    expect(find.byKey(const ValueKey('rd63-suggest-p-Quán khác')), findsWidgets);
    expect(find.byKey(const ValueKey('rd63-suggest-p-Quán mới')), findsWidgets);
  });

  _test('AC-1: tối đa 10 thẻ mỗi dải', (tester) async {
    final places = _Places(
      around: [for (var i = 1; i <= 14; i++) SuggestedPlace(place: _place('Nơi $i'), distanceMeters: i * 100)],
    );
    await tester.pumpWidget(_host(_screen, places: places));
    await tester.pumpAndSettle();

    // Hai dải cùng danh sách.
    expect(find.byKey(const ValueKey('rd63-suggest-p-Nơi 10')), findsNWidgets(2));
    expect(find.byKey(const ValueKey('rd63-suggest-p-Nơi 11')), findsNothing);
  });

  _test('AC-2: mọi nơi quanh mốc đã có trong lịch → nơi của cả điểm đến', (tester) async {
    final places = _Places(around: [SuggestedPlace(place: _place('Chùa Linh Ứng'), distanceMeters: 90)]);
    await tester.pumpWidget(_host(_screen, places: places));
    await tester.pumpAndSettle();

    expect(find.text(_vi.suggestAttractionAll), findsOneWidget);
    expect(find.text(_vi.suggestAttractionNear('Cầu Rồng')), findsNothing);
    expect(find.byKey(const ValueKey('rd63-suggest-p-Nơi attraction')), findsOneWidget);
  });

  _test('AC-3: nơi có ảnh thì thẻ tải ảnh đó; đang tải hoặc tải lỗi thì hiện khung biểu tượng', (tester) async {
    final places = _Places(
      around: [
        SuggestedPlace(
          place: _place('Có ảnh'),
          distanceMeters: 100,
          photoUrl: Uri.parse('https://example.com/a.jpg'),
        ),
      ],
    );
    await tester.pumpWidget(_host(_screen, places: places));
    await tester.pumpAndSettle();

    // Máy test không có mạng: ảnh luôn tải lỗi.
    final card = find.byKey(const ValueKey('rd63-suggest-p-Có ảnh')).first;
    expect(find.descendant(of: card, matching: find.byType(Image)), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.descendant(of: card, matching: find.byIcon(AppIcons.mapPin)), findsOneWidget);
  });

  _test('Trình đọc màn hình: cả thẻ là một nút, đọc tên, khoảng cách và việc sẽ làm', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(_screen, places: _Places()));
    await tester.pumpAndSettle();
    final card = find.bySemanticsLabel(RegExp('Bãi biển Mỹ Khê[^]*277 m'));
    expect(card, findsOneWidget);
    expect(tester.getSemantics(card), isSemantics(isButton: true, hasTapAction: true));
    handle.dispose();
  });

  _test('Không biết tên điểm đến → tiêu đề không lặp chữ', (tester) async {
    await tester.pumpWidget(_host(const ItineraryScreen.server(tripId: _tripId, title: 'Chuyến đi'), places: _Places()));
    await tester.pumpAndSettle();
    expect(find.text('Điểm đến quanh nơi này'), findsOneWidget);
  });

  _test('AC-2: ngày trống → nơi của cả điểm đến, không ghi khoảng cách', (tester) async {
    final places = _Places();
    await tester.pumpWidget(_host(_screen, places: places));
    await tester.pumpAndSettle();
    places.calls.clear();
    await tester.tap(find.text('2 thg 12'));
    await tester.pumpAndSettle();

    expect(places.calls, unorderedEquals(['all:dn:attraction', 'all:dn:dining']));
    expect(find.text(_vi.suggestAttractionAll), findsOneWidget);
    final card = find.byKey(const ValueKey('rd63-suggest-p-Nơi attraction'));
    expect(find.descendant(of: card, matching: find.textContaining(RegExp(r'\d+ k?m$'))), findsNothing);
  });

  Future<void> tapCard(WidgetTester tester, String name) async {
    await tester.tap(find.byKey(ValueKey('rd63-suggest-p-$name')).first);
    await tester.pumpAndSettle();
  }

  Finder inSheet(Finder finder) => find.descendant(of: find.byType(BottomSheet), matching: finder);

  _test('TASK-034 AC-1: dải tour nằm giữa dải quán và dải chuyến, tối đa 10 thẻ, không có nút cộng', (tester) async {
    final tours = FakeTourRepository(
      tours: [
        tourSummary('t0', name: 'Bán đảo Sơn Trà', priceVnd: 455000),
        tourSummary('t1', priceVnd: null, isSample: false),
        for (var i = 2; i < 14; i++) tourSummary('t$i'),
        tourSummary('hn', destinationId: 'hn'),
      ],
    );
    await tester.pumpWidget(_host(_screen, places: _Places(), tours: tours, feed: _Feed(Ok([_trip('t1')]))));
    await tester.pumpAndSettle();

    expect(tours.calls, [(destinationId: 'dn', q: null, limit: 20, offset: 0)]);
    final title = find.text('Hoạt động quanh Đà Nẵng');
    expect(title, findsOneWidget);
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    expect(top(title), greaterThan(top(find.text(_vi.suggestDiningTitle('Đà Nẵng')))));
    expect(top(title), lessThan(top(find.text(_vi.suggestTripsTitle('Đà Nẵng')))));

    final card = find.byKey(const ValueKey('rd63-tour-t0'));
    Finder inCard(Finder card, String text) => find.descendant(of: card, matching: find.text(text));
    expect(inCard(card, 'Bán đảo Sơn Trà'), findsOneWidget);
    expect(inCard(card, '455.000 đ'), findsOneWidget);
    expect(inCard(card, 'Dữ liệu mẫu'), findsOneWidget);
    expect(find.descendant(of: card, matching: find.byIcon(AppIcons.plus)), findsNothing);
    final unknown = find.byKey(const ValueKey('rd63-tour-t1'));
    expect(inCard(unknown, 'Giá: chưa xác định'), findsOneWidget);
    expect(inCard(unknown, 'Dữ liệu mẫu'), findsNothing);
    expect(find.byKey(const ValueKey('rd63-tour-t9')), findsOneWidget);
    expect(find.byKey(const ValueKey('rd63-tour-t10')), findsNothing);
  });

  _test('TASK-034 AC-1: chạm thẻ mở RD-19b, chạm mũi tên mở RD-19 với các điểm đến của chuyến', (tester) async {
    final base = _itinerary();
    final itinerary = Itinerary(
      tripId: base.tripId,
      version: 1,
      days: [
        base.days.first,
        ItineraryDay(date: _d2, dayIndex: 2, destinationId: 'ha', activities: const [], legs: const []),
      ],
    );
    final tours = FakeTourRepository(
      tours: [tourSummary('t0')],
      details: {'t0': tourDetail('t0')},
    );
    const screen = ItineraryScreen.server(
      tripId: _tripId,
      title: 'Đà Nẵng, Hội An',
      city: 'Đà Nẵng',
      cityNames: {'dn': 'Đà Nẵng', 'ha': 'Hội An'},
    );
    await tester.pumpWidget(_host(screen, places: _Places(), tours: tours, itinerary: itinerary));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('rd63-tour-t0')));
    await tester.pumpAndSettle();
    final detail = tester.widget<TourDetailScreen>(find.byType(TourDetailScreen));
    expect((detail.tourId, detail.destinationName), ('t0', 'Đà Nẵng'));
    await tester.tap(find.bySemanticsLabel(L10n.back));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Xem tất cả Tour'));
    await tester.pumpAndSettle();
    final list = tester.widget<TourListScreen>(find.byType(TourListScreen));
    expect(list.initialDestinationId, 'dn');
    expect(list.destinations, [(id: 'dn', name: 'Đà Nẵng'), (id: 'ha', name: 'Hội An')]);
  });

  _test('TASK-034 AC-1: không có tour hoặc đọc lỗi thì ẩn dải, các dải khác còn nguyên', (tester) async {
    await tester.pumpWidget(_host(_screen, places: _Places()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hoạt động quanh'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    final broken = FakeTourRepository(tours: [tourSummary('t0')])..failure = const ServerFailure();
    await tester.pumpWidget(_host(_screen, places: _Places(), tours: broken));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hoạt động quanh'), findsNothing);
    expect(find.text('Thử lại'), findsNothing);
    expect(find.text(_vi.suggestDiningTitle('Đà Nẵng')), findsOneWidget);
  });

  _test('AC-4: mũi tên mở danh sách để thêm', (tester) async {
    await tester.pumpWidget(_host(_screen, places: _Places()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(_vi.suggestSeeAll(_vi.suggestDiningTitle('Đà Nẵng'))));
    await tester.pumpAndSettle();
    expect(find.text(_vi.placeSuggestedDining), findsOneWidget);
  });

  _test('AC-11: chọn nơi gợi ý → "Thêm vào lịch" mở tấm chọn ngày giờ; "Xem chi tiết" mở trang của nơi đó', (
    tester,
  ) async {
    final navigator = FakeCommunityNavigator();
    await tester.pumpWidget(_host(_screen, places: _Places(), navigator: navigator));
    await tester.pumpAndSettle();

    await tapCard(tester, 'Bãi biển Mỹ Khê');
    await tester.tap(inSheet(find.text(_vi.suggestDetail)));
    await tester.pumpAndSettle();
    expect(navigator.placeIds, ['p-Bãi biển Mỹ Khê']);

    await tapCard(tester, 'Bãi biển Mỹ Khê');
    await tester.tap(inSheet(find.text(_vi.suggestAdd)));
    await tester.pumpAndSettle();
    expect(tester.widget<ScheduleSheet>(find.byType(ScheduleSheet)).placeName, 'Bãi biển Mỹ Khê');
  });

  _test('AC-11, AC-13: thay một nơi tham quan → giữ id, giờ; báo kèm Hoàn tác; Hoàn tác gửi lại nơi cũ', (tester) async {
    final repo = _Repo();
    await tester.pumpWidget(_host(_screen, places: _Places(), repo: repo));
    await tester.pumpAndSettle();

    await tapCard(tester, 'Bãi biển Mỹ Khê');
    await tester.tap(inSheet(find.byTooltip(_vi.suggestReplaceThis('Cầu Rồng'))));
    await tester.pumpAndSettle();

    final day = repo.saved.single.days.first;
    expect(day.meals, isNull);
    expect([for (final a in day.activities) (a.id, a.placeId, a.startTime, a.endTime)], [
      ('a-Chùa Linh Ứng', 'p-Chùa Linh Ứng', 480, 540),
      ('a-Cầu Rồng', 'p-Bãi biển Mỹ Khê', 600, 660),
      ('a-Nhà cô Ba', 'p-Nhà cô Ba', 900, 960),
    ]);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text(_vi.suggestReplaced('Cầu Rồng', 'Bãi biển Mỹ Khê')), findsOneWidget);

    await tester.tap(find.text(L10n.undo));
    await tester.pumpAndSettle();
    expect(repo.saved.last.version, 2);
    expect(repo.saved.last.days.first.activities[1].placeId, 'p-Cầu Rồng');
  });

  const lunch = [
    StayChoice(id: 'p-Quán trưa', name: 'Quán trưa', meal: DiningMeal.lunch, isSelected: true, isUsedForCost: true),
    StayChoice(id: 'p-Quán dự phòng', name: 'Quán dự phòng', meal: DiningMeal.lunch),
  ];
  List<List<Object>> mealsOf(ItinerarySaveDraft draft) => [
    for (final m in draft.days.first.meals!) [m.meal.name, m.selectedPlaceIds, m.alternativePlaceIds],
  ];

  _test('AC-11: quán gợi ý thay quán của bữa trưa, không đụng nơi tham quan; Hoàn tác trả quán cũ', (tester) async {
    final repo = _Repo(_itinerary(dining: lunch));
    await tester.pumpWidget(_host(_screen, places: _Places(), repo: repo));
    await tester.pumpAndSettle();

    await tapCard(tester, 'Bún chả cá Hờn');
    expect(inSheet(find.text('Cầu Rồng')), findsNothing);
    await tester.tap(inSheet(find.byTooltip(_vi.suggestReplaceThis('Quán trưa'))));
    await tester.pumpAndSettle();
    expect(mealsOf(repo.saved.single), [['lunch', ['p-Bún chả cá Hờn'], ['p-Quán trưa']]]);
    expect(repo.saved.single.days.first.activities, hasLength(3));

    await tester.tap(find.text(L10n.undo));
    await tester.pumpAndSettle();
    expect(mealsOf(repo.saved.last), [['lunch', ['p-Quán trưa'], ['p-Quán dự phòng']]]);
  });

  _test('AC-12: chạm thẻ quán → tấm đổi quán có quán đang chọn, quán gợi ý, quán gần đó; chọn thì lưu', (tester) async {
    final repo = _Repo(_itinerary(dining: lunch));
    final places = _Places();
    await tester.pumpWidget(_host(_screen, places: places, repo: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quán trưa'));
    await tester.pumpAndSettle();
    expect(places.calls, contains('near:p-Quán trưa:dining'));
    expect(inSheet(find.text(_vi.mealChangeLunch)), findsOneWidget);
    expect(inSheet(find.text(_vi.mealCurrent)), findsOneWidget);
    expect(inSheet(find.byTooltip(_vi.placeChooseThis('Quán trưa'))), findsNothing);
    expect(inSheet(find.byTooltip(_vi.placeChooseThis('Bún chả cá Hờn'))), findsOneWidget);

    await tester.tap(inSheet(find.byTooltip(_vi.placeChooseThis('Quán dự phòng'))));
    await tester.pumpAndSettle();
    expect(mealsOf(repo.saved.single), [['lunch', ['p-Quán dự phòng'], ['p-Quán trưa']]]);
    expect(find.text(_vi.suggestReplaced('Quán trưa', 'Quán dự phòng')), findsOneWidget);
  });

  StayChoice meal(String name, DiningMeal meal, {bool on = false, bool shown = false}) =>
      StayChoice(id: 'p-$name', name: name, meal: meal, isSelected: on, isUsedForCost: shown);

  _test('AC-1: quán cà phê đang chọn thứ hai không gợi ý lại, kể cả khi đổi quán bữa trưa', (tester) async {
    final places = _Places(
      around: [
        for (final name in ['Cà phê hai', 'Quán mới'])
          SuggestedPlace(place: _place(name, type: ActivityKind.dining), distanceMeters: 300),
      ],
    );
    final itinerary = _itinerary(
      dining: [
        ...lunch,
        meal('Cà phê một', DiningMeal.cafe, on: true, shown: true),
        meal('Cà phê hai', DiningMeal.cafe, on: true),
      ],
    );
    await tester.pumpWidget(_host(_screen, places: places, itinerary: itinerary));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rd63-suggest-p-Quán mới')), findsWidgets);
    expect(find.byKey(const ValueKey('rd63-suggest-p-Cà phê hai')), findsNothing);

    await tester.tap(find.text('Quán trưa'));
    await tester.pumpAndSettle();
    expect(inSheet(find.text('Quán mới')), findsOneWidget);
    expect(inSheet(find.text('Cà phê hai')), findsNothing);
  });

  _test('AC-12: quán gợi ý của bữa đã là hoạt động trong lịch thì không đưa ra; không có quán gần thì không ghi "gần đây"', (
    tester,
  ) async {
    final itinerary = _itinerary(dining: [...lunch, meal('Cầu Rồng', DiningMeal.lunch)]);
    await tester.pumpWidget(_host(_screen, places: _Places(around: const []), itinerary: itinerary));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quán trưa'));
    await tester.pumpAndSettle();

    expect(inSheet(find.text('Quán dự phòng')), findsOneWidget);
    expect(inSheet(find.text('Cầu Rồng')), findsNothing);
    expect(inSheet(find.text('Nơi dining')), findsOneWidget);
    expect(inSheet(find.text(_vi.suggestDiningAll)), findsOneWidget);
    expect(inSheet(find.text(_vi.mealNearby)), findsNothing);
  });

  _test('AC-12: quán cà phê đang chọn thứ hai vẫn đổi chỗ được, trừ khi đã là hoạt động trong ngày', (tester) async {
    for (final (second, shown) in [('Cà phê hai', findsOneWidget), ('Cầu Rồng', findsNothing)]) {
      final itinerary = _itinerary(
        dining: [
          meal('Cà phê một', DiningMeal.cafe, on: true, shown: true),
          meal(second, DiningMeal.cafe, on: true),
        ],
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_host(_screen, places: _Places(), itinerary: itinerary));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cà phê một'));
      await tester.pumpAndSettle();
      expect(inSheet(find.byTooltip(_vi.placeChooseThis(second))), shown);
    }
  });

  _test('RD-18: quán đang ghi ở một bữa cũng báo đã có trong ngày', (tester) async {
    final repo = _Repo(_itinerary(dining: lunch))
      ..found = [
        _place('Quán trưa', type: ActivityKind.dining),
        _place('Quán mới', type: ActivityKind.dining),
      ];
    await tester.pumpWidget(_host(_screen, places: _Places(), repo: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(_vi.suggestSeeAll(_vi.suggestDiningTitle('Đà Nẵng'))));
    await tester.pumpAndSettle();
    expect(find.text('Quán mới'), findsOneWidget);
    expect(find.text(_vi.placeAlreadyInDay(1)), findsOneWidget);
  });

  _test('Trình đọc màn hình: nút trong tấm đọc rõ nơi sẽ chọn, sẽ thay', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(_screen, places: _Places(), itinerary: _itinerary(dining: lunch)));
    await tester.pumpAndSettle();
    await tapCard(tester, 'Bún chả cá Hờn');
    final button = find.bySemanticsLabel(_vi.suggestReplaceThis('Quán trưa'));
    expect(button, findsOneWidget);
    expect(tester.getSemantics(button), isSemantics(isButton: true, hasTapAction: true));
    expect(find.bySemanticsLabel(_vi.suggestReplace), findsNothing);
    handle.dispose();
  });

  _test('AC-13: đổi quán xong thì dòng thời gian ghi quán mới', (tester) async {
    final repo = _Repo(_itinerary(dining: lunch))
      ..daysAfter = _itinerary(
        dining: [meal('Quán dự phòng', DiningMeal.lunch, on: true, shown: true), meal('Quán trưa', DiningMeal.lunch)],
      ).days;
    await tester.pumpWidget(_host(_screen, places: _Places(), repo: repo));
    await tester.pumpAndSettle();
    expect(find.text('Quán dự phòng'), findsNothing);
    await tester.tap(find.text('Quán trưa'));
    await tester.pumpAndSettle();
    await tester.tap(inSheet(find.byTooltip(_vi.placeChooseThis('Quán dự phòng'))));
    await tester.pumpAndSettle();
    expect(find.text('Quán dự phòng'), findsOneWidget);
    expect(find.text('Quán trưa'), findsNothing);
  });

  Future<void> chooseBackup(WidgetTester tester) async {
    await tester.tap(find.text('Quán trưa'));
    await tester.pumpAndSettle();
    await tester.tap(inSheet(find.byTooltip(_vi.placeChooseThis('Quán dự phòng'))));
    await tester.pumpAndSettle();
  }

  _test('AC-13: đang lưu thì báo; chọn thêm lúc đó thì nói đang lưu, không gửi chồng', (tester) async {
    final repo = _Repo(_itinerary(dining: lunch))..gate = Completer();
    await tester.pumpWidget(_host(_screen, places: _Places(), repo: repo));
    await tester.pumpAndSettle();

    await chooseBackup(tester);
    expect(find.text(_vi.suggestSaving), findsOneWidget);
    await chooseBackup(tester);
    expect(repo.saved, hasLength(1));
    expect(find.text(_vi.assistantProposalBusy), findsOneWidget);

    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text(_vi.suggestSaving), findsNothing);
    expect(find.text(_vi.suggestReplaced('Quán trưa', 'Quán dự phòng')), findsOneWidget);
  });

  _test('AC-13: lưu lỗi thì báo ngay, không chờ đọc lại lịch', (tester) async {
    const failure = ApiFailure(code: 'ITINERARY_MEALS_INVALID', messageVi: 'Quán này không chọn được.');
    final repo = _Repo(_itinerary(dining: lunch), failure)..reloadGate = Completer();
    await tester.pumpWidget(_host(_screen, places: _Places(), repo: repo));
    await tester.pumpAndSettle();
    await chooseBackup(tester);
    expect(find.text('Quán này không chọn được.'), findsOneWidget);
    repo.reloadGate!.complete();
    await tester.pumpAndSettle();
  });

  _test('AC-13: thay nơi tự nhập thì không mời Hoàn tác, vì máy chủ không nhận lại nơi đó', (tester) async {
    final repo = _Repo();
    await tester.pumpWidget(_host(_screen, places: _Places(), repo: repo));
    await tester.pumpAndSettle();
    await tapCard(tester, 'Bãi biển Mỹ Khê');
    await tester.tap(inSheet(find.byTooltip(_vi.suggestReplaceThis('Nhà cô Ba'))));
    await tester.pumpAndSettle();
    expect(repo.saved.single.days.first.activities.last.placeId, 'p-Bãi biển Mỹ Khê');
    expect(find.text(_vi.suggestReplaced('Nhà cô Ba', 'Bãi biển Mỹ Khê')), findsOneWidget);
    expect(find.text(L10n.undo), findsNothing);
  });

  _test('AC-13: bữa đã đổi trong lúc tấm còn mở → báo chọn lại, không ghi', (tester) async {
    final repo = _Repo(_itinerary(dining: lunch));
    await tester.pumpWidget(_host(_screen, places: _Places(), repo: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quán trưa'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(find.byType(ItineraryScreen)), listen: false);
    repo.daysAfter = _itinerary(dining: [meal('Quán khác', DiningMeal.lunch, on: true, shown: true)]).days;
    await container
        .read(savedItineraryProvider(_tripId).notifier)
        .save(ItinerarySaveDraft.from(container.read(savedItineraryProvider(_tripId)).requireValue));
    repo.saved.clear();
    await tester.tap(inSheet(find.byTooltip(_vi.placeChooseThis('Bún chả cá Hờn'))));
    await tester.pumpAndSettle();
    expect(repo.saved, isEmpty);
    expect(find.text(_vi.suggestStale), findsOneWidget);
  });

  // Đổi quán của một hoạt động có giờ: journal 2026-12-31-rd-63-doi-quan.
  Itinerary withEatery({String name = 'Cơm gà Bà Lành', PlaceOrigin origin = PlaceOrigin.catalog}) {
    final base = _itinerary(dining: lunch);
    final day = base.days.first;
    final eatery = _place(name, type: ActivityKind.dining, origin: origin);
    return Itinerary(
      tripId: base.tripId,
      version: base.version,
      days: [
        ItineraryDay(
          date: day.date,
          dayIndex: day.dayIndex,
          destinationId: day.destinationId,
          activities: [...day.activities, _act(eatery, _d1, 20)],
          legs: day.legs,
          diningOptions: day.diningOptions,
        ),
        base.days.last,
      ],
    );
  }

  Future<void> openEatery(WidgetTester tester) async {
    await tester.tap(find.byTooltip(L10n.swapEatery));
    await tester.pumpAndSettle();
  }

  _test('Đổi quán có giờ: tấm có quán đang chọn và quán gần đó; chọn thì giữ id, giờ; Hoàn tác gửi lại quán cũ', (
    tester,
  ) async {
    final repo = _Repo(withEatery());
    final places = _Places(
      around: [
        for (final name in ['Quán trưa', 'Bún chả cá Hờn'])
          SuggestedPlace(place: _place(name, type: ActivityKind.dining), distanceMeters: 300),
      ],
    );
    await tester.pumpWidget(_host(_screen, places: places, repo: repo));
    await tester.pumpAndSettle();

    await openEatery(tester);
    expect(find.text(_vi.itineraryEditUnsupported), findsNothing);
    expect(places.calls, contains('near:p-Cơm gà Bà Lành:dining'));
    expect(inSheet(find.text(_vi.mealChange)), findsOneWidget);
    expect(inSheet(find.text('Cơm gà Bà Lành')), findsOneWidget);
    expect(inSheet(find.text(_vi.mealCurrent)), findsOneWidget);
    expect(inSheet(find.text(_vi.mealNearby)), findsOneWidget);
    // Xoá hoạt động ở RD-57; quán đã có trong lịch không đưa ra.
    expect(inSheet(find.byTooltip(_vi.mealRemoveThis('Cơm gà Bà Lành'))), findsNothing);
    expect(inSheet(find.text('Quán trưa')), findsNothing);

    await tester.tap(inSheet(find.byTooltip(_vi.placeChooseThis('Bún chả cá Hờn'))));
    await tester.pumpAndSettle();
    final day = repo.saved.single.days.first;
    expect(day.meals, isNull);
    expect(day.activities, hasLength(4));
    final a = day.activities.last;
    expect((a.id, a.placeId, a.startTime, a.endTime), ('a-Cơm gà Bà Lành', 'p-Bún chả cá Hờn', 1200, 1260));
    expect(find.text(_vi.suggestReplaced('Cơm gà Bà Lành', 'Bún chả cá Hờn')), findsOneWidget);

    await tester.tap(find.text(L10n.undo));
    await tester.pumpAndSettle();
    expect(repo.saved.last.days.first.activities.last.placeId, 'p-Cơm gà Bà Lành');
  });

  _test('Đổi quán có giờ: quán tự nhập thì đưa quán của cả điểm đến, đổi xong không mời Hoàn tác', (tester) async {
    final repo = _Repo(withEatery(origin: PlaceOrigin.userManual));
    final places = _Places();
    await tester.pumpWidget(_host(_screen, places: places, repo: repo));
    await tester.pumpAndSettle();

    await openEatery(tester);
    expect(places.calls, isNot(contains('near:p-Cơm gà Bà Lành:dining')));
    expect(inSheet(find.text(_vi.suggestDiningAll)), findsOneWidget);
    await tester.tap(inSheet(find.byTooltip(_vi.placeChooseThis('Nơi dining'))));
    await tester.pumpAndSettle();
    expect(repo.saved.single.days.first.activities.last.placeId, 'p-Nơi dining');
    expect(find.text(_vi.suggestReplaced('Cơm gà Bà Lành', 'Nơi dining')), findsOneWidget);
    expect(find.text(L10n.undo), findsNothing);
  });

  _test('Đổi quán có giờ: hoạt động đã đổi trong lúc tấm còn mở → báo chọn lại, không ghi', (tester) async {
    final repo = _Repo(withEatery());
    await tester.pumpWidget(_host(_screen, places: _Places(), repo: repo));
    await tester.pumpAndSettle();
    await openEatery(tester);

    final container = ProviderScope.containerOf(tester.element(find.byType(ItineraryScreen)), listen: false);
    repo.daysAfter = _itinerary(dining: lunch).days;
    await container
        .read(savedItineraryProvider(_tripId).notifier)
        .save(ItinerarySaveDraft.from(container.read(savedItineraryProvider(_tripId)).requireValue));
    repo.saved.clear();
    await tester.tap(inSheet(find.byTooltip(_vi.placeChooseThis('Bún chả cá Hờn'))));
    await tester.pumpAndSettle();
    expect(repo.saved, isEmpty);
    expect(find.text(_vi.suggestStale), findsOneWidget);
  });

  _test('TASK-034 AC-1: Người xem chỉ có dải tour, Trưởng nhóm có đủ dải', (tester) async {
    for (final (role, shown) in [(TripRole.viewer, findsNothing), (TripRole.owner, findsOneWidget)]) {
      final places = _Places();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        _host(
          Scaffold(
            body: DayPlanView(
              days: itineraryPlanDays(_itinerary()),
              city: 'Đà Nẵng',
              planName: '',
              start: _d1,
              people: 1,
              saved: true,
              serverBacked: true,
              tripId: _tripId,
              role: role,
            ),
          ),
          places: places,
          tours: FakeTourRepository(tours: [tourSummary('t0')]),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(_vi.suggestAttractionTitle('Đà Nẵng')), shown, reason: role.name);
      expect(find.text(_vi.suggestDiningTitle('Đà Nẵng')), shown, reason: role.name);
      expect(find.text('Bãi biển Mỹ Khê'), shown, reason: role.name);
      expect(places.calls, role == TripRole.viewer ? isEmpty : isNotEmpty, reason: role.name);
      expect(find.byKey(const ValueKey('rd63-tour-t0')), findsOneWidget, reason: role.name);
    }
  });

  _test('Đổi quán có giờ: Người xem không có nút, Trưởng nhóm có', (tester) async {
    for (final (role, shown) in [(TripRole.viewer, findsNothing), (TripRole.owner, findsOneWidget)]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        _host(
          Scaffold(
            body: DayPlanView(
              days: itineraryPlanDays(withEatery()),
              city: 'Đà Nẵng',
              planName: '',
              start: _d1,
              people: 1,
              saved: true,
              serverBacked: true,
              tripId: _tripId,
              role: role,
            ),
          ),
          places: _Places(),
          itinerary: withEatery(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cơm gà Bà Lành'), findsOneWidget);
      expect(find.byTooltip(L10n.swapEatery), shown, reason: role.name);
    }
  });

  // Xoá quán của một bữa: journal 2026-12-31-rd-63-xoa-quan.
  Future<void> askRemove(WidgetTester tester, String name) async {
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
    await tester.tap(inSheet(find.byTooltip(_vi.mealRemoveThis(name))));
    await tester.pumpAndSettle();
  }

  Finder inDialog(Finder finder) => find.descendant(of: find.byType(AlertDialog), matching: finder);

  _test('Xoá quán trưa: hỏi trước, gửi bữa trưa rỗng, giữ nơi khác; quán mất khỏi dòng thời gian; Hoàn tác gửi lại', (
    tester,
  ) async {
    final repo = _Repo(_itinerary(dining: lunch))..daysAfter = _itinerary().days;
    await tester.pumpWidget(_host(_screen, places: _Places(), repo: repo));
    await tester.pumpAndSettle();

    await askRemove(tester, 'Quán trưa');
    expect(find.byType(BottomSheet), findsNothing);
    expect(inDialog(find.text(_vi.mealRemoveTitle('Quán trưa'))), findsOneWidget);
    expect(inDialog(find.text(_vi.mealRemoveLunch)), findsOneWidget);
    expect(repo.saved, isEmpty);

    await tester.tap(inDialog(find.text(L10n.delete)));
    await tester.pumpAndSettle();
    expect(mealsOf(repo.saved.single), [['lunch', isEmpty, isEmpty]]);
    expect([for (final a in repo.saved.single.days.first.activities) (a.id, a.startTime, a.endTime)], [
      ('a-Chùa Linh Ứng', 480, 540),
      ('a-Cầu Rồng', 600, 660),
      ('a-Nhà cô Ba', 900, 960),
    ]);
    expect(repo.saved.single.days.last.meals, isNull);
    expect(find.text('Quán trưa'), findsNothing);
    expect(find.text('Quán dự phòng'), findsNothing);
    expect(find.text(L10n.activityDeleted), findsOneWidget);

    await tester.tap(find.text(L10n.undo));
    await tester.pumpAndSettle();
    expect(repo.saved.last.version, 2);
    expect(mealsOf(repo.saved.last), [['lunch', ['p-Quán trưa'], ['p-Quán dự phòng']]]);
  });

  _test('Xoá cà phê: bỏ cả hai quán đang chọn, không gửi bữa khác; Hoàn tác trả đủ', (tester) async {
    final repo = _Repo(
      _itinerary(
        dining: [
          ...lunch,
          meal('Cà phê một', DiningMeal.cafe, on: true),
          meal('Cà phê hai', DiningMeal.cafe, on: true),
          meal('Cà phê ba', DiningMeal.cafe),
        ],
      ),
    );
    await tester.pumpWidget(_host(_screen, places: _Places(), repo: repo));
    await tester.pumpAndSettle();

    await askRemove(tester, 'Cà phê một');
    expect(inDialog(find.text(_vi.mealRemoveCafe)), findsOneWidget);
    await tester.tap(inDialog(find.text(L10n.delete)));
    await tester.pumpAndSettle();
    expect(mealsOf(repo.saved.single), [['cafe', isEmpty, isEmpty]]);

    await tester.tap(find.text(L10n.undo));
    await tester.pumpAndSettle();
    expect(mealsOf(repo.saved.last), [['cafe', ['p-Cà phê một', 'p-Cà phê hai'], ['p-Cà phê ba']]]);
  });

  _test('Xoá quán: chọn Huỷ thì không ghi, quán còn nguyên', (tester) async {
    final repo = _Repo(_itinerary(dining: lunch));
    await tester.pumpWidget(_host(_screen, places: _Places(), repo: repo));
    await tester.pumpAndSettle();
    await askRemove(tester, 'Quán trưa');
    await tester.tap(inDialog(find.text(L10n.cancel)));
    await tester.pumpAndSettle();
    expect(repo.saved, isEmpty);
    expect(find.text('Quán trưa'), findsOneWidget);
  });

  _test('Xoá quán: bữa đã đổi trong lúc hộp hỏi còn mở → báo chọn lại, không ghi', (tester) async {
    final repo = _Repo(_itinerary(dining: lunch));
    await tester.pumpWidget(_host(_screen, places: _Places(), repo: repo));
    await tester.pumpAndSettle();
    await askRemove(tester, 'Quán trưa');

    final container = ProviderScope.containerOf(tester.element(find.byType(ItineraryScreen)), listen: false);
    repo.daysAfter = _itinerary(dining: [meal('Quán khác', DiningMeal.lunch, on: true, shown: true)]).days;
    await container
        .read(savedItineraryProvider(_tripId).notifier)
        .save(ItinerarySaveDraft.from(container.read(savedItineraryProvider(_tripId)).requireValue));
    repo.saved.clear();
    await tester.tap(inDialog(find.text(L10n.delete)));
    await tester.pumpAndSettle();
    expect(repo.saved, isEmpty);
    expect(find.text(_vi.suggestStale), findsOneWidget);
  });

  _test('AC-13: lưu lỗi → báo, không có Hoàn tác; sửa ở máy khác thì mời tải lại', (tester) async {
    for (final (failure, action) in [
      (const OfflineFailure() as Failure, null),
      (const ApiFailure(code: 'ITINERARY_VERSION_CONFLICT'), L10n.activityReload),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_host(_screen, places: _Places(), repo: _Repo(_itinerary(dining: lunch), failure)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quán trưa'));
      await tester.pumpAndSettle();
      await tester.tap(inSheet(find.byTooltip(_vi.placeChooseThis('Quán dự phòng'))));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text(L10n.undo), findsNothing);
      if (action != null) expect(find.text(action), findsOneWidget);
      expect(find.text('Quán trưa'), findsOneWidget);
    }
  });

  _test('Tấm chọn nơi, tấm đổi quán ở 360dp, chữ 130% không tràn', size: const Size(360, 640), (tester) async {
    await tester.pumpWidget(
      _host(_screen, places: _Places(), itinerary: _itinerary(dining: lunch), textScale: 1.3),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Quán trưa'), 100, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('Quán trưa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quán trưa'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip(_vi.placeSheetClose));
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('rd63-suggest-p-Bún chả cá Hờn'));
    await tester.scrollUntilVisible(card, 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.text(_vi.suggestAdd), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  _test('AC-5: chuyến công khai của người khác tới điểm đến của ngày; bỏ chuyến của mình; chạm thì mở', (tester) async {
    final feed = _Feed(Ok([_trip('t1'), _trip('t2', isMine: true)]));
    final navigator = FakeCommunityNavigator();
    await tester.pumpWidget(_host(_screen, places: _Places(), feed: feed, navigator: navigator));
    await tester.pumpAndSettle();

    expect(feed.destinations, ['dn']);
    expect(find.text(_vi.suggestTripsTitle('Đà Nẵng')), findsOneWidget);
    expect(find.text('Chuyến của t1'), findsOneWidget);
    expect(find.text('Chuyến của t2'), findsNothing);
    expect(find.text('Hiên'), findsOneWidget);
    expect(find.text(_vi.suggestTripShared('07/11/2026')), findsOneWidget);

    await tester.tap(find.text('Chuyến của t1'));
    await tester.pumpAndSettle();
    expect(navigator.calls, ['post:t1']);
  });

  _test('AC-6: dải lỗi thì ẩn, lịch vẫn hiện', (tester) async {
    await tester.pumpWidget(_host(_screen, places: _Places(fail: true), feed: _Feed(const Err(ServerFailure()))));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Cầu Rồng'), findsOneWidget);
    expect(find.text(_vi.suggestAttractionTitle('Đà Nẵng')), findsNothing);
    expect(find.text(_vi.suggestDiningTitle('Đà Nẵng')), findsNothing);
    expect(find.text(_vi.suggestTripsTitle('Đà Nẵng')), findsNothing);
  });

  _test('AC-7: "Nhờ La Cà xếp lại" nằm giữa hàng ngày và nơi đầu tiên, mở La Cà theo chuyến', (tester) async {
    await tester.pumpWidget(_host(_screen, places: _Places()));
    await tester.pumpAndSettle();

    final ask = find.text(_vi.itineraryAskRearrange);
    expect(tester.getTopLeft(ask).dy, greaterThan(tester.getBottomLeft(find.text('1 thg 12')).dy));
    expect(tester.getBottomLeft(ask).dy, lessThan(tester.getTopLeft(find.byKey(const ValueKey('rd63-stop-0'))).dy));
    await tester.tap(ask);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.widget<AssistantScreen>(find.byType(AssistantScreen)).tripId, _tripId);
    await tester.pumpWidget(const SizedBox());
  });

  _test('AC-7: "Tối ưu" ở giữa hàng ngày và nơi đầu tiên, chỉ có một nút', (tester) async {
    await tester.pumpWidget(_host(_screen, places: _Places()));
    await tester.pumpAndSettle();

    final optimize = find.widgetWithText(AppButton, L10n.optimize);
    expect(optimize, findsOneWidget);
    expect(tester.getTopLeft(optimize).dy, greaterThan(tester.getBottomLeft(find.text('1 thg 12')).dy));
    expect(
      tester.getBottomLeft(optimize).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('rd63-stop-0'))).dy),
    );
  });

  _test('AC-8: cuộn qua ảnh bìa → ảnh bìa còn dưới thanh trên, tên chuyến màu trắng', size: const Size(400, 700), (
    tester,
  ) async {
    await tester.pumpWidget(_host(_screen, places: _Places()));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();

    final title = tester.widget<Text>(find.byKey(const ValueKey('rd63-bar-title')));
    expect(title.style!.color, AppOverlay.photoWhite);
    expect(
      find.ancestor(of: find.byKey(const ValueKey('rd63-cover-photo')), matching: find.byType(Opacity)),
      findsNothing,
      reason: 'ảnh không mờ dần về trong suốt',
    );
    // Giờ, pin của máy nằm trên ảnh tối: biểu tượng màu sáng.
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  });

  for (final (name, saved, server) in [('phương án đang xem', false, true), ('chuyến chỉ có trên máy', true, false)]) {
    _test('AC-9: $name không có dải, không có "Nhờ La Cà xếp lại"', (tester) async {
    final places = _Places();
    final feed = _Feed(Ok([_trip('t1')]));
    await tester.pumpWidget(
      _host(
        Scaffold(
          body: DayPlanView(
            days: itineraryPlanDays(_itinerary()),
            city: 'Đà Nẵng',
            planName: '',
            start: _d1,
            people: 1,
            saved: saved,
            serverBacked: server,
          ),
        ),
        places: places,
        feed: feed,
      ),
    );
    await tester.pumpAndSettle();

    expect(places.calls, isEmpty);
    expect(feed.destinations, isEmpty);
    expect(find.text(_vi.itineraryAskRearrange), findsNothing);
  });
  }

  _test('Máy 360dp, chữ 130% không tràn', size: const Size(360, 3600), (tester) async {
    await tester.pumpWidget(
      _host(
        _screen,
        places: _Places(),
        feed: _Feed(Ok([_trip('t1')])),
        tours: FakeTourRepository(
          tours: [tourSummary('t0', name: 'Tham quan thác Datanla, hồ Tuyền Lâm và thiền viện Trúc Lâm trọn một ngày')],
        ),
        textScale: 1.3,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(_vi.suggestTripsTitle('Đà Nẵng')), findsOneWidget);
  });
}
