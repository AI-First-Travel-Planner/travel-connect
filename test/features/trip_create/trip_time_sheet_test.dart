// TASK-099 · tấm "Giờ đi và về" của RD-31 (FR-T099-2, FR-T099-4).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_time_sheet.dart';

const _reversed = 'Đi trong ngày thì giờ về phải sau giờ đi.';

/// Kết quả lần mở gần nhất; `null` là tấm đóng mà không bấm "Xong".
TripTimes? _result;

Future<void> _open(
  WidgetTester tester, {
  int? go,
  int? back,
  bool sameDay = false,
  Size size = const Size(400, 800),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  _result = null;
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => _result = await showTripTimeSheet(context, go: go, back: back, sameDay: sameDay),
            child: const Text('Mở'),
          ),
        ),
      ),
    ),
  );
  await _tap(tester, find.text('Mở'));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _inDialog(Finder matching) => find.descendant(of: find.byType(AlertDialog), matching: matching);
Finder _doneButton() => find.descendant(of: find.byType(BottomSheet), matching: find.widgetWithText(AppButton, 'Xong'));
Future<void> _done(WidgetTester tester) => _tap(tester, _doneButton());
bool _doneEnabled(WidgetTester tester) => tester.widget<AppButton>(_doneButton()).onPressed != null;

/// Mở bảng giờ của dòng [row], cuộn tới giờ [hour]:[minute] rồi bấm "Xong" ở bảng.
Future<void> _pick(WidgetTester tester, String row, int hour, int minute) async {
  await _tap(tester, find.text(row));
  for (final (key, item) in [('time-hour-wheel', hour), ('time-minute-wheel', minute ~/ 5)]) {
    final wheel = tester.widget<ListWheelScrollView>(find.byKey(Key(key)));
    (wheel.controller! as FixedExtentScrollController).jumpToItem(item);
    await tester.pumpAndSettle();
  }
  await _tap(tester, _inDialog(find.text('Xong')));
}

