// TASK-026 · TC-08 → TC-15, TC-18, TC-19: RD-31 sửa chuyến trên máy chủ qua `GET`, `PATCH /trip/trips/{id}`.
// Repository thật trên `ApiClient` với adapter giả (giống `trip_info_create_remote_test.dart`), không mạng.

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/destinations/data/destination_api.dart';
import 'package:travel_connect/core/shared/destinations/data/remote_destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/shared/trip_members/state/trip_members_providers.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';
import 'package:travel_connect/features/trip_create/data/remote_trip_edit_repository.dart';
import 'package:travel_connect/features/trip_create/data/trip_edit_api.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/destination_order_controller.dart';
import 'package:travel_connect/features/trip_create/state/trip_edit_controller.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import '../../support/fake_community_navigator.dart';
import '../../support/fake_destination_order_repository.dart';
import '../../support/fake_trip_members_repository.dart';
import '../../support/trip_dates.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _daNang = '01900000-0000-7000-8000-000000000002';
const _hoiAn = '01900000-0000-7000-8000-000000000003';
const _daLat = '01900000-0000-7000-8000-000000000004';

// Đúng nguyên văn AC-AI-23.1, AC-AI-23.5 (PRD).
const _mismatch =
    'Chuyến đi đã có lịch trình. Lịch trình hiện tại được giữ nguyên nhưng sẽ không khớp thông tin mới; '
    'bạn có thể tạo lại lịch trình sau.';
const _discardTitle = 'Bỏ phương án đang có?';
const _discardBody = 'Đổi ngày, điểm đến, ngân sách hoặc số người sẽ dừng lượt tạo đang chạy và bỏ các phương án chờ chọn.';
const _keep = 'Không lưu';
const _discardConfirm = 'Lưu và bỏ phương án';
const _conflict = 'Chuyến đi vừa được sửa ở thiết bị khác. Vui lòng tải lại.';

const _running = {'jobId': 'job-9', 'jobStatus': 'running', 'optionsPending': false};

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

  List<RequestOptions> get patches => requests.where((r) => r.method == 'PATCH').toList();
  List<RequestOptions> get gets => requests.where((r) => r.path == '/api/app/v1/trip/trips/$_tripId').where((r) => r.method == 'GET').toList();
  int get lists => requests.where((r) => r.method == 'GET' && r.path == '/api/app/v1/trip/trips').length;
}

class _Planner implements PlannerRepository {
  _Planner(this.onStart);
  final void Function(String tripId) onStart;

  PlanJob _job(PlanJobStatus status) => PlanJob(id: 'job-1', tripId: _tripId, kind: PlanJobKind.initial, status: status);

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async {
    onStart(tripId);
    return Ok(_job(PlanJobStatus.queued));
  }

  @override
  Future<Result<PlanJob>> get(String jobId) async => Ok(_job(PlanJobStatus.running));
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

ResponseBody _error(String code, int status, {String message = 'Lỗi.', List<Map<String, String>>? fields}) => _json({
  'success': false,
  'error': {
    'code': code,
    'messageVi': message,
    'details': {'correlationId': 'c-1', 'fieldErrors': ?fields},
  },
}, status: status);

Never _offline(RequestOptions o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError);

/// Ngày cách hôm nay [offset] ngày; chuyến mẫu đi từ +10 tới +12.
DateTime _day(int offset) {
  final d = DateTime.now().add(Duration(days: offset));
  return DateTime(d.year, d.month, d.day);
}

String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

Map<String, dynamic> _trip({
  int version = 4,
  int budget = 10000000,
  int? people = 3,
  bool hasItinerary = false,
  Map<String, dynamic>? planning,
  int from = 10,
  int to = 12,
  String? go = '07:30',
  String? back = '18:00',
}) => {
  'id': _tripId,
  'version': version,
  // Đảo mảng để thấy app sắp theo `order`.
  'destinations': [
    {'destinationId': _hoiAn, 'name': 'Hội An', 'order': 2},
    {'destinationId': _daNang, 'name': 'Đà Nẵng', 'order': 1},
  ],
  'startDate': _iso(_day(from)),
  'endDate': _iso(_day(to)),
  'calendarDays': to - from + 1,
  'timezone': 'Asia/Ho_Chi_Minh',
  'budgetVnd': budget,
  'departureTime': go,
  'returnTime': back,
  'travelerCount': people,
  'interests': ['food', 'culture_history'],
  'preferredTransport': 'motorbike',
  'intercityTransport': 'train',
  'hasItinerary': hasItinerary,
  'itineraryMismatch': false,
  'itineraryMismatchReasons': <String>[],
  'planning': planning,
  'createdAt': '2026-12-22T07:00:00Z',
  'updatedAt': '2026-12-22T07:00:00Z',
};

ResponseBody _ok(Map<String, dynamic> data) => _json({'success': true, 'data': data});

const _catalog = [
  {'id': _daNang, 'code': 'da_nang', 'name': 'Đà Nẵng', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': _hoiAn, 'code': 'hoi_an', 'name': 'Hội An', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': _daLat, 'code': 'da_lat', 'name': 'Đà Lạt', 'timezone': 'Asia/Ho_Chi_Minh'},
];

/// Máy chủ giả: `GET` chi tiết trả [get], `PATCH` trả [patch]; mặc định là chuyến mẫu và bản đã tăng `version`.
class _Server {
  _Server({this.get, this.patch});
  FutureOr<ResponseBody> Function(RequestOptions o)? get;
  FutureOr<ResponseBody> Function(RequestOptions o)? patch;

  FutureOr<ResponseBody> handle(RequestOptions o) {
    if (o.path == DestinationApiPaths.destinations) return _json({'success': true, 'data': _catalog});
    if (o.path == '/api/app/v1/trip/trips/$_tripId') {
      if (o.method == 'PATCH') return patch?.call(o) ?? _ok(_trip(version: 5));
      return get?.call(o) ?? _ok(_trip());
    }
    return _json({
      'success': true,
      'data': [_trip()],
      'pagination': {'limit': 50, 'offset': 0, 'total': 1},
    });
  }
}

class _Rig {
  _Rig(this.adapter, this.state);
  final _Adapter adapter;
  final AppState state;

