// TASK-172 · TC-T172-1, TC-T172-2: mức ai xem được của mọi chuyến, `GET /community/me/shares` (community-api v0.2 §2.5).

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/share/data/remote_my_trip_shares_repository.dart';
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

ResponseBody _json(Object body) => ResponseBody.fromString(
  jsonEncode(body),
  200,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

Map<String, Object?> _row(int i, {String level = 'link'}) => {
  'tripId': 't$i',
  'sharedTripId': 's$i',
  'level': level,
  'foo': 'trường lạ, phải bị bỏ qua',
};

Map<String, Object?> _page(List<Object?> rows, {required int offset, required int total}) => {
  'success': true,
  'data': rows,
  'pagination': {'limit': 50, 'offset': offset, 'total': total},
};

void main() {
  late _Adapter adapter;
  late RemoteMyTripSharesRepository repo;

  void build(ResponseBody Function(RequestOptions) handler) {
    adapter = _Adapter(handler);
    final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
    addTearDown(client.close);
    repo = RemoteMyTripSharesRepository(api: TripShareApi(client));
  }

  int offsetOf(RequestOptions o) => int.parse('${o.queryParameters['offset']}');

  Future<Map<String, ShareLevel?>> levels() async => (await repo.fetchLevels() as Ok<Map<String, ShareLevel?>>).value;

  group('TC-T172-1 · đọc hết các trang', () {
    test('51 chuyến: gửi limit=50, offset 0 rồi 50, đủ 51 mức', () async {
      build((o) {
        final offset = offsetOf(o);
        return _json(_page([for (var i = offset; i < 51 && i < offset + 50; i++) _row(i)], offset: offset, total: 51));
      });

      expect(await levels(), hasLength(51));
      expect(adapter.requests.map((r) => r.method), ['GET', 'GET']);
      expect(adapter.requests.first.path, '/api/app/v1/community/me/shares');
      expect(adapter.requests.map((r) => '${r.queryParameters['limit']}'), ['50', '50']);
      expect(adapter.requests.map(offsetOf), [0, 50]);
    });

    test('dòng trùng giữa hai trang: một mức cho mỗi chuyến, theo dòng đọc sau', () async {
      build((o) => offsetOf(o) == 0
          ? _json(_page([for (var i = 0; i < 50; i++) _row(i)], offset: 0, total: 51))
          : _json(_page([_row(49, level: 'public')], offset: 50, total: 51)));

      final result = await levels();
      expect(result, hasLength(50));
      expect(result['t49'], ShareLevel.public);
      expect(result['t48'], ShareLevel.link);
    });

    test('trang hai rỗng khi chưa đủ total: dừng', () async {
      build((o) => offsetOf(o) == 0
          ? _json(_page([_row(1)], offset: 0, total: 9))
          : _json(_page([], offset: offsetOf(o), total: 9)));

      expect(await levels(), {'t1': ShareLevel.link});
      expect(adapter.requests, hasLength(2));
    });

    test('không chia sẻ chuyến nào: rỗng, gọi một lần', () async {
      build((_) => _json(_page([], offset: 0, total: 0)));

      expect(await levels(), isEmpty);
      expect(adapter.requests, hasLength(1));
    });
  });

  group('TC-T172-2 · mức và lỗi', () {
    test('link, public; giá trị lạ là chưa biết, không đoán là riêng tư', () async {
      build((_) => _json(_page([_row(1), _row(2, level: 'public'), _row(3, level: 'friends')], offset: 0, total: 3)));

      expect(await levels(), {'t1': ShareLevel.link, 't2': ShareLevel.public, 't3': null});
    });

    test('thân sai hình dạng: ServerFailure', () async {
      build((_) => _json({'success': true, 'data': [{'tripId': 1}], 'pagination': {'limit': 50, 'offset': 0, 'total': 1}}));
      expect((await repo.fetchLevels() as Err).failure, isA<ServerFailure>());

      build((_) => _json({'success': true, 'data': <Object>[]}));
      expect((await repo.fetchLevels() as Err).failure, isA<ServerFailure>());
    });

    test('mất mạng: OfflineFailure', () async {
      build((o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError));
      expect((await repo.fetchLevels() as Err).failure, isA<OfflineFailure>());
    });

    test('trang sau lỗi thì cả lần đọc lỗi, không trả danh sách thiếu', () async {
      build((o) => offsetOf(o) == 0
          ? _json(_page([_row(1)], offset: 0, total: 2))
          : throw DioException(requestOptions: o, type: DioExceptionType.connectionError));
      expect((await repo.fetchLevels() as Err).failure, isA<OfflineFailure>());
    });
  });
}
