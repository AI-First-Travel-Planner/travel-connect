import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import 'chat_models.dart';

/// Cổng trò chuyện theo `chat.md` v0.1-draft. Kết quả đã bỏ cuộc nhắn riêng với người chặn nhau, và tin trong nhóm của
/// người mình chặn (§1.2). Tên, tin nhắn, chữ tìm là dữ liệu cá nhân: không ghi log (NFR-02).
abstract interface class ChatRepository {
  /// §2.1, cuộc có tin mới nhất trước.
  Future<Result<ConversationPage>> listConversations({
    ConversationKind? kind,
    int limit = chatPageSize,
    int offset = 0,
  });

  /// §2.2: cuộc đã có thì trả lại, chưa có thì mở cuộc rỗng.
  Future<Result<Conversation>> openDirect(String accountId);

  /// Chưa có trong contract (TASK-135 §11 A1).
  Future<Result<ChatSearchResult>> search(String q);

  /// Người để nhắn tin mới. Chưa có trong contract (TASK-135 §11 A2).
  Future<Result<List<AuthorRef>>> contacts();
}
