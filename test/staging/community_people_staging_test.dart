// TASK-111 · TC-T111-11, TASK-170 · TC-T170-8, TASK-183 · TC-T183-19, 20, TASK-187 · TC-T187-21, 22, TASK-189 · TC-T189-16: gọi `travel-backend` staging thật cho community-api §2.1, §2.2, §2.12, không mock. Bỏ qua khi không truyền
// API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Ca không token luôn chạy. Ca đọc cần ID token của một tài khoản thử trên staging; truyền thêm
// `--dart-define=STAGING_ID_TOKEN=<token>` thì chạy, không truyền thì bỏ qua (CI chưa có tài khoản thật).
// Chỉ đọc hồ sơ, hai danh sách theo dõi, bài check-in của tài khoản thử và bài check-in của một người ở bảng tin; không
// theo dõi ai.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/feed_api.dart';
import 'package:travel_connect/core/shared/community/data/people_api.dart';
import 'package:travel_connect/core/shared/community/data/remote_feed_repository.dart';
import 'package:travel_connect/core/shared/community/data/remote_people_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/domain/community_repository.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

ApiClient _client(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return client;
}

void main() {
  test('GET …/profiles/{accountId} không token bị từ chối bằng lỗi chưa đăng nhập', () async {
    final repository = RemotePeopleRepository(PeopleApi(_client(null)));

    final result = await repository.fetchProfile('00000000-0000-7000-8000-000000000000');

    expect((result as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('có token: mở hồ sơ của chính mình theo accountId thì isMe', () async {
    final client = _client(_idToken);
    final me = await client.get(
      '/api/app/v1/community/me/profile',
      parse: (data) {
        final json = data as Map<String, dynamic>;
        return (accountId: json['accountId'] as String, hasAvatar: json['avatar'] != null);
      },
    );
    expect(me, isA<Ok<Object>>(), reason: 'token hết hạn hoặc hồ sơ lỗi');
    final mine = (me as Ok<({String accountId, bool hasAvatar})>).value;

    final result = await RemotePeopleRepository(PeopleApi(client)).fetchProfile(mine.accountId);

    final profile = (result as Ok<PersonProfile>).value;
    expect(profile.isMe, isTrue);
    expect(profile.displayName, isNotEmpty);
    expect(profile.avatar != null, mine.hasAvatar);
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);

  test('TC-T187-21: GET …/profiles/search không token bị từ chối bằng lỗi chưa đăng nhập', () async {
    final result = await RemotePeopleRepository(PeopleApi(_client(null))).searchPeople('khong_co_ai');

    expect((result as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('TC-T187-22: có token: tên không có và tên của chính mình đều không ra ai', () async {
    final client = _client(_idToken);
    final repository = RemotePeopleRepository(PeopleApi(client));
    final missing = await repository.searchPeople('khong_co_ai_ten_nay_187');
    expect((missing as Ok<CommunityPage<AuthorRef>>).value.items, isEmpty);

    final me = await client.get(
      '/api/app/v1/community/me/profile',
      parse: (data) {
        final json = data as Map<String, dynamic>;
        return (accountId: json['accountId'] as String, username: json['username'] as String?);
      },
    );
    final mine = (me as Ok<({String accountId, String? username})>).value;
    final username = mine.username;
    if (username == null) return markTestSkipped('tài khoản thử chưa đặt tên người dùng');

    final found = (await repository.searchPeople(username) as Ok<CommunityPage<AuthorRef>>).value;
    expect(found.items.map((p) => p.accountId), isNot(contains(mine.accountId)));
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);

  test('TC-T189-16: GET …/check-ins không token bị từ chối bằng lỗi chưa đăng nhập', () async {
    final result = await RemotePeopleRepository(PeopleApi(_client(null)))
        .fetchCheckins('00000000-0000-7000-8000-000000000000');

    expect((result as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('TC-T189-16: có token: đọc bài check-in của mình và của một người ở bảng tin', () async {
    final client = _client(_idToken);
    final repository = RemotePeopleRepository(PeopleApi(client));
    final me = await client.get(
      '/api/app/v1/community/me/profile',
      parse: (data) => (data as Map<String, dynamic>)['accountId'] as String,
    );
    final mine = await repository.fetchCheckins((me as Ok<String>).value) as Ok<CommunityPage<CheckinPost>>;
    expect(mine.value.items, everyElement(isA<CheckinPost>().having((p) => p.isMine, 'isMine', isTrue)));
    expect(mine.value.total, greaterThanOrEqualTo(mine.value.items.length));

    final feed = await RemoteFeedRepository(feed: FeedApi(client)).fetchFeed(FeedTab.forYou, limit: 50);
    final other = (feed as Ok<CommunityPage<FeedPost>>)
        .value
        .items
        .whereType<CheckinPost>()
        .where((p) => !p.isMine)
        .firstOrNull;
    if (other == null) return markTestSkipped('Bảng tin chưa có check-in của người khác: mới kiểm bài của mình.');
    final theirs = await repository.fetchCheckins(other.author.accountId) as Ok<CommunityPage<CheckinPost>>;
    expect(theirs.value.items.map((p) => p.id), contains(other.id));
    expect(theirs.value.total, greaterThanOrEqualTo(theirs.value.items.length));
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);

  for (final kind in FollowListKind.values) {
    test('TC-T183-19: GET …/${kind.name} không token bị từ chối bằng lỗi chưa đăng nhập', () async {
      final repository = RemotePeopleRepository(PeopleApi(_client(null)));

      final result = await repository.fetchFollowList('00000000-0000-7000-8000-000000000000', kind);

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

    test('TC-T183-20: có token: đọc được ${kind.name} của mình, total khớp hồ sơ', () async {
      final client = _client(_idToken);
      final me = await client.get(
        '/api/app/v1/community/me/profile',
        parse: (data) {
          final json = data as Map<String, dynamic>;
          final count = json[kind == FollowListKind.followers ? 'followerCount' : 'followingCount'];
          return (accountId: json['accountId'] as String, count: count as int);
        },
      );
      expect(me, isA<Ok<Object>>(), reason: 'token hết hạn hoặc hồ sơ lỗi');
      final mine = (me as Ok<({String accountId, int count})>).value;

      final result = await RemotePeopleRepository(PeopleApi(client)).fetchFollowList(mine.accountId, kind);

      final page = (result as Ok<CommunityPage<AuthorRef>>).value;
      expect(page.total, mine.count);
      expect(page.items.length, page.total < 20 ? page.total : 20);
    }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);
  }
}
