// TASK-016 · TC-01 → TC-05: repository đọc, lưu hồ sơ và kiểm tên người dùng qua community-api v0.1.3.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/profile/data/community_profile_api.dart';
import 'package:travel_connect/features/profile/data/remote_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';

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

const _accountId = '01900000-0000-7000-8000-0000000a0001';

Map<String, dynamic> _ok(Object data) => {'success': true, 'data': data};

Map<String, dynamic> _profile({
  String? displayName = 'Bình',
  String? username = 'binh_ng',
  String? bio = 'Mê biển',
  String visibility = 'private',
  int? followerCount = 3,
  int? followingCount = 5,
}) =>
    {
      'accountId': _accountId,
      'displayName': displayName,
      'username': username,
      'bio': bio,
      'profileVisibility': visibility,
      'followerCount': followerCount,
      'followingCount': followingCount,
      'likeCount': 7,
      'isMe': true,
      'isFollowing': false,
      'isFollowedBy': false,
      'isBlocked': false,
      'isAuthorHidden': false,
      'campaign': 'trường lạ, phải bị bỏ qua',
    };

void main() {
  late _Adapter adapter;
  late RemoteProfileRepository repo;

  void build(ResponseBody Function(RequestOptions) handler) {
    adapter = _Adapter(handler);
    final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
    addTearDown(client.close);
    repo = RemoteProfileRepository(api: CommunityProfileApi(client));
  }

  group('TC-01 · fetchMine', () {
    test('đọc đủ field cần, bỏ field lạ, gửi Bearer', () async {
      build((_) => _json(_ok(_profile())));

      final result = await repo.fetchMine();

      final profile = (result as Ok<MyProfile>).value;
      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/api/app/v1/community/me/profile');
      expect(request.headers['Authorization'], 'Bearer id-token');
      expect(profile.accountId, _accountId);
      expect(profile.displayName, 'Bình');
      expect(profile.username, 'binh_ng');
      expect(profile.bio, 'Mê biển');
      expect(profile.visibility, ProfileVisibility.private);
      expect(profile.followerCount, 3);
      expect(profile.followingCount, 5);
    });

    test('profileVisibility public đọc đúng', () async {
      build((_) => _json(_ok(_profile(visibility: 'public'))));

      final profile = ((await repo.fetchMine()) as Ok<MyProfile>).value;

      expect(profile.visibility, ProfileVisibility.public);
    });
  });

  test('TC-02 · field nullable null thì giữ null, không thành chuỗi rỗng hay 0', () async {
    build((_) => _json(_ok(_profile(
          displayName: null,
          username: null,
          bio: null,
          followerCount: null,
          followingCount: null,
        ))));

    final profile = ((await repo.fetchMine()) as Ok<MyProfile>).value;

    expect(profile.displayName, isNull);
    expect(profile.username, isNull);
    expect(profile.bio, isNull);
    expect(profile.followerCount, isNull);
    expect(profile.followingCount, isNull);
  });

  test('TC-03 · saveMine gửi PUT tên đã cắt, tên người dùng chữ thường, bio rỗng là null, không gửi profileVisibility',
      () async {
    build((_) => _json(_ok(_profile(displayName: 'Bình', bio: null))));

    final edit = ProfileEdit.fromInput(displayName: '  Bình  ', username: 'Binh_NG', bio: '   ');
    final result = await repo.saveMine(edit);

    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/api/app/v1/community/me/profile');
    expect(request.data, {'displayName': 'Bình', 'username': 'binh_ng', 'bio': null});
    expect((request.data as Map).containsKey('profileVisibility'), isFalse);
    expect(request.headers.containsKey('Idempotency-Key'), isFalse);
    expect((result as Ok<MyProfile>).value.bio, isNull);
  });

  group('TASK-167 · profileVisibility', () {
    test('TC-T167-1 · saveMine gửi đúng giá trị khi có, không có khoá khi null', () async {
      build((_) => _json(_ok(_profile())));

      await repo.saveMine(const ProfileEdit(displayName: 'An', username: 'an_le', visibility: ProfileVisibility.public));
      await repo.saveMine(const ProfileEdit(displayName: 'An', username: 'an_le', visibility: ProfileVisibility.private));
      await repo.saveMine(const ProfileEdit(displayName: 'An', username: 'an_le'));

      final bodies = [for (final request in adapter.requests) request.data as Map];
      expect(bodies[0]['profileVisibility'], 'public');
      expect(bodies[1]['profileVisibility'], 'private');
      expect(bodies[2].containsKey('profileVisibility'), isFalse);
    });

    test('TC-T167-2 · PUT trả public thì đọc là public, giá trị lạ đọc là riêng tư', () async {
      var visibility = 'public';
      build((_) => _json(_ok(_profile(visibility: visibility))));
      const edit = ProfileEdit(displayName: 'An', username: 'an_le');

      expect(((await repo.saveMine(edit)) as Ok<MyProfile>).value.visibility, ProfileVisibility.public);
      visibility = 'friends';
      expect(((await repo.saveMine(edit)) as Ok<MyProfile>).value.visibility, ProfileVisibility.private);
    });
  });

  test('TC-04 · 409 COMMUNITY_USERNAME_TAKEN trả ApiFailure đúng mã', () async {
    build((_) => _json(
          {
            'success': false,
            'error': {
              'code': 'COMMUNITY_USERNAME_TAKEN',
              'messageVi': 'Tên này đã có người dùng.',
              'messageEn': 'This username is taken.',
            },
          },
          status: 409,
        ));

    final result = await repo.saveMine(const ProfileEdit(displayName: 'An', username: 'an_le'));

    final failure = (result as Err<MyProfile>).failure;
    expect(failure, isA<ApiFailure>());
    expect((failure as ApiFailure).code, 'COMMUNITY_USERNAME_TAKEN');
  });

  group('TC-05 · isUsernameAvailable', () {
    test('isAvailable false trả false, path mã hoá tên', () async {
      build((_) => _json(_ok({'username': 'taken_name', 'isAvailable': false})));

      final result = await repo.isUsernameAvailable('taken_name');

      expect(adapter.requests.single.path, '/api/app/v1/community/usernames/taken_name/availability');
      expect((result as Ok<bool>).value, isFalse);
    });

    test('isAvailable true trả true', () async {
      build((_) => _json(_ok({'username': 'an_le', 'isAvailable': true})));

      expect(((await repo.isUsernameAvailable('an_le')) as Ok<bool>).value, isTrue);
    });

    test('422 sai định dạng trả ApiFailure validation', () async {
      build((_) => _json(
            {
              'success': false,
              'error': {'code': 'COMMON_VALIDATION_FAILED', 'messageVi': 'Dữ liệu chưa hợp lệ.'},
            },
            status: 422,
          ));

      final failure = ((await repo.isUsernameAvailable('ab')) as Err<bool>).failure;

      expect((failure as ApiFailure).code, 'COMMON_VALIDATION_FAILED');
    });
  });

  test('body thiếu field bắt buộc thì trả ServerFailure, không throw', () async {
    build((_) => _json(_ok({'accountId': _accountId})));

    final result = await repo.fetchMine();

    expect((result as Err<MyProfile>).failure, isA<ServerFailure>());
  });

  group('TASK-169 · ảnh đại diện', () {
    const avatar = {
      'mediaId': 'm1',
      'url': 'https://i.test/a',
      'thumbUrl': 'https://i.test/t',
      'width': 1024,
      'height': 1024,
    };

    Future<MyProfile> read(Map<String, dynamic> extra) async {
      build((_) => _json(_ok({..._profile(), ...extra})));
      return ((await repo.fetchMine()) as Ok<MyProfile>).value;
    }

    test('TC-T169-1: đọc avatar; null, vắng, thiếu mediaId, thiếu cả hai URL thì là chưa có ảnh', () async {
      final full = (await read({'avatar': avatar})).avatar!;
      expect((full.mediaId, full.url, full.thumbUrl), ('m1', 'https://i.test/a', 'https://i.test/t'));

      final onlyThumb = (await read({'avatar': {...avatar, 'url': null}})).avatar!;
      expect((onlyThumb.url, onlyThumb.thumbUrl), ('https://i.test/t', 'https://i.test/t'));
      final onlyUrl = (await read({'avatar': {...avatar, 'thumbUrl': null}})).avatar!;
      expect((onlyUrl.url, onlyUrl.thumbUrl), ('https://i.test/a', 'https://i.test/a'));

      for (final extra in <Map<String, dynamic>>[
        {'avatar': null},
        {},
        {'avatar': {...avatar, 'mediaId': null}},
        {'avatar': {...avatar, 'url': null, 'thumbUrl': null}},
        {'avatar': <String, dynamic>{}},
      ]) {
        final profile = await read(extra);
        expect(profile.avatar, isNull, reason: '$extra');
        expect(profile.displayName, 'Bình');
      }
    });

    test('TC-T169-2: đặt ảnh là PUT có mediaId; bỏ ảnh là DELETE không body; không gửi Idempotency-Key', () async {
      build((o) => _json(_ok({..._profile(), 'avatar': o.method == 'PUT' ? avatar : null})));

      final set = await repo.setAvatar('m1') as Ok<MyProfile>;
      final removed = await repo.removeAvatar() as Ok<MyProfile>;

      expect(set.value.avatar!.mediaId, 'm1');
      expect(removed.value.avatar, isNull);
      final [put, delete] = adapter.requests;
      const path = '/api/app/v1/community/me/profile/avatar';
      expect((put.method, put.path), ('PUT', path));
      expect(put.data, {'mediaId': 'm1'});
      expect((delete.method, delete.path), ('DELETE', path));
      expect(delete.data, isNull);
      for (final request in adapter.requests) {
        expect(request.headers.keys, isNot(contains(ApiHeaderInterceptor.idempotencyKeyHeader)));
      }
    });

    test('TC-T169-3: mã MEDIA_* thành ApiFailure đúng code', () async {
      for (final (code, status) in [
        ('MEDIA_NOT_FOUND', 404),
        ('MEDIA_KIND_MISMATCH', 422),
        ('MEDIA_REJECTED', 422),
        ('MEDIA_NOT_READY', 409),
      ]) {
        build(
          (_) => _json({
            'success': false,
            'error': {'code': code, 'messageVi': 'câu'},
          }, status: status),
        );
        final result = await repo.setAvatar('m1');
        expect(((result as Err).failure as ApiFailure).code, code);
      }
    });
  });
}
