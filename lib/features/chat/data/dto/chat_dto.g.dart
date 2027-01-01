// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConversationDto _$ConversationDtoFromJson(Map<String, dynamic> json) =>
    _ConversationDto(
      id: json['id'] as String,
      kind: json['kind'] as String,
      title: json['title'] as String,
      participants: (json['participants'] as List<dynamic>)
          .map((e) => ProfileSummaryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastMessage: json['lastMessage'] == null
          ? null
          : LastMessageDto.fromJson(
              json['lastMessage'] as Map<String, dynamic>,
            ),
      unreadCount: (json['unreadCount'] as num).toInt(),
      isMuted: json['isMuted'] as bool,
      canSend: json['canSend'] as bool,
    );

Map<String, dynamic> _$ConversationDtoToJson(_ConversationDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': instance.kind,
      'title': instance.title,
      'participants': instance.participants,
      'lastMessage': instance.lastMessage,
      'unreadCount': instance.unreadCount,
      'isMuted': instance.isMuted,
      'canSend': instance.canSend,
    };

_LastMessageDto _$LastMessageDtoFromJson(Map<String, dynamic> json) =>
    _LastMessageDto(
      preview: json['preview'] as String,
      isMine: json['isMine'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$LastMessageDtoToJson(_LastMessageDto instance) =>
    <String, dynamic>{
      'preview': instance.preview,
      'isMine': instance.isMine,
      'createdAt': instance.createdAt.toIso8601String(),
    };

_MessageHitDto _$MessageHitDtoFromJson(Map<String, dynamic> json) =>
    _MessageHitDto(
      conversationId: json['conversationId'] as String,
      conversationTitle: json['conversationTitle'] as String,
      messageId: json['messageId'] as String,
      preview: json['preview'] as String,
      isMine: json['isMine'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$MessageHitDtoToJson(_MessageHitDto instance) =>
    <String, dynamic>{
      'conversationId': instance.conversationId,
      'conversationTitle': instance.conversationTitle,
      'messageId': instance.messageId,
      'preview': instance.preview,
      'isMine': instance.isMine,
      'createdAt': instance.createdAt.toIso8601String(),
    };

_ChatSearchDto _$ChatSearchDtoFromJson(Map<String, dynamic> json) =>
    _ChatSearchDto(
      conversations: (json['conversations'] as List<dynamic>)
          .map((e) => ConversationDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      messages: (json['messages'] as List<dynamic>)
          .map((e) => MessageHitDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ChatSearchDtoToJson(_ChatSearchDto instance) =>
    <String, dynamic>{
      'conversations': instance.conversations,
      'messages': instance.messages,
    };

_ShareResultsDto _$ShareResultsDtoFromJson(Map<String, dynamic> json) =>
    _ShareResultsDto(
      results: (json['results'] as List<dynamic>)
          .map((e) => ShareResultDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ShareResultsDtoToJson(_ShareResultsDto instance) =>
    <String, dynamic>{'results': instance.results};

_ShareResultDto _$ShareResultDtoFromJson(Map<String, dynamic> json) =>
    _ShareResultDto(
      accountId: json['accountId'] as String,
      isSent: json['isSent'] as bool,
    );

Map<String, dynamic> _$ShareResultDtoToJson(_ShareResultDto instance) =>
    <String, dynamic>{
      'accountId': instance.accountId,
      'isSent': instance.isSent,
    };

_ChatPlaceDto _$ChatPlaceDtoFromJson(Map<String, dynamic> json) =>
    _ChatPlaceDto(name: json['name'] as String);

Map<String, dynamic> _$ChatPlaceDtoToJson(_ChatPlaceDto instance) =>
    <String, dynamic>{'name': instance.name};

_ReplyToDto _$ReplyToDtoFromJson(Map<String, dynamic> json) => _ReplyToDto(
  messageId: json['messageId'] as String,
  preview: json['preview'] as String,
  senderId: json['senderId'] as String?,
  isMine: json['isMine'] as bool,
  recalled: json['recalled'] as bool,
);

Map<String, dynamic> _$ReplyToDtoToJson(_ReplyToDto instance) =>
    <String, dynamic>{
      'messageId': instance.messageId,
      'preview': instance.preview,
      'senderId': instance.senderId,
      'isMine': instance.isMine,
      'recalled': instance.recalled,
    };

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
      sender: json['sender'] == null
          ? null
          : ProfileSummaryDto.fromJson(json['sender'] as Map<String, dynamic>),
      hiddenByBlock: json['hiddenByBlock'] as bool? ?? false,
      heartCount: (json['heartCount'] as num?)?.toInt() ?? 0,
      isHeartedByMe: json['isHeartedByMe'] as bool? ?? false,
      replyTo: json['replyTo'] == null
          ? null
          : ReplyToDto.fromJson(json['replyTo'] as Map<String, dynamic>),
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
      'sender': instance.sender,
      'hiddenByBlock': instance.hiddenByBlock,
      'heartCount': instance.heartCount,
      'isHeartedByMe': instance.isHeartedByMe,
      'replyTo': instance.replyTo,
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
