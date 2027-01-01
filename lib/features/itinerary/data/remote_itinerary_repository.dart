import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_optimization.dart';
import '../domain/itinerary_repository.dart';
import '../domain/itinerary_save.dart';
import '../domain/place_suggestions.dart';
import 'itinerary_api.dart';
import 'itinerary_mapper.dart';

/// Lịch trình đã lưu trên `travel-backend`. Lỗi giữ nguyên `Failure` của `ApiClient`.
/// Đổi giờ, ngày, xoá đi đường `PUT` cả danh sách của [ItinerarySaveRepository]; cố định, ghi chú, ngân sách, dự phòng
/// đi `PATCH`, đổi sang dự phòng đi `backup-swap` (TASK-120, TASK-029). Các hàm sửa còn lại của [ItineraryRepository]
/// không có route: trả [UnsupportedFailure], không gọi mạng.
class RemoteItineraryRepository
    implements
        ItineraryRepository,
        ItinerarySaveRepository,
        PlaceSearchRepository,
        PlaceSuggestionRepository,
        CustomActivityRepository,
        ItineraryOptimizeRepository {
  const RemoteItineraryRepository({required this._api});

  final ItineraryApi _api;

  static const _unsupported = Err<Never>(UnsupportedFailure());

  @override
  Future<Result<Itinerary>> load(String tripId) => _api.getItinerary(tripId);

  @override
  Future<Result<Itinerary>> saveActivities(String tripId, ItinerarySaveDraft draft) =>
      _api.putActivities(tripId, draft.toJson());

  @override
  Future<Result<Itinerary>> removeSuggestion(String tripId, String suggestionId, int version) =>
      _api.deleteUnscheduledSuggestion(tripId, suggestionId, version: version);

  /// Xem trước tối ưu (TASK-123 FR-T123-2, §2.10).
  @override
  Future<Result<ItineraryOptimization>> preview(String tripId, int version) =>
      _api.postOptimization(tripId, version: version);

  @override
  Future<Result<Itinerary>> add(String tripId, CustomActivityRequest request, String idempotencyKey) =>
      _api.postActivity(tripId, request.toJson(), idempotencyKey: idempotencyKey);

  @override
  Future<Result<List<ActivityPlace>>> search(String destinationId, {ActivityKind? type, String? q}) =>
      _api.searchPlaces(destinationId, type: type == null ? null : placeTypeParam(type), q: q);

  @override
  Future<Result<List<SuggestedPlace>>> nearPlace(String placeId, ActivityKind type) =>
      _api.nearbyPlaces(placeId, type: placeTypeParam(type));

  @override
  Future<Result<List<SuggestedPlace>>> inDestination(String destinationId, ActivityKind type) =>
      _api.destinationPlaces(destinationId, type: placeTypeParam(type));

  @override
  Future<Result<ItineraryEdit>> updateActivity(String tripId, String activityId, ActivityPatch patch) async {
    final fields = patch.toJson();
    if (patch.changesTime || fields.isEmpty) return _unsupported;
    return _asEdit(activityId, await _api.patchActivity(tripId, activityId, {'version': patch.version, ...fields}));
  }

  static Result<ItineraryEdit> _asEdit(String activityId, Result<Itinerary> result) => switch (result) {
    Ok(:final value) => Ok(ItineraryEdit(itinerary: value, changedActivityIds: [activityId])),
    Err(:final failure) => Err(failure),
  };

  @override
  Future<Result<ItineraryEdit>> reorderDay(
    String tripId,
    DateTime date,
    List<({String activityId, int version})> items,
  ) async => _unsupported;

  @override
  Future<Result<ItineraryEdit>> deleteActivity(String tripId, String activityId, int version) async => _unsupported;

  @override
  Future<Result<ItineraryEdit>> undo(String tripId, String undoToken) async => _unsupported;

  /// Nơi để chọn dự phòng: phải thuộc điểm đến của ngày và cùng loại (§2.9), nên đọc danh sách của điểm đến.
  @override
  Future<Result<List<PlaceCandidate>>> searchPlaces(
    String tripId, {
    ActivityKind? kind,
    String? destinationId,
  }) async {
    if (kind == null || destinationId == null) return _unsupported;
    return switch (await search(destinationId, type: kind)) {
      Ok(:final value) => Ok([for (final place in value) PlaceCandidate(kind: kind, place: place)]),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<ItineraryEdit>> swapBackup(String tripId, String activityId, int version) async =>
      _asEdit(activityId, await _api.postBackupSwap(tripId, activityId, version: version));
}
