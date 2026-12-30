import '../../../core/l10n/strings.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/data/community_mapper.dart';
import '../domain/chat_thread.dart';
import '../domain/chat_thread_repository.dart';
import 'chat_api.dart';
import 'dto/chat_dto.dart';

/// Cuộc trò chuyện riêng qua `travel-backend` (chat-api v0.1, TASK-136).
class RemoteChatThreadRepository implements ChatThreadRepository {
  const RemoteChatThreadRepository(this._api);

  final ChatApi _api;

  @override
  Future<Result<ChatThread>> openDirect(String accountId) async => _map(await _api.openDirect(accountId), (dto) {
        final title = dto.title.trim();
        final other = dto.participants.firstOrNull;
        return ChatThread(
          id: dto.id,
          title: title.isEmpty ? L10n.meUnnamed : title,
          other: other == null ? null : toAuthor(other),
          canSend: dto.canSend,
        );
      });

  @override
  Future<Result<ThreadPage>> messages(String conversationId, {int? before, int? since}) async => _map(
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
  }) async =>
      _map(
        await _api.send(conversationId, clientMessageId: clientMessageId, text: text, idempotencyKey: idempotencyKey),
        _toMessage,
      );

  @override
  Future<Result<void>> markRead(String conversationId, int upToSeq) => _api.markRead(conversationId, upToSeq);
}

Result<T> _map<D, T>(Result<D> result, T Function(D dto) convert) => switch (result) {
      Ok(:final value) => Ok(convert(value)),
      Err(:final failure) => Err(failure),
    };

ThreadMessage _toMessage(ChatMessageDto dto) => ThreadMessage(
      id: dto.id,
      clientMessageId: dto.clientMessageId,
      seq: dto.seq,
      syncSeq: dto.syncSeq,
      kind: ThreadMessageKind.values.asNameMap()[dto.kind] ?? ThreadMessageKind.unknown,
      isMine: dto.isMine,
      text: dto.text,
      placeName: dto.place?.name,
      recalled: dto.recalled,
      createdAt: dto.createdAt,
    );
