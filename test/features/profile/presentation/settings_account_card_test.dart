// TASK-027 · TC-01 → TC-04: khối tài khoản của Cài đặt (RD-39) lấy tên từ hồ sơ của Trang cá nhân (TASK-016).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';
import 'package:travel_connect/features/profile/presentation/settings_screen.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';

import '../../../support/profile_scope.dart' show legacyTripOverride;

const _binh = MyProfile(
  accountId: '01900000-0000-7000-8000-0000000a0002',
  displayName: 'Bình',
  username: 'binh_ng',
  followerCount: 3,
  followingCount: 5,
);

const _email = 'binh@example.com';

Future<void> _pump(WidgetTester tester, FakeProfileRepository repo, {Widget home = const SettingsScreen()}) async {
  tester.view.physicalSize = const Size(1200, 4000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  final store = LaunchStore(email: _email, verified: true);
  await tester.pumpWidget(ProviderScope(
    overrides: [profileRepositoryProvider.overrideWithValue(repo), legacyTripOverride],
    retry: (_, _) => null,
    child: AppScope(
      state: state,
      child: LaunchScope(
        store: store,
        onChanged: () {},
        child: MaterialApp(theme: AppTheme.light(), home: home),
      ),
    ),
  ));
}

Finder _inSettings(Finder matching) => find.descendant(of: find.byType(SettingsScreen), matching: matching);

void main() {
  testWidgets('TC-01 · khối tài khoản hiện tên trong hồ sơ, không còn tên mẫu', (tester) async {
    await _pump(tester, FakeProfileRepository(profile: _binh));
    await tester.pumpAndSettle();

    expect(_inSettings(find.text('Bình')), findsOneWidget);
    expect(find.text('Hoài An'), findsNothing);
    expect(_inSettings(find.text(_email)), findsOneWidget);
  });

  testWidgets('TC-02 · tên null: "Người dùng"', (tester) async {
    await _pump(tester, FakeProfileRepository(profile: const MyProfile(accountId: '01900000-0000-7000-8000-0000000a0003')));
    await tester.pumpAndSettle();

    expect(_inSettings(find.text(L10n.meUnnamed)), findsOneWidget);
    expect(find.text('Hoài An'), findsNothing);
  });

  testWidgets('TC-03 · đang tải rồi lỗi: ẩn tên, email và cách đăng nhập vẫn hiện', (tester) async {
    final repo = FakeProfileRepository(profile: _binh)
      ..fetchGate = Completer<void>()
      ..fetchFailure = const ServerFailure();
    await _pump(tester, repo);
    await tester.pump();

    expect(find.text('Bình'), findsNothing);
    expect(find.text('Hoài An'), findsNothing);
    expect(find.text(L10n.meUnnamed), findsNothing);
    expect(_inSettings(find.text(_email)), findsOneWidget);
    expect(_inSettings(find.text(L10n.settingsLoginEmail)), findsOneWidget);

    repo.fetchGate!.complete();
    await tester.pumpAndSettle();

    expect(find.text('Bình'), findsNothing);
    expect(find.text('Hoài An'), findsNothing);
    expect(find.text(L10n.meUnnamed), findsNothing);
    expect(_inSettings(find.text(_email)), findsOneWidget);
    expect(_inSettings(find.text(L10n.settingsLoginEmail)), findsOneWidget);
    expect(_inSettings(find.text(L10n.settingsTitle)), findsOneWidget);
  });

  testWidgets('TC-04 · lưu tên mới ở Trang cá nhân rồi mở Cài đặt: khối tài khoản hiện tên mới, không đọc lại', (tester) async {
    final repo = FakeProfileRepository(profile: _binh);
    await _pump(tester, repo, home: const MeScreen());
    await tester.pumpAndSettle();

    await tester.tap(find.text(L10n.meEdit));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    await tester.enterText(find.descendant(of: sheet, matching: find.byType(TextField)).first, 'Bình mới');
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: sheet, matching: find.widgetWithText(AppButton, L10n.save)));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(_inSettings(find.text('Bình mới')), findsOneWidget);
    expect(repo.fetchCount, 1);
  });
}
