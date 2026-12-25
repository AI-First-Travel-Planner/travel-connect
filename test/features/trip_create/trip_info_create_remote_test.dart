// TASK-025 · TC-10 → TC-19: RD-31 tạo chuyến mới qua `POST /trip/trips`.
// Repository thật trên `ApiClient` với adapter giả (giống `where_screen_remote_test.dart`), không mạng.

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/models/travel_profile.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/shared/destinations/data/destination_api.dart';
import 'package:travel_connect/core/shared/destinations/data/remote_destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';
import 'package:travel_connect/features/trip_create/data/remote_trip_create_repository.dart';
import 'package:travel_connect/features/trip_create/data/trip_create_api.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/destination_order_controller.dart';
import 'package:travel_connect/features/trip_create/state/trip_submit_controller.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import '../../support/fake_destination_order_repository.dart';
import '../../support/trip_dates.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

/// Lượt AI giả cho màn chờ RD-61 mở sau khi tạo chuyến (TASK-021): không đi qua adapter nên không lẫn vào `posts`.
class _FakePlanner implements PlannerRepository {
  PlanJob _job(PlanJobStatus status) =>
      PlanJob(id: 'job-1', tripId: 'trip-1', kind: PlanJobKind.initial, status: status);

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async =>
      Ok(_job(PlanJobStatus.queued));

  @override
  Future<Result<PlanJob>> get(String jobId) async => Ok(_job(PlanJobStatus.running));
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final FutureOr<ResponseBody> Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}

  List<RequestOptions> get posts => requests.where((r) => r.method == 'POST').toList();
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _daNang = '01900000-0000-7000-8000-000000000002';
const _hoiAn = '01900000-0000-7000-8000-000000000003';

