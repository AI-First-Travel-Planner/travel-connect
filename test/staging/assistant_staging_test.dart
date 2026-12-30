// TASK-121 · TC-T121-20: trợ lý La Cà trên `travel-backend` staging thật (assistant-api v0.2 §2.1, §2.2, §3.3).
// Bỏ qua khi không truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
// Ca có token cần `--dart-define=STAGING_ID_TOKEN=<token>` của một tài khoản thử; mỗi câu trừ một lượt của tài khoản đó.
// Chỉ kiểm hình dạng trả lời: staging có thể chạy AI thật hoặc `INTEGRATION_AI=mock` (§11 A8).
// TASK-122 · TC-T122-18: nhờ sửa lịch ở cuộc theo chuyến rồi áp đề xuất bằng `PUT` kèm `validUntil`. Cần thêm
//   --dart-define=STAGING_EDIT_TRIP_ID=<chuyến RIÊNG để ghi thử, lịch ở tương lai, có ngày 2>; cuối ca trả lịch về.
// TASK-208 · TC-T208-21, 22: đọc lịch sử cuộc theo chuyến (assistant-api v0.6 §2.5). Cần cùng hai biến trên.
// TASK-209 · TC-T209-20: danh sách cuộc La Cà theo chuyến (§2.4, §3.9).
// TASK-124 · TC-T124-20: nối TC-T122-18, trả lịch về bằng thân Hoàn tác `undoProposal`.
// TASK-210 · TC-T210-13: lên lịch qua chat ở cuộc hỏi chung, câu cuối đủ thông tin chuyến (§3.8).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/change_proposal.dart';
import 'package:travel_connect/features/assistant/data/assistant_api.dart';
import 'package:travel_connect/features/assistant/data/dto/assistant_dto.dart';
import 'package:travel_connect/features/assistant/data/remote_assistant_repository.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';
import 'package:travel_connect/features/chat/data/dto/trip_assistant_dto.dart';
import 'package:travel_connect/features/chat/data/remote_trip_assistant_repository.dart';
import 'package:travel_connect/features/chat/data/trip_assistant_api.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_api.dart';
import 'package:travel_connect/features/itinerary/data/remote_itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');
const _editTripId = String.fromEnvironment('STAGING_EDIT_TRIP_ID');

/// Lý do "không làm được" của contract §3.3.
const _unsupportedReasons = {
  'not_supported',
  'past_day',
  'pinned',
  'no_valid_schedule',
  'day_unclear',
  'meal_unclear',
  'destination_unclear',
  'no_alternative',
  'no_itinerary',
};

ApiClient _client(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return client;
}

AssistantApi _api(String? token) => AssistantApi(_client(token));

RemoteAssistantRepository _repo(String? token) => RemoteAssistantRepository(api: _api(token));

/// Hỏi 2 giây một lần tới khi hết `pending`, tối đa 75 giây như app.
Future<AssistantReply> _waitReply(RemoteAssistantRepository repo, String replyId) async {
  final deadline = DateTime.now().add(const Duration(seconds: 75));
  while (true) {
    await Future<void>.delayed(const Duration(seconds: 2));
    final reply = ((await repo.fetchReply(replyId)) as Ok<AssistantReply>).value;
    if (reply.status != AssistantReplyStatus.pending || DateTime.now().isAfter(deadline)) return reply;
  }
}

