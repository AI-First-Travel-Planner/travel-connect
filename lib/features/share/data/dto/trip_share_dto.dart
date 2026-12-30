import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_share_dto.freezed.dart';
part 'trip_share_dto.g.dart';

// DTO của `community-api.md` v0.1.3 §3.3. Không khai `linkToken`: app không hiện, không log, không giữ khoá xem
// chuyến; field lạ bị json_serializable bỏ qua (rule 04).

/// `TripShare`. `level` giữ chuỗi: giá trị lạ đọc thành riêng tư, không làm hỏng cả tấm.
@freezed
abstract class TripShareDto with _$TripShareDto {
  const factory TripShareDto({
    required String tripId,
    String? sharedTripId,
    required String level,
    String? linkUrl,
    required bool showDates,
    required bool showCost,
    String? caption,
    String? publishedAt,
    String? updatedAt,
  }) = _TripShareDto;
  factory TripShareDto.fromJson(Map<String, dynamic> json) => _$TripShareDtoFromJson(json);
}

/// Một dòng của `GET …/me/shares` (v0.2 §2.5). `sharedTripId` không dùng nên không khai. `level` giữ chuỗi: giá trị lạ
/// chỉ làm mất mức của chuyến đó, không hỏng cả danh sách.
@freezed
abstract class MyTripShareDto with _$MyTripShareDto {
  const factory MyTripShareDto({required String tripId, required String level}) = _MyTripShareDto;
  factory MyTripShareDto.fromJson(Map<String, dynamic> json) => _$MyTripShareDtoFromJson(json);
}
