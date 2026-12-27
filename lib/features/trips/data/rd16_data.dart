import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';
import '../../../features/itinerary/data/itinerary_mock_data.dart';
import '../../../features/itinerary/presentation/rd64/rd64_data.dart';
import 'rd13_data.dart';

class Rd16State {
  Rd16State({this.fee = true});

  final Map<String, String> f = {'n': '', 'c': '', 'p': '', 'm': ''};
  final Map<String, String?> er = {};
  int why = 0;
  String busy = '';
  bool fee;
}

abstract final class Rd16Data {
  static final Map<int, Rd16State> _states = {};

  static final List<String> whyLabels = [
    L10n.rd16WhyTourism,
    L10n.rd16WhyBusiness,
    L10n.rd16WhyRelatives,
  ];

  static final List<String> whyEn = [
    L10n.rd16PurposeEnTourism,
    L10n.rd16PurposeEnBusiness,
    L10n.rd16PurposeEnRelatives,
  ];

  static final RegExp freePattern = RegExp(
    r'^(dạo|cà phê|chợ|mua|về|nghỉ|biển|bãi|đi dạo|một điểm ngắm|gặp|cẩm nam|chè)',
    caseSensitive: false,
  );

  static Rd16State stateOf(int tripId) => _states.putIfAbsent(tripId, () => Rd16State());

  static void clear(int tripId) => _states.remove(tripId);

  static String cityOf(Trip trip) => trip.destinations.isEmpty
      ? L10n.rd14Schedule
      : trip.destinations.first.name;

  static int peopleOf(Trip trip) => trip.people ?? 1;

  static DateTime dayAt(Trip trip, int offset) =>
      trip.start.add(Duration(days: offset));

  static String whenOf(Trip trip) =>
      dateRange(trip.start, trip.end);

  static String fileName(Trip trip, {bool en = false}) {
    if (en) return L10n.rd16CreatedPdf;
    final base = bare(cityOf(trip))
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    return 'Lich-trinh-${base.isEmpty ? "chuyen-di" : base}.pdf';
  }

  static int companionCount(int tripId) {
    final count = Rd13Data.stateOf(tripId).members.length - 1;
    return count < 0 ? 0 : count;
  }

  static String createdName(String kind) => switch (kind) {
        'pdf' => L10n.rd16CreatedPdf,
        'img' => L10n.rd16CreatedPng,
        _ => L10n.rd16CreatedDocx,
      };

  static int? stopFee(Stop stop, int people) {
    final n = people < 1 ? 1 : people;
    if (stop.budget != null) return stop.budget;
    final isFood = stop.kind == StopKind.eat || stop.type == 0;
    if (isFood) {
      final eat = [...ItineraryMockData.anyEat];
      for (final list in ItineraryMockData.localEat.values) {
        eat.addAll(list);
      }
      for (final option in eat) {
        if (option.name == stop.name) return option.priceVnd * n;
      }
      return null;
    }
    final known = Rd64Data.ticketPrice(stop);
    if (known != null) return known == 0 ? 0 : known * n;
    if (freePattern.hasMatch(stop.name)) return 0;
    return null;
  }

  static String feeText(Stop stop, int people) {
    final value = stopFee(stop, people);
    if (value != null) return value == 0 ? L10n.freeShort : money(value);
    return stop.kind == StopKind.eat ||
            stop.type == 0 ||
            [...ItineraryMockData.anyEat, ...ItineraryMockData.localEat.values.expand((x) => x)]
                .any((x) => x.name == stop.name)
        ? L10n.notIncluded
        : L10n.notDetermined;
  }

  static ({int total, int spare, bool incomplete}) paperSummary(Trip trip) {
    final c = Rd64Data.estimate(
      days: trip.days,
      people: peopleOf(trip),
      city: cityOf(trip),
      stayIndex: trip.stayIndex,
    );
    return (total: c.total, spare: c.spare, incomplete: c.incomplete);
  }

  static String accommodationOf(Trip trip) {
    final options = ItineraryMockData.bedOptions(cityOf(trip));
    if (options.isEmpty) return L10n.notDetermined;
    final index = trip.stayIndex.clamp(0, options.length - 1);
    return options[index].name;
  }

  static Map<String, String?> validate(Rd16State state) {
    final er = <String, String?>{};
    if (state.f['n']!.trim().isEmpty) er['n'] = L10n.rd16ErrName;
    if (state.f['c']!.trim().isEmpty) er['c'] = L10n.rd16ErrNationality;
    final passport = state.f['p']!.trim();
    if (passport.isEmpty) {
      er['p'] = L10n.rd16ErrPassport;
    } else if (!RegExp(r'^[A-Za-z0-9]{6,9}$').hasMatch(passport)) {
      er['p'] = L10n.rd16ErrPassportFormat;
    }
    return er;
  }
}
