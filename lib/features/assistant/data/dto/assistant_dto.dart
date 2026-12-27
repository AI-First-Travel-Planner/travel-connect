import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/assistant.dart';

part 'assistant_dto.freezed.dart';
part 'assistant_dto.g.dart';

// DTO của `assistant-api.md` v0.2 §2.1, §3.1. Chỉ khai field app đọc; field lạ bị bỏ qua (rule 04).
// `quota`, `role`, `createdAt`, `completedAt`, `proposal` không khai (TASK-121 §5). `status`, `type` giữ chuỗi để
// giá trị lạ không làm hỏng cả câu trả lời. Thẻ nơi đi đọc phòng thủ: thiếu `place.id` hoặc `place.name` thì bỏ thẻ.

@freezed
abstract class AssistantReplyRefDto with _$AssistantReplyRefDto {
  const factory AssistantReplyRefDto({required String id}) = _AssistantReplyRefDto;
  factory AssistantReplyRefDto.fromJson(Map<String, dynamic> json) => _$AssistantReplyRefDtoFromJson(json);
}

@freezed
abstract class AssistantSendDto with _$AssistantSendDto {
  const factory AssistantSendDto({
    required String conversationId,
    required String userMessageId,
    required AssistantReplyRefDto reply,
  }) = _AssistantSendDto;
  factory AssistantSendDto.fromJson(Map<String, dynamic> json) => _$AssistantSendDtoFromJson(json);
}

@freezed
abstract class SuggestedPlaceDto with _$SuggestedPlaceDto {
  const factory SuggestedPlaceDto({String? id, String? name, String? type}) = _SuggestedPlaceDto;
  factory SuggestedPlaceDto.fromJson(Map<String, dynamic> json) => _$SuggestedPlaceDtoFromJson(json);
}

@freezed
abstract class PlaceSuggestionDto with _$PlaceSuggestionDto {
  const factory PlaceSuggestionDto({SuggestedPlaceDto? place, String? destinationName, String? reason}) =
      _PlaceSuggestionDto;
  factory PlaceSuggestionDto.fromJson(Map<String, dynamic> json) => _$PlaceSuggestionDtoFromJson(json);
}

@freezed
abstract class AssistantMessageDto with _$AssistantMessageDto {
  const factory AssistantMessageDto({
    required String id,
    required String conversationId,
    required String status,
    String? unsupportedReason,
    String? text,
    @Default(<PlaceSuggestionDto>[]) List<PlaceSuggestionDto> placeSuggestions,
  }) = _AssistantMessageDto;
  factory AssistantMessageDto.fromJson(Map<String, dynamic> json) => _$AssistantMessageDtoFromJson(json);
}

extension AssistantSendDtoMapper on AssistantSendDto {
  AssistantSendReceipt toDomain() =>
      AssistantSendReceipt(conversationId: conversationId, userMessageId: userMessageId, replyId: reply.id);
}

extension AssistantMessageDtoMapper on AssistantMessageDto {
  AssistantReply toDomain() => AssistantReply(
    id: id,
    conversationId: conversationId,
    status: AssistantReplyStatus.parse(status),
    unsupportedReason: unsupportedReason,
    text: text,
    placeSuggestions: [
      for (final s in placeSuggestions)
        if (s.place case SuggestedPlaceDto(id: final id?, name: final name?) when id.isNotEmpty && name.isNotEmpty)
          AssistantPlaceSuggestion(
            placeId: id,
            name: name,
            type: SuggestedPlaceType.parse(s.place?.type),
            reason: s.reason ?? '',
            destinationName: s.destinationName,
          ),
    ],
  );
}
