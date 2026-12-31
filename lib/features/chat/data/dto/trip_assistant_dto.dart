import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_assistant_dto.freezed.dart';
part 'trip_assistant_dto.g.dart';

// DTO của `TripConversation`, `assistant-api.md` v0.6 §3.9. Chỉ khai field app dùng (rule 04).
// Có chữ của tin thì không sinh `toString`, để nội dung không vào nhật ký (NFR-02).

@Freezed(toStringOverride: false)
abstract class TripAssistantDto with _$TripAssistantDto {
  const factory TripAssistantDto({
    required String tripId,
    required List<String> destinationNames,
    // Ngày, ảnh sai dạng chỉ mất phần đó, dòng vẫn hiện (TASK-209 §6 quy tắc 6).
    @JsonKey(fromJson: _dateFromJson) DateTime? startDate,
    @JsonKey(name: 'photo', fromJson: _photoUrlFromJson) String? photoUrl,
    required TripAssistantMessageDto lastMessage,
    required DateTime lastMessageAt,
  }) = _TripAssistantDto;
  factory TripAssistantDto.fromJson(Map<String, dynamic> json) => _$TripAssistantDtoFromJson(json);
}

/// `status` giữ chuỗi để giá trị lạ không làm mất dòng.
@Freezed(toStringOverride: false)
abstract class TripAssistantMessageDto with _$TripAssistantMessageDto {
  const factory TripAssistantMessageDto({required String role, required String status, String? text}) =
      _TripAssistantMessageDto;
  factory TripAssistantMessageDto.fromJson(Map<String, dynamic> json) => _$TripAssistantMessageDtoFromJson(json);
}

/// `YYYY-MM-DD` và là ngày có thật: `DateTime.tryParse` tự dồn 30/02 sang tháng sau.
DateTime? _dateFromJson(Object? json) {
  if (json is! String) return null;
  final date = DateTime.tryParse(json);
  return date != null && date.toIso8601String().substring(0, 10) == json ? date : null;
}

String? _photoUrlFromJson(Object? json) {
  final url = json is Map ? json['url'] : null;
  final uri = url is String ? Uri.tryParse(url) : null;
  return uri != null && uri.isScheme('https') && uri.host.isNotEmpty ? url as String : null;
}
