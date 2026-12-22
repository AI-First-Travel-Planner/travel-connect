import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_persistence.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';

import 'support/auth_mocks.dart';
import 'support/profile_scope.dart';

late MockAuthRepository _repo;

Widget _app({LaunchStore? launch, LaunchPersistence? persistence}) =>
    withFakeProfile(TravelConnectApp(authRepository: _repo, launch: launch, persistence: persistence));

void main() {
  setUp(() {
    _repo = MockAuthRepository();
    when(() => _repo.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
    when(() => _repo.signInWithEmail(email: 'hoaian@example.com', password: 'dulich2026'))
        .thenAnswer((_) async => Ok(SignedInAccount(testAccount())));
    when(() => _repo.signInWithGoogle()).thenAnswer((_) async => Ok(SignedInAccount(testAccount())));
    when(() => _repo.registerWithEmail(
          displayName: any(named: 'displayName'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          termsVersion: any(named: 'termsVersion'),
        )).thenAnswer((_) async => Ok(testAccount()));
    when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(testAccount()));
  });

  testWidgets('mở app lần đầu: RD-70 rồi tới màn chào RD-71', (tester) async {
    await tester.pumpWidget(_app(launch: LaunchStore()));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(L10n.introSkip), findsOneWidget);

    await tester.tap(find.text(L10n.introSkip));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
  });

  testWidgets('đã xem onboarding, chưa đăng nhập: mở thẳng màn chào', (tester) async {
    await tester.pumpWidget(_app(launch: LaunchStore(onboarded: true)));
    await tester.pump();
    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    expect(find.text(L10n.introSkip), findsNothing);
  });

  testWidgets('đã đăng nhập: mở thẳng Trang chủ', (tester) async {
    await tester.pumpWidget(_app(launch: LaunchStore(onboarded: true, signedIn: true)));
    await tester.pump();
    expect(find.text(L10n.homeQuestion), findsOneWidget);
  });

  testWidgets('đăng nhập hợp lệ chuyển về Trang chủ', (tester) async {
    final launch = LaunchStore(onboarded: true);
    await tester.pumpWidget(_app(launch: launch));

    await tester.tap(find.text(L10n.authLogin));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'hoaian@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
    await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
    await tester.pumpAndSettle();

    expect(find.text(L10n.homeQuestion), findsOneWidget);
    expect(launch.signedIn, isTrue);
  });

  testWidgets('chọn tài khoản Google ở màn chào vào Trang chủ', (tester) async {
    final launch = LaunchStore(onboarded: true);
    await tester.pumpWidget(_app(launch: launch));

    await tester.tap(find.text(L10n.authContinueGoogle));
    await tester.pumpAndSettle();
    expect(find.text(L10n.homeQuestion), findsOneWidget);
    expect(launch.signedIn, isTrue);
  });

  testWidgets('phiên hết hạn mở đăng nhập kèm lời nhắc, đăng nhập lại thì vào Trang chủ', (tester) async {
    final launch = LaunchStore(onboarded: true, signedIn: true, expired: true);
    await tester.pumpWidget(_app(launch: launch));
    await tester.pumpAndSettle();

    expect(find.text(L10n.authSessionExpired), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'hoaian@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
    await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
    await tester.pumpAndSettle();

    expect(find.text(L10n.homeQuestion), findsOneWidget);
    expect(launch.expired, isFalse);
  });

  testWidgets('đăng ký hợp lệ không vào Trang chủ, chỉ báo xác minh email', (tester) async {
    final launch = LaunchStore(onboarded: true);
    await tester.pumpWidget(_app(launch: launch));

    await tester.tap(find.text(L10n.authSignupEmail));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authSignupSub), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Hoài An');
    await tester.enterText(find.byType(TextField).at(1), 'hoaian@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'dulich2026');
    await tester.ensureVisible(find.byKey(const Key('consent')));
    await tester.tap(find.byKey(const Key('consent')));
    await tester.ensureVisible(find.text(L10n.authCreateAccount));
    await tester.tap(find.text(L10n.authCreateAccount));
    await tester.pump();
    await tester.pump();

    await tester.pumpAndSettle();
    expect(find.text(L10n.authCheckInbox), findsOneWidget);
    expect(find.text(L10n.homeQuestion), findsNothing);
    expect(launch.signedIn, isFalse);
  });

  testWidgets('quay lại từ đăng ký về màn chào', (tester) async {
    await tester.pumpWidget(_app(launch: LaunchStore(onboarded: true)));
    await tester.tap(find.text(L10n.authSignupEmail));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authSignupSub), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
  });

  testWidgets('trạng thái onboarding được giữ sau khi khởi động lại', (tester) async {
    final persistence = await LaunchPersistence.memory();
    await tester.pumpWidget(_app(persistence: persistence));
    await tester.pumpAndSettle();

    expect(find.text(L10n.introSkip), findsOneWidget);
    await tester.tap(find.text(L10n.introSkip));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_app(persistence: persistence));
    await tester.pumpAndSettle();

    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    expect(find.text(L10n.introSkip), findsNothing);
  });

  group('ghi tài khoản vào phiên từ backend', () {
    testWidgets('đăng nhập Google: google và verified lấy từ fetchAccount', (tester) async {
      when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(testAccount(
            email: 'an.nguyen@example.com',
            methods: const [SignInMethod.google],
            verification: EmailVerificationStatus.notRequired,
          )));
      final launch = LaunchStore(onboarded: true);
      await tester.pumpWidget(_app(launch: launch));

      await tester.tap(find.text(L10n.authContinueGoogle));
      await tester.pumpAndSettle();

      verify(() => _repo.fetchAccount()).called(1);
      expect(launch.email, 'an.nguyen@example.com');
      expect(launch.google, isTrue);
      expect(launch.verified, isTrue);
    });

    testWidgets('đăng nhập email chưa xác minh: google và verified đều false', (tester) async {
      final launch = LaunchStore(onboarded: true, google: true, verified: true);
      await tester.pumpWidget(_app(launch: launch));

      await tester.tap(find.text(L10n.authLogin));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'hoaian@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
      await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
      await tester.pumpAndSettle();

      expect(launch.email, 'hoaian@example.com');
      expect(launch.google, isFalse);
      expect(launch.verified, isFalse);
    });

    testWidgets('fetchAccount lỗi thì giữ email vừa đăng nhập, không đoán google/verified', (tester) async {
      when(() => _repo.fetchAccount()).thenAnswer((_) async => const Err(NetworkFailure()));
      final launch = LaunchStore(onboarded: true);
      await tester.pumpWidget(_app(launch: launch));

      await tester.tap(find.text(L10n.authLogin));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'hoaian@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
      await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
      await tester.pumpAndSettle();

      expect(launch.signedIn, isTrue);
      expect(launch.email, 'hoaian@example.com');
      expect(launch.google, isFalse);
      expect(launch.verified, isFalse);
    });
  });

  Future<void> openRecovery(WidgetTester tester, LaunchStore launch) async {
    await tester.pumpWidget(_app(launch: launch));
    await tester.tap(find.text(L10n.authLogin));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, ' hoaian@example.com ');
    await tester.ensureVisible(find.text(L10n.authForgot));
    await tester.tap(find.text(L10n.authForgot));
    await tester.pumpAndSettle();
  }

  testWidgets('Quên mật khẩu giữ email đã nhập ở màn đăng nhập', (tester) async {
    await openRecovery(tester, LaunchStore(onboarded: true));
    expect(tester.widget<TextField>(find.byType(TextField)).controller?.text, 'hoaian@example.com');
  });

  Future<LaunchStore> register(WidgetTester tester) async {
    final launch = LaunchStore(onboarded: true, google: true, verified: true);
    await tester.pumpWidget(_app(launch: launch));
    await tester.tap(find.text(L10n.authSignupEmail));
    await tester.pumpAndSettle();
    const fields = ['Hoài An', 'hoaian@example.com', 'dulich2026'];
    for (var i = 0; i < fields.length; i++) {
      await tester.enterText(find.byType(TextField).at(i), fields[i]);
    }
    for (final action in [find.byKey(const Key('consent')), find.text(L10n.authCreateAccount)]) {
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pumpAndSettle();
    }
    expect(find.text(L10n.authCheckInbox), findsOneWidget);
    expect(launch.signedIn, isFalse);

    return launch;
  }

  for (final duplicate in [false, true]) {
    group(duplicate ? 'RD-72 email đã đăng ký' : 'RD-72 email mới', () {
      setUp(() {
        if (duplicate) {
          when(() => _repo.registerWithEmail(
                displayName: any(named: 'displayName'),
                email: any(named: 'email'),
                password: any(named: 'password'),
                termsVersion: any(named: 'termsVersion'),
              )).thenAnswer((_) async => const Err(ApiFailure(
                code: 'AUTH_IDENTITY_EMAIL_IN_USE',
                messageVi: 'Email này đã có tài khoản.',
              )));
        }
      });

      // Email trùng: trước RD-72 app thử đăng nhập bằng mật khẩu vừa nhập để tạo nốt tài khoản app
      // nếu thiếu (BUG-011), nên có thêm một lần signInWithEmail.
      final probes = duplicate ? 1 : 0;

      testWidgets('gửi lại hiện hướng dẫn chung, quay lại về đăng nhập', (tester) async {
        final launch = await register(tester);
        expect(find.text('Email này đã có tài khoản.'), findsNothing);
        final resend = find.byKey(const Key('resend-verification'));
        await tester.ensureVisible(resend);
        await tester.tap(resend);
        await tester.pumpAndSettle();
        expect(find.text(L10n.authInboxHelp), findsOneWidget);
        verifyNever(() => _repo.resendVerificationEmail());
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text(L10n.authForgot), findsOneWidget);
        expect(tester.widget<TextField>(find.byType(TextField).last).controller?.text, isEmpty);
        if (duplicate) {
          verify(() => _repo.signInWithEmail(email: any(named: 'email'), password: any(named: 'password'))).called(probes);
        } else {
          verifyNever(() => _repo.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')));
        }
        expect(launch.signedIn, isFalse);
      });

      for (final valid in [false, true]) {
        testWidgets(valid ? 'Tiếp tục đăng nhập thành công' : 'Tiếp tục sai mật khẩu giữ màn đăng nhập', (tester) async {
          if (!valid) {
            when(() => _repo.signInWithEmail(email: 'hoaian@example.com', password: 'dulich2026'))
                .thenAnswer((_) async => const Err(ApiFailure(code: 'AUTH_IDENTITY_INVALID_CREDENTIAL', messageVi: 'Sai.')));
          }
          final launch = await register(tester);
          await tester.ensureVisible(find.text(L10n.authContinue));
          await tester.tap(find.text(L10n.authContinue));
          await tester.pumpAndSettle();
          verify(() => _repo.signInWithEmail(email: 'hoaian@example.com', password: 'dulich2026')).called(1 + probes);
          expect(launch.signedIn, valid);
          if (valid) {
            expect(find.text(L10n.homeQuestion), findsOneWidget);
            expect(launch.email, 'hoaian@example.com');
            expect(launch.google, isFalse);
            expect(launch.verified, isFalse);
          } else {
            expect(find.text(L10n.authWrongCredentials), findsOneWidget);
            expect(find.text(L10n.authForgot), findsOneWidget);
            expect(tester.widget<TextField>(find.byType(TextField).first).controller?.text, 'hoaian@example.com');
          }
        });
      }
    });
  }
}
