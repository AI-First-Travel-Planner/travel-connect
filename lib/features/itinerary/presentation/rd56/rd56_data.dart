import 'dart:math';

import 'package:flutter/material.dart';

import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/features/itinerary/presentation/rd56/rd56_painter.dart';

class Rd56MapBase {
  const Rd56MapBase({
    required this.turn,
    required this.yAxis,
    this.sea,
    this.land,
    this.green,
    this.river = const [],
    required this.horizontal,
    required this.vertical,
    required this.main,
    required this.labels,
    required this.positions,
  });

  final double turn;
  final double yAxis;
  final String? sea;
  final String? land;
  final String? green;
  final List<String> river;
  final List<(double, double, double)> horizontal;
  final List<(double, double, double)> vertical;
  final String main;
  final List<(String, double, double, bool)> labels;
  final Map<String, Rd56PointSpec> positions;

  static const _hoianSea =
      'M-1500 -2500V-1100L-400 -290L250 100C330 150 250 -120 420 -170C600 -210 610 90 440 220L980 610L1500 900C1620 970 1650 1000 1650 1080V3500H4000V-2500Z';
  static const _vungtauLand =
      'M-2500 -2500H4500V100H1600C1350 150 1260 500 1240 900C1230 1200 1130 1330 980 1430C930 1560 820 1580 800 1440C780 1250 640 1150 640 1000C560 820 430 720 460 520C480 300 300 160 -2500 120ZM1000 1470C1030 1440 1070 1470 1050 1500S990 1510 1000 1470Z';

  static const plain = Rd56MapBase(
    turn: -6,
    yAxis: 1110,
    river: ['M-1500 1500C0 1380 700 1560 1200 1480S2400 1200 3500 1300'],
    green: 'M560 620C700 560 860 640 820 780S620 900 560 800Z',
    horizontal: [
      (930, 700, 1340),
      (1020, 700, 1340),
      (1200, 700, 1340),
      (1290, 700, 1340),
    ],
    vertical: [
      (760, 930, 1290),
      (860, 930, 1290),
      (1080, 930, 1290),
      (1180, 930, 1290),
      (1280, 930, 1290),
    ],
    main: 'M-1500 1110H3500M980 -1500V2600M-1500 560C200 700 700 400 3500 620',
    labels: [('Trung tâm', 1030, 1155, true)],
    positions: {
      'Quán cơm Mẹ Nấu': Rd56PointSpec(860, 1020),
      'Bếp Nhà Quê': Rd56PointSpec(1180, 1200),
      'Bún Cô Hạnh': Rd56PointSpec(1080, 930),
    },
  );

