// TASK-173 · RD-71b, 71d với số điện thoại: đăng ký qua RD-71j, đăng nhập bằng số và mật khẩu, đóng phiên tạm.
// Repository giả bằng mocktail; riêng màn RD-71j ở phone_code_screen_test.dart.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/domain/identity_client.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';
import 'package:travel_connect/features/auth/presentation/phone_code_screen.dart';

import '../../../support/auth_mocks.dart';

const _phone = '+84901234567';
const _created = 'Đã tạo tài khoản. Hãy đăng nhập.';
const _unavailable = ServerFailure(code: 'COMMON_SERVICE_UNAVAILABLE', messageVi: 'Dịch vụ tạm thời gián đoạn, vui lòng thử lại.');

final _account = AuthAccount(
  id: 'acc-1',
  displayName: 'Hoài An',
  phoneNumber: _phone,
  signInMethods: const [SignInMethod.phonePassword],
  emailVerification: EmailVerificationStatus.notRequired,
  consent: AuthConsent(termsVersion: '2026-12', acceptedAt: DateTime.utc(2026, 12, 20)),
  createdAt: DateTime.utc(2026, 12, 20),
);

late MockAuthRepository _repository;

/// Kết quả §5.1 lấy lần lượt; hết thì thành công. [_keys] là khoá của từng lần gọi.
late List<Failure> _registerFailures;
late List<String> _keys;
late List<String> _events;

Future<void> _open(WidgetTester tester, AuthPage page) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(authHost(AuthScreen(
    initialPage: page,
    repository: _repository,
    onAccount: (login) => _events.add('tài khoản $login'),
    onLogin: () => _events.add('vào app'),
    onGoogle: () => _events.add('google'),
    onVerifyEmail: (_) async {
      _events.add('xác minh email');
      return false;
    },
  )));
  await _settle(tester);
}

/// Đủ cho màn trượt xong. Không dùng `pumpAndSettle`: RD-71j có đồng hồ đếm ngược.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await _settle(tester);
  await tester.tap(finder);
  await _settle(tester);
}

Finder get _create => find.widgetWithText(FilledButton, L10n.authCreateAccount);
Finder get _signIn => find.widgetWithText(FilledButton, L10n.authLogin);
Finder get _toLogin => find.widgetWithText(TextButton, L10n.authLogin);

String _textAt(WidgetTester tester, int index) =>
    tester.widget<TextField>(find.byType(TextField).at(index)).controller!.text;

Future<void> _fill(
  WidgetTester tester, {
  String name = 'Hoài An',
  String login = '0901234567',
  String password = 'dulich2026',
  bool consent = true,
}) async {
  await tester.enterText(find.byType(TextField).at(0), name);
  await tester.enterText(find.byType(TextField).at(1), login);
  await tester.enterText(find.byType(TextField).at(2), password);
  if (consent) await _tap(tester, find.byKey(const Key('consent')));
  await tester.pump();
}

/// Điền form, gửi mã và nhập đúng mã.
Future<void> _registerWithCode(WidgetTester tester) async {
  await _open(tester, AuthPage.signup);
  await _fill(tester);
  await _tap(tester, _create);
  await tester.enterText(find.byType(TextField), '123456');
  await _settle(tester);
}

/// Dừng ở RD-71b với một phiên tạm: §5.1 báo điều khoản đã đổi.
Future<void> _leaveTemporarySession(WidgetTester tester) async {
  _registerFailures = [const ApiFailure(code: 'ACCOUNT_TERMS_VERSION_OUTDATED', messageVi: 'Điều khoản đã được cập nhật.')];
  await _registerWithCode(tester);
  expect(find.byType(PhoneCodeScreen), findsNothing);
  verifyNever(() => _repository.closeLocalSession());
}

void _neverSent() => verifyNever(() => _repository.sendPhoneCode(any()));

