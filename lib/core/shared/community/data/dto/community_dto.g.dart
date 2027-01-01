// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'community_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MediaRefDto _$MediaRefDtoFromJson(Map<String, dynamic> json) => _MediaRefDto(
  mediaId: json['mediaId'] as String?,
  url: json['url'] as String?,
  thumbUrl: json['thumbUrl'] as String?,
);

Map<String, dynamic> _$MediaRefDtoToJson(_MediaRefDto instance) =>
    <String, dynamic>{
      'mediaId': instance.mediaId,
      'url': instance.url,
      'thumbUrl': instance.thumbUrl,
    };

_ProfileSummaryDto _$ProfileSummaryDtoFromJson(Map<String, dynamic> json) =>
    _ProfileSummaryDto(
      accountId: json['accountId'] as String,
      displayName: json['displayName'] as String?,
      username: json['username'] as String?,
      avatar: json['avatar'] == null
          ? null
          : MediaRefDto.fromJson(json['avatar'] as Map<String, dynamic>),
      isFollowing: json['isFollowing'] as bool? ?? false,
    );

Map<String, dynamic> _$ProfileSummaryDtoToJson(_ProfileSummaryDto instance) =>
    <String, dynamic>{
      'accountId': instance.accountId,
      'displayName': instance.displayName,
      'username': instance.username,
      'avatar': instance.avatar,
      'isFollowing': instance.isFollowing,
    };

