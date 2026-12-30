// TASK-209 · TC-T209-1 đến 3: các cuộc La Cà theo chuyến qua assistant-api v0.6 §2.4, §3.9.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/chat/data/remote_trip_assistant_repository.dart';
import 'package:travel_connect/features/chat/data/trip_assistant_api.dart';
import 'package:travel_connect/features/chat/domain/trip_assistant.dart';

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

ResponseBody _page(List<Object?> rows, {int total = 25}) => _json({
  'success': true,
  'data': rows,
  'pagination': {'total': total, 'limit': 20, 'offset': 0},
  'error': null,
});

(RemoteTripAssistantRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteTripAssistantRepository(TripAssistantApi(client)), adapter);
}

Map<String, Object?> _row([Map<String, Object?> changes = const {}]) => {
  'tripId': 't1',
  'conversationId': null,
  'destinationNames': ['Đà Nẵng', 'Hội An'],
  'startDate': '2027-01-12',
  'endDate': '2027-01-14',
  'photo': {'url': 'https://img/dn.jpg', 'width': 640, 'height': 480, 'author': 'An'},
  'lastMessage': {'role': 'user', 'status': 'completed', 'text': 'Đổi quán ăn ngày 1'},
  'lastMessageAt': '2026-12-30T02:15:00Z',
  ...changes,
};

TripAssistantPage _ok(Result<TripAssistantPage> result) => (result as Ok<TripAssistantPage>).value;

void main() {
  test('TC-T209-1: gọi đúng đường dẫn từng trang, đọc đúng field', () async {
    final (repo, adapter) = _repo((_) => _page([_row()]));

    final page = _ok(await repo.listTrips());
    await repo.listTrips(offset: 20);

    expect(
      [for (final r in adapter.requests) '${r.method} ${r.path}'],
      ['GET /api/app/v1/assistant/trips', 'GET /api/app/v1/assistant/trips'],
    );
    expect([for (final r in adapter.requests) r.queryParameters], [
      {'limit': 20, 'offset': 0},
      {'limit': 20, 'offset': 20},
    ]);
    expect((page.total, page.received), (25, 1));
    final trip = page.items.single;
    expect(trip.tripId, 't1');
    expect(trip.destinationNames, ['Đà Nẵng', 'Hội An']);
    expect(trip.startDate, DateTime(2027, 1, 12));
    expect(trip.photoUrl, 'https://img/dn.jpg');
    expect((trip.last.isMine, trip.last.state, trip.last.text), (true, TripAssistantReply.answered, 'Đổi quán ăn ngày 1'));
    expect(trip.lastAt, DateTime.utc(2026, 12, 30, 2, 15));
  });

  test('TC-T209-1: tin của La Cà theo từng trạng thái', () async {
    final (repo, _) = _repo(
      (_) => _page([
        for (final status in ['pending', 'completed', 'unsupported', 'failed'])
          _row({'tripId': status, 'lastMessage': {'role': 'assistant', 'status': status, 'text': null}}),
      ]),
    );

    expect([for (final t in _ok(await repo.listTrips()).items) (t.tripId, t.last.isMine, t.last.state)], [
      ('pending', false, TripAssistantReply.pending),
      ('completed', false, TripAssistantReply.answered),
      ('unsupported', false, TripAssistantReply.answered),
      ('failed', false, TripAssistantReply.failed),
    ]);
  });

  test('TC-T209-2: thiếu ảnh, thiếu câu, ngày sai, trạng thái lạ thì dòng vẫn hiện; thiếu tin cuối thì bỏ riêng', () async {
    final (repo, _) = _repo(
      (_) => _page([
        _row({'tripId': 'khong-anh', 'photo': null}),
        _row({'tripId': 'anh-sai', 'photo': {'url': 5}}),
        _row({'tripId': 'khong-cau', 'lastMessage': {'role': 'assistant', 'status': 'completed', 'text': null}}),
        _row({'tripId': 'khong-tin', 'lastMessage': null}),
        _row({'tripId': 'ngay-sai', 'startDate': '12/01/2027'}),
        _row({'tripId': 'ngay-khong-co', 'startDate': '2027-02-30'}),
        _row({'tripId': 'khong-ngay', 'startDate': null}),
        _row({'tripId': 'la', 'lastMessage': {'role': 'assistant', 'status': 'paused', 'text': null}}),
        _row({'tripId': null}),
      ]),
    );

    final page = _ok(await repo.listTrips());

    final byId = {for (final t in page.items) t.tripId: t};
    expect(byId.keys, ['khong-anh', 'anh-sai', 'khong-cau', 'ngay-sai', 'ngay-khong-co', 'khong-ngay', 'la']);
    expect(page.received, 9);
    expect([byId['khong-anh']!.photoUrl, byId['anh-sai']!.photoUrl], [null, null]);
    expect(byId['khong-cau']!.last.text, isNull);
    for (final id in ['ngay-sai', 'ngay-khong-co', 'khong-ngay']) {
      expect(byId[id]!.startDate, isNull, reason: id);
    }
    expect((byId['la']!.last.state, byId['la']!.last.text), (TripAssistantReply.answered, null));
  });

  test('TC-T209-3: lỗi máy chủ, mất mạng, thiếu pagination', () async {
    final (server, _) = _repo(
      (_) => _json({
        'success': false,
        'error': {'code': 'COMMON_INTERNAL', 'messageVi': 'Lỗi', 'messageEn': 'Error'},
      }, status: 500),
    );
    final (offline, _) = _repo((o) => throw DioException.connectionError(requestOptions: o, reason: 'mất mạng'));
    final (shape, _) = _repo((_) => _json({'success': true, 'data': <Object?>[], 'error': null}));

    expect(((await server.listTrips()) as Err).failure, isA<ServerFailure>());
    expect(((await offline.listTrips()) as Err).failure, anyOf(isA<OfflineFailure>(), isA<NetworkFailure>()));
    expect(((await shape.listTrips()) as Err).failure, isA<ServerFailure>());
  });

  test('Chữ của tin không vào chuỗi gỡ lỗi (NFR-02)', () async {
    final (repo, _) = _repo((_) => _page([_row()]));
    final page = _ok(await repo.listTrips());
    expect('${page.items.single} ${page.items.single.last}', isNot(contains('Đổi quán')));
  });
}
