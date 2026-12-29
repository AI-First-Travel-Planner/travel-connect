/// Mô hình trò chuyện theo `chat.md` v0.1-draft §3.1. Contract chưa ký, staging chưa có route (B-27).
library;

import '../../../core/shared/community/domain/community_models.dart';

/// Số cuộc mỗi trang (§2.1).
const chatPageSize = 30;

/// Độ dài tối đa của chữ tìm, theo prototype.
const chatSearchMax = 40;

/// Máy chủ đếm tới số này là dừng: từ đây trở lên ghi "99+".
const chatUnreadMax = 99;

enum ConversationKind { tripGroup, direct }

enum ChatMessageKind { text, image, place, post, assistant, system }

class LastMessage {
  const LastMessage({
    required this.id,
    required this.kind,
    required this.preview,
    required this.senderName,
    required this.createdAt,
    this.recalled = false,
  });

  final String id;
  final ChatMessageKind kind;

  /// Câu máy chủ đã soạn, hiện nguyên văn. Dữ liệu cá nhân: không ghi log (NFR-02).
  final String preview;
  final String senderName;
  final DateTime createdAt;
  final bool recalled;
}

class Conversation {
  const Conversation({
    required this.id,
    required this.kind,
    required this.title,
    this.tripId,
    required this.participants,
    required this.memberCount,
    this.lastMessage,
    this.unreadCount = 0,
    this.muted = false,
    this.latestSyncSeq = 0,
  });

  final String id;
  final ConversationKind kind;

  /// Nhóm là tên chuyến, nhắn riêng là tên người kia.
  final String title;
  final String? tripId;
  final List<AuthorRef> participants;
  final int memberCount;

  /// `null` là chưa có tin.
  final LastMessage? lastMessage;
  final int unreadCount;
  final bool muted;
  final int latestSyncSeq;

  /// Người kia của cuộc nhắn riêng.
  AuthorRef? get other =>
      participants.where((p) => p.displayName == title).firstOrNull ?? participants.firstOrNull;
}

class ConversationPage {
  const ConversationPage({required this.items, required this.total});

  final List<Conversation> items;
  final int total;
}

/// Một tin khớp chữ tìm. Chưa có trong contract (TASK-135 §11 A1).
class ChatSearchHit {
  const ChatSearchHit({
    required this.conversation,
    required this.messageId,
    required this.senderName,
    required this.text,
    required this.createdAt,
  });

  final Conversation conversation;
  final String messageId;
  final String senderName;
  final String text;
  final DateTime createdAt;
}

class ChatSearchResult {
  const ChatSearchResult({required this.conversations, required this.messages});

  final List<Conversation> conversations;
  final List<ChatSearchHit> messages;
}