_DestinationDto _$DestinationDtoFromJson(Map<String, dynamic> json) =>
    _DestinationDto(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$DestinationDtoToJson(_DestinationDto instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

_CostDto _$CostDtoFromJson(Map<String, dynamic> json) => _CostDto(
  totalVnd: (json['totalVnd'] as num?)?.toInt(),
  isIncomplete: json['isIncomplete'] as bool? ?? false,
);

Map<String, dynamic> _$CostDtoToJson(_CostDto instance) => <String, dynamic>{
  'totalVnd': instance.totalVnd,
  'isIncomplete': instance.isIncomplete,
};

_StopCountDto _$StopCountDtoFromJson(Map<String, dynamic> json) =>
    _StopCountDto(
      type: json['type'] as String,
      count: (json['count'] as num).toInt(),
    );

Map<String, dynamic> _$StopCountDtoToJson(_StopCountDto instance) =>
    <String, dynamic>{'type': instance.type, 'count': instance.count};

_SharedTripSummaryDto _$SharedTripSummaryDtoFromJson(
  Map<String, dynamic> json,
) => _SharedTripSummaryDto(
  id: json['id'] as String,
  author: ProfileSummaryDto.fromJson(json['author'] as Map<String, dynamic>),
  isMine: json['isMine'] as bool? ?? false,
  caption: json['caption'] as String?,
  destinations:
      (json['destinations'] as List<dynamic>?)
          ?.map((e) => DestinationDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DestinationDto>[],
  dayCount: (json['dayCount'] as num).toInt(),
  activityCount: (json['activityCount'] as num).toInt(),
  travelerCount: (json['travelerCount'] as num?)?.toInt(),
  startDate: json['startDate'] as String?,
  endDate: json['endDate'] as String?,
  costEstimate: json['costEstimate'] == null
      ? null
      : CostDto.fromJson(json['costEstimate'] as Map<String, dynamic>),
  stopCountsByType:
      (json['stopCountsByType'] as List<dynamic>?)
          ?.map((e) => StopCountDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <StopCountDto>[],
  likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
  commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
  isLiked: json['isLiked'] as bool? ?? false,
  isSaved: json['isSaved'] as bool? ?? false,
  copiedTripId: json['copiedTripId'] as String?,
  publishedAt: json['publishedAt'] == null
      ? null
      : DateTime.parse(json['publishedAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$SharedTripSummaryDtoToJson(
  _SharedTripSummaryDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'author': instance.author,
  'isMine': instance.isMine,
  'caption': instance.caption,
  'destinations': instance.destinations,
  'dayCount': instance.dayCount,
  'activityCount': instance.activityCount,
  'travelerCount': instance.travelerCount,
  'startDate': instance.startDate,
  'endDate': instance.endDate,
  'costEstimate': instance.costEstimate,
  'stopCountsByType': instance.stopCountsByType,
  'likeCount': instance.likeCount,
  'commentCount': instance.commentCount,
  'isLiked': instance.isLiked,
  'isSaved': instance.isSaved,
  'copiedTripId': instance.copiedTripId,
  'publishedAt': instance.publishedAt?.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};

_CheckInPlaceDto _$CheckInPlaceDtoFromJson(Map<String, dynamic> json) =>
    _CheckInPlaceDto(
      placeId: json['placeId'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      address: json['address'] as String?,
      destinationName: json['destinationName'] as String?,
    );

Map<String, dynamic> _$CheckInPlaceDtoToJson(_CheckInPlaceDto instance) =>
    <String, dynamic>{
      'placeId': instance.placeId,
      'name': instance.name,
      'type': instance.type,
      'address': instance.address,
      'destinationName': instance.destinationName,
    };

_FourRatingsDto _$FourRatingsDtoFromJson(Map<String, dynamic> json) =>
    _FourRatingsDto(
      food: (json['food'] as num?)?.toInt(),
      price: (json['price'] as num?)?.toInt(),
      space: (json['space'] as num?)?.toInt(),
      service: (json['service'] as num?)?.toInt(),
    );

Map<String, dynamic> _$FourRatingsDtoToJson(_FourRatingsDto instance) =>
    <String, dynamic>{
      'food': instance.food,
      'price': instance.price,
      'space': instance.space,
      'service': instance.service,
    };

_CheckInDto _$CheckInDtoFromJson(Map<String, dynamic> json) => _CheckInDto(
  id: json['id'] as String,
  author: ProfileSummaryDto.fromJson(json['author'] as Map<String, dynamic>),
  isMine: json['isMine'] as bool,
  place: CheckInPlaceDto.fromJson(json['place'] as Map<String, dynamic>),
  photos: (json['photos'] as List<dynamic>)
      .map((e) => MediaRefDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  story: json['story'] as String?,
  ratings: json['ratings'] == null
      ? null
      : FourRatingsDto.fromJson(json['ratings'] as Map<String, dynamic>),
  costVnd: (json['costVnd'] as num?)?.toInt(),
  visibility: json['visibility'] as String,
  isVerified: json['isVerified'] as bool,
  visitedOn: DateTime.parse(json['visitedOn'] as String),
  likeCount: (json['likeCount'] as num).toInt(),
  commentCount: (json['commentCount'] as num).toInt(),
  isLiked: json['isLiked'] as bool,
  isSaved: json['isSaved'] as bool,
  version: (json['version'] as num).toInt(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  tripId: json['tripId'] as String?,
);

Map<String, dynamic> _$CheckInDtoToJson(_CheckInDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'author': instance.author,
      'isMine': instance.isMine,
      'place': instance.place,
      'photos': instance.photos,
      'story': instance.story,
      'ratings': instance.ratings,
      'costVnd': instance.costVnd,
      'visibility': instance.visibility,
      'isVerified': instance.isVerified,
      'visitedOn': instance.visitedOn.toIso8601String(),
      'likeCount': instance.likeCount,
      'commentCount': instance.commentCount,
      'isLiked': instance.isLiked,
      'isSaved': instance.isSaved,
      'version': instance.version,
      'createdAt': instance.createdAt.toIso8601String(),
      'tripId': instance.tripId,
    };

_SharedPlaceDto _$SharedPlaceDtoFromJson(Map<String, dynamic> json) =>
    _SharedPlaceDto(
      id: json['id'] as String,
      name: json['name'] as String?,
      type: json['type'] as String?,
      category: json['category'] as String?,
      coordinates: json['coordinates'],
      address: json['address'],
      rating: json['rating'],
      ratingCount: json['ratingCount'],
      coverPhoto: coverPhotoUrl(json['coverPhoto']),
    );

Map<String, dynamic> _$SharedPlaceDtoToJson(_SharedPlaceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': instance.type,
      'category': instance.category,
      'coordinates': instance.coordinates,
      'address': instance.address,
      'rating': instance.rating,
      'ratingCount': instance.ratingCount,
    };

_SharedActivityDto _$SharedActivityDtoFromJson(Map<String, dynamic> json) =>
    _SharedActivityDto(
      place: SharedPlaceDto.fromJson(json['place'] as Map<String, dynamic>),
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String?,
    );

Map<String, dynamic> _$SharedActivityDtoToJson(_SharedActivityDto instance) =>
    <String, dynamic>{
      'place': instance.place,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
    };

_SharedDayDto _$SharedDayDtoFromJson(Map<String, dynamic> json) =>
    _SharedDayDto(
      date: json['date'] as String?,
      destinationId: json['destinationId'],
      activities:
          (json['activities'] as List<dynamic>?)
              ?.map(
                (e) => SharedActivityDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <SharedActivityDto>[],
    );

Map<String, dynamic> _$SharedDayDtoToJson(_SharedDayDto instance) =>
    <String, dynamic>{
      'date': instance.date,
      'destinationId': instance.destinationId,
      'activities': instance.activities,
    };

_SharedItineraryDto _$SharedItineraryDtoFromJson(Map<String, dynamic> json) =>
    _SharedItineraryDto(
      days:
          (json['days'] as List<dynamic>?)
              ?.map((e) => SharedDayDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <SharedDayDto>[],
    );

Map<String, dynamic> _$SharedItineraryDtoToJson(_SharedItineraryDto instance) =>
    <String, dynamic>{'days': instance.days};
