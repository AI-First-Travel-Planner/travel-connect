// TASK-188 · TC-T188-21: gọi `travel-backend` staging thật cho bài check-in (community-api v0.3 §2.7, §2.10, §2.12),
// không mock. Bỏ qua khi không truyền API_BASE_URL và STAGING_ID_TOKEN. Chạy:
//   flutter test test/staging/community_checkin_staging_test.dart --dart-define-from-file=config/staging.json \
//     --dart-define=STAGING_ID_TOKEN=<token>
//
// Lưu rồi bỏ lưu ngay, nên không để lại gì ở tài khoản thử.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/feed_api.dart';
import 'package:travel_connect/core/shared/community/data/remote_feed_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

T _ok<T>(Result<T> result) => (result as Ok<T>).value;

void main() {
  test('TC-T188-21: đọc bảng tin, mở bài check-in đầu tiên, lưu rồi bỏ lưu', () async {
    final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(_idToken));
    addTearDown(client.close);
    final repo = RemoteFeedRepository(feed: FeedApi(client));

    final feed = _ok(await repo.fetchFeed(FeedTab.forYou, limit: 50));
    final first = feed.items.whereType<CheckinPost>().where((p) => !p.isMine && !p.isSaved).firstOrNull;
    if (first == null) {
      markTestSkipped('Bảng tin chưa có check-in của người khác: mới kiểm phần đọc bảng tin.');
      return;
    }

    expect(_ok(await repo.fetchPost(first.id)), isA<CheckinPost>());
    addTearDown(() => repo.setCheckinSaved(first.id, false));
    expect(_ok(await repo.setCheckinSaved(first.id, true)), isTrue);
    expect(_ok(await repo.fetchPost(first.id)).isSaved, isTrue);
    expect(_ok(await repo.setCheckinSaved(first.id, false)), isFalse);
    expect(_ok(await repo.fetchPost(first.id)).isSaved, isFalse);
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);
}
