// TASK-110 · TC-T110-10: gọi `travel-backend` staging thật cho community-api §2.8, không mock. Bỏ qua khi không truyền
// API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Ca không token luôn chạy. Ca đọc cần ID token của một tài khoản thử trên staging; truyền thêm
// `--dart-define=STAGING_ID_TOKEN=<token>` thì chạy, không truyền thì bỏ qua (CI chưa có tài khoản thật).
// Chỉ đọc, không viết, xoá hay thích.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/comment_api.dart';
import 'package:travel_connect/core/shared/community/data/remote_comment_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

ApiClient _client(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return client;
}

void main() {
  test('GET …/comments không token bị từ chối bằng lỗi chưa đăng nhập', () async {
    final repository = RemoteCommentRepository(CommentApi(_client(null)));

    final result = await repository.fetchComments('00000000-0000-7000-8000-000000000000');

    expect((result as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('có token: đọc được bình luận của bài đầu bảng tin', () async {
    final client = _client(_idToken);
    final feed = await client.getEnvelope('/api/app/v1/community/feed', query: {'tab': 'for_you', 'limit': 1});
    expect(feed, isA<Ok<Map<String, dynamic>>>(), reason: 'token hết hạn hoặc bảng tin lỗi');
    final rows = (feed as Ok<Map<String, dynamic>>).value['data'] as List;
    final trip = rows.isEmpty ? null : (rows.first as Map)['sharedTrip'] as Map?;
    if (trip == null) {
      markTestSkipped('bảng tin staging chưa có chuyến chia sẻ');
      return;
    }
    final postId = trip['id'] as String;

    final result = await RemoteCommentRepository(CommentApi(client)).fetchComments(postId);

    expect(result, isA<Ok<CommunityPage<PostComment>>>());
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);
}
