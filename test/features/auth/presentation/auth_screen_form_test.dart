// RD-71: kiểm form, placeholder, bố cục của màn đăng nhập. Luồng gọi repository: auth_screen_test.dart.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';
import 'package:travel_connect/features/auth/presentation/widgets/google_button.dart';

import '../../../support/auth_mocks.dart';

late MockAuthRepository _repository;

Widget _host({
  AuthPage initial = AuthPage.welcome,
  bool sessionExpired = false,
  VoidCallback? onGoogle,
  VoidCallback? onForgot,
  ValueChanged<String>? onVerify,
}) =>
    MaterialApp(
      theme: AppTheme.light(),
      home: AuthScreen(
        initialPage: initial,
        repository: _repository,
        sessionExpired: sessionExpired,
        onGoogle: onGoogle ?? () {},
        onForgotPassword: (_) => onForgot?.call(),
        onVerifyEmail: (email) async {
          onVerify?.call(email);
          return false;
        },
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
  bool consent = true,
}) async {
  await tester.enterText(find.byType(TextField).at(0), username);
  await tester.enterText(find.byType(TextField).at(1), email);
  await tester.enterText(find.byType(TextField).at(2), password);
  if (consent) {
    await tester.ensureVisible(find.byKey(const Key('consent')));
    await tester.tap(find.byKey(const Key('consent')));
  }
  await tester.pump();
}

