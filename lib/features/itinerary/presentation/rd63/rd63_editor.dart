import 'package:flutter/material.dart';

import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart';
import '../../data/itinerary_mock_data.dart';

class ItineraryEditor {
  ItineraryEditor({
    required this.days,
    required this.city,
    required this.nextStopId,
    List<String>? ideas,
    List<String>? spare,
    this.desc = '',
    this.stayIndex = 0,
  })  : ideas = ideas ?? <String>[],
        spare = spare ?? <String>[];

  factory ItineraryEditor.fromTrip(Trip trip, int nextStopId) => ItineraryEditor(
        days: trip.days,
        city: trip.destinations.isEmpty ? 'Chuyến mới' : trip.destinations.first.name,
        nextStopId: nextStopId,
        ideas: trip.ideas,
        spare: trip.spare,
        desc: trip.desc,
        stayIndex: trip.stayIndex,
      );

  factory ItineraryEditor.fromOption(PlanOption option, String city, int nextStopId) => ItineraryEditor(
        days: [for (final d in option.days) PlanDay(date: d.date, stops: [for (final s in d.stops) s.clone()])],
        city: city,
        nextStopId: nextStopId,
        ideas: List.of(option.ideas),
        spare: List.of(option.spare),
        desc: option.desc,
        stayIndex: option.stayIndex,
      );

  final List<PlanDay> days;
  final String city;
  final List<String> ideas;
  final List<String> spare;
  String desc;
  int stayIndex;
  int nextStopId;

  DateTime get start => days.isEmpty ? DateTime.now() : days.first.date;

  int allocateId() => nextStopId++;

  PlanDay dayAt(int index) => days[index.clamp(0, days.length - 1)];

  static int get maxDays => 14;

  static bool clashes(Stop a, Stop b) =>
      a.time < b.time + b.length && b.time < a.time + a.length;

  List<String> warnings(Stop s, List<Stop> day) => [
        for (final x in day)
          if (x.id != s.id && clashes(s, x)) L10n.clashWith(x.name),
        ..._openHoursWarning(s),
      ];

  List<String> _openHoursWarning(Stop s) {
    final open = s.openHours;
    if (open == null) return [L10n.noOpenHoursShort];
    final (from, to) = open;
    if (s.time < from || s.time + s.length > to) {
      return [L10n.outsideHoursRange(clock(from), clock(to))];
    }
    return const [];
  }

  int? freeTime(Stop s, List<Stop> day, {int step = 15}) {
    final open = s.openHours;
    final low = open == null ? 360 : open.$1;
    final high = open == null ? 1320 : open.$2 - s.length;
    if (high < low) return null;
    for (var t = (low / step).ceil() * step; t <= high; t += step) {
      final probe = s.clone()..time = t;
      if (!day.any((x) => x.id != s.id && clashes(probe, x))) return t;
    }
    return null;
  }

  double kmOf(Stop from, Stop to) {
    const values = [0.6, 3.1, 4.8];
    return values[(from.id + to.id) % values.length];
  }

  static List<TripMove> movesOf(PlanDay day) => day.moves;
  static List<String> moveWarnings(TripMove m, List<Stop> day) {
    final probe = Stop(id: -1, name: '', time: m.time, length: (m.arrival - m.time).clamp(1, 1440), kind: StopKind.move, address: '');
    return [for (final s in day) if (clashes(s, probe)) L10n.clashWith(s.name)];
  }
  static int? minutesOf(TripMove m, double km) {
    if (km <= 0) return null;
    final min = m.mode.minutesFor(km);
    return min > 0 ? min : null;
  }
  static int? costOf(TripMove m, double km) {
    if (km <= 0) return null;
    return m.mode.costFor(km);
  }

  int legMinutes(Stop from, Stop to) {
    final m = from.leg?.minutesFor(kmOf(from, to));
    if (m != null && m > 0) return m;
    return (to.time - from.time - from.length).clamp(5, 60);
  }

  int? legCost(Stop from, Stop to) => from.leg?.costFor(kmOf(from, to));

  void insertSorted(PlanDay day, Stop s) {
    final at = day.stops.indexWhere((x) => x.time > s.time);
    day.stops.insert(at < 0 ? day.stops.length : at, s);
  }

  void addStop(Stop s, int dayIndex) {
    insertSorted(dayAt(dayIndex), s);
  }

  void removeStop(Stop s, int dayIndex) {
    dayAt(dayIndex).stops.removeWhere((x) => x.id == s.id);
  }

  void addIdea(String name) {
    if (!ideas.contains(name)) ideas.add(name);
  }

  void addSpare(String name) {
    if (!spare.contains(name)) spare.add(name);
  }

  void removeIdeaAt(int index) {
    if (index >= 0 && index < ideas.length) ideas.removeAt(index);
  }

  void removeSpareAt(int index) {
    if (index >= 0 && index < spare.length) spare.removeAt(index);
  }

  void restoreOrder(int dayIndex, List<Stop> previous) {
    dayAt(dayIndex).stops
      ..clear()
      ..addAll(previous);
  }

  Stop? findStop(int id) {
    for (final d in days) {
      for (final s in d.stops) {
        if (s.id == id) return s;
      }
    }
    return null;
  }

  void moveStopToDay(Stop s, int fromDay, int toDay) {
    if (fromDay == toDay || toDay < 0 || toDay >= days.length) return;
    removeStop(s, fromDay);
    s.mine = true;
    insertSorted(dayAt(toDay), s);
  }

  static String legLabel(LegMode m) => ItineraryMockData.legLabel(m);

  static IconData legIcon(LegMode? m) => ItineraryMockData.legIcon(m);

  static IconData kindIcon(StopKind k) => ItineraryMockData.kindIcon(k);

  static StopKind kindOfType(int type) => ItineraryMockData.kindOfType(type);

  static String? photoOf(String name) => ItineraryMockData.photoOf(name);
}
