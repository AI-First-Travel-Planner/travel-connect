// TASK-049 · TC-01 → TC-03: repository chia sẻ chuyến qua community-api v0.1.3 §2.5.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/share/data/remote_trip_share_repository.dart';
import 'package:travel_connect/features/share/data/trip_share_api.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';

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

const _tripId = '01900000-0000-7000-8000-0000000c0001';

Map<String, dynamic> _ok(Object data) => {'success': true, 'data': data};

Map<String, dynamic> _share({
  String level = 'private',
  String? linkUrl,
  bool showDates = false,
  bool showCost = false,
}) => {
  'tripId': _tripId,
  'sharedTripId': null,
  'level': level,
  'linkToken': linkUrl == null ? null : 'tok',
  'linkUrl': linkUrl,
  'showDates': showDates,
  'showCost': showCost,
  'caption': null,
  'publishedAt': null,
  'updatedAt': '2026-12-28T03:00:00Z',
  'foo': 'trường lạ, phải bị bỏ qua',
};

Map<String, dynamic> _error(String code, {String? messageVi}) => {
  'success': false,
  'error': {'code': code, 'messageVi': messageVi},
};

void main() {
  late _Adapter adapter;
  late RemoteTripShareRepository repo;

  void build(ResponseBody Function(RequestOptions) handler) {
    adapter = _Adapter(handler);
    final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
    addTearDown(client.close);
    repo = RemoteTripShareRepository(api: TripShareApi(client));
  }

  Object? body(int i) => adapter.requests[i].data is String
      ? jsonDecode(adapter.requests[i].data as String)
      : adapter.requests[i].data;

  group('TC-01 · fetch', () {
    test('GET đúng path, field null giữ null, field lạ bỏ qua', () async {
      build((_) => _json(_ok(_share())));

      final result = await repo.fetch(_tripId);

      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, '/api/app/v1/community/trips/$_tripId/share');
      final share = (result as Ok<TripShare>).value;
      expect(share.tripId, _tripId);
      expect(share.level, ShareLevel.private);
      expect(share.levelKnown, isTrue);
      expect(share.sharedTripId, isNull);
      expect(share.linkUrl, isNull);
      expect(share.caption, isNull);
      expect(share.publishedAt, isNull);
      expect(share.showDates, isFalse);
      expect(share.showCost, isFalse);
    });

    test('level lạ đọc thành riêng tư và đánh dấu không rõ mức', () async {
      build((_) => _json(_ok(_share(level: 'friends'))));

      final share = (await repo.fetch(_tripId) as Ok<TripShare>).value;

      expect(share.level, ShareLevel.private);
      expect(share.levelKnown, isFalse);
    });
  });

  group('TC-02 · update', () {
    test('không truyền caption thì body không có khoá caption; null thì xoá; chuỗi thì gửi', () async {
      build((_) => _json(_ok(_share(level: 'link', linkUrl: 'https://x.test/s/abc', showCost: true))));

      await repo.update(_tripId, level: ShareLevel.link, showDates: false, showCost: true);
      await repo.update(_tripId, level: ShareLevel.link, showDates: false, showCost: true, caption: const CaptionClear());
      await repo.update(
        _tripId,
        level: ShareLevel.link,
        showDates: false,
        showCost: true,
        caption: const CaptionSet('Đi biển'),
      );

      expect(adapter.requests.map((r) => r.method), ['PUT', 'PUT', 'PUT']);
      expect(adapter.requests.first.path, '/api/app/v1/community/trips/$_tripId/share');
      expect(body(0), {'level': 'link', 'showDates': false, 'showCost': true});
      expect(body(1), {'level': 'link', 'showDates': false, 'showCost': true, 'caption': null});
      expect(body(2), {'level': 'link', 'showDates': false, 'showCost': true, 'caption': 'Đi biển'});
      // PUT tự idempotent: không gửi Idempotency-Key.
      expect(adapter.requests.first.headers.containsKey(ApiHeaderInterceptor.idempotencyKeyHeader), isFalse);
    });

    test('trả TripShare sau khi ghi', () async {
      build((_) => _json(_ok(_share(level: 'link', linkUrl: 'https://x.test/s/abc'))));

      final share = (await repo.update(_tripId, level: ShareLevel.link, showDates: false, showCost: false)
              as Ok<TripShare>)
          .value;

      expect(share.level, ShareLevel.link);
      expect(share.linkUrl, 'https://x.test/s/abc');
    });
  });

  group('TC-03 · rotateLink và lỗi', () {
    test('POST link-rotation gửi đúng key truyền vào, hai lần cùng key', () async {
      build((_) => _json(_ok(_share(level: 'link', linkUrl: 'https://x.test/s/new'))));

      await repo.rotateLink(_tripId, idempotencyKey: 'k-1');
      await repo.rotateLink(_tripId, idempotencyKey: 'k-1');

      expect(adapter.requests.map((r) => r.method), ['POST', 'POST']);
      expect(adapter.requests.first.path, '/api/app/v1/community/trips/$_tripId/share/link-rotation');
      final keys = adapter.requests.map((r) => r.headers[ApiHeaderInterceptor.idempotencyKeyHeader]).toList();
      expect(keys, ['k-1', 'k-1']);
    });

    test('PUT trả 409 COMMUNITY_TRIP_NOT_SHAREABLE', () async {
      build((_) => _json(_error('COMMUNITY_TRIP_NOT_SHAREABLE'), status: 409));

      final result = await repo.update(_tripId, level: ShareLevel.link, showDates: false, showCost: false);

      expect((result as Err).failure, isA<ApiFailure>().having((f) => f.code, 'code', 'COMMUNITY_TRIP_NOT_SHAREABLE'));
    });

    test('POST trả 409 COMMUNITY_SHARE_PRIVATE', () async {
      build((_) => _json(_error('COMMUNITY_SHARE_PRIVATE'), status: 409));

      final result = await repo.rotateLink(_tripId, idempotencyKey: 'k-2');

      expect((result as Err).failure, isA<ApiFailure>().having((f) => f.code, 'code', 'COMMUNITY_SHARE_PRIVATE'));
    });
  });
}
