// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blocked_person_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BlockedPersonDto _$BlockedPersonDtoFromJson(Map<String, dynamic> json) =>
    _BlockedPersonDto(
      accountId: json['accountId'] as String,
      displayName: json['displayName'] as String?,
      username: json['username'] as String?,
    );

Map<String, dynamic> _$BlockedPersonDtoToJson(_BlockedPersonDto instance) =>
    <String, dynamic>{
      'accountId': instance.accountId,
      'displayName': instance.displayName,
      'username': instance.username,
    };
