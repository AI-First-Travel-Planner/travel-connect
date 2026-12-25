import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/itinerary_options/presentation/widgets/planning_backdrop.dart';
import 'package:travel_connect/features/itinerary_options/presentation/widgets/planning_scenery.dart';
import 'package:travel_connect/features/itinerary_options/presentation/widgets/planning_sheet.dart';

const tick = Duration(milliseconds: 3600);
Finder photo(String key) => find.image(AssetImage('assets/photos/$key.jpg'));
Future<void> show(
  WidgetTester t,
  List<String> names, {
  int step = 1,
  bool running = true,
  bool reduce = false,
  bool faded = false,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(360, 780);
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: PlanningBackdrop(
          names: names,
          step: step,
          running: running,
          faded: faded,
        ),
      ),
    ),
  );
}

void main() {
  for (final entry in const {
    'Vũng Tàu': ['nhinhaidang', 'haidang', 'baisau', 'tuongchua'],
    'Hội An': ['hoianst', 'hoian', 'hoianst'],
  }.entries) {
    testWidgets('TC-03/05 ${entry.key}', (t) async {
      for (final (i, key) in entry.value.indexed) {
        await show(t, [entry.key], step: i + 1);
        await t.pumpAndSettle();
        expect(photo(key), findsOneWidget);
        expect(find.byType(Image), findsOneWidget);
      }
    });
  }
  testWidgets('TC-04 lia theo bước khi nhảy thẳng đến bước 3', (t) async {
    await show(t, ['Đà Lạt']);
    Alignment angle() => t.widget<Image>(photo('dalat')).alignment as Alignment;
    expect(angle(), const Alignment(.56, -1));
    await show(t, ['Đà Lạt'], step: 3);
    await t.pump(const Duration(milliseconds: 1200));
    expect(angle().x, inExclusiveRange(.32, .56));
    await t.pump(const Duration(milliseconds: 1200));
    expect(angle(), const Alignment(.32, 1));
  });
  const places = ['Đà Nẵng', 'Côn Đảo', 'Huế'];
  testWidgets('TC-06 xoay vòng, bỏ nơi chưa có ảnh', (t) async {
    await show(t, places);
    expect(t.widget<Image>(photo('danang')).alignment, const Alignment(.76, 0));
    expect(find.text('Đà Nẵng'), findsOneWidget);
    await show(t, places, step: 4);
    await t.pump(tick);
    expect(photo('hue'), findsOneWidget);
    expect(find.text('Huế'), findsOneWidget);
    await t.pump(tick);
    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(photo('danang'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('TC-07 một nơi có ảnh vẫn có nhãn', (t) async {
    await show(t, ['Côn Đảo', 'Huế']);
    await t.pump(tick);
    expect(photo('hue'), findsOneWidget);
    expect(find.text('Huế'), findsOneWidget);
  });
  for (final steps in [
    [1, 2, 3, 4],
    [1, 4],
  ]) {
    testWidgets('TC-08/09 cảnh theo bước $steps', (t) async {
      for (final step in steps) {
        await show(t, ['Côn Đảo'], step: step);
        await t.pumpAndSettle();
        expect(find.byType(Image), findsNothing);
        expect(
          t.widget<PlanningScenery>(find.byType(PlanningScenery)).step,
          step,
        );
      }
    });
  }
  for (final name in ['Vũng Tàu', 'Đà Lạt', 'Côn Đảo']) {
    testWidgets('TC-10 thẻ $name', (t) async {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlanningDoneContent(
              count: 3,
              photos: PlaceImage.photosOf(name),
              onOpen: () {},
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      if (name == 'Vũng Tàu') {
        for (final key in ['nhinhaidang', 'haidang', 'baisau']) {
          expect(photo(key), findsOneWidget);
        }
      } else if (name == 'Đà Lạt') {
        expect(
          t
              .widgetList<Image>(photo('dalat'))
              .map((e) => (e.alignment as Alignment).x),
          [-.76, .04, .84],
        );
      } else {
        expect(find.byType(Image), findsNothing);
        expect(
          t
              .widgetList<DecoratedBox>(find.byType(DecoratedBox))
              .map((w) => w.decoration)
              .whereType<BoxDecoration>()
              .map((d) => d.gradient)
              .whereType<LinearGradient>()
              .toSet()
              .length,
          greaterThanOrEqualTo(3),
        );
      }
    });
  }
  testWidgets('TC-11 tắt hiệu ứng', (t) async {
    await show(t, places, reduce: true);
    await t.pump(const Duration(seconds: 10));
    expect(photo('danang'), findsOneWidget);
    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(t.binding.hasScheduledFrame, isFalse);
    await show(t, ['Vũng Tàu'], reduce: true);
    await show(t, ['Vũng Tàu'], step: 2, reduce: true);
    expect(photo('haidang'), findsOneWidget);
    expect(photo('nhinhaidang'), findsNothing);
  });
  for (final state in ['lỗi', 'mất mạng', 'xong']) {
    testWidgets('TC-12 dừng khi $state', (t) async {
      await show(t, places);
      await t.pump(const Duration(seconds: 2));
      await show(t, places, running: false, faded: state == 'lỗi');
      await t.pump(Duration(milliseconds: state == 'xong' ? 2500 : 10000));
      expect(photo('danang'), findsOneWidget);
      expect(find.text('Đà Nẵng'), findsOneWidget);
      if (state == 'mất mạng') {
        await show(t, places);
        await t.pump(tick);
        expect(find.text('Huế'), findsOneWidget);
      }
      await t.pumpWidget(const SizedBox());
    });
  }
  testWidgets('TC-13 lỗi tệp dùng cảnh vẽ', (t) async {
    await t.pumpWidget(
      const MaterialApp(home: PlanningImage(photo: 'missing', step: 4)),
    );
    await t.pumpAndSettle();
    expect(find.byType(PlanningScenery), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('TC-14 nhãn dài chừa chỗ nút thu nhỏ', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 640);
    addTearDown(t.view.reset);
    final name = 'Địa danh rất dài ' * 8;
    await t.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: PlanningLabel(name),
        ),
      ),
    );
    expect(t.getTopLeft(find.text(name)).dx, greaterThanOrEqualTo(60));
    expect(t.widget<Text>(find.text(name)).overflow, TextOverflow.ellipsis);
    expect(t.takeException(), isNull);
  });
}
