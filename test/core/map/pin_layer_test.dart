// RD-56 · lớp ghim giữ trạng thái theo nơi, để chuyển động không chạy lại khi bản đồ hay màn dựng lại.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/map/app_map.dart';
import 'package:travel_connect/core/map/pin_layer.dart';

MapPin _pin(String id, double lat, {bool selected = false}) =>
    MapPin(id: id, position: MapLatLng(lat, 0), label: id, title: 'Nơi $id', colorIndex: 0, selected: selected);

class _Ticks extends ChangeNotifier {
  void tick() => notifyListeners();
}

void main() {
  late _Ticks camera;
  late Future<List<Offset>> Function(List<MapLatLng>) project;

  setUp(() {
    camera = _Ticks();
    project = (points) async => [for (final p in points) Offset(100, p.lat)];
  });

  Widget host(List<MapPin> pins, {bool reduce = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(size: const Size(360, 640), disableAnimations: reduce),
      child: PinLayer(pins: pins, camera: camera, project: (p) => project(p), onPinTap: (_) {}),
    ),
  );

  Finder marker(String id) => find.byKey(ValueKey('map-pin-$id'));

  testWidgets('đặt tâm ghim đúng điểm chiếu, dời theo camera', (tester) async {
    await tester.pumpWidget(host([_pin('1', 200)]));
    await tester.pumpAndSettle();
    expect(tester.getCenter(marker('1')), const Offset(100, 200));

    project = (points) async => [for (final p in points) Offset(140, p.lat + 30)];
    camera.tick();
    await tester.pumpAndSettle();
    expect(tester.getCenter(marker('1')), const Offset(140, 230));
  });

  testWidgets('đổi nơi đang chọn, dựng lại: giữ nguyên State của ghim, ghim chọn nằm trên cùng', (tester) async {
    await tester.pumpWidget(host([_pin('1', 200, selected: true), _pin('2', 300)]));
    await tester.pumpAndSettle();
    final before = tester.state(marker('1'));

    await tester.pumpWidget(host([_pin('1', 200), _pin('2', 300, selected: true)]));
    await tester.pumpAndSettle();
    expect(tester.state(marker('1')), same(before));
    expect(tester.widgetList<MapPinMarker>(find.byType(MapPinMarker)).last.pin.id, '2');

    await tester.pumpWidget(host([_pin('1', 200, selected: true), _pin('2', 300)]));
    await tester.pumpAndSettle();
    expect(tester.state(marker('1')), same(before));
    expect(tester.widgetList<MapPinMarker>(find.byType(MapPinMarker)).last.pin.id, '1');
  });

  testWidgets('kết quả chiếu đến muộn của lần cũ không đè lần mới', (tester) async {
    final calls = <Completer<List<Offset>>>[];
    project = (_) {
      final c = Completer<List<Offset>>();
      calls.add(c);
      return c.future;
    };
    await tester.pumpWidget(host([_pin('1', 200)]));
    camera.tick();
    expect(calls, hasLength(2));
    calls[1].complete([const Offset(50, 60)]);
    await tester.pumpAndSettle();
    calls[0].complete([const Offset(1, 1)]);
    await tester.pumpAndSettle();
    expect(tester.getCenter(marker('1')), const Offset(50, 60));
  });

  testWidgets('chiếu lỗi: không ném ra ngoài, giữ vị trí cũ', (tester) async {
    await tester.pumpWidget(host([_pin('1', 200)]));
    await tester.pumpAndSettle();
    project = (_) async => throw StateError('bản đồ đã gỡ');
    camera.tick();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getCenter(marker('1')), const Offset(100, 200));
  });

  double scaleOf(WidgetTester tester, String id) =>
      tester.widget<ScaleTransition>(find.descendant(of: marker(id), matching: find.byKey(const ValueKey('map-pin-enter')))).scale.value;

  testWidgets('ghim nảy ra lần lượt theo thứ tự, cách nhau 50ms', (tester) async {
    await tester.pumpWidget(host([_pin('1', 200), _pin('2', 300), _pin('3', 400)]));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 80));
    expect(scaleOf(tester, '1'), greaterThan(scaleOf(tester, '2')));
    expect(scaleOf(tester, '2'), greaterThan(0));
    expect(scaleOf(tester, '3'), 0);
    await tester.pumpAndSettle();
    for (final id in ['1', '2', '3']) {
      expect(scaleOf(tester, id), 1);
    }
  });

  testWidgets('cùng nơi nhưng đổi nhãn (Tất cả sang một ngày): ghim nảy ra lại', (tester) async {
    MapPin pin(String label) => MapPin(id: 'a', position: const MapLatLng(200, 0), label: label, title: 'A', colorIndex: 0);
    await tester.pumpWidget(host([pin('1·1')]));
    await tester.pumpAndSettle();
    expect(scaleOf(tester, 'a'), 1);
    await tester.pumpWidget(host([pin('1')]));
    await tester.pump(const Duration(milliseconds: 40));
    expect(scaleOf(tester, 'a'), lessThan(1));
    await tester.pumpAndSettle();
  });

  testWidgets('giảm chuyển động: ghim đủ cỡ ngay', (tester) async {
    await tester.pumpWidget(host([_pin('1', 200), _pin('2', 300)], reduce: true));
    await tester.pump(const Duration(milliseconds: 1));
    expect(scaleOf(tester, '2'), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  group('ghim có biểu tượng và tên (TASK-133)', () {
    MapPin named(String id, double lat) => MapPin(
      id: id,
      position: MapLatLng(lat, 0),
      label: '',
      title: 'Nơi $id',
      colorIndex: 0,
      icon: Icons.place,
    );
    Finder name(String id) => find.byKey(ValueKey('map-pin-name-$id'));

    Widget layer(List<MapPin> pins, ValueChanged<String> onTap) => MaterialApp(
      home: PinLayer(pins: pins, camera: camera, project: (p) => project(p), onPinTap: onTap),
    );

    testWidgets('TC-T133-7: tên đè nhau thì ẩn một tên, chạm tâm ghim nào mở đúng ghim đó', (tester) async {
      final taps = <String>[];
      final semantics = tester.ensureSemantics();
      // `lat` là hoành độ ở nhóm này: hai ghim ngang hàng, cách nhau 10dp.
      project = (points) async => [for (final p in points) Offset(p.lat, 200)];
      await tester.pumpWidget(layer([named('1', 100), named('2', 110)], taps.add));
      await tester.pumpAndSettle();

      expect(name('1'), findsOneWidget);
      expect(name('2'), findsNothing);
      expect(find.byIcon(Icons.place), findsNWidgets(2));
      expect(find.bySemanticsLabel('Nơi 2'), findsOneWidget, reason: 'tên ẩn vẫn đọc được');
      await tester.tapAt(const Offset(100, 200));
      await tester.tapAt(const Offset(110, 200));
      await tester.pump(const Duration(seconds: 1));
      expect(taps, ['1', '2']);

      project = (points) async => [for (final p in points) Offset(p.lat * 3 - 200, 200)];
      await tester.pumpWidget(layer([named('1', 100), named('2', 200)], taps.add));
      camera.tick();
      await tester.pumpAndSettle();
      expect(name('1'), findsOneWidget);
      expect(name('2'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('TC-T133-7: tên đè lên ghim khác cũng ẩn', (tester) async {
      // Ghim 2 nằm ngay dưới ghim 1, đúng chỗ tên của ghim 1.
      await tester.pumpWidget(host([named('1', 200), named('2', 228)]));
      await tester.pumpAndSettle();
      expect(name('1'), findsNothing);
      expect(name('2'), findsOneWidget);
    });

    testWidgets('kéo từ trên ghim thì bản đồ bên dưới vẫn nhận, chạm vẫn mở ghim', (tester) async {
      final taps = <String>[];
      var panned = Offset.zero;
      await tester.pumpWidget(
        MaterialApp(
          home: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (d) => panned += d.delta,
                ),
              ),
              PinLayer(pins: [named('1', 200)], camera: camera, project: (p) => project(p), onPinTap: taps.add),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.dragFrom(const Offset(100, 200), const Offset(0, 80));
      await tester.pump();
      expect(panned.dy, greaterThan(0));
      expect(taps, isEmpty);

      await tester.tapAt(const Offset(100, 200));
      await tester.pump(const Duration(seconds: 1));
      expect(taps, ['1']);
    });

    testWidgets('qua lớp rỗng rồi quay lại: ghim không hiện ở chỗ cũ', (tester) async {
      await tester.pumpWidget(host([named('1', 200)]));
      await tester.pumpAndSettle();
      await tester.pumpWidget(host(const []));
      await tester.pumpAndSettle();

      final pending = Completer<List<Offset>>();
      project = (_) => pending.future;
      await tester.pumpWidget(host([named('1', 200)]));
      await tester.pump();
      expect(marker('1'), findsNothing);
      pending.complete([const Offset(150, 320)]);
      await tester.pumpAndSettle();
      expect(tester.getCenter(marker('1')), const Offset(150, 320));
    });

    testWidgets('TC-T133-9: 50 ghim: ghim cuối bắt đầu nảy trong 300 ms', (tester) async {
      await tester.pumpWidget(host([for (var i = 0; i < 50; i++) named('$i', 10.0 + i * 10)]));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(scaleOf(tester, '0'), greaterThan(0));
      await tester.pump(const Duration(milliseconds: 60));
      expect(scaleOf(tester, '49'), greaterThan(0));
      await tester.pump(const Duration(milliseconds: 420));
      expect(scaleOf(tester, '49'), 1);
    });
  });

  group('vùng thấy rõ', () {
    const size = Size(360, 800);
    const insets = MapInsets(top: 100, bottom: 300);
    test('cả ghim phải nằm trọn giữa phần che trên và dưới', () {
      expect(pinIsClear(const Offset(180, 300), size, insets), isTrue);
      expect(pinIsClear(const Offset(180, 110), size, insets), isFalse, reason: 'ghim bị che nửa trên');
      expect(pinIsClear(const Offset(180, 490), size, insets), isFalse, reason: 'ghim bị che nửa dưới');
      expect(pinIsClear(const Offset(-1, 300), size, insets), isFalse);
      expect(pinIsClear(const Offset(361, 300), size, insets), isFalse);
    });
    test('canh khung: ghim ở mép khung vẫn thấy rõ, không phải dời lần nữa', () {
      final pad = fitPadding(size, insets);
      expect(pinIsClear(Offset(180, pad.top), size, insets), isTrue);
      expect(pinIsClear(Offset(180, size.height - pad.bottom), size, insets), isTrue);
    });
    test('vùng trống quá thấp: đệm không vượt chiều cao màn', () {
      const tight = MapInsets(top: 400, bottom: 380);
      final pad = fitPadding(size, tight);
      expect(pad.top + pad.bottom, lessThan(size.height));
      expect(pad.top, greaterThanOrEqualTo(0));
    });
    test('tâm camera mới đưa ghim về giữa vùng thấy rõ, không phải giữa màn', () {
      // Vùng thấy rõ 100 → 500, giữa là 300; giữa màn là 400: camera nhắm thấp hơn ghim 100.
      expect(cameraCenterFor(const Offset(50, 600), size, insets), const Offset(50, 700));
    });
  });
}
