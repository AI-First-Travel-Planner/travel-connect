import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/presentation/settings_screen.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';

void main() {
  Future<void> pump(WidgetTester tester, Size size, {required bool dark, double scale = 1}) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = size * 3;
    final state = AppState();
    addTearDown(state.dispose);
    final store = LaunchStore(email: 'hoaian@example.com', verified: true)..darkMode = dark;
    // Khối tài khoản đọc tên từ hồ sơ (TASK-027): cần `ProviderScope` với repository giả.
    await tester.pumpWidget(ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(FakeProfileRepository())],
      retry: (_, _) => null,
      child: AppScope(
      state: state,
      child: LaunchScope(
        store: store,
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const SettingsScreen(),
        ),
      ),
    )));
    await tester.pumpAndSettle();
  }

  double rightOf(WidgetTester tester, Finder f) => tester.getRect(f).right;

  testWidgets('mọi hàng của nhóm Tuỳ chọn có cùng lề phải cho nút bên phải', (tester) async {
    for (final size in [const Size(360, 800), const Size(393, 852), const Size(400, 650), const Size(430, 932)]) {
      for (final dark in [false, true]) {
        for (final scale in [1.0, 1.3]) {
          await pump(tester, size, dark: dark, scale: scale);
          final reason = '$size tối=$dark chữ=$scale';
          final edges = [
            rightOf(tester, find.byIcon(Icons.expand_more).first),
            rightOf(tester, find.byIcon(Icons.expand_more).last),
            rightOf(tester, find.byType(Switch).first),
            rightOf(tester, find.byType(Switch).last),
            rightOf(tester, find.byIcon(Icons.chevron_right).first),
          ];
          for (final e in edges) {
            expect(e, closeTo(edges.first, 0.5), reason: reason);
          }
        }
      }
    }
  });

  testWidgets('mở dropdown: mũi tên đảo chiều nhưng giữ nguyên vị trí', (tester) async {
    await pump(tester, const Size(393, 852), dark: false);
    final before = tester.getRect(find.byIcon(Icons.expand_more).first);
    await tester.tap(find.text(L10n.settingsLanguage));
    await tester.pumpAndSettle();
    final after = tester.getRect(find.byIcon(Icons.expand_less).first);
    expect(after.right, closeTo(before.right, 0.01));
    expect(after.left, closeTo(before.left, 0.01));
  });

  testWidgets('Tiền tệ hiện mã ngắn khi đóng, tên đầy đủ khi mở', (tester) async {
    await pump(tester, const Size(393, 852), dark: false);
    expect(find.text('VND'), findsOneWidget);
    expect(find.text(L10n.currencyNames[0]), findsNothing);
    await tester.tap(find.text(L10n.settingsCurrency));
    await tester.pumpAndSettle();
    expect(find.textContaining(L10n.currencyNames[0]), findsOneWidget);
  });
}
