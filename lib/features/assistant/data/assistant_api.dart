import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/assistant_dto.dart';

/// Đường dẫn trợ lý, khớp `assistant-api.md` v0.6 §2.1, §2.2, §2.5. App không gọi `/quota` (Sang chốt 27/12).
abstract final class AssistantApiPaths {
  static const messages = '/api/app/v1/assistant/messages';
  static String message(String messageId) => '$messages/$messageId';
  static String tripMessages(String tripId) => '/api/app/v1/assistant/trips/$tripId/messages';
}

/// Client HTTP typed cho La Cà. Chỉ tầng `data` gọi lớp này (rule 03).
class AssistantApi {
  const AssistantApi(this._client);

  final ApiClient _client;

  /// §2.1. Vắng [conversationId] là mở cuộc mới; [tripId] chỉ ở câu đầu (gửi cùng `conversationId` ⇒ `422`).
  Future<Result<AssistantSendDto>> sendMessage({
    String? conversationId,
    String? tripId,
    required String text,
    required String idempotencyKey,
  }) => _client.post(
    AssistantApiPaths.messages,
    body: {'conversationId': ?conversationId, 'tripId': ?tripId, 'text': text},
    idempotencyKey: idempotencyKey,
    parse: (data) => AssistantSendDto.fromJson(data! as Map<String, dynamic>),
  );

  /// §2.2.
  Future<Result<AssistantMessageDto>> getMessage(String messageId) => _client.get(
    AssistantApiPaths.message(Uri.encodeComponent(messageId)),
    parse: (data) => AssistantMessageDto.fromJson(data! as Map<String, dynamic>),
  );

  /// §2.5. Vắng [before] là các tin mới nhất.
  Future<Result<AssistantHistoryDto>> getTripMessages(String tripId, {String? before}) => _client.get(
    AssistantApiPaths.tripMessages(Uri.encodeComponent(tripId)),
    query: {'limit': 30, 'before': ?before},
    parse: (data) => AssistantHistoryDto.fromJson(data! as Map<String, dynamic>),
  );
}
