import '../../../core/result/result.dart';
import 'chat_thread.dart';

/// Cổng của màn cuộc trò chuyện (RD-03).
abstract interface class ChatThreadRepository {
  /// Cuộc riêng với một người; chưa có thì máy chủ tạo, gọi lại ra cùng cuộc.
  Future<Result<ChatThread>> openDirect(String accountId);

  /// Nhóm trò chuyện của chuyến (chat-api v0.3 §2.12); chưa có thì máy chủ tạo, gọi lại ra cùng nhóm.
  Future<Result<ChatThread>> openTripGroup(String tripId);

  /// Không có tham số là [threadPageSize] tin mới nhất. [before] là `seq`: các tin cũ hơn. [since] là `syncSeq`: mọi
  /// tin mới hoặc đổi sau mốc đó. Không truyền cả hai.
  Future<Result<ThreadPage>> messages(String conversationId, {int? before, int? since});

  /// Gửi lại thì giữ nguyên [clientMessageId] và [idempotencyKey] để không ra hai tin.
  Future<Result<ThreadMessage>> send(
    String conversationId, {
    required String clientMessageId,
    required String text,
    required String idempotencyKey,
  });

  Future<Result<void>> markRead(String conversationId, int upToSeq);
}
