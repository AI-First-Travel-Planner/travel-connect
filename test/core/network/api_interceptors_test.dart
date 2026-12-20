// TASK-002 · TC-01..TC-03: 4 header của ApiClient (NFR-13 Idempotency-Key, NFR-02 không log).

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/result.dart';

final _uuidV7 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

/// Adapter giả: ghi lại RequestOptions đã gửi, trả response theo [handler].
class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.handler);

  final ResponseBody Function(RequestOptions options, int callIndex) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options, requests.length - 1);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(String body, {int status = 200}) => ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

ResponseBody _ok(RequestOptions _, int _) => _json('{"success":true,"data":1}');

ApiClient _client(_RecordingAdapter adapter, {String? token = 'mock:user-a'}) => ApiClient(
      baseUrl: 'https://api.test',
      tokens: StaticAccessTokenSource(token),
      adapter: adapter,
    );

const _key = '01940000-0000-7000-8000-00000000000a';

int _parse(Object? data) => data as int;

void main() {
  group('uuid v7', () {
    test('đúng dạng 8-4-4-4-12, phiên bản 7, variant 10, mỗi lần một giá trị mới', () {
      final ids = {for (var i = 0; i < 50; i++) generateUuidV7()};
      expect(ids.length, 50);
      for (final id in ids) {
        expect(id, matches(_uuidV7));
      }
    });

    test('48 bit đầu là mili giây của thời điểm truyền vào', () {
      final at = DateTime.fromMillisecondsSinceEpoch(0x0194_0000_0000, isUtc: true);
      final id = generateUuidV7(now: at);
      expect(id.substring(0, 13), '01940000-0000');
    });
  });

  group('TC-01 · Authorization, X-Correlation-Id, Accept-Language', () {
    test('GET có token: gắn Bearer, vi, UUIDv7; hai request có correlation khác nhau', () async {
      final adapter = _RecordingAdapter(_ok);
      final client = _client(adapter);

      await client.get<int>('/x', parse: _parse);
      await client.get<int>('/x', parse: _parse);

      final first = adapter.requests[0].headers;
      expect(first['Authorization'], 'Bearer mock:user-a');
      expect(first['Accept-Language'], 'vi');
      expect(first['X-Correlation-Id'], matches(_uuidV7));
      expect(adapter.requests[1].headers['X-Correlation-Id'], isNot(first['X-Correlation-Id']));
    });

    test('token null thì không gắn Authorization', () async {
      final adapter = _RecordingAdapter(_ok);
      await _client(adapter, token: null).get<int>('/x', parse: _parse);

      expect(adapter.requests.single.headers.containsKey('Authorization'), isFalse);
    });

    test('không gắn LogInterceptor (NFR-02)', () {
      final client = _client(_RecordingAdapter(_ok));
      expect(client.dio.interceptors.whereType<LogInterceptor>(), isEmpty);
    });
  });

  group('TC-02 · Idempotency-Key', () {
    // Đổi theo quyết định 20/12 của Sang (00-authority §A): key do repository sinh, interceptor không tự sinh.
    test('POST gắn đúng key caller truyền; GET không có key', () async {
      final adapter = _RecordingAdapter(_ok);
      final client = _client(adapter);

      await client.post<int>('/x', idempotencyKey: _key, parse: _parse);
      await client.get<int>('/x', parse: _parse);

      expect(adapter.requests[0].headers['Idempotency-Key'], _key);
      expect(adapter.requests[1].headers.containsKey('Idempotency-Key'), isFalse);
    });

    test('POST qua dio mà thiếu key là lỗi lập trình, không gửi request và không tự sinh key', () async {
      final adapter = _RecordingAdapter(_ok);
      final client = _client(adapter);

      await expectLater(client.dio.post<String>('/x'), throwsA(anything));

      expect(adapter.requests, isEmpty);
    });

    test('PUT, PATCH, DELETE không gắn key (contract chỉ đòi ở POST)', () async {
      final adapter = _RecordingAdapter(_ok);
      final client = _client(adapter);

      await client.put<int>('/x', parse: _parse);
      await client.patch<int>('/x', parse: _parse);
      await client.delete<int>('/x', parse: _parse);

      expect(adapter.requests.map((r) => r.method), ['PUT', 'PATCH', 'DELETE']);
      for (final r in adapter.requests) {
        expect(r.headers.containsKey('Idempotency-Key'), isFalse);
      }
    });
  });

  group('TC-03 · thử lại giữ nguyên Idempotency-Key', () {
    test('gọi lại post với key của lần đầu thì hai request cùng key', () async {
      final adapter = _RecordingAdapter(
        (o, i) => i == 0 ? _json('{"success":false,"error":{"code":"COMMON_SERVICE_UNAVAILABLE"}}', status: 503) : _ok(o, i),
      );
      final client = _client(adapter);

      final first = await client.post<int>('/x', idempotencyKey: _key, parse: _parse);
      expect(first, isA<Err<int>>());

      final second = await client.post<int>('/x', idempotencyKey: _key, parse: _parse);

      expect(second, isA<Ok<int>>());
      expect(adapter.requests[0].headers['Idempotency-Key'], _key);
      expect(adapter.requests[1].headers['Idempotency-Key'], _key);
    });

    test('gửi lại cùng RequestOptions bằng dio.fetch thì key không đổi', () async {
      final adapter = _RecordingAdapter(_ok);
      final client = _client(adapter);

      await client.post<int>('/x', idempotencyKey: _key, parse: _parse);
      final original = adapter.requests.first;

      await client.dio.fetch<String>(original);

      expect(adapter.requests.last.headers['Idempotency-Key'], _key);
    });
  });
}
