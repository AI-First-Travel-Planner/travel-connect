// RD-72: quên mật khẩu, gọi `requestPasswordReset` (account-api.md §2.5); số điện thoại đi qua RD-71j, RD-72j (TASK-174).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/domain/auth_repository.dart';
import 'package:travel_connect/features/auth/domain/identity_client.dart';
import 'package:travel_connect/features/auth/presentation/forgot_password_screen.dart';
import 'package:travel_connect/features/auth/presentation/new_password_screen.dart';
import 'package:travel_connect/features/auth/presentation/phone_code_screen.dart';
import 'package:travel_connect/features/auth/presentation/widgets/auth_field.dart';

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

  group('TASK-174 · số điện thoại', () {
    const phone = '+84901234567';
    late List<String> events;
    late List<Failure> resetFailures;

    PhoneCodeTicket ticket() => PhoneCodeTicket(
          phoneNumber: phone,
          resendIn: const Duration(seconds: 60),
          codeSent: true,
          autoVerified: Completer<void>().future,
        );

    setUp(() {
      events = [];
      resetFailures = [];
      when(() => repo.sendPhoneCode(any())).thenAnswer((_) async => Ok(ticket()));
      when(() => repo.verifyPhoneCode(any(), smsCode: any(named: 'smsCode'))).thenAnswer((_) async => const Ok(null));
      when(() => repo.resetPasswordWithPhone(
            newPassword: any(named: 'newPassword'),
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async => resetFailures.isEmpty ? Ok(testAccount()) : Err(resetFailures.removeAt(0)));
    });

    /// Đủ cho màn trượt xong. Không dùng `pumpAndSettle`: RD-71j có đồng hồ đếm ngược.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    Future<void> open(WidgetTester tester) => tester.pumpWidget(authHost(ForgotPasswordScreen(
          repository: repo,
          onPasswordSet: (login) => events.add('vào app $login'),
          onSignInAgain: (login) => events.add('đăng nhập lại $login'),
        )));

    Future<void> send(WidgetTester tester, [String login = '0901234567']) async {
      await tester.enterText(find.byType(TextField), login);
      await tester.ensureVisible(find.text(L10n.authSendLink));
      await tester.pump();
      await tester.tap(find.text(L10n.authSendLink));
      await settle(tester);
    }

    Future<void> toNewPassword(WidgetTester tester) async {
      await open(tester);
      await send(tester);
      await tester.enterText(find.byType(TextField), '123456');
      await settle(tester);
      expect(find.byType(NewPasswordScreen), findsOneWidget);
      expect(find.byType(PhoneCodeScreen, skipOffstage: false), findsNothing);
    }

    Future<void> savePassword(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField).at(0), 'dulich2026');
      await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
      await tester.tap(find.text('Lưu mật khẩu mới'));
      await settle(tester);
    }

    String field(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;

    testWidgets('nhãn, câu hướng dẫn, nút theo RD-72e', (tester) async {
      await open(tester);
      expect(find.text('Nhập email hoặc số điện thoại của bạn.'), findsOneWidget);
      expect(find.text('Email hoặc số điện thoại'), findsOneWidget);
      expect(find.text('Tiếp tục'), findsOneWidget);
    });

    testWidgets('TC-T174-3 · ô trống, số sai dạng, số nước ngoài: báo dưới ô, không gửi gì', (tester) async {
      await open(tester);
      for (final (login, text) in [
        ('', 'Nhập email hoặc số điện thoại.'),
        ('090123', 'Số điện thoại không đúng định dạng.'),
        ('+12025550123', 'Hiện chỉ hỗ trợ số điện thoại Việt Nam.'),
      ]) {
        await send(tester, login);
        expect(find.text(text), findsOneWidget);
      }
      verifyNever(() => repo.sendPhoneCode(any()));
      verifyNever(() => repo.requestPasswordReset(any()));
    });

    testWidgets('TC-T174-3 · email đi đường cũ, không gửi SMS', (tester) async {
      when(() => repo.requestPasswordReset(any())).thenAnswer((_) async => const Ok(true));
      await open(tester);
      await send(tester, 'an@example.com');
      verify(() => repo.requestPasswordReset('an@example.com')).called(1);
      verifyNever(() => repo.sendPhoneCode(any()));
    });

    testWidgets('TC-T174-3 · số thì gửi mã, mở RD-71j; đúng mã thì mở RD-72j, chưa gọi máy chủ', (tester) async {
      await open(tester);
      await send(tester, '090 123 4567');
      verify(() => repo.sendPhoneCode(phone)).called(1);
      expect(find.byType(PhoneCodeScreen), findsOneWidget);

      await tester.enterText(find.byType(TextField), '123456');
      await settle(tester);
      expect(find.byType(NewPasswordScreen), findsOneWidget);
      verifyNever(() => repo.resetPasswordWithPhone(
            newPassword: any(named: 'newPassword'),
            idempotencyKey: any(named: 'idempotencyKey'),
          ));
      verifyNever(() => repo.closeLocalSession());
    });

    testWidgets('quay lại ở RD-71j khi chưa đúng mã: về RD-72e, không mở RD-72j', (tester) async {
      await open(tester);
      await send(tester);
      await tester.tap(find.byIcon(Icons.arrow_back).last);
      await settle(tester);
      expect(find.byType(PhoneCodeScreen), findsNothing);
      expect(find.byType(NewPasswordScreen), findsNothing);
      expect(field(tester), '0901234567');
    });

    testWidgets('đang gửi mã: nút quay, ô khoá; rời màn rồi thì không mở RD-71j', (tester) async {
      final pending = Completer<Result<PhoneCodeTicket>>();
      when(() => repo.sendPhoneCode(any())).thenAnswer((_) => pending.future);
      await tester.pumpWidget(authHost(const Text('trang trước')));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => ForgotPasswordScreen(repository: repo))));
      await settle(tester);
      await send(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);

      navigator.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      pending.complete(Ok(ticket()));
      await settle(tester);
      expect(find.byType(PhoneCodeScreen), findsNothing);
      expect(find.text('trang trước'), findsOneWidget);
    });

    testWidgets('gửi mã lỗi: câu của số và câu chờ dưới ô, lỗi khác trong khung báo, mất mạng có Thử lại', (tester) async {
      final failures = <Failure>[
        const ApiFailure(code: 'AUTH_PHONE_CODE_WAIT', messageVi: 'Đợi 30 giây rồi lấy mã mới.'),
        const ApiFailure(code: 'AUTH_PHONE_SEND_FAILED', messageVi: 'Chưa gửi được mã. Vui lòng thử lại sau.'),
        const OfflineFailure(),
      ];
      when(() => repo.sendPhoneCode(any()))
          .thenAnswer((_) async => failures.isEmpty ? Ok(ticket()) : Err(failures.removeAt(0)));
      await open(tester);
      String? underField() => tester.widget<AuthField>(find.byType(AuthField)).error;

      await send(tester);
      expect(underField(), 'Đợi 30 giây rồi lấy mã mới.');
      await send(tester);
      expect(underField(), isNull);
      expect(find.text('Chưa gửi được mã. Vui lòng thử lại sau.'), findsOneWidget);
      await send(tester);
      expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
      await tester.tap(find.text(L10n.retry));
      await settle(tester);
      expect(find.byType(PhoneCodeScreen), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('TC-T174-5 · lưu xong thì báo vào app bằng số', (tester) async {
      await toNewPassword(tester);
      await savePassword(tester);
      expect(events, ['vào app $phone']);
      verifyNever(() => repo.closeLocalSession());
    });

    testWidgets('TC-T174-6 · số chưa có tài khoản: về RD-72e, báo dưới ô', (tester) async {
      resetFailures = [const ApiFailure(code: 'ACCOUNT_NOT_REGISTERED', messageVi: 'x')];
      await toNewPassword(tester);
      await savePassword(tester);
      expect(find.byType(NewPasswordScreen), findsNothing);
      expect(tester.widget<AuthField>(find.byType(AuthField)).error, 'Số này chưa có tài khoản.');
      expect(field(tester), '0901234567');
      expect(events, isEmpty);
      verify(() => repo.closeLocalSession()).called(1);
    });

    testWidgets('TC-T174-7 · 401 ngay lần đầu: về RD-72e, giữ số, báo lấy mã mới', (tester) async {
      resetFailures = [const UnauthenticatedFailure(code: 'AUTH_SESSION_REVOKED')];
      await toNewPassword(tester);
      await savePassword(tester);
      expect(find.text('Lần xác minh đã hết hiệu lực. Hãy lấy mã mới.'), findsOneWidget);
      expect(field(tester), '0901234567');
      expect(events, isEmpty);
    });

    testWidgets('TC-T174-11 · đã lưu mà không mở được phiên: mời đăng nhập lại', (tester) async {
      resetFailures = [const ApiFailure(code: AuthRepository.phoneSessionNotOpened)];
      await toNewPassword(tester);
      await savePassword(tester);
      expect(events, ['đăng nhập lại $phone']);
    });

    testWidgets('mất mạng ở RD-72j rồi quay lại: câu báo kèm Thử lại không theo về RD-72e', (tester) async {
      resetFailures = [const OfflineFailure()];
      await toNewPassword(tester);
      await savePassword(tester);
      expect(find.text(L10n.retry), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.byType(NewPasswordScreen), findsNothing);
      expect(find.text(L10n.retry), findsNothing);
    });

    testWidgets('TC-T174-12 · quay lại ở RD-72j rồi xin mã sớm: giữ số, báo chờ dưới ô', (tester) async {
      await toNewPassword(tester);
      await tester.tap(find.byIcon(Icons.arrow_back).last);
      await settle(tester);
      expect(find.byType(NewPasswordScreen), findsNothing);
      expect(field(tester), '0901234567');
      verify(() => repo.closeLocalSession()).called(1);
      expect(events, isEmpty);

      when(() => repo.sendPhoneCode(any())).thenAnswer(
        (_) async => const Err(ApiFailure(code: 'AUTH_PHONE_CODE_WAIT', messageVi: 'Đợi 40 giây rồi lấy mã mới.')),
      );
      await tester.tap(find.text(L10n.authSendLink));
      await settle(tester);
      expect(tester.widget<AuthField>(find.byType(AuthField)).error, 'Đợi 40 giây rồi lấy mã mới.');
      expect(find.byType(PhoneCodeScreen), findsNothing);
    });
  });
}
