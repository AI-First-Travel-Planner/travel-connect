import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/shell/app_bottom_nav.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/strings.dart';

const _backdrop = Color(0xFFFF00FF);
final _boundaryKey = GlobalKey();

Widget _host({int index = 0, VoidCallback? onCreate, double gesture = 0}) => MaterialApp(
  theme: AppTheme.light(),
  // Vùng cử chỉ của hệ thống ở đáy màn (máy dùng điều hướng bằng cử chỉ).
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(viewPadding: EdgeInsets.only(bottom: gesture)),
    child: child!,
  ),
  home: Scaffold(
    body: Align(
      alignment: Alignment.bottomCenter,
      // Nền màu gắt phía sau thanh đáy: chỗ nào trong suốt sẽ lộ màu này.
      child: RepaintBoundary(
        key: _boundaryKey,
        child: ColoredBox(
          color: _backdrop,
          child: SizedBox(
            width: 390,
            child: AppBottomNav(index: index, onSelect: (_) {}, onCreate: onCreate ?? () {}),
          ),
        ),
      ),
    ),
  ),
);

Color _pixel(Offset local, ByteData data, int width) {
  final x = local.dx.round();
  final y = local.dy.round();
  final i = (y * width + x) * 4;
  return Color.fromARGB(data.getUint8(i + 3), data.getUint8(i), data.getUint8(i + 1), data.getUint8(i + 2));
}

/// Gần một màu, chừa chỗ cho bóng nhẹ phủ lên (mỗi kênh lệch tối đa 0.06).
bool _near(Color a, Color b) =>
    (a.r - b.r).abs() <= 0.06 && (a.g - b.g).abs() <= 0.06 && (a.b - b.b).abs() <= 0.06 && a.a == 1.0;

Future<(ByteData, int)> _snapshot(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_boundaryKey));
  final image = await tester.runAsync(() => boundary.toImage());
  final data = (await tester.runAsync(() => image!.toByteData(format: ui.ImageByteFormat.rawRgba)))!;
  return (data, image!.width);
}

Future<void> _pump(WidgetTester tester, Widget w) async {
  await tester.binding.setSurfaceSize(const Size(390, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(w);
}

void main() {
  testWidgets('Nút giữa là máy ảnh, không hiện chữ, trình đọc màn hình đọc "Tạo mới"', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _host());

    for (final l in [L10n.navHome, L10n.navExplore, L10n.navSocial, L10n.navMe]) {
      expect(find.text(l), findsOneWidget, reason: l);
    }
    expect(find.text(L10n.navNew), findsNothing);
    expect(find.bySemanticsLabel(L10n.navNew), findsOneWidget);
    expect(find.byIcon(AppIcons.navCreate), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Mục đang chọn dùng icon nét Fill, mục khác nét Regular', (tester) async {
    await _pump(tester, _host(index: 1));

    expect(find.byIcon(AppIcons.navExploreFill), findsOneWidget);
    expect(find.byIcon(AppIcons.navHome), findsOneWidget);
    expect(find.byIcon(AppIcons.navSocial), findsOneWidget);
    expect(find.byIcon(AppIcons.navMe), findsOneWidget);
    expect(find.byIcon(AppIcons.navExplore), findsNothing);
  });

  testWidgets('Chạm nút giữa gọi onCreate', (tester) async {
    var created = 0;
    await _pump(tester, _host(onCreate: () => created++));

    await tester.tap(find.byIcon(AppIcons.navCreate));
    expect(created, 1);
  });

  testWidgets('BUG-015: bốn nhãn thẳng hàng', (tester) async {
    await _pump(tester, _host());

    final home = tester.getRect(find.text(L10n.navHome)).center.dy;
    for (final l in [L10n.navExplore, L10n.navSocial, L10n.navMe]) {
      expect(tester.getRect(find.text(l)).center.dy, closeTo(home, 0.5), reason: l);
    }
  });

  testWidgets('BUG-015: dưới nút giữa, cả hàng chữ không lộ nội dung phía sau', (tester) async {
    await _pump(tester, _host());

    final origin = tester.getTopLeft(find.byKey(_boundaryKey));
    final label = tester.getRect(find.text(L10n.navHome));
    final cx = tester.getCenter(find.byIcon(AppIcons.navCreate)).dx;
    final (data, width) = await _snapshot(tester);

    // Mép trên hàng chữ còn trong khấc (như prototype) nên là nền màn; từ tâm xuống là nền thanh.
    for (final dx in [-12.0, 0.0, 12.0]) {
      for (final y in [label.top + 1, label.center.dy, label.bottom - 1]) {
        final p = Offset(cx + dx, y);
        final px = _pixel(p - origin, data, width);
        expect(_near(px, AppColors.background) || _near(px, AppColors.surface), isTrue,
            reason: 'điểm $p lộ nền phía sau: $px');
      }
      final p = Offset(cx + dx, label.center.dy);
      expect(_pixel(p - origin, data, width), AppColors.surface, reason: 'điểm $p không phải nền thanh');
    }
  });

  testWidgets('Thanh lùi lên đúng bằng vùng cử chỉ của hệ thống', (tester) async {
    await _pump(tester, _host());
    final flat = tester.getRect(find.text(L10n.navHome)).bottom;

    await _pump(tester, _host(gesture: 24));
    final raised = tester.getRect(find.text(L10n.navHome)).bottom;

    expect(flat - raised, 24);
  });

  testWidgets('Thanh nổi: cách mép 10dp, phần mép là màu nền màn chứ không phải nền thanh', (tester) async {
    await _pump(tester, _host());

    final origin = tester.getTopLeft(find.byKey(_boundaryKey));
    final row = tester.getRect(find.text(L10n.navHome)).center.dy - origin.dy;
    final (data, width) = await _snapshot(tester);

    // Mép có bóng của thanh phủ nhẹ (như prototype), nên chỉ đòi: không phải nền thanh, không lộ nền phía sau.
    for (final (x, side) in [(4.0, 'mép trái'), (386.0, 'mép phải')]) {
      final px = _pixel(Offset(x, row), data, width);
      expect(px, isNot(AppColors.surface), reason: side);
      expect(px, isNot(_backdrop), reason: side);
    }
    // Trong thanh: khe giữa icon và chữ, ngoài vệt chọn (font test vẽ chữ thành khối kín bề ngang ô).
    final gap = tester.getRect(find.text(L10n.navHome)).top - origin.dy - 3;
    expect(_pixel(Offset(16, gap), data, width), AppColors.surface, reason: 'trong thanh');
  });
}
