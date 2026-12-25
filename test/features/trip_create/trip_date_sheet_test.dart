// RD-31d Chọn ngày đi và về (journal 2026-12-25-rd-31-giao-dien-theo-artboard.md, AC 11–13).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_date_sheet.dart';

import '../../support/trip_dates.dart';

final _today = DateTime(2026, 12, 13);

class _Result {
  DateTimeRange? range;
}

Future<_Result> _open(WidgetTester tester, {DateTimeRange? initial, double textScale = 1}) async {
  tester.view.physicalSize = const Size(360, 640) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final result = _Result();
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result.range = await showTripDateSheet(context, initial: initial, today: _today),
          child: const Text('Mở'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở'));
  await tester.pumpAndSettle();
  return result;
}

VoidCallback? _confirm(WidgetTester tester) => tester.widget<AppButton>(find.byType(AppButton)).onPressed;

void main() {
  testWidgets('AC11: chạm ngày đi rồi ngày về, câu phụ đổi theo, trả đúng khoảng', (tester) async {
    final result = await _open(tester);
    expect(find.text('Tháng 12, 2026'), findsOneWidget);
    expect(find.text('Chạm ngày đi, rồi chạm ngày về'), findsOneWidget);
    expect(_confirm(tester), isNull);

    await tapTripDay(tester, DateTime(2026, 12, 24));
    expect(find.text('Chạm ngày về. Đi trong ngày thì chạm lại ngày này.'), findsOneWidget);
    expect(_confirm(tester), isNull);

    await tapTripDay(tester, DateTime(2026, 12, 29));
    await tester.tap(find.text('Chọn 6 ngày'));
    await tester.pumpAndSettle();
    expect(result.range, DateTimeRange(start: DateTime(2026, 12, 24), end: DateTime(2026, 12, 29)));
  });

  testWidgets('AC11: chạm lại cùng ngày là đi trong ngày; khoảng qua tháng sau vẫn chọn được', (tester) async {
    await _open(tester);
    await tapTripDay(tester, DateTime(2026, 12, 24));
    await tapTripDay(tester, DateTime(2026, 12, 24));
    expect(find.text('Chọn 1 ngày'), findsOneWidget);

    await tapTripDay(tester, DateTime(2026, 12, 30));
    await tapTripDay(tester, DateTime(2027, 1, 2));
    expect(find.text('Tháng 1, 2027'), findsOneWidget);
    expect(find.text('Chọn 4 ngày'), findsOneWidget);
  });

  testWidgets('AC12: ngày đi 24/12 thì ngày về 6/1 được, 7/1 báo tối đa 14 ngày', (tester) async {
    await _open(tester);
    await tapTripDay(tester, DateTime(2026, 12, 24));
    await tapTripDay(tester, DateTime(2027, 1, 7));
    expect(find.text(L10n.max14Days), findsOneWidget);
    expect(_confirm(tester), isNull);

    await tapTripDay(tester, DateTime(2027, 1, 6));
    expect(find.text(L10n.max14Days), findsNothing);
    expect(find.text('Chọn 14 ngày'), findsOneWidget);
  });

  testWidgets('AC12: ngày đã qua bị khoá, không lùi được trước tháng này', (tester) async {
    await _open(tester);
    await tester.tap(tripDay(DateTime(2026, 12, 12)), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Chạm ngày đi, rồi chạm ngày về'), findsOneWidget);
    expect(tester.widget<IconButton>(monthButton(L10n.previousMonth)).onPressed, isNull);
  });

  testWidgets('Chuyến đang đi: mở đúng khoảng cũ dù ngày đi đã qua', (tester) async {
    await _open(tester, initial: DateTimeRange(start: DateTime(2026, 12, 2), end: DateTime(2026, 12, 14)));
    expect(find.text('Chọn 13 ngày'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC12: khoảng cũ dài quá 14 ngày thì báo ngay và nút mờ', (tester) async {
    await _open(tester, initial: DateTimeRange(start: DateTime(2026, 12, 14), end: DateTime(2026, 12, 29)));
    expect(find.text(L10n.max14Days), findsOneWidget);
    expect(_confirm(tester), isNull);
  });

  testWidgets('AC13: 360×640, chữ 130%: dòng báo quá 14 ngày nằm trong màn', (tester) async {
    await _open(tester, textScale: 1.3);
    await tapTripDay(tester, DateTime(2026, 12, 14));
    await tapTripDay(tester, DateTime(2026, 12, 31));
    expect(find.text(L10n.max14Days).hitTestable(), findsOneWidget);
  });

  testWidgets('AC13: 360×640, chữ 130%: tấm lịch không tràn, ô ngày cao ít nhất 48dp', (tester) async {
    await _open(tester, textScale: 1.3);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(tripDay(DateTime(2026, 12, 24))).height, greaterThanOrEqualTo(48));
  });
}
