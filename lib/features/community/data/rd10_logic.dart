import 'package:flutter/material.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';
import '../../../features/itinerary/data/itinerary_mock_data.dart';
import '../data/rd10_data.dart';
import '../../trips/data/rd14_data.dart';

class Rd10Tune {
  const Rd10Tune({
    required this.sourceId,
    required this.days,
    required this.group,
    this.budget = 0,
    this.wishes = const {},
    this.more = '',
  });

  final String sourceId;
  final int days;
  final String group;
  final int budget;
  final Set<int> wishes;
  final String more;

  int get people => group == 'Một mình' ? 1 : group == '2 người' ? 2 : group == 'Cả nhà' ? 4 : 0;
}

class Rd10Option {
  const Rd10Option({
    required this.name,
    required this.cover,
    required this.trip,
    required this.cost,
    required this.summary,
    required this.warning,
    required this.missing,
    this.budgetOver = 0,
  });

  final String name;
  final String cover;
  final Trip trip;
  final int cost;
  final List<String> summary;
  final String warning;
  final String missing;
  final int budgetOver;
}

abstract final class Rd10Logic {
  static int parseTime(String value) {
    final parts = value.split(':');
    return int.parse(parts.first) * 60 + int.parse(parts.last);
  }

  static Rd10Stop parseStop(String raw, int id) {
    final parts = raw.split('/');
    final piece = parts.first.trim();
    final gap = piece.indexOf(' ');
    final type = int.parse(parts.last);
    final time = parseTime(piece.substring(0, gap));
    final name = piece.substring(gap + 1).trim();
    final isFood = type == 0;
    final photo = isFood
        ? ItineraryMockData.photoOf(name) ?? Rd14Data.photoKeys[name]
        : ItineraryMockData.photoOf(name) ?? Rd14Data.photoKeys[name];
    final rating = ItineraryMockData.ratingOf(name);
    final site = ItineraryMockData.siteInfo[name];
    return Rd10Stop(
      id: id,
      name: name,
      time: time,
      length: isFood ? 60 : 90,
      type: type,
      isFood: isFood,
      photo: photo,
      address: ItineraryMockData.addresses[name],
      rating: rating != null ? (rating.$1, rating.$2) : null,
      open: site != null && site.$1 != 0 ? (site.$1, site.$2) : null,
    );
  }

  static List<Rd10Stop> stopsOf(String line, int startId) {
    final out = <Rd10Stop>[];
    var id = startId;
    for (final raw in line.split(', ')) {
      if (raw.trim().isEmpty) continue;
      out.add(parseStop(raw, id++));
    }
    return out;
  }

  static List<List<Rd10Stop>> sharedDays(Rd10SharedTrip trip, int nextStopId) {
    var id = nextStopId;
    return [
      for (final line in trip.day) stopsOf(line, id),
    ];
  }

  static List<(IconData, String, int)> kindsOf(List<List<Rd10Stop>> days) {
    const labels = [
      (Icons.restaurant_outlined, 'Ăn uống'),
      (Icons.bed_outlined, 'Chỗ ở'),
      (Icons.beach_access_outlined, 'Bãi biển'),
      (Icons.place_outlined, 'Điểm đến'),
      (Icons.shopping_bag_outlined, 'Mua sắm'),
      (Icons.church_outlined, 'Tâm linh'),
      (Icons.park_outlined, 'Thiên nhiên'),
      (Icons.attractions_outlined, 'Giải trí'),
    ];
    final all = days.expand((d) => d).toList();
    final out = <(IconData, String, int)>[];
    for (var k = 0; k < labels.length; k++) {
      final count = all.where((s) => s.kind == k).length;
      if (count > 0) out.add((labels[k].$1, labels[k].$2, count));
    }
    out.sort((a, b) => b.$3.compareTo(a.$3));
    return out;
  }

  static int bedPrice(Rd10SharedTrip trip, int stayIndex) {
    final local = Rd10Data.local[trip.city] ?? Rd10Data.any;
    return local.bed[stayIndex.clamp(0, local.bed.length - 1)].$2 * 1000;
  }

  static String bedName(Rd10SharedTrip trip, int stayIndex) {
    final local = Rd10Data.local[trip.city] ?? Rd10Data.any;
    return local.bed[stayIndex.clamp(0, local.bed.length - 1)].$1;
  }

  static String dateRangeOf(Rd10SharedTrip trip, int dayCount) {
    final start = trip.start;
    if (start == null) return '';
    final end = start.add(Duration(days: dayCount - 1));
    return '${dm(start)} – ${dm(end)}/${end.year}';
  }

  static String weekdayOf(Rd10SharedTrip trip, int dayIndex) {
    final start = trip.start;
    if (start == null) return '';
    return '${Rd10Data.weekdays[start.add(Duration(days: dayIndex)).weekday % 7]}, ${dm(start.add(Duration(days: dayIndex)))}';
  }

