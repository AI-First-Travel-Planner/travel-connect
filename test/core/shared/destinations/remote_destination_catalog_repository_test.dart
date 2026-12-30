// TASK-020 · TC-01 → TC-05: danh mục điểm đến đọc từ `GET /trip/destinations` (trip-api v0.2 §2.1, §3.1).

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/data/destination_api.dart';
import 'package:travel_connect/core/shared/destinations/data/remote_destination_catalog_repository.dart';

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

/// Sáu điểm đến đúng ví dụ ở contract §2.1.
const _six = [
  {'id': '01900000-0000-7000-8000-000000000001', 'code': 'ha_noi', 'name': 'Hà Nội', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': '01900000-0000-7000-8000-000000000002', 'code': 'da_nang', 'name': 'Đà Nẵng', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': '01900000-0000-7000-8000-000000000003', 'code': 'hoi_an', 'name': 'Hội An', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': '01900000-0000-7000-8000-000000000004', 'code': 'da_lat', 'name': 'Đà Lạt', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': '01900000-0000-7000-8000-000000000005', 'code': 'tp_hcm', 'name': 'TP.HCM', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': '01900000-0000-7000-8000-000000000006', 'code': 'vung_tau', 'name': 'Vũng Tàu', 'timezone': 'Asia/Ho_Chi_Minh'},
];

Map<String, dynamic> _row(int n) => {
  'id': '01900000-0000-7000-8000-${n.toString().padLeft(12, '0')}',
  'code': 'noi_$n',
  'name': 'Nơi $n',
  'timezone': 'Asia/Ho_Chi_Minh',
};

Map<String, dynamic> _page(List<Map<String, dynamic>> rows, {required int total, int offset = 0, int limit = 50}) => {
  'success': true,
  'data': rows,
  'pagination': {'limit': limit, 'offset': offset, 'total': total},
};

Map<String, dynamic> _photo(
  String author, {
  String url = 'https://img.example.test/a.jpg?sig=1',
  int width = 1920,
  int height = 1280,
  Object? license = 'CC BY-SA 4.0',
  Object? licenseUrl = 'https://creativecommons.org/licenses/by-sa/4.0',
  Object? sourceUrl = 'https://commons.wikimedia.org/wiki/File:A.jpg',
}) => {
  'url': url,
  'width': width,
  'height': height,
  'author': author,
  'license': license,
  'licenseUrl': licenseUrl,
  'sourceUrl': sourceUrl,
};

void main() {
  late _Adapter adapter;
  late RemoteDestinationCatalogRepository repo;

  void build(ResponseBody Function(RequestOptions) handler) {
    adapter = _Adapter(handler);
    final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
    addTearDown(client.close);
    repo = RemoteDestinationCatalogRepository(api: DestinationApi(client));
  }

  test('TC-01 · mapper: đúng id, code, name; không có tỉnh thành, toạ độ; field lạ và code lạ không làm hỏng', () async {
    final rows = [
      for (final r in _six) {...r, 'campaign': 'trường lạ, phải bị bỏ qua'},
      {'id': '01900000-0000-7000-8000-000000000007', 'code': 'phu_quoc', 'name': 'Phú Quốc', 'timezone': 'Asia/Ho_Chi_Minh'},
    ];
    build((_) => _json(_page(rows, total: 7)));

    final list = ((await repo.fetchAll()) as Ok<List<Destination>>).value;

    expect(list.map((d) => d.name), ['Hà Nội', 'Đà Nẵng', 'Hội An', 'Đà Lạt', 'TP.HCM', 'Vũng Tàu', 'Phú Quốc']);
    expect(list.first.id, '01900000-0000-7000-8000-000000000001');
    expect(list.first.code, 'ha_noi');
    expect(list.last.code, 'phu_quoc');
    for (final d in list) {
      expect(d.province, '');
      expect(d.lat, isNull);
      expect(d.lng, isNull);
    }
  });

  test('TC-02 · một trang: một request limit=50&offset=0, đúng thứ tự máy chủ', () async {
    build((_) => _json(_page(_six, total: 6)));

    final list = ((await repo.fetchAll()) as Ok<List<Destination>>).value;

    expect(adapter.requests, hasLength(1));
    expect(adapter.requests.single.path, '/api/app/v1/trip/destinations');
    expect(adapter.requests.single.queryParameters, {'limit': 50, 'offset': 0});
    expect(adapter.requests.single.headers['Authorization'], 'Bearer id-token');
    expect(adapter.requests.single.headers.containsKey(ApiHeaderInterceptor.idempotencyKeyHeader), isFalse);
    expect(list.map((d) => d.code), ['ha_noi', 'da_nang', 'hoi_an', 'da_lat', 'tp_hcm', 'vung_tau']);
  });

  test('TC-03 · hai trang (50 + 5): gọi offset 0 rồi 50, đủ 55 nơi đúng thứ tự', () async {
    build((o) {
      final offset = o.queryParameters['offset'] as int;
      return offset == 0
          ? _json(_page([for (var i = 1; i <= 50; i++) _row(i)], total: 55))
          : _json(_page([for (var i = 51; i <= 55; i++) _row(i)], total: 55, offset: 50));
    });

    final list = ((await repo.fetchAll()) as Ok<List<Destination>>).value;

    expect(adapter.requests.map((r) => r.queryParameters['offset']), [0, 50]);
    expect(list, hasLength(55));
    expect(list.first.name, 'Nơi 1');
    expect(list.last.name, 'Nơi 55');
  });

  group('TC-04 · phân trang không nhất quán là ServerFailure', () {
    test('total đổi giữa hai trang', () async {
      build((o) {
        final offset = o.queryParameters['offset'] as int;
        return offset == 0
            ? _json(_page([for (var i = 1; i <= 50; i++) _row(i)], total: 55))
            : _json(_page([for (var i = 51; i <= 55; i++) _row(i)], total: 56, offset: 50));
      });
      expect(((await repo.fetchAll()) as Err).failure, isA<ServerFailure>());
    });

    test('trùng id giữa hai trang', () async {
      build((o) {
        final offset = o.queryParameters['offset'] as int;
        return offset == 0
            ? _json(_page([for (var i = 1; i <= 50; i++) _row(i)], total: 55))
            : _json(_page([_row(50), for (var i = 52; i <= 55; i++) _row(i)], total: 55, offset: 50));
      });
      expect(((await repo.fetchAll()) as Err).failure, isA<ServerFailure>());
    });

    test('offset máy chủ trả không khớp trang đang hỏi', () async {
      build((o) {
        final offset = o.queryParameters['offset'] as int;
        return offset == 0
            ? _json(_page([for (var i = 1; i <= 50; i++) _row(i)], total: 55))
            : _json(_page([for (var i = 51; i <= 55; i++) _row(i)], total: 55, offset: 0));
      });
      expect(((await repo.fetchAll()) as Err).failure, isA<ServerFailure>());
    });

    test('body sai hình dạng contract', () async {
      build((_) => _json({'success': true, 'data': [{'id': 1}], 'pagination': {}}));
      expect(((await repo.fetchAll()) as Err).failure, isA<ServerFailure>());
    });
  });

  test('TC-05 · lỗi: 401, mất mạng, 500', () async {
    build(
      (_) => _json({
        'success': false,
        'error': {'code': 'AUTH_TOKEN_EXPIRED', 'messageVi': 'Phiên hết hạn.'},
      }, status: 401),
    );
    expect(((await repo.fetchAll()) as Err).failure, isA<UnauthenticatedFailure>());

    build((_) => throw const SocketException('mất mạng'));
    expect(((await repo.fetchAll()) as Err).failure, isA<OfflineFailure>());

    build((_) => _json({'success': false}, status: 500));
    expect(((await repo.fetchAll()) as Err).failure, isA<ServerFailure>());
  });

  // TASK-180: ảnh điểm đến (trip-api v0.5 §3.1).
  group('TASK-180 · ảnh điểm đến', () {
    Future<Destination> one(Map<String, dynamic> extra) async {
      build((_) => _json(_page([{..._six.first, ...extra}], total: 1)));
      return ((await repo.fetchAll()) as Ok<List<Destination>>).value.single;
    }

    test('TC-T180-1 · hai ảnh và coverPhoto đủ trường, giữ thứ tự máy chủ', () async {
      final d = await one({
        'photos': [_photo('A'), _photo('B', url: 'https://img.example.test/b.jpg?sig=1', width: 1200, height: 800)],
        'coverPhoto': _photo('A', url: 'https://img.example.test/bia.jpg?sig=1', width: 320, height: 320),
      });

      expect(d.photos.map((p) => p.author), ['A', 'B']);
      final first = d.photos.first;
      expect(first.url, Uri.parse('https://img.example.test/a.jpg?sig=1'));
      expect((first.width, first.height), (1920, 1280));
      expect(first.license, 'CC BY-SA 4.0');
      expect(first.licenseUrl, Uri.parse('https://creativecommons.org/licenses/by-sa/4.0'));
      expect(first.sourceUrl, Uri.parse('https://commons.wikimedia.org/wiki/File:A.jpg'));
      expect(d.coverPhoto!.width, 320);
      expect(d.coverPhoto!.url.path, '/bia.jpg');
    });

    test('TC-T180-2 · AC-T180-6 · ảnh sai chỉ mất ảnh đó, danh mục vẫn đọc được', () async {
      final d = await one({
        'photos': [
          _photo('A')..remove('author'),
          _photo('   '),
          _photo('A', url: 'http://img.example.test/a.jpg'),
          _photo('A', width: 0),
          _photo('A', height: 0),
          'không phải ảnh',
          _photo(' Đúng '),
        ],
        'coverPhoto': {'url': 1},
      });

      expect(d.name, 'Hà Nội');
      expect(d.photos.map((p) => p.author), ['Đúng']);
      expect(d.coverPhoto, isNull);
    });

    test('TC-T180-2 (b) · năm ảnh đúng thì lấy bốn ảnh đầu', () async {
      final d = await one({
        'photos': [for (final a in ['A', 'B', 'C', 'D', 'E']) _photo(a)],
      });

      expect(d.photos.map((p) => p.author), ['A', 'B', 'C', 'D']);
    });

    test('TC-T180-3 · không có photos, coverPhoto (dạng v0.4), hoặc photos sai kiểu', () async {
      final old = await one({});
      expect(old.photos, isEmpty);
      expect(old.coverPhoto, isNull);

      final wrong = await one({'photos': 'x', 'coverPhoto': 'x'});
      expect(wrong.photos, isEmpty);
      expect(wrong.coverPhoto, isNull);
    });

    test('TC-T180-4 · licenseUrl http, license trắng: ảnh vẫn có, trường hỏng là null', () async {
      final d = await one({
        'photos': [_photo('A', license: '  ', licenseUrl: 'http://example.org/l', sourceUrl: null)],
      });

      final photo = d.photos.single;
      expect(photo.license, isNull);
      expect(photo.licenseUrl, isNull);
      expect(photo.sourceUrl, isNull);
    });
  });
}
