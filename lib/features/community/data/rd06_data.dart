import 'dart:math';

import '../../../core/l10n/strings.dart';
import '../../../core/utils/format.dart';
import '../../itinerary/data/itinerary_mock_data.dart';
import 'rd02_data.dart';
import 'rd04_data.dart';
import 'rd09_data.dart';
import 'rd10_data.dart';

class Rd06Geo {
  const Rd06Geo(this.kind, this.lat, this.lng);

  final int kind;
  final double lat;
  final double lng;
}

class Rd06Fact {
  const Rd06Fact({
    required this.kind,
    required this.open,
    required this.duration,
    required this.price,
    required this.dish,
  });

  final int kind;
  final (int, int)? open;
  final int? duration;
  final int? price;
  final String? dish;
}

class Rd06Near {
  const Rd06Near(this.name, this.distance);

  final String name;
  final double distance;
}

class Rd06PublicTrip {
  const Rd06PublicTrip({
    required this.id,
    required this.title,
    required this.photo,
    required this.sub,
    this.isMine = false,
  });

  final String id;
  final String title;
  final String photo;
  final String sub;
  final bool isMine;
}

class Rd06MyRating {
  const Rd06MyRating({required this.value, required this.text});

  final int value;
  final String text;
}

abstract final class Rd06Data {
  static const kinds = <(String, String)>[
    ('fork-knife', 'Ăn uống'),
    ('bed', 'Chỗ ở'),
    ('umbrella', 'Bãi biển'),
    ('bank', 'Điểm đến'),
    ('shopping-bag', 'Mua sắm'),
    ('church', 'Tâm linh'),
    ('tree', 'Thiên nhiên'),
    ('mask-happy', 'Giải trí'),
  ];

  static const closed = {'Chè bắp Cẩm Nam'};

  static const mid = <String, (double, double)>{
    'Hội An': (15.8794, 108.328),
    'Đà Nẵng': (16.0612, 108.2275),
    'Huế': (16.4637, 107.5909),
    'Vũng Tàu': (10.346, 107.0843),
    'Nha Trang': (12.2388, 109.1967),
    'Hà Nội': (21.0285, 105.8542),
    'Đà Lạt': (11.9404, 108.4583),
    'Hà Tiên': (10.383, 104.4875),
    'Hồ Chí Minh': (10.7769, 106.7009),
    'Sài Gòn': (10.7769, 106.7009),
  };

