// TASK-101 · TC-01, TC-02, TC-07, TC-09, TC-11: đọc, bỏ chặn, chặn lại qua community-api v0.1.3 §2.3.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/profile/data/blocked_people_api.dart';
import 'package:travel_connect/features/profile/data/remote_blocked_people_repository.dart';
import 'package:travel_connect/features/profile/domain/blocked_people_repository.dart';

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

const _id = '01900000-0000-7000-8000-0000000a0001';

(RemoteBlockedPeopleRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteBlockedPeopleRepository(api: BlockedPeopleApi(client)), adapter);
}

Map<String, Object?> _page(List<Object?> data, {int total = 1}) => {
      'success': true,
      'data': data,
      'pagination': {'limit': 20, 'offset': 0, 'total': total},
    };

void main() {
  test('đọc danh sách: đúng đường dẫn, trang, thứ tự và tổng số', () async {
    final (repo, adapter) = _repo((_) => _json(_page([
          {'accountId': _id, 'displayName': 'Nam Phong', 'username': 'namphong', 'isFollowing': false},
          {'accountId': 'b', 'displayName': 'Lan Chi', 'username': 'lanchi', 'isFollowing': false},
        ], total: 25)));

    final page = ((await repo.fetch(offset: 19)) as Ok<BlockedPeoplePage>).value;

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/api/app/v1/community/me/blocks');
    expect(adapter.requests.single.queryParameters, {'limit': 20, 'offset': 19});
    expect(page.items.map((p) => p.displayName), ['Nam Phong', 'Lan Chi']);
    expect(page.items.first.username, 'namphong');
    expect(page.items.first.accountId, _id);
    expect(page.total, 25);
  });

  test('tên và tên người dùng null, có field lạ: vẫn đọc được', () async {
    final (repo, _) = _repo((_) => _json(_page([
          {'accountId': _id, 'displayName': null, 'username': null, 'isFollowing': false, 'laThem': 1},
        ])));

    final person = ((await repo.fetch()) as Ok<BlockedPeoplePage>).value.items.single;

    expect(person.displayName, isNull);
    expect(person.username, isNull);
  });

  test('phản hồi thiếu pagination là lỗi máy chủ, không throw', () async {
    final (repo, _) = _repo((_) => _json({'success': true, 'data': <Object>[]}));

    expect(((await repo.fetch()) as Err).failure, isA<ServerFailure>());
  });

  test('bỏ chặn gửi DELETE, chặn lại gửi PUT đúng tài khoản', () async {
    final (repo, adapter) = _repo((o) => _json({
          'success': true,
          'data': {'isBlocked': o.method == 'PUT'},
        }));

    expect(await repo.unblock(_id), isA<Ok<void>>());
    expect(await repo.block(_id), isA<Ok<void>>());

    expect(adapter.requests.map((r) => '${r.method} ${r.path}'), [
      'DELETE /api/app/v1/community/blocks/$_id',
      'PUT /api/app/v1/community/blocks/$_id',
    ]);
    expect(adapter.requests.map((r) => r.data), [null, null]);
  });

  test('lỗi có mã giữ nguyên mã và câu của máy chủ', () async {
    final (repo, _) = _repo((_) => _json({
          'success': false,
          'error': {'code': 'COMMUNITY_PROFILE_NOT_FOUND', 'messageVi': 'Không tìm thấy người dùng.'},
        }, status: 404));

    final failure = ((await repo.unblock(_id)) as Err).failure as ApiFailure;

    expect(failure.code, 'COMMUNITY_PROFILE_NOT_FOUND');
    expect(failure.displayMessage, 'Không tìm thấy người dùng.');
  });
}
