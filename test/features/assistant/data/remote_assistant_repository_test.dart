// TASK-121 · TC-T121-1 → TC-T121-5: `RemoteAssistantRepository` trên `ApiClient` với adapter giả
// (assistant-api v0.2 §2.1, §2.2, §3.1, §4).
// TASK-122 · TC-T122-1, TC-T122-2: đọc `proposal` (§3.4) thành `ChangeProposal`.
// TASK-208 · TC-T208-1 → TC-T208-3: đọc lịch sử cuộc theo chuyến (assistant-api v0.6 §2.5).
// TASK-210 · TC-T210-1, TC-T210-2: đọc `tripDraft` (§3.8) thành `PlannedTrip`.
// TASK-211 · TC-T211-1 → 3: đọc cả `tripDraft` chưa đủ thành `PartialTrip`.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/change_proposal.dart';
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
  Object? proposal,
  Object? tripDraft,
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
    'proposal': proposal,
    'tripDraft': tripDraft,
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

/// Một tin trong `messages` của lịch sử.
Map<String, dynamic> _item(
  String id,
  String role, {
  String status = 'completed',
  String? text = 'Chữ',
  Object? proposal,
}) => {
  ...(_message(status: status, text: text, proposal: proposal)['data'] as Map<String, dynamic>),
  'id': id,
  'role': role,
};

Map<String, dynamic> _history(
  List<Map<String, dynamic>> messages, {
  String? conversationId = _conversationId,
  bool hasMore = false,
}) => {
  'success': true,
  'data': {
    'conversationId': conversationId,
    'greeting': 'Chào bạn, mình là La Cà.',
    'messages': messages,
    'hasMore': hasMore,
  },
};