  static Stop toStop(Rd10Stop s, {int? id, int? dayOffset}) => Stop(
        id: id ?? s.id,
        name: s.name,
        time: s.time,
        length: s.length,
        kind: s.isFood ? StopKind.eat : StopKind.spot,
        address: s.address ?? ItineraryMockData.addressOf(s.name, ''),
        type: s.type == 0 ? null : s.type,
        entryFee: Rd10Data.ticketPrices[s.name],
        openHours: s.open,
      );

  static Trip buildTrip({
    required Rd10SharedTrip source,
    required List<List<Rd10Stop>> days,
    required int tripId,
    required int nextStopId,
    String? name,
    int? people,
    int? budget,
  }) {
    var id = nextStopId;
    final base = source.start ?? DateTime(2026, 11, 9);
    final planDays = <PlanDay>[
      for (var d = 0; d < days.length; d++)
        PlanDay(
          date: base.add(Duration(days: d)),
          stops: [
            for (final s in days[d])
              toStop(s, id: id++)..leg = d == 0 && days[d].indexOf(s) == 0 ? null : LegMode.motorbike,
          ],
        ),
    ];
    return Trip(
      id: tripId,
      destinations: [
        Destination(name: source.city, province: ''),
      ],
      start: base,
      end: base.add(Duration(days: days.length - 1)),
      people: people ?? source.people,
      budget: budget,
      planName: name ?? source.title,
      see: TripPrivacy.me,
      days: planDays,
      planStart: base,
      planEnd: base.add(Duration(days: days.length - 1)),
      planDestinations: [Destination(name: source.city, province: '')],
      stayIndex: 0,
    );
  }

  static Trip copyOf(Rd10SharedTrip source, int tripId, int nextStopId) => buildTrip(
        source: source,
        days: sharedDays(source, nextStopId),
        tripId: tripId,
        nextStopId: nextStopId + source.day.fold<int>(0, (n, l) => n + l.split(', ').length) + 1,
      );

  static int defaultGroup(Rd10SharedTrip source) => source.people == 1
      ? 1
      : source.people == 2
          ? 2
          : source.people == 4
              ? 4
              : 0;

  static String defaultGroupName(Rd10SharedTrip source) => switch (defaultGroup(source)) {
        1 => Rd10Data.groupChoices[0],
        2 => Rd10Data.groupChoices[1],
        4 => Rd10Data.groupChoices[3],
        _ => Rd10Data.groupChoices[2],
      };

  static int estimateCost(List<List<Rd10Stop>> days, int people, int stayIndex, String city) {
    final n = people < 1 ? 1 : people;
    final nights = days.length - 1;
    final rooms = (n / 2).ceil();
    final bed = bedPriceFor(city, stayIndex);
    final local = Rd10Data.local[city] ?? Rd10Data.any;
    final meal = local.eat.first.$2 * 1000;
    var total = nights * rooms * bed + days.length * n * 3 * meal;
    for (final day in days) {
      for (final s in day) {
        final ticket = Rd10Data.ticketPrices[s.name];
        if (ticket != null && ticket > 0) total += ticket * n;
        if (day.indexOf(s) + 1 < day.length) total += 5000;
      }
    }
    return total + ((total / 10000).ceil() * 1000);
  }

  static int bedPriceFor(String city, int stayIndex) {
    final local = Rd10Data.local[city] ?? Rd10Data.any;
    return local.bed[stayIndex.clamp(0, local.bed.length - 1)].$2 * 1000;
  }

  static List<List<Rd10Stop>> _fromSource(Rd10SharedTrip source, int startId) {
    var id = startId;
    final out = <List<Rd10Stop>>[];
    for (final line in source.day) {
      final stops = <Rd10Stop>[];
      for (final raw in line.split(', ')) {
        if (raw.trim().isEmpty) continue;
        stops.add(parseStop(raw, id++));
      }
      out.add(stops);
    }
    return out;
  }

  static int _worth(Rd10Stop s) => s.isFood && !_isMainMeal(s) ? 1 : s.type == 0 || s.isFood ? 3 : 2;

  static bool _isMainMeal(Rd10Stop s) =>
      s.time >= 660 && s.time <= 780 || s.time >= 1080 && s.time <= 1200;

  static bool _clash(Rd10Stop a, Rd10Stop b) => a.time < b.time + b.length && b.time < a.time + a.length;

  static void _drop(List<Rd10Stop> day, int max) {
    while (day.length > max) {
      var low = _worth(day.first);
      for (final s in day.skip(1)) {
        if (_worth(s) < low) low = _worth(s);
      }
      day.removeWhere((s) => _worth(s) == low);
      if (day.length > max && low >= 3) {
        day.removeAt(day.length - 1);
      }
    }
  }

