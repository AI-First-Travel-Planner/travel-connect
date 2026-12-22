import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/features/onboarding/presentation/intro_screen.dart';

Widget _host({VoidCallback? onFinish, VoidCallback? onSkip}) => MaterialApp(
      theme: AppTheme.light(),
      home: IntroScreen(onFinish: onFinish, onSkip: onSkip),
    );

void main() {
  testWidgets('RD-70 giữ lớp phủ tối và chữ trắng trên ảnh ở giao diện tối', (tester) async {
    addTearDown(AppColors.reset);
    AppColors.apply(Brightness.dark);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.dark(), home: const IntroScreen()));
    await tester.pump(const Duration(seconds: 2));

    final scrim = tester.widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .map((decoration) => decoration.gradient)
        .whereType<LinearGradient>()
        .singleWhere((gradient) => gradient.colors.length == 5);
    expect(scrim.colors.last, AppColorPalette.light.textPrimary);
    expect(tester.widget<Text>(find.text(L10n.introSkip)).style?.color, Colors.white);
    expect(tester.widget<Text>(find.text('01')).style?.color, Colors.white);
    expect(tester.widget<Icon>(find.byIcon(Icons.arrow_forward)).color, AppColorPalette.dark.onPrimary);
  });

  testWidgets('hiện đủ 3 trang, chuyển trang bằng nút, nút cuối là Bắt đầu', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pump(const Duration(seconds: 2));

    expect(find.text(L10n.introSkip), findsOneWidget);
    expect(find.text(L10n.introTagPlan.toUpperCase()), findsOneWidget);
    expect(find.text('01'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_forward).hitTestable());
    await tester.pumpAndSettle();
    expect(find.text(L10n.introTagCompare.toUpperCase()), findsOneWidget);
    expect(find.text('02'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_forward).hitTestable());
    await tester.pumpAndSettle();
    expect(find.text(L10n.introTagClear.toUpperCase()), findsOneWidget);
    expect(find.text('03'), findsOneWidget);
    expect(find.text(L10n.introStart), findsOneWidget);
  });

  testWidgets('vuốt sang trái chuyển trang', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pump(const Duration(seconds: 2));

    await tester.fling(find.byType(PageView), const Offset(-320, 0), 1200);
    await tester.pumpAndSettle();

    expect(find.text('02'), findsOneWidget);
    expect(find.text(L10n.introTagCompare.toUpperCase()), findsOneWidget);
  });

  testWidgets('Bỏ qua gọi onSkip', (tester) async {
    var skipped = 0;
    await tester.pumpWidget(_host(onSkip: () => skipped++));
    await tester.pump(const Duration(seconds: 2));

    await tester.tap(find.text(L10n.introSkip));
    expect(skipped, 1);
  });

  testWidgets('Bắt đầu ở trang cuối gọi onFinish', (tester) async {
    var finished = 0;
    await tester.pumpWidget(_host(onFinish: () => finished++));
    await tester.pump(const Duration(seconds: 2));

    await tester.fling(find.byType(PageView), const Offset(-320, 0), 1200);
    await tester.pumpAndSettle();
    await tester.fling(find.byType(PageView), const Offset(-320, 0), 1200);
    await tester.pumpAndSettle();

    await tester.tap(find.text(L10n.introStart));
    expect(finished, 1);
  });
}

