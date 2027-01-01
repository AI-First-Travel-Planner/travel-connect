import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/models/models.dart';
import '../../../../core/shared/destinations/data/dto/destination_dto.dart' show photoFromJson;

part 'checkin_place_dto.freezed.dart';
part 'checkin_place_dto.g.dart';

/// `PlaceSuggestion` của `community-api.md` v0.6 §3.16. Không đọc `activityId`.
@freezed
abstract class CheckinPlaceDto with _$CheckinPlaceDto {
  const factory CheckinPlaceDto({
    required String placeId,
    required String name,
    required String type,
    required String destinationName,
    String? destinationId,
    String? address,
    int? distanceMeters,

    /// Chỉ có ở `todayPlaces`.
    String? tripId,
    @JsonKey(fromJson: photoFromJson, includeToJson: false) DestinationPhoto? coverPhoto,
  }) = _CheckinPlaceDto;
  factory CheckinPlaceDto.fromJson(Map<String, dynamic> json) => _$CheckinPlaceDtoFromJson(json);
}

/// `data` của `POST checkin/place-suggestions` (§2.12).
@freezed
abstract class CheckinPlaceSuggestionsDto with _$CheckinPlaceSuggestionsDto {
  const factory CheckinPlaceSuggestionsDto({
    required List<CheckinPlaceDto> todayPlaces,
    required List<CheckinPlaceDto> nearbyPlaces,
    required List<CheckinPlaceDto> searchResults,
    String? suggestedTripId,
  }) = _CheckinPlaceSuggestionsDto;
  factory CheckinPlaceSuggestionsDto.fromJson(Map<String, dynamic> json) => _$CheckinPlaceSuggestionsDtoFromJson(json);
}