  /// Số `PATCH` đã gửi tại mỗi lần tạo lượt AI.
  final planStarts = <(String, int)>[];
}

/// Màn gốc có nút "Mở" đẩy RD-31, để thấy màn đóng.
Widget _opener() => Builder(
  builder: (context) => Scaffold(
    body: TextButton(
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const TripInfoScreen.server(tripId: _tripId))),
      child: const Text('Mở'),
    ),
  ),
);

Future<_Rig> _pump(
  WidgetTester tester,
  _Server server, {
  Widget? home,
  Size size = const Size(800, 800),
  double textScale = 1,
  bool open = true,
  FakeDestinationOrderRepository? order,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final adapter = _Adapter(server.handle);
  final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
  addTearDown(client.close);
  final state = AppState();
  final rig = _Rig(adapter, state);
  final List<Override> overrides = [
    tripEditRepositoryProvider.overrideWith((ref) => RemoteTripEditRepository(api: TripEditApi(client))),
    destinationCatalogRepositoryProvider.overrideWith(
      (ref) => RemoteDestinationCatalogRepository(api: DestinationApi(client)),
    ),
    tripManageRepositoryProvider.overrideWith((ref, _) => RemoteTripManageRepository(api: TripManageApi(client))),
    plannerRepositoryProvider.overrideWithValue(_Planner((id) => rig.planStarts.add((id, adapter.patches.length)))),
    // TASK-083: giả để adapter không đếm thêm request thứ tự điểm đến.
    destinationOrderRepositoryProvider.overrideWithValue(order ?? FakeDestinationOrderRepository()),
    communityNavigatorProvider.overrideWithValue(FakeCommunityNavigator()),
    tripMembersRepositoryProvider.overrideWithValue(FakeTripMembersRepository()),
  ];
  await tester.pumpWidget(
    appRoot(
      overrides,
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: home ?? _opener(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (home == null && open) {
    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
  }
  return rig;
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
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Finder _inSheet(Finder matching) => find.descendant(of: find.byType(BottomSheet), matching: matching);
Finder _inDialog(Finder matching) => find.descendant(of: find.byType(AlertDialog), matching: matching);

Future<void> _setBudget(WidgetTester tester, String amount) async {
  await _tap(tester, find.text(L10n.budgetWholeTrip));
  await tester.enterText(find.byType(TextField).last, amount);
  await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
}

Future<void> _setPeople(WidgetTester tester) async {
  await _tap(tester, find.text(L10n.people));
  await _tap(tester, _inSheet(find.byIcon(Icons.add_circle_outline)));
  await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
}

Future<void> _toggleInterest(WidgetTester tester, String name) async {
  await _tap(tester, find.text(L10n.interests));
  await _tap(tester, _inSheet(find.text(name)));
  await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
}

/// Chọn khoảng ngày trong tấm lịch tháng: hôm nay + [from] tới hôm nay + [to].
Future<void> _setDates(WidgetTester tester, int from, int to) async {
  await _tap(tester, find.text(L10n.dates));
  await pickTripDates(tester, _day(from), _day(to));
}

/// Bỏ Hội An ở màn Chọn điểm đến (chạm chip đã chọn).
Future<void> _removeHoiAn(WidgetTester tester) async {
  await _tap(tester, find.text('Đà Nẵng').first);
  await _tap(tester, find.widgetWithText(AppChip, 'Hội An'));
  await _tap(tester, find.byType(AppButton).last);
}

Future<void> _save(WidgetTester tester) => _tap(tester, find.widgetWithText(AppButton, L10n.saveChanges));

/// TASK-083: đề xuất đảo Đà Nẵng → Hội An thành Hội An → Đà Nẵng.
FakeDestinationOrderRepository _swapOrder() => FakeDestinationOrderRepository(
  (ids, _) => ids.first == _daNang ? suggested([_hoiAn, _daNang], input: 120, best: 60) : suggested(ids, input: 60),
);

/// Mở màn Thứ tự, áp đề xuất ở tab "AI đề xuất".
Future<void> _applySuggested(WidgetTester tester) async {
  await _tap(tester, find.text(L10n.destinationOrder));
  await _tap(tester, find.text(L10n.orderAi));
  await _tap(tester, find.widgetWithText(AppButton, L10n.orderUse));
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
  group('TASK-100 · hỏi số người trước khi lên lịch, chuyến trên máy chủ', () {
    _Server server({FutureOr<ResponseBody> Function(RequestOptions)? patch}) =>
        _Server(get: (_) => _ok(_trip(people: null)), patch: patch ?? (_) => _ok(_trip(version: 5, people: null)));

    Future<void> tapPlan(WidgetTester tester) => _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));

    testWidgets('TC-11 · chọn 2: một PATCH có số người, xong mới mở màn chờ đúng id', (tester) async {
      final rig = await _pump(tester, server(patch: (_) => _ok(_trip(version: 5, people: 2))));
      await tapPlan(tester);
      expect(find.text(_askPeople), findsOneWidget);
      expect(rig.adapter.patches, isEmpty);

      await _tapNoSettle(tester, _inSheet(find.text('Lên lịch')));
      expect(rig.adapter.patches.single.data, {'version': 4, 'travelerCount': 2});
      expect(tester.widget<PlanningScreen>(find.byType(PlanningScreen)).serverTripId, _tripId);
      expect(rig.planStarts, [(_tripId, 1)]);
    });

    testWidgets('§6 · đã đổi ngân sách rồi chọn 2: một PATCH gồm mọi thay đổi', (tester) async {
      final rig = await _pump(tester, server(patch: (_) => _ok(_trip(version: 5, people: 2, budget: 12000000))));
      await _setBudget(tester, '12000000');
      await tapPlan(tester);
      await _tapNoSettle(tester, _inSheet(find.text('Lên lịch')));
      expect(rig.adapter.patches.single.data, {'version': 4, 'budgetVnd': 12000000, 'travelerCount': 2});
      expect(rig.planStarts, [(_tripId, 1)]);
    });

    testWidgets('TC-12 · "Bỏ qua" khi chưa sửa gì: không PATCH, mở màn chờ', (tester) async {
      final rig = await _pump(tester, server());
      await tapPlan(tester);
      await _tapNoSettle(tester, _inSheet(find.text('Bỏ qua')));
      expect(rig.adapter.patches, isEmpty);
      expect(rig.planStarts, [(_tripId, 0)]);
      expect(find.byType(PlanningScreen), findsOneWidget);
    });

    testWidgets('TC-12 · "Bỏ qua" khi đã đổi ngân sách: PATCH chỉ có version và budgetVnd', (tester) async {
      final rig = await _pump(tester, server(patch: (_) => _ok(_trip(version: 5, people: null, budget: 12000000))));
      await _setBudget(tester, '12000000');
      await tapPlan(tester);
      await _tapNoSettle(tester, _inSheet(find.text('Bỏ qua')));
      expect(rig.adapter.patches.single.data, {'version': 4, 'budgetVnd': 12000000});
      expect(rig.planStarts, [(_tripId, 1)]);
    });

    testWidgets('AC-8 · "Bỏ qua", PATCH mất mạng, "Thử lại": không hỏi nữa', (tester) async {
      var broken = true;
      final rig = await _pump(
        tester,
        server(patch: (o) => broken ? _offline(o) : _ok(_trip(version: 5, people: null, budget: 12000000))),
      );
      await _setBudget(tester, '12000000');
      await tapPlan(tester);
      await _tap(tester, _inSheet(find.text('Bỏ qua')));
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);

      broken = false;
      await _tapNoSettle(tester, find.widgetWithText(TextButton, L10n.retry));
      expect(find.text(_askPeople), findsNothing);
      expect(rig.adapter.patches.map((r) => r.data), everyElement({'version': 4, 'budgetVnd': 12000000}));
      expect(rig.planStarts, [(_tripId, 2)]);
    });

    testWidgets('A2 · "Bỏ qua" rồi rời màn, mở lại chuyến: hỏi lại', (tester) async {
      await _pump(tester, server(patch: _offline));
      await _setBudget(tester, '12000000');
      await tapPlan(tester);
      await _tap(tester, _inSheet(find.text('Bỏ qua')));
      await _tap(tester, find.byType(BackButton));
      await _tap(tester, find.widgetWithText(AppButton, L10n.discardDraftConfirm));
      expect(find.byType(TripInfoScreen), findsNothing);

      await _tap(tester, find.text('Mở'));
      await tapPlan(tester);
      expect(find.text(_askPeople), findsOneWidget);
    });

    testWidgets('TC-13 · PATCH trả 409: hộp "Tải lại", không mở màn chờ', (tester) async {
      final rig = await _pump(
        tester,
        server(patch: (_) => _error('TRIP_VERSION_CONFLICT', 409, message: _conflict)),
      );
      await tapPlan(tester);
      await _tap(tester, _inSheet(find.text('Lên lịch')));
      expect(_inDialog(find.text(_conflict)), findsOneWidget);
      expect(_inDialog(find.text('Tải lại')), findsOneWidget);
      expect(find.byType(PlanningScreen), findsNothing);
      expect(rig.planStarts, isEmpty);
    });

    testWidgets('TC-06 · "Lưu thay đổi": một PATCH, không hỏi', (tester) async {
      final rig = await _pump(tester, server());
      await _setBudget(tester, '12000000');
      await _save(tester);
      expect(find.text(_askPeople), findsNothing);
      expect(rig.adapter.patches, hasLength(1));
      expect(find.byType(TripInfoScreen), findsNothing);
    });

    testWidgets('TC-07 · AI đang lên lịch chuyến khác: báo đợi, không hỏi, không PATCH', (tester) async {
      final rig = await _pump(tester, server());
      rig.state.running = PlanningJob(draft: TripDraft(), trip: rig.state.previewTrip(TripDraft()));
      await tapPlan(tester);
      expect(find.text(L10n.planningOtherTrip), findsOneWidget);
      expect(find.text(_askPeople), findsNothing);
      expect(rig.adapter.patches, isEmpty);
      expect(find.byType(PlanningScreen), findsNothing);
    });

    testWidgets('TC-14 · đang tải: không có nút lên lịch, không có tấm', (tester) async {
      final pending = Completer<ResponseBody>();
      await _pump(tester, _Server(get: (_) => pending.future), open: false);
      await _tapNoSettle(tester, find.text('Mở'));
      expect(find.byType(TripInfoScreen), findsOneWidget);
      expect(find.text(L10n.homePlan), findsNothing);
      expect(find.text(_askPeople), findsNothing);
      pending.complete(_ok(_trip()));
      await tester.pumpAndSettle();
    });

    testWidgets('§6 · 404 trong lúc tấm mở: đóng cả tấm và màn, không gửi gì', (tester) async {
      var gone = false;
      final rig = await _pump(
        tester,
        _Server(get: (_) => gone ? _error('TRIP_NOT_FOUND', 404) : _ok(_trip(people: null))),
      );
      await tapPlan(tester);
      expect(find.text(_askPeople), findsOneWidget);

      gone = true;
      ProviderScope.containerOf(
        tester.element(find.byType(TripInfoScreen)),
        listen: false,
      ).invalidate(tripEditControllerProvider(_tripId));
      await tester.pumpAndSettle();

      expect(find.text(_askPeople), findsNothing);
      expect(find.byType(TripInfoScreen), findsNothing);
      expect(find.text('Mở'), findsOneWidget);
      expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
      expect(rig.adapter.patches, isEmpty);
      expect(rig.planStarts, isEmpty);
    });
  });

  group('TASK-099 · giờ đi và về, chuyến trên máy chủ', () {
    Finder inRow(String text) => find.descendant(of: _timeRow(), matching: find.text(text));

    testWidgets('TC-15 · còn phương án chờ, đổi giờ đi: không hỏi, một PATCH chỉ có version và departureTime', (tester) async {
      final rig = await _pump(tester, _Server(get: (_) => _ok(_trip(planning: _running))));
      expect(inRow('Đi 07:30, Về 18:00'), findsOneWidget);
      await _openTimes(tester);
      await _pickTime(tester, 'Giờ đi', 9, 0);
      await _doneTimes(tester);
      await _save(tester);

      expect(find.text(_discardTitle), findsNothing);
      expect(rig.adapter.patches.single.data, {'version': 4, 'departureTime': '09:00'});
      expect(find.text('Đã lưu'), findsOneWidget);
    });

    testWidgets('AC-8 · xoá giờ về ở chuyến đã có lịch: gửi null, không báo lịch chưa khớp', (tester) async {
      final rig = await _pump(tester, _Server(get: (_) => _ok(_trip(hasItinerary: true))));
      await _openTimes(tester);
      await _tap(tester, find.byTooltip('Xoá giờ về'));
      await _doneTimes(tester);
      expect(find.text(_mismatch), findsNothing);
      await _save(tester);
      expect(rig.adapter.patches.single.data, {'version': 4, 'returnTime': null});
    });

    for (final hasItinerary in [false, true]) {
      testWidgets('TC-16 · tải về đã ngược giờ, đổi ngân sách, ${hasItinerary ? 'đã' : 'chưa'} có lịch: chặn tới khi sửa giờ', (tester) async {
        final trip = _trip(hasItinerary: hasItinerary, from: 10, to: 10, go: '18:00', back: '08:00')
          ..['destinations'] = [
            {'destinationId': _daNang, 'name': 'Đà Nẵng', 'order': 1},
          ];
        final rig = await _pump(tester, _Server(get: (_) => _ok(trip)));
        await _setBudget(tester, '12000000');

        expect(inRow(_timesReversed), findsOneWidget);
        if (hasItinerary) {
          expect(_button(tester, L10n.saveChanges).onPressed, isNull);
        } else {
          expect(_button(tester, L10n.homePlan).onPressed, isNull);
          expect(find.text(L10n.saveChanges), findsNothing);
        }

        await _openTimes(tester);
        await _pickTime(tester, 'Giờ về', 20, 0);
        await _doneTimes(tester);
        expect(find.text(_timesReversed), findsNothing);
        await _save(tester);
        expect(rig.adapter.patches.single.data, {'version': 4, 'budgetVnd': 12000000, 'returnTime': '20:00'});
      });
    }

    testWidgets('TC-17 · 07:32 từ máy chủ: "Huỷ" ở bảng rồi "Xong" ở tấm thì không có thay đổi', (tester) async {
      await _pump(tester, _Server(get: (_) => _ok(_trip(go: '07:32', back: null))));
      expect(inRow('Đi 07:32'), findsOneWidget);
      await _openTimes(tester);
      await _tap(tester, _inSheet(find.text('Giờ đi')));
      await _tap(tester, _inDialog(find.text('Huỷ')));
      await _doneTimes(tester);
      expect(inRow('Đi 07:32'), findsOneWidget);
      expect(find.text(L10n.saveChanges), findsNothing);
    });

    testWidgets('TC-21 · đang tải: chưa có dòng "Giờ đi và về"', (tester) async {
      final pending = Completer<ResponseBody>();
      await _pump(tester, _Server(get: (_) => pending.future), open: false);
      await _tapNoSettle(tester, find.text('Mở'));
      expect(find.byType(Skeleton), findsOneWidget);
      expect(find.text('Giờ đi và về'), findsNothing);
      pending.complete(_ok(_trip()));
      await tester.pumpAndSettle();
      expect(find.text('Giờ đi và về'), findsOneWidget);
    });

    testWidgets('409 rồi "Tải lại": hai giờ lấy theo bản mới', (tester) async {
      var reads = 0;
      await _pump(
        tester,
        _Server(
          get: (_) => ++reads == 1 ? _ok(_trip()) : _ok(_trip(version: 5, go: '10:15', back: null)),
          patch: (_) => _error('TRIP_VERSION_CONFLICT', 409, message: _conflict),
        ),
      );
      await _openTimes(tester);
      await _pickTime(tester, 'Giờ đi', 9, 0);
      await _doneTimes(tester);
      await _save(tester);
      await _tap(tester, _inDialog(find.text('Tải lại')));
      expect(inRow('Đi 10:15'), findsOneWidget);
    });
  });

  group('TASK-083 · thứ tự điểm đến trên chuyến đã có', () {
    testWidgets('TC-18 · đã có lịch: gọi bằng train, áp đề xuất hiện cảnh báo rồi một PATCH đúng body', (tester) async {
      final order = _swapOrder();
      final rig = await _pump(tester, _Server(get: (_) => _ok(_trip(hasItinerary: true))), order: order);
      expect(order.calls.single.transport, 'train');
      expect(find.text(_mismatch), findsNothing);

      await _applySuggested(tester);

      expect(find.text(_mismatch), findsOneWidget);
      expect(rig.adapter.patches, isEmpty);
      await _save(tester);
      expect(rig.adapter.patches, hasLength(1));
      expect(rig.adapter.patches.single.data, {'version': 4, 'destinationIds': [_hoiAn, _daNang]});
    });

    testWidgets('TC-23 · đang lên lịch: áp đề xuất rồi lưu thì hỏi bỏ phương án', (tester) async {
      final rig = await _pump(tester, _Server(get: (_) => _ok(_trip(planning: _running))), order: _swapOrder());
      await _applySuggested(tester);

      await _save(tester);
      expect(_inDialog(find.text(_discardTitle)), findsOneWidget);
      await _tap(tester, _inDialog(find.text(_keep)));
      expect(rig.adapter.patches, isEmpty);

      await _save(tester);
      await _tap(tester, _inDialog(find.text(_discardConfirm)));
      expect(rig.adapter.patches, hasLength(1));
      expect(rig.adapter.patches.single.data, {'version': 4, 'destinationIds': [_hoiAn, _daNang]});
    });

    Map<String, dynamic> noIntercity() => _trip()..['intercityTransport'] = null;

    testWidgets('TC-25 · intercityTransport null, chưa sửa: "Lưu thay đổi" không hiện, quay lại không hỏi, không PATCH', (tester) async {
      final order = FakeDestinationOrderRepository();
      final rig = await _pump(tester, _Server(get: (_) => _ok(noIntercity())), order: order);
      expect(order.calls.single.transport, 'private_car');
      expect(find.text('Di chuyển 2 giờ'), findsOneWidget);
      expect(find.text('Xe máy'), findsOneWidget);
      expect(find.text(L10n.saveChanges), findsNothing);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(TripInfoScreen), findsNothing);
      expect(rig.adapter.patches, isEmpty);
    });

    testWidgets('TC-25 · intercityTransport null, đổi thứ tự rồi lưu: PATCH không có intercityTransport', (tester) async {
      final rig = await _pump(tester, _Server(get: (_) => _ok(noIntercity())), order: FakeDestinationOrderRepository());
      await _tap(tester, find.text(L10n.destinationOrder));
      await _tap(tester, find.byIcon(Icons.keyboard_arrow_down).first);
      await _tap(tester, find.widgetWithText(AppButton, L10n.orderUse));

      await _save(tester);

      expect(rig.adapter.patches.single.data, {'version': 4, 'destinationIds': [_hoiAn, _daNang]});
    });
  });

  testWidgets('TC-08 · RD-11 → Quản lý chuyến đi: GET chi tiết, RD-31 đủ thông tin của chuyến', (tester) async {
    final rig = await _pump(tester, _Server(), home: const TripsScreen());

    await _tap(tester, find.byIcon(Icons.more_vert));
    await _tap(tester, find.text(_vi.tripsManage));
    await _tap(tester, find.text('Điểm đến và ngày đi'));

    // TASK-163 §11 Q2 (Type B, Sang chốt 29/12): RD-11d đọc một lần, RD-31 đọc một lần.
    expect(rig.adapter.gets, hasLength(2));
    expect(find.text(L10n.infoTripInfo), findsOneWidget);
    expect(find.text(dateRange(_day(10), _day(12))), findsOneWidget);
    expect(find.text('10.000.000 đ'), findsOneWidget);
    expect(find.text('3 người'), findsOneWidget);
    expect(find.text('Ẩm thực, Văn hoá – lịch sử'), findsOneWidget);
    expect(find.text('Tàu hoả, Xe máy'), findsOneWidget);
    // Theo `order`: Đà Nẵng đứng trước Hội An.
    expect(tester.getTopLeft(find.text('Đà Nẵng')).dx, lessThan(tester.getTopLeft(find.text('Hội An')).dx));
    expect(find.text(L10n.saveForLater), findsNothing);
    expect(find.text(L10n.saveChanges), findsNothing);
  });

  testWidgets('TC-09 · đang tải: khung chờ, tiêu đề "Thông tin chuyến", chưa có nút', (tester) async {
    final pending = Completer<ResponseBody>();
    await _pump(tester, _Server(get: (_) => pending.future), open: false);
    await tester.tap(find.text('Mở'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(Skeleton), findsOneWidget);
    expect(find.text(L10n.infoTripInfo), findsOneWidget);
    expect(find.byType(AppButton), findsNothing);

    pending.complete(_ok(_trip()));
    await tester.pumpAndSettle();
    expect(find.text('10.000.000 đ'), findsOneWidget);
  });

  for (final (name, fail, message) in <(String, FutureOr<ResponseBody> Function(RequestOptions), String)>[
    ('lỗi 500', (_) => _error('COMMON_INTERNAL_ERROR', 500), _vi.stateErrorMessage),
    ('mất mạng', _offline, _vi.stateOfflineMessage),
  ]) {
    testWidgets('TC-09 · $name khi tải: câu đúng + "Thử lại" gọi lại GET', (tester) async {
      var broken = true;
      final rig = await _pump(tester, _Server(get: (o) => broken ? fail(o) : _ok(_trip())));
      expect(find.text(message), findsOneWidget);

      broken = false;
      await _tap(tester, find.text(_vi.stateRetry));

      expect(rig.adapter.gets, hasLength(2));
      expect(find.text('10.000.000 đ'), findsOneWidget);
    });
  }

  testWidgets('TC-09 · 404 khi tải: báo "Không tìm thấy chuyến đi." và đóng màn', (tester) async {
    await _pump(tester, _Server(get: (_) => _error('TRIP_NOT_FOUND', 404)));

    expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
    expect(find.byType(TripInfoScreen), findsNothing);
  });

  testWidgets('TC-10 · đổi ngân sách → lưu: một PATCH chỉ có version và budgetVnd, "Đã lưu", màn đóng', (tester) async {
    final rig = await _pump(tester, _Server());

    await _setBudget(tester, '12000000');
    await _save(tester);

    final patch = rig.adapter.patches.single;
    expect(patch.data, {'version': 4, 'budgetVnd': 12000000});
    expect(patch.contentType, 'application/merge-patch+json');
    expect(patch.headers.containsKey('Idempotency-Key'), isFalse);
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(find.byType(TripInfoScreen), findsNothing);
  });

  testWidgets('TC-10 · lưu xong quay về RD-11 thì đọc lại danh sách', (tester) async {
    final rig = await _pump(tester, _Server(), home: const TripsScreen());
    await _tap(tester, find.byIcon(Icons.more_vert));
    await _tap(tester, find.text(_vi.tripsManage));
    await _tap(tester, find.text('Điểm đến và ngày đi'));
    expect(rig.adapter.lists, 1);

    await _setBudget(tester, '12000000');
    await _save(tester);

    // TASK-163 §11 Q2 (Type B, Sang chốt 29/12): lưu xong về RD-11d, quay lại RD-11 mới đọc lại danh sách.
    expect(rig.adapter.lists, 1);
    await _tap(tester, find.byType(BackButton));
    expect(rig.adapter.lists, 2);
  });

  testWidgets('TC-11 · đã có lịch: đổi ngày hiện câu AC-AI-23.1 trước khi lưu; đổi lại thì mất', (tester) async {
    final rig = await _pump(tester, _Server(get: (_) => _ok(_trip(hasItinerary: true))));
    expect(find.text(_mismatch), findsNothing);

    await _setDates(tester, 11, 12);
    expect(find.text(_mismatch), findsOneWidget);
    await _setDates(tester, 10, 12);
    expect(find.text(_mismatch), findsNothing);
    expect(_button(tester, L10n.saveChanges).onPressed, isNull);
    expect(rig.adapter.patches, isEmpty);
  });

  testWidgets('TC-11 · đã có lịch: đổi điểm đến hiện câu cảnh báo', (tester) async {
    await _pump(tester, _Server(get: (_) => _ok(_trip(hasItinerary: true))));

    await _removeHoiAn(tester);

    expect(find.text(_mismatch), findsOneWidget);
  });

  testWidgets('TC-11 · đã có lịch: chỉ đổi số người, ngân sách, sở thích thì không cảnh báo', (tester) async {
    await _pump(tester, _Server(get: (_) => _ok(_trip(hasItinerary: true))));

    await _setPeople(tester);
    await _setBudget(tester, '12000000');
    await _toggleInterest(tester, 'Biển');

    expect(find.text(_mismatch), findsNothing);
    expect(_button(tester, L10n.saveChanges).onPressed, isNotNull);
  });

  testWidgets('chưa có lịch: đổi điểm đến không hiện câu cảnh báo', (tester) async {
    await _pump(tester, _Server());

    await _removeHoiAn(tester);

    expect(find.text(_mismatch), findsNothing);
  });

  testWidgets('TC-12 · đang lên lịch, đổi ngân sách: hỏi; "Không lưu" không gửi, "Lưu và bỏ phương án" gửi một PATCH', (tester) async {
    final rig = await _pump(tester, _Server(get: (_) => _ok(_trip(planning: _running))));
    await _setBudget(tester, '12000000');

    await _save(tester);
    expect(find.text(_discardTitle), findsOneWidget);
    expect(find.text(_discardBody), findsOneWidget);
    expect(_button(tester, _discardConfirm).variant, AppButtonVariant.destructive);
    await _tap(tester, _inDialog(find.text(_keep)));
    expect(rig.adapter.patches, isEmpty);
    expect(find.text('12.000.000 đ'), findsOneWidget);

    await _save(tester);
    await _tap(tester, _inDialog(find.text(_discardConfirm)));
    expect(rig.adapter.patches.single.data, {'version': 4, 'budgetVnd': 12000000});
    expect(find.byType(TripInfoScreen), findsNothing);
  });

  testWidgets('TC-13 · đang lên lịch, chỉ đổi sở thích: không hỏi, gửi PATCH', (tester) async {
    final rig = await _pump(tester, _Server(get: (_) => _ok(_trip(planning: _running))));
    await _toggleInterest(tester, 'Biển');

    await _save(tester);

    expect(find.text(_discardTitle), findsNothing);
    expect(rig.adapter.patches.single.data, {
      'version': 4,
      'interests': ['food', 'beach', 'culture_history'],
    });
  });

  testWidgets('có lịch và đang lên lịch: đổi ngày thì vừa hiện cảnh báo vừa hỏi khi lưu', (tester) async {
    await _pump(tester, _Server(get: (_) => _ok(_trip(hasItinerary: true, planning: _running))));
    await _setDates(tester, 11, 12);

    expect(find.text(_mismatch), findsOneWidget);
    await _save(tester);
    expect(find.text(_discardTitle), findsOneWidget);
  });

  testWidgets('TC-14 · 409: hộp thoại câu máy chủ → "Tải lại" đọc bản mới, bỏ thay đổi, không ghi đè', (tester) async {
    var reads = 0;
    final rig = await _pump(
      tester,
      _Server(
        get: (_) => _ok(++reads == 1 ? _trip() : _trip(version: 5, budget: 20000000)),
        patch: (o) => (o.data as Map)['version'] == 4
            ? _error('TRIP_VERSION_CONFLICT', 409, message: _conflict)
            : _ok(_trip(version: 6)),
      ),
    );
    await _setBudget(tester, '12000000');
    await _save(tester);

    expect(_inDialog(find.text(_conflict)), findsOneWidget);
    // Chạm ra ngoài không đóng: chỉ còn đường tải lại.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await _tap(tester, _inDialog(find.text('Tải lại')));

    expect(rig.adapter.gets, hasLength(2));
    expect(rig.adapter.patches, hasLength(1));
    expect(find.text('20.000.000 đ'), findsOneWidget);
    expect(find.text('12.000.000 đ'), findsNothing);
    expect(find.text(L10n.saveChanges), findsNothing);

    await _setPeople(tester);
    await _save(tester);
    expect(rig.adapter.patches.last.data, {'version': 5, 'travelerCount': 4});
  });

  testWidgets('TC-15 · mất mạng khi lưu: banner + "Thử lại", giữ nháp; lần hai cùng patch, cùng version', (tester) async {
    var broken = true;
    final rig = await _pump(tester, _Server(patch: (o) => broken ? _offline(o) : _ok(_trip(version: 5))));
    await _setBudget(tester, '12000000');
    await _save(tester);

    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(find.text('12.000.000 đ'), findsOneWidget);
    expect(find.byType(TripInfoScreen), findsOneWidget);

    broken = false;
    await _tap(tester, find.widgetWithText(TextButton, L10n.retry));

    expect(rig.adapter.patches, hasLength(2));
    expect(rig.adapter.patches[1].data, rig.adapter.patches[0].data);
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(find.byType(TripInfoScreen), findsNothing);
  });

  testWidgets('"Thử lại" sau khi đã đồng ý bỏ phương án thì không hỏi lần nữa', (tester) async {
    var broken = true;
    final rig = await _pump(
      tester,
      _Server(
        get: (_) => _ok(_trip(planning: _running)),
        patch: (o) => broken ? _offline(o) : _ok(_trip(version: 5)),
      ),
    );
    await _setBudget(tester, '12000000');
    await _save(tester);
    await _tap(tester, _inDialog(find.text(_discardConfirm)));

    broken = false;
    await _tap(tester, find.widgetWithText(TextButton, L10n.retry));

    expect(find.byType(AlertDialog), findsNothing);
    expect(rig.adapter.patches, hasLength(2));
  });

  testWidgets('5xx khi lưu: banner lỗi chung + "Thử lại", không lộ câu của máy chủ, giữ nháp', (tester) async {
    await _pump(tester, _Server(patch: (_) => _error('COMMON_INTERNAL_ERROR', 500, message: 'stacktrace')));
    await _setBudget(tester, '12000000');
    await _save(tester);

    expect(find.text(_vi.stateErrorMessage), findsOneWidget);
    expect(find.textContaining('stacktrace'), findsNothing);
    expect(find.widgetWithText(TextButton, L10n.retry), findsOneWidget);
    expect(find.text('12.000.000 đ'), findsOneWidget);
  });

  testWidgets('422 khi lưu: messageVi dưới đúng dòng, không có "Thử lại"', (tester) async {
    const message = 'Ngân sách phải lớn hơn 0.';
    await _pump(
      tester,
      _Server(
        patch: (_) => _error(
          'TRIP_VALIDATION_FAILED',
          422,
          fields: [
            {'field': 'budgetVnd', 'code': 'TRIP_BUDGET_NOT_POSITIVE', 'messageVi': message},
          ],
        ),
      ),
    );
    await _setBudget(tester, '12000000');
    await _save(tester);

    final row = find.ancestor(of: find.text(L10n.budgetWholeTrip), matching: find.byType(InkWell)).first;
    expect(find.descendant(of: row, matching: find.text(message)), findsOneWidget);
    expect(find.widgetWithText(TextButton, L10n.retry), findsNothing);
  });

  testWidgets('404 khi lưu: báo "Không tìm thấy chuyến đi." và đóng màn', (tester) async {
    await _pump(tester, _Server(patch: (_) => _error('TRIP_NOT_FOUND', 404)));
    await _setBudget(tester, '12000000');
    await _save(tester);

    expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
    expect(find.byType(TripInfoScreen), findsNothing);
  });

  testWidgets('TC-18 · chưa có lịch, đổi ngân sách → "Lên lịch với AI": PATCH trước, rồi màn chờ với đúng id', (tester) async {
    final rig = await _pump(tester, _Server(patch: (_) => _ok(_trip(version: 5, budget: 12000000))));
    await _setBudget(tester, '12000000');

    await _tapNoSettle(tester, find.widgetWithText(AppButton, L10n.homePlan));

    expect(rig.adapter.patches.single.data, {'version': 4, 'budgetVnd': 12000000});
    expect(tester.widget<PlanningScreen>(find.byType(PlanningScreen)).serverTripId, _tripId);
    expect(rig.planStarts, [(_tripId, 1)]);
    expect(rig.state.trips, isEmpty);
  });

  testWidgets('"Lên lịch với AI" khi chưa đổi gì: mở thẳng, không PATCH', (tester) async {
    final rig = await _pump(tester, _Server());

    await _tapNoSettle(tester, find.widgetWithText(AppButton, L10n.homePlan));

    expect(rig.adapter.patches, isEmpty);
    expect(rig.planStarts, [(_tripId, 0)]);
  });

  testWidgets('"Lên lịch với AI" khi đang lên lịch chuyến khác: báo đợi, không PATCH, không mở màn chờ', (tester) async {
    final rig = await _pump(tester, _Server());
    rig.state.running = PlanningJob(draft: TripDraft(), trip: rig.state.previewTrip(TripDraft()));
    await _setBudget(tester, '12000000');

    await _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));

    expect(find.text(L10n.planningOtherTrip), findsOneWidget);
    expect(rig.adapter.patches, isEmpty);
    expect(find.byType(PlanningScreen), findsNothing);
  });

  testWidgets('"Lên lịch với AI" mà PATCH lỗi: không mở màn chờ; "Thử lại" lưu được rồi mới mở', (tester) async {
    var broken = true;
    final rig = await _pump(tester, _Server(patch: (o) => broken ? _offline(o) : _ok(_trip(version: 5, budget: 12000000))));
    await _setBudget(tester, '12000000');
    await _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));
    expect(find.byType(PlanningScreen), findsNothing);
    expect(rig.planStarts, isEmpty);

    broken = false;
    await _tapNoSettle(tester, find.widgetWithText(TextButton, L10n.retry));

    expect(rig.planStarts, [(_tripId, 2)]);
    expect(find.byType(PlanningScreen), findsOneWidget);
  });

  testWidgets('quay lại RD-31 sau khi đã lên lịch: chỉ còn "Lưu thay đổi", lưu thì hỏi bỏ phương án', (tester) async {
    await _pump(tester, _Server(patch: (_) => _ok(_trip(version: 5, budget: 12000000))));
    await _setBudget(tester, '12000000');
    await _tapNoSettle(tester, find.widgetWithText(AppButton, L10n.homePlan));
    // Như quay lại từ màn so sánh phương án: màn chờ bị gỡ, RD-31 còn ở dưới.
    Navigator.of(tester.element(find.byType(PlanningScreen))).pop();
    await tester.pumpAndSettle();

    expect(find.text(L10n.homePlan), findsNothing);
    expect(_button(tester, L10n.saveChanges).onPressed, isNull);
    await _setPeople(tester);
    await _save(tester);
    expect(find.text(_discardTitle), findsOneWidget);
  });

  for (final (name, trip) in [
    ('đã có lịch', _trip(hasItinerary: true)),
    ('còn phương án chờ', _trip(planning: _running)),
  ]) {
    testWidgets('TC-19 · $name: chân màn chỉ có nút chính "Lưu thay đổi", mờ khi chưa đổi', (tester) async {
      await _pump(tester, _Server(get: (_) => _ok(trip)));

      expect(find.text(L10n.homePlan), findsNothing);
      expect(_button(tester, L10n.saveChanges).variant, AppButtonVariant.primary);
      expect(_button(tester, L10n.saveChanges).onPressed, isNull);
    });
  }

  testWidgets('chuyến đang đi: mở lịch chọn ngày không lỗi; đổi ngân sách không gửi startDate', (tester) async {
    final rig = await _pump(tester, _Server(get: (_) => _ok(_trip(from: -2, to: 3, hasItinerary: true))));

    await _tap(tester, find.text(L10n.dates));
    expect(tester.takeException(), isNull);
    expect(find.byType(BottomSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();

    await _setBudget(tester, '12000000');
    await _save(tester);
    expect(rig.adapter.patches.single.data, {'version': 4, 'budgetVnd': 12000000});
  });

  testWidgets('đang lưu: nút hiện vòng chờ, không chạm được ô nào', (tester) async {
    final pending = Completer<ResponseBody>();
    final rig = await _pump(tester, _Server(patch: (_) => pending.future));
    await _setBudget(tester, '12000000');

    await tester.tap(find.widgetWithText(AppButton, L10n.saveChanges));
    await tester.pump();

    expect(_button(tester, L10n.saveChanges).busy, isTrue);
    expect(_button(tester, L10n.homePlan).onPressed, isNull);
    await tester.tap(find.text(L10n.budgetWholeTrip), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BottomSheet), findsNothing);
    expect(rig.adapter.patches, hasLength(1));

    pending.complete(_ok(_trip(version: 5)));
    await tester.pumpAndSettle();
    expect(find.byType(TripInfoScreen), findsNothing);
  });

  testWidgets('360×640, cỡ chữ 130%: banner cảnh báo và hộp "Bỏ phương án" không tràn, nút ≥48dp', (tester) async {
    await _pump(
      tester,
      _Server(get: (_) => _ok(_trip(hasItinerary: true, planning: _running))),
      size: const Size(360, 640),
      textScale: 1.3,
    );
    await _removeHoiAn(tester);
    expect(find.text(_mismatch), findsOneWidget);

    await _save(tester);

    expect(tester.takeException(), isNull);
    for (final label in [_keep, _discardConfirm]) {
      expect(tester.getSize(find.widgetWithText(AppButton, label)).height, greaterThanOrEqualTo(48));
    }
  });

  group('Review TASK-026 · tải lại, hộp 409, đóng đúng màn', () {
    /// `GET` lần đầu trả chuyến mẫu, các lần sau lấy lần lượt từ [later]; `PATCH` luôn 409.
    _Server conflicting(List<FutureOr<ResponseBody> Function()> later) {
      var reads = 0;
      return _Server(
        get: (_) => ++reads == 1 ? _ok(_trip()) : later[reads - 2](),
        patch: (_) => _error('TRIP_VERSION_CONFLICT', 409, message: _conflict),
      );
    }

    Future<void> saveThenReload(WidgetTester tester) async {
      await _setBudget(tester, '12000000');
      await _save(tester);
      await _tapNoSettle(tester, _inDialog(find.text('Tải lại')));
    }

    void expectLoading(WidgetTester tester) {
      expect(find.byType(Skeleton), findsOneWidget);
      expect(find.text(L10n.infoTripInfo), findsOneWidget);
      expect(find.byType(AppButton), findsNothing);
    }

    testWidgets('"Tải lại" đang chờ: trạng thái đang tải, không giữ form cũ', (tester) async {
      final pending = Completer<ResponseBody>();
      await _pump(tester, conflicting([() => pending.future]));
      await saveThenReload(tester);

      expectLoading(tester);

      pending.complete(_ok(_trip(version: 5, budget: 20000000)));
      await tester.pumpAndSettle();
      expect(find.text('20.000.000 đ'), findsOneWidget);
    });

    testWidgets('tải lại lỗi: câu lỗi + "Thử lại" → đang tải → dữ liệu mới', (tester) async {
      final pending = Completer<ResponseBody>();
      await _pump(tester, conflicting([() => _error('COMMON_INTERNAL_ERROR', 500), () => pending.future]));
      await saveThenReload(tester);
      await tester.pumpAndSettle();
      expect(find.text(_vi.stateErrorMessage), findsOneWidget);

      await _tapNoSettle(tester, find.text(_vi.stateRetry));
      expectLoading(tester);
      expect(find.text(_vi.stateErrorMessage), findsNothing);

      pending.complete(_ok(_trip(version: 5, budget: 20000000)));
      await tester.pumpAndSettle();
      expect(find.text('20.000.000 đ'), findsOneWidget);
    });

    testWidgets('404 khi tải lại: báo "Không tìm thấy chuyến đi." và đóng màn', (tester) async {
      await _pump(tester, conflicting([() => _error('TRIP_NOT_FOUND', 404)]));
      await saveThenReload(tester);
      await tester.pumpAndSettle();

      expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
      expect(find.byType(TripInfoScreen), findsNothing);
      expect(find.text('Mở'), findsOneWidget);
    });

    testWidgets('nút back của Android không đóng hộp 409', (tester) async {
      await _pump(tester, conflicting([]));
      await _setBudget(tester, '12000000');
      await _save(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(_inDialog(find.text(_conflict)), findsOneWidget);
      expect(find.byType(TripInfoScreen), findsOneWidget);
    });

    testWidgets('quay lại lúc đang tải rồi mới nhận 404: không đóng nhầm màn bên dưới', (tester) async {
      final pending = Completer<ResponseBody>();
      Widget step(String label, Widget next) => Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => next)),
            child: Text(label),
          ),
        ),
      );
      await _pump(
        tester,
        _Server(get: (_) => pending.future),
        home: step('Tới màn giữa', step('Vào RD-31', const TripInfoScreen.server(tripId: _tripId))),
      );
      await _tap(tester, find.text('Tới màn giữa'));
      await _tapNoSettle(tester, find.text('Vào RD-31'));

      await tester.binding.handlePopRoute();
      await tester.pump();
      pending.complete(_error('TRIP_NOT_FOUND', 404));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pumpAndSettle();

      expect(find.byType(TripInfoScreen), findsNothing);
      expect(find.text('Vào RD-31'), findsOneWidget);
    });

    testWidgets('404 khi đang có hộp thoại trên RD-31: đóng cả hộp và RD-31, không kẹt màn trống', (tester) async {
      final pending = Completer<ResponseBody>();
      await _pump(tester, _Server(get: (_) => pending.future), open: false);
      await _tapNoSettle(tester, find.text('Mở'));
      unawaited(
        showDialog<void>(
          context: tester.element(find.byType(TripInfoScreen)),
          builder: (_) => const AlertDialog(content: Text('Hộp đang mở')),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      pending.complete(_error('TRIP_NOT_FOUND', 404));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();

      expect(find.text('Hộp đang mở'), findsNothing);
      expect(find.byType(TripInfoScreen), findsNothing);
      expect(find.text('Mở'), findsOneWidget);
      expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
    });
  });
}
