import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/logger/debug_logger.dart';
import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';

void main() {
  test('trần buffer: 600 dòng vào logger 500 ⇒ giữ 500 mới nhất, mới '
      'nhất trước', () {
    final logger = DebugLogger();
    for (var i = 0; i < 600; i++) {
      logger.log('dòng $i');
    }
    expect(logger.length, 500);
    expect(logger.entries.first.title, 'dòng 599');
    expect(logger.entries.last.title, 'dòng 100');
  });

  test('configure hạ trần giữ các entry mới nhất', () {
    final logger = DebugLogger();
    for (var i = 0; i < 10; i++) {
      logger.log('$i');
    }
    logger.configure(capacity: 3);
    expect(logger.entries.map((e) => e.title), ['9', '8', '7']);
  });

  test('completeNetwork điền response vào ĐÚNG entry, mức theo status', () {
    final logger = DebugLogger();
    final id = logger.startNetwork(
      const NetworkDetail(
        method: 'GET',
        url: 'https://api/x',
        requestHeaders: {},
      ),
    );
    logger.log('xen giữa');
    expect(logger.entries.last.network?.isPending, isTrue);

    logger.completeNetwork(
      id,
      (r) => r.complete(statusCode: 503, durationMs: 12),
    );
    final entry = logger.entries.firstWhere((e) => e.id == id);
    expect(entry.network?.statusCode, 503);
    expect(entry.network?.durationMs, 12);
    expect(entry.level, DebugLogLevel.error);
    expect(logger.length, 2);
  });

  test('completeNetwork cho entry đã bị đè là no-op', () {
    final logger = DebugLogger(capacity: 1);
    final id = logger.startNetwork(
      const NetworkDetail(
        method: 'GET',
        url: 'https://api/x',
        requestHeaders: {},
      ),
    );
    logger
      ..log('đè')
      ..completeNetwork(id, (r) => r.complete(statusCode: 200));
    expect(logger.entries.single.title, 'đè');
  });

  test('lỗi zone: recordError rồi logger.e(cùng exception) chỉ ra MỘT '
      'entry', () {
    final logger = DebugLogger();
    final error = StateError('boom');
    logger
      ..recordError(error, StackTrace.current, source: 'zone')
      ..e('Lỗi chưa bắt trong zone', error: error);
    expect(logger.length, 1);
    expect(logger.entries.single.category, DebugLogCategory.error);
    expect(logger.entries.single.errorType, 'StateError');
    expect(logger.entries.single.stackTrace, isNotNull);
  });

  test('muteConsoleDuring nuốt console, không nuốt lỗi', () {
    final logger = DebugLogger()
      ..muteConsoleDuring(() => DebugLogger().log('khác instance'));
    logger.muteConsoleDuring(() {
      logger
        ..log('bị nuốt')
        ..recordError(Exception('x'), null, source: 'flutter');
    });
    expect(logger.entries.map((e) => e.category), [DebugLogCategory.error]);
  });

  test('notify gộp trong một microtask (log giữa lúc build không '
      'setState đồng bộ)', () async {
    final logger = DebugLogger();
    var notified = 0;
    logger.addListener(() => notified++);
    for (var i = 0; i < 50; i++) {
      logger.log('$i');
    }
    expect(notified, 0);
    await Future<void>.delayed(Duration.zero);
    expect(notified, 1);
  });

  test('clear xoá hết', () {
    final logger = DebugLogger()
      ..log('a')
      ..clear();
    expect(logger.length, 0);
  });
}
