// TASK-051 · TC-07, TC-08, TC-09, TC-13: RD-63 nhánh server đọc lịch qua repository (bản giả trong test),
// RD-57 mở bằng `Activity.id` của máy chủ, thao tác sửa báo "chưa hỗ trợ", RD-11 luôn mở nhánh server.

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import 'package:travel_connect/core/shared/trip_expense/domain/trip_expense.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';
import 'package:travel_connect/features/itinerary/presentation/activity_detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/cost_estimate_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_plan_days.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_optimization.dart';
import 'package:travel_connect/features/itinerary/state/activity_detail_controller.dart';
import 'package:travel_connect/features/itinerary/state/itinerary_optimize_controller.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';
import 'package:travel_connect/features/share/presentation/share_trip_sheet.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/trip_create/data/remote_trip_edit_repository.dart';
import 'package:travel_connect/features/trip_create/data/trip_edit_api.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/trip_edit_controller.dart';
import 'package:travel_connect/features/trips/presentation/trip_manage_screen.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_server_itinerary.dart';
import '../../../support/fake_trip_expense_repository.dart';
import '../../../support/fake_trip_memory_repository.dart';
import '../../../support/optimization_fixture.dart';
import '../../../support/sample_plan.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _destId = '01900000-0000-7000-8000-000000000002';
const _hueId = '01900000-0000-7000-8000-000000000003';

/// Repository giả của test: `load` trả lần lượt [replies]; hàm sửa trả "chưa hỗ trợ" như bản nối backend.
class _Repo implements ItineraryRepository, ItinerarySaveRepository {
  final replies = <FutureOr<Result<Itinerary>> Function()>[];
  final loads = <String>[];
  var edits = 0;

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loads.add(tripId);
    return replies.length > 1 ? replies.removeAt(0)() : replies.single();
  }

  Future<Result<T>> _edit<T>() async {
    edits++;
    return const Err(UnsupportedFailure());
  }

  /// TASK-120: đổi giờ, ngày, xoá đi đường `PUT` cả lịch.
  @override
  Future<Result<Itinerary>> saveActivities(String tripId, ItinerarySaveDraft draft) => _edit();
  @override
  Future<Result<Itinerary>> removeSuggestion(String tripId, String suggestionId, int version) => _edit();
  @override
  Future<Result<ItineraryEdit>> updateActivity(String tripId, String activityId, ActivityPatch patch) => _edit();
  @override
  Future<Result<ItineraryEdit>> reorderDay(
    String tripId,
    DateTime date,
    List<({String activityId, int version})> items,
  ) => _edit();
  @override
  Future<Result<ItineraryEdit>> deleteActivity(String tripId, String activityId, int version) => _edit();
  @override
  Future<Result<ItineraryEdit>> undo(String tripId, String undoToken) => _edit();
  @override
  Future<Result<List<PlaceCandidate>>> searchPlaces(String tripId, {ActivityKind? kind, String? destinationId}) =>
      _edit();
  @override
  Future<Result<ItineraryEdit>> swapBackup(String tripId, String activityId, int version) => _edit();
}

ActivityPlace _place(String name, ActivityKind type) => ActivityPlace(
  id: 'p-$name',
  origin: PlaceOrigin.unknown,
  type: type,
  name: name,
  destinationId: _destId,
  rating: null,
  ratingCount: null,
  openingHours: const OpeningHours(status: DataStatus.unknown),
  price: const PlacePrice(status: DataStatus.unknown),
  providerUrl: null,
);

ItineraryActivity _act(
  String id,
  String name,
  int start,
  int end, {
  ActivityKind kind = ActivityKind.attraction,
  int position = 1,
}) => ItineraryActivity(
  id: id,
  version: 4,
  position: position,
  kind: kind,
  date: DateTime(2026, 12, 1),
  startTime: start,
  endTime: end,
  durationMinutes: end - start,
  place: _place(name, kind),
  isPinned: false,
  warnings: const [],
);

/// Hai ngày: ngày 1 có Chùa Linh Ứng (10:00–11:00) và Mì Quảng Bà Mua; ngày 2 trống (AC-03).
Itinerary _itinerary() => Itinerary(
  tripId: _tripId,
  version: 4,
  days: [
    ItineraryDay(
      date: DateTime(2026, 12, 1),
      dayIndex: 1,
      destinationId: _destId,
      activities: [
        _act('a-1', 'Chùa Linh Ứng', 600, 660),
        _act('a-2', 'Mì Quảng Bà Mua', 720, 780, kind: ActivityKind.dining, position: 2),
      ],
      legs: const [],
    ),
    ItineraryDay(date: DateTime(2026, 12, 2), dayIndex: 2, destinationId: _destId, activities: const [], legs: const []),
  ],
);

/// TASK-026: máy chủ giả cho RD-31 mở từ Lịch trình (`GET`, `PATCH /trip/trips/{id}`).
class _TripAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  Iterable<String> get calls => requests.map((r) => '${r.method} ${r.path}');

  /// Có thì giữ phản hồi tới khi hoàn thành.
  Completer<void>? gate;
  var status = 200;
  /// Nơi đến của chuyến, theo thứ tự.
  var stops = [(id: _destId, name: 'Đà Nẵng')];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    await gate?.future;
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'data': {
          'id': _tripId,
          'version': options.method == 'PATCH' ? 5 : 4,
          'destinations': [
            for (final (i, s) in stops.indexed) {'destinationId': s.id, 'name': s.name, 'order': i + 1},
          ],
          'startDate': '2026-12-01',
          'endDate': '2026-12-02',
          'budgetVnd': options.method == 'PATCH' ? 12000000 : 10000000,
          'hasItinerary': true,
          'itineraryMismatch': false,
          'planning': null,
        },
      }),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _detailCall = 'GET /api/app/v1/trip/trips/$_tripId';

/// Trạng thái chia sẻ của chuyến khi mở tấm RD-14 từ menu.
class _Shares extends Fake implements TripShareRepository {
  _Shares(this.result);

  final Result<TripShare> result;
  final reads = <String>[];

  @override
  Future<Result<TripShare>> fetch(String tripId) async {
    reads.add(tripId);
    return result;
  }
}

const _private = TripShare(tripId: _tripId, level: ShareLevel.private, showDates: false, showCost: false);

/// [manage]: `true` thì RD-11d đọc chuyến qua [trips] như RD-31 (TASK-163); mặc định giữ bản giả theo phiên cho RD-11.
Widget _host(
  Widget home, {
  required ItineraryRepository repo,
  AppState? state,
  _TripAdapter? trips,
  bool manage = false,
  _Shares? shares,
  FakeCommunityNavigator? navigator,
  FakeTripExpenseRepository? expenses,
}) {
  final appState = state ?? AppState();
  final client = ApiClient(
    baseUrl: 'https://api.test',
    tokens: StaticAccessTokenSource('id-token'),
    adapter: trips ?? _TripAdapter(),
  );
  addTearDown(client.close);
  return ProviderScope(
    retry: (_, _) => null,
    overrides: [
      itineraryRepositoryProvider.overrideWithValue(repo),
      itinerarySaveRepositoryProvider.overrideWithValue(repo as ItinerarySaveRepository),
      tripEditRepositoryProvider.overrideWithValue(RemoteTripEditRepository(api: TripEditApi(client))),
      tripManageRepositoryProvider.overrideWith(
        (ref, source) => manage
            ? RemoteTripManageRepository(api: TripManageApi(client))
            : FakeTripManageRepository(source: source),
      ),
      if (shares != null) tripShareRepositoryProvider.overrideWithValue(shares),
      communityNavigatorProvider.overrideWithValue(navigator ?? FakeCommunityNavigator()),
      if (expenses != null) tripExpenseRepositoryProvider.overrideWithValue(expenses),
      tripMemoryRepositoryProvider.overrideWithValue(FakeTripMemoryRepository()),
    ],
    child: AppScope(
      state: appState,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      ),
    ),
  );
}

const _server = ItineraryScreen.server(tripId: _tripId, title: 'Đà Nẵng 3 ngày', city: 'Đà Nẵng');

/// TASK-026 (Type B, Sang chốt 24/12): RD-31 mở chế độ máy chủ đúng chuyến, đọc `GET /trip/trips/{id}`.
/// Đi qua RD-11d thì RD-11d đã đọc chuyến một lần trước đó (TASK-163 §11 Q2): truyền [calls].
void _expectServerForm(WidgetTester tester, _TripAdapter trips, {List<String> calls = const [_detailCall]}) {
  final form = tester.widget<TripInfoScreen>(find.byType(TripInfoScreen));
  expect(form.tripId, _tripId);
  expect(form.existingTrip, isNull);
  expect(trips.calls, calls);
}