/// Sáu điểm đến đúng ví dụ ở contract §2.1 (không có Huế).
const _six = [
  {'id': '01900000-0000-7000-8000-000000000001', 'code': 'ha_noi', 'name': 'Hà Nội', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': _daNang, 'code': 'da_nang', 'name': 'Đà Nẵng', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': _hoiAn, 'code': 'hoi_an', 'name': 'Hội An', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': '01900000-0000-7000-8000-000000000004', 'code': 'da_lat', 'name': 'Đà Lạt', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': '01900000-0000-7000-8000-000000000005', 'code': 'tp_hcm', 'name': 'TP.HCM', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': '01900000-0000-7000-8000-000000000006', 'code': 'vung_tau', 'name': 'Vũng Tàu', 'timezone': 'Asia/Ho_Chi_Minh'},
];

Map<String, dynamic> _page(List<Map<String, dynamic>> rows) => {
  'success': true,
  'data': rows,
  'pagination': {'limit': 50, 'offset': 0, 'total': rows.length},
};

Map<String, dynamic> _created() => {
  'success': true,
  'data': {
    'id': _tripId,
    'version': 1,
    'destinations': [
      {'destinationId': _daNang, 'name': 'Đà Nẵng', 'order': 1},
    ],
    'startDate': '2026-12-01',
    'endDate': '2026-12-03',
    'calendarDays': 3,
    'timezone': 'Asia/Ho_Chi_Minh',
    'budgetVnd': 10000000,
    'hasItinerary': false,
    'itineraryMismatch': false,
    'itineraryMismatchReasons': <String>[],
    'planning': null,
    'createdAt': '2026-12-22T07:00:00Z',
    'updatedAt': '2026-12-22T07:00:00Z',
  },
};

Map<String, dynamic> _error(String code, {List<Map<String, String>>? fields}) => {
  'success': false,
  'error': {
    'code': code,
    'messageVi': 'Lỗi.',
    'details': {'correlationId': 'c-1', 'fieldErrors': ?fields},
  },
};

/// Trả lời theo route: danh mục, danh sách chuyến (RD-11) và [post] cho `POST /trip/trips`.
FutureOr<ResponseBody> Function(RequestOptions) _routes(FutureOr<ResponseBody> Function(RequestOptions) post) =>
    (o) {
      if (o.method == 'POST' && o.path == TripCreateApiPaths.trips) return post(o);
      if (o.path == DestinationApiPaths.destinations) return _json(_page(_six));
      return _json(_page(const []));
    };

Future<_Adapter> _pump(
  WidgetTester tester,
  FutureOr<ResponseBody> Function(RequestOptions) post, {
  Widget home = const TripInfoScreen(),
  AppState? state,
  FakeDestinationOrderRepository? order,
  FutureOr<ResponseBody> Function(RequestOptions)? catalog,
}) async {
  tester.view.physicalSize = const Size(2400, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final routes = _routes(post);
  final adapter = _Adapter((o) => catalog != null && o.path == DestinationApiPaths.destinations ? catalog(o) : routes(o));
  final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
  addTearDown(client.close);
  // Dựng đúng các lớp `remoteOverrides` gắn (TC-21 kiểm riêng phần nối) trên cùng một client giả.
  final List<Override> overrides = [
    destinationCatalogRepositoryProvider.overrideWith(
      (ref) => RemoteDestinationCatalogRepository(api: DestinationApi(client)),
    ),
    tripCreateRepositoryProvider.overrideWith((ref) => RemoteTripCreateRepository(api: TripCreateApi(client))),
    tripManageRepositoryProvider.overrideWith((ref, _) => RemoteTripManageRepository(api: TripManageApi(client))),
    plannerRepositoryProvider.overrideWithValue(_FakePlanner()),
    // TASK-083: giả để adapter không đếm thêm request thứ tự điểm đến.
    destinationOrderRepositoryProvider.overrideWithValue(order ?? FakeDestinationOrderRepository()),
  ];
  await tester.pumpWidget(
    appRoot(
      overrides,
      child: AppScope(
        state: state ?? AppState(),
        child: MaterialApp(theme: AppTheme.light(), home: home),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return adapter;
}

AppButton _button(WidgetTester tester, String label) =>
    tester.widget<AppButton>(find.widgetWithText(AppButton, label).first);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().length == 1) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

/// Bấm rồi chỉ chờ vài khung hình, không chờ hoạt ảnh lặp (quả địa cầu ở RD-61).
Future<void> _tapNoSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder, warnIfMissed: false);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Finder _inSheet(Finder matching) => find.descendant(of: find.byType(BottomSheet), matching: matching);

Future<void> _pickDestinations(WidgetTester tester, List<String> names) async {
  await _tap(tester, find.byIcon(Icons.add).first);
  for (final name in names) {
    await tester.enterText(find.byType(TextField).first, name);
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(ListTile, name).first);
  }
  await _tap(tester, find.byType(AppButton).last);
}

Future<void> _setBudget(WidgetTester tester, String amount) async {
  await _tap(tester, find.text(L10n.budgetWholeTrip));
  await tester.enterText(find.byType(TextField).last, amount);
  await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
}

/// Chọn khoảng ngày trong tấm lịch tháng: hôm nay + [from] tới hôm nay + [to].
Future<void> _setDates(WidgetTester tester, int from, int to) async {
  await _tap(tester, find.text(L10n.chooseDates));
  final now = DateTime.now();
  await pickTripDates(tester, now.add(Duration(days: from)), now.add(Duration(days: to)));
}

/// Điền đủ thông tin bắt buộc: [places], ngày mai tới 3 ngày sau, 10 triệu.
Future<void> _fill(WidgetTester tester, {List<String> places = const ['Đà Nẵng', 'Hội An']}) async {
  await _pickDestinations(tester, places);
  await _setDates(tester, 1, 3);
  await _setBudget(tester, '10000000');
}

/// Dòng [title] của RD-31 (InkWell chứa tiêu đề dòng).
Finder _row(String title) => find.ancestor(of: find.text(title), matching: find.byType(InkWell)).first;

/// Danh mục mất mạng khi [offline] còn đúng.
class _Network {
  bool offline = true;
  int catalogGets = 0;

  FutureOr<ResponseBody> catalog(RequestOptions o) {
    catalogGets++;
    if (offline) throw DioException(requestOptions: o, type: DioExceptionType.connectionError);
    return _json(_page(_six));
  }
}

/// Nháp từ câu kể ở RD-01: nơi chưa có `id`, đủ ngày và ngân sách để gửi ngay.
TripDraft _storyDraft() => TripDraft(
  destinations: const [Destination(name: 'Đà Nẵng', province: 'Đà Nẵng'), Destination(name: 'Hội An', province: 'Đà Nẵng')],
  start: DateTime.now().add(const Duration(days: 10)),
  end: DateTime.now().add(const Duration(days: 12)),
  budget: 10000000,
);

/// Mở RD-31 lúc mất mạng: dòng thứ tự đã hỏi danh mục một lần và đang giữ lỗi.
Future<_Adapter> _openOffline(WidgetTester tester, _Network network) async {
  final adapter = await _pump(
    tester,
    (_) => _json(_created(), status: 201),
    home: TripInfoScreen(initialDraft: _storyDraft()),
    catalog: network.catalog,
  );
  expect(find.text('Di chuyển chưa xác định'), findsOneWidget);
  expect(network.catalogGets, 1);
  return adapter;
}

const _askPeople = 'Chuyến đi có bao nhiêu người?';

const _timesReversed = 'Đi trong ngày thì giờ về phải sau giờ đi.';

/// Dòng "Giờ đi và về" của RD-31.
Finder _timeRow() => find.ancestor(of: find.text('Giờ đi và về'), matching: find.byType(InkWell)).first;

/// Đang mở tấm "Giờ đi và về": chọn [hour]:[minute] cho dòng [row].
Future<void> _pickTime(WidgetTester tester, String row, int hour, int minute) async {
  await _tap(tester, _inSheet(find.text(row)));
  for (final (key, item) in [('time-hour-wheel', hour), ('time-minute-wheel', minute ~/ 5)]) {
    final wheel = tester.widget<ListWheelScrollView>(find.byKey(Key(key)));
    (wheel.controller! as FixedExtentScrollController).jumpToItem(item);
    await tester.pumpAndSettle();
  }
  await _tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text('Xong')));
}

Future<void> _openTimes(WidgetTester tester) => _tap(tester, find.text('Giờ đi và về'));
Future<void> _doneTimes(WidgetTester tester) => _tap(tester, _inSheet(find.widgetWithText(AppButton, 'Xong')));

