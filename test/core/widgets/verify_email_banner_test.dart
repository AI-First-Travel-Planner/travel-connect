// TASK-018 · TC-01: dải nhắc xác minh email dùng chung (RD-72d), chỉ là giao diện.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/verify_email_banner.dart';

const _message = 'Email của bạn chưa được xác minh. Chưa xác minh thì không đặt lại mật khẩu được.';
const _resend = 'Gửi lại email';

Future<void> _pump(WidgetTester tester, {bool busy = false, VoidCallback? onResend, double scale = 1}) async {
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    home: MediaQuery(
      data: MediaQueryData(size: const Size(360, 800), textScaler: TextScaler.linear(scale)),
      child: Scaffold(
        body: SingleChildScrollView(child: VerifyEmailBanner(busy: busy, onResend: onResend ?? () {})),
      ),
    ),
  ));
}

void main() {
  testWidgets('hiện đúng câu và nút theo page spec, không có nút đóng', (tester) async {
    await _pump(tester);

    expect(find.text(_message), findsOneWidget);
    expect(find.widgetWithText(AppButton, _resend), findsOneWidget);
    expect(find.byType(AppBanner), findsOneWidget);
    expect(tester.widget<AppBanner>(find.byType(AppBanner)).tone, AppBannerTone.warning);
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('nút là nút viền (secondary) và cao tối thiểu 48dp', (tester) async {
    await _pump(tester);

    final button = find.widgetWithText(AppButton, _resend);
    expect(tester.widget<AppButton>(button).variant, AppButtonVariant.secondary);
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
  });

  testWidgets('bấm nút gọi onResend đúng một lần', (tester) async {
    var calls = 0;
    await _pump(tester, onResend: () => calls++);

    await tester.tap(find.widgetWithText(AppButton, _resend));
    await tester.pump();

    expect(calls, 1);
  });

  testWidgets('busy thì nút ở trạng thái chờ, bấm không gọi', (tester) async {
    var calls = 0;
    await _pump(tester, busy: true, onResend: () => calls++);

    final button = find.widgetWithText(AppButton, _resend);
    expect(tester.widget<AppButton>(button).busy, isTrue);
    await tester.tap(button, warnIfMissed: false);
    await tester.pump();

    expect(calls, 0);
  });

  testWidgets('chữ 130% không tràn bố cục', (tester) async {
    await _pump(tester, scale: 1.3);

    expect(tester.takeException(), isNull);
    expect(find.text(_message), findsOneWidget);
  });

  testWidgets('trình đọc màn hình đọc được câu nhắc', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);

    expect(find.bySemanticsLabel(RegExp('chưa được xác minh')), findsWidgets);
    semantics.dispose();
  });
}
