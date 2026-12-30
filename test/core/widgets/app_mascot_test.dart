import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/widgets/app_mascot.dart';
import 'package:travel_connect/core/widgets/motion_clock.dart';

Widget _host(Widget child, {bool reduce = false}) => MaterialApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);

/// Ảnh La Cà đang hiện trên màn, để biết hình có thật sự đổi.
Future<Uint8List> _picture(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('khung')));
  final image = boundary.toImageSync();
  final data = await tester.runAsync(() => image.toByteData(format: ui.ImageByteFormat.rawRgba));
  image.dispose();
  return data!.buffer.asUint8List();
}

void main() {
  setUp(() => MotionClock.debugLoops = true);
  tearDown(() => MotionClock.debugLoops = false);

  testWidgets('mặc định diễn một lượt rồi đứng yên', (tester) async {
    await tester.pumpWidget(_host(const AppMascot()));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('đổi tâm trạng thì diễn lại', (tester) async {
    await tester.pumpWidget(_host(const AppMascot()));
    await tester.pumpAndSettle();

    await tester.pumpWidget(_host(const AppMascot(mood: MascotMood.happy)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
  });

  for (final motion in [MascotMotion.lively, MascotMotion.waiting]) {
    testWidgets('$motion lặp mãi', (tester) async {
      await tester.pumpWidget(_host(AppMascot(motion: motion)));
      await tester.pump(const Duration(seconds: 30));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('$motion đứng yên khi giảm chuyển động, kể cả bật giữa chừng', (tester) async {
      await tester.pumpWidget(_host(AppMascot(motion: motion)));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpWidget(_host(AppMascot(motion: motion), reduce: true));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  for (final (motion, mood) in [
    for (final mood in MascotMood.values) (MascotMotion.once, mood),
    (MascotMotion.lively, MascotMood.hi),
    (MascotMotion.waiting, MascotMood.think),
  ]) {
    testWidgets('hình vẽ đổi theo thời gian: $motion, $mood', (tester) async {
      await tester.pumpWidget(
        _host(RepaintBoundary(key: const Key('khung'), child: AppMascot(mood: mood, motion: motion))),
      );
      final first = await _picture(tester);
      await tester.pump(const Duration(milliseconds: 300));
      expect(await _picture(tester), isNot(orderedEquals(first)));
    });
  }

  testWidgets('dừng khi màn khác che lên, chạy lại khi quay về', (tester) async {
    await tester.pumpWidget(_host(const AppMascot(motion: MascotMotion.lively)));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);

    nav.pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('MascotBob nhấc hình lên theo nhịp, giảm chuyển động thì đứng yên', (tester) async {
    const child = SizedBox(key: Key('hinh'), width: 100, height: 100);
    await tester.pumpWidget(_host(const MascotBob(child: child)));
    final low = tester.getRect(find.byKey(const Key('hinh'))).bottom;
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.getRect(find.byKey(const Key('hinh'))).bottom, lessThan(low));

    await tester.pumpWidget(_host(const MascotBob(child: child), reduce: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.getSize(find.byKey(const Key('hinh'))), const Size(100, 100));
  });
}
