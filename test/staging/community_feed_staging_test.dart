// TASK-109 · TC-T109-11: gọi `travel-backend` staging thật cho community-api §2.7, không mock. Bỏ qua khi không truyền
// API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Ca không token luôn chạy. Ca đọc cần ID token của một tài khoản thử trên staging; truyền thêm
// `--dart-define=STAGING_ID_TOKEN=<token>` thì chạy, không truyền thì bỏ qua (CI chưa có tài khoản thật).
// Chỉ đọc, không thích hay lưu. TASK-161 · TC-T161-10: thêm ca bảng tin theo thành phố.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/feed_api.dart';
import 'package:travel_connect/core/shared/community/data/remote_feed_repository.dart';
import 'package:travel_connect/core/shared/community/data/shared_trip_api.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/destinations/data/destination_api.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

ApiClient _client(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return client;
}

RemoteFeedRepository _repo(String? token) {
  final client = _client(token);
  return RemoteFeedRepository(feed: FeedApi(client), trips: SharedTripApi(client));
}

void main() {
  test('GET /community/feed không token bị từ chối bằng lỗi chưa đăng nhập', () async {
    final result = await _repo(null).fetchFeed(FeedTab.forYou);

    expect((result as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('có token: đọc được bảng tin, mỗi bài có mã và người đăng', () async {
    final result = await _repo(_idToken).fetchFeed(FeedTab.forYou);

    final page = (result as Ok<CommunityPage<FeedPost>>).value;
    for (final post in page.items) {
      expect(post.id, isNotEmpty);
      expect(post.author.accountId, isNotEmpty);
    }
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);

  test('TC-T161-10: có token: bảng tin nhận destinationId của một điểm đến thật', () async {
    final page = await DestinationApi(_client(_idToken)).listDestinations(limit: 1, offset: 0);
    final destinationId = (page as Ok<DestinationPage>).value.items.first.id;

    final result = await _repo(_idToken).fetchFeed(FeedTab.forYou, destinationId: destinationId);

    expect(result, isA<Ok<CommunityPage<FeedPost>>>());
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);
}
