import 'dart:math';

import 'package:flutter/material.dart';

import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mock_data.dart';

class Rd64CostItem {
  const Rd64CostItem(this.name, this.amount, this.note);

  final String name;
  final int? amount;
  final String note;
}

class Rd64CostGroup {
  const Rd64CostGroup({
    required this.index,
    required this.icon,
    required this.label,
    required this.items,
    required this.sum,
    required this.missing,
  });

  final int index;
  final IconData icon;
  final String label;
  final List<Rd64CostItem> items;
  final int sum;
  final int missing;

  String get displayAmount => sum != 0 || missing == 0 ? money(sum) : L10n.notIncluded;

  String? get missingLabel => missing > 0 && sum > 0 ? L10n.rd64MissingCount(missing) : null;
}

class Rd64Estimate {
  const Rd64Estimate({
    required this.people,
    required this.groups,
    required this.spare,
    required this.total,
    required this.missingGroups,
  });

  final int people;
  final List<Rd64CostGroup> groups;
  final int spare;
  final int total;
  final List<String> missingGroups;

  bool get incomplete => missingGroups.isNotEmpty;

  double shareOf(int amount, int max) => max <= 0 ? 0 : (amount / max * 100).clamp(0, 100);
}

abstract final class Rd64Data {
  static const Map<String, int> ticketPrices = {
    'Phố cổ': 120000,
    'Chùa Cầu': 0,
    'Làng rau Trà Quế': 35000,
    'Làng gốm Thanh Hà': 50000,
    'Bảo tàng Chăm': 60000,
    'Lớp nấu ăn Trà Quế': 350000,
    'Cầu Rồng': 0,
    'Bán đảo Sơn Trà': 0,
    'Hải đăng': 10000,
    'Tượng Chúa Kitô': 0,
    'Bạch Dinh': 15000,
    'Mũi Nghinh Phong': 0,
    'Bãi Sau': 0,
    'Bãi Trước': 0,
    'Hồ Mây': 80000,
  };

  static final RegExp freeAdmission = RegExp(
    r'^(dạo|cà phê|chợ|mua|về|nghỉ|biển|bãi|đi dạo|một điểm ngắm|gặp|cẩm nam|chè)',
    caseSensitive: false,
  );

  static const double _haversineRadiusKm = 6371;

