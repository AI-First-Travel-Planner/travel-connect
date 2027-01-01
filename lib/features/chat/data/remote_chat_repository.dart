import '../../../core/l10n/strings.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/data/community_mapper.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../domain/chat_models.dart';
import '../domain/chat_repository.dart';
import 'chat_api.dart';
import 'dto/chat_dto.dart';

/// Danh sách trò chuyện, tìm, người để nhắn qua `travel-backend` (chat-api v0.1, TASK-196).
class RemoteChatRepository implements ChatRepository {
  const RemoteChatRepository(this._api);

  final ChatApi _api;

  /// Mức tối đa của máy chủ, cho tìm (từng nhóm kết quả) và người để nhắn.
  static const _limitMax = 50;

  @override
  Future<Result<ConversationPage>> listConversations({
    ConversationKind? kind,
    int limit = chatPageSize,
    int offset = 0,
  }) async {
    // Contract v0.1 chưa có cuộc nhóm (TASK-137).
    if (kind == ConversationKind.tripGroup) return Ok(ConversationPage(items: const [], total: 0));
    return mapResult(
      await _api.conversations(limit: limit, offset: offset),
      (page) => ConversationPage(items: _known(page.items), total: page.total, received: page.items.length),
    );
  }

  @override
  Future<Result<Conversation>> openDirect(String accountId) async =>
      mapResult(await _api.openDirect(accountId), toConversation);

  @override
  Future<Result<Set<String>>> share(
    ShareItem item, {
    required List<String> accountIds,
    String? text,
    required String idempotencyKey,
  }) async => mapResult(
        await _api.share(
          placeId: item is SharePlace ? item.id : null,
          postId: item is SharePost ? item.id : null,
          accountIds: accountIds,
          text: text,
          idempotencyKey: idempotencyKey,
        ),
        (dto) => {for (final r in dto.results) if (r.isSent) r.accountId},
      );

  @override
  Future<Result<ChatSearchResult>> search(String q) async =>
      mapResult(await _api.search(q, limit: _limitMax), (dto) {
        final conversations = _known(dto.conversations);
        final byId = {for (final c in conversations) c.id: c};
        return ChatSearchResult(
          conversations: conversations,
          messages: [for (final hit in dto.messages) _toHit(hit, byId[hit.conversationId])],
        );
      });

  @override
  Future<Result<CommunityPage<AuthorRef>>> contacts({int offset = 0}) async => mapResult(
        await _api.contacts(limit: _limitMax, offset: offset),
        (page) => CommunityPage(items: [for (final p in page.items) toAuthor(p)], total: page.total),
      );

  /// Bỏ cuộc có `kind` bản này chưa biết (§1.2).
  static List<Conversation> _known(List<ConversationDto> rows) =>
      [for (final row in rows) if (row.kind == ConversationKind.direct.name) toConversation(row)];

  static ChatSearchHit _toHit(MessageHitDto dto, Conversation? known) {
    final conversation = known ??
        Conversation(
          id: dto.conversationId,
          kind: ConversationKind.direct,
          title: _title(dto.conversationTitle),
          participants: const [],
          muted: null,
        );
    return ChatSearchHit(
      conversation: conversation,
      messageId: dto.messageId,
      // Cuộc riêng: tin không phải của mình là của người kia, tên cuộc là tên người đó.
      senderName: conversation.title,
      isMine: dto.isMine,
      text: dto.preview,
      createdAt: dto.createdAt,
    );
  }
}

// Dùng chung với `remote_chat_thread_repository.dart`.

Result<T> mapResult<D, T>(Result<D> result, T Function(D dto) convert) => switch (result) {
      Ok(:final value) => Ok(convert(value)),
      Err(:final failure) => Err(failure),
    };

Conversation toConversation(ConversationDto dto) => Conversation(
      id: dto.id,
      kind: ConversationKind.direct,
      title: _title(dto.title),
      participants: [for (final p in dto.participants) toAuthor(p)],
      lastMessage: switch (dto.lastMessage) {
        final last? => LastMessage(preview: last.preview, isMine: last.isMine, createdAt: last.createdAt),
        null => null,
      },
      unreadCount: dto.unreadCount,
      muted: dto.isMuted,
      canSend: dto.canSend,
    );

String _title(String raw) {
  final title = raw.trim();
  return title.isEmpty ? L10n.meUnnamed : title;
}
