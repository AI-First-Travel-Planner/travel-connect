// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlaceDto _$PlaceDtoFromJson(Map<String, dynamic> json) => _PlaceDto(
  id: json['id'] as String,
  type: json['type'] as String,
  name: json['name'] as String,
  address: json['address'] as String?,
  category: json['category'] as String?,
  diningCategory: json['diningCategory'] as String?,
  coordinates: json['coordinates'] == null
      ? null
      : CoordinatesDto.fromJson(json['coordinates'] as Map<String, dynamic>),
  dishes: (json['dishes'] as List<dynamic>?)?.map((e) => e as String).toList(),
  openingHours: OpeningHoursDto.fromJson(json['openingHours'] as Map<String, dynamic>),
  visitDuration: VisitDurationDto.fromJson(json['visitDuration'] as Map<String, dynamic>),
  price: PriceDto.fromJson(json['price'] as Map<String, dynamic>),
  rating: (json['rating'] as num?)?.toDouble(),
  ratingCount: (json['ratingCount'] as num?)?.toInt(),
  updatedAt: json['updatedAt'] as String?,
  coverPhoto: _photoOrNull(json['coverPhoto']),
  providerUrl: json['providerUrl'] as String?,
);

Map<String, dynamic> _$PlaceDtoToJson(_PlaceDto instance) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'name': instance.name,
  'address': instance.address,
  'category': instance.category,
  'diningCategory': instance.diningCategory,
  'coordinates': instance.coordinates,
  'dishes': instance.dishes,
  'openingHours': instance.openingHours,
  'visitDuration': instance.visitDuration,
  'price': instance.price,
  'rating': instance.rating,
  'ratingCount': instance.ratingCount,
  'updatedAt': instance.updatedAt,
  'coverPhoto': instance.coverPhoto,
  'providerUrl': instance.providerUrl,
};

_PhotoDto _$PhotoDtoFromJson(Map<String, dynamic> json) => _PhotoDto(
  url: json['url'] as String,
  width: (json['width'] as num).toInt(),
  height: (json['height'] as num).toInt(),
  author: json['author'] as String,
  license: json['license'] as String?,
  licenseUrl: json['licenseUrl'] as String?,
  sourceUrl: json['sourceUrl'] as String?,
);

Map<String, dynamic> _$PhotoDtoToJson(_PhotoDto instance) => <String, dynamic>{
  'url': instance.url,
  'width': instance.width,
  'height': instance.height,
  'author': instance.author,
  'license': instance.license,
  'licenseUrl': instance.licenseUrl,
  'sourceUrl': instance.sourceUrl,
};

_CoordinatesDto _$CoordinatesDtoFromJson(Map<String, dynamic> json) =>
    _CoordinatesDto(lat: (json['lat'] as num).toDouble(), lng: (json['lng'] as num).toDouble());

Map<String, dynamic> _$CoordinatesDtoToJson(_CoordinatesDto instance) => <String, dynamic>{
  'lat': instance.lat,
  'lng': instance.lng,
};

_OpeningHoursDto _$OpeningHoursDtoFromJson(Map<String, dynamic> json) => _OpeningHoursDto(
  status: json['status'] as String,
  weekly: (json['weekly'] as List<dynamic>?)?.map((e) => DayHoursDto.fromJson(e as Map<String, dynamic>)).toList(),
  closedDates: (json['closedDates'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
);

Map<String, dynamic> _$OpeningHoursDtoToJson(_OpeningHoursDto instance) => <String, dynamic>{
  'status': instance.status,
  'weekly': instance.weekly,
  'closedDates': instance.closedDates,
};

_DayHoursDto _$DayHoursDtoFromJson(Map<String, dynamic> json) => _DayHoursDto(
  dayOfWeek: (json['dayOfWeek'] as num).toInt(),
  isClosed: json['isClosed'] as bool,
  periods:
      (json['periods'] as List<dynamic>?)?.map((e) => PeriodDto.fromJson(e as Map<String, dynamic>)).toList() ??
      const <PeriodDto>[],
);

Map<String, dynamic> _$DayHoursDtoToJson(_DayHoursDto instance) => <String, dynamic>{
  'dayOfWeek': instance.dayOfWeek,
  'isClosed': instance.isClosed,
  'periods': instance.periods,
};

_PeriodDto _$PeriodDtoFromJson(Map<String, dynamic> json) =>
    _PeriodDto(open: json['open'] as String, close: json['close'] as String);

Map<String, dynamic> _$PeriodDtoToJson(_PeriodDto instance) => <String, dynamic>{
  'open': instance.open,
  'close': instance.close,
};

_VisitDurationDto _$VisitDurationDtoFromJson(Map<String, dynamic> json) => _VisitDurationDto(
  minutes: (json['minutes'] as num?)?.toInt(),
  status: json['status'] as String,
  source: json['source'] as String?,
);

Map<String, dynamic> _$VisitDurationDtoToJson(_VisitDurationDto instance) => <String, dynamic>{
  'minutes': instance.minutes,
  'status': instance.status,
  'source': instance.source,
};

_PriceDto _$PriceDtoFromJson(Map<String, dynamic> json) => _PriceDto(
  amountVnd: (json['amountVnd'] as num?)?.toInt(),
  status: json['status'] as String,
  unit: json['unit'] as String,
  updatedAt: json['updatedAt'] as String?,
);

Map<String, dynamic> _$PriceDtoToJson(_PriceDto instance) => <String, dynamic>{
  'amountVnd': instance.amountVnd,
  'status': instance.status,
  'unit': instance.unit,
  'updatedAt': instance.updatedAt,
};

_IntroductionDto _$IntroductionDtoFromJson(Map<String, dynamic> json) =>
    _IntroductionDto(text: json['text'] as String, sourceUrl: json['sourceUrl'] as String?);

Map<String, dynamic> _$IntroductionDtoToJson(_IntroductionDto instance) => <String, dynamic>{
  'text': instance.text,
  'sourceUrl': instance.sourceUrl,
};

_PlaceDetailDto _$PlaceDetailDtoFromJson(Map<String, dynamic> json) => _PlaceDetailDto(
  place: PlaceDto.fromJson(json['place'] as Map<String, dynamic>),
  introduction: json['introduction'] == null
      ? null
      : IntroductionDto.fromJson(json['introduction'] as Map<String, dynamic>),
  phone: json['phone'] as String?,
  photos: json['photos'] == null ? const <PhotoDto>[] : _photoList(json['photos']),
);

Map<String, dynamic> _$PlaceDetailDtoToJson(_PlaceDetailDto instance) => <String, dynamic>{
  'place': instance.place,
  'introduction': instance.introduction,
  'phone': instance.phone,
  'photos': instance.photos,
};

_NearbyPlaceDto _$NearbyPlaceDtoFromJson(Map<String, dynamic> json) => _NearbyPlaceDto(
  place: PlaceDto.fromJson(json['place'] as Map<String, dynamic>),
  distanceMeters: (json['distanceMeters'] as num).toInt(),
);

Map<String, dynamic> _$NearbyPlaceDtoToJson(_NearbyPlaceDto instance) => <String, dynamic>{
  'place': instance.place,
  'distanceMeters': instance.distanceMeters,
};
