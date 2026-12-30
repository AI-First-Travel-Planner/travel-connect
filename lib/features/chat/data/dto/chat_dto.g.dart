// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConversationDto _$ConversationDtoFromJson(Map<String, dynamic> json) =>
    _ConversationDto(
      id: json['id'] as String,
      title: json['title'] as String,
      participants: (json['participants'] as List<dynamic>)
          .map((e) => ProfileSummaryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      canSend: json['canSend'] as bool,
    );

Map<String, dynamic> _$ConversationDtoToJson(_ConversationDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'participants': instance.participants,
      'canSend': instance.canSend,
    };

_ChatPlaceDto _$ChatPlaceDtoFromJson(Map<String, dynamic> json) =>
    _ChatPlaceDto(name: json['name'] as String);

Map<String, dynamic> _$ChatPlaceDtoToJson(_ChatPlaceDto instance) =>
    <String, dynamic>{'name': instance.name};

_ChatMessageDto _$ChatMessageDtoFromJson(Map<String, dynamic> json) =>
    _ChatMessageDto(
      id: json['id'] as String,
      clientMessageId: json['clientMessageId'] as String?,
      seq: (json['seq'] as num).toInt(),
      syncSeq: (json['syncSeq'] as num).toInt(),
      kind: json['kind'] as String,
      isMine: json['isMine'] as bool,
      text: json['text'] as String?,
      place: json['place'] == null
          ? null
          : ChatPlaceDto.fromJson(json['place'] as Map<String, dynamic>),
      recalled: json['recalled'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$ChatMessageDtoToJson(_ChatMessageDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'clientMessageId': instance.clientMessageId,
      'seq': instance.seq,
      'syncSeq': instance.syncSeq,
      'kind': instance.kind,
      'isMine': instance.isMine,
      'text': instance.text,
      'place': instance.place,
      'recalled': instance.recalled,
      'createdAt': instance.createdAt.toIso8601String(),
    };

_ChatMessagePageDto _$ChatMessagePageDtoFromJson(Map<String, dynamic> json) =>
    _ChatMessagePageDto(
      messages: (json['messages'] as List<dynamic>)
          .map((e) => ChatMessageDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      latestSyncSeq: (json['latestSyncSeq'] as num).toInt(),
      hasMore: json['hasMore'] as bool,
    );

Map<String, dynamic> _$ChatMessagePageDtoToJson(_ChatMessagePageDto instance) =>
    <String, dynamic>{
      'messages': instance.messages,
      'latestSyncSeq': instance.latestSyncSeq,
      'hasMore': instance.hasMore,
    };
