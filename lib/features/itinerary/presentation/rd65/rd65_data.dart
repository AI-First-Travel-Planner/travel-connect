import 'package:flutter/material.dart';

import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mock_data.dart';
import 'package:travel_connect/features/itinerary/presentation/rd56/rd56_data.dart';
import 'package:travel_connect/features/itinerary/presentation/rd64/rd64_data.dart';

enum Rd65Goal { near, cheap, sort }

enum Rd65By { min, fee }

class Rd65ChangeItem {
  const Rd65ChangeItem({
    this.day = -1,
    this.icon,
    this.title,
    this.from,
    this.to,
    this.saved,
    this.newDay,
    this.oldDay,
    this.beforeMin,
    this.afterMin,
    this.beforeFee,
    this.afterFee,
  });

  final int day;
  final IconData? icon;
  final String? title;
  final String? from;
  final String? to;
  final int? saved;
  final List<Stop>? newDay;
  final List<Stop>? oldDay;
  final int? beforeMin;
  final int? afterMin;
  final int? beforeFee;
  final int? afterFee;

  bool get isDayChange => newDay != null && oldDay != null;
}

class Rd65Skip {
  const Rd65Skip(this.day, this.reason);

  final int day;
  final String reason;
}

class Rd65Plan {
  const Rd65Plan({
    required this.goal,
    required this.by,
    required this.changes,
    required this.skips,
    required this.allPast,
    required this.km,
    required this.today,
  });

  final Rd65Goal goal;
  final Rd65By by;
  final List<Rd65ChangeItem> changes;
  final List<Rd65Skip> skips;
  final bool allPast;
  final Map<String, (int, double)> km;
  final int today;

  bool get hasBetter => changes.isNotEmpty;

  String get emptyTitle {
    if (allPast) return L10n.rd65NonePast;
    if (skips.isNotEmpty) return L10n.rd65NoneData;
    return switch (goal) {
      Rd65Goal.near => L10n.rd65NoneNear,
      Rd65Goal.cheap => L10n.rd65NoneCheap,
      Rd65Goal.sort => L10n.rd65NoneSort,
    };
  }

  String get emptyBody => skips.isNotEmpty && !allPast
      ? '${skips.map((s) => L10n.rd65SkipDay(s.day + 1, s.reason)).join('. ')}. ${L10n.rd65KeepSchedule}'
      : L10n.rd65KeepSchedule;
}

abstract final class Rd65Data {
  static const Map<int, int> _park = {1: 5000, 2: 20000};

  static String _key(String a, String b) {
    final l = [a, b]..sort();
    return '${l.first}|${l.last}';
  }

  static String _cityName = '';

  static (double, double)? _coordsOf(String name) {
    for (final entry in Rd56MapBase.of(_cityName).positions.entries) {
      if (entry.key == name) return (entry.value.x.toDouble(), entry.value.y.toDouble());
    }
    return null;
  }

  static (int, double)? _legKm(Stop a, Stop b) {
    final p = _coordsOf(a.name);
    final q = _coordsOf(b.name);
    if (p == null || q == null) return null;
    final dx = q.$1 - p.$1;
    final dy = q.$2 - p.$2;
    final km = (dx * dx + dy * dy > 0 ? (dx * dx + dy * dy) : 0.04) * 0.0035;
    if (km < 0.2) return (0, 0.2);
    return (km <= 1 ? 0 : 1, km);
  }

  static Map<String, (int, double)> seed(List<PlanDay> days, String city) {
    _cityName = city;

    final m = <String, (int, double)>{};
    for (final day in days) {
      final stops = day.stops;
      for (var i = 0; i + 1 < stops.length; i++) {
        final a = stops[i];
        final b = stops[i + 1];
        final text = Rd64Data.kmBetweenStops(a.name, b.name);
        final parsed = text == null ? null : double.tryParse(text);
        final rate = a.leg == null ? null : _rateOf(a.leg!);
        final km = parsed ?? _legKm(a, b)?.$2;
        if (km != null && km > 0) {
          m[_key(a.name, b.name)] = (rate ?? (km <= 1 ? 0 : 1), km);
        }
      }
    }
    return m;
  }
  static int? _rateOf(LegMode mode) => switch (mode) {
        LegMode.walk => 0,
        LegMode.motorbike => 1,
        LegMode.car => 2,
        LegMode.taxi => 7,
        _ => null,
      };

