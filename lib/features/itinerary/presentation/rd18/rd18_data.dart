import '../../../../core/l10n/strings.dart';
import '../../../../core/utils/format.dart';
import '../../data/itinerary_mock_data.dart';

class Add18Entry {
  const Add18Entry({
    required this.name,
    required this.category,
    required this.type,
    this.photo,
    this.open,
    this.length,
    this.distance = '',
    this.price,
    this.bedIndex,
    this.rating,
  });

  final String name;
  final int category;
  final int type;
  final String? photo;
  final (int, int)? open;
  final int? length;
  final String distance;
  final int? price;
  final int? bedIndex;
  final (double, String)? rating;

  bool get isBed => category == 2;
  bool get isTour => category == 3;

  String subtitle(String city) {
    if (isTour) return '';
    return ItineraryMockData.addressOf(name, city);
  }

  String statusLine() {
    if (price != null) {
      return isBed ? '$priceLabel ${L10n.add18OneNight}' : priceLabel;
    }
    final open = this.open;
    if (open == null) return L10n.add18NoOpenHours;
    return L10n.add18OpenHours(clock(open.$1), clock(open.$2));
  }

  String get priceLabel => money(price ?? 0);

  String? lengthLine() {
    if (length == null) return L10n.add18NoLength;
    if (isTour) return long(length!);
    return null;
  }
}

class Add18MapBase {
  const Add18MapBase({
    required this.turn,
    required this.sea,
    this.land,
    this.river = const [],
    this.green,
    required this.horizontal,
    required this.vertical,
    required this.main,
    required this.labels,
  });

  final double turn;
  final String? sea;
  final String? land;
  final List<String> river;
  final String? green;
  final List<(int, int, int)> horizontal;
  final List<(int, int, int)> vertical;
  final String main;
  final List<(String, int, int)> labels;

  static const empty = Add18MapBase(
    turn: 0,
    sea: null,
    horizontal: [],
    vertical: [],
    main: '',
    labels: [],
  );
}

abstract final class Rd18Data {
  Rd18Data._();

  static const _sites = <String, List<(String, (int, int)?, int?, String)>>{
    'Hội An': [
      ('Phố cổ', (420, 1050), 120, '300 m'),
      ('Chùa Cầu', (420, 1050), 60, '650 m'),
      ('Chợ Hội An', (360, 1080), 60, '500 m'),
      ('Làng gốm Thanh Hà', (480, 1050), 90, '3 km'),
      ('Làng rau Trà Quế', (420, 1080), 120, '3,5 km'),
      ('Biển An Bàng', null, 120, '5 km'),
      ('Ngũ Hành Sơn', (420, 1050), 120, '20 km'),
      ('Biển Mỹ Khê', null, 120, '25 km'),
      ('Bảo tàng Chăm', (450, 1020), 90, '28 km'),
      ('Cầu Rồng', null, null, '29 km'),
      ('Bán đảo Sơn Trà', null, 180, '34 km'),
    ],
    'Vũng Tàu': [
      ('Bãi Sau', null, 120, '1 km'),
      ('Bãi Trước', null, 90, '1,5 km'),
      ('Hải đăng', (420, 1020), 60, '2 km'),
      ('Tượng Chúa Kitô', (435, 1005), 90, '3 km'),
      ('Mũi Nghinh Phong', null, null, '3,5 km'),
      ('Hòn Bà', null, null, '4 km'),
      ('Bạch Dinh', (450, 1020), 60, '2 km'),
      ('Chợ Xóm Lưới', (360, 1140), 60, '900 m'),
    ],
    'Đà Nẵng': [
      ('Biển Mỹ Khê', null, 120, '3 km'),
      ('Cầu Rồng', null, null, '1 km'),
      ('Bảo tàng Chăm', (450, 1020), 90, '800 m'),
      ('Bán đảo Sơn Trà', null, 180, '10 km'),
    ],
  };

  static const _simpleSites = <String, List<String>>{
    'Huế': ['Đại Nội', 'Chùa Thiên Mụ', 'Lăng Khải Định'],
    'Đà Lạt': ['Hồ Xuân Hương', 'Chợ Đà Lạt', 'Thác Datanla'],
    'Nha Trang': ['Tháp Bà Ponagar', 'Hòn Chồng', 'Chợ Đầm'],
    'Hà Nội': ['Hồ Hoàn Kiếm', 'Văn Miếu', 'Chợ Đồng Xuân'],
    'Hà Tiên': ['Thạch Động', 'Mũi Nai', 'Chợ Hà Tiên'],
    'Hồ Chí Minh': ['Chợ Bến Thành', 'Dinh Độc Lập', 'Bưu điện Thành phố'],
    'Sài Gòn': ['Chợ Bến Thành', 'Dinh Độc Lập', 'Bưu điện Thành phố'],
  };

