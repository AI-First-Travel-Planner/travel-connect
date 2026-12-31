// TASK-184 · TC-T184-1 → TC-T184-6: đọc điểm chung, gửi, xoá đánh giá qua community-api v0.2 §2.11.
// TASK-186 · TC-T186-1, 2: đọc danh sách đánh giá của mọi người.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/place/data/place_review_api.dart';
import 'package:travel_connect/features/place/data/remote_place_review_repository.dart';
import 'package:travel_connect/features/place/domain/place_review.dart';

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

ResponseBody _ok(Object? data, {int status = 200}) => _json({'success': true, 'data': data}, status: status);

ResponseBody _error(int status, String code) => _json({
  'success': false,
  'error': {'code': code, 'messageVi': 'Câu của máy chủ.', 'messageEn': 'Server text.'},
}, status: status);

(RemotePlaceReviewRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemotePlaceReviewRepository(api: PlaceReviewApi(client)), adapter);
}

Map<String, Object?> _review({int stars = 4, String? content = 'Cảnh đẹp'}) => {
  'id': 'r1',
  'placeId': 'p1',
  'author': {
    'accountId': 'a1',
    'displayName': 'Hoài An',
    'username': 'hoaian',
    'avatar': {'url': 'https://img.example.test/a.jpg', 'thumbUrl': 'https://img.example.test/a-nho.jpg'},
    'isFollowing': false,
  },
  'stars': stars,
  'content': content,
  'isMine': true,
  'createdAt': '2026-12-30T02:00:00Z',
  'updatedAt': '2026-12-30T02:00:00Z',
  'fieldLa': 1,
};

