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

  /// Gửi lại thì giữ nguyên [clientMessageId] và [idempotencyKey] để không ra hai tin. [replyToMessageId] là tin được
  /// trả lời, cùng cuộc.
  Future<Result<ThreadMessage>> send(
    String conversationId, {
    required String clientMessageId,
    required String text,
    required String idempotencyKey,
    String? replyToMessageId,
  });

  /// Thả hoặc bỏ tim của mình; gọi lặp ra như nhau.
  Future<Result<void>> setHeart(String conversationId, String messageId, bool on);

  /// Xoá hẳn tin của mình ở mọi bên. Trả bản đã thu hồi; gọi lại vẫn được.
  Future<Result<ThreadMessage>> recall(String conversationId, String messageId);

  Future<Result<void>> markRead(String conversationId, int upToSeq);

  /// Đọc tin trong khung tức thì (`realtime-api.md` §3); `null` khi không đọc được.
  ThreadMessage? messageFromFrame(Object? json);

  /// Tắt hoặc bật lại thông báo, chỉ cho mình; số chưa đọc vẫn tăng. Gọi lặp ra như nhau.
  Future<Result<void>> setMuted(String conversationId, bool muted);
}
