import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/shared/community/data/dto/community_dto.dart';

part 'chat_dto.freezed.dart';
part 'chat_dto.g.dart';

// DTO của `chat-api.md` v0.1; người gửi và tin bị ẩn của nhóm chuyến theo v0.3. Chỉ khai field app dùng; field khác json_serializable bỏ qua (rule 04).
// Có chữ của tin thì không sinh `toString`, để nội dung không vào nhật ký (§1.4).

/// `Conversation` §3.1. `kind` giữ chuỗi để loại lạ không làm hỏng cả danh sách.
@Freezed(toStringOverride: false)
abstract class ConversationDto with _$ConversationDto {
  const factory ConversationDto({
    required String id,
    required String kind,
    required String title,
    required List<ProfileSummaryDto> participants,
    LastMessageDto? lastMessage,
    required int unreadCount,
    required bool isMuted,
    required bool canSend,
  }) = _ConversationDto;
  factory ConversationDto.fromJson(Map<String, dynamic> json) => _$ConversationDtoFromJson(json);
}

/// `lastMessage` của `Conversation`.
@Freezed(toStringOverride: false)
abstract class LastMessageDto with _$LastMessageDto {
  const factory LastMessageDto({
    required String preview,
    required bool isMine,
    required DateTime createdAt,
  }) = _LastMessageDto;
  factory LastMessageDto.fromJson(Map<String, dynamic> json) => _$LastMessageDtoFromJson(json);
}

/// `MessageHit` §3.4.
@Freezed(toStringOverride: false)
abstract class MessageHitDto with _$MessageHitDto {
  const factory MessageHitDto({
    required String conversationId,
    required String conversationTitle,
    required String messageId,
    required String preview,
    required bool isMine,
    required DateTime createdAt,
  }) = _MessageHitDto;
  factory MessageHitDto.fromJson(Map<String, dynamic> json) => _$MessageHitDtoFromJson(json);
}

/// Response §2.10.
@Freezed(toStringOverride: false)
abstract class ChatSearchDto with _$ChatSearchDto {
  const factory ChatSearchDto({
    required List<ConversationDto> conversations,
    required List<MessageHitDto> messages,
  }) = _ChatSearchDto;
  factory ChatSearchDto.fromJson(Map<String, dynamic> json) => _$ChatSearchDtoFromJson(json);
}

/// Response §2.11.
@freezed
abstract class ShareResultsDto with _$ShareResultsDto {
  const factory ShareResultsDto({required List<ShareResultDto> results}) = _ShareResultsDto;
  factory ShareResultsDto.fromJson(Map<String, dynamic> json) => _$ShareResultsDtoFromJson(json);
}

/// Kết quả của một người nhận.
@freezed
abstract class ShareResultDto with _$ShareResultDto {
  const factory ShareResultDto({required String accountId, required bool isSent}) = _ShareResultDto;
  factory ShareResultDto.fromJson(Map<String, dynamic> json) => _$ShareResultDtoFromJson(json);
}

/// `place` của `ChatMessage`, chỉ tên.
@freezed
abstract class ChatPlaceDto with _$ChatPlaceDto {
  const factory ChatPlaceDto({required String name}) = _ChatPlaceDto;
  factory ChatPlaceDto.fromJson(Map<String, dynamic> json) => _$ChatPlaceDtoFromJson(json);
}

/// `replyTo` của `ChatMessage`.
@Freezed(toStringOverride: false)
abstract class ReplyToDto with _$ReplyToDto {
  const factory ReplyToDto({
    required String messageId,
    required String preview,
    String? senderId,
    required bool isMine,
    required bool recalled,
  }) = _ReplyToDto;
  factory ReplyToDto.fromJson(Map<String, dynamic> json) => _$ReplyToDtoFromJson(json);
}

/// `ChatMessage` §3.2. `kind` giữ chuỗi để loại lạ không làm hỏng cả danh sách.
@Freezed(toStringOverride: false)
abstract class ChatMessageDto with _$ChatMessageDto {
  const factory ChatMessageDto({
    required String id,
    String? clientMessageId,
    required int seq,
    required int syncSeq,
    required String kind,
    required bool isMine,
    String? text,
    ChatPlaceDto? place,
    required bool recalled,
    required DateTime createdAt,
    // Vắng ở máy chủ v0.1.
    ProfileSummaryDto? sender,
    @Default(false) bool hiddenByBlock,
    @Default(0) int heartCount,
    @Default(false) bool isHeartedByMe,
    ReplyToDto? replyTo,
  }) = _ChatMessageDto;
  factory ChatMessageDto.fromJson(Map<String, dynamic> json) => _$ChatMessageDtoFromJson(json);
}

/// Response §2.4.
@Freezed(toStringOverride: false)
abstract class ChatMessagePageDto with _$ChatMessagePageDto {
  const factory ChatMessagePageDto({
    required List<ChatMessageDto> messages,
    required int latestSyncSeq,
    required bool hasMore,
  }) = _ChatMessagePageDto;
  factory ChatMessagePageDto.fromJson(Map<String, dynamic> json) => _$ChatMessagePageDtoFromJson(json);
}
