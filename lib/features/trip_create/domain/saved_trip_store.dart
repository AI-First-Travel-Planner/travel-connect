import 'package:flutter/foundation.dart';

import 'itinerary_ops.dart';
import 'sample_itinerary.dart';
import 'saved_trip.dart';
import 'trip_request.dart';

String tripName(List<String> destinations) {
  final cities = destinations
      .expand((value) => value.split(','))
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .toList();
  if (cities.isEmpty) return 'Chuyến đi';
  return cities.join(' – ');
}

SavedTrip buildSavedTrip({
  required TripRequest trip,
  required String optionName,
  int? estimate,
  int? travelers,
}) {
  final key = itineraryKey(
    destinations: trip.destinations,
    departDate: trip.departDate,
    returnDate: trip.returnDate,
    optionName: optionName,
  );
  final draftStore = ItineraryDraftStore.instance;
  final total = trip.dayCount ?? 0;
  final days = <SavedTripDay>[];
  for (var i = 0; i < total; i++) {
    final saved = draftStore.read(key: key, dayIndex: i);
    days.add(
      SavedTripDay(
        index: i,
        activities: saved ??
            sampleOptionPlan(
              trip: trip,
              optionName: optionName,
              dayNumber: i + 1,
            ).days.first.activities,
      ),
    );
  }
  return SavedTrip(
    name: tripName(trip.destinations),
    destinations: trip.destinations,
    departDate: trip.departDate,
    returnDate: trip.returnDate,
    budget: trip.budget,
    optionName: optionName,
    estimate: estimate,
    days: days,
    travelers: travelers,
    savedAt: DateTime.now(),
  );
}

class SavedTripStore {
  SavedTripStore._() {
    _seed();
  }

  static final SavedTripStore instance = SavedTripStore._();

  final List<SavedTrip> _trips = [];
  final List<VoidCallback> _listeners = [];

  void addListener(VoidCallback listener) => _listeners.add(listener);

  void removeListener(VoidCallback listener) => _listeners.remove(listener);

  void _notify() {
    for (final listener in List.of(_listeners)) {
      listener();
    }
  }

  List<SavedTrip> get trips => List.unmodifiable(_trips);

  bool get isEmpty => _trips.isEmpty;

  SavedTrip? findByKey(String key) {
    for (final trip in _trips) {
      if (trip.key == key) return trip;
    }
    return null;
  }

  SavedTrip save(SavedTrip trip) {
    final index = _trips.indexWhere((item) => item.key == trip.key);
    if (index >= 0) {
      _trips[index] = trip;
    } else {
      _trips.insert(0, trip);
    }
    _notify();
    return trip;
  }

  void remove(String key) {
    _trips.removeWhere((trip) => trip.key == key);
    _notify();
  }

  void clear() {
    _trips.clear();
    _notify();
  }

  void _seed() {
    const danang = TripRequest(
      destinations: ['Đà Nẵng', 'Hội An'],
      departDate: '20/12/2026',
      returnDate: '23/12/2026',
      budget: 8000000,
    );

    const dalat = TripRequest(
      destinations: ['Đà Lạt'],
      departDate: '12/01/2027',
      returnDate: '14/01/2027',
      budget: 5000000,
    );
    save(
      buildSavedTrip(
        trip: dalat,
        optionName: 'Phương án 1',
        estimate: 4900000,
        travelers: 2,
      ),
    );
    save(
      buildSavedTrip(
        trip: danang,
        optionName: 'Phương án 2',
        estimate: 7850000,
        travelers: 2,
      ),
    );
  }
}