  static const geo = <String, Rd06Geo>{
    'Phố cổ': Rd06Geo(3, 15.8773, 108.3290),
    'Chùa Cầu': Rd06Geo(3, 15.8771, 108.3260),
    'Chợ Hội An': Rd06Geo(4, 15.8768, 108.3315),
    'Làng gốm Thanh Hà': Rd06Geo(3, 15.8775, 108.3005),
    'Làng rau Trà Quế': Rd06Geo(3, 15.9010, 108.3385),
    'Biển An Bàng': Rd06Geo(2, 15.9135, 108.3410),
    'Cao lầu Cô Sáu': Rd06Geo(0, 15.8802, 108.3285),
    'Cơm gà Bà Lành': Rd06Geo(0, 15.8790, 108.3295),
    'Mì Quảng Chú Năm': Rd06Geo(0, 15.8805, 108.3215),
    'Cà phê Góc Phố': Rd06Geo(0, 15.8770, 108.3275),
    'Café Phố Hội': Rd06Geo(0, 15.8774, 108.3270),
    'Chè bắp Cẩm Nam': Rd06Geo(0, 15.8715, 108.3345),
    'Phố đèn lồng': Rd06Geo(7, 15.8752, 108.3262),
    'Lớp nấu ăn Trà Quế': Rd06Geo(7, 15.9005, 108.3380),
    'Nhà vườn An Nhiên': Rd06Geo(1, 15.8790, 108.3420),
    'Khách sạn Phố Hoài': Rd06Geo(1, 15.8820, 108.3240),
    'Homestay Lá Dừa': Rd06Geo(1, 15.8740, 108.3480),
    'Ngũ Hành Sơn': Rd06Geo(6, 16.0040, 108.2635),
    'Biển Mỹ Khê': Rd06Geo(2, 16.0610, 108.2470),
    'Bảo tàng Chăm': Rd06Geo(3, 16.0605, 108.2233),
    'Cầu Rồng': Rd06Geo(3, 16.0612, 108.2275),
    'Bán đảo Sơn Trà': Rd06Geo(6, 16.1200, 108.2770),
    'Chùa Linh Ứng': Rd06Geo(5, 16.1003, 108.2777),
    'Chợ Hàn': Rd06Geo(4, 16.0682, 108.2245),
    'Mì Quảng Cô Bảy': Rd06Geo(0, 16.0655, 108.2200),
    'Mì Quảng Bà Mua': Rd06Geo(0, 16.0592, 108.2195),
    'Bún chả cá Ông Tư': Rd06Geo(0, 16.0700, 108.2160),
    'Bánh xèo Dì Lan': Rd06Geo(0, 16.0580, 108.2165),
    'Bánh mì Cô Tư': Rd06Geo(0, 16.0560, 108.2420),
    'Hải sản Cô Năm': Rd06Geo(0, 16.0750, 108.2465),
    'Cà phê Sân Thượng': Rd06Geo(0, 16.0690, 108.2252),
    'Sơn Trà Marina': Rd06Geo(0, 16.1080, 108.2560),
    'Khu nghỉ Hàng Dừa': Rd06Geo(1, 16.0100, 108.2650),
    'Khách sạn Sông Xanh': Rd06Geo(1, 16.0675, 108.2250),
    'Homestay Gần Biển': Rd06Geo(1, 16.0590, 108.2440),
    'Căn hộ Mỹ Khê': Rd06Geo(1, 16.0635, 108.2455),
    'Ngọ Môn': Rd06Geo(3, 16.4675, 107.5790),
    'Đại Nội': Rd06Geo(3, 16.4698, 107.5774),
    'Chùa Thiên Mụ': Rd06Geo(5, 16.4533, 107.5448),
    'Lăng Khải Định': Rd06Geo(3, 16.3990, 107.5903),
    'Bãi Sau': Rd06Geo(2, 10.3380, 107.0930),
    'Bãi Trước': Rd06Geo(2, 10.3445, 107.0725),
    'Hải đăng': Rd06Geo(3, 10.3343, 107.0778),
    'Tượng Chúa Kitô': Rd06Geo(5, 10.3265, 107.0845),
    'Mũi Nghinh Phong': Rd06Geo(6, 10.3215, 107.0830),
    'Hòn Bà': Rd06Geo(6, 10.3222, 107.0890),
    'Bạch Dinh': Rd06Geo(3, 10.3505, 107.0690),
    'Chợ Xóm Lưới': Rd06Geo(4, 10.3470, 107.0780),
    'Bánh khọt Dì Tư': Rd06Geo(0, 10.3450, 107.0830),
    'Bánh khọt Gốc Vú Sữa': Rd06Geo(0, 10.3435, 107.0790),
    'Lẩu cá đuối Hai Lúa': Rd06Geo(0, 10.3490, 107.0800),
    'Bún riêu Cô Út': Rd06Geo(0, 10.3520, 107.0850),
    'Khách sạn Sóng Xanh': Rd06Geo(1, 10.3400, 107.0935),
    'Homestay Gió Biển': Rd06Geo(1, 10.3460, 107.0800),
    'Căn hộ Bãi Sau': Rd06Geo(1, 10.3360, 107.0915),
    'Bãi biển Trần Phú': Rd06Geo(2, 12.2400, 109.1970),
    'Bún cá Cô Ba': Rd06Geo(0, 12.2460, 109.1920),
    'Tháp Bà Ponagar': Rd06Geo(5, 12.2654, 109.1954),
    'Hải sản Chú Sáu': Rd06Geo(0, 12.2700, 109.2010),
    'Hòn Mun': Rd06Geo(6, 12.1680, 109.3050),
    'Cơm trưa trên đảo': Rd06Geo(0, 12.1690, 109.3040),
    'Hòn Tằm': Rd06Geo(2, 12.1780, 109.2420),
    'Chợ đêm Nha Trang': Rd06Geo(4, 12.2405, 109.1955),
    'Viện Hải dương học': Rd06Geo(3, 12.2070, 109.2140),
    'Nem nướng Dì Hoa': Rd06Geo(0, 12.2490, 109.1905),
    'Tắm bùn khoáng': Rd06Geo(7, 12.2730, 109.1780),
    'Quảng trường 2 Tháng 4': Rd06Geo(3, 12.2395, 109.1965),
    'Hòn Chồng': Rd06Geo(6, 12.2740, 109.2060),
    'Cà phê Sóng': Rd06Geo(0, 12.2720, 109.2040),
    'Chợ Đầm': Rd06Geo(4, 12.2545, 109.1915),
    'Bún sứa Cô Tám': Rd06Geo(0, 12.2510, 109.1930),
    'Phở Cụ Tùng': Rd06Geo(0, 21.0330, 105.8460),
    'Hồ Hoàn Kiếm': Rd06Geo(3, 21.0287, 105.8523),
    'Phố cổ Hà Nội': Rd06Geo(3, 21.0340, 105.8500),
    'Bún chả Cô Hiền': Rd06Geo(0, 21.0310, 105.8480),
    'Văn Miếu': Rd06Geo(3, 21.0293, 105.8355),
    'Cà phê trứng Ngõ Nhỏ': Rd06Geo(0, 21.0335, 105.8515),
    'Hồ Tây': Rd06Geo(6, 21.0530, 105.8260),
    'Chùa Trấn Quốc': Rd06Geo(5, 21.0479, 105.8368),
    'Lăng Chủ tịch Hồ Chí Minh': Rd06Geo(3, 21.0368, 105.8346),
    'Chả cá Phố Cũ': Rd06Geo(0, 21.0350, 105.8485),
    'Bảo tàng Dân tộc học': Rd06Geo(3, 21.0404, 105.7986),
    'Chợ Đồng Xuân': Rd06Geo(4, 21.0382, 105.8495),
    'Hồ Xuân Hương': Rd06Geo(6, 11.9420, 108.4460),
    'Chợ Đà Lạt': Rd06Geo(4, 11.9430, 108.4370),
    'Thác Datanla': Rd06Geo(6, 11.9030, 108.4490),
    'Thạch Động': Rd06Geo(6, 10.4120, 104.4730),
    'Mũi Nai': Rd06Geo(2, 10.3800, 104.4490),
    'Chợ Hà Tiên': Rd06Geo(4, 10.3830, 104.4880),
    'Chợ Bến Thành': Rd06Geo(4, 10.7725, 106.6980),
    'Dinh Độc Lập': Rd06Geo(3, 10.7770, 106.6953),
    'Bưu điện Thành phố': Rd06Geo(3, 10.7799, 106.7000),
  };

