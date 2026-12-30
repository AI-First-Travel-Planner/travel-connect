// TASK-173 · RD-71j Nhập mã xác minh: đếm 60 giây, kiểm mã, tự xác minh, việc sau khi đúng mã.
// Repository giả bằng mocktail; luồng đăng ký đầy đủ ở auth_screen_phone_test.dart.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/domain/identity_client.dart';
import 'package:travel_connect/features/auth/presentation/phone_code_screen.dart';

import '../../../support/auth_mocks.dart';

const _phone = '+84901234567';
const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';

late MockAuthRepository _repository;

/// Báo tự xác minh cho lần gửi đang hiện trên màn. Tạo khi dùng lần đầu để nằm trong đồng hồ giả của widget test.
Completer<void>? _autoOrNull;
Completer<void> get _auto => _autoOrNull ??= Completer<void>();
late int _verified;
late int _after;

/// Kết quả việc làm sau khi đúng mã, lấy lần lượt; hết thì thành công.
late List<Failure> _afterFailures;
Object? _popped;

PhoneCodeTicket _ticket({int seconds = 60, bool codeSent = true}) => PhoneCodeTicket(
      phoneNumber: _phone,
      resendIn: Duration(seconds: seconds),
      codeSent: codeSent,
      autoVerified: _auto.future,
    );

void _stubVerify(FutureOr<Result<void>> Function(String? code) answer) =>
    when(() => _repository.verifyPhoneCode(_phone, smsCode: any(named: 'smsCode')))
        .thenAnswer((call) async => answer(call.namedArguments[#smsCode] as String?));

Future<void> _open(WidgetTester tester, {PhoneCodeTicket? ticket, bool verified = false, TextScaler? scaler}) async {
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: scaler),
      child: child!,
    ),
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () async => _popped = await Navigator.of(context).push<bool>(MaterialPageRoute(
          builder: (_) => PhoneCodeScreen(
            phoneNumber: _phone,
            repository: _repository,
            ticket: verified ? null : ticket ?? _ticket(),
            onVerified: () => _verified++,
            afterVerified: () async {
              _after++;
              return _afterFailures.isEmpty ? null : _afterFailures.removeAt(0);
            },
            now: () => tester.binding.clock.now(),
          ),
        )),
        child: const Text('mở'),
      ),
    ),
  ));
  await tester.tap(find.text('mở'));
  await _settle(tester);
}

/// Đủ cho màn trượt xong. Không dùng `pumpAndSettle`: nó chạy theo đồng hồ đếm ngược.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

FilledButton _main(WidgetTester tester) => tester.widget<FilledButton>(find.byType(FilledButton));

TextField _field(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField));

Future<void> _enter(WidgetTester tester, String code) async {
  await tester.enterText(find.byType(TextField), code);
  await _settle(tester);
}

