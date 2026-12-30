import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/shared/community/data/dto/community_dto.dart';

part 'chat_dto.freezed.dart';
part 'chat_dto.g.dart';

// DTO của `chat-api.md` v0.1. Chỉ khai field app dùng; field khác json_serializable bỏ qua (rule 04).
// Có chữ của tin thì không sinh `toString`, để nội dung không vào nhật ký (§1.4).

/// `Conversation` §3.1.
@freezed
abstract class ConversationDto with _$ConversationDto {
  const factory ConversationDto({
    required String id,
    required String title,
    required List<ProfileSummaryDto> participants,
    required bool canSend,
  }) = _ConversationDto;
  factory ConversationDto.fromJson(Map<String, dynamic> json) => _$ConversationDtoFromJson(json);
}

/// `place` của `ChatMessage`, chỉ tên.
@freezed
abstract class ChatPlaceDto with _$ChatPlaceDto {
  const factory ChatPlaceDto({required String name}) = _ChatPlaceDto;
  factory ChatPlaceDto.fromJson(Map<String, dynamic> json) => _$ChatPlaceDtoFromJson(json);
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
