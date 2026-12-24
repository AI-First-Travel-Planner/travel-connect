// TASK-002 · TC-04, TC-05: đổi lỗi và envelope về Failure, repository không throw.

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _body(String text, int status) => ResponseBody.fromString(
      text,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

ApiClient _client(ResponseBody Function(RequestOptions) handler) => ApiClient(
      baseUrl: 'https://api.test',
      tokens: StaticAccessTokenSource(null),
      adapter: _Adapter(handler),
    );

Failure _failureOf(Result<int> result) {
  expect(result, isA<Err<int>>());
  return (result as Err<int>).failure;
}

/// Ví dụ account.md §3.6 chép ở fixture, đổi `messageEn`/`messageVi` theo từng ca.
String _profileInvalid({Object? messageEn, Object? messageVi = 'Hồ sơ có trường chưa hợp lệ.'}) {
  final json = jsonDecode(File('assets/fixtures/common/error_profile_invalid.json').readAsStringSync()) as Map<String, dynamic>;
  final error = json['error'] as Map<String, dynamic>;
  error['messageEn'] = messageEn;
  error['messageVi'] = messageVi;
  return jsonEncode(json);
}

const _key = '01940000-0000-7000-8000-00000000000a';

int _parse(Object? data) => (data! as Map<String, dynamic>)['a'] as int;

void main() {
  group('TC-04 · envelope lỗi 422', () {
    test('Err(api) mang đúng code, messageVi và từng fieldError', () async {
      final result = await _client((_) => _body(_profileInvalid(), 422)).post<int>('/x', idempotencyKey: _key, parse: _parse);

      final failure = _failureOf(result);
      expect(failure, isA<ApiFailure>());
      failure as ApiFailure;
      expect(failure.code, 'ACCOUNT_PROFILE_INVALID');
      expect(failure.displayMessage, 'Hồ sơ có trường chưa hợp lệ.');
      expect(failure.fieldErrors.length, 2);
      expect(failure.fieldErrors[0].field, 'age');
      expect(failure.fieldErrors[0].code, 'ACCOUNT_PROFILE_AGE_OUT_OF_RANGE');
      expect(failure.fieldErrors[0].messageVi, 'Tuổi không hợp lệ.');
      expect(failure.correlationId, 'c-01940000-0000-7000-8000-000000000002');
    });

    test('messageVi rỗng và messageEn null thì displayMessage là null, không phải chuỗi rỗng', () async {
      final result = await _client((_) => _body(_profileInvalid(messageVi: ''), 422)).post<int>('/x', idempotencyKey: _key, parse: _parse);

      expect(_failureOf(result).displayMessage, isNull);
    });

    test('messageVi rỗng, messageEn có chữ thì dùng messageEn (BR-02)', () async {
      final result = await _client((_) => _body(_profileInvalid(messageVi: '', messageEn: 'Invalid.'), 422)).post<int>('/x', idempotencyKey: _key, parse: _parse);

      expect(_failureOf(result).displayMessage, 'Invalid.');
    });

    test('envelope không có details thì fieldErrors rỗng', () async {
      final result = await _client(
        (_) => _body('{"success":false,"error":{"code":"COMMON_VALIDATION_FAILED","messageVi":"Sai."}}', 422),
      ).get<int>('/x', parse: _parse);

      final failure = _failureOf(result) as ApiFailure;
      expect(failure.code, 'COMMON_VALIDATION_FAILED');
      expect(failure.fieldErrors, isEmpty);
    });
  });

  group('TC-05 · bảng lỗi §7', () {
    test('connectionError thì offline', () async {
      final result = await _client(
        (o) => throw DioException.connectionError(requestOptions: o, reason: 'no route'),
      ).get<int>('/x', parse: _parse);

      expect(_failureOf(result), isA<OfflineFailure>());
    });

    test('SocketException bọc trong DioException.unknown cũng là offline', () async {
      final result = await _client(
        (o) => throw DioException(requestOptions: o, error: const SocketException('down')),
      ).get<int>('/x', parse: _parse);

      expect(_failureOf(result), isA<OfflineFailure>());
    });

    test('hết thời gian nhận thì network', () async {
      final result = await _client(
        (o) => throw DioException.receiveTimeout(timeout: const Duration(seconds: 1), requestOptions: o),
      ).get<int>('/x', parse: _parse);

      expect(_failureOf(result), isA<NetworkFailure>());
    });

    test('huỷ request về network (giả định A6)', () async {
      final result = await _client(
        (o) => throw DioException.requestCancelled(requestOptions: o, reason: 'huỷ'),
      ).get<int>('/x', parse: _parse);

      expect(_failureOf(result), isA<NetworkFailure>());
    });

    test('401 AUTH_TOKEN_EXPIRED thì unauthenticated', () async {
      final result = await _client(
        (_) => _body('{"success":false,"error":{"code":"AUTH_TOKEN_EXPIRED","messageVi":"Phiên hết hạn."}}', 401),
      ).get<int>('/x', parse: _parse);

      final failure = _failureOf(result);
      expect(failure, isA<UnauthenticatedFailure>());
      expect((failure as UnauthenticatedFailure).code, 'AUTH_TOKEN_EXPIRED');
      expect(failure.displayMessage, 'Phiên hết hạn.');
    });

    test('401 mã khác (vd sai mật khẩu) là api, để feature tự xử lý', () async {
      final result = await _client(
        (_) => _body('{"success":false,"error":{"code":"AUTH_INVALID_CREDENTIALS","messageVi":"Sai mật khẩu."}}', 401),
      ).get<int>('/x', parse: _parse);

      expect(_failureOf(result), isA<ApiFailure>());
    });

    test('5xx có envelope thì server kèm code và messageVi', () async {
      final result = await _client(
        (_) => _body('{"success":false,"error":{"code":"COMMON_SERVICE_UNAVAILABLE","messageVi":"Dịch vụ tạm thời gián đoạn, vui lòng thử lại."}}', 503),
      ).get<int>('/x', parse: _parse);

      final failure = _failureOf(result) as ServerFailure;
      expect(failure.code, 'COMMON_SERVICE_UNAVAILABLE');
      expect(failure.displayMessage, 'Dịch vụ tạm thời gián đoạn, vui lòng thử lại.');
    });

    test('500 body không phải envelope thì server với code null', () async {
      final result = await _client((_) => _body('<html>', 500)).get<int>('/x', parse: _parse);

      final failure = _failureOf(result) as ServerFailure;
      expect(failure.code, isNull);
      expect(failure.displayMessage, isNull);
    });

    test('4xx body không phải envelope cũng là server với code null', () async {
      final result = await _client((_) => _body('', 404)).get<int>('/x', parse: _parse);

      expect((_failureOf(result) as ServerFailure).code, isNull);
    });

    test('200 success:true thì Ok, field lạ trong envelope bỏ qua', () async {
      final plain = await _client((_) => _body('{"success":true,"data":{"a":1}}', 200)).get<int>('/x', parse: _parse);
      final extra = await _client((_) => _body('{"success":true,"data":{"a":1},"b":2}', 200)).get<int>('/x', parse: _parse);

      expect((plain as Ok<int>).value, 1);
      expect((extra as Ok<int>).value, 1);
    });

    test('200 nhưng parse ném lỗi thì server với code null, không throw', () async {
      final result = await _client((_) => _body('{"success":true,"data":{"b":1}}', 200)).get<int>('/x', parse: _parse);

      expect((_failureOf(result) as ServerFailure).code, isNull);
    });

    test('204 không body thì Ok(parse(null)), không phải server (contract account/place/profile/saved)', () async {
      final result = await _client((_) => _body('', 204)).get<bool>('/x', parse: (data) => data == null);

      expect(result, isA<Ok<bool>>());
      expect((result as Ok<bool>).value, isTrue);
    });

    test('200 body rỗng cũng là Ok(parse(null))', () async {
      final result = await _client((_) => _body('  ', 200)).get<bool>('/x', parse: (data) => data == null);

      expect(result, isA<Ok<bool>>());
    });

    test('204 mà parse không chấp nhận null thì server, không throw', () async {
      final result = await _client((_) => _body('', 204)).get<int>('/x', parse: _parse);

      expect(_failureOf(result), isA<ServerFailure>());
    });

    test('204 trên POST có key vẫn Ok', () async {
      final result = await _client((_) => _body('', 204)).post<bool>('/x', idempotencyKey: _key, parse: (data) => data == null);

      expect(result, isA<Ok<bool>>());
    });

    test('200 mà body không phải envelope thì server', () async {
      final result = await _client((_) => _body('[]', 200)).get<int>('/x', parse: _parse);

      expect(_failureOf(result), isA<ServerFailure>());
    });
  });

  // TASK-026 · TC-07: `PATCH` cần `application/merge-patch+json` (trip-api §2.5).
  group('TASK-026 TC-07 · patch(contentType:)', () {
    Future<RequestOptions> sent(Future<void> Function(ApiClient client) call) async {
      late RequestOptions request;
      final client = _client((options) {
        request = options;
        return _body('{"success":true,"data":{"a":1}}', 200);
      });
      await call(client);
      return request;
    }

    test('gắn đúng Content-Type được truyền', () async {
      final request = await sent(
        (c) => c.patch<int>('/x', body: {'a': null}, contentType: 'application/merge-patch+json', parse: _parse),
      );

      expect(request.contentType, 'application/merge-patch+json');
      expect(request.headers['content-type'], 'application/merge-patch+json');
    });

    test('không truyền contentType thì như cũ', () async {
      final request = await sent((c) => c.patch<int>('/x', body: {'a': 1}, parse: _parse));

      expect(request.contentType, 'application/json');
    });
  });
}
