import '../../../core/utils/format.dart' show clock, money;
import '../../trips/data/rd13_data.dart';
import 'package:flutter/material.dart' show Color, IconData, Icons, Offset;

import '../../../core/l10n/strings.dart';
import '../../../features/itinerary/presentation/rd56/rd56_data.dart';
import '../data/rd04_data.dart';
import '../data/rd08_data.dart';
import '../data/rd09_data.dart';
import '../data/rd10_data.dart';
import '../../../core/design_system/tokens/app_colors.dart';

class Rd02City {
  const Rd02City(this.name, this.photo);

  final String name;
  final String photo;
}

class Rd02Spot {
  const Rd02Spot({
    required this.name,
    this.photo,
    this.rating,
    this.reviews = '',
    this.distance = '',
    this.address,
    required this.food,
  });

  final String name;
  final String? photo;
  final double? rating;
  final String reviews;
  final String distance;
  final String? address;
  final bool food;

  IconData get icon => food ? Icons.restaurant : Icons.account_balance;
}

class Rd02Tour {
  const Rd02Tour({
    required this.name,
    required this.photo,
    required this.price,
    required this.rating,
    required this.reviews,
  });

  final String name;
  final String photo;
  final int price;
  final double rating;
  final String reviews;
}

class Rd02TripCard {
  const Rd02TripCard({required this.trip});

  final Rd10SharedTrip trip;
  String get id => trip.id;
  String get name => trip.title;
  String get photo => trip.pics.first;
  String get author => trip.author;
  int get days => trip.day.length;
  int get stops => trip.day.fold<int>(
        0,
        (sum, line) => sum + line.split(',').where((x) => x.trim().isNotEmpty).length,
      );
  int get people => trip.people;
}

class Rd02Pin {
  const Rd02Pin({
    required this.name,
    required this.icon,
    required this.point,
    this.face,
    this.avatarTone,
    this.action,
    this.actionValue,
  });

  final String name;
  final IconData icon;
  final Offset point;
  final String? face;
  final String? avatarTone;
  final String? action;
  final String? actionValue;
}

