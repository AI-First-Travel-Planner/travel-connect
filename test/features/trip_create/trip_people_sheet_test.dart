// TASK-100 · tấm số người của RD-31 và tấm hỏi RD-31m (FR-T100-2).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_people_sheet.dart';

/// Kết quả lần mở gần nhất; `null` là tấm đóng mà không bấm nút nào.
PeopleAnswer? _result;

Future<void> _open(
  WidgetTester tester, {
  int? initial,
  bool ask = false,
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
            onPressed: () async => _result = await showTripPeopleSheet(context, initial: initial, ask: ask),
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

Finder _less() => find.byTooltip('Bớt một người');
Finder _more() => find.byTooltip('Thêm một người');
bool _enabled(WidgetTester tester, Finder tooltip) =>
    tester.widget<IconButton>(find.ancestor(of: tooltip, matching: find.byType(IconButton))).onPressed != null;

void main() {
  testWidgets('tấm hỏi: đủ chữ, mở ở 2, "Bỏ qua" nằm dưới "Lên lịch"', (tester) async {
    await _open(tester, ask: true);
    expect(find.text('Chuyến đi có bao nhiêu người?'), findsOneWidget);
    expect(find.text('Bỏ qua thì tạm tính chi phí cho 1 người.'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    final plan = tester.getRect(find.widgetWithText(AppButton, 'Lên lịch'));
    expect(tester.getRect(find.widgetWithText(AppButton, 'Bỏ qua')).top, greaterThanOrEqualTo(plan.bottom));
  });

  testWidgets('TC-08 · trừ dừng ở 1, cộng dừng ở 20', (tester) async {
    await _open(tester, ask: true);
    expect(_enabled(tester, _less()), isTrue);
    await _tap(tester, _less());
    expect(find.text('1'), findsOneWidget);
    expect(_enabled(tester, _less()), isFalse);

    for (var n = 2; n <= 20; n++) {
      expect(_enabled(tester, _more()), isTrue);
      await _tap(tester, _more());
      expect(find.text('$n'), findsOneWidget);
    }
    expect(_enabled(tester, _more()), isFalse);

    await _tap(tester, find.widgetWithText(AppButton, 'Lên lịch'));
    expect(_result, (count: 20));
  });

  testWidgets('"Bỏ qua" trả số người trống; đóng bằng × không trả gì', (tester) async {
    await _open(tester, ask: true);
    await _tap(tester, find.text('Bỏ qua'));
    expect(_result, (count: null));

    await _open(tester, ask: true);
    await _tap(tester, find.byTooltip('Đóng'));
    expect(find.byType(BottomSheet), findsNothing);
    expect(_result, isNull);
  });

  testWidgets('TC-15 · tấm "Số người": tiêu đề và nút "Xong" như cũ, không có "Bỏ qua"', (tester) async {
    await _open(tester, initial: 5);
    expect(find.text('Số người'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('Bỏ qua'), findsNothing);
    expect(find.text('Lên lịch'), findsNothing);
    await _tap(tester, find.widgetWithText(AppButton, 'Xong'));
    expect(_result, (count: 5));
  });

  testWidgets('đổi số thì trình đọc màn hình đọc số mới', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, ask: true);
    await _tap(tester, _more());
    expect(tester.getSemantics(find.text('3')), isSemantics(isLiveRegion: true, label: '3'));
    semantics.dispose();
  });

  testWidgets('TC-17 · 360×640, chữ 130%: không tràn, mọi nút nhìn thấy và ≥48dp', (tester) async {
    await _open(tester, ask: true, size: const Size(360, 640), textScale: 1.3);
    expect(tester.takeException(), isNull);
    for (final button in [
      find.widgetWithText(AppButton, 'Lên lịch'),
      find.widgetWithText(AppButton, 'Bỏ qua'),
      find.ancestor(of: _less(), matching: find.byType(IconButton)),
      find.ancestor(of: _more(), matching: find.byType(IconButton)),
      find.ancestor(of: find.byTooltip('Đóng'), matching: find.byType(IconButton)),
    ]) {
      final rect = tester.getRect(button);
      expect(rect.height, greaterThanOrEqualTo(48), reason: '$button');
      expect(rect.bottom, lessThanOrEqualTo(640), reason: '$button');
      expect(button.hitTestable(), findsOneWidget, reason: '$button');
    }
  });
}
