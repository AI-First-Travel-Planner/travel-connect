// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'destination_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DestinationDto _$DestinationDtoFromJson(Map<String, dynamic> json) =>
    _DestinationDto(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      timezone: json['timezone'] as String?,
      photos: json['photos'] == null
          ? const <DestinationPhotoDto>[]
          : _photosFromJson(json['photos']),
      coverPhoto: _photoFromJson(json['coverPhoto']),
    );

Map<String, dynamic> _$DestinationDtoToJson(_DestinationDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name,
      'timezone': instance.timezone,
      'photos': instance.photos,
      'coverPhoto': instance.coverPhoto,
    };

_DestinationPhotoDto _$DestinationPhotoDtoFromJson(Map<String, dynamic> json) =>
    _DestinationPhotoDto(
      url: json['url'] as String,
      width: (json['width'] as num).toInt(),
      height: (json['height'] as num).toInt(),
      author: json['author'] as String,
      license: json['license'] as String?,
      licenseUrl: json['licenseUrl'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
    );

Map<String, dynamic> _$DestinationPhotoDtoToJson(
  _DestinationPhotoDto instance,
) => <String, dynamic>{
  'url': instance.url,
  'width': instance.width,
  'height': instance.height,
  'author': instance.author,
  'license': instance.license,
  'licenseUrl': instance.licenseUrl,
  'sourceUrl': instance.sourceUrl,
};

_DestinationPaginationDto _$DestinationPaginationDtoFromJson(
  Map<String, dynamic> json,
) => _DestinationPaginationDto(
  limit: (json['limit'] as num).toInt(),
  offset: (json['offset'] as num).toInt(),
  total: (json['total'] as num).toInt(),
);

Map<String, dynamic> _$DestinationPaginationDtoToJson(
  _DestinationPaginationDto instance,
) => <String, dynamic>{
  'limit': instance.limit,
  'offset': instance.offset,
  'total': instance.total,
};
