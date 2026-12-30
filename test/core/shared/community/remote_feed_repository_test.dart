// TASK-109 · TC-T109-1 đến 10, 12 đến 14: bảng tin, mở bài, thích, lưu qua community-api v0.1.3.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/feed_api.dart';
import 'package:travel_connect/core/shared/community/data/remote_feed_repository.dart';
import 'package:travel_connect/core/shared/community/data/shared_trip_api.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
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

ResponseBody _data(Object? data) => _json({'success': true, 'data': data});

ResponseBody _error(int status, String code, String messageVi) => _json({
      'success': false,
      'error': {'code': code, 'messageVi': messageVi},
    }, status: status);

(RemoteFeedRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteFeedRepository(feed: FeedApi(client), trips: SharedTripApi(client)), adapter);
}

Map<String, Object?> _trip(String id) => {
      'id': id,
      'author': {'accountId': 'a1', 'displayName': 'Minh Anh', 'username': 'minhanh', 'isFollowing': false},
      'destinations': [{'id': 'd1', 'name': 'Đà Nẵng'}],
      'dayCount': 3,
      'activityCount': 9,
      'likeCount': 4,
      'updatedAt': '2026-12-20T03:00:00Z',
    };

Map<String, Object?> _item(String id) => {'kind': 'shared_trip', 'sharedTrip': _trip(id)};

ResponseBody _page(List<Object?> data, {int total = 1}) => _json({
      'success': true,
      'data': data,
      'pagination': {'limit': 20, 'offset': 0, 'total': total},
    });

const _base = 'https://api.example.com/api/app/v1/community';

