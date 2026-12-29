// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UploadDto _$UploadDtoFromJson(Map<String, dynamic> json) => _UploadDto(
  url: json['url'] as String,
  method: json['method'] as String,
  fileField: json['fileField'] as String,
  fields: Map<String, String>.from(json['fields'] as Map),
  expiresAt: DateTime.parse(json['expiresAt'] as String),
);

Map<String, dynamic> _$UploadDtoToJson(_UploadDto instance) =>
    <String, dynamic>{
      'url': instance.url,
      'method': instance.method,
      'fileField': instance.fileField,
      'fields': instance.fields,
      'expiresAt': instance.expiresAt.toIso8601String(),
    };

_MediaDto _$MediaDtoFromJson(Map<String, dynamic> json) => _MediaDto(
  mediaId: json['mediaId'] as String,
  kind: json['kind'] as String,
  status: json['status'] as String,
  moderation: json['moderation'] as String,
  rejectionReason: json['rejectionReason'] as String?,
  failureReason: json['failureReason'] as String?,
  width: (json['width'] as num?)?.toInt(),
  height: (json['height'] as num?)?.toInt(),
  url: json['url'] as String?,
  thumbUrl: json['thumbUrl'] as String?,
  upload: json['upload'] == null
      ? null
      : UploadDto.fromJson(json['upload'] as Map<String, dynamic>),
);

Map<String, dynamic> _$MediaDtoToJson(_MediaDto instance) => <String, dynamic>{
  'mediaId': instance.mediaId,
  'kind': instance.kind,
  'status': instance.status,
  'moderation': instance.moderation,
  'rejectionReason': instance.rejectionReason,
  'failureReason': instance.failureReason,
  'width': instance.width,
  'height': instance.height,
  'url': instance.url,
  'thumbUrl': instance.thumbUrl,
  'upload': instance.upload,
};
