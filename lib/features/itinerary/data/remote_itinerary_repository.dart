import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_repository.dart';
import '../domain/itinerary_save.dart';
import 'itinerary_api.dart';
import 'itinerary_mapper.dart';

/// Lịch trình đã lưu trên `travel-backend`. Lỗi giữ nguyên `Failure` của `ApiClient`.
/// Backend chưa có route sửa theo thao tác (B-13): mọi hàm sửa của [ItineraryRepository] trả [UnsupportedFailure],
/// không gọi mạng (TASK-051 FR-T051-5). Ghi lịch đi đường `PUT` cả danh sách của [ItinerarySaveRepository].
class RemoteItineraryRepository
    implements ItineraryRepository, ItinerarySaveRepository, PlaceSearchRepository, CustomActivityRepository {
  const RemoteItineraryRepository({required this._api});

  final ItineraryApi _api;

  static const _unsupported = Err<Never>(UnsupportedFailure());

  @override
  Future<Result<Itinerary>> load(String tripId) => _api.getItinerary(tripId);

  @override
  Future<Result<Itinerary>> saveActivities(String tripId, ItinerarySaveDraft draft) =>
      _api.putActivities(tripId, draft.toJson());

  @override
  Future<Result<Itinerary>> add(String tripId, CustomActivityRequest request, String idempotencyKey) =>
      _api.postActivity(tripId, request.toJson(), idempotencyKey: idempotencyKey);

  @override
  Future<Result<List<ActivityPlace>>> search(String destinationId, {ActivityKind? type, String? q}) =>
      _api.searchPlaces(destinationId, type: type == null ? null : placeTypeParam(type), q: q);

  @override
  Future<Result<ItineraryEdit>> updateActivity(String tripId, String activityId, ActivityPatch patch) async =>
      _unsupported;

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

  @override
  Future<Result<List<PlaceCandidate>>> searchPlaces(
    String tripId, {
    ActivityKind? kind,
    String? destinationId,
  }) async => _unsupported;

  @override
  Future<Result<ItineraryEdit>> swapBackup(String tripId, String activityId, int version) async => _unsupported;
}
