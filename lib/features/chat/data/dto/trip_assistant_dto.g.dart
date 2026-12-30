// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_assistant_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TripAssistantDto _$TripAssistantDtoFromJson(Map<String, dynamic> json) =>
    _TripAssistantDto(
      tripId: json['tripId'] as String,
      destinationNames: (json['destinationNames'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      startDate: _dateFromJson(json['startDate']),
      photoUrl: _photoUrlFromJson(json['photo']),
      lastMessage: TripAssistantMessageDto.fromJson(
        json['lastMessage'] as Map<String, dynamic>,
      ),
      lastMessageAt: DateTime.parse(json['lastMessageAt'] as String),
    );

Map<String, dynamic> _$TripAssistantDtoToJson(_TripAssistantDto instance) =>
    <String, dynamic>{
      'tripId': instance.tripId,
      'destinationNames': instance.destinationNames,
      'startDate': instance.startDate?.toIso8601String(),
      'photo': instance.photoUrl,
      'lastMessage': instance.lastMessage,
      'lastMessageAt': instance.lastMessageAt.toIso8601String(),
    };

_TripAssistantMessageDto _$TripAssistantMessageDtoFromJson(
  Map<String, dynamic> json,
) => _TripAssistantMessageDto(
  role: json['role'] as String,
  status: json['status'] as String,
  text: json['text'] as String?,
);

Map<String, dynamic> _$TripAssistantMessageDtoToJson(
  _TripAssistantMessageDto instance,
) => <String, dynamic>{
  'role': instance.role,
  'status': instance.status,
  'text': instance.text,
};
