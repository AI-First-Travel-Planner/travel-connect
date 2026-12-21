// RD-72: quên mật khẩu, gọi `requestPasswordReset` (account-api.md §2.5).

import 'dart:async';

import 'package:flutter/material.dart';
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

  Future<void> pump(WidgetTester tester) =>
      tester.pumpWidget(authHost(ForgotPasswordScreen(repository: repo)));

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
    expect(find.text(L10n.authCheckInbox), findsOneWidget);
    expect(find.text(L10n.authBackToLogin), findsWidgets);
  });

  for (final reason in ['email_unverified', 'not_found', 'google_only']) {
    testWidgets('RD-72g hiện câu chung khi reason=$reason', (tester) async {
      when(() => repo.requestPasswordReset(any())).thenAnswer((_) async => Err(_notAvailable(reason)));
      await pump(tester);

      await _submit(tester, 'a@example.com');
      expect(find.text(L10n.authCheckInbox), findsOneWidget);
      expect(find.textContaining('Nếu'), findsOneWidget);
      expect(find.text(L10n.authContinueGoogle), findsNothing);
      expect(find.text(L10n.authBackToLogin), findsWidgets);
    });
  }

  testWidgets('RD-72g hiển thị và gửi lại đúng email đã gửi dù ô nhập thay đổi khi chờ', (tester) async {
    final response = Completer<Result<bool>>();
    when(() => repo.requestPasswordReset(any())).thenAnswer((_) => response.future);
    await pump(tester);
    await tester.enterText(find.byType(TextField), ' First@example.com ');
    final send = find.text(L10n.authSendLink);
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'second@example.com');
    response.complete(const Ok(true));
    await tester.pumpAndSettle();

    expect(find.textContaining('first@example.com'), findsOneWidget);
    final resend = find.text(L10n.authResend);
    await tester.ensureVisible(resend);
    await tester.tap(resend);
    await tester.pumpAndSettle();
    verify(() => repo.requestPasswordReset('first@example.com')).called(2);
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