  static const geoAddress = <String, String>{
    'Café Phố Hội': '62 Trần Phú, Minh An, Hội An',
    'Chè bắp Cẩm Nam': 'Đường Cẩm Nam, Cẩm Nam, Hội An',
    'Phố đèn lồng': 'Nguyễn Hoàng, Minh An, Hội An',
    'Lớp nấu ăn Trà Quế': 'Thôn Trà Quế, Cẩm Hà, Hội An',
    'Chùa Linh Ứng': 'Hoàng Sa, Thọ Quang, Sơn Trà, Đà Nẵng',
    'Chợ Hàn': '119 Trần Phú, Hải Châu, Đà Nẵng',
    'Mì Quảng Cô Bảy': '32 Hoàng Văn Thụ, Hải Châu, Đà Nẵng',
    'Mì Quảng Bà Mua': '19 Trần Bình Trọng, Hải Châu, Đà Nẵng',
    'Bún chả cá Ông Tư': '113 Nguyễn Chí Thanh, Hải Châu, Đà Nẵng',
    'Bánh xèo Dì Lan': '23 Hoàng Diệu, Hải Châu, Đà Nẵng',
    'Bánh mì Cô Tư': '47 Phan Tứ, Ngũ Hành Sơn, Đà Nẵng',
    'Hải sản Cô Năm': 'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng',
    'Cà phê Sân Thượng': '88 Bạch Đằng, Hải Châu, Đà Nẵng',
    'Sơn Trà Marina': 'Hồ Xanh, Thọ Quang, Sơn Trà, Đà Nẵng',
    'Khu nghỉ Hàng Dừa': 'Trường Sa, Ngũ Hành Sơn, Đà Nẵng',
    'Khách sạn Sông Xanh': '96 Bạch Đằng, Hải Châu, Đà Nẵng',
    'Homestay Gần Biển': '12 An Thượng 4, Ngũ Hành Sơn, Đà Nẵng',
    'Căn hộ Mỹ Khê': 'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng',
    'Ngọ Môn': 'Đường 23 Tháng 8, Phú Hậu, Huế',
    'Đại Nội': 'Đường 23 Tháng 8, Phú Hậu, Huế',
    'Chùa Thiên Mụ': 'Nguyễn Phúc Nguyên, Hương Long, Huế',
    'Lăng Khải Định': 'Khải Định, Thuỷ Bằng, Huế',
    'Bánh khọt Gốc Vú Sữa': '14 Nguyễn Trường Tộ, Phường 2, Vũng Tàu',
    'Bãi biển Trần Phú': 'Trần Phú, Lộc Thọ, Nha Trang',
    'Bún cá Cô Ba': '15 Yersin, Lộc Thọ, Nha Trang',
    'Tháp Bà Ponagar': '2 Tháng 4, Vĩnh Phước, Nha Trang',
    'Hải sản Chú Sáu': 'Phạm Văn Đồng, Vĩnh Hải, Nha Trang',
    'Hòn Mun': 'Vịnh Nha Trang, Nha Trang',
    'Cơm trưa trên đảo': 'Hòn Mun, Vịnh Nha Trang, Nha Trang',
    'Hòn Tằm': 'Vĩnh Nguyên, Nha Trang',
    'Chợ đêm Nha Trang': 'Trần Phú, Lộc Thọ, Nha Trang',
    'Viện Hải dương học': '1 Cầu Đá, Vĩnh Nguyên, Nha Trang',
    'Nem nướng Dì Hoa': '16 Lê Lợi, Xương Huân, Nha Trang',
    'Tắm bùn khoáng': 'Ngọc Sơn, Ngọc Hiệp, Nha Trang',
    'Quảng trường 2 Tháng 4': 'Trần Phú, Lộc Thọ, Nha Trang',
    'Hòn Chồng': 'Phạm Văn Đồng, Vĩnh Phước, Nha Trang',
    'Cà phê Sóng': '12 Trần Phú, Lộc Thọ, Nha Trang',
    'Chợ Đầm': '12 Trần Phú, Vạn Thạnh, Nha Trang',
    'Bún sứa Cô Tám': '87 Yersin, Phương Sài, Nha Trang',
    'Phở Cụ Tùng': '49 Bát Đàn, Hoàn Kiếm, Hà Nội',
    'Hồ Hoàn Kiếm': 'Đinh Tiên Hoàng, Hoàn Kiếm, Hà Nội',
    'Phố cổ Hà Nội': 'Hàng Ngang, Hoàn Kiếm, Hà Nội',
    'Bún chả Cô Hiền': '1 Hàng Mành, Hoàn Kiếm, Hà Nội',
    'Văn Miếu': '58 Quốc Tử Giám, Đống Đa, Hà Nội',
    'Cà phê trứng Ngõ Nhỏ': '39 Nguyễn Hữu Huân, Hoàn Kiếm, Hà Nội',
    'Hồ Tây': 'Thanh Niên, Tây Hồ, Hà Nội',
    'Chùa Trấn Quốc': '46 Thanh Niên, Tây Hồ, Hà Nội',
    'Lăng Chủ tịch Hồ Chí Minh': '2 Hùng Vương, Ba Đình, Hà Nội',
    'Chả cá Phố Cũ': '21 Đường Thành, Hoàn Kiếm, Hà Nội',
    'Bảo tàng Dân tộc học': 'Nguyễn Văn Huyên, Cầu Giấy, Hà Nội',
    'Chợ Đồng Xuân': '4 Đồng Xuân, Hoàn Kiếm, Hà Nội',
    'Hồ Xuân Hương': 'Trần Quốc Toản, Phường 1, Đà Lạt',
    'Chợ Đà Lạt': 'Nguyễn Thị Minh Khai, Phường 1, Đà Lạt',
    'Thác Datanla': 'Đèo Prenn, Phường 3, Đà Lạt',
    'Thạch Động': 'Quốc lộ 80, Mỹ Đức, Hà Tiên',
    'Mũi Nai': 'Phường Pháo Đài, Hà Tiên',
    'Chợ Hà Tiên': 'Trần Hầu, Bình San, Hà Tiên',
    'Chợ Bến Thành': 'Lê Lợi, Quận 1, Hồ Chí Minh',
    'Dinh Độc Lập': '135 Nam Kỳ Khởi Nghĩa, Quận 1, Hồ Chí Minh',
    'Bưu điện Thành phố': '2 Công xã Paris, Quận 1, Hồ Chí Minh',
  };