  static (int, double)? _leg(
    Stop a,
    Stop b,
    Map<String, (int, double)> m,
    List<Stop> all,
  ) {
    final explicitRate = a.leg == null ? null : _rateOf(a.leg!);
    final explicitDest = a.leg == null ? null : all.nameOfLeg(a.leg!);
    if (explicitRate != null && explicitDest == b.name) {
      final text = Rd64Data.kmBetweenStops(a.name, b.name);
      final km = text == null ? null : double.tryParse(text);
      if (km != null && km > 0) return (explicitRate, km);
    }
    final known = m[_key(a.name, b.name)];
    if (known != null) return known;
    return _legKm(a, b);
  }

  static (int minutes, int fee, List<LegMode> modes)? _dayMetrics(
    List<Stop> day,
    Map<String, (int, double)> m,
    List<Stop> all,
  ) {
    if (day.isEmpty) return (0, 0, <LegMode>[]);
    var minutes = 0;
    var fee = 0;
    final modes = <LegMode>[];
    for (var i = 0; i + 1 < day.length; i++) {
      final l = _leg(day[i], day[i + 1], m, all);
      if (l == null) return null;
      final mode = switch (l.$1) {
        0 => LegMode.walk,
        1 => LegMode.motorbike,
        2 => LegMode.car,
        _ => LegMode.taxi,
      };
      final min = mode.minutesFor(l.$2).round();
      final cost = mode.costFor(l.$2);
      if (min <= 0 || cost == null) return null;
      minutes += min;
      fee += cost + (_park[l.$1] ?? 0);
      modes.add(mode);
    }
    return (minutes, fee, modes);
  }

  static List<Stop> _copyDay(List<Stop> day) => day.map((s) => s.clone()).toList();

  static List<PlanDay> _apply(List<PlanDay> days, List<Rd65ChangeItem> changes) {
    final out = days.map((d) => PlanDay(date: d.date, stops: _copyDay(d.stops), moves: List.of(d.moves))).toList();
    for (final c in changes) {
      if (c.day == -1) {
        out[0] = PlanDay(date: out[0].date, stops: out[0].stops, moves: out[0].moves);
      } else if (c.newDay != null && c.day < out.length) {
        final old = out[c.day];
        out[c.day] = PlanDay(date: old.date, stops: _copyDay(c.newDay!), moves: List.of(old.moves));
      }
    }
    return out;
  }

  static bool _worseWarnings(List<Stop> day) {
    int count(List<Stop> l) {
      var n = 0;
      for (var i = 0; i < l.length; i++) {
        final s = l[i];
        final next = i + 1 < l.length ? l[i + 1] : null;
        if (s.time + s.length > 21 * 60) n++;
        if (next != null && s.time + s.length > next.time) n++;
        if (s.openHours != null &&
            (s.time < s.openHours!.$1 || s.time + s.length > s.openHours!.$2)) {
          n++;
        }
      }
      return n;
    }
    return count(day) > 0;
  }
  static bool _eateryUsed(List<Stop> day, Stop x, int option, List<NamedOption> eats) {
    final name = eats[option].name;
    return day.any((s) => s != x && s.name == name);
  }

  static List<Stop> _eatSwap(
    List<Stop> day,
    int index,
    int option,
    List<NamedOption> eats,
  ) {
    final out = _copyDay(day);
    final e = out[index];
    e.name = eats[option].name;
    e.address = ItineraryMockData.addresses[eats[option].name] ?? e.address;
    e.leg = null;
    if (index > 0) out[index - 1].leg = null;
    return out;
  }

