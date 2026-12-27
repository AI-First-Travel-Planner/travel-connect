// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assistant_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AssistantReplyRefDto _$AssistantReplyRefDtoFromJson(
  Map<String, dynamic> json,
) => _AssistantReplyRefDto(id: json['id'] as String);

Map<String, dynamic> _$AssistantReplyRefDtoToJson(
  _AssistantReplyRefDto instance,
) => <String, dynamic>{'id': instance.id};

_AssistantSendDto _$AssistantSendDtoFromJson(Map<String, dynamic> json) =>
    _AssistantSendDto(
      conversationId: json['conversationId'] as String,
      userMessageId: json['userMessageId'] as String,
      reply: AssistantReplyRefDto.fromJson(
        json['reply'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$AssistantSendDtoToJson(_AssistantSendDto instance) =>
    <String, dynamic>{
      'conversationId': instance.conversationId,
      'userMessageId': instance.userMessageId,
      'reply': instance.reply,
    };

_SuggestedPlaceDto _$SuggestedPlaceDtoFromJson(Map<String, dynamic> json) =>
    _SuggestedPlaceDto(
      id: json['id'] as String?,
      name: json['name'] as String?,
      type: json['type'] as String?,
    );

Map<String, dynamic> _$SuggestedPlaceDtoToJson(_SuggestedPlaceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': instance.type,
    };

_PlaceSuggestionDto _$PlaceSuggestionDtoFromJson(Map<String, dynamic> json) =>
    _PlaceSuggestionDto(
      place: json['place'] == null
          ? null
          : SuggestedPlaceDto.fromJson(json['place'] as Map<String, dynamic>),
      destinationName: json['destinationName'] as String?,
      reason: json['reason'] as String?,
    );

Map<String, dynamic> _$PlaceSuggestionDtoToJson(_PlaceSuggestionDto instance) =>
    <String, dynamic>{
      'place': instance.place,
      'destinationName': instance.destinationName,
      'reason': instance.reason,
    };

_AssistantMessageDto _$AssistantMessageDtoFromJson(Map<String, dynamic> json) =>
    _AssistantMessageDto(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      status: json['status'] as String,
      unsupportedReason: json['unsupportedReason'] as String?,
      text: json['text'] as String?,
      placeSuggestions:
          (json['placeSuggestions'] as List<dynamic>?)
              ?.map(
                (e) => PlaceSuggestionDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <PlaceSuggestionDto>[],
    );

Map<String, dynamic> _$AssistantMessageDtoToJson(
  _AssistantMessageDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'conversationId': instance.conversationId,
  'status': instance.status,
  'unsupportedReason': instance.unsupportedReason,
  'text': instance.text,
  'placeSuggestions': instance.placeSuggestions,
};
