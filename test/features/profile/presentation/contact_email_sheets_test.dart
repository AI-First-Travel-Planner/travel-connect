// TASK-175 · RD-39r đến RD-39y: tấm Thêm, Đổi, tấm xem và hộp thoại Gỡ email liên hệ. Phần giữ phiên ở
// test/app/contact_email_session_test.dart.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/account_scope.dart';
import 'package:travel_connect/core/design_system/app_palette_host.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations_vi.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/profile/presentation/sheets/contact_email_sheets.dart';

const _old = 'cu@example.com';
const _new = 'moi@example.com';
final _long = '${'a' * 242}@example.com';
final _l = AppLocalizationsVi();

class _Actions extends ChangeNotifier implements ContactEmailActions {
  @override
  String? email;
  @override
  bool verified = false;
  @override
  bool applicable = true;
  @override
  bool verificationNotSent = false;
  @override
  bool needsSession = false;
  @override
  int renewals = 0;
  @override
  bool? lastVerificationSent;

  final calls = <String>[];
  Completer<ContactEmailOutcome>? gate;
  ContactEmailOutcome? answer;

  Future<ContactEmailOutcome> _run(String call, ContactEmailOutcome Function() done) async {
    calls.add(call);
    final outcome = await gate?.future ?? answer ?? done();
    notifyListeners();
    return outcome;
  }

  /// Lần gọi kế tiếp lưu được, với [sent].
  bool? sent = true;

  @override
  Future<ContactEmailOutcome> save(String email) => _run('save $email', () {
        this.email = email;
        verificationNotSent = sent == false;
        return ContactEmailDone(email: email, verificationSent: sent);
      });

  @override
  Future<ContactEmailOutcome> remove() => _run('remove', () {
        email = null;
        return const ContactEmailDone(email: null, verificationSent: null);
      });

  @override
  Future<ContactEmailOutcome> resendVerification() => _run('resend', () {
        verificationNotSent = false;
        return ContactEmailDone(email: email, verificationSent: true);
      });

  @override
  void formClosed() => calls.add('closed');

  @override
  void settingsOpened() {}

  List<String> get requests => calls.where((call) => call != 'closed').toList();
}

late _Actions _actions;

/// Câu tấm trả về cho Cài đặt; `'chưa đóng'` khi còn mở.
String? _message;

Future<void> _open(WidgetTester tester, {bool dark = false}) async {
  _message = 'chưa đóng';
  await tester.pumpWidget(AppPaletteHost(
    brightness: dark ? Brightness.dark : Brightness.light,
    child: MaterialApp(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => _message = await showContactEmail(context, _actions),
            child: const Text('mở'),
          ),
        ),
      ),
    ),
  ));
  await _tap(tester, find.text('mở'));
}

Future<void> _beat(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder, warnIfMissed: false);
  await _beat(tester);
}

Finder get _field => find.byKey(const Key('contact-email-field'));
Finder get _sheet => find.byType(BottomSheet);
Finder _button(String label) => find.widgetWithText(AppButton, label);

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(_field, text);
  await tester.pump();
}

bool _enabled(WidgetTester tester, String label) => tester.widget<AppButton>(_button(label)).onPressed != null;

ContactEmailFailed _failed(String code, String text, {bool server = false}) => ContactEmailFailed(
      server ? ServerFailure(code: code, messageVi: text) : ApiFailure(code: code, messageVi: text),
    );

/// [finder] nằm ngay trên nút [label].
void _expectAbove(WidgetTester tester, Finder finder, String label) =>
    expect(tester.getBottomLeft(finder).dy, lessThanOrEqualTo(tester.getTopLeft(_button(label)).dy));

