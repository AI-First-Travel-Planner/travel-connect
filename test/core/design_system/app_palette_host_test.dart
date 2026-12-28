import 'package:travel_connect/core/design_system/app_palette_host.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

int _builds = 0;

class _Probe extends StatelessWidget {
  const _Probe(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    _builds++;
    return ColoredBox(
      key: ValueKey(label),
      color: AppColors.background,
      child: Text(label, style: TextStyle(color: AppColors.textPrimary)),
    );
  }
}

Widget _app(Brightness brightness, GlobalKey<NavigatorState> nav) => AppPaletteHost(
  brightness: brightness,
  child: MaterialApp(navigatorKey: nav, home: const _Probe('home')),
);

Color _bg(WidgetTester tester, String label) => tester.widget<ColoredBox>(find.byKey(ValueKey(label))).color;

void main() {
  tearDown(AppColors.reset);

  testWidgets('BUG-030: đổi sang tối thì màn const đổi màu ngay khung hình kế tiếp', (tester) async {
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(_app(Brightness.light, nav));
    expect(_bg(tester, 'home'), AppColorPalette.light.background);

    await tester.pumpWidget(_app(Brightness.dark, nav));
    await tester.pump();
    expect(_bg(tester, 'home'), AppColorPalette.dark.background);
  });

  testWidgets('BUG-030: màn nằm dưới ngăn xếp cũng đổi màu, quay lại không còn sáng', (tester) async {
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(_app(Brightness.light, nav));
    nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const _Probe('settings')));
    await tester.pumpAndSettle();

    await tester.pumpWidget(_app(Brightness.dark, nav));
    await tester.pump();
    expect(_bg(tester, 'settings'), AppColorPalette.dark.background);

    nav.currentState!.pop();
    await tester.pump();
    expect(_bg(tester, 'home'), AppColorPalette.dark.background);
  });

  testWidgets('BUG-030: bảng màu không đổi thì không ép dựng lại', (tester) async {
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(_app(Brightness.dark, nav));
    final before = _builds;
    await tester.pumpWidget(_app(Brightness.dark, nav));
    await tester.pump();
    expect(_builds, before);
  });

  testWidgets('BUG-030: bottom sheet đang mở cũng đổi màu ngay', (tester) async {
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(_app(Brightness.light, nav));
    showModalBottomSheet<void>(context: nav.currentContext!, builder: (_) => const _Probe('sheet'));
    await tester.pumpAndSettle();
    expect(_bg(tester, 'sheet'), AppColorPalette.light.background);

    await tester.pumpWidget(_app(Brightness.dark, nav));
    await tester.pump();
    expect(_bg(tester, 'sheet'), AppColorPalette.dark.background);
  });
}