  static const freePattern =
      r'^(dạo|cà phê|chợ|mua|về|nghỉ|biển|bãi|đi dạo|một điểm ngắm|gặp|cẩm nam|chè)';

  static final RegExp dishPattern = RegExp(
    r'^(cao lầu|cơm gà|mì quảng|bánh khọt|bánh xèo|bánh mì|bún chả cá|bún chả|bún cá|bún riêu|bún sứa|lẩu cá đuối|nem nướng|chả cá|chè bắp|phở|hải sản|cà phê trứng|cà phê|café)',
    caseSensitive: false,
  );

  static final Set<String> saved = {};
  static final Map<String, String> notes = {};
  static final Map<String, Rd06MyRating> ratings = {};
  static final Map<String, String> reported = {};

  static String cleanName(String name) =>
      name == 'Bãi biển Mỹ Khê' ? 'Biển Mỹ Khê' : name;

  static bool isClosed(String name) => closed.contains(cleanName(name));

  static List<NamedOption> get _eats => [
        for (final list in ItineraryMockData.localEat.values) ...list,
        ...ItineraryMockData.anyEat,
      ];

  static List<NamedOption> get _beds => [
        for (final list in ItineraryMockData.localBed.values) ...list,
        ...ItineraryMockData.anyBed,
      ];

