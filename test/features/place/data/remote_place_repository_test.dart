// TASK-114 · TC-T114-1 → TC-T114-6: đọc chi tiết và nơi gần qua place-api v0.3 §2.2, §2.3.
// TASK-138 · TC-T138-1 → TC-T138-6: ảnh, liên kết nhà cung cấp, nguồn bài giới thiệu (place-api v0.4 §3.7).

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/place/data/place_api.dart';
import 'package:travel_connect/features/place/data/remote_place_repository.dart';
import 'package:travel_connect/features/place/domain/place_detail.dart';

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

(RemotePlaceRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemotePlaceRepository(api: PlaceApi(client)), adapter);
}

/// Mẫu `…e0101` của `place-api.md` §2.1, §2.2, có thêm field lạ để kiểm bỏ qua an toàn.
Map<String, Object?> _place({
  String id = 'p1',
  String type = 'attraction',
  String name = 'Chùa Cầu',
  String? diningCategory,
}) => {
  'id': id,
  'destinationId': '01900000-0000-7000-8000-000000000003',
  'type': type,
  'name': name,
  'address': 'Nguyễn Thị Minh Khai, Hội An',
  'category': 'landmark',
  'diningCategory': diningCategory,
  'coordinates': {'lat': 15.8770, 'lng': 108.3260},
  'interestTags': ['culture_history', 'photography'],
  'dishes': null,
  'openingHours': {
    'status': 'known',
    'weekly': [
      for (var d = 1; d <= 7; d++)
        {
          'dayOfWeek': d,
          'isClosed': false,
          'periods': [
            {'open': '08:00', 'close': '17:00'},
          ],
        },
    ],
    'closedDates': <String>[],
    'source': 'Nguồn dữ liệu địa điểm',
    'updatedAt': '2026-10-20T00:00:00Z',
  },
  'visitDuration': {'minutes': 45, 'status': 'known', 'source': 'nhập tay', 'updatedAt': '2026-10-22T00:00:00Z'},
  'price': {
    'amountVnd': 120000,
    'status': 'known',
    'unit': 'per_person',
    'isEstimate': true,
    'source': 'Nguồn dữ liệu địa điểm',
    'updatedAt': '2026-10-20T00:00:00Z',
  },
  'rating': 4.6,
  'ratingCount': 12850,
  'providerUrl': null,
  'source': 'Nguồn dữ liệu địa điểm',
  'updatedAt': '2026-10-22T00:00:00Z',
  'laThem': 1,
};

Map<String, Object?> _detail(Map<String, Object?> place, {Object? introduction, Object? phone}) => {
  'success': true,
  'data': {'place': place, 'introduction': introduction, 'phone': phone},
};

/// `Photo` theo `place-api.md` §3.7.
Map<String, Object?> _photo(String name) => {
  'url': 'https://img.example.test/$name.jpg?sig=abc',
  'width': 1600,
  'height': 1200,
  'author': 'Tác giả $name',
  'license': 'CC BY-SA 4.0',
  'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0',
  'sourceUrl': 'https://commons.wikimedia.org/wiki/File:$name.jpg',
};

/// Chi tiết của một nơi có [photos].
Map<String, Object?> _detailWithPhotos(Object? photos, {Map<String, Object?>? place}) {
  final body = _detail(place ?? _place());
  (body['data']! as Map<String, Object?>)['photos'] = photos;
  return body;
}

Future<PlaceDetail> _fetch(Map<String, Object?> body) async {
  final (repo, _) = _repo((_) => _json(body));
  return ((await repo.fetchDetail('p1')) as Ok<PlaceDetail>).value;
}

Map<String, Object?> _nearbyPage(List<Object?> data) => {
  'success': true,
  'data': data,
  'pagination': {'limit': 10, 'offset': 0, 'total': data.length},
};