  static const Map<String, Rd56MapBase> cities = {
    'Hội An': Rd56MapBase(
      turn: -9,
      yAxis: 1110,
      sea: _hoianSea,
      river: [
        'M-1500 1620C-500 1500 100 1380 420 1430S900 1440 1100 1425S1500 1300 1800 1180',
        'M560 1440C700 1640 1000 1660 1240 1560S1500 1380 1800 1180',
      ],
      green:
          'M640 720C760 690 900 740 890 860S740 990 640 930S540 750 640 720ZM320 -120C400 -170 520 -120 500 -20S360 40 330 -10ZM1250 1180C1360 1150 1450 1180 1420 1260S1270 1290 1250 1180Z',
      horizontal: [
        (1040, 780, 1300),
        (1180, 780, 1300),
        (1250, 780, 1300),
        (1310, 780, 1300),
        (1360, 780, 1300),
        (850, 860, 980),
      ],
      vertical: [
        (820, 1040, 1360),
        (900, 1040, 1360),
        (1060, 1040, 1360),
        (1140, 1040, 1620),
        (1230, 1040, 1360),
      ],
      main:
          'M-1500 1110H1560M980 640V1360M420 -90V1110M1300 1040V1360M-900 -550L420 270L980 640L1480 930L1560 1110M260 270H420',
      labels: [
        ('An Hội', 900, 1530, false),
        ('Sông Thu Bồn', 480, 1440, false),
        ('Cẩm Châu', 1420, 1070, false),
        ('Cẩm Hà', 600, 1010, false),
        ('Biển Đông', 1400, 660, false),
        ('Trần Phú', 1230, 1250, true),
        ('Thái Phiên', 1180, 1040, true),
      ],
      positions: {
        'Phố cổ': Rd56PointSpec(1060, 1250),
        'Chùa Cầu': Rd56PointSpec(820, 1250),
        'Cao lầu Cô Sáu': Rd56PointSpec(980, 1040),
        'Cơm gà Bà Lành': Rd56PointSpec(1140, 1180, above: true),
        'Mì Quảng Chú Năm': Rd56PointSpec(900, 1110),
        'Cà phê Góc Phố': Rd56PointSpec(900, 1310),
        'Chợ Hội An': Rd56PointSpec(1230, 1310),
        'Làng rau Trà Quế': Rd56PointSpec(860, 850, vertical: 980),
        'Biển An Bàng': Rd56PointSpec(980, 640, vertical: 980),
        'Làng gốm Thanh Hà': Rd56PointSpec(420, 1110),
        'Ngũ Hành Sơn': Rd56PointSpec(420, 660, vertical: 420),
        'Biển Mỹ Khê': Rd56PointSpec(420, 270, vertical: 420),
        'Bảo tàng Chăm': Rd56PointSpec(260, 270, vertical: 420),
        'Cầu Rồng': Rd56PointSpec(340, 270, vertical: 420),
        'Bán đảo Sơn Trà': Rd56PointSpec(420, -50, vertical: 420),
      },
    ),
    'Vũng Tàu': Rd56MapBase(
      turn: 0,
      yAxis: 800,
      sea: '',
      land: _vungtauLand,
      green:
          'M500 440C580 360 680 420 660 540S540 700 500 600ZM740 1090C840 1060 930 1140 920 1280S830 1400 780 1300Z',
      horizontal: [
        (620, 700, 1180),
        (710, 700, 1180),
        (900, 700, 1180),
        (1000, 700, 1180),
        (520, 620, 700),
      ],
      vertical: [
        (780, 620, 1000),
        (940, 620, 1000),
        (1020, 620, 1000),
        (1100, 620, 1000),
      ],
      main:
          'M700 800H1180M1180 -600V1060C1170 1240 1060 1340 940 1380M860 -600V1480M700 520V1000C700 1100 760 1200 860 1260M860 1380H940M860 1480H1020',
      labels: [
        ('Núi Lớn', 570, 610, false),
        ('Núi Nhỏ', 800, 1330, false),
        ('Bãi Sau', 1320, 980, false),
        ('Bãi Trước', 600, 960, false),
        ('Biển Đông', 1400, 1400, false),
      ],
      positions: {
        'Bãi Sau': Rd56PointSpec(1180, 1000),
        'Bãi Trước': Rd56PointSpec(700, 900),
        'Hải đăng': Rd56PointSpec(860, 1200, vertical: 860),
        'Tượng Chúa Kitô': Rd56PointSpec(940, 1380, vertical: 860),
        'Mũi Nghinh Phong': Rd56PointSpec(860, 1480, vertical: 860),
        'Hòn Bà': Rd56PointSpec(1020, 1480, vertical: 860),
        'Bạch Dinh': Rd56PointSpec(700, 620),
        'Hồ Mây': Rd56PointSpec(620, 520, vertical: 700),
        'Chợ Xóm Lưới': Rd56PointSpec(780, 620),
        'Bánh khọt Dì Tư': Rd56PointSpec(940, 710),
        'Lẩu cá đuối Hai Lúa': Rd56PointSpec(860, 620),
        'Bún riêu Cô Út': Rd56PointSpec(1020, 800),
      },
    ),
  };

  static Rd56MapBase of(String city) => cities[city] ?? plain;

  static Rd56MapBase ofTrip(Trip trip) =>
      trip.destinations.isEmpty ? plain : of(trip.destinations.first.name);

  String smallRoads() => [
        for (final h in horizontal) 'M${h.$2} ${h.$1}H${h.$3}',
        for (final v in vertical) 'M${v.$1} ${v.$2}V${v.$3}',
      ].join('');

  List<Rd56Route> routesOf(List<Rd56Place> places, Color Function(int) dayColor) {
    final out = <Rd56Route>[];
    for (var i = 0; i + 1 < places.length; i++) {
      final a = places[i];
      final b = places[i + 1];
      final leg = a.stop.leg;
      if (a.point == null ||
          b.point == null ||
          a.dayIndex != b.dayIndex ||
          leg == null ||
          leg.minutesPerKm == 0) {
        continue;
      }
      final path = waypoints(a.point!, b.point!)
          .map((p) => '${p.dx.toStringAsFixed(1)} ${p.dy.toStringAsFixed(1)}')
          .join('L');
      out.add(Rd56Route('M$path', dayColor(a.dayIndex)));
    }
    return out;
  }

