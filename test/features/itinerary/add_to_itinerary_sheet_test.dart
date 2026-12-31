// TASK-032 · TC-07 → TC-10, TC-12, TC-13, TC-22 → TC-24, TC-26, TC-27, TC-29, TC-30, TC-32 → TC-35: nút cộng của
// RD-63, tấm RD-18, thêm nơi vào lịch trên máy chủ và đối chiếu lần lưu chưa rõ. Kho giả chỉ ở test.
// TASK-166 · TC-T166-10 → 12: đổi chỗ ở từ tấm RD-18.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/shared/schedule/schedule_sheet.dart';
import 'package:travel_connect/core/shared/stay_choices/domain/stay_choices.dart';
import 'package:travel_connect/core/utils/format.dart' show bare;
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';
import 'package:travel_connect/features/itinerary/presentation/detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';
import 'package:travel_connect/features/tour/presentation/tour_detail_screen.dart';
import 'package:travel_connect/features/tour/state/tour_controllers.dart';

import '../../support/fake_tour_repository.dart';
import '../../support/sample_plan.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripA = '01900000-0000-7000-8000-0000000b0001';
const _tripB = '01900000-0000-7000-8000-0000000b0002';
const _destId = '01900000-0000-7000-8000-000000000002';
const _conflictText = 'Lịch trình vừa được sửa ở thiết bị khác. Vui lòng tải lại.';

final _d1 = DateTime(2026, 12, 25);
final _d2 = DateTime(2026, 12, 26);

const _conflict = Err<Itinerary>(ApiFailure(code: 'ITINERARY_VERSION_CONFLICT', messageVi: _conflictText));
const _timeout = Err<Itinerary>(NetworkFailure());

ActivityPlace _place(
  String id,
  String name, {
  ActivityKind type = ActivityKind.attraction,
  int? visit = 60,
  bool hours = false,
  double? rating,
  int? ratingCount,
  int? price,
}) => ActivityPlace(
  id: id,
  origin: PlaceOrigin.unknown,
  type: type,
  name: name,
  destinationId: _destId,
  rating: rating,
  ratingCount: ratingCount,
  visitMinutes: visit,
  openingHours: hours
      ? OpeningHours(
          status: DataStatus.known,
          weekly: [
            for (var day = 1; day <= 7; day++)
              OpeningDay(dayOfWeek: day, isClosed: false, periods: const [OpeningPeriod(open: 420, close: 1050)]),
          ],
        )
      : const OpeningHours(status: DataStatus.unknown),
  price: price == null
      ? const PlacePrice(status: DataStatus.unknown)
      : PlacePrice(status: DataStatus.known, amountVnd: price),
);

final _places = [
  _place('p-mk', 'Biển Mỹ Khê', visit: 120, hours: true, rating: 4.7, ratingCount: 29436),
  _place('p-ab', 'Biển An Bàng'),
  _place('p-cr', 'Cầu Rồng', visit: null),
  _place('p-lu', 'Chùa Linh Ứng'),
  _place('p-mq', 'Mì Quảng Bà Mua', type: ActivityKind.dining),
  _place('p-bx', 'Bánh xèo Bà Dưỡng', type: ActivityKind.dining, visit: null),
  _place('p-ks1', 'Khách sạn Sông Hàn', type: ActivityKind.lodging, visit: null, price: 450000),
  _place('p-ks2', 'Nhà nghỉ Hoa Sen', type: ActivityKind.lodging, visit: null),
];

ActivityPlace _placeById(String id) => _places.firstWhere((p) => p.id == id, orElse: () => _place(id, id));

ItineraryActivity _act(String id, String placeId, DateTime date, int start, int end) => ItineraryActivity(
  id: id,
  version: 1,
  position: 1,
  kind: _placeById(placeId).type,
  date: date,
  startTime: start,
  endTime: end,
  durationMinutes: end - start,
  place: _placeById(placeId),
  isPinned: id == 'a-1',
  warnings: const [],
);

/// Ngày 25/12 (kết thúc 10:20, nên giờ mặc định 10:30), ngày 26/12 trống (mặc định 09:00); `version` 5.
Itinerary _itinerary(String tripId) => Itinerary(
  tripId: tripId,
  version: 5,
  days: [
    ItineraryDay(
      date: _d1,
      dayIndex: 1,
      destinationId: _destId,
      activities: [_act('a-2', 'p-mq', _d1, 480, 540), _act('a-1', 'p-lu', _d1, 540, 620)],
      legs: const [],
    ),
    ItineraryDay(date: _d2, dayIndex: 2, destinationId: _destId, activities: const [], legs: const []),
  ],
);

/// Chỗ ở theo thứ hạng như máy chủ trả: hạng 1 dùng để tính chi phí.
List<StayChoice> _rooms(List<String> ids) => [
  for (final (i, id) in ids.indexed) StayChoice(id: id, name: _placeById(id).name, isUsedForCost: i == 0),
];

Itinerary _withLodging(Itinerary base, Map<String, List<StayChoice>> lodging, {List<ItineraryDay>? days}) => Itinerary(
  tripId: base.tripId,
  version: base.version,
  days: days ?? base.days,
  lodgingOptions: lodging,
);

typedef _Search = ({String destinationId, ActivityKind? type, String? q});

/// Máy chủ giả: `PUT` khớp `version` thì ghi và tăng `version`, lệch thì 409. Kịch bản đặt trong [loads], [puts].
class _Server implements ItineraryRepository, ItinerarySaveRepository, PlaceSearchRepository {
  final trips = {_tripA: _itinerary(_tripA), _tripB: _itinerary(_tripB)};
  final calls = <String>[];
  final sent = <ItinerarySaveDraft>[];
  final searches = <_Search>[];
  final loads = <FutureOr<Result<Itinerary>> Function()>[];
  final puts = <FutureOr<Result<Itinerary>> Function(ItinerarySaveDraft)>[];
  final searchReplies = <FutureOr<Result<List<ActivityPlace>>> Function()>[];
  var _next = 0;

  Itinerary get current => trips[_tripA]!;
  set current(Itinerary value) => trips[_tripA] = value;

  int count(String call) => calls.where((c) => c == call).length;

  /// Số hoạt động của [placeId] trong lịch trên máy chủ.
  int countOf(String placeId) =>
      current.days.expand((d) => d.activities).where((a) => a.place.id == placeId).length;

  Result<Itinerary> apply(ItinerarySaveDraft draft, [String tripId = _tripA]) {
    final base = trips[tripId]!;
    if (draft.version != base.version) return _conflict;
    final next = base.copyWith(
      version: base.version + 1,
      days: [
        for (var i = 0; i < base.days.length; i++)
          base.days[i].copyWith(
            activities: [
              for (final a in draft.days[i].activities)
                a.id == null
                    ? _act('new-${_next++}', a.placeId, base.days[i].date, a.startTime, a.endTime)
                    : base.find(a.id!)!.activity,
            ],
          ),
      ],
    );
    final written = draft.lodgingOptions == null
        ? next
        : _withLodging(next, {
            ...next.lodgingOptions,
            for (final l in draft.lodgingOptions!) l.destinationId: _rooms(l.placeIds),
          });
    trips[tripId] = written;
    return Ok(written);
  }

  /// Máy khác thêm một nơi và lịch nhảy tới [version].
  void otherDevice({int version = 7}) {
    current = current.copyWith(
      version: version,
      days: [
        current.days[0],
        current.days[1].copyWith(activities: [_act('other', 'p-ab', _d2, 1200, 1260)]),
      ],
    );
  }

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    calls.add('GET');
    return loads.isEmpty ? Ok(trips[tripId]!) : loads.removeAt(0)();
  }

  @override
  Future<Result<Itinerary>> saveActivities(String tripId, ItinerarySaveDraft draft) async {
    calls.add('PUT');
    sent.add(draft);
    return puts.isEmpty ? apply(draft, tripId) : puts.removeAt(0)(draft);
  }

  @override
  Future<Result<List<ActivityPlace>>> search(String destinationId, {ActivityKind? type, String? q}) async {
    calls.add('SEARCH');
    searches.add((destinationId: destinationId, type: type, q: q));
    if (searchReplies.isNotEmpty) return searchReplies.removeAt(0)();
    return Ok([
      for (final p in _places)
        if ((type == null || p.type == type) && (q == null || bare(p.name).contains(bare(q)))) p,
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Catalog implements DestinationCatalogRepository {
  @override
  Future<Result<List<Destination>>> fetchAll() async =>
      const Ok([Destination(id: _destId, name: 'Đà Nẵng', province: '')]);
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        for (final (label, tripId) in [('Mở A', _tripA), ('Mở B', _tripB)])
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ItineraryScreen.server(tripId: tripId, title: 'Hội An 2 ngày', city: 'Hội An'),
              ),
            ),
            child: Text(label),
          ),
      ],
    ),
  );
}

