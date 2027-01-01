import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import 'chat_models.dart';

/// Cổng danh sách trò chuyện theo `chat-api.md` v0.1. Kết quả đã bỏ cuộc nhắn riêng với người chặn nhau (§1.2). Tên,
/// tin nhắn, chữ tìm là dữ liệu cá nhân: không ghi log (NFR-02).
abstract interface class ChatRepository {
  /// §2.1, cuộc có tin mới nhất trước.
  Future<Result<ConversationPage>> listConversations({
    ConversationKind? kind,
    int limit = chatPageSize,
    int offset = 0,
  });

  /// §2.2: cuộc đã có thì trả lại, chưa có thì mở cuộc rỗng.
  Future<Result<Conversation>> openDirect(String accountId);

  /// §2.10, theo tên người và chữ của tin.
  Future<Result<ChatSearchResult>> search(String q);

  /// §2.3, người để nhắn tin mới.
  Future<Result<CommunityPage<AuthorRef>>> contacts({int offset = 0});
}
