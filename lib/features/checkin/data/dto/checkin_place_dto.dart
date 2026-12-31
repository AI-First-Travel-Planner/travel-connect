import 'package:freezed_annotation/freezed_annotation.dart';

part 'checkin_place_dto.freezed.dart';
part 'checkin_place_dto.g.dart';

/// `PlaceSuggestion` của `community-api.md` v0.3 §3.16. Không đọc `destinationId`, `tripId`, `activityId` (TASK-191 §5).
@freezed
abstract class CheckinPlaceDto with _$CheckinPlaceDto {
  const factory CheckinPlaceDto({
    required String placeId,
    required String name,
    required String type,
    required String destinationName,
    String? address,
    int? distanceMeters,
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
  }) = _CheckinPlaceSuggestionsDto;
  factory CheckinPlaceSuggestionsDto.fromJson(Map<String, dynamic> json) => _$CheckinPlaceSuggestionsDtoFromJson(json);
}
