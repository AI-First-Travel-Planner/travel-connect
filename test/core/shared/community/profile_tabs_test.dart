// Cách xem lưới, khung dùng chung cho RD-36 và RD-08 (journal 2026-12-31-dau-trang-va-the-ve.md, AC9).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/shared/community/presentation/profile_tabs.dart';

void main() {
  testWidgets('chọn ở màn này thì màn kia theo, đóng rồi mở lại vẫn nhớ', (tester) async {
    final semantics = tester.ensureSemantics();
    Widget tabs(String key) =>
        ProfileTabs(key: Key(key), labels: const ['Tất cả'], selected: 0, onSelected: (_) {});
    Future<void> show(List<Widget> children) => tester.pumpWidget(ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: Column(children: children)),
          ),
        ));
    void expectGrid(String key, bool grid) {
      Finder button(String label) =>
          find.descendant(of: find.byKey(Key(key)), matching: find.bySemanticsLabel(label));
      expect(tester.getSemantics(button('Xem lưới')), isSemantics(isButton: true, isSelected: grid));
      expect(tester.getSemantics(button('Xem khung')), isSemantics(isButton: true, isSelected: !grid));
    }

    await show([tabs('mình'), tabs('người khác')]);
    expectGrid('mình', false);

    await tester.tap(find.bySemanticsLabel('Xem lưới').first);
    await tester.pump();
    expectGrid('mình', true);
    expectGrid('người khác', true);

    await show(const []);
    await show([tabs('mình')]);
    expectGrid('mình', true);
    semantics.dispose();
  });
}
