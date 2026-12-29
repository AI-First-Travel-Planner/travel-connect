import 'package:freezed_annotation/freezed_annotation.dart';

part 'place_dto.freezed.dart';
part 'place_dto.g.dart';

// `place-api.md` v0.4 §3, chỉ khai field RD-06 dùng (TASK-114 §5, TASK-119 §5, TASK-138 §5). Field lạ bỏ qua; enum đọc
// dạng chuỗi, mapper kiểm ở biên.

@freezed
abstract class PlaceDto with _$PlaceDto {
  const factory PlaceDto({
    required String id,
    required String type,
    required String name,
    String? address,
    String? category,
    String? diningCategory,
    CoordinatesDto? coordinates,
    List<String>? dishes,
    required OpeningHoursDto openingHours,
    required VisitDurationDto visitDuration,
    required PriceDto price,
    double? rating,
    int? ratingCount,
    String? updatedAt,
    @JsonKey(fromJson: _photoOrNull) PhotoDto? coverPhoto,
    String? providerUrl,
  }) = _PlaceDto;
  factory PlaceDto.fromJson(Map<String, dynamic> json) => _$PlaceDtoFromJson(json);
}

@freezed
abstract class PhotoDto with _$PhotoDto {
  const factory PhotoDto({
    required String url,
    required int width,
    required int height,
    required String author,
    String? license,
    String? licenseUrl,
    String? sourceUrl,
  }) = _PhotoDto;
  factory PhotoDto.fromJson(Map<String, dynamic> json) => _$PhotoDtoFromJson(json);
}

/// Một ảnh sai hình dạng chỉ mất ảnh đó, không làm hỏng cả trang (TASK-138 FR-T138-1).
PhotoDto? _photoOrNull(Object? json) {
  if (json is! Map<String, dynamic>) return null;
  try {
    return PhotoDto.fromJson(json);
  } catch (_) {
    return null;
  }
}

List<PhotoDto> _photoList(Object? json) => [
  if (json is List)
    for (final item in json) ?_photoOrNull(item),
];

@freezed
abstract class CoordinatesDto with _$CoordinatesDto {
  const factory CoordinatesDto({required double lat, required double lng}) = _CoordinatesDto;
  factory CoordinatesDto.fromJson(Map<String, dynamic> json) => _$CoordinatesDtoFromJson(json);
}

@freezed
abstract class OpeningHoursDto with _$OpeningHoursDto {
  const factory OpeningHoursDto({
    required String status,
    List<DayHoursDto>? weekly,
    @Default(<String>[]) List<String> closedDates,
  }) = _OpeningHoursDto;
  factory OpeningHoursDto.fromJson(Map<String, dynamic> json) => _$OpeningHoursDtoFromJson(json);
}

@freezed
abstract class DayHoursDto with _$DayHoursDto {
  const factory DayHoursDto({
    required int dayOfWeek,
    required bool isClosed,
    @Default(<PeriodDto>[]) List<PeriodDto> periods,
  }) = _DayHoursDto;
  factory DayHoursDto.fromJson(Map<String, dynamic> json) => _$DayHoursDtoFromJson(json);
}

@freezed
abstract class PeriodDto with _$PeriodDto {
  const factory PeriodDto({required String open, required String close}) = _PeriodDto;
  factory PeriodDto.fromJson(Map<String, dynamic> json) => _$PeriodDtoFromJson(json);
}

@freezed
abstract class VisitDurationDto with _$VisitDurationDto {
  const factory VisitDurationDto({int? minutes, required String status, String? source}) = _VisitDurationDto;
  factory VisitDurationDto.fromJson(Map<String, dynamic> json) => _$VisitDurationDtoFromJson(json);
}

@freezed
abstract class PriceDto with _$PriceDto {
  const factory PriceDto({int? amountVnd, required String status, required String unit, String? updatedAt}) = _PriceDto;
  factory PriceDto.fromJson(Map<String, dynamic> json) => _$PriceDtoFromJson(json);
}

@freezed
abstract class IntroductionDto with _$IntroductionDto {
  const factory IntroductionDto({required String text, String? sourceUrl}) = _IntroductionDto;
  factory IntroductionDto.fromJson(Map<String, dynamic> json) => _$IntroductionDtoFromJson(json);
}

@freezed
abstract class PlaceDetailDto with _$PlaceDetailDto {
  const factory PlaceDetailDto({
    required PlaceDto place,
    IntroductionDto? introduction,
    String? phone,
    @JsonKey(fromJson: _photoList) @Default(<PhotoDto>[]) List<PhotoDto> photos,
  }) = _PlaceDetailDto;
  factory PlaceDetailDto.fromJson(Map<String, dynamic> json) => _$PlaceDetailDtoFromJson(json);
}

@freezed
abstract class NearbyPlaceDto with _$NearbyPlaceDto {
  const factory NearbyPlaceDto({required PlaceDto place, required int distanceMeters}) = _NearbyPlaceDto;
  factory NearbyPlaceDto.fromJson(Map<String, dynamic> json) => _$NearbyPlaceDtoFromJson(json);
}