void main() {
  test('TC-T114-1 · đọc chi tiết mẫu e0101: đúng đường dẫn, đủ field', () async {
    final (repo, adapter) = _repo(
      (_) => _json(
        _detail(
          _place(),
          introduction: {
            'text': 'Cây cầu có mái che bắc qua con lạch nhỏ trong phố cổ.',
            'sourceUrl': 'https://example.org/chua-cau',
          },
        ),
      ),
    );

    final detail = ((await repo.fetchDetail('p1')) as Ok<PlaceDetail>).value;

    expect(adapter.requests, hasLength(1));
    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/api/app/v1/place/places/p1');
    final place = detail.place;
    expect(place.name, 'Chùa Cầu');
    expect(place.kind, PlaceKind.attraction);
    expect(place.category, PlaceCategory.landmark);
    expect(place.address, 'Nguyễn Thị Minh Khai, Hội An');
    expect(detail.introduction, 'Cây cầu có mái che bắc qua con lạch nhỏ trong phố cổ.');
    expect(place.price.amountVnd, 120000);
    expect(place.price.unit, PriceUnit.perPerson);
    expect(place.price.updatedAt, DateTime.utc(2026, 10, 20));
    expect(place.visitDuration.minutes, 45);
    expect(place.openingHours.isKnown, isTrue);
    expect(place.openingHours.weekly, hasLength(7));
    expect(place.openingHours.weekly!.first.periods.single.open, '08:00');
    expect(place.coordinates!.lat, 15.877);
    expect(place.rating, 4.6);
    expect(place.ratingCount, 12850);
  });

  test('TC-T114-1 · nơi thiếu dữ liệu: null giữ là null, không thành 0', () async {
    final place = _place()
      ..['address'] = null
      ..['category'] = 'spaceport'
      ..['coordinates'] = null
      ..['rating'] = null
      ..['ratingCount'] = null
      ..['updatedAt'] = null
      ..['openingHours'] = {
        'status': 'unknown',
        'weekly': null,
        'closedDates': <String>[],
        'source': null,
        'updatedAt': null,
      }
      ..['visitDuration'] = {'minutes': null, 'status': 'unknown', 'source': null, 'updatedAt': null}
      ..['price'] = {
        'amountVnd': null,
        'status': 'unknown',
        'unit': 'per_person',
        'isEstimate': true,
        'source': null,
        'updatedAt': null,
      };
    final (repo, _) = _repo((_) => _json(_detail(place)));

    final detail = ((await repo.fetchDetail('p1')) as Ok<PlaceDetail>).value;

    expect(detail.introduction, isNull);
    expect(detail.place.address, isNull);
    expect(detail.place.category, isNull, reason: 'category lạ coi như null');
    expect(detail.place.coordinates, isNull);
    expect(detail.place.rating, isNull);
    expect(detail.place.openingHours.isKnown, isFalse);
    expect(detail.place.openingHours.weekly, isNull);
    expect(detail.place.visitDuration.minutes, isNull);
    expect(detail.place.price.amountVnd, isNull);
    expect(detail.place.price.isKnown, isFalse);
    expect(detail.place.price.updatedAt, isNull);
  });

  test('TC-T119-1 · mẫu e0109: quán ăn có diningCategory và phone', () async {
    final (repo, _) = _repo(
      (_) => _json(_detail(_place(type: 'dining', diningCategory: 'restaurant'), phone: '+842412345678')),
    );

    final detail = ((await repo.fetchDetail('p1')) as Ok<PlaceDetail>).value;

    expect(detail.place.kind, PlaceKind.dining);
    expect(detail.place.diningCategory, DiningCategory.restaurant);
    expect(detail.phone, '+842412345678');
  });

  test('TC-T119-1 · đủ sáu giá trị diningCategory của contract', () async {
    const wire = {
      'restaurant': DiningCategory.restaurant,
      'cafe': DiningCategory.cafe,
      'street_food': DiningCategory.streetFood,
      'seafood': DiningCategory.seafood,
      'dessert_drinks': DiningCategory.dessertDrinks,
      'bar': DiningCategory.bar,
    };
    for (final entry in wire.entries) {
      final (repo, _) = _repo((_) => _json(_detail(_place(type: 'dining', diningCategory: entry.key))));
      final detail = ((await repo.fetchDetail('p1')) as Ok<PlaceDetail>).value;
      expect(detail.place.diningCategory, entry.value, reason: entry.key);
    }
  });

  test('TC-T119-2 · diningCategory lạ: Ok, coi như null', () async {
    final (repo, _) = _repo((_) => _json(_detail(_place(type: 'dining', diningCategory: 'food_truck'))));

    final result = await repo.fetchDetail('p1');

    expect(result, isA<Ok<PlaceDetail>>());
    expect((result as Ok<PlaceDetail>).value.place.diningCategory, isNull);
  });

  test('TC-T119-3 · phản hồi dạng TASK-114 không có hai field: null cả hai', () async {
    final place = _place(type: 'dining')..remove('diningCategory');
    final body = {
      'success': true,
      'data': {'place': place},
    };
    final (repo, _) = _repo((_) => _json(body));

    final detail = ((await repo.fetchDetail('p1')) as Ok<PlaceDetail>).value;

    expect(detail.place.diningCategory, isNull);
    expect(detail.phone, isNull);
  });

  test('TC-T119-4 · phone chỉ khoảng trắng là null; có khoảng trắng hai đầu thì cắt', () async {
    final (blank, _) = _repo((_) => _json(_detail(_place(), phone: '   ')));
    expect(((await blank.fetchDetail('p1')) as Ok<PlaceDetail>).value.phone, isNull);

    final (padded, _) = _repo((_) => _json(_detail(_place(), phone: ' +842412345678 ')));
    expect(((await padded.fetchDetail('p1')) as Ok<PlaceDetail>).value.phone, '+842412345678');
  });

  test('TC-T119-5 · nơi gần quán ăn mang diningCategory', () async {
    final (repo, _) = _repo(
      (_) => _json(
        _nearbyPage([
          {'place': _place(id: 'a', type: 'dining', diningCategory: 'cafe'), 'distanceMeters': 180},
          {'place': _place(id: 'b', type: 'dining'), 'distanceMeters': 300},
        ]),
      ),
    );

    final items = ((await repo.fetchNearby('p1', PlaceKind.dining)) as Ok<List<NearbyPlace>>).value;

    expect(items.first.place.diningCategory, DiningCategory.cafe);
    expect(items.last.place.diningCategory, isNull);
  });

  test('TC-T119-6 · type attraction mà có diningCategory (sai contract): bỏ qua diningCategory', () async {
    final (repo, _) = _repo((_) => _json(_detail(_place(diningCategory: 'bar'))));

    final detail = ((await repo.fetchDetail('p1')) as Ok<PlaceDetail>).value;

    expect(detail.place.kind, PlaceKind.attraction);
    expect(detail.place.diningCategory, isNull);
  });

  test('TC-T114-2 · nơi gần: đúng query, giữ thứ tự máy chủ', () async {
    final (repo, adapter) = _repo(
      (_) => _json(
        _nearbyPage([
          {'place': _place(id: 'a'), 'distanceMeters': 180},
          {'place': _place(id: 'b'), 'distanceMeters': 950},
          {'place': _place(id: 'c'), 'distanceMeters': 4200},
        ]),
      ),
    );

    final items = ((await repo.fetchNearby('p1', PlaceKind.attraction)) as Ok<List<NearbyPlace>>).value;

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/api/app/v1/place/places/p1/nearby');
    expect(adapter.requests.single.queryParameters, {'type': 'attraction', 'limit': 10, 'offset': 0});
    expect(items.map((n) => n.distanceMeters), [180, 950, 4200]);
    expect(items.map((n) => n.place.id), ['a', 'b', 'c']);
  });

  test('TC-T114-2 · nơi gần quán ăn gửi type=dining', () async {
    final (repo, adapter) = _repo((_) => _json(_nearbyPage([])));

    final result = await repo.fetchNearby('p1', PlaceKind.dining);

    expect((result as Ok<List<NearbyPlace>>).value, isEmpty);
    expect(adapter.requests.single.queryParameters['type'], 'dining');
  });

  test('TC-T114-3 · chi tiết có type lạ: lỗi máy chủ', () async {
    final (repo, _) = _repo((_) => _json(_detail(_place(type: 'spaceship'))));

    expect(((await repo.fetchDetail('p1')) as Err).failure, isA<ServerFailure>());
  });

  test('TC-T114-3 · chi tiết có status, unit lạ: lỗi máy chủ', () async {
    final badStatus = _place()..['openingHours'] = {'status': 'maybe', 'weekly': null, 'closedDates': <String>[]};
    final (repo1, _) = _repo((_) => _json(_detail(badStatus)));
    expect(((await repo1.fetchDetail('p1')) as Err).failure, isA<ServerFailure>());

    final badUnit = _place()..['price'] = {'amountVnd': 1, 'status': 'known', 'unit': 'per_hour', 'isEstimate': true};
    final (repo2, _) = _repo((_) => _json(_detail(badUnit)));
    expect(((await repo2.fetchDetail('p1')) as Err).failure, isA<ServerFailure>());
  });

  test('TC-T114-4 · nơi gần có một mục hỏng: bỏ mục đó, giữ phần còn lại', () async {
    final (repo, _) = _repo(
      (_) => _json(
        _nearbyPage([
          {'place': _place(id: 'a'), 'distanceMeters': 180},
          {'place': _place(id: 'x')},
          {'place': _place(id: 'y', type: 'spaceship'), 'distanceMeters': 300},
          {'place': _place(id: 'b'), 'distanceMeters': 950},
        ]),
      ),
    );

    final items = ((await repo.fetchNearby('p1', PlaceKind.attraction)) as Ok<List<NearbyPlace>>).value;

    expect(items.map((n) => n.place.id), ['a', 'b']);
  });

  test('TC-T114-5 · 404 PLACE_NOT_FOUND: ApiFailure giữ câu của máy chủ', () async {
    final (repo, _) = _repo(
      (_) => _json({
        'success': false,
        'error': {'code': 'PLACE_NOT_FOUND', 'messageVi': 'Không tìm thấy địa điểm.', 'messageEn': 'Place not found.'},
      }, status: 404),
    );

    final failure = ((await repo.fetchDetail('p1')) as Err).failure;

    expect(failure, isA<ApiFailure>().having((f) => f.code, 'code', 'PLACE_NOT_FOUND'));
    expect(failure.displayMessage, 'Không tìm thấy địa điểm.');
  });

  test('TC-T114-6 · placeId có ký tự đặc biệt được mã hoá trong đường dẫn', () async {
    final (repo, adapter) = _repo((_) => _json(_nearbyPage([])));

    await repo.fetchNearby('a/b c', PlaceKind.attraction);

    expect(adapter.requests.single.uri.path, '/api/app/v1/place/places/a%2Fb%20c/nearby');
  });

  test('TC-T138-1 · ảnh bìa, trang nhà cung cấp, nguồn bài và hai ảnh đủ trường', () async {
    final place = _place()
      ..['coverPhoto'] = {..._photo('bia'), 'width': 320, 'height': 320}
      ..['providerUrl'] = 'https://booking.example.test/p1';
    final body = _detail(place, introduction: {'text': 'Bài.', 'sourceUrl': 'https://example.org/chua-cau'});
    (body['data']! as Map<String, Object?>)['photos'] = [
      _photo('a'),
      {..._photo('b'), 'license': null, 'licenseUrl': null, 'sourceUrl': null},
    ];

    final detail = await _fetch(body);

    expect(detail.place.coverPhoto!.url, Uri.parse('https://img.example.test/bia.jpg?sig=abc'));
    expect(detail.place.coverPhoto!.width, 320);
    expect(detail.place.providerUrl, Uri.parse('https://booking.example.test/p1'));
    expect(detail.introduction, 'Bài.');
    expect(detail.introductionSourceUrl, Uri.parse('https://example.org/chua-cau'));
    expect(detail.photos.map((p) => p.author), ['Tác giả a', 'Tác giả b']);
    expect(detail.photos.first.license, 'CC BY-SA 4.0');
    expect(detail.photos.first.licenseUrl, Uri.parse('https://creativecommons.org/licenses/by-sa/4.0'));
    expect(detail.photos.first.sourceUrl, Uri.parse('https://commons.wikimedia.org/wiki/File:a.jpg'));
    expect(detail.photos.last.license, isNull);
    expect(detail.photos.last.licenseUrl, isNull);
    expect(detail.photos.last.sourceUrl, isNull);
  });

  test('TC-T138-2 · ảnh http, thiếu tác giả, sai kiểu: bỏ riêng ảnh đó', () async {
    final detail = await _fetch(
      _detailWithPhotos([
        _photo('a'),
        {..._photo('b'), 'url': 'http://img.example.test/b.jpg'},
        {..._photo('c'), 'author': '  '},
        {..._photo('d'), 'width': '1200'},
        _photo('e'),
      ]),
    );

    expect(detail.photos.map((p) => p.author), ['Tác giả a', 'Tác giả e']);
  });

  test('TC-T138-2 · kích thước không dương: bỏ ảnh; phần tử không phải đối tượng: bỏ', () async {
    final detail = await _fetch(
      _detailWithPhotos([
        {..._photo('a'), 'width': 0},
        {..._photo('b'), 'height': -1},
        'ảnh',
        null,
        _photo('e'),
      ]),
    );

    expect(detail.photos.map((p) => p.author), ['Tác giả e']);
  });

  test('TC-T138-3 · coverPhoto thiếu tác giả: null, nơi vẫn đọc được', () async {
    final detail = await _fetch(_detail(_place()..['coverPhoto'] = (_photo('bia')..remove('author'))));

    expect(detail.place.coverPhoto, isNull);
    expect(detail.place.name, 'Chùa Cầu');
    expect(detail.place.rating, 4.6);
  });

  test('TC-T138-3 · bảy ảnh hợp lệ: lấy năm ảnh đầu', () async {
    final detail = await _fetch(_detailWithPhotos([for (var i = 1; i <= 7; i++) _photo('$i')]));

    expect(detail.photos.map((p) => p.author), [for (var i = 1; i <= 5; i++) 'Tác giả $i']);
  });

  for (final bad in ['http://a.test', 'javascript:alert(1)', 'https://u@a.test', 'not a url', 'https://[']) {
    test('TC-T138-4 · liên kết "$bad": coi như null, trang vẫn đọc được', () async {
      final body = _detail(_place()..['providerUrl'] = bad, introduction: {'text': 'Bài.', 'sourceUrl': bad});

      final detail = await _fetch(body);

      expect(detail.place.providerUrl, isNull);
      expect(detail.introduction, 'Bài.');
      expect(detail.introductionSourceUrl, isNull);
    });
  }

  test('TC-T138-4 · licenseUrl http, license rỗng: ảnh giữ, hai field null; url hỏng: bỏ ảnh', () async {
    final detail = await _fetch(
      _detailWithPhotos([
        {..._photo('a'), 'licenseUrl': 'http://cc.test', 'license': '  '},
        {..._photo('b'), 'url': 'https://['},
      ]),
    );

    expect(detail.photos.single.author, 'Tác giả a');
    expect(detail.photos.single.license, isNull);
    expect(detail.photos.single.licenseUrl, isNull);
    expect(detail.photos.single.sourceUrl, isNotNull);
  });

  test('TC-T138-5 · phản hồi dạng TASK-119, không có field ảnh và liên kết: rỗng và null', () async {
    final detail = await _fetch(_detail(_place()..remove('providerUrl'), introduction: {'text': 'Bài.'}));

    expect(detail.photos, isEmpty);
    expect(detail.place.coverPhoto, isNull);
    expect(detail.place.providerUrl, isNull);
    expect(detail.introductionSourceUrl, isNull);

    final (repo, _) = _repo(
      (_) => _json(
        _nearbyPage([
          {'place': _place()..remove('providerUrl'), 'distanceMeters': 180},
        ]),
      ),
    );
    final near = ((await repo.fetchNearby('p1', PlaceKind.attraction)) as Ok<List<NearbyPlace>>).value.single;
    expect(near.place.coverPhoto, isNull);
    expect(near.place.providerUrl, isNull);
  });

  test('TC-T138-6 · nơi gần có coverPhoto', () async {
    final (repo, _) = _repo(
      (_) => _json(
        _nearbyPage([
          {'place': _place(id: 'a')..['coverPhoto'] = _photo('bia'), 'distanceMeters': 180},
          {'place': _place(id: 'b'), 'distanceMeters': 300},
        ]),
      ),
    );

    final items = ((await repo.fetchNearby('p1', PlaceKind.attraction)) as Ok<List<NearbyPlace>>).value;

    expect(items.first.place.coverPhoto!.url, Uri.parse('https://img.example.test/bia.jpg?sig=abc'));
    expect(items.last.place.coverPhoto, isNull);
  });
}
