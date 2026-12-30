// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'itinerary_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItineraryDto _$ItineraryDtoFromJson(
  Map<String, dynamic> json,
) => _ItineraryDto(
  tripId: json['tripId'] as String,
  version: (json['version'] as num).toInt(),
  days:
      (json['days'] as List<dynamic>?)
          ?.map((e) => ItineraryDayDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ItineraryDayDto>[],
  lodgingOptions: (json['lodgingOptions'] as List<dynamic>?)
      ?.map((e) => LodgingOptionsDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  costEstimate: json['costEstimate'] == null
      ? null
      : CostEstimateDto.fromJson(json['costEstimate'] as Map<String, dynamic>),
  timezone: json['timezone'] as String?,
  mismatch: json['mismatch'] == null
      ? null
      : ItineraryMismatchDto.fromJson(json['mismatch'] as Map<String, dynamic>),
  unscheduledSuggestions:
      json['unscheduledSuggestions'] as List<dynamic>? ?? const <Object?>[],
);

Map<String, dynamic> _$ItineraryDtoToJson(
  _ItineraryDto instance,
) => <String, dynamic>{
  'tripId': instance.tripId,
  'version': instance.version,
  'days': instance.days.map((e) => e.toJson()).toList(),
  'lodgingOptions': instance.lodgingOptions?.map((e) => e.toJson()).toList(),
  'costEstimate': instance.costEstimate?.toJson(),
  'timezone': instance.timezone,
  'mismatch': instance.mismatch?.toJson(),
  'unscheduledSuggestions': instance.unscheduledSuggestions,
};

_ItineraryMismatchDto _$ItineraryMismatchDtoFromJson(
  Map<String, dynamic> json,
) =>
    _ItineraryMismatchDto(isMismatched: json['isMismatched'] as bool? ?? false);

Map<String, dynamic> _$ItineraryMismatchDtoToJson(
  _ItineraryMismatchDto instance,
) => <String, dynamic>{'isMismatched': instance.isMismatched};

_ItineraryDayDto _$ItineraryDayDtoFromJson(Map<String, dynamic> json) =>
    _ItineraryDayDto(
      date: json['date'] as String,
      dayIndex: (json['dayIndex'] as num).toInt(),
      destinationId: json['destinationId'] as String,
      activities:
          (json['activities'] as List<dynamic>?)
              ?.map((e) => ActivityDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ActivityDto>[],
      legs:
          (json['legs'] as List<dynamic>?)
              ?.map((e) => LegDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <LegDto>[],
      diningOptions: (json['diningOptions'] as List<dynamic>?)
          ?.map((e) => StayChoiceDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ItineraryDayDtoToJson(_ItineraryDayDto instance) =>
    <String, dynamic>{
      'date': instance.date,
      'dayIndex': instance.dayIndex,
      'destinationId': instance.destinationId,
      'activities': instance.activities.map((e) => e.toJson()).toList(),
      'legs': instance.legs.map((e) => e.toJson()).toList(),
      'diningOptions': instance.diningOptions?.map((e) => e.toJson()).toList(),
    };

_ActivityDto _$ActivityDtoFromJson(Map<String, dynamic> json) => _ActivityDto(
  id: json['id'] as String,
  version: (json['version'] as num?)?.toInt(),
  position: (json['position'] as num?)?.toInt(),
  kind: json['kind'] as String?,
  date: json['date'] as String,
  startTime: json['startTime'] as String,
  endTime: json['endTime'] as String,
  durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
  place: PlaceDto.fromJson(json['place'] as Map<String, dynamic>),
  isPinned: json['isPinned'] as bool,
  isManuallyEdited: json['isManuallyEdited'] as bool? ?? false,
  warnings:
      (json['warnings'] as List<dynamic>?)
          ?.map((e) => ActivityWarningDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ActivityWarningDto>[],
  backup: json['backup'] == null
      ? null
      : ActivityBackupDto.fromJson(json['backup'] as Map<String, dynamic>),
  note: json['note'] as String?,
  budgetVnd: (json['budgetVnd'] as num?)?.toInt(),
);

Map<String, dynamic> _$ActivityDtoToJson(_ActivityDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'version': instance.version,
      'position': instance.position,
      'kind': instance.kind,
      'date': instance.date,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
      'durationMinutes': instance.durationMinutes,
      'place': instance.place.toJson(),
      'isPinned': instance.isPinned,
      'isManuallyEdited': instance.isManuallyEdited,
      'warnings': instance.warnings.map((e) => e.toJson()).toList(),
      'backup': instance.backup?.toJson(),
      'note': instance.note,
      'budgetVnd': instance.budgetVnd,
    };

_ActivityBackupDto _$ActivityBackupDtoFromJson(Map<String, dynamic> json) =>
    _ActivityBackupDto(
      place: PlaceDto.fromJson(json['place'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ActivityBackupDtoToJson(_ActivityBackupDto instance) =>
    <String, dynamic>{'place': instance.place.toJson()};

_PlaceDto _$PlaceDtoFromJson(Map<String, dynamic> json) => _PlaceDto(
  id: json['id'] as String,
  origin: json['origin'] as String?,
  type: json['type'] as String?,
  name: json['name'] as String,
  destinationId: json['destinationId'] as String?,
  rating: (json['rating'] as num?)?.toDouble(),
  ratingCount: (json['ratingCount'] as num?)?.toInt(),
  openingHours: json['openingHours'] == null
      ? null
      : OpeningHoursDto.fromJson(json['openingHours'] as Map<String, dynamic>),
  price: json['price'] == null
      ? null
      : PriceDto.fromJson(json['price'] as Map<String, dynamic>),
  providerUrl: json['providerUrl'] as String?,
  visitDuration: json['visitDuration'] == null
      ? null
      : VisitDurationDto.fromJson(
          json['visitDuration'] as Map<String, dynamic>,
        ),
  address: json['address'] as String?,
  coordinates: json['coordinates'] == null
      ? null
      : PlaceCoordinatesDto.fromJson(
          json['coordinates'] as Map<String, dynamic>,
        ),
  coverPhoto: _coverPhotoOrNull(json['coverPhoto']),
);

Map<String, dynamic> _$PlaceDtoToJson(_PlaceDto instance) => <String, dynamic>{
  'id': instance.id,
  'origin': instance.origin,
  'type': instance.type,
  'name': instance.name,
  'destinationId': instance.destinationId,
  'rating': instance.rating,
  'ratingCount': instance.ratingCount,
  'openingHours': instance.openingHours?.toJson(),
  'price': instance.price?.toJson(),
  'providerUrl': instance.providerUrl,
  'visitDuration': instance.visitDuration?.toJson(),
  'address': instance.address,
  'coordinates': instance.coordinates?.toJson(),
};

_CoverPhotoDto _$CoverPhotoDtoFromJson(Map<String, dynamic> json) =>
    _CoverPhotoDto(
      url: json['url'] as String,
      width: (json['width'] as num).toInt(),
      height: (json['height'] as num).toInt(),
      author: json['author'] as String,
    );

Map<String, dynamic> _$CoverPhotoDtoToJson(_CoverPhotoDto instance) =>
    <String, dynamic>{
      'url': instance.url,
      'width': instance.width,
      'height': instance.height,
      'author': instance.author,
    };

_VisitDurationDto _$VisitDurationDtoFromJson(Map<String, dynamic> json) =>
    _VisitDurationDto(
      minutes: (json['minutes'] as num?)?.toInt(),
      status: json['status'] as String,
    );

Map<String, dynamic> _$VisitDurationDtoToJson(_VisitDurationDto instance) =>
    <String, dynamic>{'minutes': instance.minutes, 'status': instance.status};

_OpeningHoursDto _$OpeningHoursDtoFromJson(Map<String, dynamic> json) =>
    _OpeningHoursDto(
      status: json['status'] as String,
      weekly: (json['weekly'] as List<dynamic>?)
          ?.map((e) => OpeningDayDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      closedDates:
          (json['closedDates'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$OpeningHoursDtoToJson(_OpeningHoursDto instance) =>
    <String, dynamic>{
      'status': instance.status,
      'weekly': instance.weekly?.map((e) => e.toJson()).toList(),
      'closedDates': instance.closedDates,
    };

_OpeningDayDto _$OpeningDayDtoFromJson(Map<String, dynamic> json) =>
    _OpeningDayDto(
      dayOfWeek: (json['dayOfWeek'] as num).toInt(),
      isClosed: json['isClosed'] as bool,
      periods:
          (json['periods'] as List<dynamic>?)
              ?.map((e) => OpeningPeriodDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <OpeningPeriodDto>[],
    );

Map<String, dynamic> _$OpeningDayDtoToJson(_OpeningDayDto instance) =>
    <String, dynamic>{
      'dayOfWeek': instance.dayOfWeek,
      'isClosed': instance.isClosed,
      'periods': instance.periods.map((e) => e.toJson()).toList(),
    };

_OpeningPeriodDto _$OpeningPeriodDtoFromJson(Map<String, dynamic> json) =>
    _OpeningPeriodDto(
      open: json['open'] as String,
      close: json['close'] as String,
    );

Map<String, dynamic> _$OpeningPeriodDtoToJson(_OpeningPeriodDto instance) =>
    <String, dynamic>{'open': instance.open, 'close': instance.close};

_PriceDto _$PriceDtoFromJson(Map<String, dynamic> json) => _PriceDto(
  amountVnd: (json['amountVnd'] as num?)?.toInt(),
  status: json['status'] as String,
);

Map<String, dynamic> _$PriceDtoToJson(_PriceDto instance) => <String, dynamic>{
  'amountVnd': instance.amountVnd,
  'status': instance.status,
};

_ActivityWarningDto _$ActivityWarningDtoFromJson(Map<String, dynamic> json) =>
    _ActivityWarningDto(
      type: json['type'] as String,
      relatedActivityId: json['relatedActivityId'] as String?,
      suggestedStartTime: json['suggestedStartTime'] as String?,
    );

Map<String, dynamic> _$ActivityWarningDtoToJson(_ActivityWarningDto instance) =>
    <String, dynamic>{
      'type': instance.type,
      'relatedActivityId': instance.relatedActivityId,
      'suggestedStartTime': instance.suggestedStartTime,
    };

_LegDto _$LegDtoFromJson(Map<String, dynamic> json) => _LegDto(
  id: json['id'] as String,
  fromActivityId: json['fromActivityId'] as String?,
  toActivityId: json['toActivityId'] as String?,
  transportMode: json['transportMode'] as String?,
  scope: json['scope'] as String?,
  duration: json['duration'] == null
      ? null
      : LegDurationDto.fromJson(json['duration'] as Map<String, dynamic>),
  distance: json['distance'] == null
      ? null
      : LegDistanceDto.fromJson(json['distance'] as Map<String, dynamic>),
  cost: json['cost'] == null
      ? null
      : LegCostDto.fromJson(json['cost'] as Map<String, dynamic>),
  source: json['source'] == null
      ? null
      : LegSourceDto.fromJson(json['source'] as Map<String, dynamic>),
);

Map<String, dynamic> _$LegDtoToJson(_LegDto instance) => <String, dynamic>{
  'id': instance.id,
  'fromActivityId': instance.fromActivityId,
  'toActivityId': instance.toActivityId,
  'transportMode': instance.transportMode,
  'scope': instance.scope,
  'duration': instance.duration,
  'distance': instance.distance,
  'cost': instance.cost,
  'source': instance.source,
};

_LegDurationDto _$LegDurationDtoFromJson(Map<String, dynamic> json) =>
    _LegDurationDto(
      minutes: (json['minutes'] as num?)?.toInt(),
      status: json['status'] as String,
    );

Map<String, dynamic> _$LegDurationDtoToJson(_LegDurationDto instance) =>
    <String, dynamic>{'minutes': instance.minutes, 'status': instance.status};

_LegCostDto _$LegCostDtoFromJson(Map<String, dynamic> json) => _LegCostDto(
  amountVnd: (json['amountVnd'] as num?)?.toInt(),
  status: json['status'] as String,
);

Map<String, dynamic> _$LegCostDtoToJson(_LegCostDto instance) =>
    <String, dynamic>{
      'amountVnd': instance.amountVnd,
      'status': instance.status,
    };

_LegSourceDto _$LegSourceDtoFromJson(Map<String, dynamic> json) =>
    _LegSourceDto(isEstimate: json['isEstimate'] as bool? ?? false);

Map<String, dynamic> _$LegSourceDtoToJson(_LegSourceDto instance) =>
    <String, dynamic>{'isEstimate': instance.isEstimate};

_LegDistanceDto _$LegDistanceDtoFromJson(Map<String, dynamic> json) =>
    _LegDistanceDto(
      meters: (json['meters'] as num?)?.toInt(),
      status: json['status'] as String,
    );

Map<String, dynamic> _$LegDistanceDtoToJson(_LegDistanceDto instance) =>
    <String, dynamic>{'meters': instance.meters, 'status': instance.status};

_PlaceSearchResultDto _$PlaceSearchResultDtoFromJson(
  Map<String, dynamic> json,
) => _PlaceSearchResultDto(
  kind: json['kind'] as String,
  place: json['place'] == null
      ? null
      : PlaceDto.fromJson(json['place'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PlaceSearchResultDtoToJson(
  _PlaceSearchResultDto instance,
) => <String, dynamic>{
  'kind': instance.kind,
  'place': instance.place?.toJson(),
};
