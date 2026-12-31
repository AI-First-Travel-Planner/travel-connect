// TASK-037 · AC 11: lịch trình theo vai trò. Người xem không thấy nút sửa ở RD-63, RD-57, RD-64, RD-65;
// Người sửa không thấy việc của Trưởng nhóm.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/trip_cost/domain/cost_estimate.dart';
import 'package:travel_connect/core/shared/trip_cost/presentation/cost_estimate_view.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/assistant/state/assistant_chat_controller.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/presentation/activity_detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/state/itinerary_optimize_controller.dart';
import 'package:travel_connect/features/tour/presentation/tour_detail_screen.dart';
import 'package:travel_connect/features/tour/state/tour_controllers.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart' show tripSummaryScreen;
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_server_itinerary.dart';
import '../../../support/fake_tour_repository.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripId = 'trip-1';

TripSummary _trip(TripRole? role, {bool hasItinerary = true}) => TripSummary(
  id: _tripId,
  title: 'Đà Nẵng',
  destinations: const [TripDestinationRef(destinationId: 'd-1', name: 'Đà Nẵng', order: 1)],
  startDate: '2026-12-01',
  endDate: '2026-12-03',
  scheduleStatus: hasItinerary ? ScheduleStatus.saved : ScheduleStatus.none,
  hasItinerary: hasItinerary,
  myRole: role,
  membership: const TripMembership(status: MembershipStatus.active),
);

class _Trips extends Fake implements TripManageRepository {
  _Trips(this.role);
  TripRole? role;
  Failure? failure;

  @override
  Future<Result<TripSummary>> fetchTrip(String tripId) async => failure == null ? Ok(_trip(role)) : Err(failure!);
}

class _Assistant extends Fake implements AssistantRepository {
  @override
  Future<Result<AssistantHistory>> fetchHistory(String tripId, {String? before}) async =>
      const Ok(AssistantHistory(conversationId: 'c1', greeting: 'Chào bạn.', messages: [], hasMore: false));
}

const _cost = CostEstimate(
  totalVnd: 1200000,
  budgetVnd: 5000000,
  isOverBudget: false,
  overBudgetVnd: 0,
  isIncomplete: false,
  excludesIntercityTransport: false,
  travelerCountUsed: 1,
  isTravelerCountAssumed: true,
  groups: [],
);

Itinerary _itinerary() {
  final base = serverItinerary();
  return Itinerary(tripId: base.tripId, version: base.version, days: base.days, costEstimate: _cost);
}

class _Rig {
  _Rig(TripRole? role) : trips = _Trips(role), server = FakeServerItinerary(_itinerary());

  final _Trips trips;
  final FakeServerItinerary server;
  final navigator = FakeCommunityNavigator();
  final tours = FakeTourRepository(
    tours: [tourSummary('t0', destinationId: 'd-1')],
    details: {'t0': tourDetail('t0', destinationId: 'd-1')},
  );
}