void main() {
  test('TC-T184-1 · đọc số lượt, điểm chung và đánh giá của mình', () async {
    final (repo, adapter) = _repo(
      (_) => _ok({'placeId': 'p1', 'count': 18, 'averageStars': 4.3, 'myReview': _review()}),
    );

    final summary = ((await repo.fetchSummary('p1')) as Ok<PlaceReviewSummary>).value;

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/api/app/v1/community/places/p1/review-summary');
    expect(summary.count, 18);
    expect(summary.averageStars, 4.3);
    final mine = summary.myReview!;
    expect(mine.stars, 4);
    expect(mine.content, 'Cảnh đẹp');
    expect(mine.createdAt, DateTime.utc(2026, 12, 30, 2));
    expect(mine.author.displayName, 'Hoài An');
    expect(mine.author.avatar?.url, 'https://img.example.test/a-nho.jpg');
  });

  test('TC-T184-2 · chưa ai chấm: điểm null, số lượt 0, chưa có đánh giá của mình', () async {
    final (repo, _) = _repo((_) => _ok({'placeId': 'p1', 'count': 0, 'averageStars': null, 'myReview': null}));

    final summary = ((await repo.fetchSummary('p1')) as Ok<PlaceReviewSummary>).value;

    expect(summary.count, 0);
    expect(summary.averageStars, isNull);
    expect(summary.myReview, isNull);
  });

  test('điểm chung là số nguyên trong JSON vẫn đọc được', () async {
    final (repo, _) = _repo((_) => _ok({'placeId': 'p1', 'count': 1, 'averageStars': 4, 'myReview': null}));

    expect(((await repo.fetchSummary('p1')) as Ok<PlaceReviewSummary>).value.averageStars, 4.0);
  });

  test('TC-T184-3 · gửi: cắt khoảng trắng hai đầu, không có Idempotency-Key', () async {
    final (repo, adapter) = _repo((_) => _ok(_review(content: 'Nên đi sớm'), status: 201));

    final sent = ((await repo.submit('p1', stars: 4, content: '  Nên đi sớm  ')) as Ok<PlaceReview>).value;

    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/api/app/v1/community/places/p1/reviews/me');
    expect(request.data, {'stars': 4, 'content': 'Nên đi sớm'});
    expect(request.headers.keys.map((k) => k.toLowerCase()), isNot(contains('idempotency-key')));
    expect(sent.content, 'Nên đi sớm');
  });

  test('TC-T184-4 · lời chỉ có khoảng trắng: không gửi content', () async {
    final (repo, adapter) = _repo((_) => _ok(_review(stars: 5, content: null)));

    await repo.submit('p1', stars: 5, content: '   ');

    expect(adapter.requests.single.data, {'stars': 5});
  });

  test('TC-T184-5 · 201 và 200 đều là xong', () async {
    var status = 201;
    final (repo, _) = _repo((_) => _ok(_review(), status: status));

    expect(await repo.submit('p1', stars: 4), isA<Ok<PlaceReview>>());
    status = 200;
    expect(await repo.submit('p1', stars: 4), isA<Ok<PlaceReview>>());
  });

  Map<String, Object?> listBody(List<Object?> rows, {int? total}) => {
    'success': true,
    'data': rows,
    if (total != null) 'pagination': {'limit': 20, 'offset': 0, 'total': total},
  };

  test('TC-T186-1 · danh sách: đúng đường dẫn, đủ mục, lời null', () async {
    final (repo, adapter) = _repo(
      (_) => _json(listBody([_review(), {..._review(stars: 5, content: null), 'id': 'r2', 'isMine': false}], total: 2)),
    );

    final page =
        ((await repo.fetchReviews('p1', limit: 20, offset: 0)) as Ok<CommunityPage<PlaceReviewEntry>>).value;

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/api/app/v1/community/places/p1/reviews');
    expect(request.queryParameters, {'limit': 20, 'offset': 0});
    expect(page.total, 2);
    expect(page.items.map((e) => e.id), ['r1', 'r2']);
    expect(page.items.map((e) => e.isMine), [true, false]);
    expect(page.items.map((e) => e.review.content), ['Cảnh đẹp', null]);
    expect(page.items.last.review.stars, 5);
    expect(page.items.last.review.author.accountId, 'a1');
  });

  test('TC-T186-2 · một mục thiếu stars: bỏ riêng mục đó', () async {
    final (repo, _) = _repo((_) => _json(listBody([_review()..remove('stars'), {..._review(), 'id': 'r2'}], total: 2)));

    final page =
        ((await repo.fetchReviews('p1', limit: 20, offset: 0)) as Ok<CommunityPage<PlaceReviewEntry>>).value;
    expect(page.items.map((e) => e.id), ['r2']);
    expect(page.total, 2);
  });

  test('mục thiếu isMine: bỏ, không coi là của người khác', () async {
    final (repo, _) = _repo((_) => _json(listBody([_review()..remove('isMine'), {..._review(), 'id': 'r2'}], total: 2)));
    final page =
        ((await repo.fetchReviews('p1', limit: 20, offset: 0)) as Ok<CommunityPage<PlaceReviewEntry>>).value;
    expect(page.items.map((e) => e.id), ['r2']);
  });

  test('thiếu pagination (§6 luật 5) là lỗi; cả trang sai hình dạng cũng là lỗi', () async {
    var body = listBody([_review()]);
    final (repo, _) = _repo((_) => _json(body));
    expect(((await repo.fetchReviews('p1', limit: 20, offset: 0)) as Err).failure, isA<ServerFailure>());

    body = listBody(['lạ'], total: 1);
    expect(((await repo.fetchReviews('p1', limit: 20, offset: 0)) as Err).failure, isA<ServerFailure>());
  });

  test('TC-T184-6 · xoá: 200 là vừa xoá, 404 REVIEW_NOT_FOUND là đã xoá từ trước, 404 PLACE_NOT_FOUND là lỗi', () async {
    var answer = _ok({'deletedAt': '2026-12-30T02:00:00Z'});
    final (repo, adapter) = _repo((_) => answer);

    expect(((await repo.remove('p1')) as Ok<bool>).value, isTrue);
    expect(adapter.requests.single.method, 'DELETE');
    expect(adapter.requests.single.path, '/api/app/v1/community/places/p1/reviews/me');

    answer = _error(404, 'COMMUNITY_REVIEW_NOT_FOUND');
    expect(((await repo.remove('p1')) as Ok<bool>).value, isFalse);

    answer = _error(404, 'COMMUNITY_PLACE_NOT_FOUND');
    expect(((await repo.remove('p1')) as Err<bool>).failure, isA<ApiFailure>());
  });
}
