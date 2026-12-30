// TASK-149 · TC-T149-1 đến 6, 18: hộp thông báo qua notification-api v0.1 §2.1–2.3.
// TASK-150 · TC-T150-1, 2: số chưa đọc §2.4.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/notifications/data/notification_api.dart';
import 'package:travel_connect/core/shared/notifications/data/remote_notification_repository.dart';
import 'package:travel_connect/core/shared/notifications/domain/notification_models.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';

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

ResponseBody _data(Object? data) => _json({'success': true, 'data': data});

(RemoteNotificationRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteNotificationRepository(api: NotificationApi(client)), adapter);
}

Map<String, Object?> _notification(
  String id, {
  String kind = 'profile',
  String? postId,
  String? accountId = 'a2',
  String? readAt,
}) => {
  'id': id,
  'type': 'profile.follower.new',
  'title': 'Hà',
  'body': 'đã theo dõi bạn',
  'actor': {'accountId': 'a2', 'displayName': 'Hà', 'username': 'ha.tran', 'isFollowing': false},
  'groupedCount': 1,
  'target': {
    'kind': kind,
    'available': true,
    'tripId': null,
    'jobId': null,
    'postId': postId,
    'commentId': null,
    'accountId': accountId,
  },
  'readAt': readAt,
  'createdAt': '2027-01-08T09:00:00Z',
  'fieldLa': 'bỏ qua',
};

const _base = 'https://api.example.com/api/app/v1/notification/notifications';

