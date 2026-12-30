// TASK-174 · RD-72j Đặt mật khẩu mới: kiểm ô, gọi máy chủ, đóng phiên tạm khi rời màn.
// Luồng từ RD-72e ở forgot_password_screen_test.dart, vào app ở test/app/phone_session_test.dart.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/domain/auth_repository.dart';
import 'package:travel_connect/features/auth/presentation/new_password_screen.dart';

import '../../../support/auth_mocks.dart';

const _phone = '+84901234567';
const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
const _unavailable = ServerFailure(code: 'COMMON_SERVICE_UNAVAILABLE', messageVi: 'Dịch vụ tạm thời gián đoạn, vui lòng thử lại.');
const _revoked = UnauthenticatedFailure(code: 'AUTH_SESSION_REVOKED');
const _inProgress = ApiFailure(
  code: 'COMMON_IDEMPOTENCY_IN_PROGRESS',
  messageVi: 'Yêu cầu trước đang được xử lý, vui lòng chờ.',
);

late MockAuthRepository _repository;

/// Kết quả §2.13 lấy lần lượt; hết thì thành công. [_sent] là mật khẩu và khoá của từng lần gọi.
late List<Failure> _failures;
late List<(String, String)> _sent;
Object? _popped;

Future<void> _open(WidgetTester tester, {TextScaler scaler = TextScaler.noScaling}) async {
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: scaler),
      child: child!,
    ),
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () async => _popped = await Navigator.of(context).push<NewPasswordOutcome>(MaterialPageRoute(
          builder: (_) => NewPasswordScreen(phoneNumber: _phone, repository: _repository),
        )),
        child: const Text('mở'),
      ),
    ),
  ));
  await tester.tap(find.text('mở'));
  await tester.pumpAndSettle();
}

Finder get _save => find.byType(FilledButton);

Future<void> _submit(WidgetTester tester, String password, [String? again]) async {
  await tester.enterText(find.byType(TextField).at(0), password);
  await tester.enterText(find.byType(TextField).at(1), again ?? password);
  await tester.ensureVisible(_save);
  await tester.pumpAndSettle();
  await tester.tap(_save);
  await tester.pumpAndSettle();
}

