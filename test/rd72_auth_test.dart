import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/features/auth/data/account_service.dart';
import 'package:travel_connect/features/auth/data/deep_link_service.dart';
import 'package:travel_connect/features/auth/presentation/email_link_screen.dart';
import 'package:travel_connect/features/auth/presentation/forgot_password_screen.dart';
import 'package:travel_connect/features/auth/presentation/unverified_email_screen.dart';
import 'package:travel_connect/features/auth/presentation/verify_email_screen.dart';

Widget _host(Widget child) => MaterialApp(theme: AppTheme.light(), home: child);

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('xác minh email', () {
    testWidgets('hiện email vừa đăng ký và hộp thư', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      await tester.pumpWidget(_host(VerifyEmailScreen(email: 'minh@example.com', service: service)));

      expect(find.text(L10n.authCheckInbox), findsOneWidget);
      expect(find.textContaining('minh@example.com'), findsOneWidget);
      expect(find.text(L10n.authResendVerification), findsOneWidget);
    });

    testWidgets('gửi lại thành công', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      await tester.pumpWidget(_host(VerifyEmailScreen(email: 'minh@example.com', service: service)));

      await _tapVisible(tester, find.byKey(const Key('resend-verification')));
      expect(find.text(L10n.authResendSuccess), findsOneWidget);
    });

    testWidgets('gửi lại thất bại khi mất kết nối', (tester) async {
      final service = LocalAccountService(latency: Duration.zero)..nextSend = SendOutcome.failed;
      await tester.pumpWidget(_host(VerifyEmailScreen(email: 'minh@example.com', service: service)));

      await _tapVisible(tester, find.byKey(const Key('resend-verification')));
      expect(find.text(L10n.authResendFailed), findsOneWidget);
    });

    testWidgets('mở liên kết xác minh thành công', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      final token = service.issueVerification('minh@example.com');
      await tester.pumpWidget(_host(EmailLinkScreen(service: service, token: token, kind: EmailLinkKind.verify)));

      expect(find.text(L10n.authEmailVerifiedTitle), findsOneWidget);
      expect(service.account('minh@example.com')!.verified, isTrue);
    });

    testWidgets('liên kết xác minh đã dùng báo đã xác minh trước đó', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      final token = service.issueVerification('minh@example.com');
      service.verifyEmail(token);
      await tester.pumpWidget(_host(EmailLinkScreen(service: service, token: token, kind: EmailLinkKind.verify)));

      expect(find.text(L10n.authEmailVerifiedBefore), findsOneWidget);
    });
  });

  group('quên mật khẩu', () {
    testWidgets('email sai định dạng báo lỗi', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      await tester.pumpWidget(_host(ForgotPasswordScreen(service: service)));

      await tester.enterText(find.byType(TextField), 'hoaian@');
      await _tapVisible(tester, find.text(L10n.authSendLink));
      expect(find.text(L10n.authEmailInvalid), findsOneWidget);
    });

    testWidgets('không tìm thấy tài khoản', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      await tester.pumpWidget(_host(ForgotPasswordScreen(service: service)));

      await tester.enterText(find.byType(TextField), 'khong@example.com');
      await _tapVisible(tester, find.text(L10n.authSendLink));
      expect(find.text(L10n.authNoAccountMessage), findsOneWidget);
    });

    testWidgets('tài khoản Google không có mật khẩu', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      var google = 0;
      await tester.pumpWidget(_host(ForgotPasswordScreen(service: service, onGoogle: () => google++)));

      await tester.enterText(find.byType(TextField), 'an.nguyen@example.com');
      await _tapVisible(tester, find.text(L10n.authSendLink));
      expect(find.text(L10n.authGoogleNoPassword), findsOneWidget);

      await _tapVisible(tester, find.text(L10n.authContinueGoogle));
      expect(google, 1);
    });

    testWidgets('email chưa xác minh được hướng dẫn xác minh', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      service.issueVerification('minh@example.com');
      await tester.pumpWidget(_host(ForgotPasswordScreen(service: service)));

      await tester.enterText(find.byType(TextField), 'minh@example.com');
      await _tapVisible(tester, find.text(L10n.authSendLink));
      expect(find.text(L10n.authUnverifiedReset), findsOneWidget);
    });

    testWidgets('gửi liên kết thành công hiện trạng thái đã gửi', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      await tester.pumpWidget(_host(ForgotPasswordScreen(service: service)));

      await tester.enterText(find.byType(TextField), 'hoaian@example.com');
      await _tapVisible(tester, find.text(L10n.authSendLink));
      expect(find.text(L10n.authLinkSent), findsOneWidget);
      expect(find.text(L10n.authBackToLogin), findsWidgets);
    });

    testWidgets('gửi liên kết thất bại', (tester) async {
      final service = LocalAccountService(latency: Duration.zero)..nextSend = SendOutcome.failed;
      await tester.pumpWidget(_host(ForgotPasswordScreen(service: service)));

      await tester.enterText(find.byType(TextField), 'hoaian@example.com');
      await _tapVisible(tester, find.text(L10n.authSendLink));
      expect(find.text(L10n.authSendFailed), findsOneWidget);
    });
  });

  group('đặt mật khẩu mới', () {
    Future<String> resetToken(LocalAccountService service) async {
      await service.requestPasswordReset('hoaian@example.com');
      return service.resetToken('hoaian@example.com')!;
    }

    testWidgets('mật khẩu ngắn báo lỗi', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      final token = await resetToken(service);
      await tester.pumpWidget(_host(EmailLinkScreen(service: service, token: token, kind: EmailLinkKind.reset)));

      await tester.enterText(find.byKey(const Key('new-password')), '1234');
      await tester.enterText(find.byKey(const Key('confirm-password')), '1234');
      await _tapVisible(tester, find.text(L10n.authSavePassword));

      expect(find.text(L10n.authPasswordShort), findsOneWidget);
    });

    testWidgets('xác nhận mật khẩu không trùng báo lỗi', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      final token = await resetToken(service);
      await tester.pumpWidget(_host(EmailLinkScreen(service: service, token: token, kind: EmailLinkKind.reset)));

      await tester.enterText(find.byKey(const Key('new-password')), 'dalat2027');
      await tester.enterText(find.byKey(const Key('confirm-password')), 'dalat2028');
      await _tapVisible(tester, find.text(L10n.authSavePassword));

      expect(find.text(L10n.authPasswordMismatch), findsOneWidget);
    });

    testWidgets('đặt lại mật khẩu thành công và liên kết chỉ dùng một lần', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      final token = await resetToken(service);
      await tester.pumpWidget(_host(EmailLinkScreen(service: service, token: token, kind: EmailLinkKind.reset)));

      await tester.enterText(find.byKey(const Key('new-password')), 'dalat2027');
      await tester.enterText(find.byKey(const Key('confirm-password')), 'dalat2027');
      await _tapVisible(tester, find.text(L10n.authSavePassword));

      expect(find.text(L10n.authPasswordDoneTitle), findsOneWidget);
      expect(service.account('hoaian@example.com')!.password, 'dalat2027');
      expect(service.resetLinkValid(token), isFalse);
    });

    testWidgets('liên kết hết hiệu lực', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      await tester.pumpWidget(_host(EmailLinkScreen(service: service, token: 'sai', kind: EmailLinkKind.reset)));

      expect(find.text(L10n.authPasswordInvalid), findsOneWidget);
    });
  });

  group('nhắc xác minh email trong lúc dùng app (RD-72d)', () {
    testWidgets('hiện email chưa xác minh, gửi lại và điều hướng', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      var review = 0;
      var login = 0;
      await tester.pumpWidget(_host(
        UnverifiedEmailScreen(
          email: 'minh@example.com',
          service: service,
          onBackToVerification: () => review++,
          onLogin: () => login++,
        ),
      ));

      expect(find.textContaining('minh@example.com'), findsOneWidget);
      await _tapVisible(tester, find.byKey(const Key('unverified-resend')));
      expect(find.text(L10n.authResendSuccess), findsOneWidget);

      service.nextSend = SendOutcome.failed;
      await _tapVisible(tester, find.byKey(const Key('unverified-resend')));
      expect(find.text(L10n.authResendFailed), findsOneWidget);

      await _tapVisible(tester, find.text(L10n.authReviewVerifyMail));
      await _tapVisible(tester, find.text(L10n.authBackToLogin));
      expect(review, 1);
      expect(login, 1);
    });
  });

  group('mở hộp thư ngoài và liên kết quay lại app', () {
    test('hiểu liên kết travelconnect://auth/verify và reset', () {
      final verify = EmailDeepLink.parse('travelconnect://auth/verify?token=t1');
      expect(verify?.kind, EmailLinkKind.verify);
      expect(verify?.token, 't1');
      final reset = EmailDeepLink.parse('travelconnect://auth/reset?token=t2');
      expect(reset?.kind, EmailLinkKind.reset);
      expect(EmailDeepLink.parse('https://mail.google.com'), isNull);
      expect(EmailDeepLink.parse('travelconnect://auth/verify'), isNull);
    });

    testWidgets('mở hộp thư thì gọi mở email ngoài, không hiện hộp thư giả lập', (tester) async {
      final launched = <Uri>[];
      final mailbox = LocalAccountService(latency: Duration.zero);
      mailbox.issueVerification('minh@example.com');
      await tester.pumpWidget(
        _host(
          VerifyEmailScreen(
            email: 'minh@example.com',
            service: mailbox,
            onOpenMail: () => launched.add(Uri.parse('https://mail.google.com')),
          ),
        ),
      );

      await _tapVisible(tester, find.text(L10n.authOpenMail));

      expect(launched, [Uri.parse('https://mail.google.com')]);
      expect(find.text(L10n.authCheckInbox), findsOneWidget);
    });

    test('liên kết trong email vẫn dùng được: xác minh token từ hộp thư', () {
      final service = LocalAccountService(latency: Duration.zero);
      final token = service.issueVerification('minh@example.com');
      final link = EmailDeepLink.parse('travelconnect://auth/verify?token=$token');

      expect(link, isNotNull);
      expect(service.verifyEmail(link!.token), VerifyOutcome.verified);
    });
  });
}

