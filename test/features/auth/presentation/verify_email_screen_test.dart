// RD-72: kiểm tra hộp thư sau đăng ký, gửi lại qua `resendVerificationEmail` (account-api.md §2.4).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/presentation/verify_email_screen.dart';

import '../../../support/auth_mocks.dart';

void main() {
  late MockAuthRepository repo;

  setUp(() => repo = MockAuthRepository());

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('hiện email vừa đăng ký và hộp thư', (tester) async {
    await tester.pumpWidget(authHost(VerifyEmailScreen(email: 'minh@example.com', repository: repo)));

    expect(find.text(L10n.authCheckInbox), findsOneWidget);
    expect(find.textContaining('minh@example.com'), findsOneWidget);
    expect(find.text(L10n.authResendVerification), findsOneWidget);
  });

  testWidgets('BUG-014: màn bị co (bàn phím mở) thì câu hướng dẫn không bị nút Tiếp tục đè, cuộn được', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 520);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(authHost(VerifyEmailScreen(email: 'minh@example.com', repository: repo, onContinue: () {})));
    await tester.pumpAndSettle();

    final message = find.textContaining('minh@example.com');
    final button = find.widgetWithText(FilledButton, L10n.authContinue);
    expect(tester.takeException(), isNull);
    expect(tester.getRect(message).bottom, lessThanOrEqualTo(tester.getRect(button).top));

    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    expect(tester.getRect(button).bottom, lessThanOrEqualTo(520 - 300));
  });

  testWidgets('gửi lại email xác minh qua backend', (tester) async {
    when(() => repo.resendVerificationEmail()).thenAnswer((_) async => Ok(DateTime.utc(2026, 12, 21)));
    await tester.pumpWidget(authHost(VerifyEmailScreen(email: 'minh@example.com', repository: repo)));

    await tapVisible(tester, find.byKey(const Key('resend-verification')));

    verify(() => repo.resendVerificationEmail()).called(1);
    expect(find.text(L10n.authResendSuccess), findsOneWidget);
  });

  testWidgets('backend lỗi thì báo gửi lại thất bại', (tester) async {
    when(() => repo.resendVerificationEmail()).thenAnswer(
      (_) async => const Err(ServerFailure(code: 'ACCOUNT_EMAIL_SEND_FAILED', messageVi: 'x')),
    );
    await tester.pumpWidget(authHost(VerifyEmailScreen(email: 'minh@example.com', repository: repo)));

    await tapVisible(tester, find.byKey(const Key('resend-verification')));
    expect(find.text(L10n.authResendFailed), findsOneWidget);
  });

  testWidgets('mở hộp thư thì gọi mở email ngoài, vẫn ở màn kiểm tra hộp thư', (tester) async {
    final launched = <Uri>[];
    await tester.pumpWidget(
      authHost(
        VerifyEmailScreen(
          email: 'minh@example.com',
          repository: repo,
          onOpenMail: () => launched.add(Uri.parse('https://mail.google.com')),
        ),
      ),
    );

    await tapVisible(tester, find.text(L10n.authOpenMail));

    expect(launched, [Uri.parse('https://mail.google.com')]);
    expect(find.text(L10n.authCheckInbox), findsOneWidget);
  });
}
