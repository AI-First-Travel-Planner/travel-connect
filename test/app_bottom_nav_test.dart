import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/shell/app_bottom_nav.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/strings.dart';

const _backdrop = Color(0xFFFF00FF);
final _boundaryKey = GlobalKey();

Widget _host() => MaterialApp(
      theme: AppTheme.light(),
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
                child: AppBottomNav(index: 0, onSelect: (_) {}, onCreate: () {}),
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
  return Color.fromARGB(
    data.getUint8(i + 3),
    data.getUint8(i),
    data.getUint8(i + 1),
    data.getUint8(i + 2),
  );
}

void main() {
  testWidgets('BUG-015: nhãn "Tạo mới" thẳng hàng với các nhãn còn lại', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_host());

    final home = tester.getRect(find.text(L10n.navHome));
    final create = tester.getRect(find.text(L10n.navNew));
    final me = tester.getRect(find.text(L10n.navMe));

    expect(create.center.dy, closeTo(home.center.dy, 0.5));
    expect(create.center.dy, closeTo(me.center.dy, 0.5));
  });

  testWidgets('BUG-015: sau nhãn "Tạo mới" là nền thanh đáy, không lộ nội dung phía sau', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_host());

    final label = tester.getRect(find.text(L10n.navNew));
    final boundaryTopLeft = tester.getTopLeft(find.byKey(_boundaryKey));

    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_boundaryKey));
    final image = await tester.runAsync(() => boundary.toImage());
    final data = (await tester.runAsync(() => image!.toByteData(format: ui.ImageByteFormat.rawRgba)))!;

    // Điểm lấy mẫu nằm trên hàng chữ, ngay dưới nút tròn (chính giữa và lệch 12px hai bên),
    // vì khấc chỉ rộng quanh tâm; hai mép hộp chữ đã nằm ngoài khấc.
    final cx = label.center.dx;
    final corners = [
      for (final dx in [-12.0, 0.0, 12.0]) ...[
        Offset(cx + dx, label.top + 1),
        Offset(cx + dx, label.bottom - 1),
      ],
    ];
    for (final c in corners) {
      final px = _pixel(c - boundaryTopLeft, data, image!.width);
      expect(px, AppColors.surface, reason: 'điểm $c đang lộ nền phía sau');
    }
  });
}
