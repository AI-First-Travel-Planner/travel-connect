// RD-63 dải gợi ý, hàng nút dưới các ngày, thanh trên giữ ảnh bìa (journal 2026-12-29-rd-63-dai-goi-y).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/design_system/tokens/app_overlay.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/domain/community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/schedule/schedule_sheet.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';
import 'package:travel_connect/features/itinerary/domain/place_suggestions.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_plan_days.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';

import '../../../support/fake_community_navigator.dart';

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
Itinerary _itinerary() => Itinerary(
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
    ),
    ItineraryDay(date: _d2, dayIndex: 2, destinationId: 'dn', activities: const [], legs: const []),
  ],
);

class _Repo implements ItineraryRepository, ItinerarySaveRepository, PlaceSearchRepository {
  @override
  Future<Result<Itinerary>> load(String tripId) async => Ok(_itinerary());
  @override
  Future<Result<List<ActivityPlace>>> search(String destinationId, {ActivityKind? type, String? q}) async =>
      const Ok([]);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Places implements PlaceSuggestionRepository {
  _Places({this.fail = false});
  final bool fail;
  final calls = <String>[];

  Result<List<SuggestedPlace>> _reply(List<SuggestedPlace> places) => fail ? const Err(ServerFailure()) : Ok(places);

  @override
  Future<Result<List<SuggestedPlace>>> nearPlace(String placeId, ActivityKind type) async {
    calls.add('near:$placeId:${type.name}');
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
  _Feed? feed,
  FakeCommunityNavigator? navigator,
  double textScale = 1,
}) => ProviderScope(
  retry: (_, _) => null,
  overrides: [
    itineraryRepositoryProvider.overrideWithValue(_Repo()),
    itinerarySaveRepositoryProvider.overrideWithValue(_Repo()),
    placeSearchRepositoryProvider.overrideWithValue(_Repo()),
    placeSuggestionRepositoryProvider.overrideWithValue(places),
    feedRepositoryProvider.overrideWithValue(feed ?? _Feed(const Ok([]))),
    communityNavigatorProvider.overrideWithValue(navigator ?? FakeCommunityNavigator()),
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

  _test('AC-4: nút cộng mở tấm chọn ngày giờ của nơi đó; chạm thẻ mở chi tiết; mũi tên mở danh sách để thêm', (
    tester,
  ) async {
    final navigator = FakeCommunityNavigator();
    await tester.pumpWidget(_host(_screen, places: _Places(), navigator: navigator));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bún chả cá Hờn'));
    await tester.pumpAndSettle();
    expect(navigator.placeIds, ['p-Bún chả cá Hờn']);

    await tester.tap(find.byTooltip(_vi.suggestAddToDay('Bún chả cá Hờn', 1)));
    await tester.pumpAndSettle();
    final sheet = tester.widget<ScheduleSheet>(find.byType(ScheduleSheet));
    expect(sheet.placeName, 'Bún chả cá Hờn');
    Navigator.of(tester.element(find.byType(ScheduleSheet))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(ScheduleSheet), findsNothing);

    await tester.tap(find.byTooltip(_vi.suggestSeeAll(_vi.suggestDiningTitle('Đà Nẵng'))));
    await tester.pumpAndSettle();
    expect(find.text(_vi.placeSuggestedDining), findsOneWidget);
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
  });

  _test('AC-9: phương án đang xem không có dải, không có "Nhờ La Cà xếp lại"', (tester) async {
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
            saved: false,
            serverBacked: true,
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

  _test('Máy 360dp, chữ 130% không tràn', size: const Size(360, 3600), (tester) async {
    await tester.pumpWidget(
      _host(_screen, places: _Places(), feed: _Feed(Ok([_trip('t1')])), textScale: 1.3),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(_vi.suggestTripsTitle('Đà Nẵng')), findsOneWidget);
  });
}
