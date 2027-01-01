/// Cuộc trò chuyện riêng theo `chat-api.md` v0.1 §3.1, §3.2 (TASK-136), và nhóm của chuyến theo v0.3 §1.5.
/// Tim, dòng trích của tin trả lời: v0.3 §3.2 (TASK-197).
/// Cuộc ở danh sách: `chat_models.dart`.
library;

import '../../../core/shared/community/domain/community_models.dart';

/// Số tin mỗi lần tải.
const threadPageSize = 30;

/// Ô nhập giữ tới số ký tự này (RD-03), dưới mức 2.000 của máy chủ.
const threadTextMax = 500;

class ChatThread {
  const ChatThread({
    required this.id,
    required this.title,
    this.other,
    this.canSend = true,
    this.isGroup = false,
    this.members = const [],
    this.muted,
  });

  final String id;

  /// Tên người kia, hoặc tên chuyến của nhóm.
  final String title;

  /// `null` là đã xoá tài khoản, hoặc là nhóm.
  final AuthorRef? other;
  final bool canSend;

  /// Nhóm của chuyến: mỗi lượt tin có tên người gửi.
  final bool isGroup;

  /// Các thành viên khác của nhóm lúc mở cuộc; cuộc riêng thì rỗng.
  final List<AuthorRef> members;

  /// Mình đã tắt thông báo của cuộc này; `null` là chưa biết.
  final bool? muted;

  ChatThread withMuted(bool muted) => ChatThread(
        id: id,
        title: title,
        other: other,
        canSend: canSend,
        isGroup: isGroup,
        members: members,
        muted: muted,
      );
}

/// Mở cuộc bằng người ([accountId], máy chủ tìm hoặc tạo cuộc), bằng cuộc đã có ([thread]), hoặc nhóm của chuyến
/// ([tripId]).
typedef ThreadTarget = ({String? accountId, ChatThread? thread, String? tripId});

/// [unknown] là loại bản này chưa biết.
enum ThreadMessageKind { text, image, place, post, unknown }

/// Dòng trích của tin trả lời. [preview] là dữ liệu cá nhân như chữ của tin.
class ReplyQuote {
  const ReplyQuote({
    required this.messageId,
    required this.preview,
    this.senderId,
    required this.isMine,
    this.recalled = false,
  });

  final String messageId;
  final String preview;

  /// `null` là người gửi đã xoá tài khoản.
  final String? senderId;
  final bool isMine;

  /// Tin gốc đã thu hồi.
  final bool recalled;
}

/// Chữ của tin là dữ liệu cá nhân: không ghi log, không thêm `toString` in nội dung (NFR-02).
class ThreadMessage {
  const ThreadMessage({
    required this.id,
    this.clientMessageId,
    required this.seq,
    required this.syncSeq,
    required this.kind,
    required this.isMine,
    this.text,
    this.placeName,
    this.recalled = false,
    this.sender,
    this.hiddenByBlock = false,
    this.heartCount = 0,
    this.isHeartedByMe = false,
    this.replyTo,
    required this.createdAt,
  });

  final String id;

  /// Chỉ có ở tin của mình.
  final String? clientMessageId;

  /// Thứ tự trong cuộc, không đổi.
  final int seq;

  /// Tăng mỗi lần tin đổi: bản lớn hơn là bản mới hơn.
  final int syncSeq;
  final ThreadMessageKind kind;
  final bool isMine;
  final String? text;
  final String? placeName;
  final bool recalled;

  /// `null` là đã xoá tài khoản.
  final AuthorRef? sender;

  /// Tin trong nhóm của người mình đã chặn hoặc đã chặn mình; không có nội dung.
  final bool hiddenByBlock;

  /// Số người đã thả tim, tính cả mình.
  final int heartCount;
  final bool isHeartedByMe;

  /// `null` là không trả lời tin nào. Tin [isGone] không có tim, không có dòng trích.
  final ReplyQuote? replyTo;
  final DateTime createdAt;

  /// Không còn nội dung để xem hay thao tác.
  bool get isGone => recalled || hiddenByBlock;

  /// Thêm hoặc bớt tim của mình.
  ThreadMessage withHeart(bool on) => on == isHeartedByMe
      ? this
      : _copy(heartCount: on ? heartCount + 1 : (heartCount > 0 ? heartCount - 1 : 0), isHeartedByMe: on);

  /// Biết tin gốc đã thu hồi.
  ThreadMessage withRecalledQuote() {
    final quote = replyTo;
    if (quote == null || quote.recalled) return this;
    return _copy(
      replyTo: ReplyQuote(
        messageId: quote.messageId,
        preview: '',
        senderId: quote.senderId,
        isMine: quote.isMine,
        recalled: true,
      ),
    );
  }

  /// Biết tin đã thu hồi mà chưa có bản mới của máy chủ.
  ThreadMessage asRecalled() => recalled
      ? this
      : ThreadMessage(
          id: id,
          clientMessageId: clientMessageId,
          seq: seq,
          syncSeq: syncSeq,
          kind: kind,
          isMine: isMine,
          recalled: true,
          sender: sender,
          createdAt: createdAt,
        );

  ThreadMessage _copy({int? heartCount, bool? isHeartedByMe, ReplyQuote? replyTo}) => ThreadMessage(
        id: id,
        clientMessageId: clientMessageId,
        seq: seq,
        syncSeq: syncSeq,
        kind: kind,
        isMine: isMine,
        text: text,
        placeName: placeName,
        recalled: recalled,
        sender: sender,
        hiddenByBlock: hiddenByBlock,
        heartCount: heartCount ?? this.heartCount,
        isHeartedByMe: isHeartedByMe ?? this.isHeartedByMe,
        replyTo: replyTo ?? this.replyTo,
        createdAt: createdAt,
      );
}

class ThreadPage {
  const ThreadPage({required this.messages, required this.latestSyncSeq, required this.hasMore});

  /// `seq` tăng dần.
  final List<ThreadMessage> messages;
  final int latestSyncSeq;

  /// Còn tin cũ hơn; luôn `false` khi bù tin.
  final bool hasMore;
}
