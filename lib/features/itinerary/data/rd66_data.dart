import 'dart:math';

import 'package:flutter/material.dart';

import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/features/itinerary/presentation/rd56/rd56_data.dart';

class Rd66HourForecast {
  const Rd66HourForecast({required this.hour, required this.temperature, required this.rain});

  final int hour;
  final int temperature;
  final int rain;

  IconData get icon => rain >= 60
      ? Icons.umbrella_outlined
      : rain >= 30
          ? Icons.cloud_outlined
          : rain >= 10
              ? Icons.wb_cloudy
              : hour > 17 && rain < 30
                  ? Icons.nights_stay
                  : Icons.sunny;
}

class Rd66CityForecast {
  const Rd66CityForecast({required this.city, required this.area, required this.days});

  final String city;
  final String area;
  final List<List<Rd66HourForecast>> days;

  static const sampleCities = <String, Rd66CityForecast>{
    'Đà Nẵng': Rd66CityForecast(
      city: 'Đà Nẵng',
      area: 'Hải Châu',
      days: [
        [
          Rd66HourForecast(hour: 6, temperature: 24, rain: 5),
          Rd66HourForecast(hour: 7, temperature: 25, rain: 5),
          Rd66HourForecast(hour: 8, temperature: 26, rain: 5),
          Rd66HourForecast(hour: 9, temperature: 27, rain: 5),
          Rd66HourForecast(hour: 10, temperature: 28, rain: 10),
          Rd66HourForecast(hour: 11, temperature: 29, rain: 10),
          Rd66HourForecast(hour: 12, temperature: 30, rain: 20),
          Rd66HourForecast(hour: 13, temperature: 30, rain: 30),
          Rd66HourForecast(hour: 14, temperature: 29, rain: 70),
          Rd66HourForecast(hour: 15, temperature: 28, rain: 70),
          Rd66HourForecast(hour: 16, temperature: 27, rain: 40),
          Rd66HourForecast(hour: 17, temperature: 27, rain: 20),
          Rd66HourForecast(hour: 18, temperature: 26, rain: 10),
          Rd66HourForecast(hour: 19, temperature: 26, rain: 5),
          Rd66HourForecast(hour: 20, temperature: 25, rain: 5),
          Rd66HourForecast(hour: 21, temperature: 25, rain: 5),
        ],
        [
          Rd66HourForecast(hour: 6, temperature: 23, rain: 70),
          Rd66HourForecast(hour: 7, temperature: 23, rain: 80),
          Rd66HourForecast(hour: 8, temperature: 23, rain: 80),
          Rd66HourForecast(hour: 9, temperature: 24, rain: 80),
          Rd66HourForecast(hour: 10, temperature: 25, rain: 60),
          Rd66HourForecast(hour: 11, temperature: 26, rain: 40),
          Rd66HourForecast(hour: 12, temperature: 27, rain: 20),
          Rd66HourForecast(hour: 13, temperature: 28, rain: 10),
          Rd66HourForecast(hour: 14, temperature: 29, rain: 5),
          Rd66HourForecast(hour: 15, temperature: 29, rain: 5),
          Rd66HourForecast(hour: 16, temperature: 28, rain: 5),
          Rd66HourForecast(hour: 17, temperature: 27, rain: 5),
          Rd66HourForecast(hour: 18, temperature: 26, rain: 5),
          Rd66HourForecast(hour: 19, temperature: 25, rain: 5),
          Rd66HourForecast(hour: 20, temperature: 25, rain: 5),
          Rd66HourForecast(hour: 21, temperature: 24, rain: 5),
        ],
      ],
    ),
  };
}

class Rd66NearbyPlace {
  const Rd66NearbyPlace({
    required this.name,
    required this.address,
    required this.rating,
    required this.reviews,
    required this.km,
    required this.photo,
  });

  final String name;
  final String address;
  final String rating;
  final String reviews;
  final double km;
  final String photo;
}

class Rd66IndoorPlace {
  const Rd66IndoorPlace({
    required this.name,
    required this.address,
    required this.open,
    required this.close,
    required this.length,
  });

  final String name;
  final String address;
  final int open;
  final int close;
  final int length;
}

abstract final class Rd66Data {
  static const delayMinutes = 15;
  static const rainPercent = 60;

