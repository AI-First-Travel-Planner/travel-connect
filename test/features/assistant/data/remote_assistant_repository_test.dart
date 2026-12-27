// TASK-121 · TC-T121-1 → TC-T121-5: `RemoteAssistantRepository` trên `ApiClient` với adapter giả
// (assistant-api v0.2 §2.1, §2.2, §3.1, §4).

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/assistant/data/assistant_api.dart';
import 'package:travel_connect/features/assistant/data/remote_assistant_repository.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';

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

const _conversationId = '01900000-0000-7000-8000-0000000a0001';
const _replyId = '01900000-0000-7000-8000-0000000a0002';
const _key = '01900000-0000-7000-8000-0000000d0001';

Map<String, dynamic> _accepted() => {
  'success': true,
  'data': {
    'conversationId': _conversationId,
    'userMessageId': '01900000-0000-7000-8000-0000000a0003',
    'reply': {'id': _replyId, 'status': 'pending'},
    'quota': {'dailyLimit': 30, 'used': 4, 'remaining': 26, 'resetsAt': '2026-12-21T17:00:00Z'},
  },
};

Map<String, dynamic> _message({
  String status = 'completed',
  String? text = 'Cuối năm hợp đi ba nơi này.',
  List<Map<String, dynamic>> places = const [],
  String? unsupportedReason,
}) => {
  'success': true,
  'data': {
    'id': _replyId,
    'conversationId': _conversationId,
    'role': 'assistant',
    'status': status,
    'unsupportedReason': unsupportedReason,
    'text': text,
    'placeSuggestions': places,
    'proposal': null,
    'createdAt': '2026-12-27T07:00:00Z',
    'completedAt': '2026-12-27T07:00:04Z',
    'extra': 'bỏ qua',
  },
};

Map<String, dynamic> _suggestion({String? id = 'p1', String? name = 'Hồ Xuân Hương', String type = 'attraction'}) => {
  'place': {'id': ?id, 'name': ?name, 'type': type, 'destinationId': 'd1'},
  'destinationName': 'Đà Lạt',
  'reason': 'Đi dạo buổi sáng',
};

(RemoteAssistantRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
  addTearDown(client.close);
  return (RemoteAssistantRepository(api: AssistantApi(client)), adapter);
}

void main() {
  test('TC-T121-1: câu đầu hỏi chung gửi đúng một POST, chỉ có text đã bỏ khoảng trắng, kèm Idempotency-Key', () async {
    final (repo, adapter) = _repo((_) => _json(_accepted(), status: 202));

    final result = await repo.send(text: '  Gợi ý nơi đi cuối tuần ', idempotencyKey: _key);

    expect(adapter.requests, hasLength(1));
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/api/app/v1/assistant/messages');
    expect(request.data, {'text': 'Gợi ý nơi đi cuối tuần'});
    expect(request.headers['Idempotency-Key'], _key);
    final receipt = (result as Ok<AssistantSendReceipt>).value;
    expect(receipt.conversationId, _conversationId);
    expect(receipt.replyId, _replyId);
  });

  test('TC-T121-2: câu đầu theo chuyến gửi tripId; câu sau gửi conversationId, không gửi tripId', () async {
    final (repo, adapter) = _repo((_) => _json(_accepted(), status: 202));

    await repo.send(tripId: 't1', text: 'Ngày 2 bắt đầu muộn hơn', idempotencyKey: _key);
    await repo.send(conversationId: 'c1', text: 'Thêm nữa', idempotencyKey: '${_key}2');

    expect(adapter.requests[0].data, {'tripId': 't1', 'text': 'Ngày 2 bắt đầu muộn hơn'});
    expect(adapter.requests[1].data, {'conversationId': 'c1', 'text': 'Thêm nữa'});
  });

  test('TC-T121-3: fetchReply đọc completed, bỏ thẻ thiếu place.name, giữ thứ tự và lý do', () async {
    final (repo, adapter) = _repo(
      (_) => _json(_message(places: [_suggestion(), _suggestion(id: 'p2', name: null)])),
    );

    final result = await repo.fetchReply('m1');

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/api/app/v1/assistant/messages/m1');
    final reply = (result as Ok<AssistantReply>).value;
    expect(reply.status, AssistantReplyStatus.completed);
    expect(reply.text, 'Cuối năm hợp đi ba nơi này.');
    expect(reply.placeSuggestions, hasLength(1));
    final place = reply.placeSuggestions.single;
    expect(
      (place.placeId, place.name, place.reason, place.type),
      ('p1', 'Hồ Xuân Hương', 'Đi dạo buổi sáng', SuggestedPlaceType.attraction),
    );
  });

  test('TC-T121-4: status lạ coi như failed', () async {
    final (repo, _) = _repo((_) => _json(_message(status: 'thinking', text: null)));

    final reply = ((await repo.fetchReply('m1')) as Ok<AssistantReply>).value;

    expect(reply.status, AssistantReplyStatus.failed);
  });

  test('TC-T121-4b: loại nơi lạ thành khung chung; thẻ thiếu place.id bị bỏ', () async {
    final (repo, _) = _repo(
      (_) => _json(_message(places: [_suggestion(type: 'beach'), _suggestion(id: null)])),
    );

    final reply = ((await repo.fetchReply('m1')) as Ok<AssistantReply>).value;

    expect(reply.placeSuggestions.single.type, SuggestedPlaceType.unknown);
  });

  test('TC-T121-5: 429 ASSISTANT_QUOTA_EXCEEDED về ApiFailure với câu của máy chủ', () async {
    final (repo, _) = _repo(
      (_) => _json({
        'success': false,
        'error': {
          'code': 'ASSISTANT_QUOTA_EXCEEDED',
          'messageVi': 'Hết lượt hôm nay. Ngày mai bạn hỏi tiếp nhé.',
          'messageEn': "You've used all of today's questions.",
          'details': {'correlationId': 'c-1', 'resetsAt': '2026-12-27T17:00:00Z'},
        },
      }, status: 429),
    );

    final result = await repo.send(text: 'Gợi ý nơi đi', idempotencyKey: _key);

    final failure = (result as Err).failure;
    expect(failure, isA<ApiFailure>().having((f) => f.code, 'code', 'ASSISTANT_QUOTA_EXCEEDED'));
    expect(failure.displayMessage, 'Hết lượt hôm nay. Ngày mai bạn hỏi tiếp nhé.');
  });
}
