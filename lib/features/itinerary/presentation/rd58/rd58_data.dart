import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart' as format show bare;
import '../../data/itinerary_mock_data.dart';

abstract final class Rd58Data {
  static String bare(String value) => format.bare(value);

  static String stopName(Stop s) => s.name;

  static String hubFallback = 'Sân bay';

  static int? minutesOf(LegMode? mode, double km) {
    if (mode == null || km <= 0) return null;
    final m = mode.minutesFor(km);
    return m > 0 ? m : null;
  }

  static int? costOf(LegMode? mode, double km) {
    if (mode == null || km <= 0) return null;
    return mode.costFor(km);
  }

  static double distanceOf(String from, String to) {
    if (from.trim().isEmpty || to.trim().isEmpty || bare(from) == bare(to)) return 0;
    final code = from.codeUnits.fold<int>(0, (a, b) => a + b) + to.codeUnits.fold<int>(0, (a, b) => a + b);
    return [0.6, 3.1, 4.8, 12.0][code % 4];
  }

  static List<String> rawOfDay(PlanDay day) => [
        ...day.stops.map(stopName),
        ...day.moves.expand((m) => [m.from, m.to]),
      ];
  static List<(String title, List<String> places)> groups({
    required String city,
    required int dayIndex,
    required List<PlanDay> days,
    required String other,
    required String query,
  }) {
    final q = bare(query);
    final seen = <String>{if (other.isNotEmpty) bare(other)};
    List<String> hit(Iterable<String> source) => source
        .where((n) => n.trim().isNotEmpty)
        .where((n) => !seen.contains(bare(n)) && seen.add(bare(n)))
        .where((n) => bare(n).contains(q))
        .toList();

    final inDay = dayIndex >= 0 && dayIndex < days.length
        ? [
            ...rawOfDay(days[dayIndex]),
            ItineraryMockData.bedOptions(city).first.name,
          ]
        : <String>[];
    final hubs = ItineraryMockData.hubPlaces[city] ?? ItineraryMockData.fallbackHubs;
    final otherDays = days.expand(rawOfDay);
    return [
      (L10n.placesInDay(dayIndex), hit(inDay)),
      (L10n.hubPlacesTitle, hit(hubs)),
      (L10n.otherDays, hit(otherDays)),
    ].where((g) => g.$2.isNotEmpty).toList();
  }
}
