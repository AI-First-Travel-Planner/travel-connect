// TASK-189 · TC-T189-1 đến 3: bài check-in của một người (§2.12).
// TASK-187 · TC-T187-1 đến 3: tìm theo tên người dùng (§2.1); 29 đến 31: tìm người theo một phần tên (v0.5 §2.1).
// TASK-111 · TC-T111-1 đến 10, 12: hồ sơ người khác, chuyến của họ, theo dõi qua community-api v0.1.3 §2.1, §2.2, §2.6.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/people_api.dart';
import 'package:travel_connect/core/shared/community/data/remote_people_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/domain/community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';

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

ResponseBody _data(Object? data, {int status = 200}) => _json({'success': true, 'data': data}, status: status);

ResponseBody _error(int status, String code, String messageVi) => _json({
      'success': false,
      'error': {'code': code, 'messageVi': messageVi},
    }, status: status);

(RemotePeopleRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemotePeopleRepository(PeopleApi(client)), adapter);
}

Map<String, Object?> _profile({
  String? displayName = 'Minh Anh',
  String? visibility = 'public',
  String? bio = 'Ăn là chính',
  int? followerCount = 128,
}) =>
    {
      'accountId': 'a1',
      'displayName': displayName,
      'username': 'minhanh',
      'bio': bio,
      'profileVisibility': ?visibility,
      'followerCount': followerCount,
      'followingCount': followerCount == null ? null : 40,
      'likeCount': followerCount == null ? null : 312,
      'isMe': false,
      'isFollowing': true,
      'isFollowedBy': true,
      'isBlocked': false,
      'isAuthorHidden': false,
    };

Map<String, Object?> _trip(String id) => {
      'id': id,
      'author': {'accountId': 'a1', 'displayName': 'Minh Anh', 'username': 'minhanh', 'isFollowing': true},
      'destinations': [{'id': 'd1', 'name': 'Đà Nẵng'}],
      'dayCount': 3,
      'activityCount': 9,
      'likeCount': 4,
      'updatedAt': '2026-12-20T03:00:00Z',
    };

const _profiles = '/api/app/v1/community/profiles';