void _test(String description, Future<void> Function(WidgetTester) body) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(2400, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('TC-07 · bốn trạng thái RD-63 nhánh server', () {
    _test('đang tải → có lịch: gọi load một lần, đủ nơi và giờ', (tester) async {
      final repo = _Repo();
      final gate = Completer<Result<Itinerary>>();
      repo.replies.add(() => gate.future);
      await tester.pumpWidget(_host(_server, repo: repo));
      await _settle(tester);
      expect(find.byType(DayPlanView), findsNothing);

      gate.complete(Ok(_itinerary()));
      await tester.pumpAndSettle();

      expect(repo.loads, [_tripId]);
      expect(find.byType(DayPlanView), findsOneWidget);
      // TASK-052 TC-10: có lịch thì bỏ AppBar, nút quay lại đè lên ảnh bìa.
      expect(find.byType(AppBar), findsNothing);
      expect(find.byTooltip(L10n.back), findsOneWidget);
      expect(find.text('Chùa Linh Ứng'), findsOneWidget);
      expect(find.text('Mì Quảng Bà Mua'), findsOneWidget);
      expect(find.textContaining('10:00'), findsWidgets);
    });

    _test('ngày không có hoạt động vẫn hiện, ở trạng thái ngày còn trống (AC-03)', (tester) async {
      final repo = _Repo()..replies.add(() => Ok(_itinerary()));
      await tester.pumpWidget(_host(_server, repo: repo));
      await tester.pumpAndSettle();

      await _tap(tester, find.text('2 thg 12'));
      expect(find.text(L10n.emptyDay), findsOneWidget);
    });

    _test('lỗi máy chủ → Thử lại gọi lại load', (tester) async {
      final repo = _Repo()
        ..replies.add(() => const Err(ServerFailure(code: 'COMMON_INTERNAL_ERROR')))
        ..replies.add(() => Ok(_itinerary()));
      await tester.pumpWidget(_host(_server, repo: repo));
      await tester.pumpAndSettle();
      expect(find.text(_vi.stateErrorMessage), findsOneWidget);

      await _tap(tester, find.text(_vi.stateRetry));

      expect(repo.loads, [_tripId, _tripId]);
      expect(find.text('Chùa Linh Ứng'), findsOneWidget);
    });

    _test('mất mạng → câu mất mạng + Thử lại', (tester) async {
      final repo = _Repo()..replies.add(() => const Err(OfflineFailure()));
      await tester.pumpWidget(_host(_server, repo: repo));
      await tester.pumpAndSettle();

      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text(_vi.stateRetry), findsOneWidget);
    });

    _test('404 ITINERARY_NOT_FOUND, không có chuyến cục bộ → khối chưa có lịch, hiện Thông tin chuyến, không báo lỗi', (
      tester,
    ) async {
      final repo = _Repo()
        ..replies.add(() => const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND', messageVi: 'Chuyến đi chưa có lịch trình.')));
      await tester.pumpWidget(_host(_server, repo: repo));
      await tester.pumpAndSettle();

      expect(find.text(L10n.tripIdle), findsOneWidget);
      expect(find.text(L10n.infoTripInfo), findsOneWidget, reason: 'Sang chốt 24/12: luôn hiện, form đọc máy chủ');
      expect(find.text(_vi.stateErrorMessage), findsNothing);
      expect(find.text('Chuyến đi chưa có lịch trình.'), findsNothing);
    });

    _test('404 ITINERARY_NOT_FOUND, có chuyến cục bộ → Thông tin chuyến mở RD-31 của đúng chuyến đó', (tester) async {
      final state = AppState();
      final trip = state.addTrip(
        TripDraft(
          destinations: const [Destination(name: 'Huế', province: 'Huế')],
          start: DateTime(2026, 12, 20),
          end: DateTime(2026, 12, 21),
        ),
      );
      final repo = _Repo()..replies.add(() => const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND')));
      final trips = _TripAdapter();
      await tester.pumpWidget(
        _host(ItineraryScreen.server(tripId: _tripId, title: 'Huế', localTrip: trip), repo: repo, state: state, trips: trips),
      );
      await tester.pumpAndSettle();

      await _tap(tester, find.text(L10n.infoTripInfo));

      _expectServerForm(tester, trips);
    });

    _test('200 nhưng không có ngày nào → cùng khối chuyến chưa có lịch: biểu tượng, nút mở RD-31 của chuyến', (tester) async {
      final state = AppState();
      final trip = state.addTrip(
        TripDraft(
          destinations: const [Destination(name: 'Huế', province: 'Huế')],
          start: DateTime(2026, 12, 20),
          end: DateTime(2026, 12, 21),
        ),
      );
      final repo = _Repo()..replies.add(() => Ok(Itinerary(tripId: _tripId, version: 1, days: const [])));
      final trips = _TripAdapter();
      await tester.pumpWidget(
        _host(ItineraryScreen.server(tripId: _tripId, title: 'Huế', localTrip: trip), repo: repo, state: state, trips: trips),
      );
      await tester.pumpAndSettle();

      expect(find.text(L10n.tripIdle), findsOneWidget);
      expect(find.byIcon(Icons.event_note), findsOneWidget);
      await _tap(tester, find.text(L10n.infoTripInfo));
      _expectServerForm(tester, trips);
    });

    _test('404 TRIP_NOT_FOUND → Không tìm thấy chuyến đi, không có Thử lại', (tester) async {
      final repo = _Repo()
        ..replies.add(() => const Err(ApiFailure(code: 'TRIP_NOT_FOUND', messageVi: 'Không tìm thấy chuyến đi.')));
      await tester.pumpWidget(_host(_server, repo: repo));
      await tester.pumpAndSettle();

      expect(find.text(_vi.tripNotFound), findsOneWidget);
      expect(find.text(_vi.stateRetry), findsNothing);
    });
  });

  group('BUG-050 · nơi mở RD-63 không đưa tên chuyến', () {
    const unnamed = ItineraryScreen.server(tripId: _tripId);

    _test('AC-1: đọc chuyến theo mã, ảnh bìa hiện nơi đến, không ghi "chưa xác định"', (tester) async {
      final repo = _Repo()..replies.add(() => Ok(_itinerary()));
      final trips = _TripAdapter();
      await tester.pumpWidget(_host(unnamed, repo: repo, trips: trips, manage: true));
      await tester.pumpAndSettle();

      final plan = tester.widget<DayPlanView>(find.byType(DayPlanView));
      expect(plan.title, 'Đà Nẵng');
      expect(plan.city, 'Đà Nẵng');
      expect(plan.cityNames, {_destId: 'Đà Nẵng'});
      expect(
        find.descendant(of: find.byKey(const ValueKey('rd63-cover-info')), matching: find.textContaining('Đà Nẵng')),
        findsOneWidget,
      );
      expect(trips.calls, [_detailCall]);
    });

    _test('AC-1: chuyến chưa có lịch thì thanh trên hiện tên', (tester) async {
      final repo = _Repo()..replies.add(() => const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND')));
      await tester.pumpWidget(_host(unnamed, repo: repo, manage: true));
      await tester.pumpAndSettle();

      expect(find.descendant(of: find.byType(AppBar), matching: find.text('Đà Nẵng')), findsOneWidget);
      expect(find.text(L10n.tripIdle), findsOneWidget);
    });

    _test('AC-2: tên chưa về thì đang tải, không ghi "chưa xác định" hay "chưa có lịch"', (tester) async {
      final repo = _Repo()..replies.add(() => Ok(_itinerary()));
      final trips = _TripAdapter()..gate = Completer<void>();
      await tester.pumpWidget(_host(unnamed, repo: repo, trips: trips, manage: true));
      await _settle(tester);

      expect(find.textContaining(L10n.notDetermined), findsNothing);
      expect(find.text(L10n.tripIdle), findsNothing);
      expect(find.byType(DayPlanView), findsNothing);
      expect(find.byType(Skeleton), findsWidgets);

      trips.gate!.complete();
      await tester.pumpAndSettle();
      expect(tester.widget<DayPlanView>(find.byType(DayPlanView)).title, 'Đà Nẵng');
    });

    _test('AC-3: đọc tên lỗi thì lịch vẫn hiện, tên ghi "chưa xác định"', (tester) async {
      final repo = _Repo()..replies.add(() => Ok(_itinerary()));
      // Bản giả theo phiên không có chuyến này: `TRIP_NOT_FOUND`.
      await tester.pumpWidget(_host(unnamed, repo: repo));
      await tester.pumpAndSettle();

      expect(find.text('Chùa Linh Ứng'), findsOneWidget);
      expect(tester.widget<DayPlanView>(find.byType(DayPlanView)).city, L10n.notDetermined);
    });

    _test('AC-6: lỗi cả lịch lẫn tên, bấm Thử lại thì đọc lại cả hai', (tester) async {
      final repo = _Repo()
        ..replies.add(() => const Err(OfflineFailure()))
        ..replies.add(() => Ok(_itinerary()));
      final trips = _TripAdapter()..status = 500;
      await tester.pumpWidget(_host(unnamed, repo: repo, trips: trips, manage: true));
      await tester.pumpAndSettle();
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);

      trips.status = 200;
      await _tap(tester, find.text(_vi.stateRetry));

      expect(tester.widget<DayPlanView>(find.byType(DayPlanView)).title, 'Đà Nẵng');
    });

    _test('AC-3: đọc lại tên sau khi lỗi thì giữ lịch và ngày đang xem', (tester) async {
      final repo = _Repo()..replies.add(() => Ok(_itinerary()));
      final trips = _TripAdapter()..status = 500;
      await tester.pumpWidget(_host(unnamed, repo: repo, trips: trips, manage: true));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('2 thg 12'));
      expect(find.text(L10n.emptyDay), findsOneWidget);

      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      await _tap(tester, find.text(_vi.tripsManage));
      expect(find.byType(TripManageScreen), findsOneWidget);
      trips
        ..status = 200
        ..gate = Completer<void>();
      Navigator.of(tester.element(find.byType(TripManageScreen))).pop();
      await _settle(tester);

      expect(find.byType(TripManageScreen), findsNothing);
      expect(find.text(L10n.emptyDay), findsOneWidget);

      trips.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text(L10n.emptyDay), findsOneWidget);
      expect(tester.widget<DayPlanView>(find.byType(DayPlanView)).title, 'Đà Nẵng');
    });

    // Đổi điểm đến không đổi lịch: các ngày vẫn mang mã nơi đến cũ (`trip.md` §2.5).
    for (final (how, screen) in [
      (
        'nơi mở đã đưa tên',
        const ItineraryScreen.server(
          tripId: _tripId,
          title: 'Đà Nẵng 3 ngày',
          city: 'Đà Nẵng',
          cityNames: {_destId: 'Đà Nẵng'},
        ),
      ),
      ('nơi mở không đưa tên', unnamed),
    ]) {
      _test('AC-7: đổi điểm đến ở Quản lý chuyến đi rồi quay lại ($how): hiện tên mới, ngày cũ giữ đúng nơi', (
        tester,
      ) async {
        final repo = _Repo()..replies.add(() => Ok(_itinerary()));
        final trips = _TripAdapter();
        await tester.pumpWidget(_host(screen, repo: repo, trips: trips, manage: true));
        await tester.pumpAndSettle();
        await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
        await _tap(tester, find.text(_vi.itineraryMenuManage));

        trips.stops = [(id: _hueId, name: 'Huế')];
        Navigator.of(tester.element(find.byType(TripManageScreen))).pop();
        await tester.pumpAndSettle();

        final plan = tester.widget<DayPlanView>(find.byType(DayPlanView));
        expect((plan.title, plan.city), ('Huế', 'Huế'));
        expect(plan.cityNames, {_destId: 'Đà Nẵng', _hueId: 'Huế'});
      });
    }

    _test('AC-7: đổi điểm đến ở Thông tin chuyến rồi quay lại thì thanh trên hiện tên mới', (tester) async {
      final repo = _Repo()..replies.add(() => const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND')));
      final trips = _TripAdapter();
      await tester.pumpWidget(_host(_server, repo: repo, trips: trips, manage: true));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(L10n.infoTripInfo));

      trips.stops = [(id: _hueId, name: 'Huế')];
      await _tap(tester, find.byType(BackButton));

      expect(find.descendant(of: find.byType(AppBar), matching: find.text('Huế')), findsOneWidget);
    });

    _test('AC-7: đọc lại tên lỗi thì giữ tên nơi mở đã đưa', (tester) async {
      final repo = _Repo()..replies.add(() => Ok(_itinerary()));
      final trips = _TripAdapter();
      await tester.pumpWidget(_host(_server, repo: repo, trips: trips, manage: true));
      await tester.pumpAndSettle();
      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      await _tap(tester, find.text(_vi.itineraryMenuManage));

      trips.status = 500;
      Navigator.of(tester.element(find.byType(TripManageScreen))).pop();
      await tester.pumpAndSettle();

      final plan = tester.widget<DayPlanView>(find.byType(DayPlanView));
      expect((plan.title, plan.city), ('Đà Nẵng 3 ngày', 'Đà Nẵng'));
    });

    _test('AC-8: readTrip thì hiện ngay tên đã đưa, rồi có đủ tên các nơi đến', (tester) async {
      final repo = _Repo()..replies.add(() => Ok(_itinerary()));
      final trips = _TripAdapter()
        ..gate = Completer<void>()
        ..stops = [(id: _destId, name: 'Đà Nẵng'), (id: _hueId, name: 'Huế')];
      const screen = ItineraryScreen.server(tripId: _tripId, title: 'Đà Nẵng', city: 'Đà Nẵng', readTrip: true);
      await tester.pumpWidget(_host(screen, repo: repo, trips: trips, manage: true));
      await _settle(tester);
      expect(tester.widget<DayPlanView>(find.byType(DayPlanView)).title, 'Đà Nẵng');

      trips.gate!.complete();
      await tester.pumpAndSettle();
      expect(tester.widget<DayPlanView>(find.byType(DayPlanView)).cityNames, {_destId: 'Đà Nẵng', _hueId: 'Huế'});
    });

    _test('AC-4: nơi gọi đã đưa tên thì không đọc chuyến', (tester) async {
      final repo = _Repo()..replies.add(() => Ok(_itinerary()));
      final trips = _TripAdapter();
      await tester.pumpWidget(_host(_server, repo: repo, trips: trips, manage: true));
      await tester.pumpAndSettle();

      expect(tester.widget<DayPlanView>(find.byType(DayPlanView)).title, 'Đà Nẵng 3 ngày');
      expect(trips.calls, isEmpty);
    });
  });

  // Type B (contract v0.21, Sang chốt 31/12): đã có route để thêm mới nên ba hàng trống phải hiện.
  _test('TC-08: chạm nơi → RD-57 với Activity.id của máy chủ; Ghi chú, Ngân sách, Dự phòng trống vẫn hiện', (tester) async {
    final repo = _Repo()..replies.add(() => Ok(_itinerary()));
    await tester.pumpWidget(_host(_server, repo: repo));
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Chùa Linh Ứng'));

    final detail = tester.widget<ActivityDetailScreen>(find.byType(ActivityDetailScreen));
    expect(detail.activityId, 'a-1');
    expect(detail.tripId, _tripId);
    expect(find.text(L10n.activityNoteEmpty), findsOneWidget);
    expect(find.text(L10n.activityBackupAdd), findsOneWidget);
    expect(find.text(L10n.activityBudgetSet), findsOneWidget);
    expect(find.text(L10n.activityPlannedUnknown), findsOneWidget);
  });

  _test('TC-09: RD-57 nhánh server đổi giờ → snackbar chưa hỗ trợ, giờ giữ nguyên', (tester) async {
    final repo = _Repo()..replies.add(() => Ok(_itinerary()));
    await tester.pumpWidget(_host(_server, repo: repo));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Chùa Linh Ứng'));

    await _tap(tester, find.bySemanticsLabel('${L10n.activityChipStart}: 10:00'));
    await tester.drag(find.byKey(const Key('activity-hour-wheel')), const Offset(0, -activityWheelItemExtent));
    await tester.pumpAndSettle();
    await _tap(tester, find.text(L10n.done));

    expect(repo.edits, 1);
    expect(find.text(_vi.itineraryEditUnsupported), findsOneWidget);
    expect(find.bySemanticsLabel('${L10n.activityChipStart}: 10:00'), findsOneWidget);
  });

  _test('Bốn tab: chuyến trên máy chủ hiện đủ; Kỷ niệm chưa có ảnh và Ghi chú hiện trạng thái rỗng, quay lại vẫn đúng ngày', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_server, repo: _Repo()..replies.add(() => Ok(_itinerary()))));
    await _settle(tester);

    void expectTabs(String selected) {
      for (final tab in [L10n.tabsItinerary, L10n.tabsSpend, L10n.tabsMemory, L10n.tabsNotes]) {
        expect(
          tester.getSemantics(find.text(tab)),
          isSemantics(isButton: true, isSelected: tab == selected),
          reason: tab,
        );
      }
    }

    expectTabs(L10n.tabsItinerary);
    await tester.tap(find.byType(ChoiceChip).last);
    await _settle(tester);

    for (final (tab, title) in [
      (L10n.tabsMemory, 'Chưa có kỷ niệm nào'),
      (L10n.tabsNotes, 'Chưa có ghi chú nào'),
    ]) {
      await tester.tap(find.text(tab));
      await _settle(tester);
      expectTabs(tab);
      expect(find.text(title), findsOneWidget);
      expect(find.text('Sắp có'), findsNothing);
      // Không nhận dữ liệu chưa lưu được; không còn phần của lịch.
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.text(_vi.itineraryAddDescription), findsNothing);
    }

    await tester.tap(find.text(L10n.tabsItinerary));
    await _settle(tester);
    expectTabs(L10n.tabsItinerary);
    expect(tester.widget<ChoiceChip>(find.byType(ChoiceChip).last).selected, isTrue);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  _test('TASK-226: tab Chi tiêu đọc máy chủ, nút "+" đúng chỗ nút cộng; ghi từ RD-57 rồi mở tab thì thấy', (
    tester,
  ) async {
    final expenses = FakeTripExpenseRepository();
    await tester.pumpWidget(
      _host(_server, repo: _Repo()..replies.add(() => Ok(_itinerary())), expenses: expenses),
    );
    await _settle(tester);
    final addPlace = tester.getRect(find.byType(FloatingActionButton));
    expect(expenses.summaryCalls, 0, reason: 'chưa mở tab thì chưa đọc');

    await tester.tap(find.text(L10n.tabsSpend));
    await _settle(tester);
    expect(find.text('Chưa có chi tiêu nào'), findsOneWidget);
    expect(find.text('Sắp có'), findsNothing);
    expect(find.byTooltip(L10n.expenseAdd), findsOneWidget);
    expect(tester.getRect(find.byType(FloatingActionButton)), addPlace);

    await tester.tap(find.text(L10n.tabsItinerary));
    await _settle(tester);
    expect(find.byTooltip(L10n.expenseAdd), findsNothing);
    await _tap(tester, find.text('Mì Quảng Bà Mua'));
    await _tap(tester, find.widgetWithText(AppButton, L10n.activityExpense));
    await tester.enterText(find.byKey(const Key('expense-amount-field')), '90000');
    await tester.pump();
    await _tap(tester, find.widgetWithText(AppButton, L10n.expenseAdd));
    expect(expenses.debugExpenses(_tripId).single.activityId, 'a-2');
    expect(find.text('Đã chi 90.000 đ'), findsOneWidget);

    await tester.tap(find.byTooltip(L10n.back).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(L10n.tabsSpend));
    await _settle(tester);
    expect(find.byKey(const Key('expense-group-2026-12-01')), findsOneWidget);
    expect(find.text('90.000 đ'), findsWidgets);
    expect(find.text('Chưa có chi tiêu nào'), findsNothing);
  });

  for (final (role, canAdd, canBudget) in [
    (TripRole.owner, true, true),
    (TripRole.editor, true, false),
    (TripRole.viewer, false, false),
    (TripRole.unknown, false, false),
  ]) {
    _test('TASK-228 TC-07: tab Chi tiêu với vai trò ${role.name}', (tester) async {
      // Chuyến mẫu có sẵn ngân sách; ca này xem nút lúc chưa đặt.
      final expenses = FakeTripExpenseRepository()
        ..seedBudget(_tripId, null)
        ..seedExpenses(_tripId, [
          TripExpense(
            id: 'e-1',
            amountVnd: 90000,
            category: ExpenseCategory.food,
            description: 'Bữa trưa',
            date: DateTime(2026, 12, 1),
            activityId: null,
            version: 1,
          ),
        ]);
      await tester.pumpWidget(
        _host(
          ItineraryScreen.server(tripId: _tripId, title: 'Đà Nẵng 3 ngày', city: 'Đà Nẵng', role: role),
          repo: _Repo()..replies.add(() => Ok(_itinerary())),
          expenses: expenses,
        ),
      );
      await _settle(tester);
      await tester.tap(find.text(L10n.tabsSpend));
      await _settle(tester);

      expect(find.text('Bữa trưa'), findsOneWidget);
      expect(find.byTooltip(L10n.expenseAdd), canAdd ? findsOneWidget : findsNothing);
      expect(find.widgetWithText(AppButton, _vi.expenseBudgetSet), canBudget ? findsOneWidget : findsNothing);
      await _tap(tester, find.byTooltip(_vi.expenseMenu));
      expect(find.text(_vi.expenseViewByCategory), findsOneWidget);
      expect(find.text(_vi.expenseBudgetSet), canBudget ? findsNWidgets(2) : findsNothing);
      await _tap(tester, find.text(_vi.expenseViewByCategory));
      await _tap(tester, find.text('Bữa trưa'));
      expect(find.text(_vi.expenseEditTitle), canAdd ? findsOneWidget : findsNothing);
    });
  }

  // Xem ngày 1: chuyến đã qua thì ngày mặc định của biểu mẫu là ngày 2, nên chỉ xanh khi biểu mẫu nhận ngày đang xem.
  _test('TASK-229 TC-07: nút cộng ở ngày 1 → "Chi tiêu" → lưu → tab Chi tiêu có khoản ở ngày 1', (tester) async {
    final expenses = FakeTripExpenseRepository();
    await tester.pumpWidget(
      _host(_server, repo: _Repo()..replies.add(() => Ok(_itinerary())), expenses: expenses),
    );
    await _settle(tester);
    await _tap(tester, find.byType(FloatingActionButton));
    for (final item in [_vi.addMenuAttraction, _vi.addMenuTour, _vi.addMenuLodging, _vi.addMenuDining]) {
      expect(find.text(item), findsWidgets);
    }
    await _tap(tester, find.text(_vi.addMenuExpense).last);
    expect(find.byKey(const Key('expense-place-row')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('expense-amount-field')), '90000');
    await tester.pump();
    await _tap(tester, find.widgetWithText(AppChip, L10n.expenseFood));
    await _tap(tester, find.widgetWithText(AppButton, L10n.expenseAdd));
    expect(find.text(L10n.expenseSaved), findsOneWidget);
    expect(expenses.debugExpenses(_tripId).single.date, DateTime(2026, 12, 1));

    await tester.tap(find.text(L10n.tabsSpend));
    await _settle(tester);
    expect(find.byKey(const Key('expense-group-2026-12-01')), findsOneWidget);
  });

  _test('TASK-229 TC-05, BUG-065: mở sẵn tab Chi tiêu; nút "+" nằm trong thân màn để không che câu báo', (tester) async {
    final screen = ItineraryScreen.summary(
      summary: const TripSummary(
        id: _tripId,
        title: 'Đà Nẵng 3 ngày',
        hasItinerary: true,
        myRole: TripRole.owner,
        membership: TripMembership(status: MembershipStatus.active),
      ),
      initialTab: 'spend',
    );
    await tester.pumpWidget(
      _host(screen, repo: _Repo()..replies.add(() => Ok(_itinerary())), expenses: FakeTripExpenseRepository()),
    );
    await _settle(tester);
    expect(find.text('Chưa có chi tiêu nào'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Scaffold), matching: find.byTooltip(L10n.expenseAdd)),
      findsOneWidget,
    );
  });

  _test('TASK-229 TC-08: chưa gắn kho chi tiêu thì menu nút cộng không có "Chi tiêu"', (tester) async {
    await tester.pumpWidget(_host(_server, repo: _Repo()..replies.add(() => Ok(_itinerary()))));
    await _settle(tester);
    await _tap(tester, find.byType(FloatingActionButton));
    expect(find.text(_vi.addMenuDining), findsOneWidget);
    // Chỉ còn chữ của tab Chi tiêu.
    expect(find.text(_vi.addMenuExpense), findsOneWidget);
  });

  _test('TASK-226: đang ở tab Chi tiêu, mở RD-57 qua bản đồ rồi ghi: quay lại tab thấy khoản mới', (tester) async {
    final expenses = FakeTripExpenseRepository();
    await tester.pumpWidget(
      _host(_server, repo: _Repo()..replies.add(() => Ok(_itinerary())), expenses: expenses),
    );
    await _settle(tester);
    await tester.tap(find.text(L10n.tabsSpend));
    await _settle(tester);
    expect(find.text('Chưa có chi tiêu nào'), findsOneWidget);

    // Bản đồ RD-56 đè lên RD-63 mà không rời tab, rồi mở RD-57.
    unawaited(
      Navigator.of(tester.element(find.byType(DayPlanView))).push(
        MaterialPageRoute<void>(
          builder: (_) => const ActivityDetailScreen(tripId: _tripId, activityId: 'a-2', serverBacked: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(AppButton, L10n.activityExpense));
    await tester.enterText(find.byKey(const Key('expense-amount-field')), '90000');
    await tester.pump();
    await _tap(tester, find.widgetWithText(AppButton, L10n.expenseAdd));
    await tester.tap(find.byTooltip(L10n.back).last);
    await tester.pumpAndSettle();

    expect(find.text('Chưa có chi tiêu nào'), findsNothing);
    expect(find.byKey(const Key('expense-group-2026-12-01')), findsOneWidget);
  });

  testWidgets('Bốn tab: chữ 130% ở khung 360dp, thân rỗng không tràn', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(_host(_server, repo: _Repo()..replies.add(() => Ok(_itinerary()))));
    await _settle(tester);
    for (final tab in [L10n.tabsMemory, L10n.tabsNotes]) {
      await tester.tap(find.text(tab));
      await _settle(tester);
      expect(find.text('Sắp có'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  _test('TC-09 (b): RD-63 nhánh server bấm Thêm ngày → snackbar chưa hỗ trợ, số ngày giữ nguyên', (tester) async {
    final repo = _Repo()..replies.add(() => Ok(_itinerary()));
    await tester.pumpWidget(_host(_server, repo: repo));
    await tester.pumpAndSettle();

    await _tap(tester, find.text(L10n.addDay));

    expect(find.text(_vi.itineraryEditUnsupported), findsOneWidget);
    expect(find.text('3 thg 12'), findsNothing);
  });

  _test('TC-13: RD-11 có chuyến cục bộ cùng id, đã có ngày đi, không chạy hay chờ chọn → mở RD-63 nhánh server', (
    tester,
  ) async {
    final state = AppState();
    final draft = TripDraft(
      destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 21),
      people: 2,
    );
    final trip = state.addTrip(draft);
    state.savePlan(trip, samplePlan(draft).first);
    final repo = _Repo()..replies.add(() => Ok(_itinerary()));
    await tester.pumpWidget(_host(const TripsScreen(), repo: repo, state: state));
    await tester.pumpAndSettle();
    final rowId = AppTripSource.of(state).snapshot().single.id;
    expect(AppTripSource.of(state).resolve(rowId), same(trip));

    await _tap(tester, find.text('Hội An').first);

    final screen = tester.widget<ItineraryScreen>(find.byType(ItineraryScreen));
    expect(screen.trip, isNull, reason: 'không mở ItineraryScreen(trip:) của AppState');
    expect(screen.serverTripId, rowId);
    expect(repo.loads, [rowId]);
  });

  group('TASK-052 TC-13 · menu Tuỳ chọn chuyến đi', () {
    _test('có chuyến cục bộ: bốn mục; Chi phí mở RD-64 (TASK-095), Chia sẻ mở tấm RD-14, Thành viên mở RD-13 (TASK-037); Quản lý mở RD-31 của chuyến', (tester) async {
      final state = AppState();
      final trip = state.addTrip(
        TripDraft(
          destinations: const [Destination(name: 'Đà Nẵng', province: 'Đà Nẵng')],
          start: DateTime(2026, 12, 1),
          end: DateTime(2026, 12, 2),
        ),
      );
      final repo = _Repo()..replies.add(() => Ok(_itinerary()));
      final trips = _TripAdapter();
      final navigator = FakeCommunityNavigator();
      await tester.pumpWidget(
        _host(
          ItineraryScreen.server(tripId: _tripId, title: 'Đà Nẵng', localTrip: trip),
          navigator: navigator,
          repo: repo,
          state: state,
          trips: trips,
          manage: true,
          shares: _Shares(const Ok(_private)),
        ),
      );
      await tester.pumpAndSettle();

      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      await _tap(tester, find.text(_vi.itineraryMenuEstimate));
      expect(find.byType(CostEstimateScreen), findsOneWidget);
      Navigator.of(tester.element(find.byType(CostEstimateScreen))).pop();
      await tester.pumpAndSettle();

      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      await _tap(tester, find.text(_vi.itineraryMenuShare));
      expect(find.byType(PlaceholderScreen), findsNothing);
      final shared = tester.widget<ShareTripSheet>(find.byType(ShareTripSheet)).trip;
      expect(shared.id, _tripId);
      expect(shared.destinations, isNull, reason: 'thiếu nơi đến thì để trống, không gửi chữ "chưa xác định"');
      Navigator.of(tester.element(find.byType(ShareTripSheet))).pop();
      await tester.pumpAndSettle();

      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      expect(find.text(_vi.itineraryMenuManage), findsOneWidget);
      await _tap(tester, find.text(_vi.itineraryMenuMembers));
      expect(find.byType(PlaceholderScreen), findsNothing);
      expect(navigator.calls, ['members:$_tripId']);
      // Về từ RD-13 thì đọc lại chuyến: vai trò có thể vừa đổi.
      expect(trips.calls, [_detailCall]);

      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      await _tap(tester, find.text(_vi.itineraryMenuManage));
      // TASK-163 §11 Q2 (Type B, Sang chốt 29/12): mở RD-11d, RD-31 là một dòng trong đó.
      expect(tester.widget<TripManageScreen>(find.byType(TripManageScreen)).tripId, _tripId);
      expect(find.byType(TripInfoScreen), findsNothing);
      await _tap(tester, find.text('Điểm đến và ngày đi'));
      _expectServerForm(tester, trips, calls: [_detailCall, _detailCall, _detailCall]);
    });

    _test('không có chuyến cục bộ: vẫn bốn mục, hiện Quản lý chuyến đi', (tester) async {
      final repo = _Repo()..replies.add(() => Ok(_itinerary()));
      await tester.pumpWidget(_host(_server, repo: repo));
      await tester.pumpAndSettle();

      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));

      expect(find.text(_vi.itineraryMenuEstimate), findsOneWidget);
      expect(find.text(_vi.itineraryMenuShare), findsOneWidget);
      expect(find.text(_vi.itineraryMenuMembers), findsOneWidget);
      expect(find.text(_vi.itineraryMenuManage), findsOneWidget);
    });
  });

  group('menu RD-63 mở tấm Chia sẻ RD-14', () {
    Future<void> openShare(WidgetTester tester) async {
      await tester.pumpAndSettle();
      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      await _tap(tester, find.text(_vi.itineraryMenuShare));
    }

    _test('đúng chuyến, tên, nơi đến, ngày như RD-63 đang hiện', (tester) async {
      final repo = _Repo()..replies.add(() => Ok(_itinerary()));
      final shares = _Shares(const Ok(_private));
      await tester.pumpWidget(_host(_server, repo: repo, shares: shares));
      await openShare(tester);

      final trip = tester.widget<ShareTripSheet>(find.byType(ShareTripSheet)).trip;
      expect(trip.title, 'Đà Nẵng 3 ngày');
      expect(trip.destinations!.single.name, 'Đà Nẵng');
      expect((trip.startDate, trip.endDate, trip.calendarDays), ('2026-12-01', '2026-12-02', 2));
      expect(shares.reads, [_tripId]);
      expect(find.text(L10n.mePrivacyMeHint), findsOneWidget);
    });

    _test('lịch lệch với chuyến: không đưa ngày của lịch vào tấm', (tester) async {
      final base = _itinerary();
      final repo = _Repo()
        ..replies.add(
          () => Ok(Itinerary(tripId: base.tripId, version: base.version, days: base.days, isMismatched: true)),
        );
      await tester.pumpWidget(_host(_server, repo: repo, shares: _Shares(const Ok(_private))));
      await openShare(tester);

      final trip = tester.widget<ShareTripSheet>(find.byType(ShareTripSheet)).trip;
      expect((trip.startDate, trip.endDate, trip.calendarDays), (null, null, null));
    });

    _test('404 TRIP_NOT_FOUND: đóng tấm, báo chuyến không còn, đọc lại lịch cũng nhận 404', (tester) async {
      final repo = _Repo()
        ..replies.addAll([() => Ok(_itinerary()), () => const Err(ApiFailure(code: 'TRIP_NOT_FOUND'))]);
      await tester.pumpWidget(
        _host(_server, repo: repo, shares: _Shares(const Err(ApiFailure(code: 'TRIP_NOT_FOUND')))),
      );
      await openShare(tester);
      await tester.pumpAndSettle();

      expect(find.byType(ShareTripSheet), findsNothing);
      expect(find.byType(DayPlanView), findsNothing);
      expect(find.descendant(of: find.byType(SnackBar), matching: find.text(_vi.tripNotFound)), findsOneWidget);
      expect(repo.loads, [_tripId, _tripId]);
    });

    _test('chuyến chỉ có trên máy: giữ màn chờ, không gọi máy chủ', (tester) async {
      final state = AppState();
      final draft = TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: DateTime(2026, 12, 1),
        end: DateTime(2026, 12, 2),
      );
      final trip = state.addTrip(draft);
      state.savePlan(trip, samplePlan(draft).first);
      final shares = _Shares(const Ok(_private));
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), repo: _Repo(), state: state, shares: shares));
      await openShare(tester);

      expect(tester.widget<PlaceholderScreen>(find.byType(PlaceholderScreen)).code, 'RD-14');
      expect(find.byType(ShareTripSheet), findsNothing);
      expect(shares.reads, isEmpty);
    });
  });

  group('TASK-026 · RD-31 từ Lịch trình trên máy chủ', () {
    Future<void> saveBudget(WidgetTester tester) async {
      await _tap(tester, find.text(L10n.budgetWholeTrip));
      await tester.enterText(find.byType(TextField).last, '12000000');
      await _tap(tester, find.descendant(of: find.byType(BottomSheet), matching: find.text(L10n.done)));
      await _tap(tester, find.text(L10n.saveChanges));
    }

    _test('Quản lý chuyến đi không có chuyến cục bộ: GET, lưu gửi PATCH, quay về đọc lại lịch', (tester) async {
      final reload = Completer<Result<Itinerary>>();
      final repo = _Repo()
        ..replies.add(() => Ok(_itinerary()))
        ..replies.add(() => reload.future);
      final trips = _TripAdapter();
      await tester.pumpWidget(_host(_server, repo: repo, trips: trips, manage: true));
      await tester.pumpAndSettle();
      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      await _tap(tester, find.text(_vi.itineraryMenuManage));
      await _tap(tester, find.text('Điểm đến và ngày đi'));
      _expectServerForm(tester, trips, calls: [_detailCall, _detailCall]);

      await saveBudget(tester);

      // TASK-163 §11 Q2 (Type B, Sang chốt 29/12): lưu xong về RD-11d, RD-11d đọc lại chuyến.
      const patch = 'PATCH /api/app/v1/trip/trips/$_tripId';
      expect(trips.calls, [_detailCall, _detailCall, patch, _detailCall]);
      expect(trips.requests[2].data, {'version': 4, 'budgetVnd': 12000000});
      expect(find.byType(TripInfoScreen), findsNothing);
      expect(find.byType(TripManageScreen), findsOneWidget);
      expect(repo.loads, [_tripId]);
      await _tap(tester, find.byType(BackButton));
      expect(repo.loads, [_tripId, _tripId]);
      // Đang đọc lại: giữ lịch cũ, không chớp khối "chưa có lịch".
      expect(find.byType(DayPlanView), findsOneWidget);
      expect(find.text(L10n.tripIdle), findsNothing);

      reload.complete(Ok(_itinerary()));
      await tester.pumpAndSettle();
      expect(find.byType(DayPlanView), findsOneWidget);
    });

    _test('Thông tin chuyến ở khối chưa có lịch: quay về (không lưu) thì đọc lại lịch, thấy lịch mới', (tester) async {
      final repo = _Repo()
        ..replies.add(() => const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND')))
        ..replies.add(() => Ok(_itinerary()));
      final trips = _TripAdapter();
      await tester.pumpWidget(_host(_server, repo: repo, trips: trips));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(L10n.infoTripInfo));
      _expectServerForm(tester, trips);

      await _tap(tester, find.byType(BackButton));

      expect(repo.loads, [_tripId, _tripId]);
      expect(find.text('Chùa Linh Ứng'), findsOneWidget);
    });
  });

  group('Review TASK-026 · đọc lại lịch sau RD-31 bị lỗi', () {
    Future<void> openManageAndBack(WidgetTester tester) async {
      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      await _tap(tester, find.text(_vi.itineraryMenuManage));
      await _tap(tester, find.byType(BackButton));
    }

    for (final (name, failure, message) in <(String, Failure, String)>[
      ('mất mạng', const OfflineFailure(), _vi.stateOfflineMessage),
      ('quá giờ', const NetworkFailure(), _vi.stateOfflineMessage),
      ('5xx', const ServerFailure(), _vi.stateErrorMessage),
    ]) {
      _test('đang có lịch, đọc lại $name: giữ lịch đang xem, báo bằng snackbar', (tester) async {
        final repo = _Repo()
          ..replies.add(() => Ok(_itinerary()))
          ..replies.add(() => Err(failure));
        await tester.pumpWidget(_host(_server, repo: repo));
        await tester.pumpAndSettle();

        await openManageAndBack(tester);

        expect(repo.loads, [_tripId, _tripId]);
        expect(find.byType(DayPlanView), findsOneWidget);
        expect(find.text('Chùa Linh Ứng'), findsOneWidget);
        expect(find.descendant(of: find.byType(SnackBar), matching: find.text(message)), findsOneWidget);
        expect(find.text(_vi.stateRetry), findsNothing);
      });
    }

    _test('đọc lại 404 TRIP_NOT_FOUND: báo không tìm thấy chuyến, không giữ lịch cũ', (tester) async {
      final repo = _Repo()
        ..replies.add(() => Ok(_itinerary()))
        ..replies.add(() => const Err(ApiFailure(code: 'TRIP_NOT_FOUND')));
      await tester.pumpWidget(_host(_server, repo: repo));
      await tester.pumpAndSettle();

      await openManageAndBack(tester);

      expect(find.byType(DayPlanView), findsNothing);
      expect(find.text(_vi.tripNotFound), findsOneWidget);
    });

    _test('đọc lại ITINERARY_NOT_FOUND: khối chưa có lịch; lần đọc sau không chớp lại lịch cũ', (tester) async {
      final again = Completer<Result<Itinerary>>();
      final repo = _Repo()
        ..replies.add(() => Ok(_itinerary()))
        ..replies.add(() => const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND')))
        ..replies.add(() => again.future);
      await tester.pumpWidget(_host(_server, repo: repo));
      await tester.pumpAndSettle();
      await openManageAndBack(tester);
      expect(find.text(L10n.tripIdle), findsOneWidget);

      await _tap(tester, find.text(L10n.infoTripInfo));
      await tester.tap(find.byType(BackButton));
      await _settle(tester);

      expect(repo.loads, hasLength(3));
      expect(find.byType(DayPlanView), findsNothing);

      again.complete(const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND')));
      await tester.pumpAndSettle();
      expect(find.text(L10n.tripIdle), findsOneWidget);
    });
  });

  group('TASK-120 TC-12 · RD-63 ↔ RD-57 trên lịch thật', () {
    const screen = ItineraryScreen.server(tripId: 'trip-1', title: 'Đà Nẵng 3 ngày', city: 'Đà Nẵng');

    Future<FakeServerItinerary> open(WidgetTester tester) async {
      final server = FakeServerItinerary(serverItinerary());
      await tester.pumpWidget(_host(screen, repo: server));
      await tester.pumpAndSettle();
      return server;
    }

    Future<void> delete(WidgetTester tester) async {
      await _tap(tester, find.text('Chợ Hàn'));
      await _tap(tester, find.byTooltip(L10n.activityOptions));
      await _tap(tester, find.text(L10n.activityDelete));
      await _tap(tester, find.text(L10n.delete));
      expect(find.byType(ActivityDetailScreen), findsNothing);
      expect(find.text('Chợ Hàn'), findsNothing);
      expect(find.text(L10n.activityDeleted), findsOneWidget);
    }

    Finder inSnack(String text) => find.descendant(of: find.byType(SnackBar), matching: find.text(text));

    _test('(a) đổi giờ và ghim ở RD-57, quay lại RD-63 thấy ngay, không đọc thêm', (tester) async {
      final server = await open(tester);
      await _tap(tester, find.text('Chợ Hàn'));
      await _tap(tester, find.bySemanticsLabel('${L10n.activityChipStart}: 13:00'));
      await tester.drag(find.byKey(const Key('activity-hour-wheel')), const Offset(0, -activityWheelItemExtent));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(L10n.done));
      await _tap(tester, find.byType(Switch));
      await _tap(tester, find.byTooltip(L10n.back));

      expect(find.textContaining('14:00'), findsWidgets);
      expect(find.textContaining('13:00'), findsNothing);
      expect(find.byIcon(Icons.push_pin), findsOneWidget);
      expect(server.loads, 1);
    });

    _test('(b) xoá rồi Hoàn tác: nơi đã xoá trở lại, thân mang id null và version của lần xoá', (tester) async {
      final server = await open(tester);
      await delete(tester);
      await _tap(tester, find.text(L10n.undo));

      expect(find.text('Chợ Hàn'), findsOneWidget);
      expect(server.puts.last.version, 6);
      expect(server.puts.last.days.first.activities.map((a) => a.id), ['a', null]);
      expect(server.loads, 1);
    });

    _test('(c) Hoàn tác gặp 409: câu của máy chủ + Tải lại', (tester) async {
      final server = await open(tester);
      await delete(tester);
      server.editElsewhere();
      await _tap(tester, find.text(L10n.undo));

      expect(inSnack(versionConflictMessage), findsOneWidget);
      expect(server.loads, 1);
      await _tap(tester, find.text(L10n.activityReload));
      expect(server.loads, 2);
      expect(find.text('Chợ Hàn'), findsNothing, reason: 'không ghi đè');
    });

    _test('(d) Hoàn tác mất mạng: câu mất mạng, không có Thử lại, đọc lại một lần', (tester) async {
      final server = await open(tester);
      await delete(tester);
      server.lateFailures.add(const OfflineFailure());
      await _tap(tester, find.text(L10n.undo));

      expect(inSnack(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text(L10n.retry), findsNothing);
      expect(server.loads, 2);
      expect(find.text('Chợ Hàn'), findsOneWidget, reason: 'lần gửi thật ra đã vào');
    });

    _test('(e) RD-57 mở khi lịch đang tải, mất mạng, lỗi rồi Thử lại, và nơi không còn', (tester) async {
      const detail = ActivityDetailScreen(tripId: 'trip-1', activityId: 'b', serverBacked: true);
      final server = FakeServerItinerary(serverItinerary());
      final gate = Completer<Result<Itinerary>>();
      server.loadReplies
        ..add(() => gate.future)
        ..add(() => const Err(ServerFailure()));
      await tester.pumpWidget(_host(detail, repo: server));
      await _settle(tester);
      expect(find.byType(Skeleton), findsOneWidget);

      gate.complete(const Err(OfflineFailure()));
      await tester.pumpAndSettle();
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);

      await _tap(tester, find.text(_vi.stateRetry));
      expect(find.text(_vi.stateErrorMessage), findsOneWidget);

      await _tap(tester, find.text(_vi.stateRetry));
      expect(find.text('Chợ Hàn'), findsWidgets);
      expect(server.loads, 3);
    });

    _test('(e) nơi đã bị xoá ở máy khác: báo rồi đóng RD-57, RD-63 đọc lịch mới', (tester) async {
      final server = await open(tester);
      await _tap(tester, find.text('Chợ Hàn'));
      final base = serverItinerary();
      server
        ..current = base.copyWith(version: 6, days: [
          base.days[0].copyWith(activities: [base.days[0].activities.first]),
          ...base.days.skip(1),
        ])
        ..failures.add(const ApiFailure(code: 'ITINERARY_ACTIVITY_NOT_FOUND'));
      await _tap(tester, find.byType(Switch));

      expect(find.byType(ActivityDetailScreen), findsNothing);
      expect(find.text(L10n.activityGone), findsOneWidget);
      expect(find.text('Chợ Hàn'), findsNothing);
      expect(server.loads, 2);
    });

    _test('chuyến chưa có lịch nữa (404 ITINERARY_NOT_FOUND): đóng RD-57, RD-63 hiện khối chưa có lịch', (tester) async {
      final server = await open(tester);
      await _tap(tester, find.text('Chợ Hàn'));
      const gone = ApiFailure(code: 'ITINERARY_NOT_FOUND', messageVi: 'Chuyến đi chưa có lịch trình.');
      server
        ..failures.add(gone)
        ..loadReplies.add(() => const Err(gone));
      await _tap(tester, find.byType(Switch));

      expect(find.byType(ActivityDetailScreen), findsNothing);
      expect(find.text('Chuyến đi chưa có lịch trình.'), findsOneWidget);
      expect(find.text(L10n.tripIdle), findsOneWidget);
    });
  });

  group('TASK-123 · lối vào Tối ưu ở RD-63 và RD-65h', () {
    Widget host(Widget home, FakeServerItinerary server, {DateTime? now}) => ProviderScope(
      retry: (_, _) => null,
      overrides: [
        itineraryRepositoryProvider.overrideWithValue(server),
        itinerarySaveRepositoryProvider.overrideWithValue(server),
        itineraryOptimizeRepositoryProvider.overrideWithValue(_Optimizer()),
        // 10:00 ngày 30/11/2026 giờ Việt Nam: cả ba ngày của lịch còn ở phía trước.
        itineraryClockProvider.overrideWithValue(() => now ?? DateTime.utc(2026, 11, 30, 3)),
      ],
      child: AppScope(
        state: AppState(),
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: home,
        ),
      ),
    );

    const screen = ItineraryScreen.server(tripId: optimizeTripId, title: 'Hội An', city: 'Hội An');

    Future<FakeServerItinerary> open(WidgetTester tester, {DateTime? now, bool mismatched = false}) async {
      final server = FakeServerItinerary(optimizeItinerary(mismatched: mismatched));
      await tester.pumpWidget(host(screen, server, now: now));
      await tester.pumpAndSettle();
      return server;
    }

    Finder optimizeButton() => find.widgetWithText(AppButton, L10n.optimize);

    /// RD-63 → Tối ưu → Sắp lại điểm dừng → Áp dụng.
    Future<FakeServerItinerary> applyOnce(WidgetTester tester) async {
      final server = await open(tester);
      await _tap(tester, optimizeButton());
      await _tap(tester, find.text(L10n.optimizeReorderHint));
      expect(find.text('Bớt 25 phút'), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, L10n.optimizeApply));
      return server;
    }

    _test('TC-10 (a): còn ngày sau hôm nay, không lệch → có "Tối ưu"; tấm chỉ có "Sắp lại điểm dừng"', (tester) async {
      await open(tester);

      expect(optimizeButton(), findsOneWidget);
      await _tap(tester, optimizeButton());

      expect(find.text(L10n.optimizeSheetTitle), findsOneWidget);
      expect(find.text(L10n.optimizeReorder), findsOneWidget);
      expect(find.text(L10n.optimizeReorderHint), findsOneWidget);
      expect(find.text('Gần hơn'), findsNothing);
      expect(find.text('Rẻ hơn'), findsNothing);
    });

    _test('TC-10 (b): mọi ngày đã qua → không có "Tối ưu"', (tester) async {
      await open(tester, now: DateTime.utc(2026, 12, 20, 3));

      expect(find.byType(DayPlanView), findsOneWidget);
      expect(optimizeButton(), findsNothing);
    });

    _test('TC-10 (c): lịch đang lệch (mismatch.isMismatched) → không có "Tối ưu"', (tester) async {
      await open(tester, mismatched: true);

      expect(find.byType(DayPlanView), findsOneWidget);
      expect(optimizeButton(), findsNothing);
    });

    _test('TC-10 (d): phương án đang xem (chưa lưu) → không có "Tối ưu", không có "Lên lịch lại" (BUG-051)', (tester) async {
      final plan = optimizeItinerary();
      await tester.pumpWidget(
        host(
          Scaffold(
            body: DayPlanView(
              days: itineraryPlanDays(plan),
              city: 'Hội An',
              planName: 'Thong thả',
              start: plan.days.first.date,
              people: 1,
              saved: false,
              serverBacked: true,
            ),
          ),
          FakeServerItinerary(plan),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(L10n.optimize), findsNothing);
      expect(find.text(L10n.redo), findsNothing);
    });

    _test('TC-10 (e): ngày cuối của chuyến là hôm nay → không có "Tối ưu"', (tester) async {
      await open(tester, now: DateTime.utc(2026, 12, 3, 3));

      expect(find.byType(DayPlanView), findsOneWidget);
      expect(optimizeButton(), findsNothing);
    });

    _test('TC-11 (a): áp dụng → về RD-63 ở ngày 2, giờ mới, snackbar có Hoàn tác', (tester) async {
      final server = await applyOnce(tester);

      expect(server.puts, hasLength(1));
      expect(find.text(L10n.optimizeReorderHint), findsNothing);
      expect(find.text('Chùa Cầu'), findsOneWidget);
      expect(find.text('Phố cổ'), findsNothing);
      expect(find.textContaining('10:15'), findsWidgets);
      expect(find.text(L10n.optimizeApplied), findsOneWidget);
      expect(find.widgetWithText(SnackBarAction, L10n.undo), findsOneWidget);
    });

    _test('TC-11 (b): chạm Hoàn tác → giờ cũ hiện lại, chỉ một PUT hoàn tác', (tester) async {
      final server = await applyOnce(tester);

      await tester.tap(find.widgetWithText(SnackBarAction, L10n.undo));
      await tester.pumpAndSettle();

      expect(server.puts, hasLength(2));
      expect(server.puts.last.version, 6);
      expect(find.textContaining('13:40'), findsWidgets);
      expect(find.textContaining('10:15'), findsNothing);
    });

    _test('TC-11 (c): để snackbar hết giờ → không có PUT thứ hai', (tester) async {
      final server = await applyOnce(tester);

      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();

      expect(find.text(L10n.optimizeApplied), findsNothing);
      expect(server.puts, hasLength(1));
    });

    Widget direct(Future<OptimizeApplied?> Function() onOptimize, FakeServerItinerary server) {
      final plan = server.current;
      return host(
        Scaffold(
          body: DayPlanView(
            days: itineraryPlanDays(plan),
            city: 'Hội An',
            planName: '',
            start: plan.days.first.date,
            people: 1,
            saved: true,
            tripId: optimizeTripId,
            serverBacked: true,
            onOptimize: onOptimize,
          ),
        ),
        server,
      );
    }

    _test('TC-11 (d): RD-65 trả OptimizeApplied không có undoToken → snackbar không có Hoàn tác', (tester) async {
      final server = FakeServerItinerary(optimizeItinerary());
      await tester.pumpWidget(direct(() async => OptimizeApplied(firstAppliedDate: DateTime(2026, 12, 2)), server));
      await tester.pumpAndSettle();

      await _tap(tester, optimizeButton());

      expect(find.text(L10n.optimizeApplied), findsOneWidget);
      expect(find.widgetWithText(SnackBarAction, L10n.undo), findsNothing);
      expect(find.text('Chùa Cầu'), findsOneWidget);
    });

    _test('TC-11 (e): RD-65 đóng 2 giây sau khi lưu → snackbar đóng sau khoảng 3 giây', (tester) async {
      final server = FakeServerItinerary(optimizeItinerary());
      final start = DateTime(2026, 11, 30, 10);
      var clock = start;
      late ProviderContainer container;
      await tester.pumpWidget(
        direct(() async {
          final editor = container.read(itineraryEditorProvider(optimizeTripId).notifier)..now = () => clock;
          final token = editor.record(
            kind: UndoKind.put,
            before: ItinerarySaveDraft.restoreOf(server.current),
            after: server.current,
            activityId: null,
          );
          clock = start.add(const Duration(seconds: 2));
          return OptimizeApplied(firstAppliedDate: DateTime(2026, 12, 2), undoToken: token);
        }, server),
      );
      await tester.pumpAndSettle();
      container = ProviderScope.containerOf(tester.element(find.byType(DayPlanView)));

      await tester.ensureVisible(optimizeButton());
      await tester.pumpAndSettle();
      await tester.tap(optimizeButton());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2500));
      expect(find.text(L10n.optimizeApplied), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text(L10n.optimizeApplied), findsNothing);
    });
  });

  group('Review TASK-123 · snackbar lỗi Hoàn tác ở RD-63 (TC-07 d, e)', () {
    final vi = lookupAppLocalizations(const Locale('vi'));

    Future<FakeServerItinerary> applied(WidgetTester tester) async {
      final server = FakeServerItinerary(optimizeItinerary());
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            itineraryRepositoryProvider.overrideWithValue(server),
            itinerarySaveRepositoryProvider.overrideWithValue(server),
            itineraryOptimizeRepositoryProvider.overrideWithValue(_Optimizer()),
            itineraryClockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 30, 3)),
          ],
          child: AppScope(
            state: AppState(),
            child: MaterialApp(
              theme: AppTheme.light(),
              locale: const Locale('vi'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: const ItineraryScreen.server(tripId: optimizeTripId, title: 'Hội An', city: 'Hội An'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.widgetWithText(AppButton, L10n.optimize));
      await _tap(tester, find.text(L10n.optimizeReorderHint));
      await _tap(tester, find.widgetWithText(AppButton, L10n.optimizeApply));
      return server;
    }

    _test('(d) Hoàn tác 409: câu máy chủ, không có "Tải lại", đọc lại ngay', (tester) async {
      final server = await applied(tester);
      server.editElsewhere();
      final loads = server.loads;

      await tester.tap(find.widgetWithText(SnackBarAction, L10n.undo));
      await tester.pumpAndSettle();

      expect(find.text(versionConflictMessage), findsOneWidget);
      expect(find.byType(SnackBarAction), findsNothing);
      expect(server.loads, loads + 1);
      // Một PUT áp dụng, một PUT hoàn tác; không gửi lần hai.
      expect(server.puts, hasLength(2));
    });

    _test('(e) Hoàn tác mất mạng: câu mất mạng, không có "Thử lại"', (tester) async {
      final server = await applied(tester);
      server.failures.add(const OfflineFailure());

      await tester.tap(find.widgetWithText(SnackBarAction, L10n.undo));
      await tester.pumpAndSettle();

      expect(find.text(vi.stateOfflineMessage), findsOneWidget);
      expect(find.byType(SnackBarAction), findsNothing);
    });

    _test('(B2) Hoàn tác 422 có fieldError: hiện câu của field', (tester) async {
      final server = await applied(tester);
      server.failures.add(
        const ApiFailure(
          code: 'ITINERARY_VALIDATION_FAILED',
          messageVi: 'Chỉnh sửa chưa hợp lệ.',
          fieldErrors: [FieldError(field: 'days', code: 'TIME_OVERLAP', messageVi: 'Hai nơi trùng giờ.')],
        ),
      );

      await tester.tap(find.widgetWithText(SnackBarAction, L10n.undo));
      await tester.pumpAndSettle();

      expect(find.text('Hai nơi trùng giờ.'), findsOneWidget);
    });

    _test('(R2-4) Hoàn tác 422 có fieldError câu trống: hiện câu chung của lỗi, không hiện chuỗi trống', (tester) async {
      final server = await applied(tester);
      server.failures.add(
        const ApiFailure(
          code: 'ITINERARY_VALIDATION_FAILED',
          messageVi: 'Chỉnh sửa chưa hợp lệ.',
          fieldErrors: [FieldError(field: 'days', code: 'TIME_OVERLAP', messageVi: ' ')],
        ),
      );

      await tester.tap(find.widgetWithText(SnackBarAction, L10n.undo));
      await tester.pumpAndSettle();

      expect(find.text('Chỉnh sửa chưa hợp lệ.'), findsOneWidget);
    });
  });
}

/// TASK-123: máy chủ tối ưu giả trả kết quả mẫu §2.10 theo `version` gửi.
class _Optimizer implements ItineraryOptimizeRepository {
  @override
  Future<Result<ItineraryOptimization>> preview(String tripId, int version) async =>
      Ok(sampleOptimization(baseVersion: version));
}