  List<Offset> waypoints(Rd56PointSpec a, Rd56PointSpec b) {
    final y = yAxis;
    Offset xy(double cx, double cy) => Offset(cx, cy);
    final A = xy(a.x, a.y);
    final B = xy(b.x, b.y);
    final as = a.vertical;
    final bs = b.vertical;
    List<Offset> out(double px, double py, double? s) =>
        s == null ? [xy(px, py)] : [xy(px, py), xy(s, py), xy(s, y)];
    if (as != null && as == bs) {
      return [A, xy(as, a.y), xy(as, b.y), B];
    }
    if (as == null && bs == null) {
      final corner = a.y == y ? xy(b.x, y) : b.y == y ? xy(a.x, y) : xy(a.x, b.y);
      return [A, corner, B];
    }
    final p = out(a.x, a.y, as);
    final q = out(b.x, b.y, bs).reversed.toList();
    final endP = p.last;
    final startQ = q.first;
    return [
      ...p,
      if (as == null) xy(endP.dx, y),
      if (bs == null) xy(startQ.dx, y),
      ...q,
    ];
  }

  Offset spin(Rd56PointSpec p) {
    final r = turn * pi / 180;
    final u = p.x - 980;
    final v = p.y - 1180;
    return Offset(
      980 + u * cos(r) - v * sin(r),
      1180 + u * sin(r) + v * cos(r),
    );
  }

  Offset spinXY(double x, double y) {
    final r = turn * pi / 180;
    final u = x - 980;
    final v = y - 1180;
    return Offset(
      980 + u * cos(r) - v * sin(r),
      1180 + u * sin(r) + v * cos(r),
    );
  }
}

class Rd56PointSpec {
  const Rd56PointSpec(this.x, this.y, {this.vertical, this.above = false});

  final double x;
  final double y;
  final double? vertical;
  final bool above;

  factory Rd56PointSpec.fromManual((int, int) at) => Rd56PointSpec(
        (at.$1 - 980) / 0.5 + 980,
        (at.$2 - 1180) / 0.5 + 1180,
      );
}

class Rd56Place {
  const Rd56Place({
    required this.stop,
    required this.dayIndex,
    required this.orderInDay,
    required this.point,
    required this.label,
  });

  final Stop stop;
  final int dayIndex;
  final int orderInDay;
  final Rd56PointSpec? point;
  final String label;

  bool get located => point != null;
  bool get labelAbove => point?.above ?? false;
}

abstract final class Rd56Data {
  static final Set<String> lostStops = <String>{};
  static const String defaultLostStop = 'Chợ Hội An';

  static const kmChoices = ['0.6 km', '3.1 km', '4.8 km'];

  static Rd56MapBase baseFor(Trip trip) => Rd56MapBase.ofTrip(trip);

  static String kmBetween(Stop from, Stop to) =>
      kmChoices[(from.id + to.id) % kmChoices.length];

  static String legModeLabel(LegMode mode) => switch (mode) {
    LegMode.walk => 'Đi bộ',
    LegMode.motorbike => 'Xe máy',
    LegMode.car => 'Ô tô',
    LegMode.coach => 'Xe khách',
    LegMode.train => 'Tàu hoả',
    LegMode.boat => 'Tàu thuỷ',
    LegMode.plane => 'Máy bay',
    LegMode.taxi => 'Taxi, xe công nghệ',
  };

  static String kindLabel(int kind) {
    const labels = [
      'Ăn uống',
      'Chỗ ở',
      'Bãi biển',
      'Điểm đến',
      'Mua sắm',
      'Tâm linh',
      'Thiên nhiên',
      'Giải trí',
    ];
    return labels[kind.clamp(0, labels.length - 1)];
  }

  static int? legMinutes(LegMode mode, String kmText) {
    final km = double.tryParse(kmText.replaceAll(',', '.'));
    if (km == null) return null;
    final min = (km * mode.minutesPerKm).round();
    return min > 0 ? min : null;
  }

  static List<Rd56Place> placesOf(Trip trip, int dayFilter) {
    final base = Rd56MapBase.ofTrip(trip);
    final out = <Rd56Place>[];
    for (var d = 0; d < trip.days.length; d++) {
      if (dayFilter >= 0 && dayFilter != d) continue;
      final stops = trip.days[d].stops;
      for (var i = 0; i < stops.length; i++) {
        final s = stops[i];
        final point = lostStops.contains(s.name)
            ? null
            : (s.mine ? null : base.positions[s.name]);
        out.add(Rd56Place(
          stop: s,
          dayIndex: d,
          orderInDay: i,
          point: point,
          label: dayFilter < 0 ? '${d + 1}·${i + 1}' : '${i + 1}',
        ));
      }
    }
    return out;
  }
}
