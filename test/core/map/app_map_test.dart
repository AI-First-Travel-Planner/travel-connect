// TASK-031 · TC-17, TC-47, TC-51, TC-52, TC-53, TC-54: vùng bản đồ không cần SDK thật.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/map/app_map.dart';
import 'package:travel_connect/core/map/map_probe.dart';
import 'package:travel_connect/core/map/vietmap_app_map.dart' show buildRoutePolylines;

import '../../support/recording_app_map.dart';

const _failed = 'Không tải được bản đồ.';
const _retry = 'Thử lại';

Widget _host(
  RecordingAppMap map, {
  int reloadCount = 0,
  VoidCallback? onTapAbove,
  void Function(AppMapController)? onReady,
  List<MapPin> pins = const [],
  bool showMap = true,
  bool dark = false,
}) {
  return ProviderScope(
    key: const ValueKey('scope'),
    overrides: map.overrides,
    child: MaterialApp(
      home: Scaffold(
        body: !showMap
            ? const SizedBox.shrink()
            : SizedBox(
                width: 360,
                height: 640,
                child: Stack(
                  children: [
                    AppMap(
                      pins: pins,
                      routes: const [],
                      insets: const MapInsets(top: 80, bottom: 200),
                      reloadCount: reloadCount,
                      dark: dark,
                      onPinTap: (_) {},
                      onReady: onReady ?? (_) {},
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      child: ElevatedButton(
                        onPressed: onTapAbove ?? () {},
                        child: const Text('Nút phía trên'),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'TC-17 khoá rỗng: báo lỗi, không nút Thử lại, không dựng SDK, nút phía trên chạm được',
    (tester) async {
      final map = RecordingAppMap(key: '');
      var ready = 0;
      var taps = 0;

      await tester.pumpWidget(
        _host(map, onReady: (_) => ready++, onTapAbove: () => taps++),
      );
      await tester.pump();

      expect(find.text(_failed), findsOneWidget);
      expect(find.text(_retry), findsNothing);
      expect(map.mounts, 0);
      expect(map.probedKeys, isEmpty);
      expect(ready, 0);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Nút phía trên'));
      expect(taps, 1);
    },
  );

  group('TC-47 kết quả kiểm khoá', () {
    testWidgets('keyRejected: lỗi, không nút, chưa dựng SDK', (tester) async {
      final map = RecordingAppMap(
        prober: (_) async => MapKeyStatus.keyRejected,
      );

      await tester.pumpWidget(_host(map));
      await tester.pump();

      expect(find.text(_failed), findsOneWidget);
      expect(find.text(_retry), findsNothing);
      expect(map.mounts, 0);
    });

    testWidgets('unavailable: lỗi, có Thử lại, chưa dựng SDK', (tester) async {
      final map = RecordingAppMap(
        prober: (_) async => MapKeyStatus.unavailable,
      );

      await tester.pumpWidget(_host(map));
      await tester.pump();

      expect(find.text(_failed), findsOneWidget);
      expect(find.text(_retry), findsOneWidget);
      expect(map.mounts, 0);
    });

    testWidgets(
      'ok rồi quá 15 giây chưa nạp xong: lỗi, có Thử lại, SDK vẫn giữ bên dưới',
      (tester) async {
        final map = RecordingAppMap();

        await tester.pumpWidget(_host(map));
        await tester.pump();
        expect(map.mounts, 1);
        expect(find.text(_failed), findsNothing);
        await tester.pump(const Duration(seconds: 14));
        expect(find.text(_failed), findsNothing);
        await tester.pump(const Duration(seconds: 2));

        expect(find.text(_failed), findsOneWidget);
        expect(find.text(_retry), findsOneWidget);
        expect(find.byKey(const ValueKey('recording-map')), findsOneWidget);
      },
    );

    testWidgets(
      'ok rồi nạp xong: hiện bản đồ, không dòng báo lỗi, onReady một lần',
      (tester) async {
        final map = RecordingAppMap();
        var ready = 0;

        await tester.pumpWidget(_host(map, onReady: (_) => ready++));
        await tester.pump();
        map.styleLoaded();
        await tester.pump();

        expect(find.text(_failed), findsNothing);
        expect(find.byKey(const ValueKey('recording-map')), findsOneWidget);
        expect(ready, 1);
      },
    );
  });

  testWidgets(
    'TC-51 quá giờ rồi nạp xong, kể cả tín hiệu đến hai lần: mất dòng lỗi, onReady một lần',
    (tester) async {
      final map = RecordingAppMap();
      var ready = 0;

      await tester.pumpWidget(_host(map, onReady: (_) => ready++));
      await tester.pump();
      await tester.pump(const Duration(seconds: 16));
      expect(find.text(_failed), findsOneWidget);

      map.styleLoaded();
      map.styleLoaded();
      await tester.pump();

      expect(find.text(_failed), findsNothing);
      expect(ready, 1);
    },
  );

  group('TC-52 nạp lại', () {
    testWidgets('đang lỗi quá giờ, chạm Thử lại: dựng lại một lần', (
      tester,
    ) async {
      final map = RecordingAppMap();

      await tester.pumpWidget(_host(map));
      await tester.pump();
      await tester.pump(const Duration(seconds: 16));
      expect(map.mounts, 1);

      await tester.tap(find.text(_retry));
      await tester.pump();

      expect(map.mounts, 2);
      expect(map.probedKeys, hasLength(2));
    });

    testWidgets('đang lỗi, tăng reloadCount: dựng lại một lần', (tester) async {
      final map = RecordingAppMap();

      await tester.pumpWidget(_host(map));
      await tester.pump();
      await tester.pump(const Duration(seconds: 16));

      await tester.pumpWidget(_host(map, reloadCount: 1));
      await tester.pump();

      expect(map.mounts, 2);
    });

    testWidgets('đang có bản đồ, tăng reloadCount: không dựng lại', (
      tester,
    ) async {
      final map = RecordingAppMap();

      await tester.pumpWidget(_host(map));
      await tester.pump();
      map.styleLoaded();
      await tester.pump();

      await tester.pumpWidget(_host(map, reloadCount: 1));
      await tester.pump();

      expect(map.mounts, 1);
      expect(map.probedKeys, hasLength(1));
    });
  });

  group('TC-53 kiểm khoá lỗi rồi thử lại', () {
    final cases = <String, Future<MapKeyStatus> Function(String)>{
      'unavailable': (_) async => MapKeyStatus.unavailable,
      'ném ngoại lệ': (_) async => throw StateError('hỏng'),
      'không trả lời quá 10 giây': (_) => Completer<MapKeyStatus>().future,
    };
    for (final entry in cases.entries) {
      testWidgets(
        '${entry.key}: không dựng bản đồ, chưa trả lời thì chưa dựng, trả ok thì dựng một lần',
        (tester) async {
          final probe = PendingProbe();
          var first = true;
          final map = RecordingAppMap(
            prober: (k) {
              if (first) {
                first = false;
                return entry.value(k);
              }
              return probe(k);
            },
          );

          await tester.pumpWidget(_host(map));
          await tester.pump();
          await tester.pump(const Duration(seconds: 11));

          expect(map.mounts, 0);
          expect(find.text(_failed), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.tap(find.text(_retry));
          await tester.pump();
          expect(map.mounts, 0);

          expect(find.text(_retry), findsNothing);
          probe.complete(MapKeyStatus.ok);
          await tester.pump();

          expect(map.mounts, 1);
          expect(probe.calls, 1);
        },
      );
    }

    testWidgets(
      'lần đầu ok, quá giờ nạp, thử lại gặp keyRejected: không dựng lại, lỗi không có nút',
      (tester) async {
        var calls = 0;
        final map = RecordingAppMap(
          prober: (_) async =>
              ++calls == 1 ? MapKeyStatus.ok : MapKeyStatus.keyRejected,
        );

        await tester.pumpWidget(_host(map));
        await tester.pump();
        await tester.pump(const Duration(seconds: 16));
        expect(find.text(_retry), findsOneWidget);

        await tester.tap(find.text(_retry));
        await tester.pump();

        expect(map.mounts, 1);
        expect(find.text(_failed), findsOneWidget);
        expect(find.text(_retry), findsNothing);
      },
    );
  });

  testWidgets(
    'kết quả ok giữ trong cả phiên: dựng lại màn không kiểm khoá lần nữa',
    (tester) async {
      final map = RecordingAppMap();

      await tester.pumpWidget(_host(map));
      await tester.pump();
      await tester.pumpWidget(_host(map, showMap: false));
      await tester.pumpWidget(_host(map));
      await tester.pump();

      expect(map.probedKeys, hasLength(1));
    },
  );

  testWidgets(
    'kết quả kiểm khoá đến sau khi màn đã gỡ: không dựng, không ngoại lệ',
    (tester) async {
      final probe = PendingProbe();
      final map = RecordingAppMap(prober: probe.call);

      await tester.pumpWidget(_host(map));
      await tester.pump();
      await tester.pumpWidget(_host(map, showMap: false));
      probe.complete(MapKeyStatus.ok);
      await tester.pump();

      expect(map.mounts, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'TC-54 ghim: vùng chạm ≥48, nhãn trình đọc màn hình, chạm gọi onPinTap với đúng id',
    (tester) async {
      final taps = <String>[];
      const pin = MapPin(
        id: 'p1',
        position: MapLatLng(21.03, 105.85),
        label: '1',
        title: 'Hồ Gươm',
        colorIndex: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: MapPinMarker(pin: pin, onPinTap: taps.add),
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(MapPinMarker));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      final label = tester.getSemantics(find.byType(MapPinMarker)).label;
      expect(label, contains('Điểm 1'));
      expect(label, contains('Hồ Gươm'));

      await tester.tap(find.byType(MapPinMarker));
      expect(taps, ['p1']);
    },
  );

  // ---- TASK-143 ----

  group('TC-07, TC-11, TC-16 kiểu bản đồ tối', () {
    testWidgets('dark = true đến tận tham số dựng của nhà cung cấp; mặc định false', (tester) async {
      final light = RecordingAppMap();
      await tester.pumpWidget(_host(light));
      await tester.pump();
      expect(light.args!.dark, isFalse);

      final dark = RecordingAppMap();
      await tester.pumpWidget(_host(dark, dark: true));
      await tester.pump();
      expect(dark.args!.dark, isTrue);
    });

    testWidgets('TC-11 đổi dark lúc đang chạy: dựng lại một lần, onReady chạy lại một lần', (tester) async {
      final map = RecordingAppMap();
      var ready = 0;
      await tester.pumpWidget(_host(map, onReady: (_) => ready++));
      await tester.pump();
      map.styleLoaded();
      await tester.pump();
      expect(map.mounts, 1);
      expect(ready, 1);

      await tester.pumpWidget(_host(map, onReady: (_) => ready++, dark: true));
      await tester.pump();
      expect(map.mounts, 2, reason: 'dựng lại với kiểu mới');
      expect(map.args!.dark, isTrue);

      map.styleLoaded();
      await tester.pump();
      expect(ready, 2, reason: 'màn gọi fitAll lại ở onReady');
      await tester.pump(const Duration(seconds: 20));
      expect(find.text(_failed), findsNothing);
    });

    testWidgets('đổi dark khi bản đồ đang báo lỗi: không dựng SDK, Thử lại dùng kiểu mới', (tester) async {
      final map = RecordingAppMap(prober: (_) async => MapKeyStatus.unavailable);
      await tester.pumpWidget(_host(map));
      await tester.pump();
      expect(map.mounts, 0);

      await tester.pumpWidget(_host(map, dark: true));
      await tester.pump();
      expect(map.mounts, 0, reason: 'chưa có SDK để dựng lại');
      expect(find.text(_retry), findsOneWidget);
    });

    testWidgets('TC-16 dark = true, quá 15 giây không nạp xong: báo lỗi, Thử lại vẫn kiểu tối', (tester) async {
      final map = RecordingAppMap();
      await tester.pumpWidget(_host(map, dark: true));
      await tester.pump();
      expect(map.args!.dark, isTrue);

      await tester.pump(const Duration(seconds: 16));
      expect(find.text(_failed), findsOneWidget);
      expect(find.text(_retry), findsOneWidget);

      await tester.tap(find.text(_retry));
      await tester.pump();
      await tester.pump();
      expect(map.mounts, 2, reason: 'Thử lại dựng lại');
      expect(map.args!.dark, isTrue, reason: 'không quay về kiểu tm');
    });
  });

  group('TC-04, TC-05, TC-15 thẻ nổi trên ghim', () {
    const selected = MapPin(
      id: 'p1',
      position: MapLatLng(16.06, 108.22),
      label: '1',
      title: 'Bán đảo Sơn Trà',
      colorIndex: 0,
      selected: true,
      calloutSubtitle: 'Sơn Trà, Đà Nẵng',
      calloutMeta: 'Ngày 1 · T7, 26/12',
    );

    Future<void> pumpMarker(WidgetTester tester, MapPin pin, {double left = 156, List<String>? taps, double textScale = 1}) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: const Size(360, 640), textScaler: TextScaler.linear(textScale)),
            child: Scaffold(
              body: Stack(
                children: [
                  Positioned(
                    left: left,
                    top: 300,
                    width: 48,
                    height: 48,
                    child: MapPinMarker(pin: pin, onPinTap: (id) => taps?.add(id)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('TC-04 ghim đang chọn: thấy tên, địa chỉ, ngày; thẻ không nhận chạm, không đọc riêng', (tester) async {
      final taps = <String>[];
      await pumpMarker(tester, selected, taps: taps);

      expect(find.text('Bán đảo Sơn Trà'), findsOneWidget);
      expect(find.text('Sơn Trà, Đà Nẵng'), findsOneWidget);
      expect(find.text('Ngày 1 · T7, 26/12'), findsOneWidget);

      final card = find.byType(MapPinCallout);
      expect(card, findsOneWidget);
      // Chỉ xét phần nằm trong ghim: thẻ nằm trong một IgnorePointer(ignoring) và một ExcludeSemantics của chính ghim.
      final ignoring = find.descendant(of: find.byType(MapPinMarker), matching: find.byWidgetPredicate((w) => w is IgnorePointer && w.ignoring));
      expect(find.descendant(of: ignoring, matching: card), findsOneWidget);
      final excluded = find.descendant(of: find.byType(MapPinMarker), matching: find.byType(ExcludeSemantics));
      expect(find.descendant(of: excluded, matching: card), findsOneWidget);

      // Nhãn ghim giữ nguyên (TC-54 của TASK-031), không lẫn chữ của thẻ.
      final pinNode = find.bySemanticsLabel(RegExp('Điểm 1'));
      expect(pinNode, findsOneWidget, reason: 'một nút ghim, thẻ nổi không có nút riêng');
      final label = tester.getSemantics(pinNode).label;
      expect(label, contains('Điểm 1'));
      expect(label, contains('Bán đảo Sơn Trà'));
      expect(label, isNot(contains('Sơn Trà, Đà Nẵng')));
      expect(label, isNot(contains('Ngày 1')));

      // Chạm vào thẻ không gọi onPinTap; chạm ghim vẫn gọi.
      await tester.tapAt(tester.getCenter(find.text('Sơn Trà, Đà Nẵng')));
      expect(taps, isEmpty);
      await tester.tap(find.byType(MapPinMarker));
      expect(taps, ['p1']);
    });

    testWidgets('TC-04 viền thẻ theo màu ngày, ghim viền mapRing và số mapOnDay', (tester) async {
      AppColors.reset();
      await pumpMarker(tester, selected);
      final dayColor = AppColors.mapDay[0];
      final border = tester.widgetList<Container>(find.descendant(of: find.byType(MapPinCallout), matching: find.byType(Container))).map((c) => c.decoration).whereType<BoxDecoration>().map((d) => d.border).whereType<Border>().toList();
      expect(border.any((b) => b.top.color == dayColor), isTrue, reason: 'viền thẻ theo màu ngày');

      final number = tester.widget<Text>(find.descendant(of: find.byType(MapPinMarker), matching: find.text('1')));
      expect(number.style!.color, const Color(0xFFFFFFFF));
    });

    testWidgets('TC-05 ghim chưa chọn: không có thẻ, vùng chạm 48×48 như cũ', (tester) async {
      await pumpMarker(tester, const MapPin(id: 'p2', position: MapLatLng(1, 2), label: '2', title: 'Cầu Rồng', colorIndex: 0));
      expect(find.byType(MapPinCallout), findsNothing);
      expect(tester.getSize(find.byType(MapPinMarker)), const Size(48, 48));
    });

    testWidgets('TC-05 ghim đang chọn nhưng thiếu một trường: không có thẻ', (tester) async {
      await pumpMarker(tester, const MapPin(id: 'p3', position: MapLatLng(1, 2), label: '3', title: 'x', colorIndex: 0, selected: true, calloutMeta: 'Ngày 1'));
      expect(find.byType(MapPinCallout), findsNothing);
    });

    for (final (name, left) in [('trái', 0.0), ('phải', 312.0)]) {
      testWidgets('TC-15 ghim sát mép $name, tên dài: thẻ nằm trọn trong màn, tên cắt một dòng, ghim không dịch', (tester) async {
        const longName = 'Khu di tích lịch sử và văn hoá phố cổ Hội An, thành phố Hội An, tỉnh Quảng Nam';
        await pumpMarker(
          tester,
          const MapPin(
            id: 'p4',
            position: MapLatLng(1, 2),
            label: '4',
            title: longName,
            colorIndex: 0,
            selected: true,
            calloutSubtitle: 'Hội An, Quảng Nam',
            calloutMeta: 'Ngày 2 · CN, 27/12',
          ),
          left: left,
        );
        final pinRect = tester.getRect(find.byType(MapPinMarker));
        expect(pinRect.left, left, reason: 'ghim không dịch');

        // Hình chữ nhật của nội dung thẻ sau khi dịch (applyPaintTransform), không dùng giá trị do mã tự báo.
        final render = tester.renderObject<RenderCalloutShift>(find.byType(MapPinCallout));
        final painted = tester.getRect(find.descendant(of: find.byType(MapPinCallout), matching: find.byType(DecoratedBox)).first);
        expect(render.paintShift, isNot(0), reason: 'ghim sát mép nên thẻ phải dịch');
        expect(painted.left, greaterThanOrEqualTo(AppSpace.s2 - 0.5), reason: 'cách mép trái ít nhất lề: $painted');
        expect(painted.right, lessThanOrEqualTo(360 - AppSpace.s2 + 0.5), reason: 'cách mép phải ít nhất lề: $painted');
        expect(tester.getSize(find.byType(MapPinCallout)).width, lessThanOrEqualTo(360 * 0.7 + 0.5), reason: 'thẻ tối đa 70% bề ngang');
        final title = tester.widget<Text>(find.text(longName));
        // Sang duyệt bản vẽ 28/12/2026: thẻ nhỏ gọn, tên một dòng.
        expect(title.maxLines, 1);
        expect(title.overflow, TextOverflow.ellipsis);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('TC-15 ghim giữa màn: thẻ canh giữa ghim, không dịch', (tester) async {
      await pumpMarker(tester, selected);
      final render = tester.renderObject<RenderCalloutShift>(find.byType(MapPinCallout));
      expect(render.paintShift, 0);
      final card = tester.getRect(find.descendant(of: find.byType(MapPinCallout), matching: find.byType(DecoratedBox)).first);
      expect(card.center.dx, closeTo(tester.getCenter(find.byType(MapPinMarker)).dx, 0.5));
      expect(card.bottom, lessThanOrEqualTo(tester.getRect(find.byType(MapPinMarker)).top + 8), reason: 'thẻ nằm trên ghim');
    });

    testWidgets('thẻ gọn: tối đa 212 × 72dp, viền 2dp và mũi nhọn cùng màu ngày, mũi chỉ vào giữa ghim', (tester) async {
      await pumpMarker(tester, selected);
      await tester.pumpAndSettle();
      final card = tester.getRect(find.byType(MapPinCallout));
      expect(card.width, lessThanOrEqualTo(212));
      expect(card.height, lessThanOrEqualTo(72));
      final box = tester.widgetList<Container>(find.descendant(of: find.byType(MapPinCallout), matching: find.byType(Container))).map((c) => c.decoration).whereType<BoxDecoration>().first;
      expect((box.border! as Border).top.width, 2);
      final arrow = find.byKey(const ValueKey('map-callout-arrow'));
      expect(tester.getCenter(arrow).dx, closeTo(tester.getCenter(find.byType(MapPinMarker)).dx, 0.5));
      expect(tester.getRect(arrow).top, lessThan(card.bottom), reason: 'mũi nối liền thẻ');
      expect(tester.getRect(arrow).bottom, greaterThan(card.bottom));
    });

    testWidgets('ghim sát mép: thẻ dịch vào trong, mũi nhọn vẫn ở ghim', (tester) async {
      await pumpMarker(tester, selected, left: 0);
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.byKey(const ValueKey('map-callout-arrow'))).dx, closeTo(24, 0.5));
    });

    testWidgets('chọn ghim: phóng từ 30 lên 40dp, thẻ hiện dần rồi rõ hẳn', (tester) async {
      const plain = MapPin(id: 'p1', position: MapLatLng(16.06, 108.22), label: '1', title: 'Bán đảo Sơn Trà', colorIndex: 0);
      await pumpMarker(tester, plain);
      final dot = find.byKey(const ValueKey('map-pin-dot'));
      expect(tester.getSize(dot).width, 30);
      await pumpMarker(tester, selected);
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.getSize(dot).width, greaterThan(30));
      double opacity() => tester.widget<FadeTransition>(find.byKey(const ValueKey('map-callout-card-fade'))).opacity.value;
      expect(opacity(), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(tester.getSize(dot).width, 40);
      expect(opacity(), 1);
    });
  });

  group('TC-17 nét tuyến có viền', () {
    const dayColors = [Color(0xFF111111), Color(0xFF222222)];
    const casing = Color(0xFFABCDEF);
    const p = [MapLatLng(1, 2), MapLatLng(3, 4)];

    test('mỗi tuyến một nét viền rộng 9 đứng trước mọi nét màu ngày rộng 5; tuyến không có điểm bị bỏ', () {
      final strokes = buildRoutePolylines(
        const [
          MapRoute(id: 'a', points: p, colorIndex: 0),
          MapRoute(id: 'b', points: p, colorIndex: 1),
          MapRoute(id: 'c', points: [], colorIndex: 0),
          MapRoute(id: 'd', points: [MapLatLng(5, 6)], colorIndex: 0),
        ],
        dayColors,
        casing,
      );
      expect(strokes.length, 4);
      expect([for (final s in strokes) s.width], [9, 9, 5, 5]);
      expect([for (final s in strokes) s.color], [casing, casing, dayColors[0], dayColors[1]]);
      expect(strokes[0].points, p);
    });

    test('màu ngày lặp lại khi colorIndex vượt số màu', () {
      final strokes = buildRoutePolylines(const [MapRoute(id: 'a', points: p, colorIndex: 3)], dayColors, casing);
      expect(strokes.last.color, dayColors[1]);
    });

    test('không có tuyến: không có nét', () {
      expect(buildRoutePolylines(const [], dayColors, casing), isEmpty);
    });
  });
}