void main() {
  group('lịch sử theo chuyến (TASK-208)', () {
    test('TC-T208-1: GET đúng đường dẫn, limit=30, before chỉ khi có; đọc đủ field, giữ thứ tự và vai', () async {
      final (repo, adapter) = _repo(
        (_) => _json(
          _history([_item('m1', 'user', text: 'Đổi quán'), _item('m2', 'assistant', text: 'Được.')], hasMore: true),
        ),
      );

      final result = await repo.fetchHistory('t1');
      await repo.fetchHistory('t1', before: 'm1');

      expect(adapter.requests[0].method, 'GET');
      expect(adapter.requests[0].path, '/api/app/v1/assistant/trips/t1/messages');
      expect(adapter.requests[0].queryParameters, {'limit': 30});
      expect(adapter.requests[1].queryParameters, {'limit': 30, 'before': 'm1'});
      final history = (result as Ok<AssistantHistory>).value;
      expect((history.conversationId, history.greeting, history.hasMore), (
        _conversationId,
        'Chào bạn, mình là La Cà.',
        true,
      ));
      expect(history.oldestId, 'm1');
      final [question, reply] = history.messages;
      expect((question.id, (question as AssistantQuestion).text), ('m1', 'Đổi quán'));
      expect((reply.id, (reply as AssistantReply).text), ('m2', 'Được.'));
    });

    test('TC-T208-2: chưa nhắn câu nào thì lịch sử rỗng, còn lời chào', () async {
      final (repo, _) = _repo((_) => _json(_history(const [], conversationId: null)));

      final history = ((await repo.fetchHistory('t1')) as Ok<AssistantHistory>).value;

      expect((history.conversationId, history.oldestId, history.hasMore), (null, null, false));
      expect(history.messages, isEmpty);
      expect(history.greeting, 'Chào bạn, mình là La Cà.');
    });

    test('TC-T208-2b: bỏ tin role lạ nhưng giữ id làm before; status lạ là failed; đề xuất thiếu thì còn chữ', () async {
      final (repo, _) = _repo(
        (_) => _json(
          _history([
            _item('m0', 'system'),
            _item('m1', 'assistant', status: 'thinking'),
            _item('m2', 'assistant', text: 'Đổi giờ nhé?', proposal: {'baseVersion': 5}),
          ]),
        ),
      );

      final history = ((await repo.fetchHistory('t1')) as Ok<AssistantHistory>).value;

      expect(history.oldestId, 'm0');
      expect(history.messages.map((m) => m.id), ['m1', 'm2']);
      expect((history.messages[0] as AssistantReply).status, AssistantReplyStatus.failed);
      final kept = history.messages[1] as AssistantReply;
      expect((kept.text, kept.proposal), ('Đổi giờ nhé?', null));
    });

    test('TC-T208-3: 404 giữ mã và câu máy chủ; 500, thiếu messages là lỗi máy chủ; mất mạng', () async {
      final (missing, _) = _repo(
        (_) => _json({
          'success': false,
          'error': {'code': 'TRIP_NOT_FOUND', 'messageVi': 'Không tìm thấy chuyến đi.'},
        }, status: 404),
      );
      final failure = ((await missing.fetchHistory('t1')) as Err).failure as ApiFailure;
      expect((failure.code, failure.messageVi), ('TRIP_NOT_FOUND', 'Không tìm thấy chuyến đi.'));

      final (broken, _) = _repo((_) => _json({'success': false}, status: 500));
      expect(((await broken.fetchHistory('t1')) as Err).failure, isA<ServerFailure>());

      final (shape, _) = _repo((_) => _json({'success': true, 'data': {'greeting': 'x', 'hasMore': false}}));
      expect(((await shape.fetchHistory('t1')) as Err).failure, isA<ServerFailure>());

      final (offline, _) = _repo(
        (o) => throw DioException.connectionError(requestOptions: o, reason: 'mất mạng'),
      );
      expect(((await offline.fetchHistory('t1')) as Err).failure, isA<OfflineFailure>());
    });

    test('A10: câu trả lời đang chờ thiếu role vẫn đọc được', () async {
      final body = _message();
      (body['data'] as Map<String, dynamic>).remove('role');
      final (repo, _) = _repo((_) => _json(body));

      expect(await repo.fetchReply('m1'), isA<Ok<AssistantReply>>());
    });
  });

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

  group('BUG-062 · ảnh của thẻ nơi đi', () {
    const photo = {
      'url': 'https://cdn.example.com/hxh.jpg?sig=bi-mat',
      'width': 320,
      'height': 320,
      'author': 'Nguyễn A',
      'license': 'CC BY-SA 4.0',
    };

    Future<List<AssistantPlaceSuggestion>> read(List<Object?> photos) async {
      final (repo, _) = _repo(
        (_) => _json(
          _message(
            places: [
              for (final (i, p) in photos.indexed)
                {
                  'place': {'id': 'p$i', 'name': 'Nơi $i', 'type': 'attraction', 'coverPhoto': p},
                  'reason': '',
                },
            ],
          ),
        ),
      );
      return ((await repo.fetchReply('m1')) as Ok<AssistantReply>).value.placeSuggestions;
    }

    test('đọc địa chỉ ảnh từ place.coverPhoto', () async {
      final places = await read([photo]);

      expect(places.single.photoUrl, Uri.parse('https://cdn.example.com/hxh.jpg?sig=bi-mat'));
    });

    test('ảnh không dùng được thì thẻ vẫn còn, không có ảnh', () async {
      final places = await read([
        null,
        'https://cdn.example.com/hxh.jpg',
        {...photo, 'url': 'http://cdn.example.com/hxh.jpg'},
        {...photo, 'url': 'https://'},
        {...photo, 'author': ' '},
        {...photo, 'width': 0},
        {...photo, 'height': null},
        photo,
      ]);

      expect([for (final p in places) p.photoUrl != null], [...List.filled(7, false), true]);
    });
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

  group('proposal (TASK-122)', () {
    test('TC-T122-1: đọc đề xuất đổi giờ ngày 2, giữ nguyên days và lodgingOptions để gửi lại', () async {
      final (repo, _) = _repo((_) => _json(_message(text: 'Dời ngày 2 muộn hơn 1 giờ nhé?', proposal: _proposal())));

      final reply = ((await repo.fetchReply('m1')) as Ok<AssistantReply>).value;

      final p = reply.proposal!;
      expect(p.baseVersion, 7);
      expect(p.expiresAt, DateTime.utc(2026, 12, 28, 1));
      expect(p.isExpired, isFalse);
      final change = p.changes.single;
      expect(change.kind, ProposalChangeKind.changeTime);
      expect(change.activityId, 'a2');
      expect((change.before!.startTime, change.after!.startTime), (480, 540));
      expect((change.before!.date, change.after!.placeName), (DateTime(2026, 12, 29), 'Hồ Xuân Hương'));
      expect(change.openingHoursUnknown, isFalse);
      expect(p.days.map((d) => d.date), [DateTime(2026, 12, 28), DateTime(2026, 12, 29)]);
      final first = p.days.first.activities.single;
      expect((first.id, first.placeId, first.startTime, first.endTime, first.isPinned), ('a1', 'p1', 480, 540, true));
      final meal = p.days.first.meals!.single;
      expect(meal.meal, ProposalMealKind.lunch);
      expect(meal.selectedPlaceIds, ['q1']);
      expect(meal.alternativePlaceIds, isEmpty);
      expect(p.days.last.meals, isNull);
      expect(p.days.last.activities.single.isPinned, isNull);
      final lodging = p.lodgingOptions.single;
      expect(lodging.destinationId, 'd1');
      expect(lodging.placeIds, ['h1', 'h2']);
      expect((p.cost.beforeVnd, p.cost.afterVnd, p.cost.differenceVnd), (1000000, null, null));
    });

    test('TC-T122-2: kind lạ thì bỏ cả đề xuất, câu trả lời vẫn còn chữ', () async {
      final (repo, _) = _repo((_) => _json(_message(text: 'Dời ngày 2 nhé?', proposal: _proposal(kind: 'teleport'))));

      final reply = ((await repo.fetchReply('m1')) as Ok<AssistantReply>).value;

      expect(reply.proposal, isNull);
      expect(reply.text, 'Dời ngày 2 nhé?');
    });

    test('days vắng, giờ sai dạng hoặc kiểu sai thì bỏ đề xuất, không làm hỏng câu trả lời', () async {
      for (final broken in [
        _proposal()..remove('days'),
        _proposal()..['baseVersion'] = 'bảy',
        _proposal(startTime: '8 giờ'),
      ]) {
        final (repo, _) = _repo((_) => _json(_message(text: 'Có chữ', proposal: broken)));

        final reply = ((await repo.fetchReply('m1')) as Ok<AssistantReply>).value;

        expect(reply.proposal, isNull);
        expect(reply.text, 'Có chữ');
      }
    });

    test('proposal không phải object (chuỗi, mảng) thì chỉ bỏ đề xuất, câu trả lời vẫn đọc được', () async {
      for (final broken in <Object>['đề xuất', <Object>[]]) {
        final (repo, _) = _repo((_) => _json(_message(text: 'Có chữ', proposal: broken)));

        final reply = ((await repo.fetchReply('m1')) as Ok<AssistantReply>).value;

        expect(reply.proposal, isNull);
        expect(reply.text, 'Có chữ');
      }
    });
  });

  group('thông tin chuyến (TASK-210)', () {
    Future<AssistantReply> read(Object? tripDraft) async {
      final (repo, _) = _repo((_) => _json(_message(text: 'Mình gom đủ rồi.', tripDraft: tripDraft)));
      return ((await repo.fetchReply('m1')) as Ok<AssistantReply>).value;
    }

    test('TC-T210-1: đủ field thì đọc đúng từng giá trị', () async {
      final plan = (await read(_tripDraft())).plannedTrip!;

      expect(plan.destinations, [(id: 'd-dn', name: 'Đà Nẵng'), (id: 'd-ha', name: 'Hội An')]);
      expect((plan.startDate, plan.endDate), (DateTime(2027, 1, 8), DateTime(2027, 1, 10)));
      expect(plan.budgetVnd, 5000000);
      expect((plan.departureTime, plan.returnTime), (7 * 60 + 30, 18 * 60));
      expect(plan.travelerCount, 2);
      expect(plan.interests, ['food', 'beach']);
      expect((plan.preferredTransport, plan.intercityTransport), ('motorbike', 'train'));
    });

    test('TC-T210-1: mục tuỳ chọn chưa nói thì để trống', () async {
      final plan = (await read(
        _tripDraft({
          'departureTime': null,
          'returnTime': null,
          'travelerCount': null,
          'interests': <String>[],
          'preferredTransport': null,
          'intercityTransport': null,
        }),
      )).plannedTrip!;

      expect((plan.departureTime, plan.returnTime, plan.travelerCount), (null, null, null));
      expect(plan.interests, isEmpty);
      expect((plan.preferredTransport, plan.intercityTransport), (null, null));
    });

    for (final (name, draft) in <(String, Object?)>[
      ('null', null),
      ('chưa đủ', _tripDraft({'isReady': false, 'budgetVnd': null, 'missing': ['budgetVnd']})),
      ('không có nơi đến', _tripDraft({'destinations': <Object>[]})),
      ('nơi đến thiếu id', _tripDraft({'destinations': [{'name': 'Đà Nẵng'}]})),
      ('thiếu ngày về', _tripDraft({'endDate': null})),
      ('ngày không có thật', _tripDraft({'startDate': '2027-02-30', 'endDate': '2027-03-04'})),
      ('tháng 13', _tripDraft({'startDate': '2027-13-08', 'endDate': '2027-13-10'})),
      ('tháng 0', _tripDraft({'startDate': '2027-00-10', 'endDate': '2027-00-12'})),
      ('ngày về trước ngày đi', _tripDraft({'endDate': '2027-01-07'})),
      ('ngân sách 0', _tripDraft({'budgetVnd': 0})),
      ('ngân sách là chuỗi', _tripDraft({'budgetVnd': '5000000'})),
      ('giờ sai dạng', _tripDraft({'departureTime': '25:00'})),
      ('là mảng', <Object>[]),
    ]) {
      test('TC-T210-2: $name thì không có thông tin chuyến, chữ vẫn còn', () async {
        final reply = await read(draft);

        expect(reply.plannedTrip, isNull);
        // Có `tripDraft` mà chưa dùng được nghĩa là La Cà đang gom lại; `null` là nói chuyện khác.
        expect(reply.isPlanningTrip, draft != null);
        expect(reply.text, 'Mình gom đủ rồi.');
      });
    }

    test('TC-T211-1: chưa đủ thì vẫn đọc phần đã có', () async {
      final reply = await read({
        'destinations': [
          {'id': 'd-dl', 'name': 'Đà Lạt'},
        ],
        'startDate': null,
        'endDate': null,
        'dayCount': 3,
        'budgetVnd': null,
        'departureTime': null,
        'returnTime': null,
        'travelerCount': 2,
        'interests': ['cafe', 'food'],
        'preferredTransport': null,
        'intercityTransport': null,
        'missing': ['startDate', 'endDate', 'budgetVnd'],
        'isReady': false,
      });
      final trip = reply.partialTrip!;

      expect(reply.plannedTrip, isNull);
      expect(trip.destinations, [(id: 'd-dl', name: 'Đà Lạt')]);
      expect(trip.travelerCount, 2);
      expect(trip.interests, ['cafe', 'food']);
      expect((trip.startDate, trip.endDate, trip.budgetVnd), (null, null, null));
    });

    test('TC-T211-1: bản đủ thông tin cũng có phần đã gom', () async {
      final trip = (await read(_tripDraft())).partialTrip!;

      expect(trip.destinations, [(id: 'd-dn', name: 'Đà Nẵng'), (id: 'd-ha', name: 'Hội An')]);
      expect((trip.startDate, trip.endDate, trip.budgetVnd), (DateTime(2027, 1, 8), DateTime(2027, 1, 10), 5000000));
      expect((trip.departureTime, trip.returnTime, trip.travelerCount), (7 * 60 + 30, 18 * 60, 2));
      expect((trip.preferredTransport, trip.intercityTransport), ('motorbike', 'train'));
    });

    for (final (name, draft) in <(String, Object?)>[
      ('null', null),
      ('là mảng', <Object>[]),
      ('nơi đến thiếu id', _tripDraft({'isReady': false, 'destinations': [{'name': 'Đà Nẵng'}]})),
      ('ngân sách là chuỗi', _tripDraft({'isReady': false, 'budgetVnd': '5000000'})),
      ('ngày không có thật', _tripDraft({'isReady': false, 'startDate': '2027-02-30'})),
    ]) {
      test('TC-T211-2: $name thì không có phần đã gom, chữ vẫn còn', () async {
        final reply = await read(draft);

        expect(reply.partialTrip, isNull);
        expect(reply.text, 'Mình gom đủ rồi.');
      });
    }

    test('TC-T211-3: giá trị không dùng được thì chỉ trống riêng phần đó', () async {
      for (final (change, people, budget) in <(Map<String, dynamic>, int?, int?)>[
        ({'endDate': null}, 2, 5000000),
        ({'startDate': '2027-01-10', 'endDate': '2027-01-08'}, 2, 5000000),
        ({'startDate': null, 'endDate': null, 'budgetVnd': 0, 'travelerCount': 25}, null, null),
      ]) {
        final trip = (await read(_tripDraft({'isReady': false, ...change}))).partialTrip!;

        expect(trip.destinations.first.name, 'Đà Nẵng');
        expect((trip.startDate, trip.endDate), (null, null), reason: '$change');
        expect((trip.travelerCount, trip.budgetVnd), (people, budget), reason: '$change');
      }
    });
  });
}

/// Đề xuất mẫu (§3.4): ngày 2 (29/12) Hồ Xuân Hương 08:00 → 09:00; ngày 1 có hoạt động cố định và quán trưa.
Map<String, dynamic> _proposal({String kind = 'change_time', String startTime = '08:00'}) => {
  'baseVersion': 7,
  'expiresAt': '2026-12-28T01:00:00Z',
  'isExpired': false,
  'changes': [
    {
      'kind': kind,
      'activityId': 'a2',
      'before': {
        'date': '2026-12-29',
        'startTime': '08:00',
        'endTime': '10:00',
        'placeId': 'p2',
        'placeName': 'Hồ Xuân Hương',
      },
      'after': {
        'date': '2026-12-29',
        'startTime': '09:00',
        'endTime': '11:00',
        'placeId': 'p2',
        'placeName': 'Hồ Xuân Hương',
      },
      'openingHoursUnknown': false,
    },
  ],
  'days': [
    {
      'date': '2026-12-28',
      'activities': [
        {'id': 'a1', 'placeId': 'p1', 'startTime': startTime, 'endTime': '09:00', 'isPinned': true},
      ],
      'meals': [
        {
          'meal': 'lunch',
          'selectedPlaceIds': ['q1'],
          'alternativePlaceIds': <String>[],
        },
      ],
    },
    {
      'date': '2026-12-29',
      'activities': [
        {'id': 'a2', 'placeId': 'p2', 'startTime': '09:00', 'endTime': '11:00'},
      ],
    },
  ],
  'lodgingOptions': [
    {
      'destinationId': 'd1',
      'placeIds': ['h1', 'h2'],
    },
  ],
  'cost': {'beforeVnd': 1000000, 'afterVnd': null, 'differenceVnd': null},
};

/// `TripDraft` §3.8 đủ thông tin; [change] ghi đè từng field.
Map<String, dynamic> _tripDraft([Map<String, dynamic> change = const {}]) => {
  'destinations': [
    {'id': 'd-dn', 'name': 'Đà Nẵng'},
    {'id': 'd-ha', 'name': 'Hội An'},
  ],
  'startDate': '2027-01-08',
  'endDate': '2027-01-10',
  'dayCount': 3,
  'budgetVnd': 5000000,
  'departureTime': '07:30',
  'returnTime': '18:00',
  'travelerCount': 2,
  'interests': ['food', 'beach'],
  'preferredTransport': 'motorbike',
  'intercityTransport': 'train',
  'missing': <String>[],
  'isReady': true,
  ...change,
};