  static const nearby = <Rd66NearbyPlace>[
    Rd66NearbyPlace(
      name: 'Cà phê Sân Thượng',
      address: 'Bạch Đằng, Hải Châu, Đà Nẵng',
      rating: '4.5',
      reviews: '904',
      km: 1,
      photo: 'danang',
    ),
    Rd66NearbyPlace(
      name: 'Mì Quảng Bà Mua',
      address: 'Trần Bình Trọng, Hải Châu, Đà Nẵng',
      rating: '4.3',
      reviews: '5.118',
      km: 2,
      photo: 'miquang',
    ),
    Rd66NearbyPlace(
      name: 'Bãi biển Mỹ Khê',
      address: 'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng',
      rating: '4.7',
      reviews: '4.699',
      km: 3,
      photo: 'mykhe',
    ),
    Rd66NearbyPlace(
      name: 'Khu nghỉ Hàng Dừa',
      address: 'Trường Sa, Ngũ Hành Sơn, Đà Nẵng',
      rating: '4.8',
      reviews: '1.276',
      km: 6,
      photo: 'palms',
    ),
    Rd66NearbyPlace(
      name: 'Sơn Trà Marina',
      address: 'Hồ Xanh, Sơn Trà, Đà Nẵng',
      rating: '4.0',
      reviews: '3.732',
      km: 12,
      photo: 'sontra',
    ),
  ];

  static const indoor = <String, List<Rd66IndoorPlace>>{
    'Đà Nẵng': [
      Rd66IndoorPlace(
        name: 'Bảo tàng Mỹ thuật Đà Nẵng',
        address: '78 Lê Duẩn, Hải Châu, Đà Nẵng',
        open: 480,
        close: 1020,
        length: 90,
      ),
    ],
  };

  static final RegExp outdoorPattern = RegExp(
    r'biển|bãi|bán đảo|ngũ hành sơn|núi|thác|hồ |cầu|đồi|làng|phố cổ|mũi |suối|đảo',
    caseSensitive: false,
  );

  static String cityOf(Trip trip) => trip.destinations.isEmpty
      ? ''
      : trip.destinations.first.name;

  static String areaOf(Trip trip) =>
      Rd66CityForecast.sampleCities[cityOf(trip)]?.area ?? '';

  static Rd66CityForecast? forecastOf(Trip trip) =>
      Rd66CityForecast.sampleCities[cityOf(trip)];

  static int ceilToFive(int minutes) => ((minutes + 4) ~/ 5) * 5;

  static int floorToFive(int minutes) => (minutes ~/ 5) * 5;

  static int minutesFromLeg(LegMode? mode, String kmText) {
    if (mode == null) return 0;
    final km = double.tryParse(kmText.toLowerCase().replaceAll('km', '').trim().replaceAll(',', '.'));
    if (km == null) return 0;
    final raw = km * mode.minutesPerKm;
    return raw > 0 ? max(1, raw.round()) : 0;
  }

  static int? legMinutes(Stop? from, Stop to) {
    if (from == null || from.leg == null) return null;
    final minutes = minutesFromLeg(from.leg, Rd56Data.kmBetween(from, to));
    return minutes > 0 ? minutes : null;
  }

  static int? wetPercent(Trip trip, int dayOffset, int start, int length) {
    final forecast = forecastOf(trip);
    if (forecast == null) return null;
    if (dayOffset < 0 || dayOffset >= forecast.days.length) return null;
    final day = forecast.days[dayOffset];
    var highest = 0;
    for (final item in day) {
      final from = item.hour * 60;
      if (from < start + length && from + 60 > start) {
        highest = max(highest, item.rain);
      }
    }
    return highest;
  }

  static String partOfDay(int time, bool tomorrow) {
    final part = time < 660
        ? L10n.rd66Morning
        : time < 840
            ? L10n.rd66Noon
            : time < 1080
                ? L10n.rd66Afternoon
                : L10n.rd66Evening;
    return L10n.rd66TimePart(part, tomorrow);
  }

  static Rd66RainRisk? rainRisk(
    Trip trip,
    int todayIndex,
    int nowMinutes,
    Set<int> done,
    Set<int> keep,
  ) {
    for (var offset = 0; offset <= 1; offset++) {
      final dayIndex = todayIndex + offset;
      if (dayIndex >= trip.days.length) continue;
      for (final stop in trip.days[dayIndex].stops) {
        if (stop.pinned || stop.kind == StopKind.eat || !outdoorPattern.hasMatch(stop.name)) continue;
        if (keep.contains(stop.id)) continue;
        if (offset == 0 && (stop.time <= nowMinutes || done.contains(stop.id))) continue;
        final percent = wetPercent(trip, offset, stop.time, stop.length);
        if (percent != null && percent >= rainPercent) {
          return Rd66RainRisk(
            stop: stop,
            dayIndex: dayIndex,
            percent: percent,
            when: partOfDay(stop.time, offset > 0),
          );
        }
      }
    }
    return null;
  }
}

class Rd66RainRisk {
  const Rd66RainRisk({
    required this.stop,
    required this.dayIndex,
    required this.percent,
    required this.when,
  });

  final Stop stop;
  final int dayIndex;
  final int percent;
  final String when;
}

class Rd66NextInfo {
  const Rd66NextInfo({
    required this.dayStops,
    required this.index,
    this.stop,
    this.travelMinutes = 0,
    this.arrival = 0,
    this.late = 0,
    this.fromName,
    this.mode = LegMode.motorbike,
  });

