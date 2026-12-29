import '../../../core/result/result.dart';
import '../../../core/shared/trip_list/domain/day_destination_lookup.dart';
import '../domain/itinerary_repository.dart';

/// [DayDestinationLookup] đọc từ lịch trình đã lưu của chuyến (TASK-161).
class ItineraryDayDestinationLookup implements DayDestinationLookup {
  const ItineraryDayDestinationLookup(this._itineraries);

  final ItineraryRepository _itineraries;

  @override
  Future<Result<String?>> destinationOn(String tripId, DateTime day) async =>
      switch (await _itineraries.load(tripId)) {
        Ok(:final value) => Ok(
            value.days
                .where((d) => d.date.year == day.year && d.date.month == day.month && d.date.day == day.day)
                .firstOrNull
                ?.destinationId,
          ),
        Err(:final failure) => Err(failure),
      };
}