  static const _extraAddresses = <String, String>{
    'Chợ Hội An': 'Trần Quý Cáp, Minh An, Hội An',
    'Ngũ Hành Sơn': '81 Huyền Trân Công Chúa, Ngũ Hành Sơn, Đà Nẵng',
    'Bãi Trước': 'Quang Trung, Phường 1, Vũng Tàu',
    'Mũi Nghinh Phong': 'Đường Hạ Long, Phường 2, Vũng Tàu',
    'Bạch Dinh': '4 Trần Phú, Phường 1, Vũng Tàu',
    'Chợ Xóm Lưới': 'Nguyễn Công Trứ, Phường 1, Vũng Tàu',
  };

  static const _tourLengths = <String, int>{
    'Bán đảo Sơn Trà nửa ngày': 240,
    'Phố cổ lúc lên đèn': 0,
    'Đà Nẵng trong một ngày': 480,
    'Hải đăng lúc mặt trời mọc': 150,
    'Chèo thuyền quanh Hòn Bà': 180,
  };

  static const _mapBases = <String, Add18MapBase>{
    'Hội An': Add18MapBase(
      turn: -9,
      sea: 'M-1500 -2500V-1100L-400 -290L250 100C330 150 250 -120 420 -170C600 -210 610 90 440 220L980 610L1500 900C1620 970 1650 1000 1650 1080V3500H4000V-2500Z',
      river: [
        'M-1500 1620C-500 1500 100 1380 420 1430S900 1440 1100 1425S1500 1300 1800 1180',
        'M560 1440C700 1640 1000 1660 1240 1560S1500 1380 1800 1180',
      ],
      green: 'M640 720C760 690 900 740 890 860S740 990 640 930S540 750 640 720ZM320 -120C400 -170 520 -120 500 -20S360 40 330 -10ZM1250 1180C1360 1150 1450 1180 1420 1260S1270 1290 1250 1180Z',
      horizontal: [
        (1040, 780, 1300), (1180, 780, 1300), (1250, 780, 1300),
        (1310, 780, 1300), (1360, 780, 1300), (850, 860, 980),
      ],
      vertical: [
        (820, 1040, 1360), (900, 1040, 1360), (1060, 1040, 1360),
        (1140, 1040, 1620), (1230, 1040, 1360),
      ],
      main: 'M-1500 1110H1560M980 640V1360M420 -90V1110M1300 1040V1360M-900 -550L420 270L980 640L1480 930L1560 1110M260 270H420',
      labels: [
        ('An Hội', 900, 1530), ('Sông Thu Bồn', 480, 1440), ('Cẩm Châu', 1420, 1070),
        ('Cẩm Hà', 600, 1010), ('Biển Đông', 1400, 660), ('Trần Phú', 1230, 1250),
        ('Thái Phiên', 1180, 1040),
      ],
    ),
    'Vũng Tàu': Add18MapBase(
      turn: 0,
      sea: '',
      land: 'M-2500 -2500H4500V100H1600C1350 150 1260 500 1240 900C1230 1200 1130 1330 980 1430C930 1560 820 1580 800 1440C780 1250 640 1150 640 1000C560 820 430 720 460 520C480 300 300 160 -2500 120ZM1000 1470C1030 1440 1070 1470 1050 1500S990 1510 1000 1470Z',
      green: 'M500 440C580 360 680 420 660 540S540 700 500 600ZM740 1090C840 1060 930 1140 920 1280S830 1400 780 1300Z',
      horizontal: [
        (620, 700, 1180), (710, 700, 1180), (900, 700, 1180),
        (1000, 700, 1180), (520, 620, 700),
      ],
      vertical: [(780, 620, 1000), (940, 620, 1000), (1020, 620, 1000), (1100, 620, 1000)],
      main: 'M700 800H1180M1180 -600V1060C1170 1240 1060 1340 940 1380M860 -600V1480M700 520V1000C700 1100 760 1200 860 1260M860 1380H940M860 1480H1020',
      labels: [
        ('Núi Lớn', 570, 610), ('Núi Nhỏ', 800, 1330), ('Bãi Sau', 1320, 980),
        ('Bãi Trước', 600, 960), ('Biển Đông', 1400, 1400),
      ],
    ),
  };

