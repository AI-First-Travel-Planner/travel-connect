// TASK-199 · Kết nối tức thì: hello, nhịp tim, nối lại, ra nền, hết phiên, và vé chỉ gửi đúng máy chủ.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/logger/debug_log_redactor.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/realtime/realtime_session_controller.dart';
import 'package:travel_connect/core/realtime/realtime_ticket_api.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';

import '../../features/chat/chat_thread_harness.dart' show ManualTimers;
import 'fake_realtime.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.url);

  final String url;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? body, Future<void>? cancel) async =>
      ResponseBody.fromString(
        jsonEncode({
          'success': true,
          'data': {'ticket': 've-1', 'expiresInSeconds': 30, 'url': url},
        }),
        200,
      );

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeRealtime server;
  late ManualTimers timers;
  late ProviderContainer container;

  RealtimeSessionController controller() => container.read(realtimeSessionProvider.notifier);
  bool live() => container.read(realtimeSessionProvider);

  setUp(() async {
    server = FakeRealtime();
    timers = ManualTimers();
    container = ProviderContainer(
      overrides: [...server.overrides, realtimeTimerProvider.overrideWithValue(timers.create)],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    container.listen(realtimeSessionProvider, (_, _) {});
    await pumpEventQueue();
  });

  test('dùng được sau hello; ping mỗi 25 giây, quá hạn pong thì xin vé mới và nối lại', () async {
    expect(live(), isFalse);
    server.last.hello();
    expect((live(), timers.delays.last), (true, const Duration(seconds: 25)));

    await timers.fire();
    expect(server.last.sent, ['{"type":"ping"}']);
    await timers.fire();
    expect((live(), server.last.closed), (false, true));
    expect(timers.delays.last.inMilliseconds, inInclusiveRange(800, 1200));

    await timers.fire();
    expect((server.tickets, server.connections.length), (2, 2));
  });

  test('AC-3: ra nền, hết phiên thì đóng kết nối và huỷ hẹn giờ', () async {
    server.last.hello();
    controller().setForeground(false);
    expect((live(), server.last.closed, timers.isPending), (false, true, false));

    controller().setForeground(true);
    await pumpEventQueue();
    final old = server.last..hello();
    container.invalidate(communitySessionProvider);
    await pumpEventQueue();
    expect((old.closed, live(), server.connections.length), (true, false, 3));
  });

  test('bị thay bởi chính máy này thì không tự nối lại; rớt với mã 1011 thì nối lại', () async {
    server.last
      ..hello()
      ..drop(1011);
    await pumpEventQueue();
    expect((live(), timers.isPending), (false, true));
    await timers.fire();
    server.last
      ..hello()
      ..drop(4409);
    await pumpEventQueue();
    expect((live(), timers.isPending), (false, false));
  });

  test('AC-5: bắt tay hỏng thì lùi dần và xin vé mới; theo Retry-After; hết phiên thì thôi', () async {
    server.refuse = true;
    server.last.drop(null);
    await pumpEventQueue();
    await timers.fire();
    expect(timers.delays.last.inMilliseconds, inInclusiveRange(1600, 2400));
    server.failure = const ApiFailure(code: 'COMMON_RATE_LIMITED', retryAfter: Duration(seconds: 60));
    await timers.fire();
    expect(timers.delays.last, const Duration(seconds: 60));
    server.failure = const UnauthenticatedFailure(code: 'AUTH_TOKEN_EXPIRED');
    await timers.fire();
    expect(timers.isPending, isFalse);
  });

  test('vé chỉ gắn vào địa chỉ WSS của đúng máy chủ, và bị che trong log', () async {
    Future<Result<Uri>> issue(String url) => RealtimeTicketApi(
          ApiClient(baseUrl: 'https://api.test', tokens: const StaticAccessTokenSource('t'), adapter: _Adapter(url)),
        ).issue('d1');

    expect(
      (await issue('wss://api.test/api/app/v1/realtime/socket') as Ok<Uri>).value.toString(),
      'wss://api.test/api/app/v1/realtime/socket?ticket=ve-1',
    );
    for (final url in [
      'ws://api.test/api/app/v1/realtime/socket',
      'wss://evil.test/api/app/v1/realtime/socket',
      'wss://api.test/khac',
    ]) {
      expect(await issue(url), isA<Err<Uri>>(), reason: url);
    }
    expect(const DebugLogRedactor().body('{"data":{"ticket":"ve-1"}}', isRequest: false), isNot(contains('ve-1')));
  });
}