  static int kindOf(String name) {
    final g = geo[cleanName(name)];
    if (g != null) return g.kind;
    final lowered = name.toLowerCase();
    for (final e in _eats) {
      if (e.name == name) return 0;
    }
    for (final b in _beds) {
      if (b.name == name) return 1;
    }
    if (lowered.contains('biển') || lowered.contains('bãi')) return 2;
    return 3;
  }

  static Rd06Fact factOf(String name) {
    final cleaned = cleanName(name);
    final g = geo[cleaned];
    NamedOption? eat;
    NamedOption? bed;
    for (final e in _eats) {
      if (e.name == cleaned) eat = e;
    }
    for (final b in _beds) {
      if (b.name == cleaned) bed = b;
    }
    final k = g?.kind ?? (eat != null ? 0 : bed != null ? 1 : kindOf(cleaned));
    int? price;
    final named = eat ?? bed;
    if (named != null) {
      price = named.price * 1000;
    } else {
      price = Rd10Data.ticketPrices[cleaned];
      if (price == null && k > 1 && RegExp(freePattern, caseSensitive: false).hasMatch(cleaned)) {
        price = 0;
      }
    }
    final site = ItineraryMockData.siteInfo[cleaned];
    (int, int)? open;
    if (eat != null || (k == 0 && ItineraryMockData.ratingOf(cleaned) != null)) {
      open = (390, 1260);
    } else if (site != null && site.$1 != 0) {
      open = (site.$1, site.$2);
    }
    final duration = k > 1 ? site?.$3 : 60;
    String? dish;
    if (k == 0) {
      final match = dishPattern.firstMatch(cleaned);
      final raw = match?.group(0)?.toLowerCase().replaceAll('café', 'cà phê') ?? L10n.rd06Unknown;
      dish = cap(raw);
    }
    return Rd06Fact(kind: k, open: open, duration: duration, price: price, dish: dish);
  }