void main() {
  testWidgets('TC-01 · chưa có giờ: hai dòng "Chưa chọn", không có nút xoá', (tester) async {
    await _open(tester);
    expect(find.text('Giờ đi và về'), findsOneWidget);
    expect(find.text('Chưa chọn'), findsNWidgets(2));
    expect(find.byTooltip('Xoá giờ đi'), findsNothing);
    expect(find.byTooltip('Xoá giờ về'), findsNothing);
  });

  testWidgets('TC-02 · bảng mở lần đầu ở 08:00 với giờ đi, 18:00 với giờ về', (tester) async {
    await _open(tester);
    await _tap(tester, find.text('Giờ đi'));
    expect(_inDialog(find.text('Giờ đi')), findsOneWidget);
    await _tap(tester, _inDialog(find.text('Xong')));
    await _tap(tester, find.text('Giờ về'));
    expect(_inDialog(find.text('Giờ về')), findsOneWidget);
    await _tap(tester, _inDialog(find.text('Xong')));
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('18:00'), findsOneWidget);

    await _done(tester);
    expect(_result, (go: 480, back: 1080));
  });

  testWidgets('TC-04 · đổi giờ rồi đóng bằng ×, chạm ngoài: không trả gì', (tester) async {
    await _open(tester, go: 450, back: 1080);
    await _pick(tester, 'Giờ đi', 9, 0);
    expect(find.text('09:00'), findsOneWidget);
    await _tap(tester, find.byTooltip('Đóng'));
    expect(find.byType(BottomSheet), findsNothing);
    expect(_result, isNull);

    await _open(tester, go: 450, back: 1080);
    await _pick(tester, 'Giờ đi', 9, 0);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(_result, isNull);
  });

  testWidgets('TC-05 · xoá giờ đi, giữ giờ về', (tester) async {
    await _open(tester, go: 450, back: 1080);
    await _tap(tester, find.byTooltip('Xoá giờ đi'));
    expect(find.byTooltip('Xoá giờ đi'), findsNothing);
    await _done(tester);
    expect(_result, (go: null, back: 1080));
  });

  for (final (hour, minute) in [(9, 0), (8, 55)]) {
    testWidgets('TC-06 · trong ngày, đi 09:00, chọn về $hour:$minute: báo và giữ "Chưa chọn"', (tester) async {
      await _open(tester, go: 540, sameDay: true);
      expect(find.text(_reversed), findsNothing);

      await _pick(tester, 'Giờ về', hour, minute);

      expect(find.text(_reversed), findsOneWidget);
      expect(find.text('Chưa chọn'), findsOneWidget);
      expect(_doneEnabled(tester), isTrue);
      await _done(tester);
      expect(_result, (go: 540, back: null));
    });
  }

  testWidgets('TC-06 · trong ngày, đi 09:00: về 09:05 thì nhận, câu báo cũ mất', (tester) async {
    await _open(tester, go: 540, sameDay: true);
    await _pick(tester, 'Giờ về', 8, 55);
    await _pick(tester, 'Giờ về', 9, 5);
    expect(find.text(_reversed), findsNothing);
    await _done(tester);
    expect(_result, (go: 540, back: 545));
  });

  testWidgets('TC-07 · từ hai ngày: về 08:00 sớm hơn đi 18:00 vẫn nhận', (tester) async {
    await _open(tester, go: 1080);
    await _pick(tester, 'Giờ về', 8, 0);
    expect(find.text(_reversed), findsNothing);
    await _done(tester);
    expect(_result, (go: 1080, back: 480));
  });

  testWidgets('TC-09 · mở khi giờ đang ngược: có câu báo, "Xong" tắt; xoá giờ về thì bật', (tester) async {
    await _open(tester, go: 1080, back: 480, sameDay: true);
    expect(find.text(_reversed), findsOneWidget);
    expect(_doneEnabled(tester), isFalse);

    await _tap(tester, find.byTooltip('Xoá giờ về'));

    expect(find.text(_reversed), findsNothing);
    expect(_doneEnabled(tester), isTrue);
  });

  testWidgets('TC-17 · 07:32: bảng mở ở 07:30, "Huỷ" giữ 07:32', (tester) async {
    await _open(tester, go: 452);
    expect(find.text('07:32'), findsOneWidget);
    await _tap(tester, find.text('Giờ đi'));
    final minutes = tester.widget<ListWheelScrollView>(find.byKey(const Key('time-minute-wheel')));
    expect((minutes.controller! as FixedExtentScrollController).selectedItem, 6);
    await _tap(tester, _inDialog(find.text('Huỷ')));
    await _done(tester);
    expect(_result, (go: 452, back: null));
  });

  testWidgets('trình đọc màn hình đọc nhãn kèm giờ', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, go: 450);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Giờ đi, 07:30')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    expect(find.bySemanticsLabel('Giờ về, Chưa chọn'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('TC-24 · 360×640, chữ 130%, có câu báo: không tràn, chỗ chạm ≥48dp', (tester) async {
    await _open(tester, go: 1080, back: 480, sameDay: true, size: const Size(360, 640), textScale: 1.3);
    expect(find.text(_reversed), findsOneWidget);
    expect(tester.takeException(), isNull);
    for (final row in ['Giờ đi', 'Giờ về']) {
      final ink = find.ancestor(of: find.text(row), matching: find.byType(InkWell)).first;
      expect(tester.getSize(ink).height, greaterThanOrEqualTo(48), reason: row);
    }
    for (final tip in ['Xoá giờ đi', 'Xoá giờ về']) {
      final size = tester.getSize(find.byTooltip(tip));
      expect(size.width, greaterThanOrEqualTo(48), reason: tip);
      expect(size.height, greaterThanOrEqualTo(48), reason: tip);
    }
    expect(tester.getSize(_doneButton()).height, greaterThanOrEqualTo(48));
  });
}