void main() {
  setUp(() {
    _repository = MockAuthRepository();
    _registerFailures = [];
    _keys = [];
    _events = [];
    when(() => _repository.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
    when(() => _repository.sendPhoneCode(any())).thenAnswer((call) async => Ok(PhoneCodeTicket(
          phoneNumber: call.positionalArguments.single as String,
          resendIn: const Duration(seconds: 60),
          codeSent: true,
          autoVerified: Completer<void>().future,
        )));
    when(() => _repository.verifyPhoneCode(any(), smsCode: any(named: 'smsCode'))).thenAnswer((_) async => const Ok(null));
    when(() => _repository.registerWithPhone(
          displayName: any(named: 'displayName'),
          password: any(named: 'password'),
          termsVersion: any(named: 'termsVersion'),
          idempotencyKey: any(named: 'idempotencyKey'),
        )).thenAnswer((call) async {
      _keys.add(call.namedArguments[#idempotencyKey] as String);
      return _registerFailures.isEmpty ? Ok(_account) : Err(_registerFailures.removeAt(0));
    });
    when(() => _repository.signInWithGoogle()).thenAnswer((_) async => const Ok(SignInCancelled()));
  });

  group('kiểm form trước khi gửi mã', () {
    testWidgets('nhãn và gợi ý của ô ở hai trang', (tester) async {
      await _open(tester, AuthPage.signup);
      expect(find.text('Email hoặc số điện thoại'), findsOneWidget);
      expect(find.text('Nhập email hoặc số điện thoại'), findsOneWidget);
      await _tap(tester, _toLogin);
      expect(find.text('Email hoặc số điện thoại'), findsOneWidget);
      expect(find.text('Nhập email hoặc số điện thoại'), findsOneWidget);
    });

    const wrong = {
      '': 'Nhập email hoặc số điện thoại.',
      '090123456': 'Số điện thoại không đúng định dạng.',
      '+14155550100': 'Hiện chỉ hỗ trợ số điện thoại Việt Nam.',
    };
    wrong.forEach((login, text) {
      testWidgets('ô "$login" báo "$text" ở đăng ký và đăng nhập', (tester) async {
        await _open(tester, AuthPage.signup);
        await _fill(tester, login: login);
        await _tap(tester, _create);
        expect(find.text(text), findsOneWidget);
        _neverSent();

        await _tap(tester, _toLogin);
        await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
        await _tap(tester, _signIn);
        expect(find.text(text), findsOneWidget);
        verifyNever(() => _repository.signInWithPhone(
            phoneNumber: any(named: 'phoneNumber'), password: any(named: 'password')));
      });
    });

    testWidgets('TC-T173-9 · mật khẩu 7 ký tự thì không gửi mã', (tester) async {
      await _open(tester, AuthPage.signup);
      await _fill(tester, password: '1234567');
      await _tap(tester, _create);
      expect(find.text(L10n.authPasswordShort), findsOneWidget);
      _neverSent();
    });

    testWidgets('TC-T173-9 · đọc điều khoản lỗi thì không gửi mã', (tester) async {
      when(() => _repository.fetchLegal()).thenAnswer((_) async => const Err(OfflineFailure()));
      await _open(tester, AuthPage.signup);
      await _fill(tester);
      await _tap(tester, _create);
      expect(find.text(L10n.retry), findsOneWidget);
      expect(find.byType(PhoneCodeScreen), findsNothing);
      _neverSent();
    });

    testWidgets('TC-T173-29 · tên 51 ký tự, mật khẩu 129 ký tự', (tester) async {
      await _open(tester, AuthPage.signup);
      await _fill(tester, name: 'a' * 51, password: 'b' * 129);
      await _tap(tester, _create);
      expect(find.text('Tên tối đa 50 ký tự.'), findsOneWidget);
      expect(find.text('Mật khẩu cần từ 8 đến 128 ký tự.'), findsOneWidget);
      _neverSent();
    });

    testWidgets('AC-T173-2 · email vẫn đi đường cũ, không gửi SMS', (tester) async {
      when(() => _repository.registerWithEmail(
            displayName: any(named: 'displayName'),
            email: any(named: 'email'),
            password: any(named: 'password'),
            termsVersion: any(named: 'termsVersion'),
          )).thenAnswer((_) async => Ok(testAccount()));
      await _open(tester, AuthPage.signup);
      await _fill(tester, name: 'a' * 51, login: 'an@example.com');
      await _tap(tester, _create);
      expect(_events, ['xác minh email']);
      _neverSent();
    });
  });

  group('gửi mã', () {
    testWidgets('đang gửi thì nút quay, ô khoá, không chuyển trang được', (tester) async {
      final pending = Completer<Result<PhoneCodeTicket>>();
      when(() => _repository.sendPhoneCode(any())).thenAnswer((_) => pending.future);
      await _open(tester, AuthPage.signup);
      await _fill(tester);
      await _tap(tester, _create);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField).at(1)).enabled, isFalse);
      await _tap(tester, _toLogin);
      expect(find.text(L10n.authSignupSub), findsOneWidget);

      pending.complete(const Err(OfflineFailure()));
      await _settle(tester);
      expect(find.text(L10n.retry), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField).at(1)).enabled, isNot(isFalse));
    });

    testWidgets('đang gửi thì không bỏ tích đồng ý được', (tester) async {
      final pending = Completer<Result<PhoneCodeTicket>>();
      when(() => _repository.sendPhoneCode(any())).thenAnswer((_) => pending.future);
      await _open(tester, AuthPage.signup);
      await _fill(tester);
      await _tap(tester, _create);
      await _tap(tester, find.byKey(const Key('consent')));
      pending.complete(const Err(ApiFailure(code: 'AUTH_PHONE_SEND_FAILED', messageVi: 'Chưa gửi được mã.')));
      await _settle(tester);

      // Ô vẫn đang tích: bấm lại thì gửi, không báo thiếu đồng ý.
      await _tap(tester, _create);
      expect(find.text(L10n.authConsentError), findsNothing);
      verify(() => _repository.sendPhoneCode(_phone)).called(2);
    });

    testWidgets('mất mạng rồi sửa form: Thử lại theo form hiện tại, không theo form cũ', (tester) async {
      when(() => _repository.sendPhoneCode(any())).thenAnswer((_) async => const Err(OfflineFailure()));
      await _open(tester, AuthPage.signup);
      await _fill(tester);
      await _tap(tester, _create);
      verify(() => _repository.sendPhoneCode(_phone)).called(1);

      await tester.enterText(find.byType(TextField).at(1), '0912345678');
      await _tap(tester, find.text(L10n.retry));
      verify(() => _repository.sendPhoneCode('+84912345678')).called(1);

      await _tap(tester, find.byKey(const Key('consent')));
      await _tap(tester, find.text(L10n.retry));
      expect(find.text(L10n.authConsentError), findsOneWidget);
      _neverSent();
    });

    testWidgets('mất mạng rồi bấm lại nút chính: "Thử lại" cũ không còn trên RD-71j', (tester) async {
      final sent = PhoneCodeTicket(
        phoneNumber: _phone,
        resendIn: const Duration(seconds: 60),
        codeSent: true,
        autoVerified: Completer<void>().future,
      );
      final results = <Result<PhoneCodeTicket>>[const Err(OfflineFailure()), Ok(sent)];
      when(() => _repository.sendPhoneCode(any())).thenAnswer((_) async => results.removeAt(0));
      await _open(tester, AuthPage.signup);
      await _fill(tester);
      await _tap(tester, _create);
      expect(find.text(L10n.retry), findsOneWidget);

      await _tap(tester, _create);
      await _settle(tester);
      expect(find.byType(PhoneCodeScreen), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('lỗi của số và lỗi chờ hiện dưới ô, lỗi khác hiện dưới nút', (tester) async {
      final errors = [
        const ApiFailure(code: 'AUTH_PHONE_INVALID_NUMBER', messageVi: 'Số điện thoại không đúng định dạng.'),
        const ApiFailure(code: 'AUTH_PHONE_CODE_WAIT', messageVi: 'Đợi 30 giây rồi lấy mã mới.'),
        const ApiFailure(code: 'AUTH_PHONE_SEND_FAILED', messageVi: 'Chưa gửi được mã. Vui lòng thử lại sau.'),
      ];
      final texts = [for (final error in errors) error.messageVi!];
      when(() => _repository.sendPhoneCode(any())).thenAnswer((_) async => Err(errors.removeAt(0)));
      await _open(tester, AuthPage.signup);
      await _fill(tester);

      for (final (index, text) in texts.indexed) {
        await _tap(tester, _create);
        expect(find.text(text), findsOneWidget);
        final below = tester.getTopLeft(find.text(text)).dy > tester.getBottomLeft(_create).dy;
        expect(below, index == 2, reason: text);
      }
      expect(find.byType(PhoneCodeScreen), findsNothing);
    });

    testWidgets('TC-T173-23 · quay lại rồi bấm lại cùng số: giữ ô đã nhập, đếm tiếp', (tester) async {
      await _open(tester, AuthPage.signup);
      await _fill(tester);
      await _tap(tester, _create);
      await _tap(tester, find.byIcon(Icons.arrow_back).last);

      expect(find.byType(PhoneCodeScreen), findsNothing);
      expect(_textAt(tester, 2), 'dulich2026');
      verifyNever(() => _repository.closeLocalSession());
      when(() => _repository.sendPhoneCode(_phone)).thenAnswer((_) async => Ok(PhoneCodeTicket(
            phoneNumber: _phone,
            resendIn: const Duration(seconds: 40),
            codeSent: true,
            autoVerified: Completer<void>().future,
          )));
      await _tap(tester, _create);
      expect(find.text('Gửi lại mã sau 40 giây'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '123456');
      await _settle(tester);
      expect(_events, ['tài khoản $_phone', 'vào app']);
    });
  });

  group('tạo tài khoản', () {
    testWidgets('TC-T173-10 · gửi mã, nhập đủ 6 số, vào app, không qua RD-72', (tester) async {
      await _open(tester, AuthPage.signup);
      await _fill(tester, login: '090 123 4567');
      await _tap(tester, _create);

      verify(() => _repository.sendPhoneCode(_phone)).called(1);
      expect(find.byType(PhoneCodeScreen), findsOneWidget);
      expect(find.textContaining('090 123 4567'), findsWidgets);

      await tester.enterText(find.byType(TextField), '123456');
      await _settle(tester);
      verify(() => _repository.verifyPhoneCode(_phone, smsCode: '123456')).called(1);
      verify(() => _repository.registerWithPhone(
            displayName: 'Hoài An',
            password: 'dulich2026',
            termsVersion: '2026-12',
            idempotencyKey: any(named: 'idempotencyKey'),
          )).called(1);
      expect(_events, ['tài khoản $_phone', 'vào app']);
      expect(find.byType(PhoneCodeScreen), findsNothing);
      verifyNever(() => _repository.closeLocalSession());
    });

    testWidgets('TC-T173-13 · 503 rồi Thử lại: không kiểm mã lần hai, cùng khoá', (tester) async {
      _registerFailures = [_unavailable, const OfflineFailure()];
      await _registerWithCode(tester);
      expect(find.text('Đã xác minh số 090 123 4567.'), findsOneWidget);
      await _tap(tester, find.widgetWithText(FilledButton, 'Thử lại'));
      await _tap(tester, find.widgetWithText(FilledButton, 'Thử lại'));

      verify(() => _repository.verifyPhoneCode(any(), smsCode: any(named: 'smsCode'))).called(1);
      expect(_keys, hasLength(3));
      expect(_keys.toSet(), hasLength(1));
      expect(_events, ['tài khoản $_phone', 'vào app']);
    });

    testWidgets('TC-T173-24 · Firebase xác minh ngay rồi 503: Thử lại chỉ tạo tài khoản', (tester) async {
      _registerFailures = [_unavailable];
      when(() => _repository.sendPhoneCode(any())).thenAnswer((_) async => Ok(PhoneCodeTicket(
            phoneNumber: _phone,
            resendIn: const Duration(seconds: 60),
            codeSent: false,
            autoVerified: Future<void>.value(),
          )));
      await _open(tester, AuthPage.signup);
      await _fill(tester);
      await _tap(tester, _create);
      await _settle(tester);
      expect(find.text('Đã xác minh số 090 123 4567.'), findsOneWidget);
      await _tap(tester, find.widgetWithText(FilledButton, 'Thử lại'));

      verify(() => _repository.verifyPhoneCode(_phone)).called(1);
      expect(_keys, hasLength(2));
      expect(_keys.toSet(), hasLength(1));
      expect(_events, ['tài khoản $_phone', 'vào app']);
    });

    testWidgets('rời RD-71j thì ẩn snackbar của màn đó', (tester) async {
      _registerFailures = [const OfflineFailure()];
      await _registerWithCode(tester);
      expect(find.byType(SnackBar), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.arrow_back).last);
      await _settle(tester);
      expect(find.byType(PhoneCodeScreen), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('quay ra từ trạng thái đã xác minh rồi vào lại: không gửi mã, khoá theo nội dung', (tester) async {
      _registerFailures = [_unavailable, _unavailable];
      await _registerWithCode(tester);
      await _tap(tester, find.byIcon(Icons.arrow_back).last);
      await _tap(tester, _create);
      await _tap(tester, find.byIcon(Icons.arrow_back).last);
      await tester.enterText(find.byType(TextField).at(0), 'Tên khác');
      await _tap(tester, _create);

      verify(() => _repository.sendPhoneCode(any())).called(1);
      expect(_keys[1], _keys[0]);
      expect(_keys[2], isNot(_keys[0]));
      expect(_events, ['tài khoản $_phone', 'vào app']);
    });

    testWidgets('TC-T173-14 · số đã có tài khoản: đóng phiên tạm, về Đăng nhập điền sẵn số', (tester) async {
      const text = 'Số này đã có tài khoản. Đăng nhập hoặc đặt lại mật khẩu.';
      _registerFailures = [const ApiFailure(code: 'ACCOUNT_PHONE_ALREADY_REGISTERED', messageVi: text)];
      await _registerWithCode(tester);

      expect(find.text(L10n.authLoginSub), findsOneWidget);
      expect(_textAt(tester, 0), '090 123 4567');
      expect(find.text(text), findsOneWidget);
      verify(() => _repository.closeLocalSession()).called(1);
      expect(_events, isEmpty);
    });

    for (final (label, unclear) in [
      ('503', _unavailable),
      ('đang xử lý', const ApiFailure(code: 'COMMON_IDEMPOTENCY_IN_PROGRESS', messageVi: 'Yêu cầu đang được xử lý.')),
    ]) {
      testWidgets('TC-T173-14 · trước đó có lần không rõ kết quả ($label) thì báo đã tạo', (tester) async {
        _registerFailures = [
          unclear,
          const ApiFailure(code: 'ACCOUNT_PHONE_ALREADY_REGISTERED', messageVi: 'Số này đã có tài khoản.'),
        ];
        await _registerWithCode(tester);
        await _tap(tester, find.widgetWithText(FilledButton, 'Thử lại'));

        expect(find.text(_created), findsOneWidget);
        expect(_textAt(tester, 0), '090 123 4567');
      });
    }

    testWidgets('TC-T173-25 · tạo xong mà không mở được phiên: về Đăng nhập, không gọi lại', (tester) async {
      _registerFailures = [const ApiFailure(code: 'AUTH_PHONE_SESSION_NOT_OPENED', messageVi: _created)];
      await _registerWithCode(tester);

      expect(find.text(_created), findsOneWidget);
      expect(_textAt(tester, 0), '090 123 4567');
      expect(_keys, hasLength(1));
      verify(() => _repository.closeLocalSession()).called(1);
    });

    testWidgets('TC-T173-15 · điều khoản đã đổi: bỏ tích, tích lại thì không gửi mã mới, khoá mới', (tester) async {
      await _leaveTemporarySession(tester);
      expect(find.text('Điều khoản đã được cập nhật.'), findsOneWidget);
      when(() => _repository.fetchLegal()).thenAnswer(
          (_) async => const Ok(LegalInfo(termsVersion: '2027-01', termsUrl: 't', privacyPolicyUrl: 'p')));
      await _tap(tester, _create);
      expect(_keys, hasLength(1), reason: 'ô đồng ý đã bỏ tích');

      await _tap(tester, find.byKey(const Key('consent')));
      await _tap(tester, _create);
      verify(() => _repository.sendPhoneCode(any())).called(1);
      expect(_keys, hasLength(2));
      expect(_keys[1], isNot(_keys[0]));
      expect(_events, ['tài khoản $_phone', 'vào app']);
    });

    testWidgets('TC-T173-26 · fieldErrors hiện dưới đúng ô', (tester) async {
      _registerFailures = [
        const ApiFailure(code: 'ACCOUNT_REGISTRATION_INVALID', messageVi: 'Thông tin chưa hợp lệ.', fieldErrors: [
          FieldError(field: 'password', code: 'x', messageVi: 'Lỗi mật khẩu.'),
          FieldError(field: 'displayName', code: 'x', messageVi: 'Lỗi tên.'),
          FieldError(field: 'consent.accepted', code: 'x', messageVi: 'Lỗi đồng ý.'),
        ]),
      ];
      await _registerWithCode(tester);

      expect(find.text(L10n.authSignupSub), findsOneWidget);
      for (final text in ['Lỗi mật khẩu.', 'Lỗi tên.', 'Lỗi đồng ý.']) {
        expect(find.text(text), findsOneWidget);
      }
      verifyNever(() => _repository.closeLocalSession());
    });

    testWidgets('máy chủ không nhận số: về RD-71b, câu dưới ô số', (tester) async {
      _registerFailures = [const ApiFailure(code: 'ACCOUNT_PHONE_NOT_SUPPORTED', messageVi: 'Số chưa hỗ trợ.')];
      await _registerWithCode(tester);
      expect(find.text(L10n.authSignupSub), findsOneWidget);
      expect(find.text('Số chưa hỗ trợ.'), findsOneWidget);
    });

    testWidgets('TC-T173-26 · token của lần xác minh hết hiệu lực: đóng phiên tạm, lần sau gửi mã mới', (tester) async {
      _registerFailures = [const UnauthenticatedFailure(code: 'AUTH_TOKEN_INVALID', messageVi: 'x')];
      await _registerWithCode(tester);

      expect(find.text(L10n.authSignupSub), findsOneWidget);
      expect(find.text('Lần xác minh đã hết hiệu lực. Hãy lấy mã mới.'), findsOneWidget);
      verify(() => _repository.closeLocalSession()).called(1);
      await _tap(tester, _create);
      verify(() => _repository.sendPhoneCode(_phone)).called(2);
    });
  });

  group('TC-T173-28 · đóng phiên tạm', () {
    testWidgets('đổi số: đóng xong mới gửi mã tới số mới', (tester) async {
      await _leaveTemporarySession(tester);
      final closing = Completer<Result<void>>();
      when(() => _repository.closeLocalSession()).thenAnswer((_) => closing.future);
      await tester.enterText(find.byType(TextField).at(1), '0912345678');
      await _tap(tester, find.byKey(const Key('consent')));
      await _tap(tester, _create);
      verifyNever(() => _repository.sendPhoneCode('+84912345678'));

      closing.complete(const Ok(null));
      await _settle(tester);
      verify(() => _repository.closeLocalSession()).called(1);
      verify(() => _repository.sendPhoneCode('+84912345678')).called(1);

      // Cùng tên và mật khẩu nhưng là tài khoản khác: khoá mới.
      await tester.enterText(find.byType(TextField), '123456');
      await _settle(tester);
      expect(_keys, hasLength(2));
      expect(_keys[1], isNot(_keys[0]));
    });

    testWidgets('đổi sang email: đóng xong mới tạo tài khoản email', (tester) async {
      when(() => _repository.registerWithEmail(
            displayName: any(named: 'displayName'),
            email: any(named: 'email'),
            password: any(named: 'password'),
            termsVersion: any(named: 'termsVersion'),
          )).thenAnswer((_) async => Ok(testAccount()));
      await _leaveTemporarySession(tester);
      await tester.enterText(find.byType(TextField).at(1), 'an@example.com');
      await _tap(tester, find.byKey(const Key('consent')));
      await _tap(tester, _create);

      verifyInOrder([
        () => _repository.closeLocalSession(),
        () => _repository.registerWithEmail(
              displayName: any(named: 'displayName'),
              email: 'an@example.com',
              password: any(named: 'password'),
              termsVersion: any(named: 'termsVersion'),
            ),
      ]);
      expect(_events, ['xác minh email']);
    });

    testWidgets('về màn chào rồi chọn Google: đóng đúng một lần, trước Google', (tester) async {
      await _leaveTemporarySession(tester);
      await _tap(tester, find.byIcon(Icons.arrow_back));
      await _tap(tester, find.text(L10n.authContinueGoogle));

      verifyInOrder([() => _repository.closeLocalSession(), () => _repository.signInWithGoogle()]);
      verifyNever(() => _repository.closeLocalSession());
    });

    testWidgets('sang Đăng nhập: khoá form tới khi đóng xong', (tester) async {
      await _leaveTemporarySession(tester);
      final closing = Completer<Result<void>>();
      when(() => _repository.closeLocalSession()).thenAnswer((_) => closing.future);
      await _tap(tester, _toLogin);
      await _tap(tester, _toLogin);
      expect(find.text(L10n.authSignupSub), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField).at(0)).enabled, isFalse);

      closing.complete(const Ok(null));
      await _settle(tester);
      expect(find.text(L10n.authLoginSub), findsOneWidget);
      verify(() => _repository.closeLocalSession()).called(1);
    });

    testWidgets('không có phiên tạm thì không gọi', (tester) async {
      await _open(tester, AuthPage.signup);
      await _tap(tester, _toLogin);
      expect(find.text(L10n.authLoginSub), findsOneWidget);
      verifyNever(() => _repository.closeLocalSession());
    });
  });

  group('TC-T173-16 · đăng nhập bằng số', () {
    Future<void> login(WidgetTester tester, Result<AuthAccount> result) async {
      when(() => _repository.signInWithPhone(phoneNumber: _phone, password: 'dulich2026')).thenAnswer((_) async => result);
      await _open(tester, AuthPage.login);
      await tester.enterText(find.byType(TextField).at(0), '090.123.4567');
      await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
      await _tap(tester, _signIn);
    }

    testWidgets('đúng thì vào app, không SMS, không đăng nhập email', (tester) async {
      await login(tester, Ok(_account));
      expect(_events, ['tài khoản $_phone', 'vào app']);
      _neverSent();
      verifyNever(() => _repository.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')));
    });

    const refused = {
      'AUTH_INVALID_CREDENTIALS': 'Số điện thoại hoặc mật khẩu chưa đúng.',
      'AUTH_SIGN_IN_LOCKED': 'Bạn nhập sai nhiều lần. Vui lòng thử lại sau 15 phút.',
    };
    refused.forEach((code, text) {
      testWidgets('$code báo dưới nút, không phải phiên hết hạn', (tester) async {
        await login(tester, Err(ApiFailure(code: code, messageVi: text)));
        expect(find.text(text), findsOneWidget);
        expect(tester.getTopLeft(find.text(text)).dy, greaterThan(tester.getBottomLeft(_signIn).dy));
        expect(find.text(L10n.authSessionExpired), findsNothing);
        expect(_events, isEmpty);
      });
    });

    testWidgets('số không được nhận thì báo dưới ô số', (tester) async {
      await login(tester, const Err(ApiFailure(code: 'ACCOUNT_PHONE_NOT_SUPPORTED', messageVi: 'Số chưa hỗ trợ.')));
      expect(tester.getTopLeft(find.text('Số chưa hỗ trợ.')).dy, lessThan(tester.getTopLeft(_signIn).dy));
    });

    testWidgets('mất mạng: snackbar, Thử lại gọi lại đăng nhập', (tester) async {
      await login(tester, const Err(OfflineFailure()));
      await tester.tap(find.text(L10n.retry));
      await _settle(tester);
      verify(() => _repository.signInWithPhone(phoneNumber: _phone, password: 'dulich2026')).called(2);
    });
  });

  group('TC-T175-29 · hết phiên', () {
    Future<void> expired(WidgetTester tester, {String? phone}) async {
      await tester.pumpWidget(authHost(AuthScreen(repository: _repository, sessionExpired: true, expiredPhone: phone)));
      await _settle(tester);
      expect(find.text(L10n.authSessionExpired), findsOneWidget);
      expect(find.text(L10n.authPhoneSignInAgain), findsNothing);
    }

    testWidgets('tài khoản số: ô điền sẵn số', (tester) async {
      await expired(tester, phone: _phone);
      expect(tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text, '090 123 4567');
    });

    testWidgets('tài khoản email: như trước, ô trống', (tester) async {
      await expired(tester);
      expect(tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text, isEmpty);
    });
  });
}
