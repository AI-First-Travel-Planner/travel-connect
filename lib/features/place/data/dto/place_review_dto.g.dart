// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_review_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlaceReviewDto _$PlaceReviewDtoFromJson(Map<String, dynamic> json) =>
    _PlaceReviewDto(
      id: json['id'] as String,
      author: ProfileSummaryDto.fromJson(
        json['author'] as Map<String, dynamic>,
      ),
      stars: (json['stars'] as num).toInt(),
      content: json['content'] as String?,
      isMine: json['isMine'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$PlaceReviewDtoToJson(_PlaceReviewDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'author': instance.author,
      'stars': instance.stars,
      'content': instance.content,
      'isMine': instance.isMine,
      'createdAt': instance.createdAt.toIso8601String(),
    };

_PlaceReviewSummaryDto _$PlaceReviewSummaryDtoFromJson(
  Map<String, dynamic> json,
) => _PlaceReviewSummaryDto(
  count: (json['count'] as num).toInt(),
  averageStars: (json['averageStars'] as num?)?.toDouble(),
  myReview: json['myReview'] == null
      ? null
      : PlaceReviewDto.fromJson(json['myReview'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PlaceReviewSummaryDtoToJson(
  _PlaceReviewSummaryDto instance,
) => <String, dynamic>{
  'count': instance.count,
  'averageStars': instance.averageStars,
  'myReview': instance.myReview,
};
