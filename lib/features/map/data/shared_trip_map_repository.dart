import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/domain/community_repository.dart';
import '../domain/trip_map.dart';
import '../domain/trip_map_repository.dart';

/// Bản đồ của chuyến được chia sẻ, dựng từ chính chuyến đó (TASK-221). Người xem không có `tripId` nên không đọc được
/// route bản đồ; máy chủ chưa trả đường đi nên không có chặng.
class SharedTripMapRepository implements TripMapRepository {
  const SharedTripMapRepository({required this._trips});

  final SharedTripRepository _trips;

  @override
  Future<Result<TripMap>> load(String sharedTripId) async => switch (await _trips.fetchSharedTrip(sharedTripId)) {
    Ok(:final value) => Ok(_toMap(value)),
    Err(:final failure) => Err(failure),
  };
}

TripMap _toMap(SharedTripDetail trip) {
  final title = trip.summary.title.trim();
  return TripMap(
    title: title.isEmpty ? null : title,
    mapVersionMatches: true,
    days: [
      for (final day in trip.days ?? const <SharedDay>[])
        TripMapDay(
          date: DateTime.tryParse(day.date ?? ''),
          dayNumber: day.dayIndex,
          segments: const [],
          stops: [
            for (final (i, a) in day.activities.indexed)
              TripMapStop(
                // Contract không có mã hoạt động, còn một nơi có thể xuất hiện nhiều lần.
                activityId: '${day.dayIndex}-${i + 1}',
                order: i + 1,
                name: a.name,
                placeId: a.placeId,
                type: _typeOf(a.type),
                position: a.position,
                startTime: a.startTime,
                rating: a.rating,
                ratingCount: a.ratingCount,
                address: a.address,
              ),
          ],
        ),
    ],
  );
}

TripMapPlaceType? _typeOf(StopType type) => switch (type) {
  StopType.dining => TripMapPlaceType.dining,
  StopType.lodging => TripMapPlaceType.lodging,
  StopType.other => null,
  _ => TripMapPlaceType.attraction,
};
