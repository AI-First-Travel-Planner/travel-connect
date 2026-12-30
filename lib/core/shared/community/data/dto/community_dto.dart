import 'package:freezed_annotation/freezed_annotation.dart';

part 'community_dto.freezed.dart';
part 'community_dto.g.dart';

// DTO của `community-api.md` v0.1.3, đọc theo schema staging `/v3/api-docs` (26/12). Chỉ khai field có trong contract
// mà app dùng; `level`, `saveCount`, `activities[].id`, các field con khác của `costEstimate`, `meals`,
// `diningPlaceIds` và field lạ bị json_serializable bỏ qua (rule 04).

/// `MediaRef` của `media-api.md` §3.1, chỉ hai URL app dùng; cho phép thiếu để ảnh hỏng không làm hỏng cả danh sách.
/// Không sinh `toString` vì URL ký không được vào nhật ký.
@Freezed(toStringOverride: false)
abstract class MediaRefDto with _$MediaRefDto {
  const factory MediaRefDto({String? url, String? thumbUrl}) = _MediaRefDto;
  factory MediaRefDto.fromJson(Map<String, dynamic> json) => _$MediaRefDtoFromJson(json);
}

/// `ProfileSummary` §3.2: người đăng bài, người bình luận.
@freezed
abstract class ProfileSummaryDto with _$ProfileSummaryDto {
  const factory ProfileSummaryDto({
    required String accountId,
    String? displayName,
    String? username,
    MediaRefDto? avatar,
    @Default(false) bool isFollowing,
  }) = _ProfileSummaryDto;
  factory ProfileSummaryDto.fromJson(Map<String, dynamic> json) => _$ProfileSummaryDtoFromJson(json);
}

/// Điểm đến của chuyến: `{ id, name }`.
@freezed
abstract class DestinationDto with _$DestinationDto {
  const factory DestinationDto({required String id, required String name}) = _DestinationDto;
  factory DestinationDto.fromJson(Map<String, dynamic> json) => _$DestinationDtoFromJson(json);
}

/// `costEstimate` §3.4: chỉ tổng và cờ thiếu; staging trả cả `Cost` đầy đủ, phần còn lại bỏ qua.
@freezed
abstract class CostDto with _$CostDto {
  const factory CostDto({int? totalVnd, @Default(false) bool isIncomplete}) = _CostDto;
  factory CostDto.fromJson(Map<String, dynamic> json) => _$CostDtoFromJson(json);
}

/// Một dòng của `stopCountsByType`; `type` giữ chuỗi để loại lạ không làm hỏng cả bài.
@freezed
abstract class StopCountDto with _$StopCountDto {
  const factory StopCountDto({required String type, required int count}) = _StopCountDto;
  factory StopCountDto.fromJson(Map<String, dynamic> json) => _$StopCountDtoFromJson(json);
}

/// `SharedTripSummary` §3.5 = `SharedTrip` bỏ `itinerary`.
@freezed
abstract class SharedTripSummaryDto with _$SharedTripSummaryDto {
  const factory SharedTripSummaryDto({
    required String id,
    required ProfileSummaryDto author,
    @Default(false) bool isMine,
    String? caption,
    @Default(<DestinationDto>[]) List<DestinationDto> destinations,
    required int dayCount,
    required int activityCount,
    int? travelerCount,
    String? startDate,
    String? endDate,
    CostDto? costEstimate,
    @Default(<StopCountDto>[]) List<StopCountDto> stopCountsByType,
    @Default(0) int likeCount,
    @Default(0) int commentCount,
    @Default(false) bool isLiked,
    @Default(false) bool isSaved,
    String? copiedTripId,
    DateTime? publishedAt,
    required DateTime updatedAt,
  }) = _SharedTripSummaryDto;
  factory SharedTripSummaryDto.fromJson(Map<String, dynamic> json) => _$SharedTripSummaryDtoFromJson(json);
}

/// Phần của `Place` (`place-api.md` §3.1) mà RD-10 dùng. Chỉ `id` bắt buộc, để một nơi thiếu tên không làm hỏng cả chuyến.
@freezed
abstract class SharedPlaceDto with _$SharedPlaceDto {
  const factory SharedPlaceDto({required String id, String? name, String? type, String? category}) = _SharedPlaceDto;
  factory SharedPlaceDto.fromJson(Map<String, dynamic> json) => _$SharedPlaceDtoFromJson(json);
}

/// Hoạt động trong lịch chia sẻ, contract §3.4: nơi nằm ở `place`, không có `placeId` (BUG-045). `/v3/api-docs` ghi
/// `placeId` là sai: springdoc lấy nhầm `Activity` của lệnh sửa lịch.
@freezed
abstract class SharedActivityDto with _$SharedActivityDto {
  const factory SharedActivityDto({required SharedPlaceDto place, required String startTime, String? endTime}) =
      _SharedActivityDto;
  factory SharedActivityDto.fromJson(Map<String, dynamic> json) => _$SharedActivityDtoFromJson(json);
}

/// Một ngày; `date` `null` khi người đăng tắt hiện ngày.
@freezed
abstract class SharedDayDto with _$SharedDayDto {
  const factory SharedDayDto({String? date, @Default(<SharedActivityDto>[]) List<SharedActivityDto> activities}) =
      _SharedDayDto;
  factory SharedDayDto.fromJson(Map<String, dynamic> json) => _$SharedDayDtoFromJson(json);
}

@freezed
abstract class SharedItineraryDto with _$SharedItineraryDto {
  const factory SharedItineraryDto({@Default(<SharedDayDto>[]) List<SharedDayDto> days}) = _SharedItineraryDto;
  factory SharedItineraryDto.fromJson(Map<String, dynamic> json) => _$SharedItineraryDtoFromJson(json);
}

/// `SharedTrip` §3.4. Máy chủ trả JSON phẳng; tách thành tóm tắt và lịch để dùng chung mapper với bảng tin.
final class SharedTripDto {
  const SharedTripDto({required this.summary, this.itinerary});

  factory SharedTripDto.fromJson(Map<String, dynamic> json) {
    final itinerary = json['itinerary'];
    return SharedTripDto(
      summary: SharedTripSummaryDto.fromJson(json),
      itinerary: itinerary == null ? null : SharedItineraryDto.fromJson(itinerary as Map<String, dynamic>),
    );
  }

  final SharedTripSummaryDto summary;
  final SharedItineraryDto? itinerary;
}
