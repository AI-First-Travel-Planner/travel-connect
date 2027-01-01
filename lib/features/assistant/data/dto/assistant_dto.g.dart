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
      coverPhoto: json['coverPhoto'],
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
      role: json['role'] as String?,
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
      proposal: json['proposal'],
      tripDraft: json['tripDraft'],
    );

Map<String, dynamic> _$AssistantMessageDtoToJson(
  _AssistantMessageDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'conversationId': instance.conversationId,
  'role': instance.role,
  'status': instance.status,
  'unsupportedReason': instance.unsupportedReason,
  'text': instance.text,
  'placeSuggestions': instance.placeSuggestions,
  'proposal': instance.proposal,
  'tripDraft': instance.tripDraft,
};

_AssistantHistoryDto _$AssistantHistoryDtoFromJson(Map<String, dynamic> json) =>
    _AssistantHistoryDto(
      conversationId: json['conversationId'] as String?,
      greeting: json['greeting'] as String?,
      messages: (json['messages'] as List<dynamic>)
          .map((e) => AssistantMessageDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      hasMore: json['hasMore'] as bool? ?? false,
    );

Map<String, dynamic> _$AssistantHistoryDtoToJson(
  _AssistantHistoryDto instance,
) => <String, dynamic>{
  'conversationId': instance.conversationId,
  'greeting': instance.greeting,
  'messages': instance.messages,
  'hasMore': instance.hasMore,
};

_PlannedDestinationDto _$PlannedDestinationDtoFromJson(
  Map<String, dynamic> json,
) => _PlannedDestinationDto(
  id: json['id'] as String?,
  name: json['name'] as String?,
);

Map<String, dynamic> _$PlannedDestinationDtoToJson(
  _PlannedDestinationDto instance,
) => <String, dynamic>{'id': instance.id, 'name': instance.name};

_TripDraftDto _$TripDraftDtoFromJson(Map<String, dynamic> json) =>
    _TripDraftDto(
      destinations: (json['destinations'] as List<dynamic>?)
          ?.map(
            (e) => PlannedDestinationDto.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      budgetVnd: (json['budgetVnd'] as num?)?.toInt(),
      departureTime: json['departureTime'] as String?,
      returnTime: json['returnTime'] as String?,
      travelerCount: (json['travelerCount'] as num?)?.toInt(),
      interests: (json['interests'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      preferredTransport: json['preferredTransport'] as String?,
      intercityTransport: json['intercityTransport'] as String?,
      isReady: json['isReady'] as bool?,
    );

Map<String, dynamic> _$TripDraftDtoToJson(_TripDraftDto instance) =>
    <String, dynamic>{
      'destinations': instance.destinations,
      'startDate': instance.startDate,
      'endDate': instance.endDate,
      'budgetVnd': instance.budgetVnd,
      'departureTime': instance.departureTime,
      'returnTime': instance.returnTime,
      'travelerCount': instance.travelerCount,
      'interests': instance.interests,
      'preferredTransport': instance.preferredTransport,
      'intercityTransport': instance.intercityTransport,
      'isReady': instance.isReady,
    };

_ProposalPointDto _$ProposalPointDtoFromJson(Map<String, dynamic> json) =>
    _ProposalPointDto(
      date: json['date'] as String?,
      startTime: json['startTime'] as String?,
      endTime: json['endTime'] as String?,
      placeId: json['placeId'] as String?,
      placeName: json['placeName'] as String?,
      meal: json['meal'] as String?,
    );

Map<String, dynamic> _$ProposalPointDtoToJson(_ProposalPointDto instance) =>
    <String, dynamic>{
      'date': instance.date,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
      'placeId': instance.placeId,
      'placeName': instance.placeName,
      'meal': instance.meal,
    };

_ProposalChangeDto _$ProposalChangeDtoFromJson(Map<String, dynamic> json) =>
    _ProposalChangeDto(
      kind: json['kind'] as String?,
      activityId: json['activityId'] as String?,
      before: json['before'] == null
          ? null
          : ProposalPointDto.fromJson(json['before'] as Map<String, dynamic>),
      after: json['after'] == null
          ? null
          : ProposalPointDto.fromJson(json['after'] as Map<String, dynamic>),
      openingHoursUnknown: json['openingHoursUnknown'] as bool?,
    );

Map<String, dynamic> _$ProposalChangeDtoToJson(_ProposalChangeDto instance) =>
    <String, dynamic>{
      'kind': instance.kind,
      'activityId': instance.activityId,
      'before': instance.before,
      'after': instance.after,
      'openingHoursUnknown': instance.openingHoursUnknown,
    };

_ProposalActivityDto _$ProposalActivityDtoFromJson(Map<String, dynamic> json) =>
    _ProposalActivityDto(
      id: json['id'] as String?,
      placeId: json['placeId'] as String?,
      startTime: json['startTime'] as String?,
      endTime: json['endTime'] as String?,
      isPinned: json['isPinned'] as bool?,
    );

Map<String, dynamic> _$ProposalActivityDtoToJson(
  _ProposalActivityDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'placeId': instance.placeId,
  'startTime': instance.startTime,
  'endTime': instance.endTime,
  'isPinned': instance.isPinned,
};

_ProposalMealDto _$ProposalMealDtoFromJson(Map<String, dynamic> json) =>
    _ProposalMealDto(
      meal: json['meal'] as String?,
      selectedPlaceIds: (json['selectedPlaceIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      alternativePlaceIds: (json['alternativePlaceIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$ProposalMealDtoToJson(_ProposalMealDto instance) =>
    <String, dynamic>{
      'meal': instance.meal,
      'selectedPlaceIds': instance.selectedPlaceIds,
      'alternativePlaceIds': instance.alternativePlaceIds,
    };

_ProposalDayDto _$ProposalDayDtoFromJson(Map<String, dynamic> json) =>
    _ProposalDayDto(
      date: json['date'] as String?,
      activities: (json['activities'] as List<dynamic>?)
          ?.map((e) => ProposalActivityDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      meals: (json['meals'] as List<dynamic>?)
          ?.map((e) => ProposalMealDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ProposalDayDtoToJson(_ProposalDayDto instance) =>
    <String, dynamic>{
      'date': instance.date,
      'activities': instance.activities,
      'meals': instance.meals,
    };

_ProposalLodgingDto _$ProposalLodgingDtoFromJson(Map<String, dynamic> json) =>
    _ProposalLodgingDto(
      destinationId: json['destinationId'] as String?,
      placeIds: (json['placeIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$ProposalLodgingDtoToJson(_ProposalLodgingDto instance) =>
    <String, dynamic>{
      'destinationId': instance.destinationId,
      'placeIds': instance.placeIds,
    };

_ProposalCostDto _$ProposalCostDtoFromJson(Map<String, dynamic> json) =>
    _ProposalCostDto(
      beforeVnd: (json['beforeVnd'] as num?)?.toInt(),
      afterVnd: (json['afterVnd'] as num?)?.toInt(),
      differenceVnd: (json['differenceVnd'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ProposalCostDtoToJson(_ProposalCostDto instance) =>
    <String, dynamic>{
      'beforeVnd': instance.beforeVnd,
      'afterVnd': instance.afterVnd,
      'differenceVnd': instance.differenceVnd,
    };

_ChangeProposalDto _$ChangeProposalDtoFromJson(Map<String, dynamic> json) =>
    _ChangeProposalDto(
      baseVersion: (json['baseVersion'] as num?)?.toInt(),
      expiresAt: json['expiresAt'] as String?,
      isExpired: json['isExpired'] as bool?,
      changes: (json['changes'] as List<dynamic>?)
          ?.map((e) => ProposalChangeDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      days: (json['days'] as List<dynamic>?)
          ?.map((e) => ProposalDayDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      lodgingOptions: (json['lodgingOptions'] as List<dynamic>?)
          ?.map((e) => ProposalLodgingDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      cost: json['cost'] == null
          ? null
          : ProposalCostDto.fromJson(json['cost'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ChangeProposalDtoToJson(_ChangeProposalDto instance) =>
    <String, dynamic>{
      'baseVersion': instance.baseVersion,
      'expiresAt': instance.expiresAt,
      'isExpired': instance.isExpired,
      'changes': instance.changes,
      'days': instance.days,
      'lodgingOptions': instance.lodgingOptions,
      'cost': instance.cost,
    };