class Rd02Layer {
  const Rd02Layer(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class Rd02State {
  Rd02State({
    this.city = Rd02Data.defaultCity,
    this.layer = 0,
    Set<String> saved = const <String>{},
    List<String> recent = const ['Vũng Tàu'],
  })  : _expanded = false,
        _filter = 0,
        _moved = false,
        _location = null,
        _saved = Set<String>.of(saved),
        _recent = List<String>.of(recent);

  String city;
  int layer;
  bool _expanded;
  int _filter;
  bool _moved;
  bool? _location;
  final Set<String> _saved;
  final List<String> _recent;

  bool get expanded => _expanded;
  int get filter => _filter;
  bool get moved => _moved;
  bool? get location => _location;
  List<String> get recent => _recent;
  Set<String> get saved => _saved;

  void selectLayer(int value) {
    layer = value;
    _filter = 0;
    _expanded = false;
    _moved = false;
  }

  void setFilter(int value) => _filter = value;

  void toggleExpanded() => _expanded = !_expanded;

  void collapse() => _expanded = false;

  void setMoved(bool value) => _moved = value;

  void allowLocation() => _location = true;

  void denyLocation() => _location = false;

  bool toggleSaved(String name) {
    if (_saved.add(name)) return true;
    _saved.remove(name);
    return false;
  }

  void chooseCity(String name, String previous) {
    if (name != previous) {
      _recent.removeWhere((x) => x == previous || x == name);
      _recent.insert(0, previous);
      if (_recent.length > 5) _recent.removeRange(5, _recent.length);
    }
    city = name;
    _filter = 0;
    _expanded = false;
    _moved = false;
  }

  void clearRecent() => _recent.clear();
}

abstract final class Rd02Data {
  static const String defaultCity = 'Hội An';
  static const String nearCity = 'Hội An';
  static const String nearSignal = '__near__';
  static const double collapsedHeight = 330;
  static const double expandedHeight = 628;

  static const cities = <Rd02City>[
    Rd02City('Đà Lạt', 'dalat'),
    Rd02City('Hội An', 'hoianst'),
    Rd02City('Vũng Tàu', 'vungtau'),
    Rd02City('Huế', 'hue'),
    Rd02City('Đà Nẵng', 'danang'),
    Rd02City('Nha Trang', 'nhatrang'),
    Rd02City('Hà Nội', 'hanoi'),
    Rd02City('Hà Tiên', 'hatien'),
    Rd02City('Hồ Chí Minh', 'hcm'),
  ];

  static List<Rd02Layer> get layers => <Rd02Layer>[
    Rd02Layer('Đề xuất', Icons.auto_awesome, AppColors.mapDay[0]),
    Rd02Layer('Bạn bè', Icons.groups, AppColors.mapDay[2]),
    Rd02Layer('Sự kiện', Icons.celebration, AppColors.mapDay[1]),
    Rd02Layer('Tham quan', Icons.account_balance, AppColors.mapDay[3]),
    Rd02Layer('Ăn uống', Icons.restaurant, AppColors.mapDay[4]),
    Rd02Layer('Tour & vé', Icons.confirmation_number, AppColors.mapDay[5]),
    Rd02Layer('Lịch trình', Icons.map, AppColors.mapDay[6]),
  ];

  static const eventFilterLabels = [
    'Tất cả',
    'Hôm nay',
    'Cuối tuần',
    'Tháng này',
  ];

  static const sortLabels = ['Phổ biến', 'Gần đây'];

  static const quickChips = <(IconData, String, int)>[
    (Icons.coffee, 'Cà phê', 4),
    (Icons.restaurant, 'Ăn sáng', 4),
    (Icons.account_balance, 'Tham quan', 3),
    (Icons.celebration, 'Sự kiện', 2),
  ];

  static const _localEats = <String, List<String>>{
    'Hội An': ['Cao lầu Cô Sáu', 'Cơm gà Bà Lành', 'Mì Quảng Chú Năm'],
    'Vũng Tàu': ['Bánh khọt Dì Tư', 'Lẩu cá đuối Hai Lúa', 'Bún riêu Cô Út'],
  };

  static const _fallbackEats = <String>[
    'Quán cơm Mẹ Nấu',
    'Bếp Nhà Quê',
    'Bún Cô Hạnh',
  ];

  static const _sites = <String, List<(String, String)>>{
    'Hội An': [
      ('Phố cổ', '300 m'),
      ('Chùa Cầu', '650 m'),
      ('Chợ Hội An', '500 m'),
      ('Làng gốm Thanh Hà', '3 km'),
      ('Làng rau Trà Quế', '3,5 km'),
      ('Biển An Bàng', '5 km'),
      ('Ngũ Hành Sơn', '20 km'),
      ('Biển Mỹ Khê', '25 km'),
      ('Bảo tàng Chăm', '28 km'),
      ('Cầu Rồng', '29 km'),
      ('Bán đảo Sơn Trà', '34 km'),
    ],
    'Vũng Tàu': [
      ('Bãi Sau', '1 km'),
      ('Bãi Trước', '1,5 km'),
      ('Hải đăng', '2 km'),
      ('Tượng Chúa Kitô', '3 km'),
      ('Mũi Nghinh Phong', '3,5 km'),
      ('Hòn Bà', '4 km'),
      ('Bạch Dinh', '2 km'),
      ('Chợ Xóm Lưới', '900 m'),
    ],
    'Đà Nẵng': [
      ('Biển Mỹ Khê', '3 km'),
      ('Cầu Rồng', '1 km'),
      ('Bảo tàng Chăm', '800 m'),
      ('Bán đảo Sơn Trà', '10 km'),
    ],
    'Huế': [('Đại Nội', ''), ('Chùa Thiên Mụ', ''), ('Lăng Khải Định', '')],
    'Đà Lạt': [('Hồ Xuân Hương', ''), ('Chợ Đà Lạt', ''), ('Thác Datanla', '')],
    'Nha Trang': [('Tháp Bà Ponagar', ''), ('Hòn Chồng', ''), ('Chợ Đầm', '')],
    'Hà Nội': [('Hồ Hoàn Kiếm', ''), ('Văn Miếu', ''), ('Chợ Đồng Xuân', '')],
    'Hà Tiên': [('Thạch Động', ''), ('Mũi Nai', ''), ('Chợ Hà Tiên', '')],
    'Hồ Chí Minh': [('Chợ Bến Thành', ''), ('Dinh Độc Lập', ''), ('Bưu điện Thành phố', '')],
  };

  static const _tours = <String, List<Rd02Tour>>{
    'Hội An': [
      Rd02Tour(name: 'Bán đảo Sơn Trà nửa ngày', photo: 'sontra', price: 455000, rating: 4.7, reviews: '543'),
      Rd02Tour(name: 'Phố cổ lúc lên đèn', photo: 'hoianst', price: 135000, rating: 4.7, reviews: '1.000'),
      Rd02Tour(name: 'Đà Nẵng trong một ngày', photo: 'danang', price: 425000, rating: 4.6, reviews: '812'),
    ],
    'Vũng Tàu': [
      Rd02Tour(name: 'Hải đăng lúc mặt trời mọc', photo: 'haidang', price: 180000, rating: 4.6, reviews: '312'),
      Rd02Tour(name: 'Chèo thuyền quanh Hòn Bà', photo: 'honba', price: 350000, rating: 4.5, reviews: '204'),
    ],
  };

  static const _fallbackAddresses = <String, String>{
    'Quán cơm Mẹ Nấu': 'Trung tâm, Đà Nẵng',
    'Bếp Nhà Quê': 'Trung tâm, Đà Nẵng',
    'Bún Cô Hạnh': 'Trung tâm, Đà Nẵng',
  };

  static const _eventWindows = <(int, int)?>[
    (1260, 1275),
    (1080, 1290),
    (330, 390),
    null,
    null,
    null,
  ];

  static String eventKind(Rd04Event event) => event.kind;
  static const _eventFees = <int?>[0, null, null, null, null, 0];
  static const _weekdays = [
    'Chủ nhật',
    'Thứ hai',
    'Thứ ba',
    'Thứ tư',
    'Thứ năm',
    'Thứ sáu',
    'Thứ bảy',
  ];

  static final DateTime _now = DateTime(2026, 12, 13);

  static String bare(String value) => Rd13Data.bare(value);

  static bool inCity(String city, String value) =>
      bare(value.toLowerCase()).contains(bare(city.toLowerCase()));

  static bool cityMatches(String query, String name) =>
      bare(query.trim().toLowerCase()).isEmpty ||
      bare(name.toLowerCase()).contains(bare(query.trim().toLowerCase()));

  static int numOf(String value) => int.tryParse(value.replaceAll('.', '')) ?? 0;

  static double kmOf(String value) {
    final v = double.tryParse(value.replaceAll(',', '.'));
    if (v == null) return 1e9;
    return value.toLowerCase().contains('km') ? v * 1000 : v;
  }

  static String formatMoney(int value) => money(value);

  static Rd56MapBase baseOf(String city) => Rd56MapBase.of(city);

  static List<Offset> crossingsOf(Rd56MapBase base) {
    final out = <Offset>[];
    for (final h in base.horizontal) {
      for (final v in base.vertical) {
        if (v.$1 >= h.$2 && v.$1 <= h.$3 && h.$1 >= v.$2 && h.$1 <= v.$3) {
          out.add(Offset(v.$1, h.$1));
        }
      }
    }
    return out;
  }

  static double hashOf(String text) {
    var h = 7;
    for (final unit in text.codeUnits) {
      h = (h * 31 + unit) & 0xFFFFFFFF;
    }
    return h.toDouble();
  }

  static Offset pointOf(Rd56MapBase base, String name, Map<int, Offset> used) {
    final known = base.positions[name];
    if (known != null) {
      final p = Offset(known.x, known.y);
      used[p.dx.toInt() * 10007 + p.dy.toInt()] = p;
      return p;
    }
    final crossings = crossingsOf(base);
    if (crossings.isEmpty) return const Offset(980, 1180);
    var start = (hashOf(name) % crossings.length).toInt();
    for (var k = 0; k < crossings.length; k++) {
      final p = crossings[(start + k) % crossings.length];
      final key = p.dx.toInt() * 10007 + p.dy.toInt();
      if (!used.containsKey(key)) {
        used[key] = p;
        return p;
      }
    }
    return crossings[start];
  }

  static List<Rd02Spot> spots(String city, {required bool eat}) {
    final seen = <String>{};
    final out = <Rd02Spot>[];
    final eatNames = <String>{
      ...(_localEats[city] ?? const []),
      ...(_fallbackAddresses.keys),
    };
    final add = (String name, {String? photo, double? rating, String reviews = '', String distance = '', String? address}) {
      if (!seen.add(name)) return;
      out.add(Rd02Spot(
        name: name,
        photo: photo,
        rating: rating,
        reviews: reviews,
        distance: distance,
        address: address ?? _fallbackAddresses[name],
        food: eat,
      ));
    };
    final byName = <String, Rd04Place>{
      for (final p in Rd04Data.places) p.name: p,
    };
    void addFromPlace(String name, {String? distance}) {
      final p = byName[name];
      add(
        name,
        photo: p?.photo,
        rating: p?.rating,
        reviews: p?.reviews ?? '',
        distance: distance ?? '',
        address: p?.address,
      );
    }
    if (eat) {
      for (final p in Rd04Data.places) {
        if (eatNames.contains(p.name)) addFromPlace(p.name);
      }
      for (final name in _localEats[city] ?? const <String>[]) {
        addFromPlace(name);
      }
      for (final name in _fallbackEats) {
        addFromPlace(name);
      }
      return out;
    }
    for (final p in Rd04Data.places) {
      if (!eatNames.contains(p.name)) addFromPlace(p.name);
    }
    for (final (name, distance) in _sites[city] ?? const <(String, String)>[]) {
      addFromPlace(name, distance: distance);
    }
    return out;
  }

  static List<Rd04Event> eventsOf(String city) =>
      Rd04Data.events.where((e) => e.city == city).toList();

  static List<Rd02Tour> toursOf(String city) => _tours[city] ?? const <Rd02Tour>[];

  static List<Rd02TripCard> tripsOf(String city) => [
        for (final entry in Rd10Data.list.entries)
          if (Rd10Data.visible(entry.value) && inCity(city, entry.value.city))
            Rd02TripCard(trip: entry.value),
      ];

  static List<Rd09Post> friendPosts(String city, {required bool following}) {
    if (!following) return const <Rd09Post>[];
    final visible = <Rd09Post>[];
    for (final p in Rd09Data.posts) {
      if (p.privacy == 'me') continue;
      if (Rd09Data.hidden.contains(p.id)) continue;
      if (Rd08Data.isMuted(p.author.name)) continue;
      if (!Rd08Data.isFollowing(p.author.name)) continue;
      if (!inCity(city, p.address) && !inCity(city, p.place)) continue;
      visible.add(p);
    }
    return visible;
  }

  static bool hasFollowing() =>
      Rd09Data.following.isNotEmpty || Rd10Data.following.isNotEmpty;

  static List<Rd02Pin> pinsOf(Rd02State state) {
    final city = state.city;
    final layer = state.layer;
    final base = baseOf(city);
    final used = <int, Offset>{};
    final eventIds = keepEvents(city, 0);
    final add = ({
      required String name,
      required IconData icon,
      required Offset point,
      String? face,
      String? avatarTone,
      String? action,
      String? actionValue,
    }) =>
        Rd02Pin(
          name: name,
          icon: icon,
          point: point,
          face: face,
          avatarTone: avatarTone,
          action: action,
          actionValue: actionValue,
        );
    final pinPlace = (String name, IconData icon, String action) => add(
          name: name,
          icon: icon,
          point: pointOf(base, name, used),
          action: action,
        );
    final pinEvent = (Rd04Event e, {Offset? fixed}) => add(
          name: e.name,
          icon: Icons.celebration,
          point: fixed ??
              (base.positions[e.place] != null
                  ? Offset(base.positions[e.place]!.x, base.positions[e.place]!.y)
                  : pointOf(base, e.name, used)),
          action: 'event',
          actionValue: '${e.index}',
        );
    final pinTour = (Rd02Tour t) => add(
          name: t.name,
          icon: Icons.confirmation_number,
          point: pointOf(base, t.name, used),
          action: 'tour',
          actionValue: t.name,
        );
    switch (layer) {
      case 0:
        return [
          for (final x in spots(city, eat: false).take(4)) pinPlace(x.name, Icons.account_balance, 'place'),
          for (final x in spots(city, eat: true).take(2)) pinPlace(x.name, Icons.restaurant, 'place'),
          for (final e in eventsOf(city)) pinEvent(e),
          for (final t in toursOf(city).take(1)) pinTour(t),
        ];
      case 1:
        return [
          for (final p in friendPosts(city, following: true))
            add(
              name: p.place,
              icon: Icons.person,
              point: pointOf(base, p.place, used),
              face: p.author.initials,
              avatarTone: p.author.tone,
              action: 'post',
              actionValue: p.id,
            ),
        ];
      case 2:
        return [
          for (final e in eventsOf(city))
            if (eventIds.contains(e.index))
              pinEvent(
                e,
                fixed: base.positions[e.place] != null
                    ? Offset(base.positions[e.place]!.x, base.positions[e.place]!.y)
                    : null,
              ),
        ];
      case 3:
        return [for (final x in spots(city, eat: false)) pinPlace(x.name, Icons.account_balance, 'place')];
      case 4:
        return [for (final x in spots(city, eat: true)) pinPlace(x.name, Icons.restaurant, 'place')];
      case 5:
        return [for (final t in toursOf(city)) pinTour(t)];
      default:
        return [
          for (final t in tripsOf(city))
            add(
              name: t.name,
              icon: Icons.map,
              point: pointOf(base, t.name, used),
              action: 'trip',
              actionValue: t.id,
            ),
        ];
    }
  }

  static DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

  static bool _eventOn(Rd04Event e, DateTime day) {
    final index = e.index;
    if (index == 0) return day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;
    if (index == 1) return day.day == 22 && day.month == 12 || day.day == 21 && day.month == 1;
    if (index == 2) return day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;
    if (index == 5) {
      final from = DateTime(2026, 12, 7);
      final to = DateTime(2027, 2, 20);
      return !day.isBefore(from) && !day.isAfter(to);
    }
    return false;
  }

  static int? _nextEventDay(Rd04Event e) {
    final index = e.index;
    if (index == 5) {
      final from = DateTime(2026, 12, 7);
      final to = DateTime(2027, 2, 20);
      return DateTime(_now.year, _now.month, _now.day).isBefore(from)
          ? from.difference(DateTime(_now.year, _now.month, _now.day)).inDays
          : (DateTime(_now.year, _now.month, _now.day).isAfter(to) ? null : 0);
    }
    for (var n = 0; n < 90; n++) {
      final day = _addDays(_now, n);
      if (!_eventOn(e, day)) continue;
      final time = _eventWindows[index];
      if (n > 0 || time == null || time.$2 > 570) return n;
    }
    return null;
  }

  static String _fullDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  static String eventWhen(Rd04Event e) {
    final n = _nextEventDay(e);
    if (e.index == 5) return '07/12/2026 – 20/02/2027';
    if (n == null) return L10n.rd04TimeUnknown;
    final day = _addDays(_now, n);
    final label = n == 0 ? 'Hôm nay' : n == 1 ? 'Ngày mai' : _weekdays[day.weekday % 7];
    return '$label, ${_fullDate(day)}';
  }

  static String eventHour(Rd04Event e) {
    final t = _eventWindows[e.index];
    return t == null ? 'Giờ chưa xác định' : '${clock(t.$1)} – ${clock(t.$2)}';
  }

  static String eventFee(Rd04Event e) {
    final fee = _eventFees[e.index];
    return fee == null ? L10n.rd04EventFeeUnknown : L10n.rd04EventFee(fee);
  }

  static String eventTag(Rd04Event e) {
    final n = _nextEventDay(e);
    if (n == null) return 'Chưa rõ ngày';
    if (e.index == 5) return 'Đang diễn ra';
    if (n == 0) return (_eventWindows[e.index]?.$1 ?? 0) >= 1080 ? 'Tối nay' : 'Hôm nay';
    return 'Còn $n ngày';
  }

  static String eventStatus(Rd04Event e) {
    final n = _nextEventDay(e);
    if (n == null) return 'no';
    if (e.index == 5) return 'on';
    return 'to';
  }

  static List<int> keepEvents(String city, int filter) {
    final wd = _now.weekday % 7;
    final sat = 6 - wd;
    final end = DateTime(_now.year, _now.month + 1, 0).day - _now.day;
    final ids = eventsOf(city).map((e) => e.index).toList();
    final kept = ids.where((i) {
      final e = Rd04Data.events[i];
      return switch (filter) {
        0 => true,
        1 => _nextEventDay(e) == 0,
        2 => [if (wd != 0) 0, sat, sat + 1].any((n) => _nextEventDay(e) == n),
        _ => (_nextEventDay(e) ?? 99) <= end,
      };
    }).toList();
    kept.sort((a, b) {
      final an = _nextEventDay(Rd04Data.events[a]) ?? 99;
      final bn = _nextEventDay(Rd04Data.events[b]) ?? 99;
      return an.compareTo(bn);
    });
    return kept;
  }

  static String stars(double rating, String reviews) =>
      reviews.isEmpty ? '$rating ★' : '$rating ★ ($reviews)';
}
