// TASK-034 · AC-2, 4, 5, 7, 8: đọc danh sách và chi tiết tour theo tour-api v0.1 §2, §3.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/tour/data/remote_tour_repository.dart';
import 'package:travel_connect/features/tour/data/tour_api.dart';
import 'package:travel_connect/features/tour/domain/tour.dart';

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

(RemoteTourRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteTourRepository(api: TourApi(client)), adapter);
}

const _destinationId = '01900000-0000-7000-8000-000000000004';

Map<String, Object?> _photo({String url = 'https://media.example.com/a.jpg?sig=x', String author = 'Nguyễn A'}) => {
  'url': url,
  'width': 400,
  'height': 400,
  'author': author,
  'license': 'CC BY-SA 4.0',
  'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0',
  'sourceUrl': 'https://commons.wikimedia.org/wiki/File:A.jpg',
};

/// Mẫu của `tour-api.md` §2.1, có thêm field lạ để kiểm bỏ qua an toàn.
Map<String, Object?> _summary({
  String id = '01900000-0000-7000-8000-0000000d0401',
  Object? coverImage,
  Object? price,
  Object? duration,
  Object? providerName = 'Nhà cung cấp mẫu',
}) => {
  'id': id,
  'destinationId': _destinationId,
  'name': 'Thác Datanla và hồ Tuyền Lâm nửa ngày',
  'providerName': providerName,
  'coverImage': coverImage,
  'price':
      price ??
      {
        'amountVnd': 390000,
        'status': 'known',
        'unit': 'per_person',
        'isEstimate': true,
        'source': 'dữ liệu mẫu',
        'updatedAt': '2026-12-31T00:00:00Z',
      },
  'duration': duration ?? {'minutes': 240, 'status': 'known'},
  'rating': null,
  'ratingCount': null,
  'isSample': true,
  'fieldLa': 1,
};

Map<String, Object?> _detail({
  Object? images = const <Object?>[],
  Object? providerUrl,
  List<String> includes = const ['Xe đưa đón'],
  List<String> excludes = const [],
}) => {
  ..._summary()..remove('coverImage'),
  'images': images,
  'providerUrl': providerUrl,
  'includes': includes,
  'excludes': excludes,
  'isInItinerary': null,
};

ResponseBody _page(List<Object?> rows, {int? total}) => _json({
  'success': true,
  'data': rows,
  'pagination': {'limit': 20, 'offset': 0, 'total': total ?? rows.length},
});

T _ok<T>(Result<T> result) => (result as Ok<T>).value;
Failure _err<T>(Result<T> result) => (result as Err<T>).failure;

