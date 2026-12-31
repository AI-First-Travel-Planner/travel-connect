// TASK-028 · TC-07 → TC-14: màn RD-57 Chi tiết hoạt động (khung 57, 57b, 57d, 57e, 57g, 57i) và lối vào từ RD-63.
// TASK-142 · TC-T142-7 → 11, 14: ảnh bìa ở thẻ địa điểm.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app_itinerary_source.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/mock/fixture_loader.dart';
import 'package:travel_connect/core/mock/mock_scenario.dart';
import 'package:travel_connect/core/models/models.dart';
import '../../support/fake_community_navigator.dart';
import '../../support/fake_server_itinerary.dart';
import 'package:travel_connect/core/shared/community/domain/community_navigator.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import '../../support/fake_trip_expense_repository.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/features/itinerary/data/fake_itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/presentation/activity_detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';
import 'package:travel_connect/features/itinerary/state/activity_detail_controller.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';
import 'package:travel_connect/core/shared/trip_cost/domain/cost_estimate.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';

const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
const _error = 'Đã có lỗi xảy ra. Vui lòng thử lại.';
const _cham = '01900000-0000-7000-8000-0000000a1002';

var _scenario = MockScenario.normal;

FakeItineraryRepository _fixtureRepo({Duration delay = Duration.zero}) => FakeItineraryRepository(
      loader: FixtureLoader(rootBundle, delay),
      scenario: () => _scenario,
    );