  final List<Stop> dayStops;
  final int index;
  final Stop? stop;
  final int travelMinutes;
  final int arrival;
  final int late;
  final String? fromName;
  final LegMode mode;

  int get waitMinutes => stop == null ? 0 : stop!.time - (arrival - travelMinutes);

  int get leaveAt => stop == null
      ? 0
      : Rd66Data.floorToFive(stop!.time - travelMinutes);

  int? get legMinutes {
    if (stop == null || index <= 0) return null;
    return Rd66Data.legMinutes(dayStops[index - 1], stop!);
  }
}

abstract final class Rd66Logic {
  static Rd66NextInfo nextOf({
    required List<Stop> dayStops,
    required int nowMinutes,
    required bool located,
    required int? customTravelMinutes,
    required Set<int> done,
    LegMode defaultMode = LegMode.motorbike,
  }) {
    var index = dayStops.indexWhere((s) => s.time > nowMinutes && !done.contains(s.id));
    if (index < 0) index = dayStops.length;
    if (index >= dayStops.length) {
      return Rd66NextInfo(dayStops: dayStops, index: index);
    }
    final stop = dayStops[index];
    final previous = index > 0 ? dayStops[index - 1] : null;
    final linked = previous?.leg;
    final legMin = Rd66Data.legMinutes(previous, stop);
    final travel = located && customTravelMinutes != null && customTravelMinutes > 0
        ? customTravelMinutes
        : (legMin ?? 0);
    final arrival = nowMinutes + travel;
    final rawLate = located && travel > 0 ? arrival - stop.time : 0;
    final late = rawLate >= Rd66Data.delayMinutes ? rawLate : 0;
    final mode = located && customTravelMinutes != null && customTravelMinutes > 0
        ? LegMode.motorbike
        : linked ?? defaultMode;
    final from = located
        ? L10n.rd66FromYou
        : index > 0
            ? dayStops[index - 1].name
            : null;
    return Rd66NextInfo(
      dayStops: dayStops,
      index: index,
      stop: stop,
      travelMinutes: travel,
      arrival: arrival,
      late: late,
      fromName: from,
      mode: mode,
    );
  }

  static List<({Stop stop, int time})> shiftPlan(
    Rd66NextInfo info,
    int nowMinutes,
  ) {
    if (info.stop == null) return const [];
    var time = max(Rd66Data.ceilToFive(info.arrival), nowMinutes + 5);
    final out = <({Stop stop, int time})>[];
    for (final s in info.dayStops.skip(info.index)) {
      if (s.pinned && s.time < time) return const [];
      if (s.time < time) out.add((stop: s, time: time));
      time = max(s.time, time) + s.length;
    }
    return out;
  }

  static Rd66NearbyPlace? photoFor(Stop stop, List<Rd66NearbyPlace> nearby) {
    for (final p in nearby) {
      if (p.name == stop.name) return p;
    }
    return null;
  }

  static String photoKeyFor(Stop stop, Trip trip) {
    final nearby = photoFor(stop, Rd66Data.nearby);
    if (nearby != null) return nearby.photo;
    return PlaceImage.keyFor(Rd66Data.cityOf(trip));
  }

  static List<Rd66NearbyPlace> nearbyPlaces(
    Trip trip,
    List<Stop> allStops,
    LegMode mode,
  ) {
    final city = Rd66Data.cityOf(trip);
    final used = allStops.map((s) => s.name).toSet();
    final seen = <String>{};
    final out = <Rd66NearbyPlace>[];
    for (final p in Rd66Data.nearby) {
      if (!p.address.contains(city)) continue;
      if (p.address.contains('Hội An')) continue;
      if (used.contains(p.name) || !seen.add(p.name)) continue;
      out.add(p);
    }
    final sorted = <({Rd66NearbyPlace place, int minutes})>[
      for (final p in out)
        (place: p, minutes: Rd66Data.minutesFromLeg(mode, '${p.km} km')),
    ]..sort((a, b) => a.minutes.compareTo(b.minutes));
    return sorted.map((x) => x.place).toList();
  }
}

class Rd66DaySnapshot {
  Rd66DaySnapshot(this._stops);
  final List<Stop> _order = [];

  final List<Stop> _stops;
  final Map<int, (int time, LegMode? leg, String name, bool mine)> _original = {};

  void capture() {
    _order.addAll(_stops);
    for (final s in _stops) {
      _original[s.id] = (s.time, s.leg, s.name, s.mine);
    }
  }

  void restore() {
    _stops..clear()..addAll(_order);
    for (final s in _stops) {
      final saved = _original[s.id];
      if (saved == null) continue;
      s.time = saved.$1;
      s.leg = saved.$2;
      s.name = saved.$3;
      s.mine = saved.$4;
    }
  }
}
