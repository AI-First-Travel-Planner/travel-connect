import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/app/shell/ask_la_ca_button.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/result.dart';

import '../support/auth_mocks.dart';
import '../support/profile_scope.dart';

// BUG-030: đổi sáng/tối ở cả app phải đổi Trang chủ ngay khung hình kế tiếp, theme lẫn màu tĩnh.

CustomPainter _routePainter(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((w) => w.painter)
    .whereType<CustomPainter>()
    .firstWhere((p) => p.runtimeType.toString() == '_RoutePainter');

// Nút "Hỏi La Cà" ở đầu trang đã bỏ (Sang chốt 28/12), soi viền bong bóng của La Cà nổi.
Color? _askAiBubble(WidgetTester tester) {
  final box = tester.widget<Container>(
    find.descendant(of: find.byType(AskLaCaButton), matching: find.byType(Container)).first,
  );
  return ((box.decoration as BoxDecoration?)?.border as Border?)?.top.color;
}

void main() {
  late MockAuthRepository repo;

  setUp(() {
    repo = MockAuthRepository();
    when(() => repo.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
    when(() => repo.fetchAccount()).thenAnswer((_) async => Ok(testAccount()));
  });
  tearDown(AppColors.reset);

  testWidgets('BUG-030: bật tối ở Trang chủ thì theme, màu và nét đứt đổi ngay một khung hình', (tester) async {
    final launch = LaunchStore(onboarded: true, signedIn: true);
    await tester.pumpWidget(withFakeProfile(TravelConnectApp(authRepository: repo, launch: launch)));
    await tester.pump();
    expect(find.text(L10n.homeQuestion), findsOneWidget);
    final ctx = tester.element(find.text(L10n.homeQuestion));
    expect(Theme.of(ctx).brightness, Brightness.light);
    expect(_askAiBubble(tester), AppColorPalette.light.surface);
    final lightPainter = _routePainter(tester);

    launch.darkMode = true;
    LaunchScope.maybeOf(ctx)!.onChanged!();
    await tester.pump();

    final darkCtx = tester.element(find.text(L10n.homeQuestion));
    expect(Theme.of(darkCtx).brightness, Brightness.dark, reason: 'theme không được nội suy qua nhiều khung hình');
    expect(_askAiBubble(tester), AppColorPalette.dark.surface);
    expect(_routePainter(tester).shouldRepaint(lightPainter), isTrue, reason: 'nét đứt phải vẽ lại bằng màu mới');
  });
}
