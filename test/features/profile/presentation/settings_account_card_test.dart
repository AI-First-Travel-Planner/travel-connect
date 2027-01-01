// TASK-027 · TC-01 → TC-04: khối tài khoản của Cài đặt (RD-39) lấy tên từ hồ sơ của Trang cá nhân (TASK-016).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/account_scope.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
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

Future<void> _pump(
  WidgetTester tester,
  FakeProfileRepository repo, {
  Widget home = const SettingsScreen(),
  LaunchStore? store,
  Widget Function(Widget child)? wrap,
}) async {
  tester.view.physicalSize = const Size(1200, 4000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [profileRepositoryProvider.overrideWithValue(repo), legacyTripOverride],
    retry: (_, _) => null,
    child: AppScope(
      state: state,
      child: LaunchScope(
        store: store ?? LaunchStore(email: _email, verified: true),
        onChanged: () {},
        child: MaterialApp(theme: AppTheme.light(), home: wrap?.call(home) ?? home),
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

    await tester.tap(find.byKey(const Key('me-edit')));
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

  group('TASK-174 · tài khoản số điện thoại', () {
    const phone = '+84901234567';
    AuthAccount account({String? email, String? phoneNumber, required List<SignInMethod> methods}) => AuthAccount(
          id: 'acc-1',
          displayName: 'Bình',
          email: email,
          phoneNumber: phoneNumber,
          signInMethods: methods,
          emailVerification: phoneNumber == null ? EmailVerificationStatus.verified : EmailVerificationStatus.notRequired,
          consent: AuthConsent(termsVersion: '2026-12', acceptedAt: DateTime.utc(2026, 12, 20)),
          createdAt: DateTime.utc(2026, 12, 20),
        );

    Future<void> open(WidgetTester tester, {AuthAccount? account, String? phoneNumber, required LaunchStore store}) async {
      await _pump(
        tester,
        FakeProfileRepository(profile: _binh),
        store: store,
        wrap: (child) => AccountScope(
          account: account,
          phoneNumber: phoneNumber,
          busy: false,
          resend: (_) {},
          child: child,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('TC-T174-9 · số dạng che, cách đăng nhập, không có nhãn Đã xác minh', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(
        tester,
        account: account(phoneNumber: phone, methods: const [SignInMethod.phonePassword]),
        phoneNumber: phone,
        store: LaunchStore(verified: true),
      );
      expect(find.text('090•••4567'), findsOneWidget);
      expect(find.text('Đăng nhập bằng số điện thoại'), findsOneWidget);
      expect(find.text(L10n.settingsVerified), findsNothing);
      expect(find.text(L10n.settingsLoginEmail), findsNothing);
      expect(find.bySemanticsLabel(RegExp('Số điện thoại, bốn số cuối 4567')), findsOneWidget);
      semantics.dispose();
    });

    for (final (label, method, login) in [
      ('email', SignInMethod.emailPassword, L10n.settingsLoginEmail),
      ('Google', SignInMethod.google, L10n.settingsLoginGoogle),
    ]) {
      testWidgets('TC-T174-9 · tài khoản $label như trước', (tester) async {
        await open(
          tester,
          account: account(email: _email, methods: [method]),
          store: LaunchStore(email: _email, verified: true),
        );
        expect(find.text(_email), findsOneWidget);
        expect(find.text(login), findsOneWidget);
        expect(find.text(L10n.settingsVerified), findsOneWidget);
      });
    }

    testWidgets('TC-T174-14 · vừa đăng nhập, chưa đọc được tài khoản: số trong bộ nhớ', (tester) async {
      await open(tester, phoneNumber: phone, store: LaunchStore());
      expect(find.text('090•••4567'), findsOneWidget);
      expect(find.text('Đăng nhập bằng số điện thoại'), findsOneWidget);
    });

    testWidgets('TC-T174-14 · mở lại app, chưa đọc được: chưa xác định, ẩn cách đăng nhập và nhãn', (tester) async {
      await open(tester, store: LaunchStore(verified: true));
      expect(find.text('chưa xác định'), findsOneWidget);
      for (final text in [L10n.settingsLoginEmail, L10n.settingsLoginGoogle, 'Đăng nhập bằng số điện thoại', L10n.settingsVerified]) {
        expect(find.text(text), findsNothing);
      }
    });
  });

  group('TASK-175 · hàng "Email liên hệ"', () {
    AuthAccount account({String? contact, bool verified = false, SignInMethod method = SignInMethod.phonePassword}) {
      final phone = method == SignInMethod.phonePassword;
      return AuthAccount(
        id: 'acc-1',
        displayName: 'Bình',
        email: phone ? null : _email,
        phoneNumber: phone ? '+84901234567' : null,
        signInMethods: [method],
        emailVerification: phone ? EmailVerificationStatus.notRequired : EmailVerificationStatus.verified,
        consent: AuthConsent(termsVersion: '2026-12', acceptedAt: DateTime.utc(2026, 12, 20)),
        contactEmail: contact,
        contactEmailVerification: contact == null
            ? null
            : verified
                ? EmailVerificationStatus.verified
                : EmailVerificationStatus.unverified,
        createdAt: DateTime.utc(2026, 12, 20),
      );
    }

    Future<void> open(WidgetTester tester, AuthAccount? account) async {
      await _pump(
        tester,
        FakeProfileRepository(profile: _binh),
        store: LaunchStore(),
        wrap: (child) => AccountScope(
          account: account,
          phoneNumber: account?.phoneNumber,
          busy: false,
          resend: (_) {},
          contactEmail: _ContactEmail(account),
          child: child,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('TC-T175-5 · chưa có email', (tester) async {
      await open(tester, account());
      expect(find.text('Email liên hệ'), findsOneWidget);
      expect(find.text('Chưa có'), findsOneWidget);
    });

    for (final (verified, label) in [(false, 'Chưa xác minh'), (true, 'Đã xác minh')]) {
      testWidgets('TC-T175-5, 28 · có email, $label', (tester) async {
        final semantics = tester.ensureSemantics();
        await open(tester, account(contact: 'an@example.com', verified: verified));
        expect(find.text('an@example.com'), findsOneWidget);
        expect(find.text(label), findsOneWidget);
        expect(find.bySemanticsLabel('Email liên hệ, an@example.com, $label'), findsOneWidget);
        semantics.dispose();
      });
    }

    for (final (name, value) in [
      ('email', account(method: SignInMethod.emailPassword)),
      ('Google', account(method: SignInMethod.google)),
      ('chưa đọc được', null),
    ]) {
      testWidgets('TC-T175-5 · tài khoản $name: không có hàng', (tester) async {
        await open(tester, value);
        expect(find.text('Email liên hệ'), findsNothing);
      });
    }

    testWidgets('TC-T175-33 · 360, cỡ chữ 130%: một dòng khi chưa có; hai dòng, cắt email, đủ nhãn khi đã có', (tester) async {
      final long = '${'a' * 242}@example.com';
      Future<void> narrow(AuthAccount value) async {
        await open(tester, value);
        tester.view.physicalSize = const Size(360, 2000);
        tester.view.devicePixelRatio = 1;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await narrow(account());
      final title = tester.getRect(find.text('Email liên hệ'));
      final none = tester.getRect(find.text('Chưa có'));
      expect(none.left, greaterThan(title.right));
      expect((none.center.dy - title.center.dy).abs(), lessThan(4));
      final above = tester.getRect(find.text(L10n.settingsTravelProfile));
      final below = tester.getRect(find.text(L10n.settingsNotifications));
      expect(title.top, greaterThan(above.bottom));
      expect(title.bottom, lessThan(below.top));

      await narrow(account(contact: long));
      final email = tester.getRect(find.text(long));
      final status = tester.getRect(find.text('Chưa xác minh'));
      expect(email.top, greaterThanOrEqualTo(tester.getRect(find.text('Email liên hệ')).bottom));
      expect(tester.widget<Text>(find.text(long)).overflow, TextOverflow.ellipsis);
      expect(email.height, lessThan(40), reason: 'một dòng');
      expect(status.left, greaterThanOrEqualTo(email.right));
      expect(status.right, lessThan(360));
    });
  });
}

/// Phần Cài đặt đọc của email liên hệ, lấy thẳng từ tài khoản.
class _ContactEmail extends ChangeNotifier implements ContactEmailActions {
  _ContactEmail(this._account);

  final AuthAccount? _account;

  @override
  bool get applicable => _account?.isPhone ?? false;
  @override
  String? get email => _account?.contactEmail;
  @override
  bool get verified => _account?.contactEmailVerification == EmailVerificationStatus.verified;
  @override
  bool get verificationNotSent => false;
  @override
  bool get needsSession => false;
  @override
  int get renewals => 0;
  @override
  bool? get lastVerificationSent => null;
  @override
  Future<ContactEmailOutcome> save(String email) async => const ContactEmailEnded();
  @override
  Future<ContactEmailOutcome> remove() async => const ContactEmailEnded();
  @override
  Future<ContactEmailOutcome> resendVerification() async => const ContactEmailEnded();
  @override
  void formClosed() {}
  @override
  void settingsOpened() {}
}
