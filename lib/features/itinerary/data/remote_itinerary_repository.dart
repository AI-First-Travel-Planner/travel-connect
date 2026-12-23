import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_repository.dart';
import 'itinerary_api.dart';
import 'itinerary_mapper.dart';

/// Lịch trình đã lưu trên `travel-backend`, chỉ đọc. Lỗi giữ nguyên `Failure` của `ApiClient`.
/// Backend chưa có route sửa (B-13): mọi hàm sửa trả [UnsupportedFailure], không gọi mạng (TASK-051 FR-T051-5).
class RemoteItineraryRepository implements ItineraryRepository {
  const RemoteItineraryRepository({required this._api});

  final ItineraryApi _api;

  static const _unsupported = Err<Never>(UnsupportedFailure());

  @override
  Future<Result<Itinerary>> load(String tripId) async => switch (await _api.getItinerary(tripId)) {
    Ok(:final value) => Ok(value.toDomain()),
    Err(:final failure) => Err(failure),
  };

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