void main() {
  group('TASK-100 · hỏi số người trước khi lên lịch, chuyến mới', () {
    /// Chuyến mới đủ mục bắt buộc; [people] là số người.
    TripDraft draft({int? people}) => TripDraft(
      destinations: const [Destination(id: _daNang, name: 'Đà Nẵng', province: '')],
      start: DateUtils.dateOnly(DateTime.now().add(const Duration(days: 10))),
      end: DateUtils.dateOnly(DateTime.now().add(const Duration(days: 12))),
      budget: 10000000,
      people: people,
    );

    Future<_Adapter> open(
      WidgetTester tester, {
      int? people,
      AppState? state,
      FutureOr<ResponseBody> Function(RequestOptions)? post,
    }) => _pump(
      tester,
      post ?? (_) => _json(_created(), status: 201),
      state: state,
      home: TripInfoScreen(initialDraft: draft(people: people)),
    );

    Finder inPeopleRow(String text) => find.descendant(of: _row(L10n.people), matching: find.text(text));
    Future<void> tapPlan(WidgetTester tester) => _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));

    /// Cộng từ 2 tới 4.
    Future<void> pickFour(WidgetTester tester) async {
      await _tap(tester, find.byTooltip('Thêm một người'));
      await _tap(tester, find.byTooltip('Thêm một người'));
    }

    testWidgets('TC-01 · chưa có số người: mở tấm hỏi ở 2, chưa POST', (tester) async {
      final adapter = await open(tester);
      await tapPlan(tester);
      for (final text in [_askPeople, 'Bỏ qua thì tạm tính chi phí cho 1 người.', '2', 'Lên lịch', 'Bỏ qua']) {
        expect(_inSheet(find.text(text)), findsOneWidget, reason: text);
      }
      expect(adapter.posts, isEmpty);
    });

    testWidgets('TC-02 · chọn 4 rồi "Lên lịch": một POST có 4, mở màn chờ', (tester) async {
      final adapter = await open(tester);
      await tapPlan(tester);
      await pickFour(tester);
      await _tapNoSettle(tester, _inSheet(find.text('Lên lịch')));
      expect((adapter.posts.single.data as Map)['travelerCount'], 4);
      expect(find.byType(PlanningScreen), findsOneWidget);
    });

    testWidgets('TC-03 · "Bỏ qua": một POST gửi null, mở màn chờ', (tester) async {
      final adapter = await open(tester);
      await tapPlan(tester);
      await _tapNoSettle(tester, _inSheet(find.text('Bỏ qua')));
      expect(adapter.posts.single.data as Map, containsPair('travelerCount', null));
      expect(find.byType(PlanningScreen), findsOneWidget);
    });

    final closers = <String, Future<void> Function(WidgetTester)>{
      '×': (tester) => tester.tap(_inSheet(find.byTooltip(L10n.close))),
      'chạm ngoài': (tester) => tester.tapAt(const Offset(20, 20)),
      'vuốt xuống': (tester) => tester.fling(_inSheet(find.text(_askPeople)), const Offset(0, 400), 2000),
      'back': (tester) => tester.binding.handlePopRoute(),
    };
    for (final MapEntry(key: name, value: close) in closers.entries) {
      testWidgets('TC-04 · đóng tấm bằng $name: ở lại, không POST, bấm lại thì hỏi lại', (tester) async {
        final adapter = await open(tester);
        await tapPlan(tester);
        expect(find.text(_askPeople), findsOneWidget);
        await close(tester);
        await tester.pumpAndSettle();

        expect(find.text(_askPeople), findsNothing);
        expect(find.byType(TripInfoScreen), findsOneWidget);
        expect(inPeopleRow('Chưa chọn'), findsOneWidget);
        expect(adapter.posts, isEmpty);

        await tapPlan(tester);
        expect(find.text(_askPeople), findsOneWidget);
      });
    }

    testWidgets('TC-05 · đã có 3 người: gửi ngay, không hỏi', (tester) async {
      final adapter = await open(tester, people: 3);
      await _tapNoSettle(tester, find.widgetWithText(AppButton, L10n.homePlan));
      expect(find.text(_askPeople), findsNothing);
      expect((adapter.posts.single.data as Map)['travelerCount'], 3);
      expect(find.byType(PlanningScreen), findsOneWidget);
    });

    testWidgets('TC-06 · "Lưu, lên lịch sau": lưu ngay, không hỏi', (tester) async {
      final adapter = await open(tester);
      await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));
      expect(find.text(_askPeople), findsNothing);
      expect(adapter.posts, hasLength(1));
      expect(find.byType(TripsScreen), findsOneWidget);
    });

    testWidgets('TC-07 · AI đang lên lịch chuyến khác: báo đợi, không hỏi, không POST', (tester) async {
      final state = AppState();
      state.running = PlanningJob(draft: TripDraft(), trip: state.previewTrip(TripDraft()));
      final adapter = await open(tester, state: state);
      await tapPlan(tester);
      expect(find.text(L10n.planningOtherTrip), findsOneWidget);
      expect(find.text(_askPeople), findsNothing);
      expect(adapter.posts, isEmpty);
    });

    testWidgets('TC-09 · "Bỏ qua", mất mạng, "Thử lại": không hỏi nữa, cùng key', (tester) async {
      var broken = true;
      final adapter = await open(tester, post: (o) {
        if (broken) throw DioException(requestOptions: o, type: DioExceptionType.connectionError);
        return _json(_created(), status: 201);
      });
      await tapPlan(tester);
      await _tap(tester, _inSheet(find.text('Bỏ qua')));
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(inPeopleRow('Chưa chọn'), findsOneWidget);

      broken = false;
      await _tapNoSettle(tester, find.widgetWithText(TextButton, L10n.retry));
      expect(find.text(_askPeople), findsNothing);
      expect(adapter.posts, hasLength(2));
      expect(adapter.posts[1].headers['Idempotency-Key'], adapter.posts[0].headers['Idempotency-Key']);
      expect(find.byType(PlanningScreen), findsOneWidget);
    });

    testWidgets('FR-5 · "Bỏ qua" rồi gửi lỗi, bấm lại "Lên lịch với AI": không hỏi nữa', (tester) async {
      final adapter = await open(tester, post: (_) => _json(_error('COMMON_INTERNAL_ERROR'), status: 500));
      await tapPlan(tester);
      await _tap(tester, _inSheet(find.text('Bỏ qua')));
      await tapPlan(tester);
      expect(find.text(_askPeople), findsNothing);
      expect(adapter.posts, hasLength(2));
    });

    testWidgets('TC-10 · chọn 4, máy chủ 500: dòng ghi "4 người"; "Thử lại" không hỏi, vẫn gửi 4', (tester) async {
      final adapter = await open(tester, post: (_) => _json(_error('COMMON_INTERNAL_ERROR'), status: 500));
      await tapPlan(tester);
      await pickFour(tester);
      await _tap(tester, _inSheet(find.text('Lên lịch')));
      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      expect(inPeopleRow('4 người'), findsOneWidget);

      await _tap(tester, find.widgetWithText(TextButton, L10n.retry));
      expect(find.text(_askPeople), findsNothing);
      expect(adapter.posts, hasLength(2));
      expect((adapter.posts[1].data as Map)['travelerCount'], 4);
    });

    testWidgets('bấm nhanh hai lần chỉ mở một tấm hỏi', (tester) async {
      await open(tester);
      final plan = _button(tester, L10n.homePlan).onPressed!;
      plan();
      plan();
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet, skipOffstage: false), findsOneWidget);
    });

    testWidgets('đang gửi "Lưu, lên lịch sau" thì lệnh lên lịch chạm cùng lúc không mở tấm hỏi', (tester) async {
      final pending = Completer<ResponseBody>();
      final adapter = await open(tester, post: (_) => pending.future);
      final plan = _button(tester, L10n.homePlan).onPressed!;
      _button(tester, L10n.saveForLater).onPressed!();
      plan();
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text(_askPeople), findsNothing);

      pending.complete(_json(_created(), status: 201));
      await tester.pumpAndSettle();
      expect(adapter.posts, hasLength(1));
      expect(find.byType(TripsScreen), findsOneWidget);
    });

    testWidgets('TC-16 · chuyến chỉ có trong phiên: mở lịch trình tại chỗ, không hỏi', (tester) async {
      final base = draft();
      final trip = Trip(
        id: 9,
        destinations: base.destinations,
        start: base.start!,
        end: base.end!,
        budget: 3000000,
      );
      final adapter = await _pump(
        tester,
        (_) => _json(_created(), status: 201),
        state: AppState()..trips.add(trip),
        home: TripInfoScreen(existingTrip: trip),
      );
      expect(inPeopleRow('Chưa chọn'), findsOneWidget);
      await _tapNoSettle(tester, find.widgetWithText(AppButton, L10n.homePlan));
      expect(find.text(_askPeople), findsNothing);
      expect(find.byType(ItineraryScreen), findsOneWidget);
      expect(adapter.posts, isEmpty);
    });
  });

  group('TASK-099 · giờ đi và về, chuyến mới', () {
    DateTime day(int offset) => DateUtils.dateOnly(DateTime.now().add(Duration(days: offset)));

    /// Một nơi, đủ mục bắt buộc; [days] là số ngày của chuyến.
    TripDraft draft({int days = 2, int? go, int? back}) => TripDraft(
      destinations: const [Destination(id: _daNang, name: 'Đà Nẵng', province: '')],
      start: day(10),
      end: day(9 + days),
      budget: 10000000,
      goTime: go,
      backTime: back,
    );

    Future<_Adapter> open(
      WidgetTester tester,
      TripDraft draft, [
      FutureOr<ResponseBody> Function(RequestOptions)? post,
    ]) => _pump(tester, post ?? (_) => _json(_created(), status: 201), home: TripInfoScreen(initialDraft: draft));

    Finder inRow(String text) => find.descendant(of: _timeRow(), matching: find.text(text));

    testWidgets('TC-01 · dòng nằm giữa "Số người" và "Sở thích", ghi "Chưa chọn"', (tester) async {
      await open(tester, draft());
      expect(inRow('Chưa chọn'), findsOneWidget);
      final y = tester.getCenter(find.text('Giờ đi và về')).dy;
      expect(y, greaterThan(tester.getCenter(find.text(L10n.people)).dy));
      expect(y, lessThan(tester.getCenter(find.text(L10n.interests)).dy));
    });

    testWidgets('TC-03, TC-11 · chọn 07:30 và 18:00: dòng ghi đủ hai giờ, POST có hai giờ', (tester) async {
      final adapter = await open(tester, draft());
      await _openTimes(tester);
      await _pickTime(tester, 'Giờ đi', 7, 30);
      await _pickTime(tester, 'Giờ về', 18, 0);
      await _doneTimes(tester);
      expect(inRow('Đi 07:30, Về 18:00'), findsOneWidget);

      await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));
      final body = adapter.posts.single.data as Map;
      expect((body['departureTime'], body['returnTime']), ('07:30', '18:00'));
    });

    testWidgets('AC-7 · chưa chọn giờ: POST gửi null', (tester) async {
      final adapter = await open(tester, draft());
      await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));
      final body = adapter.posts.single.data as Map;
      expect(body, containsPair('departureTime', null));
      expect(body, containsPair('returnTime', null));
    });

    testWidgets('TC-03 · chỉ một giờ', (tester) async {
      await open(tester, draft(go: 450));
      expect(inRow('Đi 07:30'), findsOneWidget);
      await _openTimes(tester);
      await _tap(tester, find.byTooltip('Xoá giờ đi'));
      await _pickTime(tester, 'Giờ về', 18, 0);
      await _doneTimes(tester);
      expect(inRow('Về 18:00'), findsOneWidget);
    });

    testWidgets('TC-04 · đóng tấm bằng × thì dòng giữ như cũ', (tester) async {
      await open(tester, draft(go: 450, back: 1080));
      await _openTimes(tester);
      await _pickTime(tester, 'Giờ đi', 9, 0);
      await _tap(tester, find.byTooltip(L10n.close));
      expect(inRow('Đi 07:30, Về 18:00'), findsOneWidget);
    });

    testWidgets('TC-06 · đi trong ngày: tấm nhận biết và báo giờ ngược', (tester) async {
      await open(tester, draft(days: 1, go: 540));
      await _openTimes(tester);
      await _pickTime(tester, 'Giờ về', 8, 55);
      expect(_inSheet(find.text(_timesReversed)), findsOneWidget);
    });

    testWidgets('TC-08 · đổi thành trong ngày: giữ giờ, báo dưới dòng, tắt nút; đổi lại hai ngày thì hết', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, draft(go: 1080, back: 480));
      expect(find.text(_timesReversed), findsNothing);

      await _tap(tester, find.text(L10n.dates));
      await pickTripDates(tester, day(10), day(10));

      expect(inRow('Đi 18:00, Về 08:00'), findsOneWidget);
      expect(inRow(_timesReversed), findsOneWidget);
      expect(tester.getSemantics(find.text(_timesReversed)), isSemantics(isLiveRegion: true));
      expect(_button(tester, L10n.homePlan).onPressed, isNull);
      expect(find.text(L10n.saveForLater), findsNothing);

      await _tap(tester, find.text(L10n.dates));
      await pickTripDates(tester, day(10), day(11));
      expect(find.text(_timesReversed), findsNothing);
      expect(_button(tester, L10n.homePlan).onPressed, isNotNull);
      expect(find.text(L10n.saveForLater), findsOneWidget);
      semantics.dispose();
    });

    for (final field in ['departureTime', 'returnTime']) {
      testWidgets('TC-19 · 422 $field: câu của máy chủ dưới dòng giờ; mở tấm, "Xong" thì mất', (tester) async {
        const message = 'Định dạng chưa đúng.';
        await open(
          tester,
          draft(go: 450, back: 1080),
          (_) => _json(
            _error('TRIP_VALIDATION_FAILED', fields: [
              {'field': field, 'code': 'TRIP_FIELD_FORMAT_INVALID', 'messageVi': message},
            ]),
            status: 422,
          ),
        );
        await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));
        expect(inRow(message), findsOneWidget);
        expect(find.byType(AppBanner), findsNothing);

        await _openTimes(tester);
        await _doneTimes(tester);
        expect(find.text(message), findsNothing);
      });
    }

    testWidgets('TC-20 · mất mạng rồi "Thử lại": giờ còn nguyên, cùng body, cùng key', (tester) async {
      var broken = true;
      final adapter = await open(tester, draft(go: 450, back: 1080), (o) {
        if (broken) throw DioException(requestOptions: o, type: DioExceptionType.connectionError);
        return _json(_created(), status: 201);
      });
      await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(inRow('Đi 07:30, Về 18:00'), findsOneWidget);

      broken = false;
      await _tap(tester, find.widgetWithText(TextButton, L10n.retry));
      expect(adapter.posts, hasLength(2));
      expect((adapter.posts[0].data as Map)['departureTime'], '07:30');
      expect(adapter.posts[1].data, adapter.posts[0].data);
      expect(adapter.posts[1].headers['Idempotency-Key'], adapter.posts[0].headers['Idempotency-Key']);
    });
  });

  group('TASK-083 review · danh mục lỗi lúc vào RD-31, có mạng lại', () {
    testWidgets('bấm "Lưu, lên lịch sau" một lần: có POST', (tester) async {
      final network = _Network();
      final adapter = await _openOffline(tester, network);
      network.offline = false;

      await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));

      expect(adapter.posts, hasLength(1));
      expect((adapter.posts.single.data as Map)['destinationIds'], [_daNang, _hoiAn]);
      expect(find.text(_vi.stateOfflineMessage), findsNothing);
      expect(find.byType(TripsScreen), findsOneWidget);
      expect(network.catalogGets, 2);
    });

    testWidgets('bấm "Lên lịch với AI" một lần: có POST', (tester) async {
      final network = _Network();
      final adapter = await _openOffline(tester, network);
      network.offline = false;

      await _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));
      await _tapNoSettle(tester, find.text(L10n.introSkip));

      expect(adapter.posts, hasLength(1));
      expect(find.byType(PlanningScreen), findsOneWidget);
    });

    testWidgets('mở "Chọn điểm đến": tải lại danh mục, không hiện lỗi cũ', (tester) async {
      final network = _Network();
      await _openOffline(tester, network);
      network.offline = false;

      await _tap(tester, find.byIcon(Icons.add).first);

      expect(find.text(_vi.stateOfflineMessage), findsNothing);
      expect(find.widgetWithText(ListTile, 'Vũng Tàu'), findsOneWidget);
      expect(network.catalogGets, 2);
    });

    testWidgets('vẫn mất mạng: bấm lưu không có POST, báo mất mạng, không tải lại mãi', (tester) async {
      final network = _Network();
      final adapter = await _openOffline(tester, network);

      await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));

      expect(adapter.posts, isEmpty);
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      final gets = network.catalogGets;
      expect(gets, lessThanOrEqualTo(3));
      await tester.pump(const Duration(seconds: 30));
      expect(network.catalogGets, gets);
    });
  });

  testWidgets('TASK-083 TC-24 · không chọn phương tiện: tính bằng private_car nhưng không lưu vào chuyến', (tester) async {
    final order = FakeDestinationOrderRepository();
    final adapter = await _pump(tester, (_) => _json(_created(), status: 201), order: order);
    await _fill(tester);

    Finder notChosenTransport() => find.descendant(of: _row(L10n.transport), matching: find.text(L10n.notChosen));
    expect(order.calls.single.transport, 'private_car');
    expect(find.text('Di chuyển 2 giờ'), findsOneWidget);
    expect(notChosenTransport(), findsOneWidget);

    await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));

    final body = adapter.posts.single.data as Map;
    expect(body['intercityTransport'], isNull);
    expect(body.values, isNot(contains('private_car')));
  });

  testWidgets('TC-10 · "Lưu, lên lịch sau": một POST, báo đã lưu, mở RD-11, không tạo chuyến cục bộ', (tester) async {
    final state = AppState();
    final adapter = await _pump(tester, (_) => _json(_created(), status: 201), state: state);
    await _fill(tester);

    await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));

    expect(adapter.posts, hasLength(1));
    final body = adapter.posts.single.data as Map;
    expect(body['destinationIds'], [_daNang, _hoiAn]);
    expect(body['budgetVnd'], 10000000);
    expect(adapter.posts.single.headers['Idempotency-Key'], isNotEmpty);
    expect(find.text(L10n.tripSaved), findsOneWidget);
    expect(find.byType(TripsScreen), findsOneWidget);
    expect(state.trips, isEmpty);
  });

  testWidgets('TC-11 · "Lên lịch với AI": POST trước rồi mở màn chờ, serverTripId đúng, không tạo chuyến cục bộ', (tester) async {
    final state = AppState();
    final adapter = await _pump(tester, (_) => _json(_created(), status: 201), state: state);
    await _fill(tester);

    await _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));
    await _tapNoSettle(tester, find.text(L10n.introSkip));

    expect(adapter.posts, hasLength(1));
    expect(find.text(L10n.planning), findsWidgets);
    expect(tester.widget<PlanningScreen>(find.byType(PlanningScreen)).serverTripId, _tripId);
    expect(state.trips, isEmpty);
  });

  testWidgets('TC-12 · có lượt AI đang chạy: báo đợi, không có POST', (tester) async {
    final state = AppState();
    state.running = PlanningJob(draft: TripDraft(), trip: state.previewTrip(TripDraft()));
    final adapter = await _pump(tester, (_) => _json(_created(), status: 201), state: state);
    await _fill(tester);

    await _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));

    expect(find.text(L10n.planningOtherTrip), findsOneWidget);
    expect(adapter.posts, isEmpty);
    expect(find.byType(PlanningScreen), findsNothing);
  });

  testWidgets('TC-13 · 422: lỗi dưới đúng dòng, dữ liệu còn nguyên, sửa ngân sách thì lỗi dòng đó mất', (tester) async {
    const budgetError = 'Ngân sách phải lớn hơn 0.';
    const daysError = 'Chuyến đi tối đa 14 ngày.';
    await _pump(
      tester,
      (_) => _json(
        _error(
          'TRIP_VALIDATION_FAILED',
          fields: [
            {'field': 'budgetVnd', 'code': 'TRIP_BUDGET_NOT_POSITIVE', 'messageVi': budgetError},
            {'field': 'endDate', 'code': 'TRIP_TOO_MANY_DAYS', 'messageVi': daysError},
          ],
        ),
        status: 422,
      ),
    );
    await _fill(tester);

    await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));

    expect(find.descendant(of: _row(L10n.budgetWholeTrip), matching: find.text(budgetError)), findsOneWidget);
    expect(find.descendant(of: _row(L10n.dates), matching: find.text(daysError)), findsOneWidget);
    expect(find.byType(TripInfoScreen), findsOneWidget);
    expect(find.text('10.000.000 đ'), findsOneWidget);
    expect(find.text('Đà Nẵng'), findsWidgets);

    await _setBudget(tester, '12000000');
    expect(find.text(budgetError), findsNothing);
    expect(find.text(daysError), findsOneWidget);
  });

  testWidgets('TC-13 · fieldError không khớp dòng nào: gộp vào banner lỗi', (tester) async {
    await _pump(
      tester,
      (_) => _json(
        _error(
          'TRIP_VALIDATION_FAILED',
          fields: [
            {'field': 'timezone', 'code': 'TRIP_FIELD_FORMAT_INVALID', 'messageVi': 'Giờ đi sai định dạng.'},
          ],
        ),
        status: 422,
      ),
    );
    await _fill(tester);

    await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));

    expect(find.descendant(of: find.byType(AppBanner), matching: find.text('Giờ đi sai định dạng.')), findsOneWidget);
  });

  // Review N1: lỗi theo dòng không cộng dồn qua các lần gửi, và mất khi lần sau không còn báo.
  testWidgets('422 hai lần cùng trường: chỉ một câu; lần sau 500 thì lỗi dòng mất', (tester) async {
    const peopleError = 'Số người từ 1 đến 20.';
    var call = 0;
    await _pump(tester, (_) {
      call++;
      if (call <= 2) {
        return _json(
          _error(
            'TRIP_VALIDATION_FAILED',
            fields: [
              {'field': 'travelerCount', 'code': 'TRIP_TRAVELER_COUNT_OUT_OF_RANGE', 'messageVi': peopleError},
            ],
          ),
          status: 422,
        );
      }
      return _json(_error('COMMON_INTERNAL_ERROR'), status: 500);
    });
    await _fill(tester);

    await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));
    expect(find.text(peopleError), findsOneWidget);
    await _setBudget(tester, '11000000');
    await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));
    expect(find.text(peopleError), findsOneWidget);
    expect(find.textContaining('$peopleError\n'), findsNothing);

    await _setBudget(tester, '12000000');
    await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));
    expect(find.text(peopleError), findsNothing);
    expect(find.text(_vi.stateErrorMessage), findsOneWidget);
  });

  // Review n5: lỗi 422 không khớp dòng nào nằm trên hộp bắt buộc (§4), không ở chân màn.
  testWidgets('fieldError không khớp dòng: banner nằm trên dòng ngày', (tester) async {
    await _pump(
      tester,
      (_) => _json(
        _error(
          'TRIP_VALIDATION_FAILED',
          fields: [
            {'field': 'timezone', 'code': 'TRIP_FIELD_FORMAT_INVALID', 'messageVi': 'Giờ đi sai định dạng.'},
          ],
        ),
        status: 422,
      ),
    );
    await _fill(tester);

    await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));

    final banner = tester.getTopLeft(find.text('Giờ đi sai định dạng.'));
    expect(banner.dy, lessThan(tester.getTopLeft(find.text(L10n.dates)).dy));
  });

  // Review N2: "Thử lại" theo đúng điều kiện của nút và kiểm lượt AI đang chạy.
  testWidgets('"Thử lại" tắt khi form không còn hợp lệ', (tester) async {
    final day = DateTime.now().add(const Duration(days: 1));
    final draft = TripDraft(
      destinations: const [Destination(id: _daNang, name: 'Đà Nẵng', province: '')],
      start: day,
      end: day,
      budget: 5000000,
    );
    final adapter = await _pump(
      tester,
      (o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError),
      home: TripInfoScreen(initialDraft: draft),
    );
    await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));
    expect(adapter.posts, hasLength(1));

    // Thêm nơi thứ hai vào chuyến 1 ngày: nhiều nơi hơn số ngày.
    await _tap(tester, find.text('Đà Nẵng').first);
    await tester.enterText(find.byType(TextField).first, 'Hội An');
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(ListTile, 'Hội An'));
    await _tap(tester, find.byType(AppButton).last);

    final retry = find.widgetWithText(TextButton, L10n.retry);
    if (retry.evaluate().isNotEmpty) {
      expect(tester.widget<TextButton>(retry).onPressed, isNull);
      await _tap(tester, retry);
    }
    expect(adapter.posts, hasLength(1));
  });

  testWidgets('"Thử lại" của "Lên lịch với AI" khi đã có lượt AI chạy: báo đợi, không POST', (tester) async {
    final state = AppState();
    final adapter = await _pump(
      tester,
      (o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError),
      state: state,
    );
    await _fill(tester);
    await _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));
    await _tap(tester, find.text(L10n.introSkip));
    expect(adapter.posts, hasLength(1));

    state.running = PlanningJob(draft: TripDraft(), trip: state.previewTrip(TripDraft()));
    await _tap(tester, find.widgetWithText(TextButton, L10n.retry));

    expect(find.text(L10n.planningOtherTrip), findsOneWidget);
    expect(adapter.posts, hasLength(1));
  });

  testWidgets('TC-14 · mất mạng: banner + "Thử lại", không chuyển màn; thử lại cùng key rồi mở RD-11', (tester) async {
    var first = true;
    final adapter = await _pump(tester, (o) {
      if (first) {
        first = false;
        throw DioException(requestOptions: o, type: DioExceptionType.connectionError);
      }
      return _json(_created(), status: 201);
    });
    await _fill(tester);

    await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));

    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(find.byType(TripInfoScreen), findsOneWidget);
    expect(find.byType(PlanningScreen), findsNothing);
    expect(find.text('10.000.000 đ'), findsOneWidget);

    await _tap(tester, find.widgetWithText(TextButton, L10n.retry));

    expect(adapter.posts, hasLength(2));
    expect(adapter.posts[0].headers['Idempotency-Key'], adapter.posts[1].headers['Idempotency-Key']);
    expect(find.byType(TripsScreen), findsOneWidget);
  });

  testWidgets('TC-15 · 500: banner lỗi + "Thử lại", dữ liệu còn nguyên', (tester) async {
    await _pump(tester, (_) => _json(_error('COMMON_INTERNAL_ERROR'), status: 500));
    await _fill(tester);

    await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));

    expect(find.text(_vi.stateErrorMessage), findsOneWidget);
    expect(find.widgetWithText(TextButton, L10n.retry), findsOneWidget);
    expect(find.text('10.000.000 đ'), findsOneWidget);
    expect(find.byType(TripInfoScreen), findsOneWidget);
  });

  testWidgets('TC-15 · 409 COMMON_IDEMPOTENCY_IN_PROGRESS: banner lỗi chung + "Thử lại"', (tester) async {
    await _pump(tester, (_) => _json(_error('COMMON_IDEMPOTENCY_IN_PROGRESS'), status: 409));
    await _fill(tester);

    await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));

    expect(find.text(_vi.stateErrorMessage), findsOneWidget);
    expect(find.widgetWithText(TextButton, L10n.retry), findsOneWidget);
  });

  testWidgets('TC-16 · nháp từ câu kể có "Huế" (ngoài danh mục): banner, không POST', (tester) async {
    final now = DateTime.now();
    final draft = TripDraft(
      destinations: const [Destination(name: 'Huế', province: 'Huế')],
      start: now.add(const Duration(days: 1)),
      end: now.add(const Duration(days: 3)),
      budget: 5000000,
    );
    final adapter = await _pump(tester, (_) => _json(_created(), status: 201), home: TripInfoScreen(initialDraft: draft));

    await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));

    expect(find.text(L10n.destinationNotSupported('Huế')), findsOneWidget);
    expect(L10n.destinationNotSupported('Huế'), 'Huế chưa có trong danh sách điểm đến. Bỏ nơi này hoặc chọn nơi khác.');
    expect(adapter.posts, isEmpty);
  });

  testWidgets('TC-17 · Phương tiện, 1 nơi: không có nhóm giữa các thành phố; chọn Đi bộ rồi Xe máy chỉ còn Xe máy', (tester) async {
    await _pump(tester, (_) => _json(_created(), status: 201));
    await _pickDestinations(tester, ['Đà Nẵng']);

    await _tap(tester, find.text(L10n.transport));
    expect(_inSheet(find.text(TravelOptions.moveFarTitle)), findsNothing);
    await _tap(tester, _inSheet(find.text('Đi bộ')));
    await _tap(tester, _inSheet(find.text('Xe máy')));
    final picked = tester.widgetList<AppChip>(_inSheet(find.byType(AppChip))).where((c) => c.selected);
    expect(picked.map((c) => c.label), ['Xe máy']);
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));

    expect(find.text('Xe máy'), findsOneWidget);
    expect(find.text('Đi bộ'), findsNothing);
  });

  testWidgets('TC-17 · chạm lại mục đang chọn thì bỏ', (tester) async {
    await _pump(tester, (_) => _json(_created(), status: 201));
    await _pickDestinations(tester, ['Đà Nẵng']);

    await _tap(tester, find.text(L10n.transport));
    await _tap(tester, _inSheet(find.text('Xe máy')));
    await _tap(tester, _inSheet(find.text('Xe máy')));
    expect(tester.widgetList<AppChip>(_inSheet(find.byType(AppChip))).where((c) => c.selected), isEmpty);
  });

  testWidgets('TC-18 · 2 nơi có nhóm giữa các thành phố; bớt còn 1 nơi thì bỏ lựa chọn nhóm đó', (tester) async {
    await _pump(tester, (_) => _json(_created(), status: 201));
    await _pickDestinations(tester, ['Đà Nẵng', 'Hội An']);

    await _tap(tester, find.text(L10n.transport));
    expect(_inSheet(find.text(TravelOptions.moveFarTitle)), findsOneWidget);
    await _tap(tester, _inSheet(find.text('Máy bay')));
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
    expect(find.text('Máy bay'), findsOneWidget);

    // Bỏ Hội An ở màn Chọn điểm đến (chạm chip đã chọn).
    await _tap(tester, find.text('Đà Nẵng').first);
    await _tap(tester, find.widgetWithText(AppChip, 'Hội An'));
    await _tap(tester, find.byType(AppButton).last);

    expect(find.text('Máy bay'), findsNothing);
    await _tap(tester, find.text(L10n.transport));
    expect(_inSheet(find.text(TravelOptions.moveFarTitle)), findsNothing);
  });

  testWidgets('TC-19 · chọn nơi, ngân sách, chưa chọn ngày: nút lên lịch tắt, nút lưu ẩn', (tester) async {
    await _pump(tester, (_) => _json(_created(), status: 201));
    await _pickDestinations(tester, ['Đà Nẵng']);
    await _setBudget(tester, '10000000');

    expect(_button(tester, L10n.homePlan).onPressed, isNull);
    expect(find.text(L10n.saveForLater), findsNothing);

    await _setDates(tester, 1, 3);
    expect(_button(tester, L10n.homePlan).onPressed, isNotNull);
    expect(_button(tester, L10n.saveForLater).onPressed, isNotNull);
  });

  testWidgets('AC-1 · chuyến mới nhiều nơi hơn số ngày: nút lên lịch tắt, nút lưu ẩn', (tester) async {
    final day = DateTime.now().add(const Duration(days: 1));
    final draft = TripDraft(
      destinations: const [
        Destination(id: _daNang, name: 'Đà Nẵng', province: ''),
        Destination(id: _hoiAn, name: 'Hội An', province: ''),
      ],
      start: day,
      end: day,
      budget: 5000000,
    );
    await _pump(tester, (_) => _json(_created(), status: 201), home: TripInfoScreen(initialDraft: draft));

    expect(_button(tester, L10n.homePlan).onPressed, isNull);
    expect(find.text(L10n.saveForLater), findsNothing);
  });

  testWidgets('Đang gửi: nút vừa chạm hiện vòng chờ, cả hai nút tắt; xong thì mở RD-11', (tester) async {
    final pending = Completer<ResponseBody>();
    final adapter = await _pump(tester, (_) => pending.future);
    await _fill(tester);

    await tester.tap(find.widgetWithText(AppButton, L10n.saveForLater));
    await tester.pump();

    expect(_button(tester, L10n.saveForLater).busy, isTrue);
    expect(_button(tester, L10n.homePlan).onPressed, isNull);
    await tester.tap(find.widgetWithText(AppButton, L10n.homePlan), warnIfMissed: false);
    // Dio chạy interceptor (lấy token) bất đồng bộ trước khi tới adapter: chờ vài khung hình.
    await tester.pump(const Duration(milliseconds: 50));
    expect(adapter.posts, hasLength(1));

    pending.complete(_json(_created(), status: 201));
    await tester.pumpAndSettle();
    expect(find.byType(TripsScreen), findsOneWidget);
  });
}
