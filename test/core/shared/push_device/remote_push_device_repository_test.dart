// TASK-153 · TC-T153-2, 9: `PUT`, `DELETE /notification/devices/{deviceId}` (notification-api v0.1 §2.5).

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/logger/debug_log_redactor.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/push_device/data/push_device_api.dart';
import 'package:travel_connect/core/shared/push_device/data/remote_push_device_repository.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';

const _id = '01900000-0000-7000-8000-00000000d001';
const _path = '/api/app/v1/notification/devices/$_id';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final ResponseBody Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

(RemotePushDeviceRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(baseUrl: 'https://api.example.com', tokens: const StaticAccessTokenSource('t'), adapter: adapter);
  addTearDown(client.close);
  return (RemotePushDeviceRepository(api: PushDeviceApi(client)), adapter);
}

void main() {
  test('TC-T153-2: PUT đúng path, thân đúng bốn field, không Idempotency-Key', () async {
    final (repo, adapter) = _repo(
      (_) => _json({
        'success': true,
        'data': {'deviceId': _id, 'permission': 'granted', 'updatedAt': '2027-01-08T09:05:00Z'},
      }),
    );

    final result = await repo.register(_id, fcmToken: 'fcm-1', permission: PushPermission.granted, appVersion: '1.0.0');

    expect(result, isA<Ok<void>>());
    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, _path);
    expect(request.data, {'fcmToken': 'fcm-1', 'permission': 'granted', 'platform': 'android', 'appVersion': '1.0.0'});
    expect(request.headers.keys, isNot(contains(ApiHeaderInterceptor.idempotencyKeyHeader)));
  });

  test('TC-T153-2: quyền của hệ điều hành đổi đúng sang PushPermission', () {
    PushPermission of(PushAuthorization a, {bool asked = true}) => pushPermissionFor(a, asked: asked);

    expect(of(PushAuthorization.authorized), PushPermission.granted);
    expect(of(PushAuthorization.provisional), PushPermission.granted);
    expect(of(PushAuthorization.denied), PushPermission.denied);
    expect(of(PushAuthorization.denied, asked: false), PushPermission.unknown);
    expect(of(PushAuthorization.notDetermined), PushPermission.unknown);
    expect(of(PushAuthorization.authorized, asked: false), PushPermission.granted);
  });

  test('DELETE đúng path, không thân; 404 trả mã NOTIFICATION_DEVICE_NOT_FOUND', () async {
    var status = 200;
    final (repo, adapter) = _repo(
      (_) => status == 200
          ? _json({
              'success': true,
              'data': {'deviceId': _id, 'deleted': true},
            })
          : _json({
              'success': false,
              'error': {'code': 'NOTIFICATION_DEVICE_NOT_FOUND', 'messageVi': 'Máy này chưa đăng ký nhận thông báo.'},
            }, status: 404),
    );

    expect(await repo.unregister(_id), isA<Ok<void>>());
    status = 404;
    final missing = await repo.unregister(_id);

    expect(adapter.requests.first.method, 'DELETE');
    expect(adapter.requests.first.path, _path);
    expect(adapter.requests.first.data, isNull);
    expect(((missing as Err<void>).failure as ApiFailure).code, 'NOTIFICATION_DEVICE_NOT_FOUND');
  });

  test('TC-T153-9: nhật ký gỡ lỗi che token FCM', () async {
    final (repo, adapter) = _repo((_) => _json({'success': true, 'data': null}));
    await repo.register(_id, fcmToken: 'fcm-bi-mat', permission: PushPermission.granted, appVersion: '1.0.0');

    final logged = const DebugLogRedactor().body(adapter.requests.single.data, isRequest: true)!;

    expect(logged, isNot(contains('fcm-bi-mat')));
    expect(logged, contains('***'));
    expect(logged, contains('android'));
    expect(logged, contains('1.0.0'));
  });
}
