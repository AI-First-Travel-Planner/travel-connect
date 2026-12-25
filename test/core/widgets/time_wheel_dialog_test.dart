// TASK-099 · TC-23, TC-24: bảng chọn giờ hai cột cuộn dùng chung cho RD-31 và RD-57.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/core/widgets/time_wheel_dialog.dart';
import 'package:travel_connect/features/itinerary/presentation/activity_detail_sheets.dart';

int? _result;
bool _closed = false;

Future<void> _open(
  WidgetTester tester, {
  int initial = 480,
  bool Function(int minutes)? isValid,
  Size size = const Size(400, 800),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  _result = null;
  _closed = false;
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            _result = await showTimeWheelDialog(context, title: 'Giờ đi', initial: initial, isValid: isValid);
            _closed = true;
          },
          child: const Text('Mở'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở'));
  await tester.pumpAndSettle();
}

Finder _hour() => find.byKey(const Key('time-hour-wheel'));
Finder _minute() => find.byKey(const Key('time-minute-wheel'));
AppButton _done(WidgetTester tester) => tester.widget(find.widgetWithText(AppButton, 'Xong'));

void main() {
  testWidgets('TC-23 · cuộn một nấc giờ và một nấc phút: 08:00 thành 09:05', (tester) async {
    await _open(tester);
    expect(find.text('Giờ đi'), findsOneWidget);

    await tester.drag(_hour(), const Offset(0, -timeWheelItemExtent));
    await tester.pumpAndSettle();
    await tester.drag(_minute(), const Offset(0, -timeWheelItemExtent));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();

    expect(_result, 9 * 60 + 5);
  });

  testWidgets('TC-23 · giờ lẻ 07:32 mở ở 07:30', (tester) async {
    await _open(tester, initial: 452);
    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();
    expect(_result, 450);
  });

  testWidgets('TC-23 · "Huỷ" trả null', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();
    expect(_closed, isTrue);
    expect(_result, isNull);
  });

  testWidgets('TC-23 · "Xong" tắt khi giờ không thoả điều kiện truyền vào', (tester) async {
    await _open(tester, isValid: (minutes) => minutes < 540);
    expect(_done(tester).onPressed, isNotNull);

    await tester.drag(_hour(), const Offset(0, -timeWheelItemExtent));
    await tester.pumpAndSettle();

    expect(_done(tester).onPressed, isNull);
  });

  testWidgets('AC-12 · RD-57: hoạt động 90 phút không chọn được giờ kết thúc quá nửa đêm', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showActivityTimePicker(context, initial: 21 * 60 + 30, length: 90),
            child: const Text('Mở'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
    expect(_done(tester).onPressed, isNotNull);

    await tester.drag(find.byKey(const Key('activity-hour-wheel')), const Offset(0, -activityWheelItemExtent));
    await tester.pumpAndSettle();

    expect(_done(tester).onPressed, isNull);
  });

  testWidgets('TC-24 · 360×640, chữ 130%: không tràn, hai nút ≥48dp', (tester) async {
    await _open(tester, size: const Size(360, 640), textScale: 1.3);
    expect(tester.takeException(), isNull);
    for (final label in ['Huỷ', 'Xong']) {
      expect(tester.getSize(find.widgetWithText(AppButton, label)).height, greaterThanOrEqualTo(48), reason: label);
    }
  });
}
