import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/utils/format.dart';

/// Ô của ngày [d] trong tấm lịch tháng RD-31d.
Finder tripDay(DateTime d) =>
    find.byWidgetPredicate((w) => w is Semantics && w.properties.label == dayMonthYear(d));

/// Nút chuyển tháng theo [label] (`L10n.nextMonth`, `L10n.previousMonth`).
Finder monthButton(String label) => find.byWidgetPredicate((w) => w is IconButton && w.tooltip == label);

/// Chạm ngày [d] trong tấm lịch đang mở, sang tháng sau hoặc lùi tháng trước khi cần.
Future<void> tapTripDay(WidgetTester tester, DateTime d) async {
  for (final label in [L10n.nextMonth, L10n.previousMonth]) {
    for (var i = 0; i < 13 && tripDay(d).evaluate().isEmpty; i++) {
      final button = monthButton(label);
      if (tester.widget<IconButton>(button).onPressed == null) break;
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }
  }
  await tester.ensureVisible(tripDay(d));
  await tester.pumpAndSettle();
  await tester.tap(tripDay(d));
  await tester.pumpAndSettle();
}

/// Chọn từ [start] tới [end] trong tấm lịch đang mở rồi xác nhận.
Future<void> pickTripDates(WidgetTester tester, DateTime start, DateTime end) async {
  await tapTripDay(tester, start);
  await tapTripDay(tester, end);
  final days = (DateUtils.dateOnly(end).difference(DateUtils.dateOnly(start)).inHours / 24).round() + 1;
  await tester.tap(find.text(L10n.chooseDays(days)));
  await tester.pumpAndSettle();
}