void main() {
  test('§2.1: gọi đúng đường dẫn, đọc đủ field App dùng và `pagination.total`', () async {
    final (repo, adapter) = _repo((_) => _page([_summary(coverImage: _photo())], total: 24));

    final page = _ok(await repo.fetchTours(_destinationId, offset: 20));

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/api/app/v1/tour/tours');
    expect(request.queryParameters, {'destinationId': _destinationId, 'limit': 20, 'offset': 20});
    expect(page.total, 24);
    final tour = page.items.single;
    expect(tour.id, '01900000-0000-7000-8000-0000000d0401');
    expect(tour.destinationId, _destinationId);
    expect(tour.name, 'Thác Datanla và hồ Tuyền Lâm nửa ngày');
    expect(tour.providerName, 'Nhà cung cấp mẫu');
    expect(tour.priceVnd, 390000);
    expect(tour.durationMinutes, 240);
    expect(tour.isSample, isTrue);
    expect(tour.cover!.author, 'Nguyễn A');
    expect(tour.cover!.license, 'CC BY-SA 4.0');
  });

  test('§2.1: có chữ tìm thì gửi `q`', () async {
    final (repo, adapter) = _repo((_) => _page([]));

    expect(_ok(await repo.fetchTours(_destinationId, q: 'thác')).items, isEmpty);

    expect(adapter.requests.single.queryParameters, {
      'destinationId': _destinationId,
      'q': 'thác',
      'limit': 20,
      'offset': 0,
    });
  });

  test('§3.1: thiếu giá, thời lượng, nhà cung cấp, ảnh thành null, không thành 0', () async {
    final (repo, _) = _repo(
      (_) => _page([
        _summary(
          providerName: null,
          price: {'amountVnd': null, 'status': 'unknown', 'unit': 'per_person', 'isEstimate': true},
          duration: {'minutes': null, 'status': 'unknown'},
        ),
      ]),
    );

    final tour = _ok(await repo.fetchTours(_destinationId)).items.single;

    expect(tour.priceVnd, isNull);
    expect(tour.durationMinutes, isNull);
    expect(tour.providerName, isNull);
    expect(tour.cover, isNull);
  });

  test('`status = unknown` thắng số đi kèm; nhà cung cấp toàn khoảng trắng coi như thiếu', () async {
    final (repo, _) = _repo(
      (_) => _page([
        _summary(
          providerName: '  ',
          price: {'amountVnd': 0, 'status': 'unknown', 'unit': 'per_person', 'isEstimate': true},
          duration: {'minutes': 0, 'status': 'unknown'},
        ),
      ]),
    );

    final tour = _ok(await repo.fetchTours(_destinationId)).items.single;

    expect(tour.priceVnd, isNull);
    expect(tour.durationMinutes, isNull);
    expect(tour.providerName, isNull);
  });

  test('ảnh không ghi công được hoặc không phải https thì bỏ ảnh, tour vẫn còn', () async {
    final (repo, _) = _repo(
      (_) => _page([
        _summary(
          id: 'a',
          coverImage: _photo(author: ' '),
        ),
        _summary(
          id: 'b',
          coverImage: _photo(url: 'http://media.example.com/a.jpg'),
        ),
        _summary(id: 'c', coverImage: {'url': 'https://media.example.com/a.jpg'}),
      ]),
    );

    final page = _ok(await repo.fetchTours(_destinationId));

    expect([for (final t in page.items) t.id], ['a', 'b', 'c']);
    expect([for (final t in page.items) t.cover], [null, null, null]);
  });

  test('một mục hỏng thì bỏ riêng mục đó; mọi mục hỏng hoặc thiếu `pagination` là lỗi máy chủ', () async {
    final (some, _) = _repo(
      (_) => _page([
        {'id': 'x'},
        _summary(),
      ]),
    );
    expect(_ok(await some.fetchTours(_destinationId)).items, hasLength(1));

    final (none, _) = _repo(
      (_) => _page([
        {'id': 'x'},
      ]),
    );
    expect(_err(await none.fetchTours(_destinationId)), isA<ServerFailure>());

    final (noPaging, _) = _repo((_) => _json({'success': true, 'data': <Object?>[]}));
    expect(_err(await noPaging.fetchTours(_destinationId)), isA<ServerFailure>());
  });

  test('§2.1: lỗi của máy chủ giữ mã và câu', () async {
    final (repo, _) = _repo(
      (_) => _json({
        'success': false,
        'error': {'code': 'TRIP_DESTINATION_NOT_FOUND', 'messageVi': 'Không tìm thấy điểm đến.', 'messageEn': 'x'},
      }, status: 404),
    );

    final failure = _err(await repo.fetchTours('sai')) as ApiFailure;

    expect(failure.code, 'TRIP_DESTINATION_NOT_FOUND');
    expect(failure.displayMessage, 'Không tìm thấy điểm đến.');
  });

  test('§2.2: chi tiết không gửi `tripId`, đọc ảnh, liên kết, phần gồm và không gồm', () async {
    final (repo, adapter) = _repo(
      (_) => _json({
        'success': true,
        'data': _detail(
          images: [
            _photo(),
            _photo(author: 'B'),
            'hỏng',
          ],
          providerUrl: 'https://tour.example.com/a?b=1',
          includes: ['Xe đưa đón', ' '],
        ),
      }),
    );

    final tour = _ok(await repo.fetchTour('id/lạ'));

    final request = adapter.requests.single;
    expect(request.path, '/api/app/v1/tour/tours/id%2Fl%E1%BA%A1');
    expect(request.queryParameters, isEmpty);
    expect(tour, isA<Tour>());
    expect([for (final p in tour.photos) p.author], ['Nguyễn A', 'B']);
    expect(tour.providerUrl, Uri.parse('https://tour.example.com/a?b=1'));
    expect(tour.includes, ['Xe đưa đón']);
    expect(tour.excludes, isEmpty);
    expect(tour.isSample, isTrue);
  });

  test('§3.2: tối đa 5 ảnh; liên kết không phải https thì coi như không có', () async {
    final (repo, _) = _repo(
      (_) => _json({
        'success': true,
        'data': _detail(
          images: [for (var i = 0; i < 7; i++) _photo(author: 'A$i')],
          providerUrl: 'http://tour.example.com',
        ),
      }),
    );

    final tour = _ok(await repo.fetchTour('a'));

    expect(tour.photos, hasLength(5));
    expect(tour.providerUrl, isNull);
  });

  test('§2.2: tour đã ẩn trả `TOUR_NOT_FOUND`', () async {
    final (repo, _) = _repo(
      (_) => _json({
        'success': false,
        'error': {'code': 'TOUR_NOT_FOUND', 'messageVi': 'Tour này không còn.', 'messageEn': 'x'},
      }, status: 404),
    );

    expect((_err(await repo.fetchTour('a')) as ApiFailure).code, 'TOUR_NOT_FOUND');
  });
}
