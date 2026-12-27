// TASK-121 · TC-T121-20: trợ lý La Cà trên `travel-backend` staging thật (assistant-api v0.2 §2.1, §2.2, §3.3).
// Bỏ qua khi không truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
// Ca có token cần `--dart-define=STAGING_ID_TOKEN=<token>` của một tài khoản thử; mỗi câu trừ một lượt của tài khoản đó.
// Chỉ kiểm hình dạng trả lời: staging có thể chạy AI thật hoặc `INTEGRATION_AI=mock` (§11 A8).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/assistant/data/assistant_api.dart';
import 'package:travel_connect/features/assistant/data/remote_assistant_repository.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

RemoteAssistantRepository _repo(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return RemoteAssistantRepository(api: AssistantApi(client));
}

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
      expect(answer.placeSuggestions.every((p) => p.placeId.isNotEmpty), isTrue);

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
}