void main() {
  test('TC-T149-1: trang đầu gọi limit=20, offset=0, giữ thứ tự máy chủ và total', () async {
    final (repo, adapter) = _repo(
      (_) => _json({
        'success': true,
        'data': [_notification('n2'), _notification('n1')],
        'pagination': {'limit': 20, 'offset': 0, 'total': 5},
      }),
    );

    final result = await repo.fetchPage(limit: 20, offset: 0);

    expect(adapter.requests, hasLength(1));
    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.uri.toString(), '$_base?limit=20&offset=0');
    final page = (result as Ok<NotificationPage>).value;
    expect(page.items.map((n) => n.id), ['n2', 'n1']);
    expect(page.total, 5);
  });

  test('TC-T149-2: dòng chưa đọc có đích post đọc đúng kind, postId, available', () async {
    final (repo, _) = _repo(
      (_) => _json({
        'success': true,
        'data': [_notification('n1', kind: 'post', postId: 'p1', accountId: null)],
        'pagination': {'limit': 20, 'offset': 0, 'total': 1},
      }),
    );

    final item = ((await repo.fetchPage()) as Ok<NotificationPage>).value.items.single;

    expect(item.isUnread, isTrue);
    expect(item.target.kind, 'post');
    expect(item.target.postId, 'p1');
    expect(item.target.available, isTrue);
    expect(item.target.accountId, isNull);
    expect(item.createdAt, DateTime.utc(2027, 1, 8, 9));
  });

  test('TC-T149-3: markRead gọi POST …/n1/read không Idempotency-Key, trả dòng đã đọc và unreadCount', () async {
    final (repo, adapter) = _repo(
      (_) => _data({'notification': _notification('n1', readAt: '2027-01-08T09:05:00Z'), 'unreadCount': 2}),
    );

    final result = await repo.markRead('n1');

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.toString(), '$_base/n1/read');
    expect(request.headers.containsKey('Idempotency-Key'), isFalse);
    final value = (result as Ok<({AppNotification notification, int unreadCount})>).value;
    expect(value.notification.readAt, isNotNull);
    expect(value.notification.isUnread, isFalse);
    expect(value.unreadCount, 2);
  });

  test('TC-T149-3: mã thông báo được mã hoá khi ghép vào đường dẫn', () async {
    final (repo, adapter) = _repo((_) => _data({'notification': _notification('a/b'), 'unreadCount': 0}));

    await repo.markRead('a/b');

    expect(adapter.requests.single.uri.toString(), '$_base/a%2Fb/read');
  });

  test('TC-T149-4: markRead 404 NOTIFICATION_NOT_FOUND trả ApiFailure đúng mã và câu', () async {
    final (repo, _) = _repo(
      (_) => _json({
        'success': false,
        'error': {'code': 'NOTIFICATION_NOT_FOUND', 'messageVi': 'Thông báo này không còn.'},
      }, status: 404),
    );

    final failure = (await repo.markRead('n9') as Err).failure;

    expect(failure, isA<ApiFailure>());
    expect((failure as ApiFailure).code, 'NOTIFICATION_NOT_FOUND');
    expect(failure.messageVi, 'Thông báo này không còn.');
  });

  test('TC-T149-5: readAll gọi POST …/read-all không body, không Idempotency-Key, trả (3, 0)', () async {
    final (repo, adapter) = _repo((_) => _data({'markedCount': 3, 'unreadCount': 0}));

    final result = await repo.readAll();

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.toString(), '$_base/read-all');
    expect(request.data, isNull);
    expect(request.headers.containsKey('Idempotency-Key'), isFalse);
    expect((result as Ok<({int markedCount, int unreadCount})>).value, (markedCount: 3, unreadCount: 0));
  });

  test('TC-T149-6: danh sách trả 500 thì ServerFailure', () async {
    final (repo, _) = _repo(
      (_) => _json({
        'success': false,
        'error': {'code': 'COMMON_INTERNAL_ERROR', 'messageVi': 'Lỗi máy chủ.'},
      }, status: 500),
    );

    expect((await repo.fetchPage() as Err).failure, isA<ServerFailure>());
  });

  test('sai hình dạng contract thì ServerFailure, không ném', () async {
    final (repo, _) = _repo((_) => _json({'success': true, 'data': [{'id': 1}], 'pagination': {'total': 1}}));

    expect((await repo.fetchPage() as Err).failure, isA<ServerFailure>());
  });

  test('TC-T150-1: số chưa đọc gọi đúng một GET …/notification/unread-count, trả Ok(3)', () async {
    final (repo, adapter) = _repo((_) => _data({'unreadCount': 3}));

    final result = await repo.fetchUnreadCount();

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.uri.toString(), 'https://api.example.com/api/app/v1/notification/unread-count');
    expect((result as Ok<int>).value, 3);
  });

  test('TC-T150-2: số chưa đọc trả 500 thì ServerFailure', () async {
    final (repo, _) = _repo(
      (_) => _json({
        'success': false,
        'error': {'code': 'COMMON_INTERNAL_ERROR', 'messageVi': 'Lỗi máy chủ.'},
      }, status: 500),
    );

    expect((await repo.fetchUnreadCount() as Err).failure, isA<ServerFailure>());
  });

  for (final (name, overrides) in [('bản thật', remoteOverrides), ('bản dev', devOverrides)]) {
    test('TC-T149-18: $name đọc hộp thông báo từ backend', () {
      final container = ProviderContainer(overrides: overrides);
      addTearDown(container.dispose);

      expect(container.read(notificationRepositoryProvider), isA<RemoteNotificationRepository>());
    });
  }

  test('TC-T171-1, 2: ảnh người gửi lấy thumbUrl; không có, hỏng hoặc do hệ thống thì chưa có ảnh; đọc xong còn ảnh', () async {
    const avatar = {'mediaId': 'm', 'url': 'https://i.test/a', 'thumbUrl': 'https://i.test/t'};
    Map<String, Object?> row(Object? actor) => {..._notification('n1'), 'actor': actor};
    final (repo, _) = _repo(
      (_) => _json({
        'success': true,
        'data': [
          row({'accountId': 'a2', 'displayName': 'Hà', 'avatar': avatar}),
          row({'accountId': 'a2', 'displayName': 'Hà', 'avatar': {...avatar, 'thumbUrl': null}}),
          row({'accountId': 'a2', 'displayName': 'Hà', 'avatar': null}),
          row(null),
          row(<String, Object?>{}),
          row({'avatar': <String, Object?>{}}),
        ],
        'pagination': {'limit': 20, 'offset': 0, 'total': 6},
      }),
    );

    final items = ((await repo.fetchPage()) as Ok<NotificationPage>).value.items;
    expect(items.map((n) => n.actorPhotoUrl), ['https://i.test/t', 'https://i.test/a', null, null, null, null]);
    expect(items.first.read(DateTime.utc(2027)).actorPhotoUrl, 'https://i.test/t');

    final (marking, _) = _repo((_) => _data({'notification': row({'avatar': avatar}), 'unreadCount': 0}));
    final read = (await marking.markRead('n1') as Ok<({AppNotification notification, int unreadCount})>).value;
    expect(read.notification.actorPhotoUrl, 'https://i.test/t');
  });

  test('§6 mục 3: actor sai kiểu thì coi như không có ảnh, không làm hỏng cả hộp thông báo', () async {
    final broken = <Object>[
      'Hà',
      <Object?>[],
      {'avatar': 'https://i.test/a'},
      {'avatar': {'thumbUrl': 7}},
    ];
    final (repo, _) = _repo(
      (_) => _json({
        'success': true,
        'data': [for (final actor in broken) {..._notification('n1'), 'actor': actor}],
        'pagination': {'limit': 20, 'offset': 0, 'total': broken.length},
      }),
    );
    final items = ((await repo.fetchPage()) as Ok<NotificationPage>).value.items;
    expect(items, hasLength(broken.length));
    expect(items.map((n) => n.actorPhotoUrl), everyElement(isNull));
  });
}
