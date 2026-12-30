import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/chat_dto.dart';

/// Đường dẫn của chat-api, gom một chỗ.
abstract final class ChatPaths {
  static const _base = '/api/app/v1/chat';
  static const direct = '$_base/direct';
  static String messages(String conversationId) => '${_conversation(conversationId)}/messages';
  static String read(String conversationId) => '${_conversation(conversationId)}/read';
  static String _conversation(String id) => '$_base/conversations/${Uri.encodeComponent(id)}';
}

/// Client HTTP typed cho `chat-api.md` v0.1 §2.2 (mở cuộc riêng), §2.4 (lịch sử, bù tin), §2.5 (gửi), §2.8 (đã đọc).
/// Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class ChatApi {
  const ChatApi(this._client);

  final ApiClient _client;

  Future<Result<ConversationDto>> openDirect(String accountId) => _client.postWithoutIdempotency(
        ChatPaths.direct,
        body: {'accountId': accountId},
        parse: (data) => ConversationDto.fromJson(data as Map<String, dynamic>),
      );

  Future<Result<ChatMessagePageDto>> messages(String conversationId, {int? before, int? since, int? limit}) =>
      _client.get(
        ChatPaths.messages(conversationId),
        query: {'before': ?before, 'since': ?since, 'limit': ?limit},
        parse: (data) => ChatMessagePageDto.fromJson(data as Map<String, dynamic>),
      );

  Future<Result<ChatMessageDto>> send(
    String conversationId, {
    required String clientMessageId,
    required String text,
    required String idempotencyKey,
  }) =>
      _client.post(
        ChatPaths.messages(conversationId),
        body: {'clientMessageId': clientMessageId, 'text': text},
        idempotencyKey: idempotencyKey,
        parse: (data) => ChatMessageDto.fromJson(data as Map<String, dynamic>),
      );

  Future<Result<void>> markRead(String conversationId, int upToSeq) => _client.postWithoutIdempotency(
        ChatPaths.read(conversationId),
        body: {'upToSeq': upToSeq},
        parse: (_) {},
      );
}
