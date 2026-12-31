// Menu nút giữa và La Cà nổi (journal 2026-12-28-menu-nut-giua-la-ca.md, AC 1–5).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/shell/app_tab_bar.dart';
import 'package:travel_connect/app/shell/ask_la_ca_button.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/shared/trip_members/state/trip_members_providers.dart';
import 'package:travel_connect/core/widgets/app_mascot.dart';
import 'package:travel_connect/core/widgets/motion_clock.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/checkin/presentation/checkin_photos_screen.dart';
import 'package:travel_connect/features/checkin/state/checkin_places_controller.dart';
import 'package:travel_connect/features/trip_collab/presentation/join_trip_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';

import '../support/fake_checkin_repository.dart';
import '../support/fake_trip_members_repository.dart';

const _items = ['Check-in', 'Thêm chi tiêu', 'Tham gia chuyến đi', 'Tạo lịch trình'];

/// Tài khoản chưa có chuyến nào.
class _NoTrips extends Fake implements TripManageRepository {
  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async => Ok(
    TripListResult(
      items: const [],
      pagination: (limit: limit, offset: offset, total: 0),
      counts: (ongoing: 0, upcoming: 0, past: 0),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(360, 800),
  double textScale = 1,
  bool still = false,
  double keyboard = 0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        checkinRepositoryProvider.overrideWithValue(FakeCheckinRepository()),
        tripMembersRepositoryProvider.overrideWithValue(FakeTripMembersRepository()),
        tripManageRepositoryProvider.overrideWith((ref, source) => _NoTrips()),
      ],
      retry: (_, _) => null,
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: still,
              viewInsets: EdgeInsets.only(bottom: keyboard),
            ),
            child: child!,
          ),
          home: Scaffold(
            extendBody: true,
            bottomNavigationBar: AppTabBar(index: 0, onSelect: (_) {}),
            floatingActionButton: const AskLaCaButton(),
            floatingActionButtonLocation: AskLaCaButton.location,
            body: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byIcon(AppIcons.navCreate));
  await tester.pumpAndSettle();
}

void _expectClosed() {
  for (final item in _items) {
    expect(find.text(item), findsNothing, reason: item);
  }
}

