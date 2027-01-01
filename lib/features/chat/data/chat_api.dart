import '../../../core/network/api_client.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/data/dto/community_dto.dart';
import 'dto/chat_dto.dart';

/// Đường dẫn của chat-api, gom một chỗ.
abstract final class ChatPaths {
  static const _base = '/api/app/v1/chat';
  static const conversations = '$_base/conversations';
  static const contacts = '$_base/contacts';
  static const search = '$_base/search';
  static const direct = '$_base/direct';
  static const shares = '$_base/shares';
  static String tripGroup(String tripId) => '$_base/trips/${Uri.encodeComponent(tripId)}/group';
  static String messages(String conversationId) => '${_conversation(conversationId)}/messages';
  static String message(String conversationId, String messageId) =>
      '${messages(conversationId)}/${Uri.encodeComponent(messageId)}';
  static String heart(String conversationId, String messageId) => '${message(conversationId, messageId)}/heart';
  static String read(String conversationId) => '${_conversation(conversationId)}/read';
  static String mute(String conversationId) => '${_conversation(conversationId)}/mute';
  static String _conversation(String id) => '$conversations/${Uri.encodeComponent(id)}';
}

/// Client HTTP typed cho `chat-api.md` v0.1 §2.1 (danh sách), §2.2 (mở cuộc riêng), §2.3 (người để nhắn), §2.4 (lịch
/// sử, bù tin), §2.5 (gửi), §2.6 (thu hồi), §2.7 (tim), §2.8 (đã đọc), §2.9 (tắt thông báo), §2.10 (tìm), §2.11 (gửi
/// cho nhiều người), và v0.3 §2.12 (nhóm của chuyến).
/// Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class ChatApi {
  const ChatApi(this._client);

  final ApiClient _client;

  Future<Result<({List<ConversationDto> items, int total})>> conversations({required int limit, required int offset}) =>
      _page(ChatPaths.conversations, limit: limit, offset: offset, parse: ConversationDto.fromJson);

  Future<Result<({List<ProfileSummaryDto> items, int total})>> contacts({required int limit, required int offset}) =>
      _page(ChatPaths.contacts, limit: limit, offset: offset, parse: ProfileSummaryDto.fromJson);

  Future<Result<ChatSearchDto>> search(String q, {required int limit}) => _client.get(
        ChatPaths.search,
        query: {'q': q, 'limit': limit},
        parse: (data) => ChatSearchDto.fromJson(data as Map<String, dynamic>),
      );

  /// `pagination.total` nằm ngoài `data` nên đọc cả envelope.
  Future<Result<({List<T> items, int total})>> _page<T>(
    String path, {
    required int limit,
    required int offset,
    required T Function(Map<String, dynamic> json) parse,
  }) async {
    switch (await _client.getEnvelope(path, query: {'limit': limit, 'offset': offset})) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          return Ok((
            items: [for (final row in body['data'] as List) parse(row as Map<String, dynamic>)],
            total: (body['pagination'] as Map<String, dynamic>)['total'] as int,
          ));
        } catch (_) {
          // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
          return const Err(ServerFailure());
        }
    }
  }

  Future<Result<ConversationDto>> openDirect(String accountId) => _client.postWithoutIdempotency(
        ChatPaths.direct,
        body: {'accountId': accountId},
        parse: (data) => ConversationDto.fromJson(data as Map<String, dynamic>),
      );

  Future<Result<ShareResultsDto>> share({
    String? placeId,
    String? postId,
    required List<String> accountIds,
    String? text,
    required String idempotencyKey,
  }) =>
      _client.post(
        ChatPaths.shares,
        body: {'placeId': ?placeId, 'postId': ?postId, 'accountIds': accountIds, 'text': ?text},
        idempotencyKey: idempotencyKey,
        parse: (data) => ShareResultsDto.fromJson(data as Map<String, dynamic>),
      );

  /// Gọi lại nhận cùng nhóm nên không cần khoá.
  Future<Result<ConversationDto>> openTripGroup(String tripId) => _client.postWithoutIdempotency(
        ChatPaths.tripGroup(tripId),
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
    String? replyToMessageId,
  }) =>
      _client.post(
        ChatPaths.messages(conversationId),
        body: {'clientMessageId': clientMessageId, 'text': text, 'replyToMessageId': ?replyToMessageId},
        idempotencyKey: idempotencyKey,
        parse: (data) => ChatMessageDto.fromJson(data as Map<String, dynamic>),
      );

  /// Không đọc hai số trong response: lượt bù mang số đúng hơn (TASK-197 §6 quy tắc 3).
  Future<Result<void>> setHeart(String conversationId, String messageId, bool on) {
    final path = ChatPaths.heart(conversationId, messageId);
    return on ? _client.put(path, parse: (_) {}) : _client.delete(path, parse: (_) {});
  }

  Future<Result<ChatMessageDto>> recall(String conversationId, String messageId) => _client.delete(
        ChatPaths.message(conversationId, messageId),
        parse: (data) => ChatMessageDto.fromJson(data as Map<String, dynamic>),
      );

  Future<Result<void>> markRead(String conversationId, int upToSeq) => _client.postWithoutIdempotency(
        ChatPaths.read(conversationId),
        body: {'upToSeq': upToSeq},
        parse: (_) {},
      );

  Future<Result<void>> setMuted(String conversationId, bool muted) => _client.put(
        ChatPaths.mute(conversationId),
        body: {'isMuted': muted},
        parse: (_) {},
      );
}