Widget _host(
  Widget home, {
  required ItineraryRepository repo,
  ItinerarySaveRepository? saves,
  AppState? state,
  double textScale = 1,
  CommunityNavigator? navigator,
}) {
  final appState = state ?? AppState();
  return ProviderScope(
    retry: (_, _) => null,
    overrides: [
      if (navigator != null) communityNavigatorProvider.overrideWithValue(navigator),
      itineraryRepositoryProvider.overrideWithValue(repo),
      if (saves != null) itinerarySaveRepositoryProvider.overrideWithValue(saves),
      tripExpenseRepositoryProvider.overrideWithValue(FakeTripExpenseRepository()),
      localItinerarySourceProvider.overrideWithValue(AppItinerarySource.of(appState)),
    ],
    child: AppScope(
      state: appState,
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
}

/// Chuyến cục bộ 2 ngày từ 25/12: Phố cổ, Cao lầu Cô Sáu; Rừng dừa.
(AppState, Trip) _localTrip() {
  final state = AppState();
  final trip = Trip(
    id: 5,
    destinations: const [Destination(name: 'Hội An', province: 'Đà Nẵng')],
    start: DateTime(2026, 12, 25),
    end: DateTime(2026, 12, 26),
    people: 2,
    planName: 'Cân bằng',
    days: [
      PlanDay(date: DateTime(2026, 12, 25), stops: [
        Stop(id: 1, name: 'Phố cổ', time: 480, length: 120, kind: StopKind.spot, address: 'Hội An'),
        Stop(id: 2, name: 'Cao lầu Cô Sáu', time: 690, length: 60, kind: StopKind.eat, address: 'Hội An'),
      ]),
      PlanDay(date: DateTime(2026, 12, 26), stops: [
        Stop(id: 3, name: 'Rừng dừa', time: 540, length: 90, kind: StopKind.spot, address: 'Hội An'),
      ]),
    ],
  );
  state.trips.add(trip);
  return (state, trip);
}

void _test(String description, Future<void> Function(WidgetTester) body, {Size size = const Size(1200, 2400)}) {
  testWidgets(description, (tester) async {
    _scenario = MockScenario.normal;
    // rootBundle giữ Future đọc asset từ zone của test trước; không xoá thì test sau treo ở đang tải.
    rootBundle.clear();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _pinSwitch() => find.byType(Switch);

/// Dòng hoạt động trong RD-63; mục "Phổ biến" gắn cứng cũng có chữ "Phố cổ" nên không tìm theo chữ trần.
Finder _stopRow(String name) => find.descendant(
      of: find.byWidgetPredicate((w) => w.runtimeType.toString() == '_StopRow'),
      matching: find.text(name),
    );

void main() {
  _test('TC-07 · đang tải → mất mạng → Thử lại → có dữ liệu; lỗi → Thử lại', (tester) async {
    final repo = _fixtureRepo(delay: const Duration(seconds: 1));
    await tester.pumpWidget(_host(ActivityDetailScreen(tripId: fixtureItineraryTripId, activityId: _cham), repo: repo));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(Skeleton), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Bảo tàng Điêu khắc Chăm'), findsWidgets);

    for (final (mode, message) in [(MockScenario.offline, _offline), (MockScenario.error, _error)]) {
      _scenario = mode;
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_host(ActivityDetailScreen(tripId: fixtureItineraryTripId, activityId: _cham), repo: _fixtureRepo()));
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      _scenario = MockScenario.normal;
      await _tap(tester, find.text(L10n.retry));
      expect(find.text(message), findsNothing);
      expect(find.text('Bảo tàng Điêu khắc Chăm'), findsWidgets);
    }
  });

  _test('TC-08 · RD-63 lịch đã lưu → chạm thẻ → RD-57 → bật Cố định → quay lại có icon ghim', (tester) async {
    final (state, trip) = _localTrip();
    final repo = FakeItineraryRepository(local: AppItinerarySource.of(state), scenario: () => _scenario);
    await tester.pumpWidget(_host(ItineraryScreen(trip: trip), repo: repo, state: state));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.push_pin), findsNothing);

    await _tap(tester, _stopRow('Phố cổ'));
    expect(find.byType(ActivityDetailScreen), findsOneWidget);
    expect(find.text('25 thg 12'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('2 giờ'), findsOneWidget);
    expect(find.text(L10n.pin), findsOneWidget);
    expect(find.text(L10n.activityPinHint), findsOneWidget);
    expect(find.bySemanticsLabel('${L10n.activityChipDay}: 25 thg 12'), findsOneWidget);
    // Nơi đầu ngày không có chip phương tiện.
    expect(find.text(L10n.activityPickTransport), findsNothing);

    await _tap(tester, _pinSwitch());
    expect(tester.widget<Switch>(_pinSwitch()).value, isTrue);
    expect(trip.days.first.stops.first.pinned, isTrue);

    await _tap(tester, find.byTooltip(L10n.back));
    expect(find.byType(DayPlanView), findsOneWidget);
    expect(find.byIcon(Icons.push_pin), findsOneWidget);
  });

  _test('nơi thứ hai trong ngày có chip phương tiện, chưa chọn thì "Chọn phương tiện"', (tester) async {
    await tester.pumpWidget(_host(ActivityDetailScreen(tripId: fixtureItineraryTripId, activityId: _cham), repo: _fixtureRepo()));
    await tester.pumpAndSettle();
    expect(find.text(L10n.transportMotorbike), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_host(
      const ActivityDetailScreen(tripId: fixtureItineraryTripId, activityId: '01900000-0000-7000-8000-0000000a1004'),
      repo: _fixtureRepo(),
    ));
    await tester.pumpAndSettle();
    expect(find.text(L10n.activityPickTransport), findsOneWidget);
    expect(find.text('Giờ mở cửa · CN'), findsNothing);
    expect(find.text(L10n.activityOpeningUnknown), findsOneWidget);
    expect(find.text('4.4 (312)'), findsOneWidget);
  });

  _test('TC-09 · trùng giờ → "Đổi sang 10:30" → Hoàn tác trả giờ cũ', (tester) async {
    await tester.pumpWidget(_host(ActivityDetailScreen(tripId: fixtureItineraryTripId, activityId: _cham), repo: _fixtureRepo()));
    await tester.pumpAndSettle();
    expect(find.text(L10n.activityOverlapWith('Bán đảo Sơn Trà')), findsOneWidget);
    expect(find.text('Giờ mở cửa · CN'), findsOneWidget);
    expect(find.text('07:30–17:00'), findsOneWidget);
    expect(find.text('10:00'), findsOneWidget);

    await _tap(tester, find.text(L10n.activityShiftTo('10:30')));
    expect(find.text(L10n.activityStartsAt('10:30')), findsOneWidget);
    expect(find.text('10:30'), findsOneWidget);
    expect(find.text(L10n.activityOverlapWith('Bán đảo Sơn Trà')), findsNothing);

    await _tap(tester, find.text(L10n.undo));
    expect(find.text('10:00'), findsOneWidget);
    expect(find.text(L10n.activityOverlapWith('Bán đảo Sơn Trà')), findsOneWidget);
  });

  _test('không có giờ gợi ý thì chỉ cảnh báo, không có nút đổi', (tester) async {
    final (state, trip) = _localTrip();
    // Cao lầu dời về 08:30 trùng Phố cổ; hai nơi chiếm gần cả ngày nên không còn giờ trống.
    trip.days.first.stops
      ..first.length = 900
      ..last.time = 510
      ..last.length = 900;
    final repo = FakeItineraryRepository(local: AppItinerarySource.of(state), scenario: () => _scenario);
    await tester.pumpWidget(_host(const ActivityDetailScreen(tripId: '5', activityId: '2'), repo: repo, state: state));
    await tester.pumpAndSettle();
    expect(find.text(L10n.activityOverlapWith('Phố cổ')), findsOneWidget);
    expect(find.textContaining('Đổi sang'), findsNothing);
  });

  _test('TC-10 · chọn giờ ở hộp rồi Xong; chuyển sang ngày 3', (tester) async {
    await tester.pumpWidget(_host(ActivityDetailScreen(tripId: fixtureItineraryTripId, activityId: _cham), repo: _fixtureRepo()));
    await tester.pumpAndSettle();

    await _tap(tester, find.bySemanticsLabel('${L10n.activityChipStart}: 10:00'));
    expect(find.text(L10n.activityPickTime), findsOneWidget);
    await tester.drag(find.byKey(const Key('activity-hour-wheel')), const Offset(0, -activityWheelItemExtent));
    await tester.pumpAndSettle();
    await _tap(tester, find.text(L10n.done));
    expect(find.text(L10n.activityStartsAt('11:00')), findsOneWidget);
    expect(find.text('11:00'), findsOneWidget);

    await _tap(tester, find.bySemanticsLabel('${L10n.activityChipStay}: 1 giờ'));
    expect(find.text(L10n.activityStayFor), findsOneWidget);
    await _tap(tester, find.text('1 giờ 30 phút'));
    expect(find.text('1 giờ 30 phút'), findsOneWidget);

    await _tap(tester, find.text('10 thg 1'));
    expect(find.text(L10n.activityMoveDay), findsOneWidget);
    expect(find.text('Chủ nhật, 10 thg 1'), findsOneWidget);
    await _tap(tester, find.text('${L10n.dayN} 3'));
    expect(find.text(L10n.activityMovedToDay(3)), findsOneWidget);
    expect(find.text('12 thg 1'), findsOneWidget);
  });

  _test('TC-11 · menu tuỳ chọn: khoá "Đưa lên trước" ở nơi đầu; đổi thứ tự; xoá về RD-63 rồi Hoàn tác', (tester) async {
    final (state, trip) = _localTrip();
    final repo = FakeItineraryRepository(local: AppItinerarySource.of(state), scenario: () => _scenario);
    await tester.pumpWidget(_host(ItineraryScreen(trip: trip), repo: repo, state: state));
    await tester.pumpAndSettle();
    await _tap(tester, _stopRow('Phố cổ'));

    await _tap(tester, find.byTooltip(L10n.activityOptions));
    PopupMenuItem<Object?> item(String text) =>
        tester.widget(find.ancestor(of: find.text(text), matching: find.byWidgetPredicate((w) => w is PopupMenuItem)));
    expect(item(L10n.activityMoveUp).enabled, isFalse);
    expect(item(L10n.activityMoveDown).enabled, isTrue);
    await _tap(tester, find.text(L10n.activityMoveDown));
    expect(find.text(L10n.activityReordered), findsOneWidget);
    expect(trip.days.first.stops.map((s) => s.name), ['Cao lầu Cô Sáu', 'Phố cổ']);
    expect(trip.days.first.stops.map((s) => s.time), [690, 480]);

    await _tap(tester, find.byTooltip(L10n.activityOptions));
    expect(item(L10n.activityMoveUp).enabled, isTrue);
    expect(item(L10n.activityMoveDown).enabled, isFalse);
    await _tap(tester, find.text(L10n.activityDelete));
    expect(find.text(L10n.activityDeleteTitle('Phố cổ')), findsOneWidget);
    expect(find.text(L10n.activityDeleteBody), findsOneWidget);
    await _tap(tester, find.text(L10n.delete));

    expect(find.byType(ActivityDetailScreen), findsNothing);
    expect(find.byType(DayPlanView), findsOneWidget);
    expect(find.text(L10n.activityDeleted), findsOneWidget);
    expect(_stopRow('Phố cổ'), findsNothing);
    await _tap(tester, find.text(L10n.undo));
    expect(_stopRow('Phố cổ'), findsOneWidget);
    expect(trip.days.first.stops.map((s) => s.name), ['Cao lầu Cô Sáu', 'Phố cổ']);
  });

  _test('TC-12 · nơi thiếu giờ mở cửa, thiếu đánh giá (RD-57i)', (tester) async {
    final (state, _) = _localTrip();
    final repo = FakeItineraryRepository(local: AppItinerarySource.of(state), scenario: () => _scenario);
    await tester.pumpWidget(_host(const ActivityDetailScreen(tripId: '5', activityId: '1', city: 'Hội An'), repo: repo, state: state));
    await tester.pumpAndSettle();
    expect(find.text(L10n.activityOpeningUnknown), findsOneWidget);
    expect(find.text(L10n.activityRatingUnknown), findsOneWidget);
    expect(find.text('Hội An'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNothing);
    expect(find.text('0'), findsNothing);
    expect(find.textContaining('0 ('), findsNothing);
  });

  _test('TC-13 · lưu khi mất mạng trả về như cũ rồi Thử lại; máy khác vừa sửa thì Tải lại', (tester) async {
    final repo = _fixtureRepo();
    await tester.pumpWidget(_host(ActivityDetailScreen(tripId: fixtureItineraryTripId, activityId: _cham), repo: repo));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(_pinSwitch()).value, isFalse);

    _scenario = MockScenario.offline;
    await _tap(tester, _pinSwitch());
    expect(tester.widget<Switch>(_pinSwitch()).value, isFalse);
    expect(find.text(_offline), findsOneWidget);

    _scenario = MockScenario.normal;
    await _tap(tester, find.text(L10n.retry));
    expect(tester.widget<Switch>(_pinSwitch()).value, isTrue);

    await repo.simulateRemoteEdit(fixtureItineraryTripId, _cham);
    await _tap(tester, _pinSwitch());
    expect(find.text(L10n.activityConflict), findsOneWidget);
    await _tap(tester, find.text(L10n.activityReload));
    expect(find.text(L10n.activityConflict), findsNothing);
    expect(tester.widget<Switch>(_pinSwitch()).value, isTrue);
  });

  _test('hoạt động không còn trong lịch: báo rồi đóng màn', (tester) async {
    final (state, trip) = _localTrip();
    final repo = FakeItineraryRepository(local: AppItinerarySource.of(state), scenario: () => _scenario);
    await tester.pumpWidget(_host(ItineraryScreen(trip: trip), repo: repo, state: state));
    await tester.pumpAndSettle();
    await _tap(tester, _stopRow('Cao lầu Cô Sáu'));
    expect(find.byType(ActivityDetailScreen), findsOneWidget);
    // Hoạt động vừa bị xoá ở nơi khác: lần lưu kế tiếp nhận 404.
    trip.days.first.stops.removeLast();
    await _tap(tester, _pinSwitch());
    expect(find.text(L10n.activityGone), findsOneWidget);
    expect(find.byType(ActivityDetailScreen), findsNothing);
  });

  _test('AC-4, AC-5 · Hoàn tác sau khi chọn giờ ở hộp và sau khi chuyển ngày', (tester) async {
    await tester.pumpWidget(_host(ActivityDetailScreen(tripId: fixtureItineraryTripId, activityId: _cham), repo: _fixtureRepo()));
    await tester.pumpAndSettle();

    await _tap(tester, find.bySemanticsLabel('${L10n.activityChipStart}: 10:00'));
    await tester.drag(find.byKey(const Key('activity-hour-wheel')), const Offset(0, -activityWheelItemExtent));
    await tester.pumpAndSettle();
    await _tap(tester, find.text(L10n.done));
    expect(find.text('11:00'), findsOneWidget);
    await _tap(tester, find.text(L10n.undo));
    expect(find.text('10:00'), findsOneWidget);
    expect(find.text('11:00'), findsNothing);

    await _tap(tester, find.text('10 thg 1'));
    await _tap(tester, find.text('${L10n.dayN} 3'));
    expect(find.text('12 thg 1'), findsOneWidget);
    await _tap(tester, find.text(L10n.undo));
    expect(find.text('10 thg 1'), findsOneWidget);
    expect(find.text('12 thg 1'), findsNothing);
  });

  _test('AC-7 · đổi thứ tự ở RD-57 rồi Hoàn tác trả vị trí cũ', (tester) async {
    await tester.pumpWidget(_host(ActivityDetailScreen(tripId: fixtureItineraryTripId, activityId: _cham), repo: _fixtureRepo()));
    await tester.pumpAndSettle();
    PopupMenuItem<Object?> item(String text) =>
        tester.widget(find.ancestor(of: find.text(text), matching: find.byWidgetPredicate((w) => w is PopupMenuItem)));

    await _tap(tester, find.byTooltip(L10n.activityOptions));
    expect(item(L10n.activityMoveUp).enabled, isTrue);
    await _tap(tester, find.text(L10n.activityMoveUp));
    expect(find.text(L10n.activityReordered), findsOneWidget);
    expect(find.text('10:00'), findsOneWidget);

    await _tap(tester, find.byTooltip(L10n.activityOptions));
    expect(item(L10n.activityMoveUp).enabled, isFalse);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();
    await _tap(tester, find.text(L10n.undo));

    await _tap(tester, find.byTooltip(L10n.activityOptions));
    expect(item(L10n.activityMoveUp).enabled, isTrue);
    expect(item(L10n.activityMoveDown).enabled, isTrue);
  });

  _test('AC-10 · lỗi máy chủ khi lưu: trả về như cũ, Thử lại gửi lại', (tester) async {
    await tester.pumpWidget(_host(ActivityDetailScreen(tripId: fixtureItineraryTripId, activityId: _cham), repo: _fixtureRepo()));
    await tester.pumpAndSettle();

    _scenario = MockScenario.error;
    await _tap(tester, _pinSwitch());
    expect(tester.widget<Switch>(_pinSwitch()).value, isFalse);
    expect(find.text(_error), findsOneWidget);

    _scenario = MockScenario.normal;
    await _tap(tester, find.text(L10n.retry));
    expect(tester.widget<Switch>(_pinSwitch()).value, isTrue);
  });

  _test('rời RD-57 khi còn "Thử lại": snackbar đóng theo màn, không gọi lại màn đã đóng', (tester) async {
    final (state, trip) = _localTrip();
    final repo = FakeItineraryRepository(local: AppItinerarySource.of(state), scenario: () => _scenario);
    await tester.pumpWidget(_host(ItineraryScreen(trip: trip), repo: repo, state: state));
    await tester.pumpAndSettle();
    await _tap(tester, _stopRow('Phố cổ'));

    _scenario = MockScenario.offline;
    await _tap(tester, _pinSwitch());
    expect(find.text(L10n.retry), findsOneWidget);

    _scenario = MockScenario.normal;
    await _tap(tester, find.byTooltip(L10n.back));
    expect(find.byType(DayPlanView), findsOneWidget);
    expect(find.text(L10n.retry), findsNothing);
    expect(tester.takeException(), isNull);
    expect(trip.days.first.stops.first.pinned, isFalse);
  });

  _test('BUG-019 · RD-63 lịch đã lưu ở 360dp, chữ 130%: bìa không tràn', (tester) async {
    final (state, trip) = _localTrip();
    final repo = FakeItineraryRepository(local: AppItinerarySource.of(state), scenario: () => _scenario);
    await tester.pumpWidget(_host(ItineraryScreen(trip: trip), repo: repo, state: state, textScale: 1.3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('25 thg 12'), findsOneWidget);
    expect(find.textContaining('3 ${L10n.activities}'), findsOneWidget);
  }, size: const Size(1080, 2340));

  _test('TC-14 · chữ 130%, màn 360dp không tràn', (tester) async {
    await tester.pumpWidget(_host(
      ActivityDetailScreen(tripId: fixtureItineraryTripId, activityId: _cham, city: 'Đà Nẵng'),
      repo: _fixtureRepo(),
      textScale: 1.3,
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _tap(tester, find.byTooltip(L10n.activityOptions));
    expect(tester.takeException(), isNull);
  }, size: const Size(1080, 2340));

  group('TASK-120 · lịch trên máy chủ', () {
    const tripId = 'trip-1';

    Future<FakeServerItinerary> openDetail(WidgetTester tester, {FakeServerItinerary? server, String id = 'b'}) async {
      final it = server ?? FakeServerItinerary(serverItinerary());
      await tester.pumpWidget(
        _host(ActivityDetailScreen(tripId: tripId, activityId: id, serverBacked: true), repo: it, saves: it),
      );
      await tester.pumpAndSettle();
      return it;
    }

    ProviderContainer container(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(ActivityDetailScreen)));

    Finder chip(String name, String value) => find.bySemanticsLabel('$name: $value');

    /// Hộp chọn giờ: lăn [hours] giờ và [steps] bước 5 phút, rồi bấm Xong.
    Future<void> pickTime(WidgetTester tester, String current, {int hours = 0, int steps = 0}) async {
      await _tap(tester, chip(L10n.activityChipStart, current));
      await tester.drag(find.byKey(const Key('activity-hour-wheel')), Offset(0, -activityWheelItemExtent * hours));
      await tester.pumpAndSettle();
      await tester.drag(find.byKey(const Key('activity-minute-wheel')), Offset(0, -activityWheelItemExtent * steps));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(L10n.done));
    }

    (int, int) times(ItinerarySaveDraft draft, String id) {
      final a = draft.days.expand((d) => d.activities).singleWhere((a) => a.id == id);
      return (a.startTime, a.endTime);
    }

    _test('TC-07 · đổi giờ, thời lượng, ngày: mỗi lần một PUT với version đang giữ', (tester) async {
      final server = await openDetail(tester);

      await pickTime(tester, '13:00', hours: -3, steps: 6);
      expect((server.puts.single.version, times(server.puts.single, 'b')), (5, (630, 690)));
      expect(times(server.puts.single, 'a'), (540, 660));
      expect(find.text(L10n.activityStartsAt('10:30')), findsOneWidget);
      expect(find.text(L10n.undo), findsOneWidget);

      await tester.pump(activityUndoDuration);
      await tester.pumpAndSettle();
      await _tap(tester, chip(L10n.activityChipStay, '1 giờ'));
      await _tap(tester, find.widgetWithText(ChoiceChip, '2 giờ'));
      expect((server.puts.last.version, times(server.puts.last, 'b')), (6, (630, 750)));
      expect(find.byType(SnackBar), findsNothing);

      await _tap(tester, find.byIcon(Icons.calendar_today_outlined));
      await _tap(tester, find.text('${L10n.dayN} 2'));
      expect(server.puts, hasLength(3));
      expect(server.puts.last.version, 7);
      expect(server.puts.last.days[1].activities.single.id, 'b');
      expect(times(server.puts.last, 'b'), (630, 750));
      expect(find.text(L10n.activityMovedToDay(2)), findsOneWidget);
      expect(find.text(L10n.undo), findsOneWidget);

      expect(container(tester).read(savedItineraryProvider(tripId)).requireValue, same(server.current));
      expect(server.loads, 1, reason: 'không đọc lại sau khi lưu');
    });

    _test('TC-08 · trùng giờ: hộp cảnh báo, app tự tính "Đổi sang 11:00", chạm thì lưu', (tester) async {
      final server = await openDetail(tester);
      await pickTime(tester, '13:00', hours: -3);

      expect(find.text(L10n.activityOverlapWith('Bảo tàng')), findsOneWidget);
      await _tap(tester, find.text(L10n.activityShiftTo('11:00')));

      expect(times(server.puts.last, 'b'), (660, 720));
      expect(find.text(L10n.activityStartsAt('11:00')), findsOneWidget);
      expect(find.text(L10n.activityOverlapWith('Bảo tàng')), findsNothing);
    });

    _test('TC-08 (b) · ngoài giờ mở cửa: câu có khung giờ và giờ gợi ý', (tester) async {
      final base = serverItinerary();
      final late = serverActivity('b', 'Chợ Hàn', 1020, 1080).copyWith(
        warnings: const [ActivityWarning(type: WarningType.outsideOpeningHours)],
      );
      final server = FakeServerItinerary(
        base.copyWith(days: [base.days[0].copyWith(activities: [base.days[0].activities.first, late]), ...base.days.skip(1)]),
      );
      await openDetail(tester, server: server);

      expect(find.text(L10n.activityOutsideRange('08:00', '17:00')), findsOneWidget);
      expect(find.text(L10n.activityShiftTo('16:00')), findsOneWidget);
    });

    _test('TC-10 (a) · Hoàn tác sau đổi giờ: gửi bản chụp với version của lần lưu', (tester) async {
      final server = await openDetail(tester);
      await pickTime(tester, '13:00', hours: 1);
      await _tap(tester, find.text(L10n.undo));

      expect(server.puts, hasLength(2));
      expect((server.puts.last.version, times(server.puts.last, 'b')), (6, (780, 840)));
      expect(chip(L10n.activityChipStart, '13:00'), findsOneWidget);
      expect(container(tester).read(itineraryEditorProvider(tripId)), isNull);
    });

    _test('TC-10 (b) · bật Cố định: PATCH; hoàn tác là PATCH ngược với version của lần đó', (tester) async {
      final server = await openDetail(tester);
      await _tap(tester, _pinSwitch());
      expect(server.pins, [(activityId: 'b', isPinned: true, version: 5)]);
      expect(tester.widget<Switch>(_pinSwitch()).value, isTrue);

      final pending = container(tester).read(itineraryEditorProvider(tripId))!;
      final undone = container(tester).read(itineraryEditorProvider(tripId).notifier).undo(pending.token, serverBacked: true);
      await tester.pumpAndSettle();

      expect(await undone, isA<Ok<ItineraryEdit>>());
      expect(server.pins.last, (activityId: 'b', isPinned: false, version: 6));
      expect(tester.widget<Switch>(_pinSwitch()).value, isFalse);
      expect(server.puts, isEmpty);
    });

    _test('TC-10 (c) · xoá: nơi có sẵn hoặc origin vắng, lạ có Hoàn tác; nơi tự nhập, tự ghim thì không', (tester) async {
      for (final (origin, undo) in [
        (PlaceOrigin.catalog, findsOneWidget),
        (PlaceOrigin.unknown, findsOneWidget),
        (PlaceOrigin.userManual, findsNothing),
        (PlaceOrigin.userPinned, findsNothing),
      ]) {
        final server = FakeServerItinerary(serverItinerary(origin: origin));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          _host(const ItineraryScreen.server(tripId: tripId, title: 'Đà Nẵng', city: 'Đà Nẵng'), repo: server, saves: server),
        );
        await tester.pumpAndSettle();
        await _tap(tester, _stopRow('Chợ Hàn'));
        await _tap(tester, find.byTooltip(L10n.activityOptions));
        await _tap(tester, find.text(L10n.activityDelete));
        await _tap(tester, find.text(L10n.delete));

        expect(server.puts.single.days.first.activities.map((a) => a.id), ['a']);
        expect(find.text(L10n.activityDeleted), findsOneWidget);
        expect(find.text(L10n.undo), undo);
        expect(find.text(L10n.activityGone), findsNothing);
        await tester.pump(activityUndoDuration);
        await tester.pumpAndSettle();
      }
    });

    _test('AC-10 · snackbar Hoàn tác hết giờ thì bỏ bản hoàn tác', (tester) async {
      await openDetail(tester);
      await pickTime(tester, '13:00', hours: 1);
      expect(container(tester).read(itineraryEditorProvider(tripId)), isNotNull);

      await tester.pump(activityUndoDuration);
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
      expect(container(tester).read(itineraryEditorProvider(tripId)), isNull);
    });

    _test('TC-10 (f) · lịch giả: Hoàn tác đi qua ItineraryRepository.undo với token của kho giả', (tester) async {
      final repo = _UndoSpy();
      await tester.pumpWidget(_host(ActivityDetailScreen(tripId: fixtureItineraryTripId, activityId: _cham), repo: repo));
      await tester.pumpAndSettle();
      await _tap(tester, find.byIcon(Icons.calendar_today_outlined));
      await _tap(tester, find.text('${L10n.dayN} 2'));
      await _tap(tester, find.text(L10n.undo));

      expect(repo.tokens, ['undo-1']);
    });

    _test('AC-08 · menu chỉ còn Xoá hoạt động', (tester) async {
      await openDetail(tester);
      await _tap(tester, find.byTooltip(L10n.activityOptions));

      expect(find.text(L10n.activityDelete), findsOneWidget);
      expect(find.text(L10n.activityMoveUp), findsNothing);
      expect(find.text(L10n.activityMoveDown), findsNothing);
    });

    _test('TC-11 (a) · 409: hộp thoại câu của máy chủ, Tải lại đọc lịch mới, không ghi đè', (tester) async {
      final server = await openDetail(tester);
      server.editElsewhere();
      await pickTime(tester, '13:00', hours: 1);

      expect(find.widgetWithText(AlertDialog, versionConflictMessage), findsOneWidget);
      expect(chip(L10n.activityChipStart, '13:00'), findsOneWidget);
      await _tap(tester, find.text(L10n.activityReload));
      expect(server.loads, 2);
      expect(server.puts, hasLength(1));

      await pickTime(tester, '13:00', hours: 1);
      expect(server.puts.last.version, 6, reason: 'lần sửa sau dùng lịch vừa đọc');
      expect(find.text(L10n.activityStartsAt('14:00')), findsOneWidget);
    });

    _test('TC-11 (b) · mất mạng, Thử lại gặp 409 mà giờ mới đã vào → báo thành công, Hoàn tác được', (tester) async {
      final server = await openDetail(tester);
      server.lateFailures.add(const OfflineFailure());
      await pickTime(tester, '13:00', hours: 1);
      expect(find.text(_offline), findsOneWidget);
      expect(chip(L10n.activityChipStart, '13:00'), findsOneWidget);

      await _tap(tester, find.text(L10n.retry));

      expect(server.puts, hasLength(2));
      expect(server.puts.last.version, 5, reason: 'gửi lại đúng bản nháp');
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text(L10n.activityStartsAt('14:00')), findsOneWidget);
      await _tap(tester, find.text(L10n.undo));
      expect((server.puts.last.version, times(server.puts.last, 'b')), (6, (780, 840)));
    });

    _test('TC-11 (c) · như (b) nhưng đọc lại chưa thấy → hộp thoại xung đột', (tester) async {
      final server = await openDetail(tester);
      server.failures.add(const ServerFailure());
      await pickTime(tester, '13:00', hours: 1);
      expect(find.text(_error), findsOneWidget);
      server.editElsewhere();

      await _tap(tester, find.text(L10n.retry));

      expect(find.widgetWithText(AlertDialog, versionConflictMessage), findsOneWidget);
    });

    _test('AC-09 · mất mạng rồi Thử lại vào được: một lần ghi, có Hoàn tác', (tester) async {
      final server = await openDetail(tester);
      server.failures.add(const OfflineFailure());
      await pickTime(tester, '13:00', hours: 1);
      await _tap(tester, find.text(L10n.retry));

      expect(server.puts.map((d) => d.version), [5, 5]);
      expect(find.text(L10n.activityStartsAt('14:00')), findsOneWidget);
      expect(find.text(L10n.undo), findsOneWidget);
    });

    _test('TC-11 (d) · PATCH mất mạng, thử lại 409, đọc lại đã ghim → không hộp thoại', (tester) async {
      final server = await openDetail(tester);
      server.lateFailures.add(const OfflineFailure());
      await _tap(tester, _pinSwitch());
      expect(tester.widget<Switch>(_pinSwitch()).value, isFalse);

      await _tap(tester, find.text(L10n.retry));

      expect(server.pins.map((p) => p.version), [5, 5]);
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.widget<Switch>(_pinSwitch()).value, isTrue);
    });

    _test('TC-11 (e) · 409 không có messageVi → câu của app', (tester) async {
      final server = await openDetail(tester);
      server.failures.add(const ApiFailure(code: 'ITINERARY_VERSION_CONFLICT'));
      await pickTime(tester, '13:00', hours: 1);

      expect(find.text('Lịch trình vừa được sửa ở thiết bị khác. Vui lòng tải lại.'), findsOneWidget);
    });

    _test('Hoàn tác gặp 409 ở RD-57 → hộp thoại xung đột', (tester) async {
      final server = await openDetail(tester);
      await pickTime(tester, '13:00', hours: 1);
      server.editElsewhere();
      await _tap(tester, find.text(L10n.undo));

      expect(find.widgetWithText(AlertDialog, versionConflictMessage), findsOneWidget);
      await _tap(tester, find.text(L10n.activityReload));
      expect(chip(L10n.activityChipStart, '14:00'), findsOneWidget);
    });

    _test('§7 · 422 hiện câu của fieldError; DAYS_MISMATCH thì đọc lại, TIME_INVALID thì không', (tester) async {
      for (final (code, loads) in [('ITINERARY_DAYS_MISMATCH', 2), ('ITINERARY_ACTIVITY_TIME_INVALID', 1)]) {
        await tester.pumpWidget(const SizedBox.shrink());
        final server = await openDetail(tester);
        server.failures.add(
          ApiFailure(
            code: 'ITINERARY_VALIDATION_FAILED',
            messageVi: 'Chỉnh sửa chưa hợp lệ.',
            fieldErrors: [FieldError(field: 'days', code: code, messageVi: 'Câu của $code')],
          ),
        );
        await pickTime(tester, '13:00', hours: 1);

        expect(find.text('Câu của $code'), findsOneWidget);
        expect(chip(L10n.activityChipStart, '13:00'), findsOneWidget);
        expect(server.loads, loads);
      }
    });

    // Journal 2026-12-31-noi-issue-114-115.md, AC #114.
    group('TASK-029 · ghi chú, ngân sách, dự phòng', () {
      final cauRong = serverActivity('z', 'Cầu Rồng', 0, 60).place;

      /// Lịch mẫu với B đã sửa bằng [change]; [people] là số người máy chủ dùng để tính chi phí.
      FakeServerItinerary serverWith(
        ItineraryActivity Function(ItineraryActivity b) change, {
        int? people,
        bool assumed = false,
      }) {
        final base = serverItinerary();
        final [a, b] = base.days[0].activities;
        return FakeServerItinerary(
          Itinerary(
            tripId: base.tripId,
            version: base.version,
            days: [base.days[0].copyWith(activities: [a, change(b)]), ...base.days.skip(1)],
            costEstimate: people == null
                ? null
                : CostEstimate(
                    totalVnd: 0,
                    budgetVnd: 0,
                    isOverBudget: false,
                    overBudgetVnd: 0,
                    isIncomplete: false,
                    excludesIntercityTransport: false,
                    travelerCountUsed: people,
                    isTravelerCountAssumed: assumed,
                    groups: const [],
                  ),
          ),
        )..candidates = [cauRong];
      }

      Finder button(String label) => find.widgetWithText(AppButton, label);
      Finder title(String name) => find.descendant(of: find.byType(AppBar), matching: find.text(name));

      Future<void> saveNote(WidgetTester tester, String text) async {
        await _tap(tester, button(L10n.activityNote));
        await tester.enterText(find.byKey(const Key('activity-note-field')), text);
        await tester.pump();
        await _tap(tester, button(L10n.activityNoteSave));
      }

      _test('ghi chú: lưu là một PATCH chỉ có note; Hoàn tác gửi null với version vừa nhận', (tester) async {
        final server = await openDetail(tester);
        await saveNote(tester, 'Mang áo khoác');

        final sent = server.patches.single;
        expect((sent.activityId, sent.patch.version, sent.patch.note), ('b', 5, (value: 'Mang áo khoác')));
        expect((sent.patch.budgetVnd, sent.patch.backupPlaceId, sent.patch.isPinned), (null, null, null));
        expect(find.text('Mang áo khoác'), findsOneWidget);
        expect(find.text(L10n.activityNoteSaved), findsOneWidget);

        await _tap(tester, find.text(L10n.undo));
        final undo = server.patches.last.patch;
        expect((server.patches.length, undo.version, undo.note), (2, 6, (value: null)));
        expect((undo.budgetVnd, undo.backupPlaceId), (null, null));
        expect(find.text(L10n.activityNoteEmpty), findsOneWidget);
        expect(server.puts, isEmpty);
      });

      _test('xoá ghi chú rồi Hoàn tác: chữ cũ trở lại', (tester) async {
        final server = await openDetail(tester, server: serverWith((b) => b.copyWith(note: (value: 'Vé đã mua'))));
        await _tap(tester, find.byTooltip(L10n.delete));
        expect(server.patches.single.patch.note, (value: null));

        await _tap(tester, find.text(L10n.undo));
        expect(server.patches.last.patch.note, (value: 'Vé đã mua'));
        expect(find.text('Vé đã mua'), findsOneWidget);
      });

      _test('ngân sách: đặt 450.000, Hoàn tác gửi null; "Dự kiến" về giá nơi nhân số người', (tester) async {
        final server = await openDetail(
          tester,
          server: serverWith(
            (b) => b.copyWith(place: b.place.priced(40000)),
            people: 3,
          ),
        );
        expect(find.text('Dự kiến 120.000 đ'), findsOneWidget);

        await _tap(tester, button(L10n.activityBudgetSet));
        await tester.enterText(find.byKey(const Key('activity-budget-field')), '450000');
        await tester.pump();
        await _tap(tester, button(L10n.activityBudgetSave));
        expect(server.patches.single.patch.budgetVnd, (value: 450000));
        expect(find.text('Dự kiến 450.000 đ'), findsOneWidget, reason: 'tiền cả nhóm, không nhân nữa');

        await _tap(tester, find.text(L10n.undo));
        expect((server.patches.last.patch.version, server.patches.last.patch.budgetVnd), (6, (value: null)));
        expect(find.text('Dự kiến 120.000 đ'), findsOneWidget);
      });

      _test('"Dự kiến" khi có giá mà chưa biết số người: "chưa xác định", không ghi giá một người', (tester) async {
        await openDetail(tester, server: serverWith((b) => b.copyWith(place: b.place.priced(40000))));
        expect(find.text(L10n.activityPlannedUnknown), findsOneWidget);
        expect(find.textContaining('40.000'), findsNothing);
      });

      _test('"Dự kiến" khi máy chủ tạm tính 1 người: "chưa xác định", không ghi giá một người như tiền cả nhóm', (tester) async {
        await openDetail(
          tester,
          server: serverWith((b) => b.copyWith(place: b.place.priced(40000)), people: 1, assumed: true),
        );
        expect(find.text(L10n.activityPlannedUnknown), findsOneWidget);
        expect(find.textContaining('40.000'), findsNothing);
      });

      _test('đang lưu việc khác mà lưu ghi chú: đợi xong rồi gửi với version mới, không bỏ chữ vừa gõ', (tester) async {
        final server = await openDetail(tester);
        final gate = server.gate = Completer<void>();
        await _tap(tester, _pinSwitch());
        expect(server.pins, hasLength(1));

        await saveNote(tester, 'Mang áo khoác');
        expect(server.patches, isEmpty);
        gate.complete();
        await tester.pumpAndSettle();

        expect(server.patches.single.patch.note, (value: 'Mang áo khoác'));
        expect(server.patches.single.patch.version, 6);
        expect(find.text('Mang áo khoác'), findsOneWidget);
        expect(find.text(L10n.activityNoteSaved), findsOneWidget);
      });

      _test('đang Hoàn tác mà đặt ngân sách: đợi xong rồi gửi', (tester) async {
        final server = await openDetail(tester);
        await saveNote(tester, 'Mang áo khoác');
        final gate = server.gate = Completer<void>();
        await _tap(tester, find.text(L10n.undo));

        await _tap(tester, button(L10n.activityBudgetSet));
        await tester.enterText(find.byKey(const Key('activity-budget-field')), '450000');
        await tester.pump();
        await _tap(tester, button(L10n.activityBudgetSave));
        gate.complete();
        await tester.pumpAndSettle();

        expect((server.patches.last.patch.version, server.patches.last.patch.budgetVnd), (7, (value: 450000)));
        expect(find.text('Dự kiến 450.000 đ'), findsOneWidget);
      });

      /// Mở RD-57 từ RD-63, RD-63 mở từ một màn khác.
      Future<FakeServerItinerary> openFromTrips(WidgetTester tester) async {
        final server = serverWith((b) => b);
        await tester.pumpWidget(
          _host(
            Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ItineraryScreen.server(tripId: tripId, title: 'Đà Nẵng', city: 'Đà Nẵng'),
                    ),
                  ),
                  child: const Text('Danh sách chuyến'),
                ),
              ),
            ),
            repo: server,
            saves: server,
          ),
        );
        await _tap(tester, find.text('Danh sách chuyến'));
        await _tap(tester, _stopRow('Chợ Hàn'));
        return server;
      }

      /// Đóng RD-57 rồi RD-63: không màn nào còn giữ lịch.
      Future<void> leaveBoth(WidgetTester tester) async {
        await _tap(tester, find.byTooltip(L10n.back));
        Navigator.of(tester.element(find.byType(ItineraryScreen))).pop();
        await tester.pumpAndSettle();
        expect(find.byType(ItineraryScreen), findsNothing);
      }

      /// Mở RD-57 từ RD-63, gõ ghi chú, rời màn khi máy chủ chưa trả lời.
      Future<FakeServerItinerary> leaveWhileSaving(WidgetTester tester, Failure failure) async {
        final server = await openFromTrips(tester);
        final gate = server.gate = Completer<void>();
        server.failures.add(failure);
        await saveNote(tester, 'Mang áo khoác');
        await _tap(tester, find.byTooltip(L10n.back));
        expect(find.byType(ActivityDetailScreen), findsNothing);
        gate.complete();
        await tester.pumpAndSettle();
        return server;
      }

      _test('rời màn khi ghi chú đang lưu mà mất mạng: báo ở RD-63, Thử lại gửi lại đúng chữ đã gõ', (tester) async {
        final server = await leaveWhileSaving(tester, const OfflineFailure());
        expect(find.text(_offline), findsOneWidget);

        await _tap(tester, find.text(L10n.retry));
        expect(server.patches.map((p) => p.patch.note), [(value: 'Mang áo khoác'), (value: 'Mang áo khoác')]);
        expect(server.current.days.first.activities.last.note, 'Mang áo khoác');
        expect(find.text(L10n.activityNoteSaved), findsOneWidget);
      });

      _test('rời màn khi ghi chú đang lưu mà gặp 409: báo câu của máy chủ, có Tải lại', (tester) async {
        await leaveWhileSaving(tester, versionConflict);
        expect(find.text(versionConflictMessage), findsOneWidget);
        expect(find.text(L10n.activityReload), findsOneWidget);
      });

      _test('rời cả RD-57 và RD-63 rồi mới Thử lại: gửi với version đã biết, ghi chú vào lịch', (tester) async {
        final server = await openFromTrips(tester);
        final gate = server.gate = Completer<void>();
        server.failures.add(const OfflineFailure());
        await saveNote(tester, 'Mang áo khoác');
        await leaveBoth(tester);
        gate.complete();
        await tester.pumpAndSettle();
        expect(find.text(_offline), findsOneWidget);

        await _tap(tester, find.text(L10n.retry));
        expect(server.patches.map((p) => p.patch.version), [5, 5]);
        expect(server.current.days.first.activities.last.note, 'Mang áo khoác');
        expect(find.text(L10n.activityNoteSaved), findsOneWidget);
      });

      _test('ghi chú còn chờ việc khác mà rời cả hai màn: vẫn gửi với version mới', (tester) async {
        final server = await openFromTrips(tester);
        final gate = server.gate = Completer<void>();
        await _tap(tester, _pinSwitch());
        await saveNote(tester, 'Mang áo khoác');
        await leaveBoth(tester);
        gate.complete();
        await tester.pumpAndSettle();

        expect(server.patches.single.patch.version, 6);
        expect(server.current.days.first.activities.last.note, 'Mang áo khoác');
        expect(find.text(L10n.activityNoteSaved), findsOneWidget);
      });

      _test('rời cả hai màn, lịch bị sửa ở máy khác rồi mới Thử lại: báo xung đột, không ghi đè', (tester) async {
        final server = await openFromTrips(tester);
        final gate = server.gate = Completer<void>();
        server.failures.add(const OfflineFailure());
        await saveNote(tester, 'Mang áo khoác');
        await leaveBoth(tester);
        gate.complete();
        await tester.pumpAndSettle();
        server.editElsewhere();

        await _tap(tester, find.text(L10n.retry));
        expect(server.current.days.first.activities.last.note, isNull);
        expect(find.text(versionConflictMessage), findsOneWidget);
        expect(find.text(L10n.activityReload), findsOneWidget);
      });

      _test('máy khác sửa ghi chú, mở lại chuyến rồi mới Thử lại: báo xung đột, không ghi đè', (tester) async {
        final server = await openFromTrips(tester);
        server.failures.add(const OfflineFailure());
        await saveNote(tester, 'Mang áo khoác');
        await leaveBoth(tester);
        server.current = server.current.copyWith(
          version: 6,
          days: [
            for (final d in server.current.days)
              d.copyWith(
                activities: [for (final a in d.activities) a.id == 'b' ? a.copyWith(note: (value: 'Mang ô')) : a],
              ),
          ],
        );
        await _tap(tester, find.text('Danh sách chuyến'));
        expect(_stopRow('Chợ Hàn'), findsOneWidget);

        await _tap(tester, find.text(L10n.retry));
        expect(server.current.days.first.activities.last.note, 'Mang ô');
        expect(find.text(versionConflictMessage), findsOneWidget);
      });

      _test('Cố định lỗi về đúng lúc RD-57 đang đóng: không để lại nút Thử lại không chạy', (tester) async {
        final server = await openFromTrips(tester);
        final gate = server.gate = Completer<void>();
        server.failures.add(const OfflineFailure());
        await _tap(tester, _pinSwitch());
        await tester.tap(find.byTooltip(L10n.back));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.byType(ActivityDetailScreen), findsOneWidget);
        gate.complete();
        await tester.pumpAndSettle();
        expect(find.byType(ActivityDetailScreen), findsNothing);
        expect(find.text(L10n.retry), findsNothing);
      });

      _test('Hoàn tác lỗi về đúng lúc RD-57 đang đóng: vẫn báo ở RD-63', (tester) async {
        final server = await openFromTrips(tester);
        await saveNote(tester, 'Mang áo khoác');
        final gate = server.gate = Completer<void>();
        server.failures.add(const OfflineFailure());
        await _tap(tester, find.text(L10n.undo));
        await tester.tap(find.byTooltip(L10n.back));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.byType(ActivityDetailScreen), findsOneWidget);
        gate.complete();
        await tester.pumpAndSettle();
        expect(find.byType(ActivityDetailScreen), findsNothing);
        expect(find.text(_offline), findsOneWidget);
      });

      _test('rời màn, mất mạng sau khi máy chủ đã lưu: Thử lại gặp 409 thì báo đã lưu', (tester) async {
        final server = await openFromTrips(tester);
        final gate = server.gate = Completer<void>();
        server.lateFailures.add(const OfflineFailure());
        await saveNote(tester, 'Mang áo khoác');
        await _tap(tester, find.byTooltip(L10n.back));
        gate.complete();
        await tester.pumpAndSettle();

        await _tap(tester, find.text(L10n.retry));
        expect(find.text(versionConflictMessage), findsNothing);
        expect(find.text(L10n.activityNoteSaved), findsOneWidget);
      });

      for (final (name, failure, action) in [
        ('mất mạng', const OfflineFailure() as Failure, L10n.retry),
        ('409', versionConflict as Failure, L10n.activityReload),
      ]) {
        _test('lỗi $name về đúng lúc RD-57 đang đóng: nút ở RD-63 vẫn chạy', (tester) async {
          final server = await openFromTrips(tester);
          final gate = server.gate = Completer<void>();
          server.failures.add(failure);
          await saveNote(tester, 'Mang áo khoác');
          await tester.tap(find.byTooltip(L10n.back));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));
          expect(find.byType(ActivityDetailScreen), findsOneWidget);
          gate.complete();
          await tester.pumpAndSettle();
          expect(find.byType(ActivityDetailScreen), findsNothing);
          expect(find.byType(AlertDialog), findsNothing);

          final loads = server.loads;
          await _tap(tester, find.text(action));
          if (failure == versionConflict) {
            expect(server.loads, loads + 1);
          } else {
            expect(server.current.days.first.activities.last.note, 'Mang áo khoác');
          }
        });
      }

      _test('lỗi đã hiện ở RD-57 rồi mới Quay lại: Thử lại còn ở RD-63 và gửi đúng chữ', (tester) async {
        final server = await openFromTrips(tester);
        server.failures.add(const OfflineFailure());
        await saveNote(tester, 'Mang áo khoác');
        await _tap(tester, find.byTooltip(L10n.back));
        expect(find.byType(ActivityDetailScreen), findsNothing);

        await _tap(tester, find.text(L10n.retry));
        expect(server.current.days.first.activities.last.note, 'Mang áo khoác');
        expect(find.text(L10n.activityNoteSaved), findsOneWidget);
      });

      _test('"Thử lại" của Đổi sang khi dự phòng đã bị thay ở máy khác: không gửi', (tester) async {
        final server = await openDetail(tester, server: serverWith((b) => b.copyWith(backup: (value: cauRong))));
        server.failures.add(const OfflineFailure());
        await _tap(tester, button(L10n.activityBackupSwap));
        final other = serverActivity('y', 'Chùa Cầu', 0, 60).place;
        server.current = server.current.copyWith(
          version: 6,
          days: [
            for (final d in server.current.days)
              d.copyWith(activities: [for (final a in d.activities) a.id == 'b' ? a.copyWith(backup: (value: other)) : a]),
          ],
        );
        await _tap(tester, _pinSwitch());
        await _tap(tester, find.text(L10n.activityReload));
        expect(find.text('Chùa Cầu'), findsOneWidget);

        await _tap(tester, find.text(L10n.retry));
        expect(server.swaps, hasLength(1));
      });

      _test('ô ghi chú dừng ở 500 mã ký tự như máy chủ đếm, không cắt đôi emoji ghép', (tester) async {
        await openDetail(tester);
        await _tap(tester, button(L10n.activityNote));
        final field = find.byKey(const Key('activity-note-field'));
        // 👨‍👩‍👧 là 5 mã ký tự, một ký tự hiển thị.
        await tester.enterText(field, '${'a' * 498}👨‍👩‍👧');
        await tester.pump();
        expect(tester.widget<TextField>(field).controller!.text, 'a' * 498);
      });

      _test('ô ngân sách nhận tới 10 tỷ, gõ quá thì giữ số cũ', (tester) async {
        await openDetail(tester);
        await _tap(tester, button(L10n.activityBudgetSet));
        final field = find.byKey(const Key('activity-budget-field'));
        await tester.enterText(field, '10000000000');
        await tester.pump();
        expect(find.text('10.000.000.000'), findsOneWidget);
        await tester.enterText(field, '10000000001');
        await tester.pump();
        expect(find.text('10.000.000.000'), findsOneWidget);
      });

      _test('dự phòng: chọn nơi cùng loại, cùng điểm đến; Đổi sang và Hoàn tác đều gọi backup-swap', (tester) async {
        final server = await openDetail(tester, server: serverWith((b) => b));
        await _tap(tester, find.text(L10n.activityBackupAdd));
        expect(server.searches.single, (kind: ActivityKind.attraction, destinationId: 'd-1'));
        await _tap(tester, find.text('Cầu Rồng'));
        expect((server.patches.single.patch.version, server.patches.single.patch.backupPlaceId), (5, (value: 'p-z')));
        expect(find.text('Cầu Rồng'), findsOneWidget);

        await _tap(tester, button(L10n.activityBackupSwap));
        expect(server.swaps, [(activityId: 'b', version: 6)]);
        expect(title('Cầu Rồng'), findsOneWidget);
        expect(find.text(L10n.activityBackupSwapped('Cầu Rồng')), findsOneWidget);

        await _tap(tester, find.text(L10n.undo));
        expect(server.swaps, [(activityId: 'b', version: 6), (activityId: 'b', version: 7)]);
        expect(title('Chợ Hàn'), findsOneWidget);
        expect(server.puts, isEmpty);
      });

      _test('bỏ dự phòng rồi Hoàn tác: gửi lại id nơi cũ', (tester) async {
        final server = await openDetail(tester, server: serverWith((b) => b.copyWith(backup: (value: cauRong))));
        await _tap(tester, find.byTooltip(L10n.activityBackupRemove('Cầu Rồng')));
        expect(server.patches.single.patch.backupPlaceId, (value: null));
        expect(find.text(L10n.activityBackupAdd), findsOneWidget);

        await _tap(tester, find.text(L10n.undo));
        expect(server.patches.last.patch.backupPlaceId, (value: 'p-z'));
        expect(find.text('Cầu Rồng'), findsOneWidget);
      });

      _test('Đổi sang mất mạng mà đã vào máy chủ: Thử lại gặp 409 thì báo thành công, không đổi ngược', (tester) async {
        final server = await openDetail(tester, server: serverWith((b) => b.copyWith(backup: (value: cauRong))));
        server.lateFailures.add(const OfflineFailure());
        await _tap(tester, button(L10n.activityBackupSwap));
        expect(find.text(_offline), findsOneWidget);
        expect(title('Chợ Hàn'), findsOneWidget);

        await _tap(tester, find.text(L10n.retry));

        expect(server.swaps.map((s) => s.version), [5, 5], reason: 'gửi lại đúng version cũ');
        expect(find.byType(AlertDialog), findsNothing);
        expect(title('Cầu Rồng'), findsOneWidget);
        expect(find.text(L10n.activityBackupSwapped('Cầu Rồng')), findsOneWidget);
      });

      _test('"Thử lại" cũ của Đổi sang sau khi Tải lại đã thấy nơi mới: không đổi ngược', (tester) async {
        final server = await openDetail(tester, server: serverWith((b) => b.copyWith(backup: (value: cauRong))));
        server.lateFailures.add(const OfflineFailure());
        await _tap(tester, button(L10n.activityBackupSwap));
        await _tap(tester, _pinSwitch());
        await _tap(tester, find.text(L10n.activityReload));
        expect(title('Cầu Rồng'), findsOneWidget);

        await _tap(tester, find.text(L10n.retry));

        expect(server.swaps, hasLength(1));
        expect(title('Cầu Rồng'), findsOneWidget);
      });

      _test('bỏ dự phòng là nơi tự thêm hoặc khác điểm đến của ngày: không mời Hoàn tác', (tester) async {
        final [mine, far] = [
          serverActivity('z', 'Nhà cô Ba', 0, 60, origin: PlaceOrigin.userManual).place,
          serverActivity('y', 'Chùa Cầu', 0, 60, destinationId: 'd-2').place,
        ];
        for (final backup in [mine, far]) {
          await tester.pumpWidget(const SizedBox());
          final server = await openDetail(tester, server: serverWith((b) => b.copyWith(backup: (value: backup))));
          await _tap(tester, find.byTooltip(L10n.activityBackupRemove(backup.name)));
          expect(server.patches.single.patch.backupPlaceId, (value: null));
          expect(find.text(L10n.activityDeleted), findsOneWidget);
          expect(find.text(L10n.undo), findsNothing);
        }
      });

      _test('Đổi sang chưa rõ kết quả rồi chọn Xoá: gửi lệnh xoá, không gửi lại lệnh đổi', (tester) async {
        final server = await openDetail(tester, server: serverWith((b) => b.copyWith(backup: (value: cauRong))));
        server.failures.add(const OfflineFailure());
        await _tap(tester, button(L10n.activityBackupSwap));

        await _tap(tester, find.byTooltip(L10n.activityOptions));
        await _tap(tester, find.text(L10n.activityDelete));
        await _tap(tester, find.text(L10n.delete));

        expect(server.swaps, hasLength(1));
        expect(server.puts.single.days.first.activities.map((a) => a.id), ['a']);
      });

      _test('ghi chú mất mạng, Thử lại gặp 409 mà chữ đã vào: báo đã lưu, không hộp thoại', (tester) async {
        final server = await openDetail(tester);
        server.lateFailures.add(const OfflineFailure());
        await saveNote(tester, 'Mang áo khoác');
        expect(find.text(L10n.activityNoteEmpty), findsOneWidget, reason: 'lỗi thì về giá trị cũ');

        await _tap(tester, find.text(L10n.retry));

        expect(server.patches.map((p) => p.patch.version), [5, 5]);
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text(L10n.activityNoteSaved), findsOneWidget);
        expect(find.text('Mang áo khoác'), findsOneWidget);
      });

      _test('ghi chú gặp 409: hộp thoại Tải lại, không ghi đè', (tester) async {
        final server = await openDetail(tester);
        server.editElsewhere();
        await saveNote(tester, 'Mang áo khoác');

        expect(find.widgetWithText(AlertDialog, versionConflictMessage), findsOneWidget);
        await _tap(tester, find.text(L10n.activityReload));
        expect((server.patches.length, server.loads), (1, 2));
        expect(find.text(L10n.activityNoteEmpty), findsOneWidget);
      });

      _test('máy chủ báo không còn dự phòng: hiện câu của máy chủ, đọc lại lịch', (tester) async {
        final server = await openDetail(tester, server: serverWith((b) => b.copyWith(backup: (value: cauRong))));
        server.failures.add(const ApiFailure(code: 'ITINERARY_NO_BACKUP', messageVi: 'Hoạt động chưa có nơi dự phòng.'));
        await _tap(tester, button(L10n.activityBackupSwap));

        expect(find.text('Hoạt động chưa có nơi dự phòng.'), findsOneWidget);
        expect(server.loads, 2);
      });

      _test('xoá nơi có ghi chú, ngân sách, dự phòng rồi Hoàn tác ở RD-63: ba giá trị còn nguyên', (tester) async {
        final server = serverWith(
          (b) => b.copyWith(note: (value: 'Vé đã mua'), budgetVnd: (value: 450000), backup: (value: cauRong)),
        );
        await tester.pumpWidget(
          _host(const ItineraryScreen.server(tripId: tripId, title: 'Đà Nẵng', city: 'Đà Nẵng'), repo: server, saves: server),
        );
        await tester.pumpAndSettle();
        await _tap(tester, _stopRow('Chợ Hàn'));
        await _tap(tester, find.byTooltip(L10n.activityOptions));
        await _tap(tester, find.text(L10n.activityDelete));
        await _tap(tester, find.text(L10n.delete));
        await _tap(tester, find.text(L10n.undo));

        final back = server.current.days.first.activities.last;
        expect(back.id, isNot('b'));
        expect((back.note, back.budgetVnd, back.backup?.name), ('Vé đã mua', 450000, 'Cầu Rồng'));
      });
    });
  });

  // Journal 2026-12-27-rd57-cham-the-mo-rd06.md: AC-1 → AC-4.
  group('RD-57 chạm thẻ địa điểm', () {
    final card = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_PlaceCard');
    Finder nameInCard(String name) => find.descendant(of: card, matching: find.text(name));
    Finder buttonInCard() => find.descendant(
          of: card,
          matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.button == true),
        );

    Future<FakeCommunityNavigator> open(WidgetTester tester, Itinerary itinerary) async {
      final navigator = FakeCommunityNavigator();
      final server = FakeServerItinerary(itinerary);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_host(
        const ActivityDetailScreen(tripId: 'trip-1', activityId: 'b', serverBacked: true),
        repo: server,
        saves: server,
        navigator: navigator,
      ));
      await tester.pumpAndSettle();
      return navigator;
    }

    _test('AC-1, AC-4 · nơi trong kho: chạm thẻ mở RD-06 đúng placeId, thẻ là nút', (tester) async {
      final navigator = await open(tester, serverItinerary());

      expect(buttonInCard(), findsOneWidget);
      await _tap(tester, nameInCard('Chợ Hàn'));

      expect(navigator.calls, ['place:Chợ Hàn']);
      expect(navigator.placeIds, ['p-b']);
    });

    _test('AC-2 · nơi tự nhập, tự ghim, origin lạ: thẻ không chạm được', (tester) async {
      for (final origin in [PlaceOrigin.userManual, PlaceOrigin.userPinned, PlaceOrigin.unknown]) {
        final navigator = await open(tester, serverItinerary(origin: origin));

        expect(buttonInCard(), findsNothing, reason: '$origin');
        await _tap(tester, nameInCard('Chợ Hàn'));
        expect(navigator.calls, isEmpty, reason: '$origin');
      }
    });

    _test('AC-3 · tour: không mở RD-06', (tester) async {
      final navigator = await open(tester, serverItinerary(kind: ActivityKind.tour));

      expect(buttonInCard(), findsNothing);
      await _tap(tester, nameInCard('Chợ Hàn'));
      expect(navigator.calls, isEmpty);
    });
  });

  group('TASK-142 · ảnh bìa ở thẻ địa điểm', () {
    final photoUrl = Uri.parse('https://media.example/p-b.jpg?sig=bi-mat');
    final card = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_PlaceCard');
    Finder inCard(Finder matching) => find.descendant(of: card, matching: matching);
    final image = inCard(find.byType(Image));
    final kindIcon = inCard(find.byWidgetPredicate((w) => w is Icon && w.icon == Icons.account_balance_outlined && w.size == 28));

    setUpAll(() => registerFallbackValue(Uri()));
    setUp(() {
      imageCache.clear();
      imageCache.clearLiveImages();
    });

    Future<FakeCommunityNavigator> open(WidgetTester tester, {Uri? coverPhotoUrl, double textScale = 1}) async {
      final navigator = FakeCommunityNavigator();
      final server = FakeServerItinerary(serverItinerary(coverPhotoUrl: coverPhotoUrl));
      await tester.pumpWidget(_host(
        const ActivityDetailScreen(tripId: 'trip-1', activityId: 'b', serverBacked: true),
        repo: server,
        saves: server,
        navigator: navigator,
        textScale: textScale,
      ));
      await tester.pumpAndSettle();
      return navigator;
    }

    _test('TC-T142-7 · có ảnh: đúng một ảnh 64×64 đúng địa chỉ, không đọc riêng cho trình đọc màn hình', (tester) async {
      await open(tester, coverPhotoUrl: photoUrl);

      final shown = tester.widget<Image>(image);
      expect((shown.image as NetworkImage).url, photoUrl.toString());
      expect(shown.excludeFromSemantics, isTrue);
      expect(shown.fit, BoxFit.cover);
      expect(tester.getSize(image), const Size(64, 64));
      final clip = tester.widget<ClipRRect>(find.ancestor(of: image, matching: inCard(find.byType(ClipRRect))));
      expect(clip.borderRadius, BorderRadius.circular(16));
      expect(inCard(find.text('Chợ Hàn')), findsOneWidget);
    });

    _test('TC-T142-8 · ảnh tải lỗi: về ô biểu tượng, lỗi không vào FlutterError.onError', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final old = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        // HTTP giả của flutter_test trả 400.
        await tester.runAsync(() async {
          await open(tester, coverPhotoUrl: photoUrl);
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pumpAndSettle();
      } finally {
        FlutterError.onError = old;
      }

      expect(errors, isEmpty);
      expect(tester.takeException(), isNull);
      expect(image, findsOneWidget);
      expect(kindIcon, findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    _test('TC-T142-9 · không có ảnh: ô biểu tượng, không dựng Image', (tester) async {
      await open(tester);

      expect(image, findsNothing);
      expect(kindIcon, findsOneWidget);
    });

    _test('TC-T142-10 · có ảnh, chữ 130%, màn 360dp không tràn', (tester) async {
      await open(tester, coverPhotoUrl: photoUrl, textScale: 1.3);

      expect(image, findsOneWidget);
      expect(tester.takeException(), isNull);
    }, size: const Size(1080, 2340));

    _test('TC-T142-11 · chạm thẻ có ảnh vẫn mở RD-06', (tester) async {
      final navigator = await open(tester, coverPhotoUrl: photoUrl);

      await _tap(tester, image);

      expect(navigator.placeIds, ['p-b']);
    });

    _test('TC-T142-14 · đang tải là ô biểu tượng, tải xong là ảnh', (tester) async {
      final client = _imageClient();
      // Không dùng HttpOverrides: NetworkImage giữ một HttpClient tĩnh tạo ở lần tải đầu của cả file.
      debugNetworkImageHttpClientProvider = () => client;
      try {
        await open(tester, coverPhotoUrl: photoUrl);
        expect(image, findsOneWidget);
        expect(kindIcon, findsOneWidget, reason: 'chưa giải mã xong');

        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();
        expect(image, findsOneWidget);
        expect(kindIcon, findsNothing, reason: 'ảnh đã hiện');
        verify(() => client.getUrl(photoUrl)).called(1);
      } finally {
        debugNetworkImageHttpClientProvider = null;
      }
    });
  });
}

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _Client extends Mock implements HttpClient {}

class _Request extends Mock implements HttpClientRequest {}

class _Response extends Mock implements HttpClientResponse {}

class _Headers extends Mock implements HttpHeaders {}

/// Trả PNG 1×1 cho mọi địa chỉ.
HttpClient _imageClient() {
  final response = _Response();
  when(() => response.statusCode).thenReturn(200);
  when(() => response.contentLength).thenReturn(_png.length);
  when(() => response.compressionState).thenReturn(HttpClientResponseCompressionState.notCompressed);
  when(
    () => response.listen(any(), onError: any(named: 'onError'), onDone: any(named: 'onDone'), cancelOnError: any(named: 'cancelOnError')),
  ).thenAnswer(
    (c) => Stream<List<int>>.value(_png).listen(
      c.positionalArguments.single as void Function(List<int>),
      onDone: c.namedArguments[#onDone] as void Function()?,
    ),
  );
  final request = _Request();
  when(() => request.headers).thenReturn(_Headers());
  when(request.close).thenAnswer((_) async => response);
  final client = _Client();
  when(() => client.getUrl(any())).thenAnswer((_) async => request);
  return client;
}

/// Kho giả ghi lại token hoàn tác nhận được.
class _UndoSpy extends FakeItineraryRepository {
  _UndoSpy() : super(loader: FixtureLoader(rootBundle, Duration.zero));

  final tokens = <String>[];

  @override
  Future<Result<ItineraryEdit>> undo(String tripId, String undoToken) {
    tokens.add(undoToken);
    return super.undo(tripId, undoToken);
  }
}

extension on ActivityPlace {
  ActivityPlace priced(int amountVnd) => ActivityPlace(
    id: id,
    origin: origin,
    type: type,
    name: name,
    destinationId: destinationId,
    openingHours: openingHours,
    price: PlacePrice(status: DataStatus.known, amountVnd: amountVnd),
  );
}
