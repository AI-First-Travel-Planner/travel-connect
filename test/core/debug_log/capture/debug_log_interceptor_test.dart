import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/capture/debug_log_interceptor.dart';
import 'package:travel_connect/core/debug_log/logger/debug_log_redactor.dart';
import 'package:travel_connect/core/debug_log/logger/debug_logger.dart';
import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';

/// Adapter giả — không gọi mạng thật.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, int status) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
    'set-cookie': ['sid=secret'],
  },
);

class _Broken extends DebugLogRedactor {
  @override
  String? body(Object? data, {required bool isRequest}) => throw StateError('hỏng');
}

void main() {
  late DebugLogger logger;
  late Dio dio;

  setUp(() {
    logger = DebugLogger(
      redactor: const DebugLogRedactor(exactKeys: {'phone'}),
    );
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..interceptors.add(
        DebugLogInterceptor(
          logger: logger,
        ),
      );
  });

  test('request + response gộp MỘT entry theo id: status · duration · '
      'header/body đã che', () async {
    dio.httpClientAdapter = _Adapter(
      (_) async => _json({'phone': '+84901234567', 'ok': true}, 200),
    );
    await dio.post<Object?>(
      '/me',
      data: {'password': 'x', 'name': 'A'},
      options: Options(headers: {'Authorization': 'Bearer t'}),
    );

    expect(logger.length, 1);
    final n = logger.entries.single.network;
    expect(n, isNotNull);
    expect(n?.method, 'POST');
    expect(n?.url, 'https://api.test/me');
    expect(n?.statusCode, 200);
    expect(n?.durationMs, isNotNull);
    expect(n?.requestHeaders['Authorization'], '***');
    expect(n?.requestBody, contains('"password": "***"'));
    expect(n?.requestBody, contains('"name": "A"'));
    expect(n?.responseBody, contains('"phone": "***"'));
    expect(n?.responseHeaders['set-cookie'], '***');
    expect(logger.entries.single.level, DebugLogLevel.info);
  });

  test('4xx ⇒ warning, 5xx ⇒ error, vẫn giữ body lỗi', () async {
    dio.httpClientAdapter = _Adapter(
      (o) async => _json({
        'error': {'code': 'X'},
      }, o.path == '/a' ? 422 : 503),
    );
    await expectLater(dio.get<Object?>('/a'), throwsA(isA<DioException>()));
    await expectLater(dio.get<Object?>('/b'), throwsA(isA<DioException>()));

    final byPath = {
      for (final e in logger.entries) Uri.parse(e.network?.url ?? '').path: e,
    };
    expect(byPath['/a']?.level, DebugLogLevel.warning);
    expect(byPath['/a']?.network?.statusCode, 422);
    expect(byPath['/a']?.network?.errorType, 'badResponse');
    expect(byPath['/a']?.network?.responseBody, contains('"code": "X"'));
    expect(byPath['/b']?.level, DebugLogLevel.error);
  });

  test('lỗi khi ghi log không làm hỏng lượt gọi', () async {
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..interceptors.add(DebugLogInterceptor(logger: DebugLogger(redactor: _Broken())))
      ..httpClientAdapter = _Adapter((_) async => _json({'ok': true}, 200));
    expect((await dio.get<Object?>('/x')).statusCode, 200);
  });

  test('timeout: không status, errorType ghi lại, mức error', () async {
    dio.httpClientAdapter = _Adapter(
      (o) async => throw DioException.connectionTimeout(
        timeout: const Duration(seconds: 15),
        requestOptions: o,
      ),
    );
    await expectLater(dio.get<Object?>('/slow'), throwsA(isA<DioException>()));
    final e = logger.entries.single;
    expect(e.network?.statusCode, isNull);
    expect(e.network?.errorType, 'connectionTimeout');
    expect(e.network?.isPending, isFalse);
    expect(e.level, DebugLogLevel.error);
  });

  test('gửi lại cùng RequestOptions (refresh 401) ⇒ entry MỚI, không đè '
      'entry cũ', () async {
    dio.httpClientAdapter = _Adapter((_) async => _json({'a': 1}, 200));
    final first = await dio.get<Object?>('/x');
    await dio.fetch<Object?>(first.requestOptions);
    expect(logger.length, 2);
    expect(logger.entries.map((e) => e.id).toSet().length, 2);
  });
}
