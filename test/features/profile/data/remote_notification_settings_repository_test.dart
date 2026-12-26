// TASK-102 · TC-01, TC-02, TC-04, TC-05, TC-08, TC-09: đọc và lưu loại thông báo qua notification-api v0.1 §2.6.

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/profile/data/notification_settings_api.dart';
import 'package:travel_connect/features/profile/data/remote_notification_settings_repository.dart';
import 'package:travel_connect/features/profile/domain/notification_settings.dart';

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

ResponseBody _ok(Object? data) => _json({'success': true, 'data': data});

(RemoteNotificationSettingsRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteNotificationSettingsRepository(api: NotificationSettingsApi(client)), adapter);
}

NotificationSettings _value(Result<NotificationSettings> result) => (result as Ok<NotificationSettings>).value;
Failure _failure(Result<NotificationSettings> result) => (result as Err<NotificationSettings>).failure;

void main() {
  test('TC-01 · đọc: đúng đường dẫn và hai giá trị', () async {
    final (repo, adapter) = _repo((_) => _ok({'tripChanges': true, 'community': false}));

    final settings = _value(await repo.fetch());

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/api/app/v1/notification/settings');
    expect(settings.tripChanges, isTrue);
    expect(settings.community, isFalse);
  });

  test('TC-02 · thiếu một công tắc, có field lạ: phần vắng là null, không phải tắt', () async {
    final (repo, _) = _repo((_) => _ok({'tripChanges': true, 'messages': true}));

    final settings = _value(await repo.fetch());

    expect(settings.tripChanges, isTrue);
    expect(settings.community, isNull);
  });

  for (final data in <Object?>[null, <Object>[], {'tripChanges': 'bật'}]) {
    test('phản hồi sai hình dạng ($data) là lỗi máy chủ, không throw', () async {
      final (repo, _) = _repo((_) => _ok(data));

      expect(_failure(await repo.fetch()), isA<ServerFailure>());
    });
  }

  for (final (kind, on, body) in [
    (NotificationKind.community, true, {'community': true}),
    (NotificationKind.tripChanges, false, {'tripChanges': false}),
  ]) {
    test('TC-04, TC-05 · lưu $kind gửi đúng một field', () async {
      final (repo, adapter) = _repo((_) => _ok({'tripChanges': false, 'community': true}));

      final settings = _value(await repo.update(kind, on: on));

      expect(adapter.requests.single.method, 'PATCH');
      expect(adapter.requests.single.path, '/api/app/v1/notification/settings');
      expect(adapter.requests.single.data, body);
      // TC-09: giá trị trả về là của máy chủ.
      expect(settings.tripChanges, isFalse);
      expect(settings.community, isTrue);
    });
  }

  test('TC-08 · 422 giữ mã và câu của máy chủ', () async {
    final (repo, _) = _repo((_) => _json({
          'success': false,
          'error': {'code': 'COMMON_VALIDATION_FAILED', 'messageVi': 'Dữ liệu chưa hợp lệ.'},
        }, status: 422));

    final failure = _failure(await repo.update(NotificationKind.community, on: true)) as ApiFailure;

    expect(failure.code, 'COMMON_VALIDATION_FAILED');
    expect(failure.displayMessage, 'Dữ liệu chưa hợp lệ.');
  });

  test('TC-08 · mất mạng', () async {
    final (repo, _) = _repo((_) => throw const SocketException('mất mạng'));

    expect(_failure(await repo.update(NotificationKind.community, on: true)), isA<OfflineFailure>());
  });
}
