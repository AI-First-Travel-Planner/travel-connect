// TASK-168 · TC-T168-14 đến 16: ghim nằm đúng chỗ trên đường biên, bản đồ lớn phóng, kéo trong khung.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/shared/visited_map/data/vietnam_outline.dart';
import 'package:travel_connect/core/shared/visited_map/domain/visited_city.dart';
import 'package:travel_connect/core/shared/visited_map/presentation/big_map_screen.dart';
import 'package:travel_connect/core/shared/visited_map/presentation/visited_map.dart';

const _hanoi = VisitedCity(name: 'Hà Nội', lat: 21.03, lng: 105.85);
const _danang = VisitedCity(name: 'Đà Nẵng', lat: 16.05, lng: 108.2);
const _hcm = VisitedCity(name: 'Hồ Chí Minh', lat: 10.78, lng: 106.7);

/// Bắt lệnh `translate`, `scale` lúc vẽ đường biên, không tính lại công thức của bản đồ.
class _Spy implements Canvas {
  Offset translation = Offset.zero;
  double factor = 1;

  @override
  void translate(double dx, double dy) => translation = Offset(dx, dy);

  @override
  void scale(double sx, [double? sy]) => factor = sx;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

_Spy _board(WidgetTester tester) {
  final paint = find.descendant(of: find.byType(VisitedMap), matching: find.byType(CustomPaint)).first;
  final spy = _Spy();
  tester.widget<CustomPaint>(paint).painter!.paint(spy, tester.getSize(paint));
  return spy;
}

/// Điểm trên màn của một thành phố, theo đường biên đang vẽ.
Offset _onOutline(WidgetTester tester, VisitedCity city) {
  final spy = _board(tester);
  return tester.getTopLeft(find.byType(VisitedMap)) + spy.translation + Offset(mapX(city.lng), mapY(city.lat)) * spy.factor;
}

Finder _pin(String name) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label == name);

Future<void> _pump(WidgetTester tester, Size size, Widget home) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: home));
  await tester.pumpAndSettle();
}

Future<void> _zoom(WidgetTester tester, IconData icon) async {
  for (var i = 0; i < 5; i++) {
    await tester.tap(find.byIcon(icon));
    await tester.pumpAndSettle();
  }
}

void _expectCovers(WidgetTester tester) {
  final spy = _board(tester);
  final size = tester.getSize(find.byType(VisitedMap));
  final board = Size(mapWidth, mapHeight) * spy.factor;
  void axis(double at, double view, double length) {
    if (length <= view) {
      expect(at, closeTo((view - length) / 2, 0.5), reason: 'bản đồ nhỏ hơn khung thì nằm giữa');
    } else {
      expect(at, lessThanOrEqualTo(0.5));
      expect(at + length, greaterThanOrEqualTo(view - 0.5));
    }
  }

  axis(spy.translation.dx, size.width, board.width);
  axis(spy.translation.dy, size.height, board.height);
}

void main() {
  for (final zoom in [1.0, 2.1]) {
    testWidgets('TC-T168-14, AC-T168-7: zoom $zoom, ghim Hà Nội trùng điểm trên đường biên', (tester) async {
      await _pump(
        tester,
        const Size(360, 800),
        Scaffold(body: VisitedMap(cities: const [_hanoi], zoom: zoom, offsetX: -30, offsetY: -20)),
      );

      final pin = tester.getCenter(_pin('Hà Nội'));
      final expected = _onOutline(tester, _hanoi);

      expect((pin - expected).distance, lessThan(1));
    });
  }

  for (final city in [_hanoi, _danang, _hcm]) {
    testWidgets('TC-T168-15: bản đồ lớn chỉ có ${city.name}', (tester) async {
      final semantics = tester.ensureSemantics();
      final tapped = <String>[];
      await _pump(tester, const Size(360, 800), BigMapScreen(cities: [city], onCity: (g) => tapped.add(g.first.name)));

      expect((Offset.zero & const Size(360, 800)).contains(tester.getCenter(_pin(city.name))), isTrue);
      expect((tester.getCenter(_pin(city.name)) - _onOutline(tester, city)).distance, lessThan(1));
      expect(tester.getSemantics(find.bySemanticsLabel(city.name)).rect.size, const Size(48, 48));
      await tester.tap(_pin(city.name));
      await tester.pumpAndSettle();
      expect(tapped, [city.name]);

      for (final icon in [Icons.add, Icons.remove]) {
        await _zoom(tester, icon);
        for (final drag in const [Offset(3000, 3000), Offset(-6000, -6000)]) {
          await tester.dragFrom(const Offset(180, 500), drag);
          await tester.pumpAndSettle();
          _expectCovers(tester);
        }
      }
      semantics.dispose();
    });
  }

  for (final size in const [Size(844, 390), Size(400, 1200)]) {
    testWidgets('TC-T168-16: khung ${size.width.toInt()} x ${size.height.toInt()}', (tester) async {
      await _pump(tester, size, const BigMapScreen(cities: [_danang]));

      for (final icon in [Icons.add, Icons.remove]) {
        await _zoom(tester, icon);
        await tester.dragFrom(Offset(size.width / 2, size.height / 2), const Offset(500, 500));
        await tester.pumpAndSettle();
        _expectCovers(tester);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('xoay máy giữ điểm đang xem, ghim không trôi ra ngoài', (tester) async {
    await _pump(tester, const Size(390, 844), const BigMapScreen(cities: [_hcm]));

    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();

    expect((Offset.zero & const Size(844, 390)).contains(tester.getCenter(_pin(_hcm.name))), isTrue);
    _expectCovers(tester);
  });
}
