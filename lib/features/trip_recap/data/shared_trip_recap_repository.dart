import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/domain/community_repository.dart';
import '../domain/recap_film.dart';

/// Phim của chuyến được chia sẻ, dựng từ chính chuyến đó (TASK-221). Máy chủ chưa trả đường đi, phương tiện, quãng đường
/// nên các đoạn đi để trống.
class SharedTripRecapRepository implements RecapRepository {
  const SharedTripRecapRepository({required this._trips});

  final SharedTripRepository _trips;

  @override
  Future<Result<RecapFilm>> load(String sharedTripId) async => switch (await _trips.fetchSharedTrip(sharedTripId)) {
    Ok(:final value) => Ok(_toFilm(value)),
    Err(:final failure) => Err(failure),
  };

  /// Chuyến được chia sẻ không cho biết ảnh và nguồn gốc của nơi, nên không nơi nào chắc là `catalog`: không gọi chi
  /// tiết, không có ảnh (TASK-223 §11 A4).
  @override
  Future<Result<RecapPhoto?>> placePhoto(String placeId) async => const Ok(null);
}

RecapFilm _toFilm(SharedTripDetail trip) {
  final summary = trip.summary;
  final cities = Map.fromIterables(summary.destinationIds, summary.destinationNames);
  final title = summary.title.trim();
  return RecapFilm(
    clockFollowsSchedule: true,
    days: [
      for (final day in trip.days ?? const <SharedDay>[])
        if (_stopsOf(day) case final stops when stops.isNotEmpty)
          RecapDay(
            dayNumber: day.dayIndex,
            destinationId: day.destinationId,
            cityName: cities[day.destinationId] ?? (title.isEmpty ? null : title),
            stops: stops,
            moves: [
              for (var i = 0; i + 1 < stops.length; i++)
                RecapMove(fromActivityId: stops[i].activityId, toActivityId: stops[i + 1].activityId),
            ],
          ),
    ],
  );
}

/// Số thứ tự tính cả nơi không có vị trí, để khớp với RD-10 và RD-56.
List<RecapStop> _stopsOf(SharedDay day) => [
  for (final (i, a) in day.activities.indexed)
    if (a.position case final position?)
      RecapStop(
        activityId: '${day.dayIndex}-${i + 1}',
        order: i + 1,
        name: a.name,
        position: position,
        address: a.address,
        startTime: a.startTime,
        endTime: a.endTime,
      ),
];
