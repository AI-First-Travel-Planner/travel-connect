// Journal 2026-12-31-noi-issue-114-115.md, AC #115: số phút từng chặng (route-api v0.3 §3.2).
// TASK-083 · TC-01 → TC-05: client và repository của `GET /routing/destination-order` (route-api v0.2 §2.2),
// cùng các hàm thuần đổi nháp thành khoá yêu cầu. Repository thật trên `ApiClient` với adapter giả, không mạng.

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/trip_create/data/destination_order_api.dart';
import 'package:travel_connect/features/trip_create/data/remote_destination_order_repository.dart';
import 'package:travel_connect/features/trip_create/domain/destination_order.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart' show travelTimeText;

const _hn = '01900000-0000-7000-8000-000000000001';
const _dn = '01900000-0000-7000-8000-000000000002';
const _hcm = '01900000-0000-7000-8000-000000000005';
const _sent = [_hn, _hcm, _dn];

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final FutureOr<ResponseBody> Function(RequestOptions options) handler;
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

/// Mẫu `200` của contract §2.2, đổi field theo [changes].
Map<String, Object?> _data([Map<String, Object?> changes = const {}]) => {
  'status': 'suggested',
  'intercityTransport': 'plane',
  'inputOrder': _sent,
  'suggestedOrder': [_hn, _dn, _hcm],
  'inputTotalTravelMinutes': 300,
  'suggestedTotalTravelMinutes': 215,
  'source': {'name': 'Bảng chặng liên tỉnh', 'isEstimate': true, 'updatedAt': '2026-12-09T00:00:00Z'},
  ...changes,
};

Future<(Result<DestinationOrder>, _Adapter)> _fetch(
  FutureOr<ResponseBody> Function(RequestOptions) handler, {
  String transport = 'plane',
}) async {
  final adapter = _Adapter(handler);
  final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
  addTearDown(client.close);
  final result = await RemoteDestinationOrderRepository(api: DestinationOrderApi(client)).fetch(_sent, transport);
  return (result, adapter);
}

Future<Failure> _failure(FutureOr<ResponseBody> Function(RequestOptions) handler) async =>
    ((await _fetch(handler)).$1 as Err<DestinationOrder>).failure;

ResponseBody Function(RequestOptions) _ok(Object? data) =>
    (_) => _json({'success': true, 'data': data});

ResponseBody Function(RequestOptions) _error(String code, int status) =>
    (_) => _json({
      'success': false,
      'error': {'code': code, 'messageVi': 'Lỗi.', 'details': {'correlationId': 'c-1'}},
    }, status: status);