  static List<List<Rd10Stop>> fit({
    required Rd10SharedTrip source,
    required int want,
    required int index,
    required Set<int> wishes,
    required int startId,
  }) {
    var id = startId;
    final days = _fromSource(source, id);
    id += days.expand((d) => d).length;
    if (days.length > want) {
      days.removeRange(want, days.length);
    }
    while (days.length < want) {
      final d = days.length;
      final names = Rd10Data.moreDays[(d + index * 2) % Rd10Data.moreDays.length].split(', ');
      days.add([
        for (var i = 0; i < names.length; i++)
          Rd10Stop(
            id: id++,
            name: names[i].trim(),
            time: i == 0 ? 510 : i == 1 ? 750 : 1020,
            length: 60,
            type: 3,
            isFood: false,
            address: ItineraryMockData.addressOf(names[i].trim(), source.city),
            rating: ItineraryMockData.ratingOf(names[i].trim()),
            open: ItineraryMockData.openHoursOf(names[i].trim()),
          ),
      ]);
    }
    for (var d = 0; d < days.length; d++) {
      final day = days[d];
      if (wishes.contains(3) && day.length > 3) {
        final i = day.lastIndexWhere((s) => !s.isFood && s.type != 0);
        if (i >= 0) day.removeAt(i);
      }
      if (index == 1 || wishes.contains(0)) _drop(day, 4);
      if (index == 2 || wishes.contains(1)) {
        for (var i = day.length - 1; i >= 0 && day.length > 3; i--) {
          if ((Rd10Data.ticketPrices[day[i].name] ?? 0) > 0) day.removeAt(i);
        }
      }
      if (wishes.contains(2)) {
        final local = (Rd10Data.local[source.city] ?? Rd10Data.any).eat;
        final meal = local[(d + 1) % local.length];
        final canAdd = !day.any((s) => _clash(s, Rd10Stop(id: -1, name: meal.$1, time: 570, length: 60, type: 0, isFood: true)));
        if (canAdd) {
          day.add(Rd10Stop(
            id: id++,
            name: meal.$1,
            time: 570,
            length: 60,
            type: 0,
            isFood: true,
            address: ItineraryMockData.addressOf(meal.$1, source.city),
            rating: ItineraryMockData.ratingOf(meal.$1),
          ));
          day.sort((a, b) => a.time.compareTo(b.time));
        }
      }
      if (index == 2 || wishes.contains(1)) {
        for (var i = 0; i < day.length; i++) {
          final s = day[i];
          if (s.isFood) {
            final local = (Rd10Data.local[source.city] ?? Rd10Data.any).eat;
            final cheap = local.reduce((a, b) => a.$2 <= b.$2 ? a : b);
            day[i] = Rd10Stop(
              id: s.id,
              name: cheap.$1,
              time: s.time,
              length: s.length,
              type: 0,
              isFood: true,
              address: ItineraryMockData.addressOf(cheap.$1, source.city),
              rating: ItineraryMockData.ratingOf(cheap.$1),
            );
          }
        }
      }
    }
    return days;
  }

  static List<Rd10Option> options(Rd10Tune tune, {required int nextStopId}) {
    final source = Rd10Data.list[tune.sourceId]!;
    return [
      for (var i = 0; i < Rd10Data.optionNames.length; i++)
        () {
          final days = fit(
            source: source,
            want: tune.days,
            index: i,
            wishes: tune.wishes,
            startId: nextStopId,
          );
          final cost = estimateCost(days, tune.people < 1 ? 1 : tune.people, 0, source.city);
          final dropped = source.day.fold<int>(0, (n, l) => n + l.split(', ').length) -
              days.fold<int>(0, (n, l) => n + l.length);
          final warning = dropped > 0
              ? '${L10n.rd10DroppedStops(dropped)} ${L10n.rd10DroppedReason(tune.days)}'
              : '';
          final missing = <String>[
            if (tune.budget > 0 && cost > tune.budget)
              '${L10n.rd10OverBudget} ${money(cost - tune.budget)}',
          ].join('. ');
          return Rd10Option(
            name: Rd10Data.optionNames[i],
            cover: source.pics.first,
            trip: buildTrip(
              source: source,
              days: days,
              tripId: 0,
              nextStopId: nextStopId + 100,
              name: Rd10Data.optionNames[i],
              people: tune.people,
              budget: tune.budget > 0 ? tune.budget : null,
            ),
            cost: cost,
            summary: [
              for (var d = 0; d < days.length && d < 3; d++)
                days[d].map((s) => s.name).join(', '),
            ],
            warning: warning,
            missing: missing,
            budgetOver: tune.budget > 0 && cost > tune.budget ? cost - tune.budget : 0,
          );
        }(),
    ];
  }
}