void main() {
  test('không token: gửi câu và hỏi trạng thái đều bị từ chối', () async {
    final repo = _repo(null);

    final send = await repo.send(text: 'Gợi ý nơi đi cuối tuần', idempotencyKey: generateUuidV7());
    expect((send as Err).failure, isA<UnauthenticatedFailure>());
    expect(((await repo.fetchReply(generateUuidV7())) as Err).failure, isA<UnauthenticatedFailure>());
    // TC-T208-21
    expect(((await repo.fetchHistory(generateUuidV7())) as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test(
    'có token: hỏi chung được trả lời có chữ; nhờ đặt vé thì unsupported có chữ',
    () async {
      final repo = _repo(_idToken);

      final first = ((await repo.send(text: 'Gợi ý nơi đi cuối tuần', idempotencyKey: generateUuidV7()))
              as Ok<AssistantSendReceipt>)
          .value;
      expect(first.conversationId, isNotEmpty);
      final answer = await _waitReply(repo, first.replyId);
      expect(answer.status, AssistantReplyStatus.completed);
      expect(answer.text, isNotEmpty);
      // Đọc DTO thô: mapper đã bỏ thẻ thiếu id, nên phải kiểm `place.id` máy chủ gửi trước khi lọc.
      final raw = ((await _api(_idToken).getMessage(first.replyId)) as Ok<AssistantMessageDto>).value;
      for (final suggestion in raw.placeSuggestions) {
        expect(suggestion.place?.id, isNotNull);
        expect(suggestion.place!.id, isNotEmpty);
      }

      final second = ((await repo.send(
                conversationId: first.conversationId,
                text: 'đặt vé máy bay đi Đà Nẵng',
                idempotencyKey: generateUuidV7(),
              ))
              as Ok<AssistantSendReceipt>)
          .value;
      final refused = await _waitReply(repo, second.replyId);
      expect(refused.status, AssistantReplyStatus.unsupported);
      expect(refused.text, isNotEmpty);
    },
    timeout: const Timeout(Duration(minutes: 3)),
    skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null,
  );

  test(
    'TC-T208-22: gửi một câu ở cuộc theo chuyến rồi đọc lịch sử → hai tin cuối là câu đó và câu trả lời',
    () async {
      final repo = _repo(_idToken);
      const question = 'Ngày 2 có gì vui?';

      final receipt = ((await repo.send(tripId: _editTripId, text: question, idempotencyKey: generateUuidV7()))
              as Ok<AssistantSendReceipt>)
          .value;
      final reply = await _waitReply(repo, receipt.replyId);
      final history = ((await repo.fetchHistory(_editTripId)) as Ok<AssistantHistory>).value;

      expect(history.conversationId, receipt.conversationId);
      expect(history.greeting, isNotEmpty);
      final [asked, answered] = history.messages.sublist(history.messages.length - 2);
      expect((asked.id, (asked as AssistantQuestion).text), (receipt.userMessageId, question));
      expect((answered.id, (answered as AssistantReply).status), (receipt.replyId, reply.status));
    },
    timeout: const Timeout(Duration(minutes: 2)),
    skip: _baseUrl.isEmpty || _idToken.isEmpty || _editTripId.isEmpty
        ? 'chưa truyền API_BASE_URL, STAGING_ID_TOKEN hoặc STAGING_EDIT_TRIP_ID'
        : null,
  );

  test('TC-T209-20: không token thì chưa đăng nhập', () async {
    final result = await RemoteTripAssistantRepository(TripAssistantApi(_client(null))).listTrips();
    expect((result as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test(
    'TC-T209-20: có token đọc được trang đầu, mỗi dòng có tripId, role, status',
    () async {
      final page = await TripAssistantApi(_client(_idToken)).trips(limit: 20, offset: 0);
      final value = (page as Ok<({List<TripAssistantDto> items, int received, int total})>).value;

      // Dòng sai hình dạng bị bỏ khi đọc, nên thiếu dòng nào là máy chủ lệch contract.
      expect(value.items, hasLength(value.received));
      expect(value.total, greaterThanOrEqualTo(value.received));
      for (final row in value.items) {
        expect(row.tripId, isNotEmpty);
        expect(row.lastMessage.role, isIn(const ['user', 'assistant']));
        expect(row.lastMessage.status, isIn(const ['pending', 'completed', 'unsupported', 'failed']));
      }
    },
    skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null,
  );

  test(
    'TC-T210-13: nhờ lên lịch, nói ngày, nói tiền → đủ thông tin chuyến',
    () async {
      final repo = _repo(_idToken);
      String? conversationId;
      AssistantReply? reply;
      for (final text in ['lên lịch Vũng Tàu 3 ngày 2 đêm', 'thứ Sáu tuần sau', '5 triệu']) {
        final sent = await repo.send(conversationId: conversationId, text: text, idempotencyKey: generateUuidV7());
        final receipt = (sent as Ok<AssistantSendReceipt>).value;
        conversationId = receipt.conversationId;
        reply = await _waitReply(repo, receipt.replyId);
        expect(reply.status, AssistantReplyStatus.completed, reason: text);
      }

      final plan = reply!.plannedTrip!;
      expect(plan.destinations.single.name, contains('Vũng Tàu'));
      expect(plan.endDate.difference(plan.startDate).inDays, 2);
      expect(plan.startDate.weekday, DateTime.friday);
      expect(plan.budgetVnd, 5000000);
    },
    timeout: const Timeout(Duration(minutes: 5)),
    skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null,
  );

  test(
    'TC-T122-18: nhờ "Ngày 2 bắt đầu muộn hơn" → đề xuất; áp bằng PUT kèm validUntil, version tăng 1; trả lịch về',
    () async {
      final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(_idToken));
      addTearDown(client.close);
      final itineraries = RemoteItineraryRepository(api: ItineraryApi(client));
      final start = (await itineraries.load(_editTripId) as Ok<Itinerary>).value;
      final original = ItinerarySaveDraft.from(start);
      addTearDown(() async {
        final latest = (await itineraries.load(_editTripId) as Ok<Itinerary>).value;
        if (original.isReflectedIn(latest)) return;
        expect(await itineraries.saveActivities(_editTripId, original.undoOnto(latest)), isA<Ok<Itinerary>>());
      });

      final repo = _repo(_idToken);
      final receipt = ((await repo.send(
        tripId: _editTripId,
        text: 'Ngày 2 bắt đầu muộn hơn',
        idempotencyKey: generateUuidV7(),
      )) as Ok<AssistantSendReceipt>).value;
      final reply = await _waitReply(repo, receipt.replyId);

      if (reply.status == AssistantReplyStatus.unsupported) {
        expect(_unsupportedReasons, contains(reply.unsupportedReason));
        return;
      }
      expect(reply.status, AssistantReplyStatus.completed);
      final proposal = reply.proposal!;
      expect(proposal.baseVersion, start.version);

      final applied = (await itineraries.saveActivities(_editTripId, ItinerarySaveDraft.fromProposal(proposal))
          as Ok<Itinerary>).value;
      expect(applied.version, start.version + 1);
      for (final change in proposal.changes.where((c) => c.kind == ProposalChangeKind.changeTime)) {
        expect(applied.find(change.activityId!)!.activity.startTime, change.after!.startTime);
      }

      // TC-T124-20: Hoàn tác bằng thân `undoProposal` (assistant-api §3.4 "Hoàn tác (App)").
      final undone = await itineraries.saveActivities(
        _editTripId,
        ItinerarySaveDraft.undoProposal(start, proposal, applied),
      );
      expect(undone, isA<Ok<Itinerary>>());
      final back = (undone as Ok<Itinerary>).value;
      expect(back.version, applied.version + 1);
      final day2 = start.days[1];
      final day2Back = back.days.firstWhere((d) => isSameDate(d.date, day2.date));
      expect(
        [for (final a in day2Back.activities) (a.id, a.startTime, a.endTime, a.isManuallyEdited)],
        [for (final a in day2.activities) (a.id, a.startTime, a.endTime, a.isManuallyEdited)],
      );
      expect(original.isReflectedIn(back), isTrue);
    },
    timeout: const Timeout(Duration(minutes: 2)),
    skip: _baseUrl.isEmpty || _idToken.isEmpty || _editTripId.isEmpty
        ? 'chưa truyền API_BASE_URL, STAGING_ID_TOKEN hoặc STAGING_EDIT_TRIP_ID'
        : null,
  );
}