Widget _app(_Server server, Widget home, {AppState? state, FakeTourRepository? tours}) => ProviderScope(
  retry: (_, _) => null,
  overrides: [
    itineraryRepositoryProvider.overrideWithValue(server),
    itinerarySaveRepositoryProvider.overrideWithValue(server),
    placeSearchRepositoryProvider.overrideWithValue(server),
    destinationCatalogRepositoryProvider.overrideWithValue(_Catalog()),
    tourRepositoryProvider.overrideWithValue(tours ?? FakeTourRepository()),
  ],
  child: AppScope(
    state: state ?? AppState(),
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    ),
  ),
);

void _test(String description, Future<void> Function(WidgetTester) body, {Size size = const Size(2400, 2400)}) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
    await tester.pumpWidget(const SizedBox());
  });
}

Future<_Server> _openTrip(WidgetTester tester, {_Server? server, FakeTourRepository? tours}) async {
  final repo = server ?? _Server();
  await tester.pumpWidget(_app(repo, const _Home(), tours: tours));
  await _tap(tester, find.text('Mở A'));
  return repo;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openSheet(WidgetTester tester, {int day = 1, String? menu}) async {
  await _tap(tester, find.byTooltip(_vi.itineraryAddToDay(day)));
  await _tap(tester, find.text(menu ?? _vi.addMenuAttraction));
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

final _submitButton = find.byKey(const ValueKey('schedule-submit'));

Future<void> _submit(WidgetTester tester) => _tap(tester, _submitButton);

/// Mở tấm "Thêm vào chuyến đi" của [name] rồi bấm thêm ngay với lựa chọn mặc định. `.last`: nơi đã có trong ngày
/// thì RD-63 phía sau tấm cũng ghi tên đó.
Future<void> _addPlace(WidgetTester tester, String name) async {
  await _tap(tester, find.text(name).last);
  await _submit(tester);
}

/// Snackbar che nút cộng: chờ nó tắt trước khi mở lại tấm.
Future<void> _snackGone(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

/// Nút đóng của tấm trên cùng.
Future<void> _closeTop(WidgetTester tester) => _tap(tester, find.byTooltip(_vi.placeSheetClose).last);

Future<void> _leaveTrip(WidgetTester tester) async {
  await _closeTop(tester);
  await _tap(tester, find.byTooltip(L10n.back));
}

Future<void> _later(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await _tap(tester, find.byTooltip(_vi.scheduleLater));
  }
}

String _start(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('schedule-start'))).data!;

final _sheet18 = find.text(_vi.placeSearchHint);
final _sheet63m = find.byType(ScheduleSheet);

String _added(String day) => _vi.itineraryAdded(day);
String _addedEarlier(String name, String day, String time) => _vi.itineraryAddedEarlier(name, day, time);

Iterable<String> _newActivities(ItinerarySaveDraft draft) => [
  for (final day in draft.days)
    for (final a in day.activities)
      if (a.id == null) a.placeId,
];

void main() {
  group('TC-07 · nút cộng và tấm theo loại', () {
    _test('menu bốn mục; "Nhà hàng" mở tấm quán ăn của điểm đến', (tester) async {
      final server = await _openTrip(tester);

      await _tap(tester, find.byTooltip(_vi.itineraryAddToDay(1)));
      for (final item in [_vi.addMenuAttraction, _vi.addMenuTour, _vi.addMenuLodging, _vi.addMenuDining]) {
        expect(find.text(item), findsOneWidget);
      }
      await _tap(tester, find.text(_vi.addMenuDining));

      expect(find.text('Quán ăn tại Đà Nẵng'), findsOneWidget);
      expect(find.text('Thêm vào ngày 1'), findsOneWidget);
      expect(tester.widget<AppChip>(find.widgetWithText(AppChip, _vi.placeChipDining)).selected, isTrue);
      expect(find.text(_vi.placeSuggestedDining), findsOneWidget);
      expect(find.text('Bánh xèo Bà Dưỡng'), findsOneWidget);
      expect(server.searches, [(destinationId: _destId, type: ActivityKind.dining, q: null)]);
    });

    for (final (menu, title, chip) in [
      (_vi.addMenuAttraction, 'Địa điểm tại Đà Nẵng', _vi.placeChipAttraction),
      (_vi.addMenuLodging, 'Chỗ ở tại Đà Nẵng', _vi.placeChipLodging),
    ]) {
      _test('AC-1: "$menu" mở tấm "$title"', (tester) async {
        await _openTrip(tester);

        await _openSheet(tester, menu: menu);

        expect(find.text(title), findsOneWidget);
        expect(tester.widget<AppChip>(find.widgetWithText(AppChip, chip)).selected, isTrue);
      });
    }

    _test('nút của ngày trống mở cùng menu', (tester) async {
      await _openTrip(tester);
      await _tap(tester, find.text('26 thg 12'));

      await _tap(tester, find.text('${L10n.addActivity} 2'));
      await _tap(tester, find.text(_vi.addMenuAttraction));

      expect(find.text('Thêm vào ngày 2'), findsOneWidget);
    });
  });

  group('TC-08 · bốn trạng thái của vùng danh sách', () {
    _test('đang tải: khung xương, ô tìm dùng được', (tester) async {
      final gate = Completer<Result<List<ActivityPlace>>>();
      final server = _Server()..searchReplies.add(() => gate.future);
      await _openTrip(tester, server: server);
      await _tap(tester, find.byTooltip(_vi.itineraryAddToDay(1)));
      await tester.tap(find.text(_vi.addMenuAttraction));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(Skeleton), findsOneWidget);
      expect(_sheet18, findsOneWidget);
      gate.complete(const Ok([]));
      await tester.pumpAndSettle();
    });

    _test('rỗng: "Chưa có dữ liệu của {điểm đến}."', (tester) async {
      final server = _Server()..searchReplies.add(() => const Ok([]));
      await _openTrip(tester, server: server);

      await _openSheet(tester);

      expect(find.text(_vi.placeNoData('Đà Nẵng')), findsOneWidget);
    });

    for (final (name, failure, message) in <(String, Failure, String)>[
      ('lỗi', const ServerFailure(), _vi.stateErrorMessage),
      ('mất mạng', const OfflineFailure(), _vi.stateOfflineMessage),
    ]) {
      _test('$name: câu và "Thử lại" gọi tìm lại; ô tìm vẫn nhập được', (tester) async {
        final server = _Server()..searchReplies.add(() => Err(failure));
        await _openTrip(tester, server: server);
        await _openSheet(tester);

        expect(find.text(message), findsOneWidget);
        expect(tester.widget<TextField>(find.byType(TextField)).enabled, isNot(false));
        await _tap(tester, find.text(_vi.stateRetry));

        expect(server.searches, hasLength(2));
        expect(find.text('Biển Mỹ Khê'), findsOneWidget);
      });
    }
  });

  _test('TC-09: gõ "bien" ẩn chip, tìm mọi loại sau 300 ms; "zzz" không thấy kết quả', (tester) async {
    final server = await _openTrip(tester);
    await _openSheet(tester);

    await tester.enterText(find.byType(TextField), 'bi');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byType(TextField), ' bien ');
    await tester.pump(const Duration(milliseconds: 299));
    expect(server.searches, hasLength(1), reason: 'chưa ngừng gõ đủ 300 ms');
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(server.searches.last, (destinationId: _destId, type: null, q: 'bien'));
    expect(find.byType(AppChip), findsNothing);
    expect(find.text('Biển Mỹ Khê'), findsOneWidget);
    expect(find.text('Biển An Bàng'), findsOneWidget);
    expect(find.text('Cầu Rồng'), findsNothing);

    await _type(tester, 'zzz');
    expect(find.text(_vi.placeNotFound('Đà Nẵng')), findsOneWidget);

    await _tap(tester, find.byTooltip(_vi.placeSearchClear));
    expect(find.text(_vi.placeSuggestedAttraction), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });

  _test('TC-10: dòng nơi: đã có trong ngày, thiếu giờ, thiếu thời lượng, giá thiếu', (tester) async {
    await _openTrip(tester);
    await _openSheet(tester);

    Finder row(String name) => find.ancestor(of: find.text(name), matching: find.byType(InkWell)).last;
    Finder inRow(String name, String text) => find.descendant(of: row(name), matching: find.textContaining(text));

    expect(inRow('Chùa Linh Ứng', 'Đã có trong ngày 1'), findsOneWidget);
    expect(inRow('Biển Mỹ Khê', 'Mở cửa 07:00–17:30'), findsOneWidget);
    expect(inRow('Biển Mỹ Khê', '4.7 (29.436)'), findsOneWidget);
    expect(inRow('Biển An Bàng', _vi.placeNoOpeningHours), findsOneWidget);
    expect(inRow('Cầu Rồng', _vi.placeNoDuration), findsOneWidget);
    expect(inRow('Biển Mỹ Khê', _vi.placeNoDuration), findsNothing);

    await _tap(tester, find.widgetWithText(AppChip, _vi.placeChipLodging));
    expect(inRow('Khách sạn Sông Hàn', '450.000 đ một đêm'), findsOneWidget);
    expect(inRow('Nhà nghỉ Hoa Sen', _vi.notDetermined), findsOneWidget);
    expect(find.textContaining('0 đ một đêm'), findsOneWidget, reason: 'chỉ nơi có giá, không hiện 0 cho giá thiếu');
    expect(find.text(_vi.placeNoDuration), findsNothing);
  });

  _test('TC-12: thêm qua chữ "bien": báo, lịch có nơi mới, "Tìm gần đây" có "bien"', (tester) async {
    final server = await _openTrip(tester);
    await _openSheet(tester);
    await _type(tester, 'bien');

    await _addPlace(tester, 'Biển Mỹ Khê');

    expect(find.text(_added('25 thg 12')), findsOneWidget);
    expect(_sheet63m, findsNothing);
    expect(_sheet18, findsNothing);
    expect(find.text('Biển Mỹ Khê'), findsOneWidget);
    expect(server.count('PUT'), 1);

    await _snackGone(tester);
    await _openSheet(tester);
    expect(find.text(_vi.placeRecent), findsOneWidget);
    expect(find.widgetWithText(AppChip, 'bien'), findsOneWidget);
    await _tap(tester, find.widgetWithText(AppChip, 'bien'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Biển An Bàng'), findsOneWidget);

    await _tap(tester, find.byTooltip(_vi.placeSearchClear));
    await _tap(tester, find.text(_vi.placeRecentClear));
    expect(find.text(_vi.placeRecent), findsNothing);
  });

  _test('TC-13: gõ rồi đóng tấm không thêm: không nhớ chữ tìm; đóng RD-63m giữ chữ đang gõ', (tester) async {
    await _openTrip(tester);
    await _openSheet(tester);
    await _type(tester, 'bien');
    await _tap(tester, find.text('Biển Mỹ Khê'));
    await _closeTop(tester);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'bien');
    await _closeTop(tester);

    await _openSheet(tester);

    expect(find.text(_vi.placeRecent), findsNothing);
    expect(find.widgetWithText(AppChip, 'bien'), findsNothing);
  });

  _test('TC-33: "Tìm gần đây" riêng từng chuyến', (tester) async {
    await _openTrip(tester);
    await _openSheet(tester);
    await _type(tester, 'bien');
    await _addPlace(tester, 'Biển Mỹ Khê');
    await _snackGone(tester);
    await _tap(tester, find.byTooltip(L10n.back));

    await _tap(tester, find.text('Mở B'));
    await _openSheet(tester);
    expect(find.widgetWithText(AppChip, 'bien'), findsNothing);
    await _leaveTrip(tester);

    await _tap(tester, find.text('Mở A'));
    await _openSheet(tester);
    expect(find.widgetWithText(AppChip, 'bien'), findsOneWidget);
  });

  _test('TC-22, AC-11: thêm vào ngày 2 khi đang ở ngày 1: sang ngày 2, không khung xương, ngày 1 còn đủ', (
    tester,
  ) async {
    final server = await _openTrip(tester);
    await _openSheet(tester);
    await _tap(tester, find.text('Biển Mỹ Khê'));
    await _tap(tester, find.byKey(const ValueKey('schedule-day-1')));
    await _submit(tester);

    final draft = server.sent.single;
    expect(draft.version, 5);
    expect(draft.days.map((d) => d.date), [_d1, _d2]);
    expect(
      [for (final a in draft.days[0].activities) (a.id, a.placeId, a.startTime, a.endTime)],
      [('a-2', 'p-mq', 480, 540), ('a-1', 'p-lu', 540, 620)],
    );
    expect(
      [for (final a in draft.days[1].activities) (a.id, a.placeId, a.startTime, a.endTime)],
      [(null, 'p-mk', 540, 660)],
    );
    expect(find.byType(Skeleton), findsNothing);
    expect(find.text(_added('26 thg 12')), findsOneWidget);
    expect(find.text('Biển Mỹ Khê'), findsOneWidget);
    expect(find.text('Chùa Linh Ứng'), findsNothing);
    await _tap(tester, find.text('25 thg 12'));
    expect(find.text('Chùa Linh Ứng'), findsOneWidget);
    expect(find.text('Mì Quảng Bà Mua'), findsOneWidget);
  });

  _test('TC-23, AC-12: 409 → "Tải lại" → thêm lại gửi version mới, giữ nơi của máy khác và lựa chọn', (tester) async {
    final server = await _openTrip(tester);
    server.puts.add((_) {
      server.otherDevice();
      return _conflict;
    });
    await _openSheet(tester);
    await _tap(tester, find.text('Biển Mỹ Khê'));
    await _later(tester, 2);
    await _submit(tester);

    expect(find.text(_conflictText), findsOneWidget);
    expect(server.count('GET'), 1, reason: 'không tự đọc lại khi không còn lần lưu chưa rõ');
    await _tap(tester, find.text(L10n.reload));
    expect(find.text(_conflictText), findsNothing);
    expect(_start(tester), '11:00');
    await _submit(tester);

    expect(server.sent.last.version, 7);
    expect(server.sent.last.days[1].activities.map((a) => a.id), ['other']);
    expect(server.sent.last.days[0].activities.last.startTime, 660);
    expect(find.text(_added('25 thg 12')), findsOneWidget);
  });

  group('TC-24 · hết thời gian chờ rồi "Thử lại" nhận 409', () {
    Future<_Server> timedOut(WidgetTester tester, {required bool arrived}) async {
      final server = await _openTrip(tester);
      server.puts.add((draft) {
        if (arrived) server.apply(draft);
        return _timeout;
      });
      await _openSheet(tester);
      await _addPlace(tester, 'Biển Mỹ Khê');
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(_sheet63m, findsOneWidget);
      return server;
    }

    _test('(a) lịch đọc lại đã có: "Đã thêm vào {ngày}", tổng hai PUT', (tester) async {
      final server = await timedOut(tester, arrived: true);

      await _tap(tester, find.text(_vi.stateRetry));

      expect(find.text(_added('25 thg 12')), findsOneWidget);
      expect(_sheet63m, findsNothing);
      expect(server.count('PUT'), 2);
      expect(server.sent[1].version, server.sent[0].version);
      expect(server.countOf('p-mk'), 1);
    });

    _test('(b) chưa có, version lớn hơn: câu của máy chủ và "Tải lại"', (tester) async {
      final server = await timedOut(tester, arrived: false);
      server.otherDevice();

      await _tap(tester, find.text(_vi.stateRetry));

      expect(find.text(_conflictText), findsOneWidget);
      expect(find.text(L10n.reload), findsOneWidget);
      expect(server.count('PUT'), 2);
      expect(server.countOf('p-mk'), 0);
    });

    _test('(c) đọc lại lỗi: "Tải lại", không PUT thứ ba; đọc được thì báo đã thêm', (tester) async {
      final server = await timedOut(tester, arrived: true);
      server.loads.add(() => const Err(OfflineFailure()));

      await _tap(tester, find.text(_vi.stateRetry));
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(server.count('PUT'), 2);
      await _tap(tester, find.text(L10n.reload));

      expect(find.text(_added('25 thg 12')), findsOneWidget);
      expect(server.count('PUT'), 2);
      expect(server.countOf('p-mk'), 1);
    });
  });

  _test('TC-26: "Ghim vị trí", "Nhập thủ công", chip Tour, một ký tự: không PUT, không gọi mạng thừa', (
    tester,
  ) async {
    final server = await _openTrip(tester);
    await _openSheet(tester, menu: _vi.addMenuLodging);
    final before = server.calls.length;

    // TASK-166 (§10.1, Sang duyệt 29/12): chạm chỗ ở nay đổi được, kiểm ở TC-T166-10, 11.
    await _tap(tester, find.text(_vi.placePin));
    expect(find.text(_vi.placePinUnsupported), findsOneWidget);
    // TASK-033 (§10.1, Sang duyệt 26/12): nút này nay mở tấm "Nhập thủ công", không còn báo chưa hỗ trợ.
    await _tap(tester, find.byKey(const ValueKey('manual-footer')));
    expect(find.byKey(const ValueKey('manual-name')), findsOneWidget);
    await _tap(tester, find.text(_vi.manualBack));
    expect(server.calls.length, before);
    expect(_sheet18, findsOneWidget);
    expect(_sheet63m, findsNothing);

    await _tap(tester, find.widgetWithText(AppChip, _vi.placeChipTour));
    expect(find.text('Tour tại Đà Nẵng'), findsOneWidget);
    expect(find.text(_vi.placeNoData('Đà Nẵng')), findsOneWidget);
    await _type(tester, 'b');
    expect(find.text(_vi.placeSearchTooShort), findsOneWidget);
    expect(server.calls.length, before);
  });

  group('TASK-034 · tour ở RD-18', () {
    final row = find.byKey(const ValueKey('rd18-tour-t1'));
    Finder inRow(String text) => find.descendant(of: row, matching: find.text(text));

    _test('chip Tour: dòng tour có tên, giá, thời lượng, nhãn mẫu; chạm mở RD-19b, về còn chip Tour', (tester) async {
      final tours = FakeTourRepository(
        tours: [
          tourSummary('t1', destinationId: _destId, name: 'Cù Lao Chàm một ngày', priceVnd: 390000),
          tourSummary('t2', destinationId: _destId, priceVnd: null, durationMinutes: null, isSample: false),
        ],
        details: {'t1': tourDetail('t1', destinationId: _destId, name: 'Cù Lao Chàm một ngày')},
      );
      final server = await _openTrip(tester, tours: tours);
      await _openSheet(tester, menu: _vi.addMenuTour);
      final before = server.calls.length;

      expect(tours.calls, contains((destinationId: _destId, q: null, limit: 20, offset: 0)));
      expect(inRow('Cù Lao Chàm một ngày'), findsOneWidget);
      expect(inRow('390.000 đ · 4 giờ'), findsOneWidget);
      expect(inRow('Dữ liệu mẫu'), findsOneWidget);
      final second = find.byKey(const ValueKey('rd18-tour-t2'));
      Finder inSecond(String text) => find.descendant(of: second, matching: find.text(text));
      expect(inSecond('Giá: chưa xác định · Thời lượng: chưa xác định'), findsOneWidget);
      expect(inSecond('Dữ liệu mẫu'), findsNothing);
      expect(find.text(_vi.placeNoData('Đà Nẵng')), findsNothing);

      await _tap(tester, row);
      expect(tester.widget<TourDetailScreen>(find.byType(TourDetailScreen)).tourId, 't1');
      expect(find.text('Đà Nẵng'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel(L10n.back));
      expect(row, findsOneWidget);
      expect(tester.widget<AppChip>(find.widgetWithText(AppChip, _vi.placeChipTour)).selected, isTrue);
      expect(server.calls.length, before, reason: 'chạm tour không ghi vào lịch');
    });

    _test('chip Tour: đọc lỗi thì có Thử lại', (tester) async {
      final tours = FakeTourRepository(tours: [tourSummary('t1', destinationId: _destId)])
        ..failure = const OfflineFailure();
      await _openTrip(tester, tours: tours);
      await _openSheet(tester, menu: _vi.addMenuTour);
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);

      tours.failure = null;
      await _tap(tester, find.text('Thử lại'));
      expect(row, findsOneWidget);
    });

    _test('gõ để tìm: tour khớp tên nằm sau các nơi, mở tour rồi về vẫn còn chữ', (tester) async {
      final tours = FakeTourRepository(
        tours: [tourSummary('t1', destinationId: _destId, name: 'Lặn biển Cù Lao Chàm')],
        details: {'t1': tourDetail('t1', destinationId: _destId)},
      );
      await _openTrip(tester, tours: tours);
      await _openSheet(tester);
      await _type(tester, 'biển');

      expect(tours.calls.last, (destinationId: _destId, q: 'biển', limit: 20, offset: 0));
      expect(tester.getTopLeft(row).dy, greaterThan(tester.getTopLeft(find.text('Biển An Bàng')).dy));

      await _tap(tester, row);
      expect(find.byType(TourDetailScreen), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel(L10n.back));
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'biển');
      expect(row, findsOneWidget);
    });

    _test('gõ để tìm: chỉ tour khớp thì hiện tour, không báo "không tìm thấy"; tour đọc lỗi thì danh sách nơi còn nguyên', (
      tester,
    ) async {
      final tours = FakeTourRepository(tours: [tourSummary('t1', destinationId: _destId, name: 'Thác Datanla')]);
      await _openTrip(tester, tours: tours);
      await _openSheet(tester);
      await _type(tester, 'thác');
      expect(row, findsOneWidget);
      expect(find.text(_vi.placeNotFound('Đà Nẵng')), findsNothing);

      tours.failure = const ServerFailure();
      await _type(tester, 'biển');
      expect(find.text('Biển An Bàng'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
      await _type(tester, 'zzz');
      expect(find.text(_vi.placeNotFound('Đà Nẵng')), findsOneWidget);
    });
  });

  group('TC-27 · chuyến cục bộ và phương án đang xem giữ tấm cũ', () {
    PlanningJob job(AppState state) {
      final draft = TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: DateTime(2026, 12, 20),
        end: DateTime(2026, 12, 21),
        people: 2,
      );
      return PlanningJob(draft: draft, trip: state.addTrip(draft))
        ..options = samplePlan(draft)
        ..done = true;
    }

    _test('chuyến cục bộ đã lưu: mở tấm cũ', (tester) async {
      final server = _Server();
      final state = AppState();
      final local = job(state);
      state.savePlan(local.trip, local.options.first);
      await tester.pumpWidget(_app(server, ItineraryScreen(trip: local.trip), state: state));

      await _tap(tester, find.byTooltip(_vi.itineraryAddToDay(1)));

      expect(find.text('Cà phê ven sông'), findsOneWidget);
      expect(server.calls, isEmpty);
    });

    _test('phương án của máy chủ (RD-63e) không có nút cộng (BUG-051)', (tester) async {
      final server = _Server();
      final state = AppState();
      await tester.pumpWidget(
        _app(server, DetailScreen(job: job(state), optionIndex: 0, onChoose: () {}), state: state),
      );

      await tester.pumpAndSettle();

      expect(find.byTooltip(_vi.itineraryAddToDay(1)), findsNothing);
      expect(server.calls, isEmpty);
    });
  });

  group('TC-29 · còn lần lưu chưa rõ lúc 09:00, bấm "Thêm vào chuyến đi" lần nữa', () {
    /// Ngày 2 trống nên giờ mặc định 09:00; lần gửi đầu không nhận được câu trả lời.
    Future<_Server> timedOut(WidgetTester tester) async {
      final server = await _openTrip(tester);
      server.puts.add((_) => _timeout);
      await _openSheet(tester);
      await _tap(tester, find.text('Biển Mỹ Khê'));
      await _tap(tester, find.byKey(const ValueKey('schedule-day-1')));
      await _submit(tester);
      expect(server.sent.single.days[1].activities.single.startTime, 540);
      return server;
    }

    /// Bấm thêm với lần đọc bị giữ lại: nút bận và chưa có `PUT` nào tới khi đọc xong.
    Future<void> submitHeld(WidgetTester tester, _Server server) async {
      final gate = Completer<void>();
      final puts = server.count('PUT');
      server.loads.insert(0, () async {
        await gate.future;
        return Ok(server.current);
      });
      await tester.ensureVisible(_submitButton);
      await tester.pumpAndSettle();
      await tester.tap(_submitButton);
      await tester.pump();
      expect(tester.widget<AppButton>(_submitButton).busy, isTrue);
      expect(server.count('PUT'), puts);
      gate.complete();
      await tester.pumpAndSettle();
    }

    _test('(a) đổi sang 10:00, lịch đã có 09:00: một PUT, câu nêu nơi, ngày, giờ', (tester) async {
      final server = await timedOut(tester);
      server.apply(server.sent.first);
      await _later(tester, 4);

      await submitHeld(tester, server);

      expect(server.count('PUT'), 1);
      expect(find.text(_addedEarlier('Biển Mỹ Khê', '26 thg 12', '09:00')), findsOneWidget);
      expect(_sheet63m, findsNothing);
      expect(_sheet18, findsNothing);
      expect(server.countOf('p-mk'), 1);
    });

    _test('(b) đổi sang 10:00, chưa có, version 6: gửi 10:00 với version 6', (tester) async {
      final server = await timedOut(tester);
      server.otherDevice(version: 6);
      await _later(tester, 4);

      await submitHeld(tester, server);

      expect(server.count('PUT'), 2);
      expect(server.sent.last.version, 6);
      expect(server.sent.last.days[1].activities.last.startTime, 600);
      expect(find.text(_added('26 thg 12')), findsOneWidget);
      expect(server.countOf('p-mk'), 1);
    });

    _test('(c) đổi sang 10:00, PUT nhận 409 vì lần cũ tới muộn: đọc lại, không gửi nữa', (tester) async {
      final server = await timedOut(tester);
      server.puts.add((_) {
        server.apply(server.sent.first);
        return _conflict;
      });
      await _later(tester, 4);

      await submitHeld(tester, server);

      expect(server.count('PUT'), 2);
      expect(find.text(_addedEarlier('Biển Mỹ Khê', '26 thg 12', '09:00')), findsOneWidget);
      expect(server.countOf('p-mk'), 1);
    });

    _test('(d) giữ 09:00, lịch đã có: một PUT, "Đã thêm vào {ngày}"', (tester) async {
      final server = await timedOut(tester);
      server.apply(server.sent.first);

      await submitHeld(tester, server);

      expect(server.count('PUT'), 1);
      expect(find.text(_added('26 thg 12')), findsOneWidget);
      expect(server.countOf('p-mk'), 1);
    });

    _test('(e) giữ 09:00, chưa có, version 5: gửi lại cùng version', (tester) async {
      final server = await timedOut(tester);

      await submitHeld(tester, server);

      expect(server.count('PUT'), 2);
      expect([for (final d in server.sent) d.version], [5, 5]);
      expect(find.text(_added('26 thg 12')), findsOneWidget);
      expect(server.countOf('p-mk'), 1);
    });
  });

  group('TC-30 · đóng tấm khi lần lưu chưa rõ', () {
    final unclear = find.text(_vi.itineraryAddUnclear('Biển Mỹ Khê'));

    Future<_Server> timedOut(WidgetTester tester, {required bool arrived}) async {
      final server = await _openTrip(tester);
      server.puts.add((draft) {
        if (arrived) server.apply(draft);
        return _timeout;
      });
      await _openSheet(tester);
      await _addPlace(tester, 'Biển Mỹ Khê');
      return server;
    }

    _test('(a) đọc lại đã có: đóng cả hai tấm, "Đã thêm vào {ngày}"', (tester) async {
      final server = await timedOut(tester, arrived: true);

      await _closeTop(tester);

      expect(find.text(_added('25 thg 12')), findsOneWidget);
      expect(_sheet18, findsNothing);
      expect(server.count('PUT'), 1);
      expect(server.countOf('p-mk'), 1);
    });

    _test('(b) đọc lại lỗi: snackbar kèm "Tải lại"; thêm lại thấy đã có', (tester) async {
      final server = await timedOut(tester, arrived: true);
      server.loads.add(() => const Err(OfflineFailure()));

      await _closeTop(tester);
      expect(unclear, findsOneWidget);
      expect(find.widgetWithText(SnackBarAction, L10n.reload), findsOneWidget);
      expect(_sheet18, findsOneWidget);
      await _addPlace(tester, 'Biển Mỹ Khê');

      expect(find.text(_added('25 thg 12')), findsOneWidget);
      expect(server.count('PUT'), 1);
      expect(server.countOf('p-mk'), 1);
    });

    _test('(b) "Tải lại" trên snackbar đọc được thì đóng tấm và báo đã thêm', (tester) async {
      final server = await timedOut(tester, arrived: true);
      server.loads.add(() => const Err(OfflineFailure()));
      await _closeTop(tester);

      await _tap(tester, find.widgetWithText(SnackBarAction, L10n.reload));

      expect(find.text(_added('25 thg 12')), findsOneWidget);
      expect(_sheet18, findsNothing);
      expect(server.count('PUT'), 1);
    });

    _test('(c) rời RD-63 rồi mở lại: báo nơi, ngày, giờ đúng một lần', (tester) async {
      final server = await timedOut(tester, arrived: true);
      server.loads.add(() => const Err(OfflineFailure()));
      await _closeTop(tester);
      await _leaveTrip(tester);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Mở A'));
      final message = find.text(_addedEarlier('Biển Mỹ Khê', '25 thg 12', '10:30'));
      expect(message, findsOneWidget);
      await _tap(tester, find.byTooltip(L10n.back));
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Mở A'));

      expect(message, findsNothing);
      expect(server.count('PUT'), 1);
      expect(server.countOf('p-mk'), 1);
    });

    _test('(d) mở lại chưa thấy (version bằng): không báo; bấm thêm thì đối chiếu trước', (tester) async {
      final server = await timedOut(tester, arrived: false);
      server.loads.add(() => const Err(OfflineFailure()));
      await _closeTop(tester);
      await _leaveTrip(tester);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Mở A'));
      expect(find.textContaining('đã được thêm'), findsNothing);

      await _openSheet(tester);
      await _tap(tester, find.text('Biển Mỹ Khê'));
      server.apply(server.sent.first);
      await _submit(tester);

      expect(find.text(_added('25 thg 12')), findsOneWidget);
      expect(server.count('PUT'), 1);
      expect(server.countOf('p-mk'), 1);
    });
  });

  group('TC-30 · đóng luôn tấm RD-18 trước khi đối chiếu xong', () {
    /// Hết thời gian chờ, đóng RD-63m với lần đọc bị giữ, đóng tiếp RD-18 rồi mới cho lần đọc trả [reply].
    Future<_Server> closedBoth(WidgetTester tester, Result<Itinerary> Function(_Server) reply) async {
      final server = await _openTrip(tester);
      server.puts.add((draft) {
        server.apply(draft);
        return _timeout;
      });
      await _openSheet(tester);
      await _addPlace(tester, 'Biển Mỹ Khê');
      final gate = Completer<void>();
      server.loads.add(() async {
        await gate.future;
        return reply(server);
      });
      await _closeTop(tester);
      await _closeTop(tester);
      expect(_sheet18, findsNothing);
      gate.complete();
      await tester.pumpAndSettle();
      return server;
    }

    final added = find.text(_addedEarlier('Biển Mỹ Khê', '25 thg 12', '10:30'));

    _test('đọc được: RD-63 báo nơi, ngày, giờ', (tester) async {
      final server = await closedBoth(tester, (s) => Ok(s.current));

      expect(added, findsOneWidget);
      expect(server.count('PUT'), 1);
    });

    _test('đọc lỗi: RD-63 báo chưa rõ kèm "Tải lại"; bấm thì báo đã thêm', (tester) async {
      final server = await closedBoth(tester, (_) => const Err(OfflineFailure()));
      expect(find.text(_vi.itineraryAddUnclear('Biển Mỹ Khê')), findsOneWidget);

      await _tap(tester, find.widgetWithText(SnackBarAction, L10n.reload));

      expect(added, findsOneWidget);
      expect(server.count('PUT'), 1);
      expect(server.countOf('p-mk'), 1);
    });
  });

  group('TC-32 · "Tải lại" sau 409 khi RD-63 đang ở ngày 2', () {
    Future<_Server> conflicted(WidgetTester tester) async {
      final server = await _openTrip(tester);
      server.puts.add((_) => _conflict);
      await _tap(tester, find.text('26 thg 12'));
      await _openSheet(tester, day: 2);
      await _tap(tester, find.text('Biển Mỹ Khê'));
      await _later(tester, 1);
      await _submit(tester);
      return server;
    }

    _test('(a) mất mạng: banner, lịch cũ, vẫn ngày 2, lựa chọn còn, màn không báo snackbar', (tester) async {
      final server = await conflicted(tester);
      server.loads.add(() => const Err(OfflineFailure()));

      await _tap(tester, find.text(L10n.reload));

      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text(L10n.reload), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(_start(tester), '09:15');
      await _closeTop(tester);
      await _closeTop(tester);
      expect(find.byTooltip(_vi.itineraryAddToDay(2)), findsOneWidget);
    });

    _test('(b) TRIP_NOT_FOUND: đóng tấm, "Không tìm thấy chuyến đi."', (tester) async {
      final server = await conflicted(tester);
      server.loads.add(() => const Err(ApiFailure(code: 'TRIP_NOT_FOUND')));

      await _tap(tester, find.text(L10n.reload));

      expect(_sheet63m, findsNothing);
      expect(_sheet18, findsNothing);
      expect(find.text(_vi.tripNotFound), findsOneWidget);
    });

    _test('(c) ITINERARY_NOT_FOUND: đóng tấm, khối chưa có lịch', (tester) async {
      final server = await conflicted(tester);
      server.loads.add(() => const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND')));

      await _tap(tester, find.text(L10n.reload));

      expect(_sheet63m, findsNothing);
      expect(_sheet18, findsNothing);
      expect(find.text(L10n.tripIdle), findsOneWidget);
    });
  });

  _test('AC-22: PUT trả TRIP_NOT_FOUND → đọc lại rồi đóng tấm', (tester) async {
    final server = await _openTrip(tester);
    server.puts.add((_) => const Err(ApiFailure(code: 'TRIP_NOT_FOUND')));
    server.loads.add(() => const Err(ApiFailure(code: 'TRIP_NOT_FOUND')));
    await _openSheet(tester);

    await _addPlace(tester, 'Biển Mỹ Khê');

    expect(_sheet63m, findsNothing);
    expect(_sheet18, findsNothing);
    expect(find.text(_vi.tripNotFound), findsOneWidget);
  });

  _test('TC-34, AC-25: ITINERARY_PLACE_NOT_ALLOWED: câu của máy chủ, không "Thử lại", không còn chưa rõ', (
    tester,
  ) async {
    const message = 'Địa điểm không thuộc điểm đến của chuyến đi.';
    final server = await _openTrip(tester);
    server.puts.add(
      (_) => const Err(
        ApiFailure(
          code: 'ITINERARY_VALIDATION_FAILED',
          messageVi: 'Chỉnh sửa chưa hợp lệ.',
          fieldErrors: [FieldError(field: 'days[0]', code: 'ITINERARY_PLACE_NOT_ALLOWED', messageVi: message)],
        ),
      ),
    );
    await _openSheet(tester);

    await _addPlace(tester, 'Biển Mỹ Khê');

    expect(find.text(message), findsOneWidget);
    expect(find.text(_vi.stateRetry), findsNothing);
    expect(find.text(L10n.reload), findsNothing);
    expect(_start(tester), '10:30');
    await _closeTop(tester);
    expect(server.count('GET'), 1, reason: 'đóng tấm không đọc lại khi không còn lần lưu chưa rõ');
    expect(server.current.version, 5);
  });

  _test('§7: ITINERARY_DAYS_MISMATCH → câu của trường và "Tải lại"', (tester) async {
    final server = await _openTrip(tester);
    server.puts.add(
      (_) => const Err(
        ApiFailure(
          code: 'ITINERARY_VALIDATION_FAILED',
          fieldErrors: [FieldError(field: 'days', code: 'ITINERARY_DAYS_MISMATCH', messageVi: 'Danh sách ngày lệch.')],
        ),
      ),
    );
    await _openSheet(tester);

    await _addPlace(tester, 'Biển Mỹ Khê');

    expect(find.text('Danh sách ngày lệch.'), findsOneWidget);
    expect(find.text(L10n.reload), findsOneWidget);
  });

  _test('§4 đang thêm: nút bận, không đóng được tấm', (tester) async {
    final gate = Completer<Result<Itinerary>>();
    final server = await _openTrip(tester);
    server.puts.add((_) => gate.future);
    await _openSheet(tester);
    await _tap(tester, find.text('Biển Mỹ Khê'));

    await tester.tap(_submitButton);
    await tester.pump();
    expect(tester.widget<AppButton>(_submitButton).busy, isTrue);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    await tester.tapAt(const Offset(10, 10));
    await tester.pump(const Duration(seconds: 1));

    expect(_sheet63m, findsOneWidget);
    gate.complete(server.apply(server.sent.single));
    await tester.pumpAndSettle();
    expect(find.text(_added('25 thg 12')), findsOneWidget);
    expect(server.count('PUT'), 1);
  });

  group('TC-35 · thêm nơi B khi lần lưu nơi A chưa rõ', () {
    /// A hết thời gian chờ; đóng RD-63m thì app đọc lại theo [closeRead] rồi người dùng chọn B.
    Future<_Server> timedOutA(WidgetTester tester, {void Function(_Server)? closeRead}) async {
      final server = await _openTrip(tester);
      server.puts.add((_) => _timeout);
      await _openSheet(tester);
      await _addPlace(tester, 'Biển Mỹ Khê');
      closeRead?.call(server);
      await _closeTop(tester);
      return server;
    }

    Future<void> addB(WidgetTester tester) => _addPlace(tester, 'Biển An Bàng');

    _test('(a) đọc lại đã có A: B gửi trên lịch vừa đọc, lịch có một A, một B', (tester) async {
      final server = await timedOutA(tester, closeRead: (s) => s.apply(s.sent.first));
      expect(find.text(_added('25 thg 12')), findsOneWidget);
      await _snackGone(tester);
      await _openSheet(tester);

      await addB(tester);

      expect(server.count('PUT'), 2);
      expect(server.sent.last.version, 6);
      expect(_newActivities(server.sent.last), ['p-ab']);
      expect((server.countOf('p-mk'), server.countOf('p-ab')), (1, 1));
      expect(find.text(_added('25 thg 12')), findsOneWidget);
    });

    _test('(a) A tới muộn, lần đọc lúc bấm thêm B mới thấy: gửi B trên lịch vừa đọc, chỉ báo B', (tester) async {
      final server = await timedOutA(tester);
      server.apply(server.sent.first);

      await addB(tester);

      expect(server.count('PUT'), 2);
      expect(server.sent.last.version, 6);
      expect(_newActivities(server.sent.last), ['p-ab']);
      expect((server.countOf('p-mk'), server.countOf('p-ab')), (1, 1));
      expect(find.text(_added('25 thg 12')), findsOneWidget);
      expect(find.textContaining('đã được thêm'), findsNothing);
      expect(_sheet18, findsNothing);
    });

    _test('(b) chưa có A, version lớn hơn: B gửi trên lịch vừa đọc', (tester) async {
      final server = await timedOutA(tester, closeRead: (s) => s.otherDevice(version: 6));

      await addB(tester);

      expect(server.count('PUT'), 2);
      expect(server.sent.last.version, 6);
      expect(_newActivities(server.sent.last), ['p-ab']);
      expect(server.countOf('p-mk'), 0);
      expect(find.text(_added('25 thg 12')), findsOneWidget);
    });

    _test('(c) đọc lại lỗi mạng: một PUT, banner và "Tải lại"', (tester) async {
      final server = await timedOutA(
        tester,
        closeRead: (s) => s.loads.addAll([() => const Err(OfflineFailure()), () => const Err(OfflineFailure())]),
      );

      await addB(tester);

      expect(server.count('PUT'), 1);
      expect(_sheet63m, findsOneWidget);
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.widgetWithText(TextButton, L10n.reload), findsOneWidget);
    });

    _test('(d) B nhận 409, đọc lại đã có A: câu của máy chủ và "Tải lại", không tự gửi lại B', (tester) async {
      final server = await timedOutA(tester);
      server.puts.add((draft) {
        server.apply(server.sent.first);
        return server.apply(draft);
      });

      await addB(tester);

      expect(server.count('PUT'), 2);
      expect(find.text(_conflictText), findsOneWidget);
      expect(find.text(L10n.reload), findsWidgets);
      expect(_sheet63m, findsOneWidget);
      expect(find.descendant(of: _sheet63m, matching: find.text('Biển An Bàng')), findsOneWidget);
      expect((server.countOf('p-mk'), server.countOf('p-ab')), (1, 0));
    });
  });

  group('review · lần lưu đã vào lịch mà người dùng chưa được báo', () {
    const name = 'Biển Mỹ Khê';
    final added = find.text(_added('25 thg 12'));
    final addedEarlier = find.text(_addedEarlier(name, '25 thg 12', '10:30'));

    /// Máy chủ đã nhận, app hết giờ chờ; đóng RD-63m khi lần đọc đối chiếu còn chạy. Trả hàm cho lần đọc xong.
    Future<(_Server, Future<void> Function())> closedWhileReading(WidgetTester tester) async {
      final server = await _openTrip(tester);
      server.puts.add((draft) {
        server.apply(draft);
        return _timeout;
      });
      await _openSheet(tester);
      await _addPlace(tester, name);
      final gate = Completer<void>();
      server.loads.add(() async {
        await gate.future;
        return Ok(server.current);
      });
      await _closeTop(tester);
      return (
        server,
        () async {
          gate.complete();
          await tester.pumpAndSettle();
        },
      );
    }

    Future<void> openPlace(WidgetTester tester, String place) => _tap(tester, find.text(place).last);

    void expectAddedOnce(_Server server) {
      expect(server.count('PUT'), 1);
      expect(server.countOf('p-mk'), 1);
      expect(_sheet63m, findsNothing);
      expect(_sheet18, findsNothing);
    }

    _test('mở lại đúng nơi trong lúc đọc rồi bấm thêm: không gửi lần hai; đã báo rồi thì thêm được', (tester) async {
      final (server, finishReading) = await closedWhileReading(tester);
      await openPlace(tester, name);
      await finishReading();

      await _submit(tester);

      expectAddedOnce(server);
      expect(added, findsOneWidget);

      await _snackGone(tester);
      await _openSheet(tester);
      await _addPlace(tester, name);
      expect(server.count('PUT'), 2);
      expect(server.countOf('p-mk'), 2);
    });

    _test('đóng cả RD-18, mở lại từ nút cộng, chọn lại nơi đó: không gửi lần hai', (tester) async {
      final (server, finishReading) = await closedWhileReading(tester);
      await _closeTop(tester);
      await _openSheet(tester);
      await openPlace(tester, name);
      await finishReading();

      await _submit(tester);

      expectAddedOnce(server);
      expect(added, findsOneWidget);
    });

    _test('đọc xong khi đang xem tấm nơi khác rồi mới chọn lại: báo giờ đã thêm, không gửi lần hai', (tester) async {
      final (server, finishReading) = await closedWhileReading(tester);
      await openPlace(tester, 'Biển An Bàng');
      await finishReading();
      await _closeTop(tester);

      await _addPlace(tester, name);

      expectAddedOnce(server);
      expect(addedEarlier, findsOneWidget);
    });

    _test('AC-21: mở nơi khác trong lúc đọc rồi đóng hết: RD-63 vẫn báo đúng một lần', (tester) async {
      final (server, finishReading) = await closedWhileReading(tester);
      await openPlace(tester, 'Biển An Bàng');
      await finishReading();
      await _closeTop(tester);
      await _closeTop(tester);

      expect(addedEarlier, findsOneWidget);
      expect(server.count('PUT'), 1);
      await _snackGone(tester);
      await _openSheet(tester);
      await _closeTop(tester);
      expect(addedEarlier, findsNothing);
    });

    _test('đóng tấm lúc đang đối chiếu trước khi thêm nơi B: không PUT', (tester) async {
      final server = await _openTrip(tester);
      server.puts.add((_) => _timeout);
      await _openSheet(tester);
      await _addPlace(tester, name);
      await _closeTop(tester);
      final gate = Completer<void>();
      server.loads.add(() async {
        await gate.future;
        return Ok(server.current);
      });
      await openPlace(tester, 'Biển An Bàng');
      await tester.tap(_submitButton);
      await tester.pump();
      expect(tester.widget<AppButton>(_submitButton).busy, isTrue);

      // Nút bận có vòng quay nên không `pumpAndSettle` được khi tấm còn mở.
      await tester.tap(find.byTooltip(_vi.placeSheetClose).last);
      await tester.pumpAndSettle();
      expect(_sheet63m, findsNothing);
      gate.complete();
      await tester.pumpAndSettle();

      expect(server.count('PUT'), 1);
      expect(server.countOf('p-ab'), 0);
    });

    _test('"Thử lại" nhận 4xx khác 409 mà lần trước đã vào: đọc lại, báo đã thêm', (tester) async {
      final server = await _openTrip(tester);
      server.puts.add((draft) {
        server.apply(draft);
        return _timeout;
      });
      server.puts.add(
        (_) => const Err(ApiFailure(code: 'ITINERARY_VALIDATION_FAILED', messageVi: 'Chỉnh sửa chưa hợp lệ.')),
      );
      await _openSheet(tester);
      await _addPlace(tester, name);

      await _tap(tester, find.text(_vi.stateRetry));

      expect(added, findsOneWidget);
      expect(_sheet63m, findsNothing);
      expect(server.countOf('p-mk'), 1);
    });

    _test('"Thử lại" khi lần đọc khác đã thấy trong lịch: không gửi nữa', (tester) async {
      final server = await _openTrip(tester);
      server.puts.add((draft) {
        server.apply(draft);
        return _timeout;
      });
      await _openSheet(tester);
      await _addPlace(tester, name);
      final container = ProviderScope.containerOf(tester.element(_sheet63m));
      await container.read(savedItineraryProvider(_tripA).notifier).reload();
      await tester.pumpAndSettle();

      await _tap(tester, find.text(_vi.stateRetry));

      expectAddedOnce(server);
      expect(added, findsOneWidget);
    });

    _test('"Chưa rõ" cũ không hiện khi lần mở sau đã đối chiếu xong', (tester) async {
      final server = await _openTrip(tester);
      server.puts.add((_) => _timeout);
      await _openSheet(tester);
      await _addPlace(tester, name);
      final gate = Completer<void>();
      server.loads.add(() async {
        await gate.future;
        return const Err(OfflineFailure());
      });
      await _closeTop(tester);
      await _closeTop(tester);
      await _tap(tester, find.byTooltip(L10n.back));
      gate.complete();
      await tester.pumpAndSettle();
      server.otherDevice();

      await _tap(tester, find.text('Mở A'));

      expect(find.text(_vi.itineraryAddUnclear(name)), findsNothing);
      expect(find.textContaining('đã được thêm'), findsNothing);
    });
  });

  _test('điểm đánh giá viết một số lẻ như nơi khác', (tester) async {
    final server = _Server()
      ..searchReplies.add(() => Ok([_place('p-x', 'Đỉnh Bàn Cờ', rating: 4.66, ratingCount: 1200)]));
    await _openTrip(tester, server: server);

    await _openSheet(tester);

    expect(find.text('4.7 (1.200)'), findsOneWidget);
  });

  _test('rule 04: chữ 1.3 trên 360×640 không tràn; dòng nơi, chip, nút chân ≥ 48dp', size: const Size(1080, 1920), (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _openTrip(tester);
    await _tap(tester, find.byTooltip(_vi.itineraryAddToDay(1)));
    final item = find.ancestor(of: find.text(_vi.addMenuLodging), matching: find.byType(InkWell)).first;
    expect(tester.getSize(item).height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
    await _tap(tester, find.text(_vi.addMenuAttraction));

    for (final finder in [
      find.widgetWithText(AppChip, _vi.placeChipAttraction),
      find.ancestor(of: find.text('Biển Mỹ Khê'), matching: find.byType(InkWell)).first,
      find.widgetWithText(AppButton, _vi.placePin),
      find.widgetWithText(AppButton, _vi.placeManual),
    ]) {
      expect(tester.getSize(finder).height, greaterThanOrEqualTo(48), reason: '$finder');
    }
    expect(tester.takeException(), isNull);
  });

  group('TASK-166 · đổi chỗ ở từ RD-18', () {
    const destB = '01900000-0000-7000-8000-000000000003';
    const notChangeable = 'Điểm đến này chưa đổi được chỗ ở.';
    const current = 'Đang chọn';

    /// Điểm đến đang có Khách sạn Sông Hàn (đang dùng), rồi hai chỗ không có trong kết quả tìm.
    _Server withRooms([Map<String, List<StayChoice>>? lodging]) {
      final server = _Server();
      return server
        ..current = _withLodging(server.current, lodging ?? {_destId: _rooms(['p-ks1', 'p-ks8', 'p-ks9'])});
    }

    List<List<Object>> sentLodging(_Server server) => [
      for (final l in server.sent.single.lodgingOptions!) [l.destinationId, l.placeIds],
    ];

    for (final (name, menu, query) in [
      ('chip Chỗ ở: chạm chỗ ngoài danh sách', _vi.addMenuLodging, null),
      ('gõ tên rồi chạm kết quả là chỗ ở', _vi.addMenuAttraction, 'hoa sen'),
    ]) {
      _test('TC-T166-10: $name: đóng tấm, chỗ đó đứng đầu, báo kèm Hoàn tác', (tester) async {
        final server = await _openTrip(tester, server: withRooms());
        await _openSheet(tester, menu: menu);
        if (query != null) await _type(tester, query);

        await _tap(tester, find.text('Nhà nghỉ Hoa Sen'));

        expect(_sheet18, findsNothing);
        expect(_sheet63m, findsNothing);
        expect(server.count('PUT'), 1);
        expect(sentLodging(server), [
          [_destId, ['p-ks2', 'p-ks1', 'p-ks8']],
        ]);
        expect(_newActivities(server.sent.single), isEmpty);
        expect(server.countOf('p-mq') + server.countOf('p-lu'), 2);
        expect(find.text('Đã đổi chỗ ở sang Nhà nghỉ Hoa Sen'), findsOneWidget);
        expect(find.text('Nhà nghỉ Hoa Sen'), findsOneWidget, reason: 'dòng "Đêm" của ngày 1');

        await _tap(tester, find.text(L10n.undo));
        expect(
          [for (final l in server.sent.last.lodgingOptions!) [l.destinationId, l.placeIds]],
          [
            [_destId, ['p-ks1', 'p-ks8', 'p-ks9']],
          ],
        );
        expect(find.text('Khách sạn Sông Hàn'), findsOneWidget);
      }, size: const Size(2400, 3000));
    }

    _test('TC-T166-10: mở từ ngày cuối: đổi chỗ ở của điểm đến ngày đó, không đụng điểm đến kia', (tester) async {
      final server = _Server();
      final base = server.current;
      server.current = _withLodging(
        base,
        {_destId: _rooms(['p-ks8']), destB: _rooms(['p-ks1'])},
        days: [
          base.days[0],
          ItineraryDay(date: _d2, dayIndex: 2, destinationId: destB, activities: const [], legs: const []),
        ],
      );
      await _openTrip(tester, server: server);
      await _tap(tester, find.text('26 thg 12'));
      await _openSheet(tester, day: 2, menu: _vi.addMenuLodging);

      await _tap(tester, find.text('Nhà nghỉ Hoa Sen'));

      expect(sentLodging(server), [
        [destB, ['p-ks2', 'p-ks1']],
      ]);
      expect(find.text('Đã đổi chỗ ở sang Nhà nghỉ Hoa Sen'), findsOneWidget);
      expect(find.text(L10n.undo), findsOneWidget);
    });

    _test('điểm đến có mục mà danh sách rỗng: chọn được', (tester) async {
      final server = await _openTrip(tester, server: withRooms({_destId: const []}));
      await _openSheet(tester, menu: _vi.addMenuLodging);
      expect(find.text(current), findsNothing);

      await _tap(tester, find.text('Nhà nghỉ Hoa Sen'));

      expect(sentLodging(server), [
        [_destId, ['p-ks2']],
      ]);
    });

    _test('TC-T166-11: chỗ đang dùng ghi "Đang chọn", chạm không làm gì', (tester) async {
      final server = await _openTrip(tester, server: withRooms());
      await _openSheet(tester, menu: _vi.addMenuLodging);
      final before = server.calls.length;

      expect(find.text(current), findsOneWidget);
      final row = find.ancestor(of: find.text(current), matching: find.byType(InkWell)).first;
      expect(find.descendant(of: row, matching: find.text('Khách sạn Sông Hàn')), findsOneWidget);
      expect(find.descendant(of: row, matching: find.byIcon(Icons.chevron_right)), findsNothing);
      await tester.tap(row);
      await tester.pumpAndSettle();

      expect(_sheet18, findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(server.calls.length, before);
    });

    _test('rule 04: chữ 1.3 trên 360×640, dòng "Đang chọn" không tràn, ≥ 48dp', size: const Size(1080, 1920), (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openTrip(tester, server: withRooms());
      await _openSheet(tester, menu: _vi.addMenuLodging);

      final row = find.ancestor(of: find.text(current), matching: find.byType(InkWell)).first;
      expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });

    _test('TC-T166-11: điểm đến không có mục chỗ ở: báo chưa đổi được, tấm còn mở, không gửi', (tester) async {
      final server = await _openTrip(tester);
      await _openSheet(tester, menu: _vi.addMenuLodging);

      await _tap(tester, find.text('Khách sạn Sông Hàn'));

      expect(find.text(notChangeable), findsOneWidget);
      expect(_sheet18, findsOneWidget);
      expect(server.count('PUT'), 0);
    });

    _test('TC-T166-12: đang tải chỗ ở: khung xương', (tester) async {
      final gate = Completer<Result<List<ActivityPlace>>>();
      await _openTrip(tester, server: withRooms()..searchReplies.add(() => gate.future));
      await _tap(tester, find.byTooltip(_vi.itineraryAddToDay(1)));
      await tester.tap(find.text(_vi.addMenuLodging));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(Skeleton), findsOneWidget);
      gate.complete(const Ok([]));
      await tester.pumpAndSettle();
      expect(find.text(_vi.placeNoData('Đà Nẵng')), findsOneWidget, reason: 'không có chỗ ở');
    });

    for (final (name, failure, message) in <(String, Failure, String)>[
      ('lỗi', const ServerFailure(), _vi.stateErrorMessage),
      ('mất mạng', const OfflineFailure(), _vi.stateOfflineMessage),
    ]) {
      _test('TC-T166-12: $name khi tìm chỗ ở: "Thử lại" đọc lại', (tester) async {
        final server = withRooms()..searchReplies.add(() => Err(failure));
        await _openTrip(tester, server: server);
        await _openSheet(tester, menu: _vi.addMenuLodging);

        expect(find.text(message), findsOneWidget);
        await _tap(tester, find.text(_vi.stateRetry));
        expect(find.text('Nhà nghỉ Hoa Sen'), findsOneWidget);
      });
    }
  });
}
