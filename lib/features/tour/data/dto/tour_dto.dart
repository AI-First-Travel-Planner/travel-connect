import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/models/models.dart';
import '../../../../core/shared/destinations/data/dto/destination_dto.dart' show photoFromJson;

part 'tour_dto.freezed.dart';
part 'tour_dto.g.dart';

// DTO của `tour-api.md` v0.1 §3. Chỉ khai field app dùng, field khác bị bỏ qua (rule 04). Không khai `rating`,
// `ratingCount` (contract luôn trả `null`) và `isInItinerary` (App không gửi `tripId`).
// Không sinh `toString` vì có địa chỉ ảnh ký (NFR-02).

/// `TourSummary` §3.1.
@Freezed(toStringOverride: false)
abstract class TourSummaryDto with _$TourSummaryDto {
  const factory TourSummaryDto({
    required String id,
    required String destinationId,
    required String name,
    String? providerName,
    @JsonKey(fromJson: photoFromJson, includeToJson: false) DestinationPhoto? coverImage,
    required TourPriceDto price,
    required TourDurationDto duration,
    required bool isSample,
  }) = _TourSummaryDto;
  factory TourSummaryDto.fromJson(Map<String, dynamic> json) => _$TourSummaryDtoFromJson(json);
}

/// `Tour` §3.2.
@Freezed(toStringOverride: false)
abstract class TourDto with _$TourDto {
  const factory TourDto({
    required String id,
    required String destinationId,
    required String name,
    String? providerName,
    String? providerUrl,
    @JsonKey(fromJson: _photosFromJson, includeToJson: false) required List<DestinationPhoto> images,
    required TourPriceDto price,
    required TourDurationDto duration,
    required List<String> includes,
    required List<String> excludes,
    required bool isSample,
  }) = _TourDto;
  factory TourDto.fromJson(Map<String, dynamic> json) => _$TourDtoFromJson(json);
}

/// `price` theo `PlacePrice` (`place-api.md` §3.4): luôn là ước tính mỗi khách.
@Freezed(toStringOverride: false)
abstract class TourPriceDto with _$TourPriceDto {
  const factory TourPriceDto({int? amountVnd, required String status}) = _TourPriceDto;
  factory TourPriceDto.fromJson(Map<String, dynamic> json) => _$TourPriceDtoFromJson(json);
}

/// `duration` §3.1.
@Freezed(toStringOverride: false)
abstract class TourDurationDto with _$TourDurationDto {
  const factory TourDurationDto({int? minutes, required String status}) = _TourDurationDto;
  factory TourDurationDto.fromJson(Map<String, dynamic> json) => _$TourDurationDtoFromJson(json);
}

/// Ảnh hỏng chỉ mất ảnh đó.
List<DestinationPhoto> _photosFromJson(Object? json) => [
  if (json is List)
    for (final item in json) ?photoFromJson(item),
];