void main() {
  group('bảng tin', () {
    test('RD-63 dải "Lịch trình đi …": đọc tab for_you theo destinationId', () async {
      final (repo, adapter) = _repo((_) => _page([_item('t1')]));
      final trips = (await repo.fetchTripsTo('d1') as Ok<List<SharedTripPost>>).value;
      expect(trips.single.id, 't1');
      expect(adapter.requests.single.uri.queryParameters, {
        'tab': 'for_you',
        'destinationId': 'd1',
        'limit': '10',
        'offset': '0',
      });
    });

    test('TC-T109-1, AC-T109-1: "Dành cho bạn" giữ thứ tự và tổng số của máy chủ', () async {
      final (repo, adapter) = _repo((_) => _page([_item('t2'), _item('t1')], total: 5));

      final page = (await repo.fetchFeed(FeedTab.forYou) as Ok<CommunityPage<FeedPost>>).value;

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/api/app/v1/community/feed');
      expect(request.queryParameters, {'tab': 'for_you', 'limit': 20, 'offset': 0});
      expect(page.items.map((p) => p.id), ['t2', 't1']);
      expect(page.items, everyElement(isA<SharedTripPost>()));
      expect(page.total, 5);
    });

    test('TC-T109-2, AC-T109-2: "Bạn bè" gửi đúng tab và vị trí trang tiếp', () async {
      final (repo, adapter) = _repo((_) => _page([], total: 0));

      await repo.fetchFeed(FeedTab.following, offset: 20);

      expect(adapter.requests.single.queryParameters, {'tab': 'following', 'limit': 20, 'offset': 20});
    });

    test('TC-T161-3, AC-T161-1: bảng tin theo thành phố gửi thêm destinationId, trang tiếp cũng vậy', () async {
      final (repo, adapter) = _repo((_) => _page([_item('t1')]));

      await repo.fetchFeed(FeedTab.forYou, destinationId: 'd-hoi-an');
      await repo.fetchFeed(FeedTab.forYou, destinationId: 'd-hoi-an', offset: 20);

      expect(adapter.requests.map((r) => r.queryParameters), [
        {'tab': 'for_you', 'limit': 20, 'offset': 0, 'destinationId': 'd-hoi-an'},
        {'tab': 'for_you', 'limit': 20, 'offset': 20, 'destinationId': 'd-hoi-an'},
      ]);
    });

    test('TC-T109-3, AC-T109-6: bỏ mục loại khác và mục thiếu chuyến, không báo lỗi', () async {
      final (repo, _) = _repo((_) => _page([
            {'kind': 'check_in', 'checkIn': {'id': 'c1'}},
            {'kind': 'shared_trip', 'sharedTrip': null},
            _item('t1'),
          ], total: 3));

      final page = (await repo.fetchFeed(FeedTab.forYou) as Ok<CommunityPage<FeedPost>>).value;

      expect(page.items.map((p) => p.id), ['t1']);
      expect(page.total, 3);
    });

    test('TC-T170-3: avatar của một bài bị hỏng thì cả danh sách vẫn đọc được, bài đó không có ảnh', () async {
      Map<String, Object?> item(String id, Object? avatar) {
        final trip = _trip(id);
        return {
          'kind': 'shared_trip',
          'sharedTrip': {...trip, 'author': {...trip['author']! as Map<String, Object?>, 'avatar': avatar}},
        };
      }

      final (repo, _) = _repo(
        (_) => _page([
          item('t1', <String, Object?>{}),
          item('t2', {'mediaId': 'm', 'url': 'https://i.test/a', 'thumbUrl': 'https://i.test/t'}),
        ], total: 2),
      );
      final page = (await repo.fetchFeed(FeedTab.forYou) as Ok<CommunityPage<FeedPost>>).value;
      expect(page.items.map((p) => p.author.avatar?.url), [null, 'https://i.test/t']);
    });

    test('TC-T109-4, AC-T109-5: tab nơi đang ở báo chưa hỗ trợ, không gọi mạng', () async {
      final (repo, adapter) = _repo((_) => _page([]));

      expect((await repo.fetchFeed(FeedTab.nearby) as Err).failure, isA<UnsupportedFailure>());
      expect(adapter.requests, isEmpty);
    });

    test('TC-T109-10: máy chủ lỗi 500', () async {
      final (repo, _) = _repo((_) => _error(500, 'COMMON_INTERNAL', 'Lỗi'));

      expect((await repo.fetchFeed(FeedTab.forYou) as Err).failure, isA<ServerFailure>());
    });

    test('thiếu pagination hoặc chuyến thiếu id là lỗi máy chủ, không throw', () async {
      final (noPage, _) = _repo((_) => _data([_item('t1')]));
      final (noId, _) = _repo((_) => _page([
            {'kind': 'shared_trip', 'sharedTrip': _trip('t1')..remove('id')},
          ]));

      expect((await noPage.fetchFeed(FeedTab.forYou) as Err).failure, isA<ServerFailure>());
      expect((await noId.fetchFeed(FeedTab.forYou) as Err).failure, isA<ServerFailure>());
    });
  });

  group('mở một bài', () {
    test('FR-T109-2: dựng bài từ chuyến chia sẻ', () async {
      final (repo, adapter) = _repo((_) => _data(_trip('t1')));

      final post = (await repo.fetchPost('t1') as Ok<FeedPost>).value;

      expect(adapter.requests.single.uri.toString(), '$_base/shared-trips/t1');
      expect(post, isA<SharedTripPost>());
      expect(post.id, 't1');
      expect(post.author.displayName, 'Minh Anh');
      expect(post.likeCount, 4);
    });

    test('chuyến không còn: giữ mã và câu của máy chủ', () async {
      final (repo, _) = _repo(
          (_) => _error(404, 'COMMUNITY_SHARED_TRIP_NOT_FOUND', 'Không tìm thấy chuyến đi được chia sẻ.'));

      final failure = (await repo.fetchPost('t1') as Err).failure as ApiFailure;

      expect(failure.code, 'COMMUNITY_SHARED_TRIP_NOT_FOUND');
      expect(failure.messageVi, 'Không tìm thấy chuyến đi được chia sẻ.');
    });
  });

  group('thích', () {
    test('TC-T109-5, AC-T109-3: thích gửi PUT, lấy số của máy chủ', () async {
      final (repo, adapter) = _repo((_) => _data({'isLiked': true, 'likeCount': 31}));

      final value = (await repo.setLiked('t1', true) as Ok<({bool isLiked, int likeCount})>).value;

      expect(adapter.requests.single.method, 'PUT');
      expect(adapter.requests.single.uri.toString(), '$_base/posts/t1/like');
      expect(adapter.requests.single.headers.containsKey('Idempotency-Key'), isFalse);
      expect(value, (isLiked: true, likeCount: 31));
    });

    test('TC-T109-6: bỏ thích gửi DELETE', () async {
      final (repo, adapter) = _repo((_) => _data({'isLiked': false, 'likeCount': 30}));

      final value = (await repo.setLiked('t1', false) as Ok<({bool isLiked, int likeCount})>).value;

      expect(adapter.requests.single.method, 'DELETE');
      expect(adapter.requests.single.uri.toString(), '$_base/posts/t1/like');
      expect(value, (isLiked: false, likeCount: 30));
    });
  });

  group('lưu chuyến', () {
    test('TC-T109-14: lưu gửi PUT, xong dù sharedTrip null', () async {
      final (repo, adapter) =
          _repo((_) => _data({'kind': 'shared_trip', 'savedAt': '2026-12-27T01:00:00Z', 'sharedTrip': null}));

      final result = await repo.setSaved('t1', true);

      expect((result as Ok<bool>).value, isTrue);
      expect(adapter.requests.single.method, 'PUT');
      expect(adapter.requests.single.uri.toString(), '$_base/me/saved/shared-trips/t1');
    });

    test('TC-T109-7: bỏ lưu gửi DELETE', () async {
      final (repo, adapter) = _repo((_) => _data({'isSaved': false}));

      final result = await repo.setSaved('t1', false);

      expect((result as Ok<bool>).value, isFalse);
      expect(adapter.requests.single.method, 'DELETE');
      expect(adapter.requests.single.uri.toString(), '$_base/me/saved/shared-trips/t1');
    });

    test('TC-T109-8, AC-T109-4: lưu chuyến của mình giữ câu của máy chủ', () async {
      final (repo, _) = _repo((_) => _error(422, 'COMMUNITY_SAVE_OWN_TRIP', 'Đây là chuyến của bạn.'));

      final failure = (await repo.setSaved('t1', true) as Err).failure as ApiFailure;

      expect(failure.code, 'COMMUNITY_SAVE_OWN_TRIP');
      expect(failure.messageVi, 'Đây là chuyến của bạn.');
    });
  });

  test('id được mã hoá trong đường dẫn', () async {
    final (repo, adapter) = _repo((o) =>
        _data(o.path.contains('/posts/') ? {'isLiked': true, 'likeCount': 1} : {'isSaved': false}));

    await repo.setLiked('t 1', true);
    await repo.setSaved('t 1', false);

    expect(adapter.requests.map((r) => r.uri.toString()), [
      '$_base/posts/t%201/like',
      '$_base/me/saved/shared-trips/t%201',
    ]);
  });

  test('TC-T109-9: việc staging chưa có báo chưa hỗ trợ, không gọi mạng', () async {
    final (repo, adapter) = _repo((_) => _data(null));

    final results = <Result<Object?>>[
      await repo.translate('t1'),
      await repo.fetchTripsForPlace('p1'),
      await repo.addPlaceToTrip(placeId: 'p1', tripId: 'x', idempotencyKey: 'k'),
      await repo.removePlaceFromTrip(placeId: 'p1', tripId: 'x'),
      await repo.fetchSendTargets(),
      await repo.sendPost('t1', ['a'], idempotencyKey: 'k'),
    ];

    for (final result in results) {
      expect((result as Err).failure, isA<UnsupportedFailure>());
    }
    expect(adapter.requests, isEmpty);
  });

  group('gắn vào app', () {
    for (final (name, overrides) in [('bản thật', remoteOverrides), ('bản dev', devOverrides)]) {
      test('TC-T109-12, 13: $name đọc bảng tin từ backend, hết phiên thì ra bản mới', () {
        final container = ProviderContainer(overrides: overrides);
        addTearDown(container.dispose);
        final before = container.read(feedRepositoryProvider);
        expect(before, isA<RemoteFeedRepository>());

        container.invalidate(communitySessionProvider);

        final after = container.read(feedRepositoryProvider);
        expect(after, isA<RemoteFeedRepository>());
        expect(after, isNot(same(before)));
      });
    }
  });
}