void main() {
  setUp(() {
    _repository = MockAuthRepository();
    when(() => _repository.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
    when(() => _repository.registerWithEmail(
          displayName: any(named: 'displayName'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          termsVersion: any(named: 'termsVersion'),
        )).thenAnswer((_) async => Ok(testAccount()));
    when(() => _repository.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async => const Err(ApiFailure(code: 'AUTH_IDENTITY_INVALID_CREDENTIAL')));
    when(() => _repository.signInWithGoogle()).thenAnswer((_) async => const Ok(SignInCancelled()));
  });

  testWidgets('màn chào có Google, đăng ký email, chuyển đăng nhập', (tester) async {
    await tester.pumpWidget(_host());

    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    expect(find.text(L10n.authContinueGoogle), findsOneWidget);
    expect(find.text(L10n.authSignupEmail), findsOneWidget);

    await tester.tap(find.text(L10n.authSignupEmail));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authSignupSub), findsOneWidget);
    expect(find.text('Tên của bạn'), findsOneWidget);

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
    await tester.pumpAndSettle();

    expect(verified, 'hoaian@example.com');
  });

  testWidgets('thiếu tên hiển thị báo lỗi theo PRD AC-TK-01.1', (tester) async {
    var verified = 0;
    await tester.pumpWidget(_host(initial: AuthPage.signup, onVerify: (_) => verified++));

    await _fillSignup(tester, username: '');
    await _tapVisible(tester, find.text(L10n.authCreateAccount));

    expect(find.text('Nhập tên của bạn.'), findsOneWidget);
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

    await _fillSignup(tester, password: '1234');
    await _tapVisible(tester, find.text(L10n.authCreateAccount));

    expect(find.text(L10n.authPasswordShort), findsOneWidget);
  });

  // Sang chốt 22/12 (journal 2026-12-22-fix-bug-009-016): bỏ ô "Xác nhận mật khẩu" vì backend
  // staging không có trường này; test cũ của ô này bỏ theo quyết định đó (rule 00 §A).
  testWidgets('BUG-013: màn đăng ký không còn ô xác nhận mật khẩu', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.signup));

    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.text('Xác nhận mật khẩu'), findsNothing);
  });

  testWidgets('BUG-013: nhãn, gợi ý ô tên và chữ cố định dưới ô mật khẩu', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.signup));

    expect(find.text('Tên của bạn'), findsOneWidget);
    expect(find.text('Tên người dùng'), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField).at(0)).decoration!.hintText, 'Nhập tên của bạn');
    expect(find.text('Tối thiểu 8 ký tự.'), findsOneWidget);
  });

  testWidgets('BUG-013: bấm Tạo tài khoản khi có lỗi thì con trỏ vào ô lỗi đầu tiên', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.signup));

    await _tapVisible(tester, find.text(L10n.authCreateAccount));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField).at(0)).focusNode!.hasFocus, isTrue);

    // Tên đủ, email sai: con trỏ sang ô email.
    await tester.enterText(find.byType(TextField).at(0), 'Hoài An');
    await tester.enterText(find.byType(TextField).at(1), 'hoaian@');
    await tester.enterText(find.byType(TextField).at(2), 'dulich2026');
    await _tapVisible(tester, find.text(L10n.authCreateAccount));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField).at(1)).focusNode!.hasFocus, isTrue);
  });

  testWidgets('BUG-013: màn đang cuộn xuống thì cuộn lên ô lỗi đầu tiên', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 520);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host(initial: AuthPage.signup));

    final button = find.text(L10n.authCreateAccount);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(TextField).at(0)).dy, lessThan(0));

    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.byType(TextField).at(0)).dy, greaterThanOrEqualTo(0));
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

    expect(hintAt(0), 'Nhập tên của bạn');
    expect(hintAt(1), L10n.authEmailHint);
    expect(hintAt(2), L10n.authPasswordHint);
    expect(find.text('Tên của bạn'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Hoài An');
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text, 'Hoài An');
    expect(hintAt(0), 'Nhập tên của bạn');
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
    expect(tester.widget<TextField>(find.byType(TextField).at(2)).decoration!.hintText, L10n.authPasswordHint);
  });

  testWidgets('hiện/ẩn mật khẩu đổi trạng thái', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.signup));

    expect(find.byTooltip(L10n.authShowPassword), findsOneWidget);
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
    await tester.pumpAndSettle();
    expect(find.text(L10n.authWrongCredentials), findsOneWidget);

    final errorMessage = find.text(L10n.authWrongCredentials);
    final errorContainer = find.ancestor(of: errorMessage, matching: find.byType(Container)).first;
    final decoration = tester.widget<Container>(errorContainer).decoration! as BoxDecoration;
    expect(decoration.color, AppColors.error.withValues(alpha: 0.08));
  });

  testWidgets('đăng nhập có nút Google và không có trường tên/xác nhận', (tester) async {
    await tester.pumpWidget(_host(initial: AuthPage.login));

    expect(find.text(L10n.authContinueGoogle), findsOneWidget);
    expect(find.text('Tên của bạn'), findsNothing);
    expect(find.text('Xác nhận mật khẩu'), findsNothing);
  });

  testWidgets('quên mật khẩu gọi callback', (tester) async {
    var forgot = 0;
    await tester.pumpWidget(_host(initial: AuthPage.login, onForgot: () => forgot++));

    await tester.tap(find.text(L10n.authForgot));
    expect(forgot, 1);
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
    testWidgets('nút Google dùng ảnh logo thật 20dp, không vẽ vector, logo không vào cây đọc màn hình', (tester) async {
      await tester.pumpWidget(_host());
      final image = tester.widget<Image>(find.descendant(of: find.byType(GoogleButton), matching: find.byType(Image)).first);
      expect((image.image as AssetImage).assetName, 'assets/images/gg_logo.png');
      expect(image.width, 20);
      expect(image.height, 20);
      expect(image.excludeFromSemantics, isTrue);
      expect(find.descendant(of: find.byType(GoogleButton), matching: find.byWidgetPredicate((w) => w is CustomPaint && w.painter != null)), findsNothing);
    });

    test('ảnh logo Google có trong gói app và nền trong suốt', () async {
      final bytes = (await rootBundle.load('assets/images/gg_logo.png')).buffer.asUint8List();
      expect(bytes.sublist(0, 8), [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
      // IHDR luôn đứng đầu: byte 25 là color type. 4 hoặc 6 = có kênh alpha; 3 = bảng màu, chỉ trong suốt khi có chunk tRNS.
      final colorType = bytes[25];
      final hasTrns = String.fromCharCodes(bytes).contains('tRNS');
      expect(colorType == 4 || colorType == 6 || (colorType == 3 && hasTrns), isTrue, reason: 'color type $colorType, tRNS: $hasTrns');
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
      AppColors.apply(Brightness.dark);
      addTearDown(AppColors.reset);
      await tester.pumpWidget(MaterialApp(theme: AppTheme.dark(), home: AuthScreen(initialPage: AuthPage.welcome, repository: _repository)));
      await tester.pumpAndSettle();
      final material = tester.widget<Material>(find.descendant(of: find.byType(GoogleButton), matching: find.byType(Material)).first);
      expect(material.color, AppColorPalette.dark.surface);
      final image = tester.widget<Image>(find.descendant(of: find.byType(GoogleButton), matching: find.byType(Image)).first);
      expect((image.image as AssetImage).assetName, 'assets/images/gg_logo.png');
      expect(tester.takeException(), isNull);
    });
  });

  group('RD-71 khung màn và chữ lớn', () {
    for (final size in const [Size(360, 800), Size(393, 852), Size(400, 650), Size(430, 932)]) {
      testWidgets('${size.width.toInt()}×${size.height.toInt()}, chữ 130%, bàn phím: không tràn', (tester) async {
        tester.view.devicePixelRatio = 3;
        tester.view.physicalSize = size * 3;
        tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: AuthScreen(initialPage: AuthPage.login, repository: _repository, sessionExpired: true),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: AuthScreen(initialPage: AuthPage.login, repository: _repository),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Dòng lỗi sai mật khẩu hiện, rồi bật bàn phím lại: vẫn không tràn.
        tester.view.viewInsets = FakeViewPadding.zero;
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).at(0), 'hoaian@example.com');
        await tester.enterText(find.byType(TextField).at(1), 'sai');
        await tester.ensureVisible(find.widgetWithText(FilledButton, L10n.authLogin));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
        await tester.pumpAndSettle();
        expect(find.text(L10n.authWrongCredentials), findsOneWidget);
        expect(tester.takeException(), isNull);

        tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
        await tester.pumpAndSettle();
        expect(find.text(L10n.authWrongCredentials), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