Future<_Rig> _open(WidgetTester tester, TripRole? role, {Widget? screen, _Rig? rig}) async {
  tester.view.physicalSize = const Size(2400, 4200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final host = rig ?? _Rig(role);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        itineraryRepositoryProvider.overrideWithValue(host.server),
        itinerarySaveRepositoryProvider.overrideWithValue(host.server),
        tripManageRepositoryProvider.overrideWith((ref, _) => host.trips),
        communityNavigatorProvider.overrideWithValue(host.navigator),
        tourRepositoryProvider.overrideWithValue(host.tours),
        assistantRepositoryProvider.overrideWithValue(_Assistant()),
        itineraryClockProvider.overrideWithValue(() => DateTime(2026, 11, 20, 9)),
      ],
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: screen ?? ItineraryScreen.summary(summary: _trip(role)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return host;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Mọi nút sửa lịch của RD-63.
Map<String, Finder> get _editControls => {
  'nút cộng': find.byTooltip(_vi.itineraryAddToDay(1)),
  'thêm ngày': find.text(L10n.addDay),
  'menu của ngày': find.byTooltip(_vi.itineraryDayOptions('1 thg 12')),
  'tối ưu': find.text(L10n.optimize),
  'nhờ La Cà xếp lại': find.text(_vi.itineraryAskRearrange),
  'mô tả': find.text(_vi.itineraryAddDescription),
};

void main() {
  for (final role in [TripRole.viewer, TripRole.unknown]) {
    testWidgets('${role.name}: RD-63 chỉ xem', (tester) async {
      final rig = await _open(tester, role);

      expect(find.text('Bảo tàng'), findsOneWidget);
      for (final MapEntry(key: name, value: finder) in _editControls.entries) {
        expect(finder, findsNothing, reason: name);
      }
      await _tap(tester, find.text('2 thg 12'));
      expect(find.text(L10n.emptyDay), findsOneWidget);
      expect(find.text('${L10n.addActivity} 2'), findsNothing);
      expect(find.text(L10n.removeDay), findsNothing);

      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      expect(find.text(_vi.itineraryMenuShare), findsNothing);
      expect(find.text(_vi.itineraryMenuEstimate), findsOneWidget);
      expect(find.text(_vi.itineraryMenuExport), findsOneWidget);
      expect(find.text(_vi.itineraryMenuManage), findsOneWidget);
      await _tap(tester, find.text(_vi.itineraryMenuMembers));
      expect(rig.navigator.calls, ['members:$_tripId']);
    });
  }

  for (final role in [TripRole.owner, null]) {
    testWidgets('${role?.name ?? 'máy chủ cũ không trả vai trò'}: đủ nút sửa và chia sẻ', (tester) async {
      await _open(tester, role);

      for (final MapEntry(key: name, value: finder) in _editControls.entries) {
        expect(finder, findsOneWidget, reason: name);
      }
      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      expect(find.text(_vi.itineraryMenuShare), findsOneWidget);
    });
  }

  testWidgets('Người sửa: sửa được lịch, không có chia sẻ', (tester) async {
    await _open(tester, TripRole.editor);

    for (final MapEntry(key: name, value: finder) in _editControls.entries) {
      expect(finder, findsOneWidget, reason: name);
    }
    await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
    expect(find.text(_vi.itineraryMenuShare), findsNothing);
  });

  testWidgets('TASK-034 AC-1: Người xem vẫn thấy dải tour và mở được tour, không có dải để thêm nơi', (tester) async {
    await _open(tester, TripRole.viewer);

    expect(find.text(_vi.suggestAttractionTitle('Đà Nẵng')), findsNothing);
    expect(find.text(_vi.suggestDiningTitle('Đà Nẵng')), findsNothing);
    await _tap(tester, find.byKey(const ValueKey('rd63-tour-t0')));
    expect(tester.widget<TourDetailScreen>(find.byType(TourDetailScreen)).tourId, 't0');
  });

  testWidgets('mở theo mã chuyến: đọc vai trò từ máy chủ', (tester) async {
    await _open(tester, TripRole.viewer, screen: const ItineraryScreen.server(tripId: _tripId));

    expect(find.text('Bảo tàng'), findsOneWidget);
    expect(find.byTooltip(_vi.itineraryAddToDay(1)), findsNothing);
  });

  testWidgets('mở theo mã chuyến mà đọc chuyến lỗi: chưa rõ vai trò nên chỉ xem', (tester) async {
    final rig = _Rig(TripRole.viewer)..trips.failure = const OfflineFailure();
    await _open(tester, TripRole.viewer, screen: const ItineraryScreen.server(tripId: _tripId), rig: rig);

    expect(find.text('Bảo tàng'), findsOneWidget);
    for (final MapEntry(key: name, value: finder) in _editControls.entries) {
      expect(finder, findsNothing, reason: name);
    }
    await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
    expect(find.text(_vi.itineraryMenuShare), findsNothing);
  });

  testWidgets('mở từ La Cà đã có tên chuyến mà đọc chuyến lỗi: vẫn chỉ xem', (tester) async {
    final rig = _Rig(TripRole.viewer)..trips.failure = const OfflineFailure();
    const screen = ItineraryScreen.server(tripId: _tripId, title: 'Đà Nẵng', city: 'Đà Nẵng', readTrip: true);
    await _open(tester, TripRole.viewer, screen: screen, rig: rig);

    expect(find.text('Bảo tàng'), findsOneWidget);
    for (final MapEntry(key: name, value: finder) in _editControls.entries) {
      expect(finder, findsNothing, reason: name);
    }
  });

  testWidgets('mở từ danh sách chuyến: vai trò đã biết, đọc lại chuyến lỗi vẫn giữ nút sửa', (tester) async {
    final rig = _Rig(TripRole.owner)..trips.failure = const OfflineFailure();
    final unnamed = TripSummary(
      id: _tripId,
      myRole: TripRole.owner,
      hasItinerary: true,
      membership: const TripMembership(status: MembershipStatus.active),
    );
    await _open(tester, TripRole.owner, screen: ItineraryScreen.summary(summary: unnamed), rig: rig);

    expect(find.text(L10n.addDay), findsOneWidget);
  });

  testWidgets('đổi vai trò ở RD-13 rồi quay lại: nút sửa đổi theo', (tester) async {
    final rig = _Rig(TripRole.owner);
    await _open(tester, TripRole.owner, rig: rig);
    expect(find.text(L10n.addDay), findsOneWidget);

    rig.trips.role = TripRole.viewer;
    await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
    await _tap(tester, find.text(_vi.itineraryMenuMembers));

    expect(find.text(L10n.addDay), findsNothing);
  });

  testWidgets('Người xem: RD-57 không có menu, đổi giờ, cố định, ghi chú', (tester) async {
    await _open(tester, TripRole.viewer);
    await _tap(tester, find.text('Bảo tàng'));

    expect(find.byType(ActivityDetailScreen), findsOneWidget);
    expect(find.byTooltip(L10n.activityOptions), findsNothing);
    expect(find.byType(SwitchListTile), findsNothing);
    expect(find.text(L10n.activityNote), findsNothing);
    final start = find.ancestor(of: find.text('09:00'), matching: find.byType(InkWell)).first;
    expect(tester.widget<InkWell>(start).onTap, isNull);
  });

  testWidgets('Người sửa: RD-57 còn đủ nút sửa', (tester) async {
    await _open(tester, TripRole.editor);
    await _tap(tester, find.text('Bảo tàng'));

    expect(find.byTooltip(L10n.activityOptions), findsOneWidget);
    expect(find.byType(SwitchListTile), findsOneWidget);
  });

  testWidgets('RD-64: chỉ Trưởng nhóm có lối sửa ngân sách, số người', (tester) async {
    for (final (role, editable) in [(TripRole.owner, true), (TripRole.editor, false), (TripRole.viewer, false)]) {
      await _open(tester, role);
      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      await _tap(tester, find.text(_vi.itineraryMenuEstimate));

      final view = tester.widget<CostEstimateView>(find.byType(CostEstimateView));
      expect(view.onEditTrip != null, editable, reason: role.name);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('La Cà của chuyến: Người xem hỏi được nhưng không áp đề xuất vào lịch', (tester) async {
    for (final (role, canApply) in [(TripRole.editor, true), (TripRole.viewer, false)]) {
      await _open(tester, role);
      await _tap(tester, find.byTooltip(_vi.itineraryAskLaCa));

      expect(tester.widget<AssistantScreen>(find.byType(AssistantScreen)).applier != null, canApply, reason: role.name);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }
  });

  testWidgets('chuyến chưa có lịch: chỉ Trưởng nhóm mở được Thông tin chuyến', (tester) async {
    for (final (role, shown) in [(TripRole.owner, findsOneWidget), (TripRole.editor, findsNothing)]) {
      final rig = _Rig(role);
      rig.server.loadReplies.add(() => const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND')));
      await _open(tester, role, rig: rig);

      expect(find.text(L10n.tripIdle), findsOneWidget);
      expect(find.text(L10n.infoTripInfo), shown, reason: role.name);
      await tester.pumpWidget(const SizedBox());
    }
  });

  test('mở chuyến chưa có lịch từ danh sách: Trưởng nhóm vào RD-31, người khác vào lịch trình để xem', () {
    expect(tripSummaryScreen(_trip(TripRole.owner, hasItinerary: false)), isA<TripInfoScreen>());
    expect(tripSummaryScreen(_trip(TripRole.editor, hasItinerary: false)), isA<ItineraryScreen>());
    expect(tripSummaryScreen(_trip(TripRole.viewer, hasItinerary: false)), isA<ItineraryScreen>());
  });
}