  static double? _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    final dLat = (lat2 - lat1) * pi / 180;
    final dLon = (lon2 - lon1) * pi / 180;
    final halfLat = sin(dLat / 2);
    final halfLon = sin(dLon / 2);
    final a = halfLat * halfLat +
        cos(lat1 * pi / 180) * cos(lat2 * pi / 180) * halfLon * halfLon;
    return _haversineRadiusKm * 2 * asin(sqrt(a.clamp(0.0, 1.0)));
  }

  static final Map<String, (double, double)> _mockCoords = {
    'Bãi Sau': (10.3425, 107.0843),
    'Bãi Trước': (10.3408, 107.0745),
    'Hải đăng': (10.3435, 107.0790),
    'Tượng Chúa Kitô': (10.3268, 107.0808),
    'Bạch Dinh': (10.3336, 107.0737),
    'Mũi Nghinh Phong': (10.3330, 107.0855),
    'Hồ Mây': (10.3175, 107.0870),
    'Hòn Bà': (10.3275, 107.0927),
    'Bánh khọt Dì Tư': (10.3428, 107.0785),
    'Lẩu cá đuối Hai Lúa': (10.3435, 107.0829),
    'Bún riêu Cô Út': (10.3442, 107.0750),
    'Khách sạn Sóng Xanh': (10.3416, 107.0830),
    'Homestay Gió Biển': (10.3430, 107.0768),
    'Căn hộ Bãi Sau': (10.3419, 107.0850),
    'Phố cổ': (15.8775, 108.3350),
    'Chùa Cầu': (15.8770, 108.3265),
    'Làng rau Trà Quế': (15.8720, 108.3295),
    'Làng gốm Thanh Hà': (15.8840, 108.3380),
    'Cao lầu Cô Sáu': (15.8785, 108.3340),
    'Cơm gà Bà Lành': (15.8760, 108.3330),
    'Mì Quảng Chú Năm': (15.8810, 108.3310),
    'Cầu Rồng': (16.0597, 108.2263),
    'Bán đảo Sơn Trà': (16.0560, 108.2520),
    'Hải đăng Vũng Tàu': (10.3435, 107.0790),
    'Công viên Bãi Trước': (10.3408, 107.0745),
  };

  static String? kmBetweenStops(String from, String to) {
    final a = _mockCoords[from];
    final b = _mockCoords[to];
    if (a == null || b == null) return null;
    final km = _haversineKm(a.$1, a.$2, b.$1, b.$2);
    if (km == null) return null;
    return km < 0.1 ? '0.1' : km.toStringAsFixed(1);
  }

  static List<(IconData, String)> get groupMeta => [
    (Icons.directions_bus_outlined, L10n.rd64Transport),
    (Icons.bed_outlined, L10n.rd64Stay),
    (Icons.restaurant_outlined, L10n.rd64Food),
    (Icons.confirmation_number_outlined, L10n.rd64Tickets),
    (Icons.two_wheeler_outlined, L10n.rd64Parking),
  ];

  static const IconData reserveIcon = Icons.verified_user_outlined;

  static int? legFee(int? rate, String? kmText) {
    final km = double.tryParse(kmText?.replaceAll(',', '.') ?? '');
    if (km == null || km <= 0 || rate == null) return null;
    final raw = rate == 15000 && km * rate < 30000 ? 30000.0 : km * rate;
    return (raw / 1000).ceil() * 1000;
  }

  static const List<String> _mockKm = ['0.6', '3.1', '4.8'];

  static String kmBetween(int a, int b) =>
      _mockKm[(a + b) % _mockKm.length];

  static String legLabel(LegMode mode) => ItineraryMockData.legLabel(mode);

  static int? ticketPrice(Stop stop) {
    if (stop.budget != null) return stop.budget;
    final known = ticketPrices[stop.name];
    if (known != null) return known;
    if (freeAdmission.hasMatch(stop.name)) return 0;
    return null;
  }

  static Rd64Estimate estimate({
    required List<PlanDay> days,
    required int people,
    required String city,
    int stayIndex = 0,
  }) {
    final spendIndex = <String, int>{
      'đi bộ': 0,
      'xe máy': 1,
      'ô tô': 2,
      'taxi': 7,
    };
    final n = people < 1 ? 1 : people;
    final nights = days.length - 1;
    final rooms = (n / 2).ceil();
    final go = <Rd64CostItem>[];
    final stay = <Rd64CostItem>[];
    final eat = <Rd64CostItem>[];
    final see = <Rd64CostItem>[];
    final park = <int, int>{1: 0, 2: 0};
    final bed = ItineraryMockData.bedOptions(city);
    final bedPrice = bed.isEmpty
        ? null
        : bed[stayIndex.clamp(0, bed.length - 1)].price * 1000;
    final eatOptions = ItineraryMockData.eatOptions(city);
    final mealPrice = eatOptions.isEmpty ? null : eatOptions.first.price * 1000;
    final stops = days.expand((d) => d.stops).toList();
    final idOf = <String, int>{
      for (var i = 0; i < stops.length; i++) stops[i].name: i,
    };

    for (var d = 0; d < days.length; d++) {
      final dayStops = days[d].stops;
      for (var i = 0; i < dayStops.length; i++) {
        final s = dayStops[i];
        final next = i + 1 < dayStops.length ? dayStops[i + 1] : null;
        final legText = s.leg == null ? '' : legLabel(s.leg!);
        final explicitRate = s.leg == null ? null : spendIndex[legText.toLowerCase()];
        final hasKnownDistance =
            next != null && kmBetweenStops(s.name, next.name) != null;
        final rate = explicitRate ?? (hasKnownDistance ? 1 : null);
        final km = next == null || rate == null
            ? ''
            : kmBetweenStops(s.name, next.name) ??
                kmBetween(idOf[s.name] ?? 0, idOf[next.name] ?? 0);
        final fee = explicitRate != null
            ? legFee(rate, km)
            : (hasKnownDistance ? legFee(rate, km) : null);
        final isFood = s.kind == StopKind.eat || s.type == 0;
        final ticket = isFood
            ? 0
            : ticketPrice(s) ?? (freeAdmission.hasMatch(s.name) ? 0 : null);
        if (next != null && fee != 0) {
          go.add(Rd64CostItem('${s.name} – ${next.name}', fee, legText));
        }
        if (rate != null && park.containsKey(rate)) {
          park[rate] = (park[rate] ?? 0) + 1;
        }
        if (ticket != 0) {
          see.add(Rd64CostItem(
            s.name,
            s.budget ?? (ticket == null ? null : ticket * n),
            s.budget == null && ticket != null
                ? L10n.rd64TicketsCount(n, money(ticket))
                : '',
          ));
        }
      }
      for (final m in days[d].moves) {
        go.add(Rd64CostItem('${m.from} – ${m.to}', null, legLabel(m.mode)));
      }
      eat.add(Rd64CostItem(
        L10n.rd56Day(d + 1),
        mealPrice == null ? null : mealPrice * n * 3,
        mealPrice == null ? '' : L10n.rd64Meals(n, 3, money(mealPrice)),
      ));
    }
    if (nights > 0) {
      stay.add(Rd64CostItem(
        bed.isEmpty ? L10n.rd64Stay : bed[stayIndex.clamp(0, bed.length - 1)].name,
        bedPrice == null ? null : bedPrice * rooms * nights,
        bedPrice == null ? '' : L10n.rd64RoomsNights(rooms, nights),
      ));
    }
    final parking = <Rd64CostItem>[
      if ((park[1] ?? 0) > 0)
        Rd64CostItem(L10n.rd64Motorbike, park[1]! * 5000,
            L10n.rd64Times(park[1]!)),
      if ((park[2] ?? 0) > 0)
        Rd64CostItem(L10n.rd64Car, park[2]! * 20000,
            L10n.rd64Times(park[2]!)),
    ];

    final raw = <List<Rd64CostItem>>[go, stay, eat, see, parking];
    final groups = <Rd64CostGroup>[];
    for (var k = 0; k < raw.length; k++) {
      final items = raw[k];
      if (items.isEmpty) continue;
      groups.add(Rd64CostGroup(
        index: k,
        icon: groupMeta[k].$1,
        label: groupMeta[k].$2,
        items: items,
        sum: items.fold(0, (a, x) => a + (x.amount ?? 0)),
        missing: items.where((x) => x.amount == null).length,
      ));
    }
    final known = groups.fold(0, (a, g) => a + g.sum);
    final spare = ((known / 10000).ceil()) * 1000;
    final missingGroups = <String>[
      for (final g in groups)
        if (g.missing > 0) g.label.toLowerCase(),
    ];
    if (nights > 0 && groups.every((g) => g.index != 1)) {
      missingGroups.add(L10n.rd64Stay.toLowerCase());
    }
    return Rd64Estimate(
      people: n,
      groups: groups,
      spare: spare,
      total: known + spare,
      missingGroups: missingGroups,
    );
  }
}