Future<void> _retry(WidgetTester tester) async {
  await tester.tap(find.text(L10n.retry));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    _repository = MockAuthRepository();
    _failures = [];
    _sent = [];
    _popped = 'chưa đóng';
    when(() => _repository.resetPasswordWithPhone(
          newPassword: any(named: 'newPassword'),
          idempotencyKey: any(named: 'idempotencyKey'),
        )).thenAnswer((call) async {
      _sent.add((call.namedArguments[#newPassword] as String, call.namedArguments[#idempotencyKey] as String));
      return _failures.isEmpty
          ? Ok(testAccount(methods: const [SignInMethod.phonePassword]))
          : Err(_failures.removeAt(0));
    });
  });

  testWidgets('hiện tiêu đề, số đủ, hai ô che chữ, nút mắt mở ô đầu', (tester) async {
    await _open(tester);

    expect(find.text('Đặt mật khẩu mới'), findsOneWidget);
    expect(find.text('Cho tài khoản 090 123 4567.'), findsOneWidget);
    expect(find.text('Mật khẩu mới'), findsOneWidget);
    expect(find.text('Nhập lại mật khẩu mới'), findsOneWidget);
    expect(find.text('Tối thiểu 8 ký tự.'), findsOneWidget);
    expect(find.text('Lưu mật khẩu mới'), findsOneWidget);
    bool obscured(int index) => tester.widget<TextField>(find.byType(TextField).at(index)).obscureText;
    expect([obscured(0), obscured(1)], [true, true]);
    await tester.tap(find.byTooltip(L10n.authShowPassword));
    await tester.pump();
    expect(obscured(0), isFalse);
  });

  group('TC-T174-4 · kiểm trên máy, không gọi máy chủ', () {
    for (final (label, password, again, errors) in [
      ('hai ô trống', '', '', ['Nhập mật khẩu mới.', 'Nhập lại mật khẩu mới.']),
      ('7 ký tự', 'a' * 7, 'a' * 7, ['Mật khẩu cần tối thiểu 8 ký tự.']),
      ('129 ký tự', 'a' * 129, 'a' * 129, ['Mật khẩu cần từ 8 đến 128 ký tự.']),
      ('hai ô khác nhau', 'dulich2026', 'dulich2027', ['Hai mật khẩu chưa giống nhau.']),
    ]) {
      testWidgets(label, (tester) async {
        await _open(tester);
        await _submit(tester, password, again);

        for (final error in errors) {
          expect(find.text(error), findsOneWidget);
        }
        expect(_sent, isEmpty);
        expect(find.byType(NewPasswordScreen), findsOneWidget);
      });
    }

    testWidgets('sửa ô thì mất câu báo của ô đó', (tester) async {
      await _open(tester);
      await _submit(tester, 'a' * 7);
      await tester.enterText(find.byType(TextField).at(0), 'a' * 8);
      await tester.pump();
      expect(find.text('Mật khẩu cần tối thiểu 8 ký tự.'), findsNothing);
    });
  });

  testWidgets('TC-T174-5 · 503 rồi Thử lại: cùng khoá, đóng màn báo đã lưu, giữ phiên vừa mở', (tester) async {
    _failures = [_unavailable];
    await _open(tester);
    await _submit(tester, 'dulich2026');
    expect(find.text(_unavailable.messageVi!), findsOneWidget);
    await _retry(tester);

    expect(_sent, hasLength(2));
    expect(_sent[0], _sent[1]);
    expect(_sent[0].$1, 'dulich2026');
    expect(_popped, NewPasswordOutcome.saved);
    verifyNever(() => _repository.closeLocalSession());
  });

  testWidgets('đổi mật khẩu sau khi lỗi thì khoá mới', (tester) async {
    _failures = [_unavailable];
    await _open(tester);
    await _submit(tester, 'dulich2026');
    await _submit(tester, 'dulich2027');

    expect(_sent.map((s) => s.$1), ['dulich2026', 'dulich2027']);
    expect(_sent[1].$2, isNot(_sent[0].$2));
  });

  testWidgets('sửa ô sau khi lỗi rồi bấm Thử lại: theo ô hiện tại', (tester) async {
    _failures = [const OfflineFailure()];
    await _open(tester);
    await _submit(tester, 'dulich2026');
    await tester.enterText(find.byType(TextField).at(0), 'ngan');
    await tester.pump();
    await _retry(tester);

    expect(find.text('Mật khẩu cần tối thiểu 8 ký tự.'), findsOneWidget);
    expect(_sent, hasLength(1));
  });

  testWidgets('mất mạng, quá giờ, 409: ở lại, báo đúng câu kèm Thử lại', (tester) async {
    _failures = [const OfflineFailure(), const NetworkFailure(), _inProgress];
    await _open(tester);
    await _submit(tester, 'dulich2026');
    expect(find.text(_offline), findsOneWidget);
    await _retry(tester);
    expect(find.text('Chưa thực hiện được. Vui lòng thử lại.'), findsOneWidget);
    await _retry(tester);
    expect(find.text(_inProgress.messageVi!), findsOneWidget);
    await _retry(tester);
    expect(_popped, NewPasswordOutcome.saved);
    expect(_sent.map((s) => s.$2).toSet(), hasLength(1));
  });

  testWidgets('máy chủ chê mật khẩu: câu dưới ô Mật khẩu mới', (tester) async {
    _failures = [
      const ApiFailure(
        code: 'ACCOUNT_REGISTRATION_INVALID',
        messageVi: 'Thông tin đăng ký chưa hợp lệ.',
        fieldErrors: [FieldError(field: 'newPassword', code: 'SIZE', messageVi: 'Mật khẩu cần từ 8 đến 128 ký tự.')],
      ),
    ];
    await _open(tester);
    await _submit(tester, 'dulich2026');

    expect(find.text('Mật khẩu cần từ 8 đến 128 ký tự.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(NewPasswordScreen), findsOneWidget);
  });

  group('rời màn thì đóng phiên tạm trước', () {
    for (final (label, failures, outcome) in [
      ('TC-T174-6 · số chưa có tài khoản', [const ApiFailure(code: 'ACCOUNT_NOT_REGISTERED', messageVi: 'x')], NewPasswordOutcome.notRegistered),
      ('TC-T174-7 · lần đầu 401', [_revoked], NewPasswordOutcome.verificationExpired),
      ('TC-T174-7 · mất mạng rồi 401', [const OfflineFailure(), _revoked], NewPasswordOutcome.unclear),
      ('TC-T174-7 · 503 rồi 401', [_unavailable, _revoked], NewPasswordOutcome.unclear),
      ('TC-T174-7 · quá giờ, 409, rồi 401', [const NetworkFailure(), _inProgress, _revoked], NewPasswordOutcome.unclear),
      ('TC-T174-11 · 200 mà không mở được phiên', [const ApiFailure(code: AuthRepository.phoneSessionNotOpened)], NewPasswordOutcome.unclear),
    ]) {
      testWidgets(label, (tester) async {
        final retries = failures.length - 1;
        _failures = [...failures];
        await _open(tester);
        await _submit(tester, 'dulich2026');
        for (var i = 0; i < retries; i++) {
          await _retry(tester);
        }

        expect(_popped, outcome);
        verify(() => _repository.closeLocalSession()).called(1);
        expect(find.byType(NewPasswordScreen), findsNothing);
      });
    }

    for (final (label, byDevice) in [('nút trên màn', false), ('nút của máy', true)]) {
      testWidgets('TC-T174-12 · quay lại bằng $label: đóng phiên một lần, chờ xong mới rời', (tester) async {
        final closing = Completer<Result<void>>();
        when(() => _repository.closeLocalSession()).thenAnswer((_) => closing.future);
        await _open(tester);
        Future<void> back() async {
          byDevice ? await tester.binding.handlePopRoute() : await tester.tap(find.byIcon(Icons.arrow_back));
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
        }

        await back();
        await back();
        expect(find.byType(NewPasswordScreen), findsOneWidget);
        closing.complete(const Ok(null));
        await tester.pumpAndSettle();

        expect(find.byType(NewPasswordScreen), findsNothing);
        expect(_popped, isNull);
        verify(() => _repository.closeLocalSession()).called(1);
      });
    }
  });

  testWidgets('chạm quay lại hai lần trong một khung hình: chỉ đóng màn này, đóng phiên một lần', (tester) async {
    final closing = Completer<Result<void>>();
    when(() => _repository.closeLocalSession()).thenAnswer((_) => closing.future);
    await _open(tester);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.tap(find.byIcon(Icons.arrow_back));
    closing.complete(const Ok(null));
    await tester.pumpAndSettle();

    expect(find.text('mở'), findsOneWidget);
    verify(() => _repository.closeLocalSession()).called(1);
  });

  testWidgets('đang lưu: nút quay, ô và lối quay lại khoá, kể cả nút của máy', (tester) async {
    final pending = Completer<Result<AuthAccount>>();
    when(() => _repository.resetPasswordWithPhone(
          newPassword: any(named: 'newPassword'),
          idempotencyKey: any(named: 'idempotencyKey'),
        )).thenAnswer((_) => pending.future);
    await _open(tester);
    await tester.enterText(find.byType(TextField).at(0), 'dulich2026');
    await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
    await tester.tap(_save);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField).at(0)).enabled, isFalse);
    expect(tester.widget<TextField>(find.byType(TextField).at(1)).enabled, isFalse);
    expect(tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.arrow_back)).onPressed, isNull);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(NewPasswordScreen), findsOneWidget);
    verifyNever(() => _repository.closeLocalSession());

    pending.complete(Ok(testAccount()));
    await tester.pumpAndSettle();
    expect(_popped, NewPasswordOutcome.saved);
  });

  testWidgets('TC-T174-8 · chữ 130% trên máy 360 × 640 không tràn, nút cao từ 48', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await _open(tester, scaler: const TextScaler.linear(1.3));
    await _submit(tester, '', '');

    expect(tester.takeException(), isNull);
    expect(tester.getSize(_save).height, greaterThanOrEqualTo(48));
  });
}