void main() {
  setUp(() {
    _repository = MockAuthRepository();
    _autoOrNull = null;
    _verified = 0;
    _after = 0;
    _afterFailures = [];
    _popped = 'chưa đóng';
    _stubVerify((_) => const Ok(null));
  });

  testWidgets('hiện tiêu đề, đủ số vừa nhập, ô mã bàn phím số nhận gợi ý mã', (tester) async {
    await _open(tester);

    expect(find.text('Nhập mã xác minh'), findsOneWidget);
    expect(find.text('Mã gồm 6 số đã gửi tới 090 123 4567.'), findsOneWidget);
    expect(find.text('Mã xác minh'), findsOneWidget);
    final field = _field(tester);
    expect(field.keyboardType, TextInputType.number);
    expect(field.autofillHints, contains(AutofillHints.oneTimeCode));
    await tester.enterText(find.byType(TextField), '12a34');
    expect(field.controller!.text, '1234');
  });

  testWidgets('đủ 6 số tự xác nhận một lần rồi làm việc tiếp và đóng màn', (tester) async {
    await _open(tester);
    await _enter(tester, '123456');
    await _settle(tester);

    verify(() => _repository.verifyPhoneCode(_phone, smsCode: '123456')).called(1);
    expect(_verified, 1);
    expect(_after, 1);
    expect(_popped, isTrue);
    expect(find.byType(PhoneCodeScreen), findsNothing);
  });

  testWidgets('chưa đủ 6 số mà bấm Xác nhận thì báo, không gọi Firebase', (tester) async {
    await _open(tester);
    await _enter(tester, '12345');
    await tester.tap(find.text('Xác nhận'));
    await _settle(tester);

    expect(find.text('Nhập đủ 6 số.'), findsOneWidget);
    verifyNever(() => _repository.verifyPhoneCode(any(), smsCode: any(named: 'smsCode')));
  });

  testWidgets('TC-T173-11 · gửi lại mã khoá đủ 60 giây, bấm xong đếm lại', (tester) async {
    when(() => _repository.sendPhoneCode(_phone)).thenAnswer((_) async => Ok(_ticket()));
    await _open(tester);
    TextButton resend(String text) =>
        tester.widget<TextButton>(find.ancestor(of: find.text(text), matching: find.byType(TextButton)));

    expect(resend('Gửi lại mã sau 60 giây').onPressed, isNull);
    // `_open` đã qua 400 ms.
    await tester.pump(const Duration(seconds: 59));
    expect(resend('Gửi lại mã sau 1 giây').onPressed, isNull);
    await tester.pump(const Duration(seconds: 1));
    expect(resend('Gửi lại mã').onPressed, isNotNull);

    await tester.tap(find.text('Gửi lại mã'));
    await tester.pump();
    verify(() => _repository.sendPhoneCode(_phone)).called(1);
    expect(resend('Gửi lại mã sau 60 giây').onPressed, isNull);
  });

  testWidgets('mở lại giữa chừng thì đếm tiếp số giây còn lại', (tester) async {
    await _open(tester, ticket: _ticket(seconds: 40));
    expect(find.text('Gửi lại mã sau 40 giây'), findsOneWidget);
  });

  testWidgets('đếm ngược không đổi nhãn đọc màn hình', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester);
    expect(find.bySemanticsLabel('Gửi lại mã'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('sau 60 giây')), findsNothing);
    handle.dispose();
  });

  testWidgets('TC-T173-12 · mã sai, mã hết hạn báo dưới ô, sửa thì mất câu báo', (tester) async {
    const wrong = 'Mã chưa đúng. Kiểm tra lại tin nhắn.';
    const expired = 'Mã đã hết hạn. Hãy gửi lại mã.';
    _stubVerify((code) => Err(ApiFailure(code: 'x', messageVi: code == '111111' ? wrong : expired)));
    await _open(tester);

    await _enter(tester, '111111');
    expect(find.text(wrong), findsOneWidget);
    await _enter(tester, '11111');
    expect(find.text(wrong), findsNothing);
    await _enter(tester, '222222');
    expect(find.text(expired), findsOneWidget);
    expect(_after, 0);
    expect(_field(tester).enabled, isNot(isFalse));
  });

  testWidgets('TC-T173-12 · mất mạng khi kiểm mã: snackbar, Thử lại kiểm lại đúng mã đó', (tester) async {
    var calls = 0;
    _stubVerify((_) => ++calls == 1 ? const Err(OfflineFailure()) : const Ok(null));
    await _open(tester);
    await _enter(tester, '123456');

    expect(find.text(_offline), findsOneWidget);
    await _settle(tester);
    await tester.tap(find.text('Thử lại'));
    await _settle(tester);
    await _settle(tester);

    verify(() => _repository.verifyPhoneCode(_phone, smsCode: '123456')).called(2);
    expect(_popped, isTrue);
  });

  testWidgets('gửi lại lỗi: báo dưới ô mã; mất mạng thì snackbar có Thử lại', (tester) async {
    var calls = 0;
    when(() => _repository.sendPhoneCode(_phone)).thenAnswer((_) async => switch (++calls) {
          1 => const Err(ApiFailure(code: 'x', messageVi: 'Bạn đã yêu cầu quá nhiều mã. Vui lòng thử lại sau.')),
          2 => const Err(OfflineFailure()),
          _ => Ok(_ticket()),
        });
    await _open(tester, ticket: _ticket(seconds: 0));

    await tester.tap(find.text('Gửi lại mã'));
    await _settle(tester);
    expect(find.text('Bạn đã yêu cầu quá nhiều mã. Vui lòng thử lại sau.'), findsOneWidget);
    await tester.tap(find.text('Gửi lại mã'));
    await _settle(tester);
    expect(find.text(_offline), findsOneWidget);
    await _settle(tester);
    await tester.tap(find.text('Thử lại'));
    await _settle(tester);
    expect(calls, 3);
    expect(find.textContaining('Gửi lại mã sau'), findsOneWidget);
  });

  group('sau khi đúng mã', () {
    testWidgets('đang chạy thì ô mã và nút quay lại khoá, kể cả nút của máy', (tester) async {
      final pending = Completer<Result<void>>();
      _stubVerify((_) => pending.future);
      await _open(tester);
      await _enter(tester, '123456');

      expect(_field(tester).enabled, isFalse);
      expect(_main(tester).onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.arrow_back)).onPressed, isNull);
      await tester.binding.handlePopRoute();
      // Hai nhịp: đủ cho màn trượt hẳn ra nếu nút của máy không bị khoá.
      await _settle(tester);
      await _settle(tester);
      expect(find.byType(PhoneCodeScreen), findsOneWidget);

      pending.complete(const Ok(null));
      await _settle(tester);
      await _settle(tester);
      expect(find.byType(PhoneCodeScreen), findsNothing);
    });

    testWidgets('TC-T173-13 · việc sau lỗi: đã xác minh, Thử lại chỉ chạy lại việc đó', (tester) async {
      _afterFailures = [const ServerFailure(code: 'COMMON_SERVICE_UNAVAILABLE', messageVi: 'Dịch vụ tạm gián đoạn.')];
      await _open(tester);
      await _enter(tester, '123456');
      await _settle(tester);

      expect(find.text('Đã xác minh số 090 123 4567.'), findsOneWidget);
      expect(find.text('Dịch vụ tạm gián đoạn.'), findsOneWidget);
      expect(find.textContaining('Gửi lại mã'), findsNothing);
      expect(_field(tester).enabled, isFalse);
      expect(find.text('Xác nhận'), findsNothing);

      await tester.tap(find.text('Thử lại'));
      await _settle(tester);
      await _settle(tester);
      verify(() => _repository.verifyPhoneCode(_phone, smsCode: '123456')).called(1);
      expect(_verified, 1);
      expect(_after, 2);
      expect(_popped, isTrue);
    });

    testWidgets('lỗi không có câu của máy chủ thì hiện câu lỗi chung', (tester) async {
      _afterFailures = [const NetworkFailure()];
      await _open(tester);
      await _enter(tester, '123456');
      await _settle(tester);
      expect(find.text('Chưa thực hiện được. Vui lòng thử lại.'), findsOneWidget);
    });

    testWidgets('mở với số đã xác minh: làm thẳng việc sau, không kiểm mã', (tester) async {
      _afterFailures = [const OfflineFailure()];
      await _open(tester, verified: true);

      expect(_after, 1);
      expect(find.text('Đã xác minh số 090 123 4567.'), findsOneWidget);
      expect(find.text(_offline), findsOneWidget);
      verifyNever(() => _repository.verifyPhoneCode(any(), smsCode: any(named: 'smsCode')));
    });
  });

  group('máy tự xác minh', () {
    testWidgets('báo về khi màn đang mở thì tự kiểm, không cần nhập', (tester) async {
      await _open(tester);
      _auto.complete();
      await _settle(tester);
      await _settle(tester);

      verify(() => _repository.verifyPhoneCode(_phone)).called(1);
      expect(_popped, isTrue);
    });

    testWidgets('chỉ sang trạng thái đã xác minh sau khi Firebase nhận mã', (tester) async {
      final pending = Completer<Result<void>>();
      _stubVerify((_) => pending.future);
      _auto.complete();
      await _open(tester, ticket: _ticket(codeSent: false));

      expect(find.textContaining('Đã xác minh số'), findsNothing);
      expect(_verified, 0);
      pending.complete(const Ok(null));
      await _settle(tester);
      expect(_verified, 1);
      await _settle(tester);
    });

    testWidgets('TC-T173-24 · mất mạng thì Thử lại chạy lại đúng bước kiểm', (tester) async {
      var calls = 0;
      _stubVerify((_) => ++calls == 1 ? const Err(OfflineFailure()) : const Ok(null));
      _auto.complete();
      await _open(tester, ticket: _ticket(codeSent: false));
      await _settle(tester);

      await tester.tap(find.text('Thử lại'));
      await _settle(tester);
      await _settle(tester);
      verify(() => _repository.verifyPhoneCode(_phone)).called(2);
      expect(_popped, isTrue);
    });

    testWidgets('TC-T173-24 · lỗi khác: ô mã mở lại, chưa có mã thì khoá Xác nhận chờ gửi lại', (tester) async {
      _stubVerify((_) => const Err(ApiFailure(code: 'x', messageVi: 'Chưa kiểm được mã. Vui lòng thử lại.')));
      _auto.complete();
      await _open(tester, ticket: _ticket(codeSent: false));

      expect(find.text('Chưa kiểm được mã. Vui lòng thử lại.'), findsOneWidget);
      expect(_field(tester).enabled, isNot(isFalse));
      expect(_main(tester).onPressed, isNull);
      expect(_main(tester).style!.backgroundColor!.resolve({WidgetState.disabled}), AppColors.surfaceVariant);
      expect(_main(tester).style!.foregroundColor!.resolve({WidgetState.disabled}), AppColors.textMuted);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.textContaining('Gửi lại mã sau'), findsOneWidget);
    });

    testWidgets('báo về lúc đang kiểm mã nhập tay thì không kiểm chồng', (tester) async {
      final pending = Completer<Result<void>>();
      _stubVerify((_) => pending.future);
      await _open(tester);
      await _enter(tester, '123456');
      _auto.complete();
      await _settle(tester);
      pending.complete(const Ok(null));
      await _settle(tester);
      await _settle(tester);

      verify(() => _repository.verifyPhoneCode(_phone, smsCode: '123456')).called(1);
      verifyNever(() => _repository.verifyPhoneCode(_phone));
      expect(_after, 1);
    });

    testWidgets('mã nhập tay sai mà máy đã tự đọc được mã thì kiểm tiếp bằng mã đó', (tester) async {
      final pending = Completer<Result<void>>();
      _stubVerify((code) => code == null ? const Ok(null) : pending.future);
      await _open(tester);
      await _enter(tester, '111111');
      _auto.complete();
      await _settle(tester);
      pending.complete(const Err(ApiFailure(code: 'x', messageVi: 'Mã chưa đúng.')));
      await _settle(tester);
      await _settle(tester);

      expect(_popped, isTrue);
    });

    testWidgets('tự đọc được mã lúc đang gửi lại: gửi lại lỗi thì kiểm bằng mã đó', (tester) async {
      final resend = Completer<Result<PhoneCodeTicket>>();
      when(() => _repository.sendPhoneCode(_phone)).thenAnswer((_) => resend.future);
      await _open(tester, ticket: _ticket(seconds: 0));
      await tester.tap(find.text('Gửi lại mã'));
      await _settle(tester);
      _auto.complete();
      await _settle(tester);
      verifyNever(() => _repository.verifyPhoneCode(_phone));

      resend.complete(const Err(ApiFailure(code: 'x', messageVi: 'Bạn đã yêu cầu quá nhiều mã.')));
      await _settle(tester);
      await _settle(tester);
      verify(() => _repository.verifyPhoneCode(_phone)).called(1);
      expect(_popped, isTrue);
    });

    testWidgets('đã gửi lại xong thì bỏ tin tự xác minh của lần gửi cũ', (tester) async {
      when(() => _repository.sendPhoneCode(_phone)).thenAnswer((_) async => Ok(PhoneCodeTicket(
            phoneNumber: _phone,
            resendIn: const Duration(seconds: 60),
            codeSent: true,
            autoVerified: Completer<void>().future,
          )));
      await _open(tester, ticket: _ticket(seconds: 0));
      await tester.tap(find.text('Gửi lại mã'));
      await _settle(tester);
      _auto.complete();
      await _settle(tester);

      verifyNever(() => _repository.verifyPhoneCode(any(), smsCode: any(named: 'smsCode')));
      expect(find.byType(PhoneCodeScreen), findsOneWidget);
    });

    testWidgets('TC-T173-21 · báo về khi màn đang đóng hoặc đã đóng thì bỏ', (tester) async {
      await _open(tester);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(PhoneCodeScreen), findsOneWidget, reason: 'màn còn đang trượt ra');
      _auto.complete();
      await _settle(tester);

      expect(find.byType(PhoneCodeScreen), findsNothing);
      verifyNever(() => _repository.verifyPhoneCode(any(), smsCode: any(named: 'smsCode')));
      expect(_popped, isNull);
    });
  });

  testWidgets('TC-T173-17 · chữ 130% trên máy 360 × 640 không tràn, nút cao từ 48', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _open(tester, scaler: const TextScaler.linear(1.3));

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(FilledButton)).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(find.widgetWithText(TextButton, 'Gửi lại mã sau 60 giây')).height, greaterThanOrEqualTo(48));
  });
}
