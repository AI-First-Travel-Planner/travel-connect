import '../../../core/result/result.dart';
import '../../../core/shared/assistant_proposal/domain/change_proposal.dart';
import '../../../core/shared/assistant_proposal/domain/partial_trip.dart';
import '../../../core/shared/assistant_proposal/domain/planned_trip.dart';

/// Trạng thái câu trả lời của La Cà (assistant-api v0.2 §3.1). Giá trị lạ coi như [failed] (TASK-121 §5).
enum AssistantReplyStatus {
  pending,
  completed,
  unsupported,
  failed;

  static AssistantReplyStatus parse(String value) => switch (value) {
    'pending' => pending,
    'completed' => completed,
    'unsupported' => unsupported,
    _ => failed,
  };
}

/// Loại nơi của thẻ gợi ý (`place-api.md` §3.1). Giá trị lạ thì thẻ dùng khung chung.
enum SuggestedPlaceType {
  attraction,
  dining,
  lodging,
  unknown;

  static SuggestedPlaceType parse(String? value) => switch (value) {
    'attraction' => attraction,
    'dining' => dining,
    'lodging' => lodging,
    _ => unknown,
  };
}

/// Một thẻ nơi đi trong câu trả lời (§3.1 `PlaceSuggestion`).
class AssistantPlaceSuggestion {
  const AssistantPlaceSuggestion({
    required this.placeId,
    required this.name,
    required this.type,
    required this.reason,
    this.destinationName,
    this.photoUrl,
  });

  final String placeId;
  final String name;
  final SuggestedPlaceType type;

  /// Lý do ngắn (≤200 ký tự); rỗng khi máy chủ không gửi.
  final String reason;

  /// Chưa hiện ở TASK-121.
  final String? destinationName;

  /// `Place.coverPhoto.url`, URL ký: không lưu xuống máy, không ghi nhật ký (ADR-E11 mục 5). `null` là chưa có ảnh.
  final Uri? photoUrl;
}

/// Một tin của cuộc trò chuyện (assistant-api §3.1).
sealed class AssistantMessage {
  const AssistantMessage({required this.id});

  final String id;
}

/// Câu của người dùng, đọc từ lịch sử.
final class AssistantQuestion extends AssistantMessage {
  const AssistantQuestion({required super.id, required this.text});

  final String text;
}

/// Câu trả lời của La Cà.
final class AssistantReply extends AssistantMessage {
  const AssistantReply({
    required super.id,
    required this.conversationId,
    required this.status,
    this.unsupportedReason,
    this.text,
    this.placeSuggestions = const [],
    this.proposal,
    this.isPlanningTrip = false,
    this.plannedTrip,
    this.partialTrip,
  });

  final String conversationId;
  final AssistantReplyStatus status;
  final String? unsupportedReason;
  final String? text;
  final List<AssistantPlaceSuggestion> placeSuggestions;

  /// Đề xuất sửa lịch, chỉ ở cuộc theo chuyến (§3.1). Đọc thiếu thì `null` (TASK-122 FR-T122-1).
  final ChangeProposal? proposal;

  /// Câu này nói chuyện lên lịch (`tripDraft` có mặt), kể cả khi La Cà còn đang hỏi thêm.
  final bool isPlanningTrip;

  /// Thông tin chuyến đã gom đủ (§3.8); chưa đủ hoặc đọc sai dạng thì `null` (TASK-210 §6 luật 1).
  final PlannedTrip? plannedTrip;

  /// Phần đã gom của `tripDraft`, kể cả khi đã đủ; đọc sai dạng thì `null` (TASK-211 §6 luật 3).
  final PartialTrip? partialTrip;
}

/// Một trang tin cũ của cuộc theo chuyến, cũ trước (§2.5). Mặc định là chuyến chưa nhắn câu nào.
class AssistantHistory {
  const AssistantHistory({
    this.conversationId,
    this.greeting = '',
    this.messages = const [],
    this.hasMore = false,
    this.oldestId,
  });

  /// `null` khi chuyến chưa có cuộc.
  final String? conversationId;
  final String greeting;
  final List<AssistantMessage> messages;
  final bool hasMore;

  /// Id tin cũ nhất máy chủ trả ở trang này, kể cả tin app không đọc được: mốc để tải tiếp.
  final String? oldestId;
}

/// `202` của `POST /assistant/messages`. `quota` không đọc (Sang chốt 27/12: không hiện lượt).
class AssistantSendReceipt {
  const AssistantSendReceipt({required this.conversationId, required this.userMessageId, required this.replyId});

  final String conversationId;
  final String userMessageId;
  final String replyId;
}

/// Cổng trò chuyện với La Cà. Lỗi đi theo `Failure` của `ApiClient`, không throw.
abstract interface class AssistantRepository {
  /// Gửi một câu. Câu đầu của cuộc không có [conversationId]; [tripId] chỉ ở câu đầu của cuộc theo chuyến.
  Future<Result<AssistantSendReceipt>> send({
    String? conversationId,
    String? tripId,
    required String text,
    required String idempotencyKey,
  });

  Future<Result<AssistantReply>> fetchReply(String messageId);

  /// Tin cũ của cuộc theo chuyến [tripId]; [before] là id tin cũ nhất đang có, vắng là các tin mới nhất.
  Future<Result<AssistantHistory>> fetchHistory(String tripId, {String? before});
}