void main() {
  group('tìm theo tên người dùng', () {
    test('TC-T187-1: đúng đường dẫn, hồ sơ riêng tư vẫn có, ảnh là thumbUrl', () async {
      final (repo, adapter) = _repo((_) => _data({
            ..._profile(displayName: 'Bình Nguyễn', visibility: 'private', bio: null, followerCount: null),
            'username': 'binh_ng',
            'isFollowing': false,
            'avatar': {'mediaId': 'm1', 'url': 'https://x.example/l.webp', 'thumbUrl': 'https://x.example/s.webp'},
          }));

      final person = (await repo.findByUsername('binh_ng') as Ok<PersonProfile?>).value!;

      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.uri.path, '$_profiles/by-username/binh_ng');
      expect(person.accountId, 'a1');
      expect(person.displayName, 'Bình Nguyễn');
      expect(person.username, 'binh_ng');
      expect((person.isMe, person.isFollowing, person.isFollowedBy), (false, false, true));
      expect(person.avatar?.url, 'https://x.example/s.webp');
    });

    test('TC-T187-2: không có hoặc mình đã chặn thì là không thấy', () async {
      for (final reply in [
        _error(404, 'COMMUNITY_PROFILE_NOT_FOUND', 'Không tìm thấy người dùng.'),
        _data({..._profile(), 'isBlocked': true}),
      ]) {
        final (repo, _) = _repo((_) => reply);
        expect((await repo.findByUsername('binh_ng') as Ok<PersonProfile?>).value, isNull);
      }
    });

    test('TC-T187-3: lỗi khác không thành "không thấy"', () async {
      final offline = DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError);
      for (final (reply, failure) in <(ResponseBody Function(), TypeMatcher<Failure>)>[
        (() => _error(404, 'NOT_FOUND', 'Không tìm thấy.'), isA<ApiFailure>()),
        (() => _error(500, 'INTERNAL_ERROR', 'Lỗi máy chủ.'), isA<ServerFailure>()),
        (() => throw offline, isA<OfflineFailure>()),
        (() => _data({'accountId': 1}), isA<ServerFailure>()),
        (() => _data(null), isA<ServerFailure>()),
      ]) {
        final (repo, _) = _repo((_) => reply());
        expect((await repo.findByUsername('binh_ng') as Err<PersonProfile?>).failure, failure);
      }
    });
  });

  group('tìm người', () {
    Map<String, Object?> page(List<Object?> rows, {int total = 42}) => {
          'success': true,
          'data': rows,
          'pagination': {'limit': 20, 'offset': 0, 'total': total},
        };

    test('TC-T187-29: gửi chữ tìm ở query, giữ thứ tự máy chủ, đọc total, ảnh là thumbUrl', () async {
      final (repo, adapter) = _repo((_) => _json(page([
            {
              'accountId': 'b1',
              'displayName': 'Bình Nguyễn',
              'username': 'binh_ng',
              'avatar': {'mediaId': 'm1', 'url': 'https://x.example/l.webp', 'thumbUrl': 'https://x.example/s.webp'},
              'isFollowing': true,
            },
            {'accountId': 'b2', 'displayName': null, 'username': 'binhan', 'avatar': null, 'isFollowing': false},
          ])));

      final people = (await repo.searchPeople('bình ng') as Ok<CommunityPage<AuthorRef>>).value;
      await repo.searchPeople('bình ng', offset: 20);

      expect(people.total, 42);
      expect([for (final p in people.items) (p.accountId, p.displayName, p.username, p.isFollowing, p.avatar?.url)], [
        ('b1', 'Bình Nguyễn', 'binh_ng', true, 'https://x.example/s.webp'),
        ('b2', 'Người dùng', 'binhan', false, null),
      ]);
      final [first, second] = adapter.requests;
      expect((first.method, first.uri.path), ('GET', '$_profiles/search'));
      expect(first.uri.queryParameters, {'q': 'bình ng', 'limit': '20', 'offset': '0'});
      expect(second.uri.queryParameters, {'q': 'bình ng', 'limit': '20', 'offset': '20'});
    });

    test('TC-T187-30: không có ai thì là danh sách rỗng', () async {
      final (repo, _) = _repo((_) => _json(page(const [], total: 0)));
      final people = (await repo.searchPeople('khong_co') as Ok<CommunityPage<AuthorRef>>).value;
      expect(people.items, isEmpty);
      expect(people.total, 0);
    });

    test('TC-T187-31: lỗi không thành "không thấy"', () async {
      final offline = DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError);
      for (final (reply, failure) in <(ResponseBody Function(), TypeMatcher<Failure>)>[
        (() => _error(422, 'COMMON_VALIDATION_FAILED', 'Dữ liệu chưa hợp lệ.'), isA<ApiFailure>()),
        (() => _error(429, 'COMMON_RATE_LIMITED', 'Bạn thao tác quá nhanh.'), isA<ApiFailure>()),
        (() => _error(500, 'INTERNAL_ERROR', 'Lỗi máy chủ.'), isA<ServerFailure>()),
        (() => throw offline, isA<OfflineFailure>()),
        (() => _data(const []), isA<ServerFailure>()),
        (() => _json(page([{'accountId': 1}])), isA<ServerFailure>()),
      ]) {
        final (repo, _) = _repo((_) => reply());
        expect((await repo.searchPeople('binh') as Err<CommunityPage<AuthorRef>>).failure, failure);
      }
    });
  });

  group('hồ sơ', () {
    test('TC-T111-1, AC-T111-1: hồ sơ công khai đủ số', () async {
      final (repo, adapter) = _repo((_) => _data(_profile()));

      final profile = (await repo.fetchProfile('a1') as Ok<PersonProfile>).value;

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.uri.path, '$_profiles/a1');
      expect(profile.accountId, 'a1');
      expect(profile.displayName, 'Minh Anh');
      expect(profile.username, 'minhanh');
      expect(profile.bio, 'Ăn là chính');
      expect(profile.isPrivate, isFalse);
      expect(profile.followerCount, 128);
      expect(profile.followingCount, 40);
      expect(profile.likeCount, 312);
      expect(profile.isFollowing, isTrue);
      expect(profile.isFollowedBy, isTrue);
      expect(profile.avatar, isNull);
    });

    test('TC-T111-2, AC-T111-2: hồ sơ riêng tư giữ số đếm null, không ra 0', () async {
      final (repo, _) = _repo((_) => _data(_profile(visibility: 'private', bio: null, followerCount: null)));

      final profile = (await repo.fetchProfile('a1') as Ok<PersonProfile>).value;

      expect(profile.isPrivate, isTrue);
      expect(profile.bio, isNull);
      expect(profile.followerCount, isNull);
      expect(profile.followingCount, isNull);
      expect(profile.likeCount, isNull);
    });

    test('TC-T111-3: không có tên thì là "Người dùng"', () async {
      for (final name in [null, '', '   ']) {
        final (repo, _) = _repo((_) => _data(_profile(displayName: name)));

        final profile = (await repo.fetchProfile('a1') as Ok<PersonProfile>).value;

        expect(profile.displayName, 'Người dùng', reason: 'displayName: $name');
      }
    });

    test('TC-T111-4: profileVisibility lạ hoặc vắng thì coi như riêng tư', () async {
      for (final visibility in ['friends', null]) {
        final (repo, _) = _repo((_) => _data(_profile(visibility: visibility)));

        final profile = (await repo.fetchProfile('a1') as Ok<PersonProfile>).value;

        expect(profile.isPrivate, isTrue, reason: 'profileVisibility: $visibility');
      }
    });

    test('TC-T111-12: hồ sơ rút gọn khi mình đang chặn người này', () async {
      final (repo, _) = _repo((_) => _data({
            'accountId': 'a1',
            'displayName': 'Minh Anh',
            'username': 'minhanh',
            'isBlocked': true,
          }));

      final profile = (await repo.fetchProfile('a1') as Ok<PersonProfile>).value;

      expect(profile.isBlocked, isTrue);
      expect(profile.isMe, isFalse);
      expect(profile.isFollowing, isFalse);
      expect(profile.isFollowedBy, isFalse);
      expect(profile.isAuthorHidden, isFalse);
      expect(profile.isPrivate, isTrue);
      expect(profile.followerCount, isNull);
    });

    test('không tìm thấy trả đúng mã của máy chủ', () async {
      final (repo, _) = _repo((_) => _error(404, 'COMMUNITY_PROFILE_NOT_FOUND', 'Không tìm thấy người dùng.'));

      final failure = (await repo.fetchProfile('a1') as Err).failure as ApiFailure;

      expect(failure.code, 'COMMUNITY_PROFILE_NOT_FOUND');
      expect(failure.messageVi, 'Không tìm thấy người dùng.');
    });

    test('sai hình dạng contract là lỗi máy chủ', () async {
      final (repo, _) = _repo((_) => _data({'displayName': 'Thiếu accountId'}));

      expect((await repo.fetchProfile('a1') as Err).failure, isA<ServerFailure>());
    });
  });

  group('chuyến của người đó', () {
    test('TC-T111-5, AC-T111-1: lấy 50 chuyến đầu, giữ thứ tự máy chủ', () async {
      final (repo, adapter) = _repo((_) => _json({
            'success': true,
            'data': [_trip('t2'), _trip('t1')],
            'pagination': {'limit': 50, 'offset': 0, 'total': 2},
          }));

      final posts = (await repo.fetchPosts('a1') as Ok<List<FeedPost>>).value;

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.uri.path, '$_profiles/a1/shared-trips');
      expect(request.queryParameters, {'limit': 50, 'offset': 0});
      expect(posts.map((p) => p.id), ['t2', 't1']);
      expect(posts, everyElement(isA<SharedTripPost>()));
      expect(posts.first.author.displayName, 'Minh Anh');
    });

    test('TC-T111-6, AC-T111-2: hồ sơ riêng tư trả đúng mã', () async {
      final (repo, _) = _repo((_) => _error(403, 'COMMUNITY_PROFILE_PRIVATE', 'Tài khoản này đang riêng tư.'));

      final failure = (await repo.fetchPosts('a1') as Err).failure as ApiFailure;

      expect(failure.code, 'COMMUNITY_PROFILE_PRIVATE');
      expect(failure.messageVi, 'Tài khoản này đang riêng tư.');
    });
  });

  group('bài check-in của người đó', () {
    Map<String, Object?> checkIn(String id) => {
          'id': id,
          'author': {'accountId': 'a1', 'displayName': 'Minh Anh', 'username': 'minhanh'},
          'isMine': false,
          'place': {
            'placeId': 'p1',
            'name': 'Mì Quảng Bà Mua',
            'type': 'dining',
            'address': null,
            'destinationId': 'd1',
            'destinationName': 'Đà Nẵng',
          },
          'photos': <Object>[],
          'story': null,
          'ratings': null,
          'costVnd': null,
          'visibility': 'public',
          'isVerified': true,
          'visitedOn': '2026-12-28',
          'likeCount': 7,
          'commentCount': 2,
          'saveCount': 0,
          'isLiked': false,
          'isSaved': false,
          'createdAt': '2026-12-28T03:00:00Z',
          'updatedAt': '2026-12-28T03:00:00Z',
          'version': 0,
        };
    ResponseBody page(List<Object?> data, {int total = 1}) => _json({
          'success': true,
          'data': data,
          'pagination': {'limit': 50, 'offset': 0, 'total': total},
        });

    test('TC-T189-1, AC-T189-1: lấy 50 bài đầu, giữ thứ tự và tổng số của máy chủ', () async {
      final (repo, adapter) = _repo((_) => page([checkIn('c2'), checkIn('c1')], total: 73));

      final result = (await repo.fetchCheckins('a1') as Ok<CommunityPage<CheckinPost>>).value;

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.uri.path, '$_profiles/a1/check-ins');
      expect(request.uri.queryParameters, {'limit': '50', 'offset': '0'});
      expect(result.items.map((p) => p.id), ['c2', 'c1']);
      expect(result.items.first.place.destinationName, 'Đà Nẵng');
      expect(result.total, 73);
    });

    test('TC-T189-2: bài sai hình dạng thì bỏ riêng bài đó', () async {
      final (repo, _) = _repo((_) => page([checkIn('c3'), checkIn('c2')..remove('place'), checkIn('c1')], total: 3));

      final result = (await repo.fetchCheckins('a1') as Ok<CommunityPage<CheckinPost>>).value;

      expect(result.items.map((p) => p.id), ['c3', 'c1']);
    });

    test('phần chung sai hình dạng thì lỗi máy chủ', () async {
      final (repo, _) = _repo((_) => _data([checkIn('c1')]));

      expect((await repo.fetchCheckins('a1') as Err).failure, isA<ServerFailure>());
    });

    test('TC-T189-3, AC-T189-5: hồ sơ riêng tư giữ mã và câu của máy chủ', () async {
      final (repo, _) = _repo((_) => _error(403, 'COMMUNITY_PROFILE_PRIVATE', 'Tài khoản này đang riêng tư.'));

      final failure = (await repo.fetchCheckins('a1') as Err).failure as ApiFailure;

      expect(failure.code, 'COMMUNITY_PROFILE_PRIVATE');
      expect(failure.messageVi, 'Tài khoản này đang riêng tư.');
    });
  });

  group('theo dõi', () {
    test('TC-T111-7, AC-T111-3: theo dõi gọi PUT, trả số của máy chủ', () async {
      final (repo, adapter) = _repo((_) => _data({'isFollowing': true, 'followerCount': 12}));

      final state = (await repo.setFollowing('a1', true) as Ok<({bool isFollowing, int? followerCount})>).value;

      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.uri.path, '$_profiles/a1/follow');
      expect(request.headers.containsKey('Idempotency-Key'), isFalse);
      expect(state, (isFollowing: true, followerCount: 12));
    });

    test('bỏ theo dõi gọi DELETE; hồ sơ riêng tư thì followerCount null', () async {
      final (repo, adapter) = _repo((_) => _data({'isFollowing': false, 'followerCount': null}));

      final state = (await repo.setFollowing('a1', false) as Ok<({bool isFollowing, int? followerCount})>).value;

      expect(adapter.requests.single.method, 'DELETE');
      expect(adapter.requests.single.uri.path, '$_profiles/a1/follow');
      expect(state, (isFollowing: false, followerCount: null));
    });

    test('TC-T111-8, AC-T111-4: đang chặn người này trả đúng mã', () async {
      final (repo, _) = _repo((_) => _error(409, 'COMMUNITY_BLOCKED', 'Bạn đã chặn người này. Bỏ chặn để tiếp tục.'));

      final failure = (await repo.setFollowing('a1', true) as Err).failure as ApiFailure;

      expect(failure.code, 'COMMUNITY_BLOCKED');
      expect(failure.messageVi, 'Bạn đã chặn người này. Bỏ chặn để tiếp tục.');
    });
  });

  test('TC-T111-9, AC-T111-5: phần staging chưa có trả UnsupportedFailure, không gọi mạng', () async {
    final (repo, adapter) = _repo((_) => throw StateError('không được gọi mạng'));

    expect((await repo.fetchTripsTogether('a1') as Err).failure, isA<UnsupportedFailure>());
    expect((await repo.fetchTripsToInvite('a1') as Err).failure, isA<UnsupportedFailure>());
    expect(
      (await repo.inviteToTrip(accountId: 'a1', tripId: 'p1', idempotencyKey: 'k1') as Err).failure,
      isA<UnsupportedFailure>(),
    );
    expect((await repo.cancelInvite(accountId: 'a1', tripId: 'p1') as Err).failure, isA<UnsupportedFailure>());
    expect(adapter.requests, isEmpty);
  });

  test('id được mã hoá trong đường dẫn', () async {
    final (repo, adapter) = _repo((_) => _data({'isFollowing': true, 'followerCount': 1}));

    await repo.setFollowing('a 1', true);

    expect(adapter.requests.single.uri.path, '$_profiles/a%201/follow');
  });

  group('gắn vào app', () {
    for (final (name, overrides) in [('bản thật', remoteOverrides), ('bản dev', devOverrides)]) {
      test('TC-T111-10: $name dùng hồ sơ từ backend, hết phiên thì ra bản mới', () {
        final container = ProviderContainer(overrides: overrides);
        addTearDown(container.dispose);
        final before = container.read(peopleRepositoryProvider);
        expect(before, isA<RemotePeopleRepository>());

        container.invalidate(communitySessionProvider);

        final after = container.read(peopleRepositoryProvider);
        expect(after, isA<RemotePeopleRepository>());
        expect(after, isNot(same(before)));
      });
    }
  });

  test('TC-T170-2, AC-T170-2: trang người khác hiện ảnh lớn, kể cả hồ sơ riêng tư; bị chặn thì không có ảnh', () async {
    const avatar = {'mediaId': 'm', 'url': 'https://i.test/a', 'thumbUrl': 'https://i.test/t'};
    Future<PersonProfile> read(Map<String, Object?> body) async =>
        (await _repo((_) => _data(body)).$1.fetchProfile('a1') as Ok<PersonProfile>).value;

    expect((await read({..._profile(), 'avatar': avatar})).avatar!.url, 'https://i.test/a');
    final private = await read({..._profile(visibility: 'private', bio: null, followerCount: null), 'avatar': avatar});
    expect((private.isPrivate, private.avatar!.url), (true, 'https://i.test/a'));
    expect((await read({..._profile(), 'avatar': {...avatar, 'url': null}})).avatar!.url, 'https://i.test/t');
    expect((await read({..._profile(), 'isBlocked': true, 'avatar': null})).avatar, isNull);
    expect((await read(_profile())).avatar, isNull);
  });

  group('danh sách theo dõi (TASK-183)', () {
    Map<String, Object?> page(List<Object?> rows, {int total = 42}) => {
          'success': true,
          'data': rows,
          'pagination': {'limit': 20, 'offset': 0, 'total': total},
        };

    test('TC-T183-1: đúng đường dẫn, đúng thứ tự máy chủ, đọc total', () async {
      final (repo, adapter) = _repo((_) => _json(page([
            {'accountId': 'b1', 'displayName': 'Bình', 'username': 'binh_ng', 'isFollowing': true},
            {'accountId': 'b2', 'displayName': 'An', 'username': 'an_le', 'isFollowing': false},
          ])));

      final result = await repo.fetchFollowList('a1', FollowListKind.followers);
      await repo.fetchFollowList('a1', FollowListKind.following, offset: 17);

      final people = (result as Ok<CommunityPage<AuthorRef>>).value;
      expect(people.total, 42);
      expect([for (final p in people.items) (p.accountId, p.displayName, p.username, p.isFollowing)], [
        ('b1', 'Bình', 'binh_ng', true),
        ('b2', 'An', 'an_le', false),
      ]);
      final [followers, following] = adapter.requests;
      expect(followers.method, 'GET');
      expect(followers.uri.path, '$_profiles/a1/followers');
      expect(followers.uri.queryParameters, {'limit': '20', 'offset': '0'});
      expect(following.uri.path, '$_profiles/a1/following');
      expect(following.uri.queryParameters, {'limit': '20', 'offset': '17'});
    });

    test('TC-T183-2: thiếu tên, tên người dùng, ảnh; dòng khác dùng ảnh nhỏ', () async {
      final (repo, _) = _repo((_) => _json(page([
            {'accountId': 'b1', 'displayName': null, 'username': null, 'avatar': null, 'isFollowing': false},
            {
              'accountId': 'b2',
              'displayName': 'An',
              'avatar': {'mediaId': 'm1', 'url': 'https://i.test/m1', 'thumbUrl': 'https://i.test/m1?t'},
              'isFollowing': false,
            },
          ])));

      final result = await repo.fetchFollowList('a1', FollowListKind.followers);

      final [nameless, withPhoto] = (result as Ok<CommunityPage<AuthorRef>>).value.items;
      expect(nameless.displayName, 'Người dùng');
      expect(nameless.username, isNull);
      expect(nameless.avatar, isNull);
      expect(withPhoto.avatar?.url, 'https://i.test/m1?t');
    });

    test('TC-T183-3: sai hình dạng thì lỗi máy chủ, mất mạng thì OfflineFailure', () async {
      Future<Failure> failure(ResponseBody Function(RequestOptions) handler) async =>
          (await _repo(handler).$1.fetchFollowList('a1', FollowListKind.followers) as Err).failure;

      expect(await failure((_) => _data(const [])), isA<ServerFailure>());
      expect(await failure((_) => _json(page(const [])..['data'] = {'items': <Object>[]})), isA<ServerFailure>());
      expect(
        await failure((o) => throw DioException.connectionError(requestOptions: o, reason: 'mất mạng')),
        isA<OfflineFailure>(),
      );
    });
  });
}
