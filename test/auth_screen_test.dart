import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';

Widget _host({
  AuthPage initial = AuthPage.welcome,
  VoidCallback? onGoogle,
  VoidCallback? onForgot,
  ValueChanged<String>? onVerify,
}) =>
    MaterialApp(
      theme: AppTheme.light(),
      home: AuthScreen(
        initialPage: initial,
        onGoogle: onGoogle ?? () {},
        onForgotPassword: onForgot,
        onVerifyEmail: onVerify,
      ),
    );

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pump();
}

Future<void> _fillSignup(
  WidgetTester tester, {
  String username = 'Hoài An',
  String email = 'hoaian@example.com',
  String password = 'dulich2026',
  String? confirm,
  bool consent = true,
}) async {
  await tester.enterText(find.byType(TextField).at(0), username);
  await tester.enterText(find.byType(TextField).at(1), email);
  await tester.enterText(find.byType(TextField).at(2), password);
  await tester.enterText(find.byType(TextField).at(3), confirm ?? password);
  if (consent) {
    await tester.ensureVisible(find.byKey(const Key('consent')));
    await tester.tap(find.byKey(const Key('consent')));
  }
  await tester.pump();
}

void main() {
  testWidgets('màn chào có Google, đăng ký email, chuyển đăng nhập', (tester) async {
    var google = 0;
    await tester.pumpWidget(_host(onGoogle: () => google++));

    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    expect(find.text(L10n.authContinueGoogle), findsOneWidget);
    expect(find.text(L10n.authSignupEmail), findsOneWidget);

    await tester.tap(find.text(L10n.authContinueGoogle));
    expect(google, 1);

    await tester.tap(find.text(L10n.authSignupEmail));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authSignupSub), findsOneWidget);
    expect(find.text(L10n.authUsername), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text(L10n.authLogin));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authLoginSub), findsOneWidget);
  });

  testWidgets('đăng ký hợp lệ gọi callback xác minh email', (tester) async {
    String? verified;
    await tester.pumpWidget(_host(initial: AuthPage.signup, onVerify: (email) => verified = email));

    await _fillSignup(tester);
    await _tapVisible(tester, find.text(L10n.authCreateAccount));

    expect(verified, 'hoaian@example.com');
  });

  testWidgets('thiếu tên người dùng báo lỗi', (tester) async {
    var verified = 0;
    await tester.pumpWidget(_host(initial: AuthPage.signup, onVerify: (_) => verified++));

    await _fillSignup(tester, username: '');
    await _tapVisible(tester, find.text(L10n.authCreateAccount));

    expect(find.text(L10n.authUsernameRequired), findsOneWidget);
    expect(verified, 0);
  });

  testWidgets('email sai định dạng báo lỗi', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.signup));

    await _fillSignup(tester, email: 'hoaian@');
    await _tapVisible(tester, find.text(L10n.authCreateAccount));

    expect(find.text(L10n.authEmailInvalid), findsOneWidget);
  });

  testWidgets('mật khẩu ngắn hơn 8 ký tự báo lỗi', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.signup));

    await _fillSignup(tester, password: '1234', confirm: '1234');
    await _tapVisible(tester, find.text(L10n.authCreateAccount));

    expect(find.text(L10n.authPasswordShort), findsOneWidget);
  });

  testWidgets('xác nhận mật khẩu không trùng báo lỗi', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.signup));

    await _fillSignup(tester, confirm: 'khac12345');
    await _tapVisible(tester, find.text(L10n.authCreateAccount));

    expect(find.text(L10n.authConfirmMismatch), findsOneWidget);
  });

  testWidgets('chưa đồng ý điều khoản báo lỗi', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.signup));

    await _fillSignup(tester, consent: false);
    await _tapVisible(tester, find.text(L10n.authCreateAccount));

    expect(find.text(L10n.authConsentError), findsOneWidget);
  });

  testWidgets('ô nhập có placeholder, giữ label phía trên', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.signup));

    String hintAt(int i) => tester.widget<TextField>(find.byType(TextField).at(i)).decoration!.hintText!;

    expect(hintAt(0), L10n.authUsernameHint);
    expect(hintAt(1), L10n.authEmailHint);
    expect(hintAt(2), L10n.authPasswordHint);
    expect(hintAt(3), L10n.authConfirmPasswordHint);
    expect(find.text(L10n.authUsername), findsOneWidget);
    expect(find.text(L10n.authConfirmPassword), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Hoài An');
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text, 'Hoài An');
    expect(hintAt(0), L10n.authUsernameHint);
  });

  testWidgets('đăng nhập có placeholder riêng cho email', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.login));

    String hintAt(int i) => tester.widget<TextField>(find.byType(TextField).at(i)).decoration!.hintText!;

    expect(hintAt(0), L10n.authLoginEmailHint);
    expect(hintAt(1), L10n.authPasswordHint);
  });

  testWidgets('màn lỗi giữ nội dung đã nhập, trường trống vẫn có placeholder', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.signup));

    await tester.enterText(find.byType(TextField).at(0), 'Hoài An');
    await tester.enterText(find.byType(TextField).at(1), 'hoaian@');
    await _tapVisible(tester, find.text(L10n.authCreateAccount));

    expect(find.text('Hoài An'), findsOneWidget);
    expect(find.text('hoaian@'), findsOneWidget);
    expect(find.text(L10n.authEmailInvalid), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField).at(2)).controller!.text, isEmpty);
    expect(tester.widget<TextField>(find.byType(TextField).at(3)).controller!.text, isEmpty);
    expect(tester.widget<TextField>(find.byType(TextField).at(2)).decoration!.hintText, L10n.authPasswordHint);
    expect(tester.widget<TextField>(find.byType(TextField).at(3)).decoration!.hintText, L10n.authConfirmPasswordHint);
  });

  testWidgets('hiện/ẩn mật khẩu đổi trạng thái', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.signup));

    expect(find.byTooltip(L10n.authShowPassword), findsNWidgets(2));
    await tester.tap(find.byTooltip(L10n.authShowPassword).first);
    await tester.pump();
    expect(find.byTooltip(L10n.authHidePassword), findsOneWidget);
  });

  testWidgets('đăng nhập thiếu trường báo lỗi, đủ trường báo sai tài khoản', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.login));

    await _tapVisible(tester, find.widgetWithText(FilledButton, L10n.authLogin));
    expect(find.text(L10n.authEmailRequired), findsOneWidget);
    expect(find.text(L10n.authPasswordRequired), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'hoaian@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'matkhau123');
    await _tapVisible(tester, find.widgetWithText(FilledButton, L10n.authLogin));
    expect(find.text(L10n.authWrongCredentials), findsOneWidget);
  });

  testWidgets('đăng nhập có nút Google và không có trường tên/xác nhận', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.login));

    expect(find.text(L10n.authContinueGoogle), findsOneWidget);
    expect(find.text(L10n.authUsername), findsNothing);
    expect(find.text(L10n.authConfirmPassword), findsNothing);
  });

  testWidgets('quên mật khẩu gọi callback', (tester) async {
    var forgot = 0;
    await tester.pumpWidget(_host(initial: AuthPage.login, onForgot: () => forgot++));

    await tester.tap(find.text(L10n.authForgot));
    expect(forgot, 1);
  });
}
