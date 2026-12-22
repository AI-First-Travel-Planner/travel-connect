import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/trip_input.dart';

part 'trip_input_dto.freezed.dart';
part 'trip_input_dto.g.dart';

// DTO của `trip-api.md` v0.2 §3.2 (gửi) và §3.4 (nhận, chỉ `id`, `version`). Field lạ bị bỏ qua (rule 04).

/// Body `POST /trip/trips`. Khoá có giá trị `null` vẫn được gửi (mặc định `includeIfNull` của json_serializable)
/// để máy chủ hiểu "để trống" (§3.3); TC-05 giữ điều này.
@freezed
abstract class TripInputDto with _$TripInputDto {
  const factory TripInputDto({
    required List<String> destinationIds,
    required String startDate,
    required String endDate,
    required int budgetVnd,
    String? departureTime,
    String? returnTime,
    int? travelerCount,
    List<String>? interests,
    String? preferredTransport,
    String? intercityTransport,
  }) = _TripInputDto;
  factory TripInputDto.fromJson(Map<String, dynamic> json) => _$TripInputDtoFromJson(json);

  factory TripInputDto.fromDomain(TripInput input) => TripInputDto(
    destinationIds: input.destinationIds,
    startDate: input.startDate,
    endDate: input.endDate,
    budgetVnd: input.budgetVnd,
    departureTime: input.departureTime,
    returnTime: input.returnTime,
    travelerCount: input.travelerCount,
    interests: input.interests,
    preferredTransport: input.preferredTransport,
    intercityTransport: input.intercityTransport,
  );
}

/// Phần của `Trip` (§3.4) app đọc sau khi tạo.
@freezed
abstract class TripCreatedDto with _$TripCreatedDto {
  const factory TripCreatedDto({required String id, required int version}) = _TripCreatedDto;
  factory TripCreatedDto.fromJson(Map<String, dynamic> json) => _$TripCreatedDtoFromJson(json);
}

extension TripCreatedDtoMapper on TripCreatedDto {
  CreatedTrip toDomain() => CreatedTrip(id: id, version: version);
}
