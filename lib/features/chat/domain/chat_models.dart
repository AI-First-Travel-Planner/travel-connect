/// Danh sách trò chuyện theo `chat-api.md` v0.1 §3.1, §3.4. Cuộc nhóm chưa có trong contract, chờ TASK-137.
library;

import '../../../core/shared/community/domain/community_models.dart';
import 'chat_thread.dart';

/// Số cuộc mỗi trang (§2.1).
const chatPageSize = 30;

/// Độ dài tối đa của chữ tìm, theo prototype.
const chatSearchMax = 40;

/// Ngắn hơn số ký tự này thì máy chủ không tìm (§2.10).
const chatSearchMin = 2;

/// Máy chủ đếm tới số này là dừng: từ đây trở lên ghi "99+".
const chatUnreadMax = 99;

enum ConversationKind { tripGroup, direct }

class LastMessage {
  const LastMessage({
    required this.preview,
    this.isMine = false,
    this.senderName = '',
    required this.createdAt,
  });

  /// Câu máy chủ đã soạn, hiện nguyên văn. Dữ liệu cá nhân: không ghi log (NFR-02).
  final String preview;
  final bool isMine;

  /// Chỉ cuộc nhóm cần (TASK-137).
  final String senderName;
  final DateTime createdAt;
}

class Conversation {
  const Conversation({
    required this.id,
    required this.kind,
    required this.title,
    this.tripId,
    required this.participants,
    this.memberCount = 2,
    this.lastMessage,
    this.unreadCount = 0,
    this.muted = false,
    this.canSend = true,
  });

  final String id;
  final ConversationKind kind;

  /// Nhóm là tên chuyến, nhắn riêng là tên người kia.
  final String title;
  final String? tripId;

  /// Nhắn riêng chỉ có người kia; rỗng là người đó đã xoá tài khoản, hoặc chưa biết (tin tìm được).
  final List<AuthorRef> participants;
  final int memberCount;

  /// `null` là chưa có tin.
  final LastMessage? lastMessage;
  final int unreadCount;

  /// `null` là chưa biết: máy chủ không trả ở tin tìm được.
  final bool? muted;
  final bool canSend;

  /// Người kia của cuộc nhắn riêng.
  AuthorRef? get other =>
      participants.where((p) => p.displayName == title).firstOrNull ?? participants.firstOrNull;

  /// Phần màn cuộc trò chuyện riêng cần.
  ChatThread get thread => ChatThread(id: id, title: title, other: other, canSend: canSend, muted: muted);
}

class ConversationPage {
  const ConversationPage({required this.items, required this.total, int? received})
      : received = received ?? items.length;

  final List<Conversation> items;
  final int total;

  /// Số dòng máy chủ trả, tính cả dòng đã bỏ vì loại lạ; vị trí trang tiếp tính theo số này.
  final int received;
}

/// Một tin khớp chữ tìm (§3.4).
class ChatSearchHit {
  const ChatSearchHit({
    required this.conversation,
    required this.messageId,
    required this.senderName,
    this.isMine = false,
    required this.text,
    required this.createdAt,
  });

  /// Máy chủ không trả người kia; chưa biết thì `participants` rỗng (TASK-196 §6 quy tắc 5).
  final Conversation conversation;
  final String messageId;
  final String senderName;
  final bool isMine;
  final String text;
  final DateTime createdAt;

  /// Cùng tin, thay bằng cuộc đã biết người kia.
  ChatSearchHit within(Conversation known) => ChatSearchHit(
        conversation: known,
        messageId: messageId,
        senderName: senderName,
        isMine: isMine,
        text: text,
        createdAt: createdAt,
      );
}

class ChatSearchResult {
  const ChatSearchResult({required this.conversations, required this.messages});

  final List<Conversation> conversations;
  final List<ChatSearchHit> messages;
}