void main() {
  setUp(() => _actions = _Actions());

  group('TC-T175-6 · ô email', () {
    testWidgets('trống thì khoá nút; sai dạng thì báo dưới ô, không gọi máy chủ; gõ lại thì hết', (tester) async {
      await _open(tester);
      expect(find.text(L10n.contactEmailAddTitle), findsOneWidget);
      expect(_enabled(tester, L10n.contactEmailSave), isFalse);
      await _type(tester, 'an@');
      await _tap(tester, _button(L10n.contactEmailSave));
      expect(find.text('Email không đúng định dạng.'), findsOneWidget);
      expect(_actions.requests, isEmpty);
      await _type(tester, 'an@e');
      expect(find.text('Email không đúng định dạng.'), findsNothing);
    });

    testWidgets('chỉ nhận 254 ký tự', (tester) async {
      await _open(tester);
      await _type(tester, 'x$_long');
      expect(tester.widget<TextField>(_field).controller!.text, hasLength(254));
    });

    testWidgets('đổi mà giữ nguyên, kể cả khác hoa thường: khoá nút, trừ khi đang cần phiên mới', (tester) async {
      _actions.email = _old;
      await _open(tester);
      await _tap(tester, find.text(L10n.contactEmailChange));
      expect(find.text(L10n.contactEmailChangeTitle), findsOneWidget);
      expect(tester.widget<TextField>(_field).controller!.text, _old);
      expect(_enabled(tester, L10n.contactEmailSave), isFalse);
      await _type(tester, _old.toUpperCase());
      expect(_enabled(tester, L10n.contactEmailSave), isFalse);
      _actions
        ..needsSession = true
        ..notifyListeners();
      await tester.pump();
      expect(_enabled(tester, L10n.contactEmailSave), isTrue);
    });
  });

  group('TC-T175-7 · lưu xong', () {
    for (final (sent, message) in [(true, 'Đã gửi email xác minh tới $_new.'), (null, 'Đã lưu email liên hệ')]) {
      testWidgets('verificationEmailSent = $sent: đóng tấm và báo', (tester) async {
        _actions.sent = sent;
        await _open(tester);
        await _type(tester, ' $_new ');
        await _tap(tester, _button(L10n.contactEmailSave));
        expect(_sheet, findsNothing);
        expect(_message, message);
        expect(_actions.calls, ['save $_new', 'closed']);
      });
    }

    testWidgets('false: sang tấm xem có câu cảnh báo, đóng mở lại vẫn còn, gửi lại được thì mất', (tester) async {
      _actions.sent = false;
      await _open(tester);
      await _type(tester, _new);
      await _tap(tester, _button(L10n.contactEmailSave));
      expect(find.text(_new), findsOneWidget);
      expect(find.text(L10n.contactEmailNotSent), findsOneWidget);
      expect(find.text(L10n.contactEmailVerifyGuide), findsNothing);
      await _tap(tester, find.byIcon(Icons.close));
      expect(_message, isNull);

      await _tap(tester, find.text('mở'));
      expect(find.text(L10n.contactEmailNotSent), findsOneWidget);
      await _tap(tester, _button(L10n.authResendVerification));
      expect(_message, _l.authVerificationResentTo(_new));
      await _tap(tester, find.text('mở'));
      expect(find.text(L10n.contactEmailNotSent), findsNothing);
      expect(find.text(L10n.contactEmailVerifyGuide), findsOneWidget);
    });
  });

  testWidgets('TC-T175-8 · email của người khác: lỗi dưới ô, tấm còn mở, gõ lại thì hết', (tester) async {
    const text = 'Email này đã được dùng cho tài khoản khác.';
    _actions
      ..email = _old
      ..answer = _failed('ACCOUNT_CONTACT_EMAIL_IN_USE', text);
    await _open(tester);
    await _tap(tester, find.text(L10n.contactEmailChange));
    await _type(tester, _new);
    await _tap(tester, _button(L10n.contactEmailSave));
    expect(find.text(text), findsOneWidget);
    expect(tester.getTopLeft(find.text(text)).dy, lessThan(tester.getTopLeft(find.text(L10n.contactEmailOtherDevices)).dy));
    expect(_actions.email, _old);
    await _type(tester, 'moi2@example.com');
    expect(find.text(text), findsNothing);
  });

  group('TC-T175-9 · đang chạy thì không đóng được', () {
    Future<void> locked(WidgetTester tester, {required String busyLabel, required Finder surface}) async {
      expect(find.text(busyLabel), findsOneWidget);
      final requests = _actions.requests.length;
      await _tap(tester, _button(busyLabel));
      await _tap(tester, find.byIcon(Icons.close).last);
      await tester.tapAt(const Offset(5, 5));
      await _beat(tester);
      await tester.binding.handlePopRoute();
      await _beat(tester);
      if (_sheet.evaluate().isNotEmpty) {
        await tester.drag(_sheet, const Offset(0, 500), warnIfMissed: false);
        await _beat(tester);
      }
      expect(surface, findsOneWidget);
      expect(find.text(busyLabel), findsOneWidget);
      expect(_actions.requests, hasLength(requests));
    }

    testWidgets('lưu', (tester) async {
      _actions.gate = Completer();
      await _open(tester);
      await _type(tester, _new);
      await _tap(tester, _button(L10n.contactEmailSave));
      await locked(tester, busyLabel: L10n.contactEmailSaving, surface: _field);
    });

    testWidgets('gửi lại', (tester) async {
      _actions
        ..email = _old
        ..gate = Completer();
      await _open(tester);
      await _tap(tester, _button(L10n.authResendVerification));
      await locked(tester, busyLabel: L10n.authSending, surface: _sheet);
    });

    testWidgets('gỡ', (tester) async {
      _actions
        ..email = _old
        ..gate = Completer();
      await _open(tester);
      await _tap(tester, find.text(L10n.contactEmailRemove));
      await _tap(tester, _button(L10n.contactEmailRemoveConfirm));
      expect(_enabled(tester, L10n.cancel), isFalse);
      await locked(tester, busyLabel: L10n.contactEmailRemoving, surface: find.byType(AlertDialog));
    });
  });

  group('TC-T175-10 · gỡ', () {
    Future<void> ask(WidgetTester tester) async {
      _actions.email = _old;
      await _open(tester);
      await _tap(tester, find.text(L10n.contactEmailRemove));
      expect(find.text('Gỡ email liên hệ?'), findsOneWidget);
      expect(find.textContaining('$_old sẽ không còn trong tài khoản.'), findsOneWidget);
    }

    testWidgets('Huỷ: không gọi, còn tấm xem', (tester) async {
      await ask(tester);
      await _tap(tester, _button(L10n.cancel));
      expect(_actions.requests, isEmpty);
      expect(find.byType(AlertDialog), findsNothing);
      expect(_sheet, findsOneWidget);
    });

    testWidgets('gỡ được: đóng cả hộp thoại và tấm xem', (tester) async {
      await ask(tester);
      await _tap(tester, _button(L10n.contactEmailRemoveConfirm));
      expect(find.byType(AlertDialog), findsNothing);
      expect(_sheet, findsNothing);
      expect(_message, 'Đã gỡ email liên hệ');
    });

    testWidgets('mất mạng: hộp thoại còn mở, câu mất mạng trên nút, bấm lại được', (tester) async {
      await ask(tester);
      _actions.answer = const ContactEmailFailed(OfflineFailure());
      await _tap(tester, _button(L10n.contactEmailRemoveConfirm));
      expect(find.byType(AlertDialog), findsOneWidget);
      _expectAbove(tester, find.text(_l.stateOfflineMessage), L10n.contactEmailRemoveConfirm);
      expect(_enabled(tester, L10n.contactEmailRemoveConfirm), isTrue);
    });
  });

  group('TC-T175-11 · gửi lại thư', () {
    Future<void> resend(WidgetTester tester, [ContactEmailOutcome? answer]) async {
      _actions
        ..email = _old
        ..answer = answer;
      await _open(tester);
      await _tap(tester, _button(L10n.authResendVerification));
    }

    testWidgets('202', (tester) async {
      await resend(tester);
      expect(_sheet, findsNothing);
      expect(_message, 'Đã gửi lại email xác minh tới $_old.');
    });

    for (final (code, text, server) in [
      ('COMMON_RATE_LIMITED', 'Bạn thao tác quá nhanh, vui lòng thử lại sau.', false),
      ('ACCOUNT_EMAIL_SEND_FAILED', 'Chưa gửi được email, vui lòng thử lại.', true),
    ]) {
      testWidgets('$code: câu lỗi ngay trên nút, tấm còn mở', (tester) async {
        await resend(tester, _failed(code, text, server: server));
        _expectAbove(tester, find.text(text), L10n.authResendVerification);
        expect(_sheet, findsOneWidget);
      });
    }

    for (final (code, text) in [
      ('ACCOUNT_EMAIL_ALREADY_VERIFIED', 'Email đã được xác minh.'),
      ('ACCOUNT_CONTACT_EMAIL_NOT_SET', 'Bạn chưa thêm email liên hệ.'),
      ('ACCOUNT_CONTACT_EMAIL_NOT_APPLICABLE', 'Tài khoản này dùng email đăng nhập, không cần email liên hệ.'),
    ]) {
      testWidgets('$code: đóng tấm và báo', (tester) async {
        await resend(tester, _failed(code, text));
        expect(_sheet, findsNothing);
        expect(_message, text);
      });
    }

    testWidgets('đã xác minh: không có câu hướng dẫn và nút gửi lại', (tester) async {
      _actions
        ..email = _old
        ..verified = true;
      await _open(tester);
      expect(find.text(L10n.settingsVerified), findsOneWidget);
      expect(_button(L10n.authResendVerification), findsNothing);
      expect(find.text(L10n.contactEmailVerifyGuide), findsNothing);
    });
  });

  for (final dark in [false, true]) {
    group('TC-T175-27 · 360 × 640, cỡ chữ 130%, giao diện ${dark ? 'tối' : 'sáng'}', () {
      void small(WidgetTester tester, {double keyboard = 0}) {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      }

      void fits(WidgetTester tester, String label, {double bottom = 640}) {
        expect(tester.takeException(), isNull);
        final rect = tester.getRect(_button(label));
        expect(rect.height, greaterThanOrEqualTo(48));
        expect(rect.bottom, lessThanOrEqualTo(bottom));
        expect(rect.top, greaterThanOrEqualTo(0));
      }

      testWidgets('tấm nhập có bàn phím và lỗi', (tester) async {
        small(tester, keyboard: 280);
        _actions.answer = const ContactEmailFailed(OfflineFailure());
        await _open(tester, dark: dark);
        await _type(tester, _long);
        fits(tester, L10n.contactEmailSave, bottom: 360);
        await _tap(tester, _button(L10n.contactEmailSave));
        expect(find.text(_l.stateOfflineMessage), findsOneWidget);
        fits(tester, L10n.contactEmailSave, bottom: 360);
      });

      testWidgets('tấm xem và hộp thoại với email dài', (tester) async {
        small(tester);
        _actions.email = _long;
        await _open(tester, dark: dark);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(_button(L10n.authResendVerification));
        await _beat(tester);
        fits(tester, L10n.authResendVerification);
        expect(tester.getSize(find.text(_long)).height, greaterThan(40), reason: 'xuống dòng, không cắt');
        await tester.ensureVisible(find.text(L10n.contactEmailRemove));
        await _beat(tester);
        await _tap(tester, find.text(L10n.contactEmailRemove));
        fits(tester, L10n.contactEmailRemoveConfirm);
      });
    });
  }

  testWidgets('TC-T175-28 · lỗi trên nút và chữ "Đang lưu…" là vùng tự đọc', (tester) async {
    Finder live(String text) => find.ancestor(
          of: find.text(text),
          matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.liveRegion == true),
        );
    final gate = _actions.gate = Completer();
    await _open(tester);
    await _type(tester, _new);
    await _tap(tester, _button(L10n.contactEmailSave));
    expect(live(L10n.contactEmailSaving), findsOneWidget);
    gate.complete(const ContactEmailFailed(OfflineFailure()));
    await _beat(tester);
    expect(live(_l.stateOfflineMessage), findsOneWidget);
  });
}
