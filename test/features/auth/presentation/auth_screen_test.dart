import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/domain/auth_repository.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';

class _MockRepository extends Mock implements AuthRepository {}

AuthAccount _account({String email = 'hoaian@example.com'}) => AuthAccount(
      id: 'acc-1',
      displayName: 'Hoài An',
      email: email,
      signInMethods: const [SignInMethod.emailPassword],
      emailVerification: EmailVerificationStatus.unverified,
      consent: AuthConsent(termsVersion: '2026-12', acceptedAt: DateTime.utc(2026, 12, 20)),
      createdAt: DateTime.utc(2026, 12, 20),
    );

const _legal = LegalInfo(termsVersion: '2026-12', termsUrl: 'https://x/terms', privacyPolicyUrl: 'https://x/privacy');

void main() {
  late _MockRepository repository;
  String? accountEmail;
  var loggedIn = 0;
  var googleDone = 0;
  String? verifyEmail;

  setUp(() {
    repository = _MockRepository();
    accountEmail = null;
    loggedIn = 0;
    googleDone = 0;
    verifyEmail = null;
    when(() => repository.fetchLegal()).thenAnswer((_) async => const Ok(_legal));
  });

  Widget host(AuthPage initial) => MaterialApp(
        theme: AppTheme.light(),
        home: AuthScreen(
          initialPage: initial,
          repository: repository,
          onAccount: (email) => accountEmail = email,
          onLogin: () => loggedIn++,
          onGoogle: () => googleDone++,
          onVerifyEmail: (email) async {
            verifyEmail = email;
            return false;
          },
        ),
      );

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fillLogin(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).at(0), 'hoaian@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
    await tester.pump();
  }

  Future<void> fillSignup(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).at(0), 'Hoài An');
    await tester.enterText(find.byType(TextField).at(1), 'hoaian@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'dulich2026');
    await tester.ensureVisible(find.byKey(const Key('consent')));
    await tester.tap(find.byKey(const Key('consent')));
    await tester.pump();
  }

  group('đăng nhập email', () {
    testWidgets('thành công thì ghi email tài khoản và vào app', (tester) async {
      when(() => repository.signInWithEmail(email: 'hoaian@example.com', password: 'dulich2026'))
          .thenAnswer((_) async => Ok(SignedInAccount(_account())));
      await tester.pumpWidget(host(AuthPage.login));

      await fillLogin(tester);
      await tapVisible(tester, find.text(L10n.authLogin).last);

      expect(accountEmail, 'hoaian@example.com');
      expect(loggedIn, 1);
    });

    testWidgets('sai thông tin thì hiện câu sai email hoặc mật khẩu, không vào app', (tester) async {
      when(() => repository.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => const Err(ApiFailure(
                code: 'AUTH_IDENTITY_INVALID_CREDENTIAL',
                messageVi: 'Email hoặc mật khẩu chưa đúng.',
              )));
      await tester.pumpWidget(host(AuthPage.login));

      await fillLogin(tester);
      await tapVisible(tester, find.text(L10n.authLogin).last);

      expect(find.text(L10n.authWrongCredentials), findsOneWidget);
      expect(loggedIn, 0);
    });

    testWidgets('lỗi khác hiện đúng câu từ lỗi, không vào app', (tester) async {
      when(() => repository.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => const Err(ApiFailure(
                code: 'AUTH_IDENTITY_TOO_MANY_REQUESTS',
                messageVi: 'Bạn thử quá nhiều lần.',
              )));
      await tester.pumpWidget(host(AuthPage.login));

      await fillLogin(tester);
      await tapVisible(tester, find.text(L10n.authLogin).last);

      expect(find.text('Bạn thử quá nhiều lần.'), findsOneWidget);
      expect(loggedIn, 0);
    });
  });

  group('BUG-011: đăng nhập email gặp tài khoản chưa đăng ký ở backend', () {
    setUp(() {
      when(() => repository.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => const Ok(NeedsConsent(email: 'hoaian@example.com')));
    });

    testWidgets('mở trang Hoàn tất đăng ký, không hiện lỗi chung và không nhắc Google', (tester) async {
      await tester.pumpWidget(host(AuthPage.login));

      await fillLogin(tester);
      await tapVisible(tester, find.text(L10n.authLogin).last);

      expect(find.text(L10n.authLiveError), findsNothing);
      expect(find.byKey(const Key('email-consent')), findsOneWidget);
      expect(find.text(L10n.authGoogleConsentTitle), findsOneWidget);
      expect(find.textContaining('Google'), findsNothing);
      expect(loggedIn, 0);
    });

    testWidgets('nhập tên, tích đồng ý rồi gọi POST /account/me kèm tên và vào app', (tester) async {
      when(() => repository.completeGoogleSignUp(
            termsVersion: any(named: 'termsVersion'),
            displayName: any(named: 'displayName'),
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async => Ok(_account()));
      await tester.pumpWidget(host(AuthPage.login));

      await fillLogin(tester);
      await tapVisible(tester, find.text(L10n.authLogin).last);
      await tester.enterText(find.byType(TextField).first, 'Hoài An');
      await tester.ensureVisible(find.byKey(const Key('email-consent')));
      await tester.tap(find.byKey(const Key('email-consent')));
      await tester.pump();
      await tapVisible(tester, find.text(L10n.authCreateAccount).last);

      verify(() => repository.completeGoogleSignUp(termsVersion: '2026-12', displayName: 'Hoài An', idempotencyKey: any(named: 'idempotencyKey'))).called(1);
      expect(accountEmail, 'hoaian@example.com');
      expect(loggedIn, 1);
    });

    testWidgets('chưa tích đồng ý thì không gọi backend', (tester) async {
      await tester.pumpWidget(host(AuthPage.login));

      await fillLogin(tester);
      await tapVisible(tester, find.text(L10n.authLogin).last);
      await tester.enterText(find.byType(TextField).first, 'Hoài An');
      await tapVisible(tester, find.text(L10n.authCreateAccount).last);

      expect(find.text(L10n.authConsentError), findsOneWidget);
      verifyNever(() => repository.completeGoogleSignUp(
            termsVersion: any(named: 'termsVersion'),
            displayName: any(named: 'displayName'),
            idempotencyKey: any(named: 'idempotencyKey'),
          ));
    });
  });

  group('đăng ký email', () {
    testWidgets('gọi registerWithEmail kèm tên, email và phiên bản điều khoản rồi sang bước xác minh', (tester) async {
      when(() => repository.registerWithEmail(
            displayName: any(named: 'displayName'),
            email: any(named: 'email'),
            password: any(named: 'password'),
            termsVersion: any(named: 'termsVersion'),
          )).thenAnswer((_) async => Ok(_account()));
      await tester.pumpWidget(host(AuthPage.signup));

      await fillSignup(tester);
      await tapVisible(tester, find.text(L10n.authCreateAccount).last);

      verify(() => repository.registerWithEmail(
            displayName: 'Hoài An',
            email: 'hoaian@example.com',
            password: 'dulich2026',
            termsVersion: '2026-12',
          )).called(1);
      expect(verifyEmail, 'hoaian@example.com');
    });

    testWidgets('email đã có tài khoản vẫn sang bước kiểm tra hộp thư', (tester) async {
      when(() => repository.registerWithEmail(
            displayName: any(named: 'displayName'),
            email: any(named: 'email'),
            password: any(named: 'password'),
            termsVersion: any(named: 'termsVersion'),
          )).thenAnswer((_) async => const Err(ApiFailure(
            code: 'AUTH_IDENTITY_EMAIL_IN_USE',
            messageVi: 'Email này đã có tài khoản.',
          )));
      // Mật khẩu vừa nhập không khớp tài khoản đang có: không lộ gì thêm, vẫn sang RD-72.
      when(() => repository.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => const Err(ApiFailure(code: 'AUTH_IDENTITY_INVALID_CREDENTIAL')));
      await tester.pumpWidget(host(AuthPage.signup));

      await fillSignup(tester);
      await tapVisible(tester, find.text(L10n.authCreateAccount).last);

      expect(find.text('Email này đã có tài khoản.'), findsNothing);
      expect(verifyEmail, 'hoaian@example.com');
    });

    testWidgets('BUG-011: email đã có danh tính nhưng chưa có tài khoản app thì tạo luôn POST /account/me trước RD-72', (tester) async {
      final order = <String>[];
      when(() => repository.registerWithEmail(
            displayName: any(named: 'displayName'),
            email: any(named: 'email'),
            password: any(named: 'password'),
            termsVersion: any(named: 'termsVersion'),
          )).thenAnswer((_) async => const Err(ApiFailure(code: 'AUTH_IDENTITY_EMAIL_IN_USE')));
      when(() => repository.signInWithEmail(email: 'hoaian@example.com', password: 'dulich2026'))
          .thenAnswer((_) async => const Ok(NeedsConsent(email: 'hoaian@example.com')));
      when(() => repository.completeGoogleSignUp(
            termsVersion: any(named: 'termsVersion'),
            displayName: any(named: 'displayName'),
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async {
        order.add('tao-tai-khoan');
        return Ok(_account());
      });
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: AuthScreen(
          initialPage: AuthPage.signup,
          repository: repository,
          onVerifyEmail: (email) async {
            order.add('rd-72');
            return false;
          },
        ),
      ));

      await fillSignup(tester);
      await tapVisible(tester, find.text(L10n.authCreateAccount).last);

      verify(() => repository.completeGoogleSignUp(termsVersion: '2026-12', displayName: 'Hoài An', idempotencyKey: any(named: 'idempotencyKey'))).called(1);
      expect(order, ['tao-tai-khoan', 'rd-72']);
      expect(find.text(L10n.authLiveError), findsNothing);
    });

    testWidgets('BUG-014: sang RD-72 thì ô đang nhập đã bỏ focus, bàn phím không mang sang', (tester) async {
      when(() => repository.registerWithEmail(
            displayName: any(named: 'displayName'),
            email: any(named: 'email'),
            password: any(named: 'password'),
            termsVersion: any(named: 'termsVersion'),
          )).thenAnswer((_) async => Ok(_account()));
      bool? typingAtVerify;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: AuthScreen(
          initialPage: AuthPage.signup,
          repository: repository,
          onVerifyEmail: (email) async {
            typingAtVerify = FocusManager.instance.primaryFocus?.context?.widget is EditableText;
            return false;
          },
        ),
      ));

      await fillSignup(tester);
      await tester.showKeyboard(find.byType(TextField).at(2));
      await tapVisible(tester, find.text(L10n.authCreateAccount).last);

      expect(typingAtVerify, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('form chưa hợp lệ thì không gọi backend', (tester) async {
      await tester.pumpWidget(host(AuthPage.signup));

      await tapVisible(tester, find.text(L10n.authCreateAccount).last);

      verifyNever(() => repository.fetchLegal());
    });
  });

  group('Google', () {
    testWidgets('tài khoản đã có thì vào app, không mở bảng chọn giả', (tester) async {
      when(() => repository.signInWithGoogle()).thenAnswer((_) async => Ok(SignedInAccount(_account())));
      await tester.pumpWidget(host(AuthPage.welcome));

      await tester.tap(find.text(L10n.authContinueGoogle));
      await tester.pumpAndSettle();

      expect(find.text(L10n.authGooglePickTitle), findsNothing);
      expect(accountEmail, 'hoaian@example.com');
      expect(googleDone, 1);
    });

    testWidgets('người dùng huỷ chọn tài khoản thì ở lại màn chào', (tester) async {
      when(() => repository.signInWithGoogle()).thenAnswer((_) async => const Ok(SignInCancelled()));
      await tester.pumpWidget(host(AuthPage.welcome));

      await tester.tap(find.text(L10n.authContinueGoogle));
      await tester.pumpAndSettle();

      expect(googleDone, 0);
      expect(find.text(L10n.authContinueGoogle), findsOneWidget);
    });

    testWidgets('lần đầu thì hỏi đồng ý 18+ rồi gọi completeGoogleSignUp', (tester) async {
      when(() => repository.signInWithGoogle())
          .thenAnswer((_) async => const Ok(NeedsConsent(email: 'moi@example.com', displayName: 'Mới')));
      when(() => repository.completeGoogleSignUp(
            termsVersion: any(named: 'termsVersion'),
            displayName: any(named: 'displayName'),
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async => Ok(_account(email: 'moi@example.com')));
      await tester.pumpWidget(host(AuthPage.welcome));

      await tester.tap(find.text(L10n.authContinueGoogle));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('google-consent')), findsOneWidget);

      await tester.tap(find.byKey(const Key('google-consent')));
      await tester.pump();
      await tapVisible(tester, find.text(L10n.authCreateAccount).last);

      verify(() => repository.completeGoogleSignUp(termsVersion: '2026-12', displayName: 'Mới', idempotencyKey: any(named: 'idempotencyKey'))).called(1);
      expect(accountEmail, 'moi@example.com');
      expect(googleDone, 1);
    });

    testWidgets('lỗi đăng nhập Google thì ở lại màn chào', (tester) async {
      when(() => repository.signInWithGoogle()).thenAnswer((_) async => const Err(ApiFailure(
            code: 'AUTH_IDENTITY_GOOGLE_FAILED',
            messageVi: 'Không đăng nhập được bằng Google. Vui lòng thử lại.',
          )));
      await tester.pumpWidget(host(AuthPage.welcome));

      await tester.tap(find.text(L10n.authContinueGoogle));
      await tester.pumpAndSettle();

      expect(googleDone, 0);
      expect(find.text('Không đăng nhập được bằng Google. Vui lòng thử lại.'), findsOneWidget);
    });
  });
}
