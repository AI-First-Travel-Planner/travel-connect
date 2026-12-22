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
    );

Map<String, dynamic> _$DestinationDtoToJson(_DestinationDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name,
      'timezone': instance.timezone,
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