  static ({List<Stop> day, int minutes, int fee}) _bestOrder(
    List<Stop> original,
    Map<String, (int, double)> m,
    List<Stop> all,
    Rd65By by,
    bool swapEateries,
    List<NamedOption> eats,
  ) {
    double value((int minutes, int fee) r) => by == Rd65By.min
        ? r.$1 + r.$2 / 1e7
        : r.$2 + r.$1 / 1e7;

    var cur = _copyDay(original);
    final at0 = _dayMetrics(cur, m, all);
    if (at0 == null) return (day: cur, minutes: 0, fee: 0);
    var at = (at0.$1, at0.$2);
    for (var go = true; go;) {
      ({List<Stop> day, int minutes, int fee})? top;
      void look(List<Stop> n) {
        final r = _dayMetrics(n, m, all);
        if (r == null) return;
        if ((by == Rd65By.min ? r.$1 < at.$1 : r.$2 < at.$2) &&
            !_worseWarnings(n) &&
            (top == null || value((r.$1, r.$2)) < value((top!.minutes, top!.fee)))) {
          top = (day: n, minutes: r.$1, fee: r.$2);
        }
      }
      for (var i = 0; i < cur.length; i++) {
        final x = cur[i];
        final free = !x.pinned && x.kind != StopKind.eat;
        if (free) {
          for (var k = i + 1; k < cur.length; k++) {
            final y = cur[k];
            if (y.pinned || y.kind == StopKind.eat) continue;
            final n = _copyDay(cur);
            final a = n[i];
            final b = n[k];
            final ai = a.clone();
            final bi = b.clone();
            a
              ..name = bi.name
              ..address = bi.address
              ..kind = bi.kind
              ..entryFee = bi.entryFee
              ..openHours = bi.openHours
              ..budget = bi.budget
              ..pinned = bi.pinned
              ..mine = bi.mine
              ..type = bi.type
              ..time = bi.time;
            b
              ..name = ai.name
              ..address = ai.address
              ..kind = ai.kind
              ..entryFee = ai.entryFee
              ..openHours = ai.openHours
              ..budget = ai.budget
              ..pinned = ai.pinned
              ..mine = ai.mine
              ..type = ai.type
              ..time = ai.time;            n[i].leg = null;
            if (i > 0) n[i - 1].leg = null;
            n[k].leg = null;
            if (k > 0) n[k - 1].leg = null;
            look(n);
          }
        }
        if (swapEateries && x.kind == StopKind.eat && !x.pinned && !x.mine) {
          for (var o = 0; o < eats.length; o++) {
            if (o == eats.indexWhere((e) => e.name == x.name)) continue;
            if (_eateryUsed(cur, x, o, eats)) continue;
            look(_eatSwap(cur, i, o, eats));
          }
        }
      }
      if (top != null) {
        cur = top!.day;
        at = (top!.minutes, top!.fee);
        go = true;
      }
    }
    return (day: cur, minutes: at.$1, fee: at.$2);
  }

