// RD-72: quên mật khẩu, gọi `requestPasswordReset` (account-api.md §2.5).

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/presentation/forgot_password_screen.dart';

import '../../../support/auth_mocks.dart';

Future<void> _submit(WidgetTester tester, String email) =>
    submitResetEmail(tester, email, sendLabel: L10n.authSendLink);

ApiFailure _notAvailable(String reason) =>
    ApiFailure(code: 'ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE', reason: reason, messageVi: 'x');

void main() {
  late MockAuthRepository repo;

  setUp(() => repo = MockAuthRepository());

  Future<void> pump(WidgetTester tester, {void Function()? onGoogle}) =>
      tester.pumpWidget(authHost(ForgotPasswordScreen(repository: repo, onGoogle: onGoogle)));

  testWidgets('email sai định dạng báo lỗi, không gọi backend', (tester) async {
    await pump(tester);

    await _submit(tester, 'hoaian@');
    expect(find.text(L10n.authEmailInvalid), findsOneWidget);
    verifyNever(() => repo.requestPasswordReset(any()));
  });

  testWidgets('email đã xác minh ở backend: gửi thành công, không báo chưa xác minh', (tester) async {
    when(() => repo.requestPasswordReset(any())).thenAnswer((_) async => const Ok(true));
    await pump(tester);

    await _submit(tester, '  Da.Xac.Minh@Example.com ');

    verify(() => repo.requestPasswordReset('da.xac.minh@example.com')).called(1);
    expect(find.text(L10n.authLinkSent), findsOneWidget);
    expect(find.text(L10n.authBackToLogin), findsWidgets);
    expect(find.text(L10n.authUnverifiedReset), findsNothing);
  });

  testWidgets('reason=email_unverified hiện hướng dẫn xác minh', (tester) async {
    when(() => repo.requestPasswordReset(any())).thenAnswer((_) async => Err(_notAvailable('email_unverified')));
    await pump(tester);

    await _submit(tester, 'a@example.com');
    expect(find.text(L10n.authUnverifiedReset), findsOneWidget);
  });

  testWidgets('reason=not_found hiện không có tài khoản', (tester) async {
    when(() => repo.requestPasswordReset(any())).thenAnswer((_) async => Err(_notAvailable('not_found')));
    await pump(tester);

    await _submit(tester, 'a@example.com');
    expect(find.text(L10n.authNoAccountMessage), findsOneWidget);
  });

  testWidgets('reason=google_only hiện tài khoản Google không có mật khẩu, nút Google gọi callback', (tester) async {
    when(() => repo.requestPasswordReset(any())).thenAnswer((_) async => Err(_notAvailable('google_only')));
    var google = 0;
    await pump(tester, onGoogle: () => google++);

    await _submit(tester, 'a@example.com');
    expect(find.text(L10n.authGoogleNoPassword), findsOneWidget);

    final button = find.text(L10n.authContinueGoogle);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    expect(google, 1);
  });

  testWidgets('lỗi máy chủ hiện gửi thất bại', (tester) async {
    when(() => repo.requestPasswordReset(any())).thenAnswer(
      (_) async => const Err(ServerFailure(code: 'ACCOUNT_EMAIL_SEND_FAILED', messageVi: 'x')),
    );
    await pump(tester);

    await _submit(tester, 'a@example.com');
    expect(find.text(L10n.authSendFailed), findsOneWidget);
  });
}
