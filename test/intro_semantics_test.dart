import 'package:flutter/semantics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/features/onboarding/data/intro_pages.dart';
import 'package:travel_connect/features/onboarding/presentation/intro_screen.dart';

Widget _host() => MaterialApp(
  theme: AppTheme.light(),
  home: IntroScreen(onFinish: () {}, onSkip: () {}),
);

/// Mọi nhãn trợ năng đang có trong cây (cùng thứ trình đọc màn hình đọc).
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
  testWidgets('BUG-016: nút Bỏ qua và Bắt đầu chỉ đọc một lần', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host());
    await tester.pump(const Duration(seconds: 2));

    expect(_labels(tester).where((l) => l.contains(L10n.introSkip)), [L10n.introSkip]);
    expect(_labels(tester).where((l) => l.contains(L10n.introContinue)), [L10n.introContinue]);

    await tester.tap(find.byIcon(Icons.arrow_forward).hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_forward).hitTestable());
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));

    expect(_labels(tester).where((l) => l.contains(L10n.introStart)), [L10n.introStart]);
    handle.dispose();
  });

  for (var page = 0; page < IntroPage.all.length; page++) {
    testWidgets('BUG-016: trang ${page + 1}/3 có nhóm, tiêu đề nguyên câu và mô tả trong cây trợ năng', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host());
      await tester.pump(const Duration(seconds: 2));

      for (var i = 0; i < page; i++) {
        await tester.tap(find.byIcon(Icons.arrow_forward).hitTestable());
        await tester.pumpAndSettle();
      }
      await tester.pump(const Duration(seconds: 2));

      final p = IntroPage.all[page];
      final all = _labels(tester).join('\n');
      expect(all, contains(p.tag), reason: 'thiếu nhóm: ${_labels(tester)}');
      expect(all, contains('${p.title} ${p.titleHighlight}'), reason: 'tiêu đề bị tách từng chữ: ${_labels(tester)}');
      expect(all, contains(p.body), reason: 'thiếu mô tả');
      handle.dispose();
    });
  }

  testWidgets('BUG-016: vừa sang trang 3 (hiệu ứng chưa chạy xong) nội dung đã có trong cây trợ năng', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host());
    await tester.pump(const Duration(seconds: 2));
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byIcon(Icons.arrow_forward).hitTestable());
      await tester.pumpAndSettle();
    }
    // Hiệu ứng hiện chữ (1,6 giây) mới chạy 100ms: Opacity đang gần 0 không được làm mất nội dung đọc.
    await tester.pump(const Duration(milliseconds: 100));

    final p = IntroPage.all.last;
    final all = _labels(tester).join('\n');
    expect(all, contains(p.tag), reason: 'thiếu nhóm: ${_labels(tester)}');
    expect(all, contains(p.body), reason: 'thiếu mô tả: ${_labels(tester)}');
    handle.dispose();
  });
}
