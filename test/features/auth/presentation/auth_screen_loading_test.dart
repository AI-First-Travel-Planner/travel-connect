// Trạng thái đang tải và mất mạng của màn đăng nhập, đăng ký, Google (rule 04: mọi màn có dữ liệu máy chủ hiện đủ 4 trạng thái).
// Thao tác mạng chạy chậm thì nút hiện vòng chờ và khoá bấm, xong thì trả về như cũ.
// Mất mạng thì hiện snackbar MSG-NET kèm "Thử lại" (page spec auth-*, MASTER §Trạng thái).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';
import 'package:travel_connect/features/auth/presentation/widgets/google_button.dart';

import '../../../support/auth_mocks.dart';

const _offlineMessage = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';

void main() {
  late MockAuthRepository repository;
  var loggedIn = 0;
  var googleDone = 0;
  String? verifyEmail;

  setUp(() {
    repository = MockAuthRepository();
    loggedIn = 0;
    googleDone = 0;
    verifyEmail = null;
    when(() => repository.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
  });

  Widget host(AuthPage page) => authHost(AuthScreen(
        initialPage: page,
        repository: repository,
        onLogin: () => loggedIn++,
        onGoogle: () => googleDone++,
        onVerifyEmail: (email) async {
          verifyEmail = email;
          return false;
        },
      ));

  Future<void> tapOnce(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
  }

  Finder spinner() => find.byType(CircularProgressIndicator);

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

  void stubRegister(Future<Result<AuthAccount>> Function() answer) {
    when(() => repository.registerWithEmail(
          displayName: any(named: 'displayName'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          termsVersion: any(named: 'termsVersion'),
        )).thenAnswer((_) => answer());
  }

  testWidgets('khoá Quên mật khẩu khi không có callback', (tester) async {
    await tester.pumpWidget(host(AuthPage.login));
    expect(tester.widget<TextButton>(find.widgetWithText(TextButton, L10n.authForgot)).onPressed, isNull);
  });

  group('đang tải', () {
    testWidgets('đăng nhập: chờ backend thì nút hiện vòng chờ, khoá bấm, xong thì vào app', (tester) async {
      final pending = Completer<Result<SignInOutcome>>();
      when(() => repository.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) => pending.future);
      await tester.pumpWidget(host(AuthPage.login));
      await fillLogin(tester);

      await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authLogin));

      expect(spinner(), findsOneWidget);
      expect(find.bySemanticsLabel(L10n.loading), findsOneWidget);
      expect(find.widgetWithText(FilledButton, L10n.authLogin), findsNothing, reason: 'chữ nút nhường chỗ cho vòng chờ');
      expect(tester.widget<FilledButton>(find.ancestor(of: spinner(), matching: find.byType(FilledButton))).onPressed, isNull);

      pending.complete(Ok(SignedInAccount(testAccount())));
      await tester.pumpAndSettle();

      expect(loggedIn, 1);
    });

    testWidgets('đăng nhập: lỗi thì vòng chờ biến mất và nút bấm lại được', (tester) async {
      final pending = Completer<Result<SignInOutcome>>();
      when(() => repository.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) => pending.future);
      await tester.pumpWidget(host(AuthPage.login));
      await fillLogin(tester);

      await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authLogin));
      expect(spinner(), findsOneWidget);

      pending.complete(const Err(ApiFailure(code: 'AUTH_IDENTITY_INVALID_CREDENTIAL', messageVi: 'Sai.')));
      await tester.pumpAndSettle();

      expect(spinner(), findsNothing);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, L10n.authLogin)).onPressed, isNotNull);
    });

    testWidgets('đăng ký: chờ backend thì nút hiện vòng chờ, khoá bấm, xong thì sang bước xác minh email', (tester) async {
      final pending = Completer<Result<AuthAccount>>();
      stubRegister(() => pending.future);
      await tester.pumpWidget(host(AuthPage.signup));
      await fillSignup(tester);

      await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authCreateAccount));

      expect(spinner(), findsOneWidget);
      expect(tester.widget<FilledButton>(find.ancestor(of: spinner(), matching: find.byType(FilledButton))).onPressed, isNull);

      await tester.enterText(find.byType(TextField).at(1), 'other@example.com');
      pending.complete(Ok(testAccount()));
      await tester.pumpAndSettle();

      expect(spinner(), findsNothing);
      expect(verifyEmail, 'hoaian@example.com');
      expect(tester.widget<TextField>(find.byType(TextField).first).controller?.text, 'hoaian@example.com');
    });

    testWidgets('đăng ký: lấy điều khoản lỗi thì không tạo tài khoản, vòng chờ biến mất và nút bấm lại được', (tester) async {
      when(() => repository.fetchLegal()).thenAnswer((_) async => const Err(ServerFailure(messageVi: 'Máy chủ bận.')));
      await tester.pumpWidget(host(AuthPage.signup));
      await fillSignup(tester);

      await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authCreateAccount));
      await tester.pumpAndSettle();

      verifyNever(() => repository.registerWithEmail(
            displayName: any(named: 'displayName'),
            email: any(named: 'email'),
            password: any(named: 'password'),
            termsVersion: any(named: 'termsVersion'),
          ));
      expect(spinner(), findsNothing);
      expect(verifyEmail, isNull);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, L10n.authCreateAccount)).onPressed, isNotNull);
    });

    testWidgets('Google: chờ hộp chọn tài khoản thì nút Google khoá bấm, xong thì sang bước đồng ý', (tester) async {
      final pending = Completer<Result<SignInOutcome>>();
      when(() => repository.signInWithGoogle()).thenAnswer((_) => pending.future);
      await tester.pumpWidget(host(AuthPage.login));

      await tapOnce(tester, find.byType(GoogleButton));

      expect(tester.widget<GoogleButton>(find.byType(GoogleButton)).onPressed, isNull);

      pending.complete(const Ok(NeedsConsent(email: 'hoaian@example.com', displayName: 'Hoài An')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('google-consent')), findsOneWidget);
    });

    testWidgets('Google lần đầu: chờ completeGoogleSignUp thì nút Tạo tài khoản hiện vòng chờ, xong thì vào app', (tester) async {
      final pending = Completer<Result<AuthAccount>>();
      when(() => repository.signInWithGoogle())
          .thenAnswer((_) async => const Ok(NeedsConsent(email: 'moi@example.com', displayName: 'Mới')));
      when(() => repository.completeGoogleSignUp(
            termsVersion: any(named: 'termsVersion'),
            displayName: any(named: 'displayName'),
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) => pending.future);
      await tester.pumpWidget(host(AuthPage.welcome));
      await tester.tap(find.text(L10n.authContinueGoogle));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('google-consent')));
      await tester.pump();

      await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authCreateAccount));

      expect(spinner(), findsOneWidget);
      expect(tester.widget<FilledButton>(find.ancestor(of: spinner(), matching: find.byType(FilledButton))).onPressed, isNull);

      pending.complete(Ok(testAccount(email: 'moi@example.com')));
      await tester.pumpAndSettle();

      expect(spinner(), findsNothing);
      expect(googleDone, 1);
    });
  });

  group('mất mạng (MSG-NET)', () {
    testWidgets('đăng nhập: hiện câu mất mạng kèm Thử lại, không hiện câu lỗi chung; Thử lại gọi lại đúng yêu cầu', (tester) async {
      var calls = 0;
      when(() => repository.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => ++calls == 1 ? const Err(OfflineFailure()) : Ok(SignedInAccount(testAccount())));
      await tester.pumpWidget(host(AuthPage.login));
      await fillLogin(tester);

      await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authLogin));
      await tester.pump();

      expect(find.text(_offlineMessage), findsOneWidget);
      expect(find.text(L10n.authLiveError), findsNothing);
      expect(find.text(L10n.retry), findsOneWidget);
      expect(loggedIn, 0);

      await tester.pump(const Duration(milliseconds: 500)); // snackbar trượt vào hẳn
      await tester.tap(find.text(L10n.retry));
      await tester.pumpAndSettle();

      verify(() => repository.signInWithEmail(email: 'hoaian@example.com', password: 'dulich2026')).called(2);
      expect(loggedIn, 1);
    });

    testWidgets('đăng ký: mất mạng ở bước tạo tài khoản thì hiện câu mất mạng, giữ nguyên form, Thử lại gọi lại', (tester) async {
      var calls = 0;
      stubRegister(() async => ++calls == 1 ? const Err(OfflineFailure()) : Ok(testAccount()));
      await tester.pumpWidget(host(AuthPage.signup));
      await fillSignup(tester);

      await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authCreateAccount));
      await tester.pump();

      expect(find.text(_offlineMessage), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField).at(1)).controller?.text, 'hoaian@example.com');
      expect(verifyEmail, isNull);

      await tester.pump(const Duration(milliseconds: 500)); // snackbar trượt vào hẳn
      await tester.tap(find.text(L10n.retry));
      await tester.pumpAndSettle();

      expect(verifyEmail, 'hoaian@example.com');
    });

    testWidgets('đăng ký: mất mạng ở bước lấy điều khoản thì không tạo tài khoản và nút bấm lại được', (tester) async {
      when(() => repository.fetchLegal()).thenAnswer((_) async => const Err(OfflineFailure()));
      await tester.pumpWidget(host(AuthPage.signup));
      await fillSignup(tester);

      await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authCreateAccount));
      await tester.pump();

      expect(find.text(_offlineMessage), findsOneWidget);
      expect(spinner(), findsNothing);
      verifyNever(() => repository.registerWithEmail(
            displayName: any(named: 'displayName'),
            email: any(named: 'email'),
            password: any(named: 'password'),
            termsVersion: any(named: 'termsVersion'),
          ));
    });

    testWidgets('Google: mất mạng ở hộp chọn tài khoản thì hiện câu mất mạng, Thử lại mở lại hộp chọn', (tester) async {
      var calls = 0;
      when(() => repository.signInWithGoogle()).thenAnswer((_) async => ++calls == 1
          ? const Err(OfflineFailure())
          : const Ok(NeedsConsent(email: 'hoaian@example.com', displayName: 'Hoài An')));
      await tester.pumpWidget(host(AuthPage.login));

      await tapOnce(tester, find.byType(GoogleButton));
      await tester.pump();

      expect(find.text(_offlineMessage), findsOneWidget);
      expect(find.byKey(const Key('google-consent')), findsNothing);

      await tester.pump(const Duration(milliseconds: 500)); // snackbar trượt vào hẳn
      await tester.tap(find.text(L10n.retry));
      await tester.pumpAndSettle();

      verify(() => repository.signInWithGoogle()).called(2);
      expect(find.byKey(const Key('google-consent')), findsOneWidget);
    });

    testWidgets('Google lần đầu: mất mạng ở bước hoàn tất đăng ký thì hiện câu mất mạng, Thử lại hoàn tất', (tester) async {
      var calls = 0;
      when(() => repository.signInWithGoogle())
          .thenAnswer((_) async => const Ok(NeedsConsent(email: 'moi@example.com', displayName: 'Mới')));
      when(() => repository.completeGoogleSignUp(
            termsVersion: any(named: 'termsVersion'),
            displayName: any(named: 'displayName'),
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async => ++calls == 1 ? const Err(OfflineFailure()) : Ok(testAccount(email: 'moi@example.com')));
      await tester.pumpWidget(host(AuthPage.welcome));
      await tester.tap(find.text(L10n.authContinueGoogle));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('google-consent')));
      await tester.pump();

      await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authCreateAccount));
      await tester.pump();

      expect(find.text(_offlineMessage), findsOneWidget);
      expect(googleDone, 0);

      await tester.pump(const Duration(milliseconds: 500)); // snackbar trượt vào hẳn
      await tester.tap(find.text(L10n.retry));
      await tester.pumpAndSettle();

      verify(() => repository.completeGoogleSignUp(termsVersion: '2026-12', displayName: 'Mới', idempotencyKey: any(named: 'idempotencyKey'))).called(2);
      expect(googleDone, 1);
    });

    testWidgets('Thử lại bước hoàn tất đăng ký giữ nguyên Idempotency-Key của lần gửi đầu (rule 04)', (tester) async {
      var calls = 0;
      when(() => repository.signInWithGoogle())
          .thenAnswer((_) async => const Ok(NeedsConsent(email: 'moi@example.com', displayName: 'Mới')));
      when(() => repository.completeGoogleSignUp(
            termsVersion: any(named: 'termsVersion'),
            displayName: any(named: 'displayName'),
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async => ++calls == 1 ? const Err(OfflineFailure()) : Ok(testAccount(email: 'moi@example.com')));
      await tester.pumpWidget(host(AuthPage.welcome));
      await tester.tap(find.text(L10n.authContinueGoogle));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('google-consent')));
      await tester.pump();
      await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authCreateAccount));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500)); // snackbar trượt vào hẳn
      await tester.tap(find.text(L10n.retry));
      await tester.pumpAndSettle();

      final keys = verify(() => repository.completeGoogleSignUp(
            termsVersion: any(named: 'termsVersion'),
            displayName: any(named: 'displayName'),
            idempotencyKey: captureAny(named: 'idempotencyKey'),
          )).captured;
      expect(keys, hasLength(2));
      expect(keys.first, isA<String>());
      expect(keys.last, keys.first);
    });

    testWidgets('đổi sang trang khác thì snackbar mất mạng cũ biến mất, không còn Thử lại của thao tác cũ', (tester) async {
      when(() => repository.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => const Err(OfflineFailure()));
      await tester.pumpWidget(host(AuthPage.login));
      await fillLogin(tester);
      await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authLogin));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(L10n.retry), findsOneWidget);

      // Snackbar nằm đè liên kết "Đăng ký" ở cuối màn, nên đổi trang bằng nút quay lại ở đầu màn.
      await tapOnce(tester, find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.text(_offlineMessage), findsNothing);
      expect(find.text(L10n.retry), findsNothing);
    });

    testWidgets('rời màn rồi bấm Thử lại của snackbar cũ thì không ném lỗi và không gọi lại backend', (tester) async {
      when(() => repository.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => const Err(OfflineFailure()));
      await tester.pumpWidget(host(AuthPage.login));
      await fillLogin(tester);
      await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authLogin));
      await tester.pump();

      await tester.pumpWidget(authHost(const Scaffold(body: SizedBox())));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(L10n.retry), findsOneWidget, reason: 'snackbar nằm ở ScaffoldMessenger của MaterialApp nên còn lại');

      await tester.tap(find.text(L10n.retry));
      await tester.pump();

      expect(tester.takeException(), isNull);
      verify(() => repository.signInWithEmail(email: 'hoaian@example.com', password: 'dulich2026')).called(1);
    });
  });
}