  static const _plainMap = Add18MapBase(
    turn: -6,
    sea: null,
    river: ['M-1500 1500C0 1380 700 1560 1200 1480S2400 1200 3500 1300'],
    green: 'M560 620C700 560 860 640 820 780S620 900 560 800Z',
    horizontal: [(930, 700, 1340), (1020, 700, 1340), (1200, 700, 1340), (1290, 700, 1340)],
    vertical: [
      (760, 930, 1290), (860, 930, 1290), (1080, 930, 1290),
      (1180, 930, 1290), (1280, 930, 1290),
    ],
    main: 'M-1500 1110H3500M980 -1500V2600M-1500 560C200 700 700 400 3500 620',
    labels: [('Trung tâm', 1030, 1155)],
  );

  static String addressOf(String name, String city) =>
      _extraAddresses[name] ?? ItineraryMockData.addressOf(name, city);

  static String cityOf(String city) => city.isEmpty ? 'Chuyến mới' : city;

  static Add18MapBase mapBaseOf(String city) => _mapBases[city] ?? _plainMap;

  static List<Add18Entry> entries(String city, {required int stayIndex}) {
    final c = cityOf(city);
    final local = ItineraryMockData.eatOptions(c);
    final localBed = ItineraryMockData.bedOptions(c);
    final away = ItineraryMockData.away;
    final tours = ItineraryMockData.tourCards(c);
    final sites = <Add18Entry>[];
    final siteRows = _sites[c] ??
        _simpleSites[c]?.map((n) => (n, null, null, '')).toList() ??
        const <(String, (int, int)?, int?, String)>[];
    for (final item in siteRows) {
      final open = item.$2 == null ? null : (item.$2!.$1, item.$2!.$2);
      sites.add(Add18Entry(
        name: item.$1,
        category: 0,
        type: 3,
        photo: ItineraryMockData.photoOf(item.$1),
        open: open,
        length: item.$3,
        distance: item.$4,
        rating: ItineraryMockData.ratingOf(item.$1),
      ));
    }
    final eats = <Add18Entry>[];
    final seen = <String>{};
    final localEats = ItineraryMockData.eatPlaces(c);
    for (var i = 0; i < local.length; i++) {
      final o = local[i];
      if (!seen.add(o.name)) continue;
      eats.add(Add18Entry(
        name: o.name,
        category: 1,
        type: 0,
        photo: o.photo,
        open: (390, 1260),
        length: 60,
        distance: away[i % away.length].replaceFirst('Cách ', ''),
        price: o.price * 1000,
        rating: ItineraryMockData.ratingOf(o.name),
      ));
    }
    for (final e in localEats) {
      if (!seen.add(e.name)) continue;
      eats.add(Add18Entry(
        name: e.name,
        category: 1,
        type: 0,
        photo: e.photo,
        open: (390, 1260),
        length: 60,
        distance: e.distance,
        rating: (e.rating, e.reviews),
      ));
    }
    final beds = <Add18Entry>[];
    for (var i = 0; i < localBed.length; i++) {
      final o = localBed[i];
      beds.add(Add18Entry(
        name: o.name,
        category: 2,
        type: 1,
        photo: o.photo,
        price: o.price * 1000,
        distance: away[i % away.length].replaceFirst('Cách ', ''),
        bedIndex: i,
      ));
    }
    final tourEntries = <Add18Entry>[];
    for (final t in tours) {
      tourEntries.add(Add18Entry(
        name: t.name,
        category: 3,
        type: 7,
        photo: t.photo,
        price: t.price,
        length: _tourLengths[t.name] ?? 0,
        rating: (t.rating, t.reviews),
      ));
    }
    return [...sites, ...eats, ...beds, ...tourEntries];
  }

  static List<Add18Entry> search(List<Add18Entry> all, String query) {
    final q = bare(query);
    if (q.isEmpty) return all;
    return all.where((e) => bare(e.name).contains(q)).toList();
  }

  static String bare(String s) {
    final noMarks = s
        .toLowerCase()
        .replaceAll(RegExp(r'[\u0300-\u036f]'), '')
        .replaceAll('đ', 'd');
    return noMarks.trim();
  }
}
