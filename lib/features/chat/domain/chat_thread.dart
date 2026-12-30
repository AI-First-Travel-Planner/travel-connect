/// Cuộc trò chuyện riêng theo `chat-api.md` v0.1 §3.1, §3.2 (TASK-136). Cuộc ở danh sách: `chat_models.dart`.
library;

import '../../../core/shared/community/domain/community_models.dart';

/// Số tin mỗi lần tải.
const threadPageSize = 30;

/// Ô nhập giữ tới số ký tự này (RD-03), dưới mức 2.000 của máy chủ.
const threadTextMax = 500;

class ChatThread {
  const ChatThread({required this.id, required this.title, this.other, this.canSend = true});

  final String id;

  /// Tên người kia.
  final String title;

  /// `null` là đã xoá tài khoản.
  final AuthorRef? other;
  final bool canSend;
}

/// Mở cuộc bằng người ([accountId], máy chủ tìm hoặc tạo cuộc) hoặc bằng cuộc đã có ([thread]).
typedef ThreadTarget = ({String? accountId, ChatThread? thread});

/// [unknown] là loại bản này chưa biết.
enum ThreadMessageKind { text, image, place, post, unknown }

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
  final DateTime createdAt;
}

class ThreadPage {
  const ThreadPage({required this.messages, required this.latestSyncSeq, required this.hasMore});

  /// `seq` tăng dần.
  final List<ThreadMessage> messages;
  final int latestSyncSeq;

  /// Còn tin cũ hơn; luôn `false` khi bù tin.
  final bool hasMore;
}
