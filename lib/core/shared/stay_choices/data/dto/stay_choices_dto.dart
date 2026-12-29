import 'package:freezed_annotation/freezed_annotation.dart';

part 'stay_choices_dto.freezed.dart';
part 'stay_choices_dto.g.dart';

// `LodgingOptions`, `DiningOption` của `itinerary-api.md` §3.7 và phần `Place` dùng tới (`place-api.md` §3).
// Mọi field là tuỳ chọn: một lựa chọn hỏng không được làm hỏng cả lịch, mapper bỏ dòng thiếu nơi.

@freezed
abstract class LodgingOptionsDto with _$LodgingOptionsDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory LodgingOptionsDto({String? destinationId, List<StayChoiceDto>? choices}) = _LodgingOptionsDto;
  factory LodgingOptionsDto.fromJson(Map<String, dynamic> json) => _$LodgingOptionsDtoFromJson(json);
}

@freezed
abstract class StayChoiceDto with _$StayChoiceDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory StayChoiceDto({
    int? rank,
    String? meal,
    bool? isSelected,
    bool? isUsedForCost,
    StayPlaceDto? place,
    StayDistanceDto? distance,
  }) = _StayChoiceDto;
  factory StayChoiceDto.fromJson(Map<String, dynamic> json) => _$StayChoiceDtoFromJson(json);
}

@freezed
abstract class StayPlaceDto with _$StayPlaceDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory StayPlaceDto({
    String? id,
    String? name,
    StayPriceDto? price,
    double? rating,
    int? ratingCount,
    String? address,
    PlaceCoordinatesDto? coordinates,
  }) = _StayPlaceDto;
  factory StayPlaceDto.fromJson(Map<String, dynamic> json) => _$StayPlaceDtoFromJson(json);
}

/// `Place.coordinates` (`place-api.md` §3.1), dùng chung cho hoạt động của lịch và của phương án.
@freezed
abstract class PlaceCoordinatesDto with _$PlaceCoordinatesDto {
  const factory PlaceCoordinatesDto({double? lat, double? lng}) = _PlaceCoordinatesDto;
  factory PlaceCoordinatesDto.fromJson(Map<String, dynamic> json) => _$PlaceCoordinatesDtoFromJson(json);
}

@freezed
abstract class StayPriceDto with _$StayPriceDto {
  const factory StayPriceDto({int? amountVnd, String? status, String? unit}) = _StayPriceDto;
  factory StayPriceDto.fromJson(Map<String, dynamic> json) => _$StayPriceDtoFromJson(json);
}

@freezed
abstract class StayDistanceDto with _$StayDistanceDto {
  const factory StayDistanceDto({int? meters, String? status}) = _StayDistanceDto;
  factory StayDistanceDto.fromJson(Map<String, dynamic> json) => _$StayDistanceDtoFromJson(json);
}
