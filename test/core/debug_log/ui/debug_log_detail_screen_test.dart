import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/logger/debug_logger.dart';
import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_detail_screen.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_style.dart';

import '../../../support/fake_debug_log.dart';

Future<void> _pump(WidgetTester tester, DebugLogger logger, int entryId) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: DebugLogStyle.theme(),
      home: DebugLogDetailScreen(logger: logger, entryId: entryId),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('hiện đầy đủ: overview · header · body · cURL', (tester) async {
    final logger = seededDebugLogger();
    await _pump(tester, logger, fakePrivateNetworkEntryId(logger));

    expect(find.text('Tổng quan'), findsOneWidget);
    expect(find.text('Header gửi đi'), findsOneWidget);
    expect(find.text('Nội dung trả về'), findsOneWidget);
    expect(find.textContaining('TRIP_VERSION_CONFLICT'), findsOneWidget);
    expect(find.text('Sao chép cURL'), findsOneWidget);
    expect(find.text('Sao chép mục'), findsOneWidget);
  });

  testWidgets('response về lúc màn đang mở ⇒ màn tự cập nhật', (tester) async {
    final logger = DebugLogger(clock: () => fakeLogTime(0));
    final id = logger.startNetwork(
      const NetworkDetail(
        method: 'GET',
        url: '$fakeApiBase/content/banners',
        requestHeaders: {},
      ),
    );
    await _pump(tester, logger, id);
    expect(find.text('đang chờ'), findsOneWidget);

    logger.completeNetwork(
      id,
      (r) => r.complete(statusCode: 200, durationMs: 42),
    );
    await tester.pumpAndSettle();
    expect(find.text('đang chờ'), findsNothing);
    expect(find.text('42 ms'), findsOneWidget);
  });

  testWidgets('entry bị đè khỏi buffer ⇒ báo, không crash', (tester) async {
    final logger = seededDebugLogger();
    await _pump(tester, logger, 9999);
    expect(find.text('Mục này không còn trong bộ nhớ'), findsWidgets);
  });

  group('a11y', () {
    testWidgets('tap target + tương phản chữ', (tester) async {
      final logger = seededDebugLogger();
      await _pump(tester, logger, fakePrivateNetworkEntryId(logger));

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  });
}
