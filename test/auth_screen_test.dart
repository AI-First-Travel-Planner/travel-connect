import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/features/auth/data/account_service.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';
import 'package:travel_connect/features/auth/presentation/widgets/google_button.dart';

Widget _host({
  AuthPage initial = AuthPage.welcome,
  LocalAccountService? service,
  bool sessionExpired = false,
  VoidCallback? onGoogle,
  VoidCallback? onForgot,
  ValueChanged<String>? onVerify,
}) =>
    MaterialApp(
      theme: AppTheme.light(),
      home: AuthScreen(
        initialPage: initial,
        service: service,
        sessionExpired: sessionExpired,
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
    await tester.pumpWidget(_host());

    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    expect(find.text(L10n.authContinueGoogle), findsOneWidget);
    expect(find.text(L10n.authSignupEmail), findsOneWidget);

    await tester.tap(find.text(L10n.authContinueGoogle));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authGooglePickTitle), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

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

  group('RD-71 artboard e: sai mật khẩu 5 lần', () {
    testWidgets('sai 5 lần thì khoá nút Đăng nhập và hiện đếm ngược', (tester) async {
      var now = DateTime(2026, 12, 19, 10);
      final service = LocalAccountService(latency: Duration.zero, clock: () => now);
      var loggedIn = 0;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: AuthScreen(initialPage: AuthPage.login, service: service, onLogin: () => loggedIn++),
      ));

      for (var i = 0; i < 5; i++) {
        await tester.enterText(find.byType(TextField).at(0), 'hoaian@example.com');
        await tester.enterText(find.byType(TextField).at(1), 'sai-mat-khau');
        await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
        await tester.pump();
      }

      expect(loggedIn, 0);
      expect(find.text(L10n.authLocked), findsOneWidget);
      expect(find.text(L10n.authLockRemaining('15:00')), findsOneWidget);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, L10n.authLogin)).onPressed, isNull);

      now = now.add(const Duration(minutes: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(L10n.authLockRemaining('14:00')), findsOneWidget);

      now = now.add(const Duration(minutes: 14));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(L10n.authLocked), findsNothing);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, L10n.authLogin)).onPressed, isNotNull);
    });

    testWidgets('đăng nhập đúng thì vào app, đếm lại từ đầu', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      var loggedIn = 0;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: AuthScreen(initialPage: AuthPage.login, service: service, onLogin: () => loggedIn++),
      ));

      for (var i = 0; i < 2; i++) {
        await tester.enterText(find.byType(TextField).at(0), 'hoaian@example.com');
        await tester.enterText(find.byType(TextField).at(1), 'sai');
        await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
        await tester.pump();
      }
      expect(service.attemptsLeft('hoaian@example.com'), 3);

      await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
      await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
      await tester.pump();
      expect(loggedIn, 1);
      expect(service.attemptsLeft('hoaian@example.com'), 5);
    });
  });

  group('RD-71 artboard f: phiên đăng nhập hết hạn', () {
    testWidgets('hiện lời nhắc, ẩn nút quay lại, bấm Đăng nhập lại thì đóng nhắc', (tester) async {
      await tester.pumpWidget(_host(initial: AuthPage.login, sessionExpired: true));

      expect(find.text(L10n.authSessionExpired), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsNothing);

      await tester.tap(find.text(L10n.authLoginAgain));
      await tester.pump();
      expect(find.text(L10n.authSessionExpired), findsNothing);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });
  });

  group('RD-71 artboard g, h: Google', () {
    testWidgets('nút Google dùng ảnh logo thật, không vẽ vector', (tester) async {
      await tester.pumpWidget(_host());
      final image = tester.widget<Image>(find.descendant(of: find.byType(GoogleButton), matching: find.byType(Image)).first);
      expect((image.image as AssetImage).assetName, 'assets/images/gg_logo.png');
      expect(image.width, 20);
      expect(image.height, 20);
      expect(image.fit, BoxFit.contain);
      expect(image.filterQuality, FilterQuality.high);
      expect(find.descendant(of: find.byType(GoogleButton), matching: find.byWidgetPredicate((w) => w is CustomPaint && w.painter != null)), findsNothing);
    });

    for (final size in const [Size(360, 800), Size(393, 852), Size(400, 650), Size(430, 932)]) {
      testWidgets('nút Google không tràn ở ${size.width.toInt()}×${size.height.toInt()}, chữ 130%', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(_host());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(GoogleButton), findsWidgets);
      });
    }

    testWidgets('nút Google đọc rõ ở giao diện tối', (tester) async {
      await tester.pumpWidget(MaterialApp(theme: AppTheme.dark(), home: AuthScreen(initialPage: AuthPage.welcome)));
      await tester.pumpAndSettle();
      final image = tester.widget<Image>(find.descendant(of: find.byType(GoogleButton), matching: find.byType(Image)).first);
      expect((image.image as AssetImage).assetName, 'assets/images/gg_logo.png');
      expect(tester.takeException(), isNull);
    });

    testWidgets('nút Google mở tấm chọn tài khoản có hai tài khoản', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      await tester.pumpWidget(_host(service: service));

      await tester.tap(find.text(L10n.authContinueGoogle).first);
      await tester.pumpAndSettle();

      expect(find.text(L10n.authGooglePickTitle), findsOneWidget);
      expect(find.text('Hoài An'), findsOneWidget);
      expect(find.text('Nguyễn An'), findsOneWidget);
      expect(find.text('an.nguyen@example.com'), findsOneWidget);
    });

    testWidgets('chọn tài khoản đã có thì đăng nhập luôn', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      var google = 0;
      await tester.pumpWidget(_host(service: service, onGoogle: () => google++));

      await tester.tap(find.text(L10n.authContinueGoogle).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('google-an.nguyen@example.com')));
      await tester.pumpAndSettle();

      expect(google, 1);
    });

    testWidgets('chọn tài khoản chưa có thì sang màn hoàn tất, cần đồng ý điều khoản', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      var google = 0;
      await tester.pumpWidget(_host(service: service, onGoogle: () => google++));

      await tester.tap(find.text(L10n.authContinueGoogle).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('google-minh.tran@example.com')));
      await tester.pumpAndSettle();
      expect(find.text(L10n.authGoogleConsentTitle), findsOneWidget);

      await tester.ensureVisible(find.text(L10n.authCreateAccount));
      await tester.tap(find.text(L10n.authCreateAccount));
      await tester.pump();
      expect(find.text(L10n.authConsentError), findsOneWidget);
      expect(google, 0);

      await tester.ensureVisible(find.byKey(const Key('google-consent')));
      await tester.tap(find.byKey(const Key('google-consent')));
      await tester.ensureVisible(find.text(L10n.authCreateAccount));
      await tester.tap(find.text(L10n.authCreateAccount));
      await tester.pump();
      expect(google, 1);
    });

    testWidgets('huỷ ở màn hoàn tất thì quay lại màn chào, không báo lỗi', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      await tester.pumpWidget(_host(service: service));

      await tester.tap(find.text(L10n.authContinueGoogle).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('google-minh.tran@example.com')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(L10n.authCancel));
      await tester.tap(find.text(L10n.authCancel));
      await tester.pumpAndSettle();

      expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    });
  });

  group('RD-71 khung màn và chữ lớn', () {
    for (final size in const [Size(360, 800), Size(393, 852), Size(400, 650), Size(430, 932)]) {
      testWidgets('${size.width.toInt()}×${size.height.toInt()}, chữ 130%, bàn phím: không tràn', (tester) async {
        tester.view.devicePixelRatio = 3;
        tester.view.physicalSize = size * 3;
        tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
        addTearDown(tester.view.reset);
        final service = LocalAccountService(latency: Duration.zero);

        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: AuthScreen(initialPage: AuthPage.login, service: service, sessionExpired: true),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: AuthScreen(initialPage: AuthPage.login, service: service),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        tester.view.viewInsets = FakeViewPadding.zero;
        await tester.pumpAndSettle();
        for (var i = 0; i < 5; i++) {
          await tester.enterText(find.byType(TextField).at(0), 'hoaian@example.com');
          await tester.enterText(find.byType(TextField).at(1), 'sai');
          await tester.ensureVisible(find.widgetWithText(FilledButton, L10n.authLogin));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
          await tester.pumpAndSettle();
        }
        expect(find.text(L10n.authLocked), findsOneWidget);
        expect(tester.takeException(), isNull);

        tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
        await tester.pumpAndSettle();
        expect(find.text(L10n.authLocked), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(find.text(L10n.authContinueGoogle).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(L10n.authContinueGoogle).first);
        await tester.pumpAndSettle();
        expect(find.text(L10n.authGooglePickTitle), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