  static Rd65Plan make({
    required List<PlanDay> days,
    required Rd65Goal goal,
    required Rd65By by,
    required int people,
    required String city,
    required int stayIndex,
    int? budget,
    int today = -1,
  }) {
    final m = seed(days, city);
    final all = days.expand((d) => d.stops).toList();
    final eats = ItineraryMockData.eatOptions(city);
    final bed = ItineraryMockData.bedOptions(city);
    final changes = <Rd65ChangeItem>[];
    final skips = <Rd65Skip>[];
    final baseCost = Rd64Data.estimate(
      days: days,
      people: people,
      city: city,
      stayIndex: stayIndex,
    ).total;


    if (goal == Rd65Goal.cheap) {
      for (var d = 0; d < days.length; d++) {
        if (d <= today || days[d].stops.isEmpty) continue;
        final day = days[d].stops;
        final eatIdx = day.indexWhere((s) => s.kind == StopKind.eat);
        if (eatIdx >= 0 && !day[eatIdx].pinned && eats.isNotEmpty) {
          final curIdx = eats.indexWhere((e) => e.name == day[eatIdx].name);
          var best = curIdx < 0 ? 0 : curIdx;
          for (var o = 0; o < eats.length; o++) {
            if (eats[o].price < eats[best].price && !_eateryUsed(day, day[eatIdx], o, eats)) {
              best = o;
            }
          }
          if (best != curIdx && eats[best].name != day[eatIdx].name) {
            changes.add(Rd65ChangeItem(
              day: d,
              icon: Icons.restaurant_outlined,
              title: L10n.rd65EatDay(d + 1),
              from: day[eatIdx].name,
              to: eats[best].name,
            ));
          }
        }
        final cheapLegs = <int>[];
        for (var i = 0; i + 1 < day.length; i++) {
          final l = _leg(day[i], day[i + 1], m, all);
          if (l == null) continue;
          final target = l.$2 <= 1 ? 0 : 1;
          if (_rateOf(day[i].leg ?? LegMode.motorbike) != target || day[i].leg == null) {
            cheapLegs.add(i);
          }
        }
        if (cheapLegs.isNotEmpty) {
          final fromModes = <String>{};
          final toModes = <String>{};
          for (final i in cheapLegs) {
            final l = _leg(day[i], day[i + 1], m, all)!;
            fromModes.add(ItineraryMockData.legLabel(
                l.$1 == 0 ? LegMode.walk : l.$1 == 1 ? LegMode.motorbike : l.$1 == 2 ? LegMode.car : LegMode.taxi));
            toModes.add(ItineraryMockData.legLabel(l.$2 <= 1 ? LegMode.walk : LegMode.motorbike));
          }
          changes.add(Rd65ChangeItem(
            day: d,
            icon: Icons.directions_outlined,
            title: L10n.rd65TravelDay(d + 1),
            from: fromModes.join(', '),
            to: toModes.join(', '),
          ));
        }
      }
      if (days.length > 1 && today < 0 && bed.length > 1) {
        var best = stayIndex.clamp(0, bed.length - 1);
        for (var i = 0; i < bed.length; i++) {
          if (bed[i].price < bed[best].price) best = i;
        }
        if (best != stayIndex) {
          changes.insert(0, Rd65ChangeItem(
            icon: Icons.bed_outlined,
            title: L10n.rd65Stay,
            from: bed[stayIndex.clamp(0, bed.length - 1)].name,
            to: bed[best].name,
          ));
        }
      }
      int costOf(List<Rd65ChangeItem> items) {
        final bedItem = items.firstWhereOrNull((c) => c.icon == Icons.bed_outlined);
        final stay = bedItem == null
            ? stayIndex
            : bed.indexWhere((b) => b.name == bedItem.to).clamp(0, bed.length - 1);
        return Rd64Data.estimate(
          days: _apply(days, items),
          people: people,
          city: city,
          stayIndex: stay,
        ).total;
      }

      final kept = <Rd65ChangeItem>[];
      for (final c in changes) {
        if (costOf([...kept, c]) < baseCost) kept.add(c);
      }
      for (var i = 0; i < kept.length; i++) {
        kept[i] = Rd65ChangeItem(
          day: kept[i].day,
          icon: kept[i].icon,
          title: kept[i].title,
          from: kept[i].from,
          to: kept[i].to,
          saved: costOf(kept.take(i).toList()) - costOf(kept.take(i + 1).toList()),
        );
      }

      return Rd65Plan(
        goal: goal,
        by: by,
        changes: kept,
        skips: skips,
        allPast: today >= days.length - 1,
        km: m,
        today: today,
      );
    }

    for (var d = 0; d < days.length; d++) {
      if (d <= today || days[d].stops.length < 2) continue;
      if (days[d].moves.isNotEmpty) {
        skips.add(Rd65Skip(d, L10n.rd65SkipMoves));
        continue;
      }
      final before = _dayMetrics(days[d].stops, m, all);
      if (before == null) {
        skips.add(Rd65Skip(d, L10n.rd65SkipData));
        continue;
      }
      if (goal == Rd65Goal.sort && days[d].stops.any((s) => s.pinned)) {
        continue;
      }      final best = _bestOrder(days[d].stops, m, all, by, goal == Rd65Goal.near, eats);
      final better = by == Rd65By.min ? best.minutes < before.$1 : best.fee < before.$2;
      if (better) {
        changes.add(Rd65ChangeItem(
          day: d,
          beforeMin: before.$1,
          afterMin: best.minutes,
          beforeFee: before.$2,
          afterFee: best.fee,
          oldDay: days[d].stops,
          newDay: best.day,
        ));
      }
    }
    return Rd65Plan(
      goal: goal,
      by: by,
      changes: changes,
      skips: skips,
      allPast: today >= days.length - 1,
      km: m,
      today: today,
    );
  }

  static (int minutes, int fee) sumMetrics(
    List<PlanDay> days,
    Map<String, (int, double)> m,
  ) {
    final all = days.expand((d) => d.stops).toList();
    var min = 0;
    var fee = 0;
    for (final day in days) {
      final r = _dayMetrics(day.stops, m, all);
      if (r != null) {
        min += r.$1;
        fee += r.$2;
      }
    }
    return (min, fee);
  }

  static String formatMinutes(int minutes) {
    if (minutes <= 0) return L10n.rd65ZeroMinutes;
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return [if (h > 0) '$h ${L10n.rd65Hours}', if (m > 0) '$m ${L10n.rd65Minutes}'].join(' ');
  }

  static String clock(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

  static String goalLabel(Rd65Goal goal) => switch (goal) {
        Rd65Goal.near => L10n.rd65GoalNear,
        Rd65Goal.cheap => L10n.rd65GoalCheap,
        Rd65Goal.sort => L10n.rd65GoalSort,
      };
}

extension _StopNameOf on List<Stop> {
  String? nameOfLeg(LegMode? mode) => mode == null ? null : firstWhere(
        (s) => s.leg == mode,
        orElse: () => first,
      ).name;
}

extension _FirstWhereOrNull<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}
