// Mẫu vé dùng chung (journal 2026-12-31-dau-trang-va-the-ve.md, mockup spikes/design/rd-36-08-the-ve.html).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/widgets/ticket.dart';

Future<void> _pump(WidgetTester tester, List<Widget> children, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(360, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(children: children),
      ),
    ),
  ));
}

const _photo = ColoredBox(key: Key('ảnh'), color: Color(0xFF00FF00));
const _facts = [
  (label: 'Ngày', value: '12'),
  (label: 'Điểm dừng', value: '128'),
  (label: 'Người', value: '24'),
];
const _line = (icon: Icons.place_outlined, text: 'Đà Nẵng, Hội An, Huế, Quảng Bình, Quảng Trị', color: null);

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('vé ngang cao bằng nhau dù thiếu ảnh, dòng phụ, thông tin; chữ $scale không tràn', (tester) async {
      await _pump(tester, textScale: scale, const [
        TicketCard(title: 'Chuyến đi miền Trung rất dài của cả nhà', image: _photo, line: _line, facts: _facts),
        TicketCard(title: 'Huế', image: null),
      ]);

      final [full, bare] = tester.widgetList(find.byType(TicketCard)).map((w) => tester.getSize(find.byWidget(w))).toList();
      expect(full, bare);
      expect(tester.takeException(), isNull);
    });
  }

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('vé ngang cao nhất: dòng phụ hai dòng, thông tin không bị thu nhỏ; chữ $scale vẫn vừa', (tester) async {
      await _pump(tester, textScale: scale, const [
        TicketCard(title: 'Huế', image: null, line: _line, facts: [(label: 'N', value: '3')]),
      ]);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.text(_line.text)).height, greaterThan(18 * scale * 1.5), reason: 'dòng phụ đủ hai dòng');
    });
  }

  testWidgets('chưa có ảnh thì hiện icon nơi đến', (tester) async {
    await _pump(tester, const [TicketCard(title: 'Côn Đảo', image: null)]);
    expect(find.byIcon(AppIcons.mapPin), findsOneWidget);

    await _pump(tester, const [TicketCard(title: 'Huế', image: _photo)]);
    expect(find.byIcon(AppIcons.mapPin), findsNothing);
    expect(tester.getSize(find.byKey(const Key('ảnh'))), const Size(96, 96));
  });

  testWidgets('chạm vé mở vé, chạm nút trên vé không mở vé', (tester) async {
    final log = <String>[];
    await _pump(tester, [
      TicketCard(
        title: 'Huế',
        image: _photo,
        onTap: () => log.add('vé'),
        action: IconButton(onPressed: () => log.add('nút'), icon: const Icon(Icons.more_vert)),
      ),
    ]);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.tap(find.text('Huế'));
    await tester.tap(find.byKey(const Key('ảnh')));
    expect(log, ['nút', 'vé', 'vé']);
  });

  testWidgets('trình đọc màn hình đọc vé là một nút, nút trên vé tách riêng', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, [
      TicketCard(
        title: 'Huế',
        image: _photo,
        facts: const [(label: 'Ngày', value: '3')],
        onTap: () {},
        action: IconButton(tooltip: 'Tuỳ chọn', onPressed: () {}, icon: const Icon(Icons.more_vert)),
      ),
    ]);

    expect(
      tester.getSemantics(find.text('Huế')),
      isSemantics(label: 'Huế\nNgày\n3', isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  test('hình vé khoét hai nửa tròn ở hai đầu đường xé', () {
    const rect = Rect.fromLTWH(0, 0, 328, 128);
    final across = const TicketShape.vertical(fromRight: 120).getOuterPath(rect);
    expect(across.contains(const Offset(208, 4)), isFalse);
    expect(across.contains(const Offset(208, 124)), isFalse);
    expect(across.contains(const Offset(208, 64)), isTrue);

    final down = const TicketShape.horizontal(fromTop: 136).getOuterPath(const Rect.fromLTWH(0, 0, 158, 228));
    expect(down.contains(const Offset(4, 136)), isFalse);
    expect(down.contains(const Offset(154, 136)), isFalse);
    expect(down.contains(const Offset(79, 136)), isTrue);
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('lưới: hai ô một hàng, mọi ô bằng nhau, ô lẻ không giãn; chữ $scale không tràn', (tester) async {
      await _pump(tester, textScale: scale, [
        Builder(
          builder: (context) => Column(
            children: ticketGridRows(context, const [
              TicketTile(
                title: 'Hà Nội mùa đông của cả nhà và bạn bè',
                subtitle: 'Có 3 phương án, chọn một trong ba',
                image: _photo,
              ),
              TicketTile(title: 'Huế', subtitle: '2 ngày', image: null),
              TicketTile(title: 'Côn Đảo', subtitle: '4 ngày', image: null),
            ]),
          ),
        ),
      ]);

      final rects = [for (final w in tester.widgetList(find.byType(TicketTile))) tester.getRect(find.byWidget(w))];
      for (final rect in rects) {
        expect(rect.width, moreOrLessEquals(rects.first.width));
        expect(rect.height, moreOrLessEquals(rects.first.height));
      }
      expect(rects[0].top, rects[1].top);
      expect(rects[2].top, greaterThan(rects[0].bottom));
      expect(rects[2].left, rects[0].left);
      expect(tester.takeException(), isNull);
    });
  }
}
