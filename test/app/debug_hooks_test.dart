// Màn log lắc máy: app chỉ biết [DebugHooks]; log bị xoá cùng dữ liệu của tài khoản.
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/profile_scope.dart' show legacyTripOverride;
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/di/debug_hooks.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/data/fake_travel_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/state/travel_profile_controller.dart';

import '../support/auth_mocks.dart';

class _Hooks implements DebugHooks {
  int resets = 0;
  int rootChanges = 0;
  GlobalKey<NavigatorState>? key;

  @override
  void install() {}

  @override
  List<Interceptor> get dioInterceptors => const [];

  @override
  final List<NavigatorObserver> navigatorObservers = [NavigatorObserver()];

  @override
  Widget wrap(Widget child, {required GlobalKey<NavigatorState> navigatorKey}) {
    key = navigatorKey;
    return KeyedSubtree(key: const Key('debug-wrap'), child: child);
  }

  @override
  void onRootScreenChanged() => rootChanges++;

  @override
  void onSessionReset() => resets++;
}

void main() {
  late MockAuthRepository repo;
  late _Hooks hooks;

  setUp(() {
    repo = MockAuthRepository();
    hooks = _Hooks();
    when(() => repo.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
    when(() => repo.fetchAccount()).thenAnswer((_) async => const Err(OfflineFailure()));
    when(() => repo.fetchAccount(forceRefresh: true)).thenAnswer((_) async => const Err(OfflineFailure()));
    when(() => repo.closeLocalSession()).thenAnswer((_) async => const Ok(null));
  });

  Future<void> open(WidgetTester tester, {DebugHooks? debugHooks}) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        legacyTripOverride,
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        travelProfileRepositoryProvider.overrideWithValue(FakeTravelProfileRepository()),
      ],
      retry: (_, _) => null,
      child: TravelConnectApp(
        authRepository: repo,
        debugHooks: debugHooks,
        launch: LaunchStore(onboarded: true, signedIn: true, email: 'a@example.com'),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('có công cụ thì bọc app và đưa đúng navigator gốc', (tester) async {
    await open(tester, debugHooks: hooks);
    expect(find.byKey(const Key('debug-wrap')), findsOneWidget);
    expect(hooks.navigatorObservers.single.navigator, hooks.key!.currentState);
    expect(hooks.key!.currentState, tester.state<NavigatorState>(find.byType(Navigator).first));
  });

  testWidgets('bản prod (null) thì không bọc gì', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('debug-wrap')), findsNothing);
  });

  testWidgets('đăng xuất thì xoá log', (tester) async {
    when(() => repo.signOut()).thenAnswer((_) async => Ok(DateTime.utc(2026, 12, 26)));
    await open(tester, debugHooks: hooks);
    await tester.tap(find.text(L10n.navMe));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    final row = find.text(L10n.settingsSignOut);
    await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    final before = hooks.rootChanges;
    await tester.tap(find.widgetWithText(AppButton, L10n.settingsSignOut).last);
    await tester.pumpAndSettle();
    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    expect(hooks.resets, 1);
    expect(hooks.rootChanges, before + 1, reason: 'Trang chủ sang đăng nhập là hai màn');
  });

  testWidgets('phiên hết hạn thì giữ log để còn xem được lỗi 401', (tester) async {
    when(() => repo.fetchAccount()).thenAnswer((_) async => const Err(UnauthenticatedFailure(code: 'AUTH_SESSION_REVOKED')));
    when(() => repo.fetchAccount(forceRefresh: true))
        .thenAnswer((_) async => const Err(UnauthenticatedFailure(code: 'AUTH_SESSION_REVOKED')));
    await open(tester, debugHooks: hooks);
    expect(find.text(L10n.authSessionExpired), findsOneWidget);
    expect(hooks.resets, 0);
  });
}