  static double? distanceKm((double, double) a, (double, double) b) {
    final dx = (a.$1 - b.$1) * 111.2;
    final dy = (a.$2 - b.$2) * 111.2 * cos(a.$1 * pi / 180);
    return sqrt(dx * dx + dy * dy);
  }

  static String kmLabel(double km) {
    if (km < 1) {
      final meters = max(10, (km * 100).round() * 10);
      return '$meters m';
    }
    if (km < 10) {
      final rounded = (km * 10).round() / 10;
      final text = rounded == rounded.roundToDouble()
          ? rounded.toInt().toString()
          : rounded.toString().replaceAll('.', ',');
      return '$text km';
    }
    return '${km.round()} km';
  }

  static String addressOf(String name, {String? city}) {
    final cleaned = cleanName(name);
    final fromGeo = geoAddress[cleaned];
    if (fromGeo != null) return fullAddress(fromGeo);
    final fromMock = ItineraryMockData.addresses[cleaned];
    if (fromMock != null) return fullAddress(fromMock);
    for (final p in Rd04Data.places) {
      if (cleanName(p.name) == cleaned && p.address != null && p.address!.isNotEmpty) {
        return fullAddress(p.address!);
      }
    }
    for (final s in Rd04Data.stays) {
      if (cleanName(s.name) == cleaned && s.address != null && s.address!.isNotEmpty) {
        return fullAddress(s.address!);
      }
    }
    for (final post in Rd09Data.posts) {
      if (cleanName(post.place) == cleaned && post.address.isNotEmpty) {
        return fullAddress(post.address);
      }
    }
    if (city != null && city.isNotEmpty) return '$city, Việt Nam';
    return L10n.rd06AddressUnknown;
  }

  static int? _reviewCount(String reviews) {
    final digits = reviews.replaceAll('.', '');
    return int.tryParse(digits);
  }

  static ({double value, int count})? scoreOf(String name) {
    final cleaned = cleanName(name);
    final rating = ItineraryMockData.ratingOf(cleaned);
    double baseValue = 0;
    int baseCount = 0;
    if (rating != null) {
      baseValue = rating.$1;
      baseCount = _reviewCount(rating.$2) ?? 0;
    } else {
      for (final p in Rd04Data.places) {
        if (cleanName(p.name) == cleaned && p.rating != null) {
          baseValue = p.rating!;
          baseCount = _reviewCount(p.reviews) ?? 0;
          break;
        }
      }
      if (baseCount == 0) {
        for (final post in Rd09Data.posts) {
          if (cleanName(post.place) == cleaned) {
            baseValue = double.tryParse(post.rating) ?? 0;
            baseCount = _reviewCount(post.reviews) ?? 0;
            break;
          }
        }
      }
    }
    final mine = ratings[cleaned]?.value;
    final total = baseCount + (mine != null ? 1 : 0);
    if (total == 0) return null;
    final value = (baseValue * baseCount + (mine ?? 0)) / total;
    return (value: value, count: total);
  }

