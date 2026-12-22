import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/shell/app_bottom_nav.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';

List<String> _labels(WidgetTester tester) {
  final out = <String>[];
  void walk(SemanticsNode node) {
    if (node.label.isNotEmpty) out.add(node.label);
    node.visitChildren((c) {
      walk(c);
      return true;
    });
  }

  walk(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return out;
}

void main() {
  testWidgets('BUG-016: mỗi mục thanh đáy đọc đúng một lần, không lặp nhãn', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          bottomNavigationBar: AppBottomNav(index: 0, onSelect: (_) {}, onCreate: () {}),
        ),
      ),
    );

    final labels = _labels(tester);
    for (final l in [L10n.navHome, L10n.navExplore, L10n.navNew, L10n.navSocial, L10n.navMe]) {
      expect(labels.where((x) => x.contains(l)), [l], reason: 'nhãn "$l" bị lặp: $labels');
    }
    handle.dispose();
  });
}
