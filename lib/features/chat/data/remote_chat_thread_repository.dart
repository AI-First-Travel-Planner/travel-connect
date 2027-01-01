import '../../../core/result/result.dart';
import '../../../core/shared/community/data/community_mapper.dart';
import '../domain/chat_thread.dart';
import '../domain/chat_thread_repository.dart';
import 'chat_api.dart';
import 'dto/chat_dto.dart';
import 'remote_chat_repository.dart' show mapResult, toConversation;

/// Cuộc trò chuyện riêng qua `travel-backend` (chat-api v0.1, TASK-136).
class RemoteChatThreadRepository implements ChatThreadRepository {
  const RemoteChatThreadRepository(this._api);

  final ChatApi _api;

  @override
  Future<Result<ChatThread>> openDirect(String accountId) async =>
      mapResult(await _api.openDirect(accountId), (dto) => toConversation(dto).thread);

  @override
  Future<Result<ChatThread>> openTripGroup(String tripId) async => mapResult(
        await _api.openTripGroup(tripId),
        (dto) {
          final conversation = toConversation(dto);
          return ChatThread(
            id: dto.id,
            title: conversation.title,
            canSend: dto.canSend,
            isGroup: true,
            members: conversation.participants,
            muted: conversation.muted,
          );
        },
      );

  @override
  Future<Result<ThreadPage>> messages(String conversationId, {int? before, int? since}) async => mapResult(
        // `limit` không áp cho lần bù tin (§2.4).
        await _api.messages(conversationId, before: before, since: since, limit: since == null ? threadPageSize : null),
        (dto) => ThreadPage(
          messages: [for (final m in dto.messages) _toMessage(m)],
          latestSyncSeq: dto.latestSyncSeq,
          hasMore: dto.hasMore,
        ),
      );

  @override
  Future<Result<ThreadMessage>> send(
    String conversationId, {
    required String clientMessageId,
    required String text,
    required String idempotencyKey,
    String? replyToMessageId,
  }) async =>
      mapResult(
        await _api.send(
          conversationId,
          clientMessageId: clientMessageId,
          text: text,
          idempotencyKey: idempotencyKey,
          replyToMessageId: replyToMessageId,
        ),
        _toMessage,
      );

  @override
  Future<Result<void>> setHeart(String conversationId, String messageId, bool on) =>
      _api.setHeart(conversationId, messageId, on);

  @override
  Future<Result<ThreadMessage>> recall(String conversationId, String messageId) async =>
      mapResult(await _api.recall(conversationId, messageId), _toMessage);

  @override
  Future<Result<void>> markRead(String conversationId, int upToSeq) => _api.markRead(conversationId, upToSeq);

  @override
  ThreadMessage? messageFromFrame(Object? json) {
    try {
      return _toMessage(ChatMessageDto.fromJson(json as Map<String, dynamic>));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<void>> setMuted(String conversationId, bool muted) => _api.setMuted(conversationId, muted);
}

ThreadMessage _toMessage(ChatMessageDto dto) {
  // Máy chủ vẫn trả tim và dòng trích của tin đã thu hồi, tin bị ẩn; app không hiện (TASK-197 §6 quy tắc 10).
  final gone = dto.recalled || dto.hiddenByBlock;
  return ThreadMessage(
      id: dto.id,
      clientMessageId: dto.clientMessageId,
      seq: dto.seq,
      syncSeq: dto.syncSeq,
      kind: ThreadMessageKind.values.asNameMap()[dto.kind] ?? ThreadMessageKind.unknown,
      isMine: dto.isMine,
      text: dto.text,
      placeName: dto.place?.name,
      recalled: dto.recalled,
      sender: switch (dto.sender) { final sender? => toAuthor(sender), null => null },
      hiddenByBlock: dto.hiddenByBlock,
      heartCount: gone ? 0 : dto.heartCount,
      isHeartedByMe: !gone && dto.isHeartedByMe,
      replyTo: gone ? null : _toQuote(dto.replyTo),
      createdAt: dto.createdAt,
    );
}

ReplyQuote? _toQuote(ReplyToDto? dto) => dto == null
    ? null
    : ReplyQuote(
        messageId: dto.messageId,
        preview: dto.preview,
        senderId: dto.senderId,
        isMine: dto.isMine,
        recalled: dto.recalled,
      );