  static String dotted(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i > 0 && (text.length - i) % 3 == 0) buffer.write('.');
      buffer.write(text[i]);
    }
    return buffer.toString();
  }

  static List<String> photosOf(String name) {
    final cleaned = cleanName(name);
    final result = <String>{};
    if (cleaned == 'Phố cổ') {
      result.addAll(const ['hoianst', 'hoian']);
    }
    final main = ItineraryMockData.photoOf(cleaned);
    if (main != null) result.add(main);
    for (final p in Rd04Data.places) {
      if (cleanName(p.name) == cleaned && p.photo != null) result.add(p.photo!);
    }
    for (final post in Rd09Data.posts) {
      if (cleanName(post.place) == cleaned) result.add(post.photo);
    }
    return result.toList();
  }

  static List<Rd09Post> postsOf(String name) {
    final cleaned = cleanName(name);
    return Rd09Data.posts.where((post) {
      return cleanName(post.place) == cleaned &&
          !post.isMine &&
          !Rd09Data.hidden.contains(post.id) &&
          !Rd09Data.mutedAuthors.contains(post.author.name);
    }).toList();
  }

  static List<Rd06Near> nearbyOf(String name, {required bool food}) {
    final cleaned = cleanName(name);
    final me = geo[cleaned];
    if (me == null) return const [];
    final rows = <Rd06Near>[];
    for (final entry in geo.entries) {
      if (entry.key == cleaned) continue;
      final isFood = entry.value.kind == 0;
      if (entry.value.kind == 1) continue;
      if (food ? !isFood : isFood) continue;
      final d = distanceKm((me.lat, me.lng), (entry.value.lat, entry.value.lng));
      if (d == null || d > 15) continue;
      rows.add(Rd06Near(entry.key, d));
    }
    rows.sort((a, b) => a.distance.compareTo(b.distance));
    return rows.take(6).toList();
  }

  static String? nearestCenterKm(String name) {
    final g = geo[cleanName(name)];
    if (g == null) return null;
    double? best;
    for (final center in mid.values) {
      final d = distanceKm((g.lat, g.lng), center);
      if (d != null && (best == null || d < best)) best = d;
    }
    return best == null ? null : kmLabel(best);
  }

  static bool inSharedTrip(Rd10SharedTrip trip, String name) {
    final cleaned = cleanName(name);
    for (final day in trip.day) {
      for (final token in day.split(', ')) {
        final stripped = token.replaceFirst(RegExp(r'^\S+ '), '').replaceFirst(RegExp(r'/\d$'), '');
        if (stripped == cleaned) return true;
      }
    }
    return false;
  }

  static List<Rd06PublicTrip> publicTripsOf(String name) {
    final cleaned = cleanName(name);
    final rows = <Rd06PublicTrip>[];
    for (final trip in Rd10Data.list.values) {
      if (!Rd10Data.visible(trip)) continue;
      if (!inSharedTrip(trip, cleaned)) continue;
      rows.add(
        Rd06PublicTrip(
          id: trip.id,
          title: trip.title,
          photo: trip.pics.isEmpty ? '' : trip.pics.first,
          sub: L10n.rd06TripDays(trip.author, trip.day.length),
        ),
      );
    }
    return rows;
  }

  static String? cityGuess(String name) {
    final cleaned = cleanName(name);
    final addr = addressOf(cleaned);
    for (final city in mid.keys) {
      if (addr.contains(city)) return city;
    }
    final g = geo[cleaned];
    if (g == null) return null;
    String? bestCity;
    double? best;
    for (final entry in mid.entries) {
      final d = distanceKm((g.lat, g.lng), entry.value);
      if (d != null && (best == null || d < best)) {
        best = d;
        bestCity = entry.key;
      }
    }
    return bestCity;
  }

  static List<Rd02Spot> spotsFor(String city) => [
        ...Rd02Data.spots(city, eat: false),
        ...Rd02Data.spots(city, eat: true),
      ];
}
