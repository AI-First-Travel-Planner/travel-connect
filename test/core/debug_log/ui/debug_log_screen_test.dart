import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/export/log_exporter.dart';
import 'package:travel_connect/core/debug_log/logger/debug_logger.dart';
import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_detail_screen.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_entry_tile.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_screen.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_style.dart';

DebugLogger _seed() {
  final logger = DebugLogger();
  for (var i = 0; i < 600; i++) {
    logger.log('console $i');
  }
  final id = logger.startNetwork(
    const NetworkDetail(
      method: 'POST',
      url: 'https://api.test/trip/trips',
      requestHeaders: {'Authorization': '***'},
      requestBody: '{\n  "placeId": "pl-889"\n}',
    ),
  );
  logger.completeNetwork(
    id,
    (r) => r.complete(
      statusCode: 422,
      durationMs: 311,
      responseBody: '{\n  "error": {\n    "code": "TRIP_VERSION_CONFLICT"\n  }\n}',
    ),
  );
  return logger;
}

Future<void> _pump(WidgetTester tester, DebugLogger logger) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: DebugLogStyle.theme(),
      home: DebugLogScreen(
        logger: logger,
        exporter: const LogExporter(flavorName: 'test'),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  group('a11y', () {
    testWidgets('tap target + tương phản chữ', (tester) async {
      await _pump(tester, _seed());

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  });

  testWidgets('500 entry: list chỉ dựng dòng đang thấy, mỗi dòng là section '
      'rút gọn (không dựng body)', (tester) async {
    await _pump(tester, _seed());

    expect(find.text('Log (500)'), findsOneWidget);
    final built = find.byType(DebugLogEntryTile).evaluate().length;
    expect(built, lessThan(40));
    // Dòng network rút gọn: meta + path, không có body.
    expect(find.textContaining('POST  422  311ms'), findsOneWidget);
    expect(find.textContaining('TRIP_VERSION_CONFLICT'), findsNothing);
  });

  testWidgets('chip Backend + ô tìm lọc danh sách', (tester) async {
    await _pump(tester, _seed());

    await tester.tap(find.text('Backend 1'));
    await tester.pump();
    expect(find.byType(DebugLogEntryTile), findsOneWidget);
    expect(find.text('Log (1/500)'), findsOneWidget);

    await tester.tap(find.text('Tất cả 500'));
    await tester.enterText(find.byType(TextField), 'console 42');
    await tester.pump();
    // Trần 500 ⇒ còn console 101…599: "console 42" khớp 420–429. Đo qua
    // tiêu đề — list lười dựng nên số tile trên màn test ít hơn số khớp.
    expect(find.text('Log (10/500)'), findsOneWidget);
  });

  testWidgets(
    'ấn vào dòng ⇒ màn chi tiết đầy đủ; nội dung sao chép được',
    (tester) async {
      await _pump(tester, _seed());

      await tester.tap(find.textContaining('POST  422'));
      await tester.pumpAndSettle();

      expect(find.byType(DebugLogDetailScreen), findsOneWidget);
      expect(find.text('Nội dung trả về'), findsOneWidget);
      expect(find.textContaining('TRIP_VERSION_CONFLICT'), findsOneWidget);

      final bodySection = find.ancestor(
        of: find.text('Nội dung trả về'),
        matching: find.byType(ListTile),
      );
      expect(
        find.descendant(of: bodySection, matching: find.byIcon(Icons.copy)),
        findsOneWidget,
      );
      expect(find.text('Sao chép cURL'), findsOneWidget);
    },
  );

  group('phạm vi', () {
    DebugLogger twoScreens() => DebugLogger()
      ..currentScreen = 1
      ..log('của màn trước')
      ..currentScreen = 2
      ..log('của màn này');

    testWidgets('mở ra thấy log cả app; Màn này thì chỉ còn log của màn đang xem', (tester) async {
      await _pump(tester, twoScreens());
      expect(find.text('Log (2)'), findsOneWidget);
      expect(find.text('Tất cả 2'), findsOneWidget);
      expect(find.text('của màn trước'), findsOneWidget);
      expect(find.text('của màn này'), findsOneWidget);

      await tester.tap(find.text('Màn này'));
      await tester.pumpAndSettle();
      expect(find.text('Log (1)'), findsOneWidget);
      expect(find.text('của màn trước'), findsNothing);

      await tester.tap(find.text('Cả app'));
      await tester.pumpAndSettle();
      expect(find.text('của màn trước'), findsOneWidget);
    });

    testWidgets('chọn Màn này mà màn chưa có log thì nói rõ, vẫn chia sẻ được cả app', (tester) async {
      await _pump(tester, twoScreens()..currentScreen = 3);
      expect(find.text(DebugLogStrings.emptyScreen), findsNothing);
      await tester.tap(find.text('Màn này'));
      await tester.pumpAndSettle();
      expect(find.text(DebugLogStrings.emptyScreen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.share));
      await tester.pumpAndSettle();
      expect(find.text('Chia sẻ tất cả (2)'), findsOneWidget);
    });
  });
}
