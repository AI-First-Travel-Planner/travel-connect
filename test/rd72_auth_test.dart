import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/features/auth/data/account_scope.dart';
import 'package:travel_connect/features/auth/data/account_service.dart';
import 'package:travel_connect/features/auth/data/deep_link_service.dart';
import 'package:travel_connect/features/auth/presentation/email_link_screen.dart';
import 'package:travel_connect/features/auth/presentation/forgot_password_screen.dart';
import 'package:travel_connect/features/auth/presentation/unverified_email_screen.dart';
import 'package:travel_connect/features/auth/presentation/verify_email_screen.dart';
import 'package:travel_connect/features/auth/presentation/widgets/verify_banner.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

Widget _host(Widget child) => MaterialApp(theme: AppTheme.light(), home: child);

Widget _scoped(Widget child, {LaunchStore? launch, LocalAccountService? accounts, AppState? state, bool dark = false}) {
  final store = launch ?? LaunchStore();
  final appState = state ?? AppState();
  return AppScope(
    state: appState,
    child: LaunchScope(
      store: store,
      child: AccountScope(
        service: accounts ?? LocalAccountService(latency: Duration.zero),
        child: MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          home: child,
        ),
      ),
    ),
  );
}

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
      String? opened;
      await tester.pumpWidget(_host(ForgotPasswordScreen(service: service, onUnverified: (email) => opened = email)));

      await tester.enterText(find.byType(TextField), 'minh@example.com');
      await _tapVisible(tester, find.text(L10n.authSendLink));
      expect(find.text(L10n.authUnverifiedReset), findsOneWidget);

      await _tapVisible(tester, find.text(L10n.authReviewVerifyMail));
      expect(opened, 'minh@example.com');
    });

    testWidgets('gửi liên kết thành công hiện trạng thái đã gửi', (tester) async {
      final service = LocalAccountService(latency: Duration.zero);
      EmailDeepLink? opened;
      await tester.pumpWidget(_host(ForgotPasswordScreen(service: service, onOpenLink: (link) => opened = link)));

      await tester.enterText(find.byType(TextField), 'hoaian@example.com');
      await _tapVisible(tester, find.text(L10n.authSendLink));
      expect(find.text(L10n.authLinkSent), findsOneWidget);
      expect(find.text(L10n.authBackToLogin), findsWidgets);

      await _tapVisible(tester, find.byKey(const Key('open-reset-link')));
      expect(opened?.kind, EmailLinkKind.reset);
      expect(service.resetLinkValid(opened!.token), isTrue);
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

    testWidgets('dải nhắc ẩn khi đã xác minh hoặc đăng nhập Google', (tester) async {
      await tester.pumpWidget(_scoped(const Scaffold(body: VerifyEmailBanner()), launch: LaunchStore(email: 'minh@example.com', verified: true)));
      await tester.pumpAndSettle();
      expect(find.text(L10n.settingsVerifyBanner), findsNothing);

      await tester.pumpWidget(_scoped(const Scaffold(body: VerifyEmailBanner()), launch: LaunchStore(email: 'an.nguyen@example.com', verified: false, google: true)));
      await tester.pumpAndSettle();
      expect(find.text(L10n.settingsVerifyBanner), findsNothing);

      await tester.pumpWidget(_scoped(const Scaffold(body: VerifyEmailBanner()), launch: LaunchStore(email: 'minh@example.com')));
      await tester.pumpAndSettle();
      expect(find.text(L10n.settingsVerifyBanner), findsOneWidget);
    });

    testWidgets('dải nhắc ở danh sách chuyến đi: gửi lại email qua service', (tester) async {
      final accounts = LocalAccountService(latency: Duration.zero);
      final launch = LaunchStore(email: 'minh@example.com');
      final state = AppState();
      await tester.pumpWidget(_scoped(const TripsScreen(), launch: launch, accounts: accounts, state: state));

      expect(find.text(L10n.settingsVerifyBanner), findsOneWidget);
      await _tapVisible(tester, find.byKey(const Key('verify-banner-resend')));
      expect(find.text(L10n.authResendSuccess), findsOneWidget);
      expect(accounts.verificationToken('minh@example.com'), isNotNull);

      accounts.nextSend = SendOutcome.failed;
      await _tapVisible(tester, find.byKey(const Key('verify-banner-resend')));
      expect(find.text(L10n.authResendFailed), findsOneWidget);
    });

    testWidgets('dải nhắc ở danh sách chuyến đi không overflow ở các khung và chữ 130%, cả giao diện tối', (tester) async {
      for (final size in const [Size(360, 800), Size(400, 650), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final state = AppState();
        await tester.pumpWidget(_scoped(const TripsScreen(), launch: LaunchStore(email: 'minh@example.com'), state: state, dark: true));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size 130%');
        expect(find.text(L10n.settingsVerifyBanner), findsOneWidget);
      }
    });
  });

  group('nối liên kết sâu vào ứng dụng', () {
    testWidgets('mở liên kết xác minh khi khởi động vào màn "Đã xác minh email"', (tester) async {
      final accounts = LocalAccountService(latency: Duration.zero);
      final token = accounts.issueVerification('minh@example.com');
      final channel = const MethodChannel('travel_connect/deep_link');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (call) async => call.method == 'getInitialLink' ? 'travelconnect://auth/verify?token=$token' : null,
      );
      addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

      await tester.pumpWidget(TravelConnectApp(launch: LaunchStore(onboarded: true), accounts: accounts));
      await tester.pumpAndSettle();

      expect(find.byType(EmailLinkScreen), findsOneWidget);
      expect(find.text(L10n.authEmailVerifiedTitle), findsOneWidget);
      expect(accounts.account('minh@example.com')!.verified, isTrue);

      await _tapVisible(tester, find.text(L10n.authBackToLogin));
      expect(find.byType(EmailLinkScreen), findsNothing);
      expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    });

    testWidgets('mở liên kết đặt lại mật khẩu hiện form đặt mật khẩu mới rồi báo xong', (tester) async {
      final accounts = LocalAccountService(latency: Duration.zero);
      await accounts.requestPasswordReset('hoaian@example.com');
      final token = accounts.resetToken('hoaian@example.com')!;
      final channel = const MethodChannel('travel_connect/deep_link');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (call) async => call.method == 'getInitialLink' ? 'travelconnect://auth/reset?token=$token' : null,
      );
      addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

      await tester.pumpWidget(TravelConnectApp(launch: LaunchStore(onboarded: true), accounts: accounts));
      await tester.pumpAndSettle();

      expect(find.text(L10n.authPasswordResetTitle), findsOneWidget);
      await tester.enterText(find.byKey(const Key('new-password')), 'dalat2027');
      await tester.enterText(find.byKey(const Key('confirm-password')), 'dalat2027');
      await _tapVisible(tester, find.text(L10n.authSavePassword));

      expect(find.text(L10n.authPasswordDoneTitle), findsOneWidget);
      expect(accounts.account('hoaian@example.com')!.password, 'dalat2027');
    });

    testWidgets('quên mật khẩu với email chưa xác minh mở UnverifiedEmailScreen', (tester) async {
      final accounts = LocalAccountService(latency: Duration.zero);
      accounts.issueVerification('minh@example.com');
      await tester.pumpWidget(TravelConnectApp(launch: LaunchStore(onboarded: true), accounts: accounts));
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.text(L10n.authLogin));
      await _tapVisible(tester, find.text(L10n.authForgot));
      await tester.enterText(find.byType(TextField).first, 'minh@example.com');
      await _tapVisible(tester, find.text(L10n.authSendLink));
      expect(find.text(L10n.authUnverifiedReset), findsOneWidget);

      await _tapVisible(tester, find.text(L10n.authReviewVerifyMail));
      expect(find.byType(UnverifiedEmailScreen), findsOneWidget);
      expect(find.text(L10n.authUnverifiedBanner('minh@example.com')), findsOneWidget);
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

    test('trên web đọc liên kết từ tham số URL', () async {
      final service = LocalAccountService(latency: Duration.zero);
      final token = service.issueVerification('minh@example.com');
      final link = EmailDeepLink.parse('travelconnect://auth/reset?token=$token');
      expect(link?.kind, EmailLinkKind.reset);

      final channel = const MethodChannel('travel_connect/deep_link');
      final received = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        received.add(call);
        return call.method == 'getInitialLink' ? 'travelconnect://auth/verify?token=$token' : null;
      });
      addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

      final deep = DeepLinkService(channel: channel);
      addTearDown(deep.dispose);
      final initial = await deep.initialLink();
      expect(initial?.kind, EmailLinkKind.verify);
      expect(initial?.token, token);
    });

    test('liên kết mở tới khi ứng dụng đang chạy được chuyển vào luồng', () async {
      final token = LocalAccountService(latency: Duration.zero).issueVerification('minh@example.com');
      final channel = const MethodChannel('travel_connect/deep_link');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (_) async => null);
      addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

      final deep = DeepLinkService(channel: channel);
      addTearDown(deep.dispose);
      final links = <EmailDeepLink>[];
      final sub = deep.links().listen(links.add);
      addTearDown(sub.cancel);
      await deep.initialLink();

      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
        'travel_connect/deep_link',
        channel.codec.encodeMethodCall(MethodCall('onLink', 'travelconnect://auth/verify?token=$token')),
        (_) {},
      );
      await Future<void>.delayed(Duration.zero);
      expect(links.single.token, token);
      expect(links.single.kind, EmailLinkKind.verify);
    });
  });
}