void main() {
  test('TC-01 · GET đúng đường dẫn, query theo thứ tự nhập; ra thứ tự đề xuất và hai tổng', () async {
    final (result, adapter) = await _fetch(_ok(_data()));

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/api/app/v1/routing/destination-order');
    expect(request.queryParameters, {'destinationIds': '$_hn,$_hcm,$_dn', 'intercityTransport': 'plane'});
    expect(request.headers.containsKey('Idempotency-Key'), isFalse);
    final order = (result as Ok<DestinationOrder>).value as SuggestedDestinationOrder;
    expect(order.suggestedOrder, [_hn, _dn, _hcm]);
    expect(order.inputMinutes, 300);
    expect(order.suggestedMinutes, 215);
  });

  test('TC-02 · insufficient_data với train: dạng chưa đủ dữ liệu, không có số', () async {
    final (result, adapter) = await _fetch(
      _ok(_data({
        'status': 'insufficient_data',
        'intercityTransport': 'train',
        'suggestedOrder': null,
        'inputTotalTravelMinutes': null,
        'suggestedTotalTravelMinutes': null,
      })),
      transport: 'train',
    );

    expect(adapter.requests.single.queryParameters['intercityTransport'], 'train');
    expect((result as Ok<DestinationOrder>).value, isA<InsufficientDestinationOrder>());
  });

  group('số phút từng chặng (v0.3)', () {
    Map<String, Object?> leg(String from, String to, int? minutes) =>
        {'fromDestinationId': from, 'toDestinationId': to, 'travelMinutes': minutes};
    final inputLegs = [leg(_hn, _hcm, 175), leg(_hcm, _dn, 125)];
    final bestLegs = [leg(_hn, _dn, 90), leg(_dn, _hcm, 125)];

    Future<DestinationOrder> read(Map<String, Object?> changes) async =>
        ((await _fetch(_ok(_data(changes)))).$1 as Ok<DestinationOrder>).value;

    test('đủ dữ liệu: đọc cả hai thứ tự, đúng chiều đi', () async {
      final order = await read({'inputLegs': inputLegs, 'suggestedLegs': bestLegs}) as SuggestedDestinationOrder;
      expect(order.inputLegMinutes, [175, 125]);
      expect(order.suggestedLegMinutes, [90, 125]);
    });

    test('insufficient_data: chặng thiếu là null, chặng khác giữ số', () async {
      final order = await read({
        'status': 'insufficient_data',
        'suggestedOrder': null,
        'inputTotalTravelMinutes': null,
        'suggestedTotalTravelMinutes': null,
        'inputLegs': [leg(_hn, _hcm, 175), leg(_hcm, _dn, null)],
        'suggestedLegs': null,
      }) as InsufficientDestinationOrder;
      expect(order.inputLegMinutes, [175, null]);
    });

    for (final (name, legs) in <(String, Object?)>[
      ('vắng (backend bản cũ)', null),
      ('thiếu một chặng', [leg(_hn, _hcm, 175)]),
      ('thừa một chặng', [...inputLegs, leg(_dn, _hn, 80)]),
      ('sai cặp nơi', [leg(_hn, _dn, 90), leg(_dn, _hcm, 125)]),
      ('ngược chiều', [leg(_hcm, _hn, 175), leg(_dn, _hcm, 125)]),
    ]) {
      test('inputLegs $name: không có số từng chặng, tổng và đề xuất vẫn dùng được', () async {
        final order = await read({'inputLegs': legs, 'suggestedLegs': bestLegs}) as SuggestedDestinationOrder;
        expect(order.inputLegMinutes, isNull);
        expect(order.suggestedLegMinutes, [90, 125]);
        expect((order.inputMinutes, order.suggestedMinutes), (300, 215));
      });
    }
  });

  for (final (name, data) in <(String, Object?)>[
    ('status lạ', _data({'status': 'partial'})),
    ('thiếu tổng đang có', _data({'inputTotalTravelMinutes': null})),
    ('thiếu tổng đề xuất', _data({'suggestedTotalTravelMinutes': null})),
    ('thiếu suggestedOrder', _data({'suggestedOrder': null})),
    ('suggestedOrder thiếu id', _data({'suggestedOrder': [_hn, _dn]})),
    ('suggestedOrder trùng id', _data({'suggestedOrder': [_hn, _dn, _dn]})),
    ('suggestedOrder có id lạ', _data({'suggestedOrder': [_hn, _dn, 'khac']})),
    ('data không phải object', 'xin chào'),
  ]) {
    test('TC-03 · $name → ServerFailure', () async {
      expect(await _failure(_ok(data)), isA<ServerFailure>());
    });
  }

  for (final code in ['ROUTING_ORDER_NOT_APPLICABLE', 'ROUTING_QUERY_INVALID']) {
    test('TC-04 · 422 $code → ApiFailure giữ mã', () async {
      expect(await _failure(_error(code, 422)), isA<ApiFailure>().having((f) => f.code, 'code', code));
    });
  }

  test('TC-04 · 401 → chưa đăng nhập; 403 → ApiFailure; 500 → ServerFailure; mất mạng → OfflineFailure', () async {
    expect(await _failure(_error('AUTH_TOKEN_EXPIRED', 401)), isA<UnauthenticatedFailure>());
    expect(
      await _failure(_error('ACCOUNT_NOT_REGISTERED', 403)),
      isA<ApiFailure>().having((f) => f.code, 'code', 'ACCOUNT_NOT_REGISTERED'),
    );
    expect(await _failure(_error('INTERNAL_ERROR', 500)), isA<ServerFailure>());
    expect(
      await _failure((o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError)),
      isA<OfflineFailure>(),
    );
  });

  test('TC-05 · tổng thời gian làm tròn bội 15 phút; null là "chưa xác định"', () {
    expect(travelTimeText(215), '3 giờ 30 phút');
    expect(travelTimeText(300), '5 giờ');
    expect(travelTimeText(5), '15 phút');
    expect(travelTimeText(0), '0 phút');
    expect(travelTimeText(null), 'chưa xác định');
  });

  group('khoá yêu cầu', () {
    const catalog = [
      Destination(id: 'id-dn', name: 'Đà Nẵng', province: ''),
      Destination(id: 'id-hcm', name: 'TP.HCM', province: ''),
    ];
    Destination named(String name) => Destination(name: name, province: '');

    test('phương tiện: chưa chọn là private_car, đã chọn theo bảng', () {
      expect(orderTransport(const {}), 'private_car');
      expect([for (var i = 0; i < 4; i++) orderTransport({i})], ['plane', 'train', 'coach', 'private_car']);
    });

    test('nơi thiếu id tra theo tên bỏ dấu; không khớp, trùng id, ngoài 2 đến 5 nơi thì không có khoá', () {
      expect(
        destinationOrderKey([named('da nang'), catalog[1]], 'plane', catalog),
        DestinationOrderKey(['id-dn', 'id-hcm'], 'plane'),
      );
      expect(destinationOrderKey([named('Hồ Chí Minh'), catalog[0]], 'plane', catalog), isNull);
      expect(destinationOrderKey([named('Đà Nẵng'), catalog[0]], 'plane', catalog), isNull);
      expect(destinationOrderKey([catalog[0]], 'plane', catalog), isNull);
      expect(
        destinationOrderKey([for (var i = 0; i < 6; i++) Destination(id: '$i', name: '$i', province: '')], 'plane', const []),
        isNull,
      );
    });

    test('khoá bằng nhau khi cùng id theo thứ tự và cùng phương tiện', () {
      final a = DestinationOrderKey(['x', 'y'], 'plane');
      expect(a, DestinationOrderKey(['x', 'y'], 'plane'));
      expect(a.hashCode, DestinationOrderKey(['x', 'y'], 'plane').hashCode);
      expect(a, isNot(DestinationOrderKey(['y', 'x'], 'plane')));
      expect(a, isNot(DestinationOrderKey(['x', 'y'], 'train')));
    });
  });
}
