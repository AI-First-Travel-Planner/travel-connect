import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/activity_extras/domain/activity_extras_lookup.dart';
import '../domain/itinerary_repository.dart';

/// [ActivityExtrasLookup] đọc từ lịch trình đã lưu của chuyến (TASK-029).
class ItineraryExtrasLookup implements ActivityExtrasLookup {
  const ItineraryExtrasLookup(this._itineraries);

  final ItineraryRepository _itineraries;

  @override
  Future<Result<List<ActivityWithExtras>>> of(String tripId) async => switch (await _itineraries.load(tripId)) {
    Ok(:final value) => Ok([
      for (final day in value.days)
        for (final a in day.activities)
          if (a.note != null || a.budgetVnd != null || a.backup != null) (placeId: a.place.id, placeName: a.place.name),
    ]),
    Err(failure: ApiFailure(code: 'ITINERARY_NOT_FOUND')) => const Ok([]),
    Err(:final failure) => Err(failure),
  };
}
