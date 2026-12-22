import 'package:freezed_annotation/freezed_annotation.dart';

part 'travel_profile_dto.freezed.dart';
part 'travel_profile_dto.g.dart';

/// `TravelProfile` (account-api v1.2 §3.2). Enum để dạng chuỗi, đổi sang domain ở repository; giá trị lạ bị bỏ.
/// Không có `updatedAt`: app không dùng, và body `PUT` không được gửi field này.
@freezed
abstract class TravelProfileDto with _$TravelProfileDto {
  const factory TravelProfileDto({
    int? age,
    List<String>? interests,
    String? travelStyle,
    int? usualBudgetVnd,
    String? preferredTransport,
  }) = _TravelProfileDto;

  factory TravelProfileDto.fromJson(Map<String, dynamic> json) => _$TravelProfileDtoFromJson(json);
}
