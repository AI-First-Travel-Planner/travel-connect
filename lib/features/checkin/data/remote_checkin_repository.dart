import '../../../core/location/location_service.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/checkin_repository.dart';
import 'checkin_api.dart';
import 'dto/checkin_place_dto.dart';

/// Check-in qua `travel-backend` (community-api v0.6, TASK-191 → 193, 237).
class RemoteCheckinRepository implements CheckinRepository {
  const RemoteCheckinRepository(this._api);

  static const _suggestionLimit = 6;
  static const _searchLimit = 8;

  final CheckinApi _api;

  @override
  Future<Result<CheckinSuggestions>> suggestPlaces({GeoPoint? near}) async =>
      switch (await _api.placeSuggestions(location: _rounded(near), limit: _suggestionLimit)) {
        Ok(:final value) => Ok(
          CheckinSuggestions(
            today: [for (final place in value.todayPlaces) _toPlace(place, value.suggestedTripId)],
            nearby: [for (final place in value.nearbyPlaces) _toPlace(place, value.suggestedTripId)],
          ),
        ),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<List<CheckinPlace>>> searchPlaces(String query, {GeoPoint? near}) async =>
      switch (await _api.placeSuggestions(location: _rounded(near), query: query.trim(), limit: _searchLimit)) {
        Ok(:final value) => Ok([
          for (final place in value.searchResults) _toPlace(place, value.suggestedTripId),
        ]),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<String>> createPost(CheckinDraft draft, {required String idempotencyKey}) => _api.createPost(
    placeId: draft.placeId,
    mediaIds: draft.mediaIds,
    story: draft.story,
    ratings: _ratings(draft.ratings),
    costVnd: draft.costVnd,
    visibility: draft.visibility.name,
    visitedOn: draft.visitedOn.toIso8601String().substring(0, 10),
    location: _rounded(draft.location),
    tripId: draft.tripId,
    idempotencyKey: idempotencyKey,
  );

  @override
  Future<Result<void>> updatePost(String postId, CheckinEdit edit) => _api.updatePost(
    postId,
    version: edit.version,
    story: switch (edit.story) {
      null => null,
      '' => (value: null),
      final story => (value: story),
    },
    ratings: switch (edit.ratings) {
      null => null,
      final ratings => (value: _ratings(ratings)),
    },
    costVnd: switch (edit.cost) {
      null => null,
      (:final vnd) => (value: vnd),
    },
    visibility: edit.visibility?.name,
    mediaIds: edit.mediaIds,
  );

  @override
  Future<Result<void>> deletePost(String postId) async => switch (await _api.deletePost(postId)) {
    Err(failure: ApiFailure(code: 'COMMUNITY_POST_NOT_FOUND')) => const Ok(null),
    final result => result,
  };

  @override
  Future<Result<void>> attachTrip(String postId, String tripId) => _api.attachTrip(postId, tripId);

  @override
  Future<Result<void>> detachTrip(String postId) => _api.detachTrip(postId);

  static CheckinRatings? _ratings(Map<CheckinAspect, int> ratings) => ratings.isEmpty
      ? null
      : (
          food: ratings[CheckinAspect.food],
          price: ratings[CheckinAspect.price],
          space: ratings[CheckinAspect.space],
          service: ratings[CheckinAspect.service],
        );

  /// Bốn chữ số thập phân lệch khoảng 11 m, đủ để xét 1 km mà không gửi chỗ đứng chính xác hơn mức cần (§6.3).
  static ({double lat, double lng})? _rounded(GeoPoint? point) => point == null
      ? null
      : (lat: double.parse(point.lat.toStringAsFixed(4)), lng: double.parse(point.lng.toStringAsFixed(4)));

  static CheckinPlace _toPlace(CheckinPlaceDto dto, String? suggestedTripId) => CheckinPlace(
    id: dto.placeId,
    name: dto.name,
    type: switch (dto.type) {
      'attraction' => CheckinPlaceType.attraction,
      'dining' => CheckinPlaceType.dining,
      'lodging' => CheckinPlaceType.lodging,
      _ => CheckinPlaceType.other,
    },
    destinationName: dto.destinationName,
    address: dto.address,
    distanceMeters: dto.distanceMeters,
    photo: dto.coverPhoto,
    destinationId: dto.destinationId,
    plannedTripId: dto.tripId,
    suggestedTripId: suggestedTripId,
  );
}