void main() {
  testWidgets('AC1: bung bốn mục, dấu X nằm đúng chỗ nút giữa', (tester) async {
    await _pump(tester);
    _expectClosed();
    final disc = tester.getCenter(find.byIcon(AppIcons.navCreate));

    await _open(tester);

    var last = 0.0;
    for (final item in _items) {
      final y = tester.getCenter(find.text(item)).dy;
      expect(y, greaterThan(last), reason: item);
      last = y;
    }
    final close = tester.getCenter(find.byIcon(AppIcons.close));
    expect(close.dx, closeTo(disc.dx, 0.5));
    expect(close.dy, closeTo(disc.dy, 0.5));
  });

  testWidgets('AC2: "Tạo lịch trình" đóng menu và mở RD-31', (tester) async {
    await _pump(tester);
    await _open(tester);
    await tester.tap(find.text('Tạo lịch trình'));
    await tester.pumpAndSettle();

    expect(find.byType(TripInfoScreen), findsOneWidget);
    expect(find.byIcon(AppIcons.navCreate), findsNothing);
  });

  testWidgets('TC-T192-20: "Check-in" đóng menu và mở bước chụp ảnh', (tester) async {
    await _pump(tester);
    await _open(tester);
    await tester.tap(find.text('Check-in'));
    await tester.pumpAndSettle();

    expect(find.byType(CheckinPhotosScreen), findsOneWidget);
    expect(find.byIcon(AppIcons.navCreate), findsNothing);
  });

  testWidgets('TASK-037 · "Tham gia chuyến đi" đóng menu và mở màn nhập mã', (tester) async {
    await _pump(tester);
    await _open(tester);
    await tester.tap(find.text('Tham gia chuyến đi'));
    await tester.pumpAndSettle();

    expect(find.byType(JoinTripScreen), findsOneWidget);
    expect(find.byIcon(AppIcons.navCreate), findsNothing);
  });

  testWidgets('TC-01 (TASK-229) · cả bốn mục bấm được, không còn "Sắp có"', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    await _open(tester);

    expect(find.text('Sắp có'), findsNothing);
    for (final item in _items) {
      expect(tester.getSemantics(find.bySemanticsLabel(item)), isSemantics(isButton: true, hasTapAction: true));
    }
    handle.dispose();
  });

  testWidgets('TASK-229 · "Thêm chi tiêu" đóng menu và hỏi chi cho chuyến nào', (tester) async {
    await _pump(tester);
    await _open(tester);
    await tester.tap(find.text('Thêm chi tiêu'));
    await tester.pumpAndSettle();

    expect(find.text('Chi cho chuyến nào?'), findsOneWidget);
    expect(find.byIcon(AppIcons.close), findsNothing);
  });

  group('AC4: đóng menu', () {
    final ways = <String, Future<void> Function(WidgetTester)>{
      'chạm X': (t) => t.tap(find.byIcon(AppIcons.close)),
      'chạm nền tối': (t) => t.tapAt(const Offset(20, 60)),
      'nút Back': (t) async => t.binding.handlePopRoute(),
    };
    for (final way in ways.entries) {
      testWidgets(way.key, (tester) async {
        await _pump(tester);
        await _open(tester);
        await way.value(tester);
        await tester.pumpAndSettle();

        _expectClosed();
        expect(find.byType(AppTabBar), findsOneWidget);
      });
    }

    testWidgets('giảm chuyển động: hiện đủ ngay ở khung hình đầu', (tester) async {
      await _pump(tester, still: true);
      await tester.tap(find.byIcon(AppIcons.navCreate));
      await tester.pump();
      await tester.pump();

      // Đo từng mục, không đo cả màn: gợn chạm của nút giữa vẫn chạy.
      final fades = tester.widgetList<FadeTransition>(
        find.ancestor(of: find.text('Check-in'), matching: find.byType(FadeTransition)),
      );
      expect(fades, isNotEmpty);
      expect(fades.every((f) => f.opacity.value == 1), isTrue);
      final early = tester.getRect(find.text('Check-in'));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Check-in')), early);

      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pump();
      await tester.pump();
      _expectClosed();
    });
  });

  testWidgets('chạm đúp nút giữa chỉ mở một menu', (tester) async {
    await _pump(tester);
    final at = tester.getCenter(find.byIcon(AppIcons.navCreate));
    await tester.tapAt(at);
    await tester.tapAt(at);
    await tester.pumpAndSettle();

    expect(find.text('Check-in').evaluate().length, lessThanOrEqualTo(1));
  });

  testWidgets('cỡ chữ 130% và màn thấp: không tràn, X vẫn đúng chỗ, mọi mục cuộn tới được', (tester) async {
    await _pump(tester, size: const Size(320, 360), textScale: 1.3);
    final disc = tester.getCenter(find.byIcon(AppIcons.navCreate));
    await _open(tester);

    expect(tester.takeException(), isNull);
    expect(tester.getCenter(find.byIcon(AppIcons.close)).dy, closeTo(disc.dy, 0.5));
    await tester.ensureVisible(find.text('Check-in'));
    await tester.pumpAndSettle();
    expect(find.text('Check-in').hitTestable(), findsOneWidget);
  });

  group('AC5: La Cà nổi', () {
    testWidgets('nằm góc phải, trên thanh dưới, chạm mở RD-28 hỏi chung', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);
      final rect = tester.getRect(find.byType(AskLaCaButton));

      expect(rect.right, closeTo(360 - 16, 0.5));
      expect(rect.bottom, lessThanOrEqualTo(tester.getRect(find.text(L10n.navMe)).top - 26));
      expect(rect.width, greaterThanOrEqualTo(48));
      expect(rect.height, greaterThanOrEqualTo(48));
      expect(find.bySemanticsLabel(L10n.homeAskAi), findsOneWidget);
      handle.dispose();

      await tester.tap(find.byType(AskLaCaButton));
      await tester.pumpAndSettle();
      expect(tester.widget<AssistantScreen>(find.byType(AssistantScreen)).tripId, isNull);
    });

    testWidgets('ẩn khi bàn phím mở', (tester) async {
      await _pump(tester, keyboard: 300);
      expect(find.bySemanticsLabel(L10n.homeAskAi), findsNothing);
      expect(find.byType(AppMascot), findsNothing);
    });
  });

  // Journal 2026-12-30-la-ca-chuyen-dong.md, AC 1, 2, 6.
  group('La Cà nổi chuyển động', () {
    testWidgets('AC1: sống động và lặp mãi', (tester) async {
      await _pump(tester);
      expect(tester.widget<AppMascot>(find.byType(AppMascot)).motion, MascotMotion.lively);

      MotionClock.debugLoops = true;
      addTearDown(() => MotionClock.debugLoops = false);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AskLaCaButton())));
      await tester.pump(const Duration(seconds: 20));
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('AC2: chạm thì bật lên trước, rồi mới mở RD-28', (tester) async {
      await _pump(tester);
      await tester.tap(find.byType(AskLaCaButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AssistantScreen), findsNothing);
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpAndSettle();
      expect(find.byType(AssistantScreen), findsOneWidget);
    });

    testWidgets('AC2: chạm liên tiếp chỉ mở một màn', (tester) async {
      await _pump(tester);
      final button = tester.getCenter(find.byType(AskLaCaButton));
      await tester.tapAt(button);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(button);
      await tester.pumpAndSettle();
      expect(find.byType(AssistantScreen, skipOffstage: false), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.byType(AssistantScreen, skipOffstage: false), findsNothing);

      await tester.tap(find.byType(AskLaCaButton));
      await tester.pumpAndSettle();
      expect(find.byType(AssistantScreen), findsOneWidget);
    });

    testWidgets('AC2: rời màn trong lúc La Cà đang bật thì không mở RD-28 đè lên', (tester) async {
      await _pump(tester);
      await tester.tap(find.byType(AskLaCaButton));
      await tester.pump(const Duration(milliseconds: 50));
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('màn khác'))));
      await tester.pumpAndSettle();
      expect(find.text('màn khác'), findsOneWidget);
      expect(find.byType(AssistantScreen, skipOffstage: false), findsNothing);

      nav.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AskLaCaButton));
      await tester.pumpAndSettle();
      expect(find.byType(AssistantScreen), findsOneWidget);
    });

    testWidgets('chạm mép phải của bong bóng chat vẫn mở RD-28', (tester) async {
      await _pump(tester);
      final bubble = find.ancestor(of: find.byIcon(AppIcons.chatCircle), matching: find.byType(Container)).first;
      await tester.tapAt(tester.getRect(bubble).centerRight - const Offset(2, 0));
      await tester.pumpAndSettle();
      expect(find.byType(AssistantScreen), findsOneWidget);
    });

    testWidgets('AC6: giảm chuyển động thì chạm là mở ngay', (tester) async {
      await _pump(tester, still: true);
      await tester.tap(find.byType(AskLaCaButton));
      await tester.pump();
      expect(find.byType(AssistantScreen, skipOffstage: false), findsOneWidget);
    });
  });
}
