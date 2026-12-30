// TASK-184 · TC-T184-25, TASK-186 · TC-T186-19: chấm sao, đọc lại điểm và danh sách, xoá trên staging thật, trả lại
// đánh giá cũ. Bỏ qua khi không truyền
// API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
// Ca có token cần `--dart-define=STAGING_ID_TOKEN=<token>` của một tài khoản thử.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/place/data/place_review_api.dart';
import 'package:travel_connect/features/place/data/remote_place_review_repository.dart';
import 'package:travel_connect/features/place/domain/place_review.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

ApiClient _client(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return client;
}

void main() {
  test('không token: đọc, gửi, xoá đều bị từ chối', () async {
    final repo = RemotePlaceReviewRepository(api: PlaceReviewApi(_client(null)));
    const id = '01900000-0000-7000-8000-0000000e0101';

    expect(((await repo.fetchSummary(id)) as Err).failure, isA<UnauthenticatedFailure>());
    expect(((await repo.submit(id, stars: 4)) as Err).failure, isA<UnauthenticatedFailure>());
    expect(((await repo.fetchReviews(id, limit: 20, offset: 0)) as Err).failure, isA<UnauthenticatedFailure>());
    expect(((await repo.remove(id)) as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('TC-T184-25 · chấm 4 sao, đọc lại, xoá, đọc lại', () async {
    final client = _client(_idToken);
    final destinations = await client.get(
      '/api/app/v1/trip/destinations',
      parse: (data) => [for (final d in data as List) (d as Map<String, dynamic>)['id'] as String],
    );
    final destinationId = (destinations as Ok<List<String>>).value.first;
    final places = await client.get(
      '/api/app/v1/place/destinations/${Uri.encodeComponent(destinationId)}/places',
      query: {'type': 'attraction', 'limit': 1},
      parse: (data) => [for (final p in data as List) (p as Map<String, dynamic>)['id'] as String],
    );
    final placeId = (places as Ok<List<String>>).value.first;
    final repo = RemotePlaceReviewRepository(api: PlaceReviewApi(client));
    Future<List<PlaceReviewEntry>> mineInList() async => [
      ...((await repo.fetchReviews(placeId, limit: 20, offset: 0)) as Ok<CommunityPage<PlaceReviewEntry>>).value.items
          .where((e) => e.isMine),
    ];
    Future<PlaceReviewSummary> read() async => ((await repo.fetchSummary(placeId)) as Ok<PlaceReviewSummary>).value;

    final before = (await read()).myReview;
    // Trả tài khoản thử về như trước, kể cả khi ca này hỏng giữa chừng.
    addTearDown(
      () => before == null
          ? repo.remove(placeId)
          : repo.submit(placeId, stars: before.stars, content: before.content),
    );
    if (before != null) expect(((await repo.remove(placeId)) as Ok<bool>).value, isTrue);
    final base = (await read()).count;

    expect(await repo.submit(placeId, stars: 4), isA<Ok<PlaceReview>>());
    final rated = await read();
    expect(rated.myReview?.stars, 4);
    expect(rated.count, base + 1);
    expect((await mineInList()).map((e) => e.review.stars), [4]);

    expect(((await repo.remove(placeId)) as Ok<bool>).value, isTrue);
    final cleared = await read();
    expect(cleared.myReview, isNull);
    expect(cleared.count, base);
    expect(await mineInList(), isEmpty);
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);
}
