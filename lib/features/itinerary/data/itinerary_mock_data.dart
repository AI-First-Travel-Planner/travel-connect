import 'package:flutter/material.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';

class PlaceCard {
  const PlaceCard({
    required this.name,
    required this.photo,
    required this.rating,
    required this.reviews,
    required this.distance,
    required this.address,
  });

  final String name;
  final String photo;
  final double rating;
  final String reviews;
  final String distance;
  final String address;
}

class NamedOption {
  const NamedOption({
    required this.name,
    required this.price,
    required this.distance,
    required this.photo,
  });

  final String name;

  /// Nghìn đồng cho một đêm hoặc một phần ăn, như bảng của prototype.
  final int price;
  final String distance;
  final String photo;

  int get priceVnd => price * 1000;
}

class TourCard {
  const TourCard({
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

class SharedTripCard {
  const SharedTripCard({
    required this.id,
    required this.title,
    required this.initials,
    required this.who,
    required this.when,
    required this.people,
    required this.days,
    required this.photos,
  });

  final String id;
  final String title;
  final String initials;
  final String who;
  final String when;
  final int people;
  final int days;
  final List<String> photos;
}

class PlaceType {
  const PlaceType({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

abstract final class ItineraryMockData {
  ItineraryMockData._();

  static const away = ['Cách 300 m', 'Cách 650 m', 'Cách 1,2 km'];

  static const durations = [30, 60, 90, 120, 180, 240];

  static const kinds = <PlaceType>[
    PlaceType(icon: Icons.restaurant, label: 'Ăn uống'),
    PlaceType(icon: Icons.bed_outlined, label: 'Chỗ ở'),
    PlaceType(icon: Icons.beach_access_outlined, label: 'Bãi biển'),
    PlaceType(icon: Icons.place_outlined, label: 'Điểm đến'),
    PlaceType(icon: Icons.shopping_bag_outlined, label: 'Mua sắm'),
    PlaceType(icon: Icons.church_outlined, label: 'Tâm linh'),
    PlaceType(icon: Icons.park_outlined, label: 'Thiên nhiên'),
    PlaceType(icon: Icons.celebration_outlined, label: 'Giải trí'),
  ];

  static const localEat = <String, List<NamedOption>>{
    'Hội An': [
      NamedOption(name: 'Cao lầu Cô Sáu', price: 60, distance: 'Cách 300 m', photo: 'hoian'),
      NamedOption(name: 'Cơm gà Bà Lành', price: 70, distance: 'Cách 650 m', photo: 'hoianst'),
      NamedOption(name: 'Mì Quảng Chú Năm', price: 55, distance: 'Cách 1,2 km', photo: 'miquang'),
    ],
    'Vũng Tàu': [
      NamedOption(name: 'Bánh khọt Dì Tư', price: 80, distance: 'Cách 300 m', photo: 'banhkhot'),
      NamedOption(name: 'Lẩu cá đuối Hai Lúa', price: 120, distance: 'Cách 650 m', photo: 'vungtau'),
      NamedOption(name: 'Bún riêu Cô Út', price: 50, distance: 'Cách 1,2 km', photo: 'vungtau'),
    ],
  };

  static const anyEat = [
    NamedOption(name: 'Quán cơm Mẹ Nấu', price: 60, distance: 'Cách 300 m', photo: 'palms'),
    NamedOption(name: 'Bếp Nhà Quê', price: 75, distance: 'Cách 650 m', photo: 'palms'),
    NamedOption(name: 'Bún Cô Hạnh', price: 50, distance: 'Cách 1,2 km', photo: 'palms'),
  ];

  static const localBed = <String, List<NamedOption>>{
    'Hội An': [
      NamedOption(name: 'Nhà vườn An Nhiên', price: 450, distance: 'Cách 300 m', photo: 'hoian'),
      NamedOption(name: 'Khách sạn Phố Hoài', price: 620, distance: 'Cách 650 m', photo: 'hoianst'),
      NamedOption(name: 'Homestay Lá Dừa', price: 380, distance: 'Cách 1,2 km', photo: 'palms'),
    ],
    'Vũng Tàu': [
      NamedOption(name: 'Khách sạn Sóng Xanh', price: 520, distance: 'Cách 300 m', photo: 'vungtau'),
      NamedOption(name: 'Homestay Gió Biển', price: 350, distance: 'Cách 650 m', photo: 'baisau'),
      NamedOption(name: 'Căn hộ Bãi Sau', price: 680, distance: 'Cách 1,2 km', photo: 'vungtau'),
    ],
  };

  static const anyBed = [
    NamedOption(name: 'Khách sạn trung tâm', price: 480, distance: 'Cách 300 m', photo: 'palms'),
    NamedOption(name: 'Nhà nghỉ gần chợ', price: 320, distance: 'Cách 650 m', photo: 'palms'),
    NamedOption(name: 'Homestay Yên', price: 390, distance: 'Cách 1,2 km', photo: 'palms'),
  ];

  static const hot = <String, List<PlaceCard>>{
    'Hội An': [
      PlaceCard(name: 'Biển Mỹ Khê', photo: 'mykhe', rating: 4.7, reviews: '4.699', distance: '25 km', address: 'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng'),
      PlaceCard(name: 'Bảo tàng Chăm', photo: 'cham', rating: 4.3, reviews: '5.118', distance: '28 km', address: '02 Đường 2 Tháng 9, Hải Châu, Đà Nẵng'),
      PlaceCard(name: 'Phố cổ', photo: 'hoianst', rating: 4.7, reviews: '29.436', distance: '300 m', address: 'Trần Phú, Minh An, Hội An'),
    ],
    'Vũng Tàu': [
      PlaceCard(name: 'Tượng Chúa Kitô', photo: 'tuongchua', rating: 4.6, reviews: '9.210', distance: '3 km', address: 'Đường Hạ Long, Phường 2, Vũng Tàu'),
      PlaceCard(name: 'Hải đăng', photo: 'haidang', rating: 4.5, reviews: '6.034', distance: '2 km', address: 'Hải Đăng, Phường 2, Vũng Tàu'),
      PlaceCard(name: 'Bánh khọt Dì Tư', photo: 'banhkhot', rating: 4.2, reviews: '3.580', distance: '871 m', address: '14 Hoàng Hoa Thám, Phường 2, Vũng Tàu'),
    ],
  };

  static const near = <String, List<PlaceCard>>{
    'Hội An': [
      PlaceCard(name: 'Cầu Rồng', photo: 'danang', rating: 4.6, reviews: '20.320', distance: '29 km', address: 'Nguyễn Văn Linh, Hải Châu, Đà Nẵng'),
      PlaceCard(name: 'Bán đảo Sơn Trà', photo: 'sontra', rating: 4.8, reviews: '1.276', distance: '34 km', address: 'Thọ Quang, Sơn Trà, Đà Nẵng'),
    ],
    'Vũng Tàu': [
      PlaceCard(name: 'Hòn Bà', photo: 'honba', rating: 4.4, reviews: '2.118', distance: '4 km', address: 'Đường Hạ Long, Phường 2, Vũng Tàu'),
      PlaceCard(name: 'Bãi Sau', photo: 'baisau', rating: 4.3, reviews: '22.448', distance: '1 km', address: 'Thuỳ Vân, Thắng Tam, Vũng Tàu'),
    ],
  };

  static const eats = <String, List<PlaceCard>>{
    'Hội An': [
      PlaceCard(name: 'Mì Quảng Chú Năm', photo: 'miquang', rating: 4.4, reviews: '1.785', distance: '900 m', address: '115 Trần Cao Vân, Cẩm Phô, Hội An'),
      PlaceCard(name: 'Cà phê Góc Phố', photo: 'hoian', rating: 4.1, reviews: '4.014', distance: '450 m', address: '130 Trần Phú, Minh An, Hội An'),
    ],
    'Vũng Tàu': [
      PlaceCard(name: 'Bánh khọt Dì Tư', photo: 'banhkhot', rating: 4.2, reviews: '3.580', distance: '871 m', address: '14 Hoàng Hoa Thám, Phường 2, Vũng Tàu'),
    ],
  };

  static const tours = <String, List<TourCard>>{
    'Hội An': [
      TourCard(name: 'Bán đảo Sơn Trà nửa ngày', photo: 'sontra', price: 455000, rating: 4.7, reviews: '543'),
      TourCard(name: 'Phố cổ lúc lên đèn', photo: 'hoianst', price: 135000, rating: 4.7, reviews: '1.000'),
      TourCard(name: 'Đà Nẵng trong một ngày', photo: 'danang', price: 425000, rating: 4.6, reviews: '812'),
    ],
    'Vũng Tàu': [
      TourCard(name: 'Hải đăng lúc mặt trời mọc', photo: 'haidang', price: 180000, rating: 4.6, reviews: '312'),
      TourCard(name: 'Chèo thuyền quanh Hòn Bà', photo: 'honba', price: 350000, rating: 4.5, reviews: '204'),
    ],
  };

  static const sharedTrips = <String, List<SharedTripCard>>{
    'Hội An': [
      SharedTripCard(id: 't1', title: 'Đà Nẵng, Hội An', initials: 'MA', who: 'Minh Anh', when: '12/12/2026', people: 2, days: 3, photos: ['mykhe', 'miquang', 'hoian', 'danang']),
      SharedTripCard(id: 's4', title: 'Hội An đi chậm', initials: 'QH', who: 'Quốc Huy', when: '16/11/2026', people: 1, days: 2, photos: ['hoian', 'miquang', 'hoianst']),
    ],
    'Vũng Tàu': [
      SharedTripCard(id: 's5', title: 'Vũng Tàu cuối tuần', initials: 'TH', who: 'Thu Hà', when: '02/11/2026', people: 4, days: 2, photos: ['vungtau', 'baisau', 'banhkhot', 'haidang']),
    ],
  };

  static const addresses = <String, String>{
    'Chùa Cầu': '186 Trần Phú, Minh An, Hội An',
    'Làng rau Trà Quế': 'Thôn Trà Quế, Cẩm Hà, Hội An',
    'Biển An Bàng': 'Đường Nguyễn Phan Vinh, Cẩm An, Hội An',
    'Làng gốm Thanh Hà': 'Phạm Phán, Thanh Hà, Hội An',
    'Cao lầu Cô Sáu': '26 Thái Phiên, Minh An, Hội An',
    'Cơm gà Bà Lành': '22 Phan Châu Trinh, Minh An, Hội An',
    'Mì Quảng Chú Năm': '115 Trần Cao Vân, Cẩm Phô, Hội An',
    'Cà phê Góc Phố': '130 Trần Phú, Minh An, Hội An',
    'Nhà vườn An Nhiên': '48 Trần Nhân Tông, Cẩm Thanh, Hội An',
    'Khách sạn Phố Hoài': '75 Hùng Vương, Cẩm Phô, Hội An',
    'Homestay Lá Dừa': '12 Tống Văn Sương, Cẩm Thanh, Hội An',
    'Bánh khọt Dì Tư': '14 Hoàng Hoa Thám, Phường 2, Vũng Tàu',
    'Lẩu cá đuối Hai Lúa': '40 Trương Công Định, Phường 3, Vũng Tàu',
    'Bún riêu Cô Út': '18 Lê Lợi, Phường 4, Vũng Tàu',
    'Khách sạn Sóng Xanh': '151 Thuỳ Vân, Thắng Tam, Vũng Tàu',
    'Homestay Gió Biển': '33 Phan Chu Trinh, Phường 2, Vũng Tàu',
    'Căn hộ Bãi Sau': '89 Thuỳ Vân, Thắng Tam, Vũng Tàu',
    'Quán cơm Mẹ Nấu': 'Trung tâm, Việt Nam',
    'Bếp Nhà Quê': 'Trung tâm, Việt Nam',
    'Bún Cô Hạnh': 'Trung tâm, Việt Nam',
    'Khách sạn trung tâm': 'Trung tâm, Việt Nam',
    'Nhà nghỉ gần chợ': 'Trung tâm, Việt Nam',
    'Homestay Yên': 'Trung tâm, Việt Nam',
  };

  /// Giờ mở cửa (phút sau nửa đêm) và thời lượng gợi ý.
  /// Nơi chưa có trong bảng thì để trống, không đoán.
  static final siteInfo = <String, (int, int, int?)>{
    'Phố cổ': (420, 1050, 120),
    'Chùa Cầu': (420, 1050, 60),
    'Chợ Hội An': (360, 1080, 60),
    'Làng gốm Thanh Hà': (480, 1050, 90),
    'Làng rau Trà Quế': (420, 1080, 120),
    'Biển An Bàng': (0, 0, 120),
    'Ngũ Hành Sơn': (420, 1050, 120),
    'Bảo tàng Chăm': (450, 1020, 90),
    'Bãi Sau': (0, 0, 120),
    'Hải đăng': (420, 1020, 60),
    'Tượng Chúa Kitô': (435, 1005, 90),
    'Bạch Dinh': (450, 1020, 60),
    'Chợ Xóm Lưới': (360, 1140, 60),
  };

  static List<NamedOption> eatOptions(String city) => localEat[city] ?? anyEat;

  static const hubPlaces = <String, List<String>>{
    'Hội An': ['Sân bay Đà Nẵng', 'Ga Đà Nẵng', 'Bến xe Đà Nẵng', 'Bến tàu Cửa Đại'],
    'Vũng Tàu': ['Bến xe Vũng Tàu', 'Bến tàu Cầu Đá', 'Sân bay Tân Sơn Nhất'],
  };

  static const fallbackHubs = ['Sân bay', 'Nhà ga', 'Bến xe'];

  static IconData placeIcon(String name) {
    if (name.startsWith('Sân bay')) return Icons.flight;
    if (name.startsWith('Ga ') || name.startsWith('Nhà ga')) return Icons.train;
    if (name.startsWith('Bến tàu')) return Icons.directions_boat;
    if (name.startsWith('Bến xe')) return Icons.directions_bus;
    return Icons.place_outlined;
  }

  static String dayOf(int day) => '${L10n.dayN} ${day + 1}';

  static String travelTimeSummary(int time, int dayOffset) => dayOffset <= 0
      ? clock(time)
      : dayOffset == 1
          ? '${clock(time % 1440)} ${L10n.nextDay}'
          : '${clock(time % 1440)} ${L10n.afterDays(dayOffset)}';

  static String moveFeeLabel(int? fee) =>
      fee == null ? L10n.notDetermined : fee == 0 ? L10n.freeShort : money(fee);

  static List<NamedOption> bedOptions(String city) => localBed[city] ?? anyBed;

  static List<PlaceCard> hotPlaces(String city) => hot[city] ?? const [];

  static List<PlaceCard> nearPlaces(String city) => near[city] ?? const [];

  static List<PlaceCard> eatPlaces(String city) => eats[city] ?? const [];

  static List<TourCard> tourCards(String city) => tours[city] ?? const [];

  static List<SharedTripCard> trips(String city) => sharedTrips[city] ?? const [];

  static String addressOf(String name, String city) => addresses[name] ?? 'Trung tâm, $city';

  static (int, int)? openHoursOf(String name) {
    final info = siteInfo[name];
    if (info == null || info.$1 == 0) return null;
    return (info.$1, info.$2);
  }

  static int? suggestedLength(String name) => siteInfo[name]?.$3;

  static String? photoOf(String name) {
    for (final list in [...hot.values, ...near.values, ...eats.values]) {
      for (final p in list) {
        if (p.name == name) return p.photo;
      }
    }
    for (final list in [...localEat.values, ...localBed.values]) {
      for (final p in list) {
        if (p.name == name) return p.photo;
      }
    }
    for (final p in [...anyEat, ...anyBed]) {
      if (p.name == name) return p.photo;
    }
    return null;
  }

  /// Điểm đánh giá của nơi có trong bảng mô tả của prototype (RATE của man-57.js).
  static (double, String)? ratingOf(String name) {
    for (final list in [...hot.values, ...near.values, ...eats.values]) {
      for (final p in list) {
        if (p.name == name) return (p.rating, p.reviews);
      }
    }
    for (final list in tours.values) {
      for (final p in list) {
        if (p.name == name) return (p.rating, p.reviews);
      }
    }
    return null;
  }

  /// Giá tour theo bảng TOUR của prototype (PRICE19), dùng khi chưa có ngân sách riêng.
  static int? tourPriceOf(String name) {
    for (final list in tours.values) {
      for (final p in list) {
        if (p.name == name) return p.price;
      }
    }
    return null;
  }

  /// Tour có trang nhà cung cấp để mở (TINFO.web của man-19.js).
  static bool hasProviderPage(String name) =>
      tours.values.expand((x) => x).any((p) => p.name == name);

  /// Nơi dự phòng / gợi ý thay thế quanh thành phố (alt57 của man-57.js).
  static const closePlaces = <String, List<(String, String)>>{
    'Hội An': [
      ('Làng gốm Thanh Hà', 'Cách 3 km'),
      ('Làng rau Trà Quế', 'Cách 3,5 km'),
      ('Biển An Bàng', 'Cách 5 km'),
    ],
  };

  static List<(String, String)> backupOptions(String city, {required bool isEatery, required Set<String> used}) {
    final nearby = closePlaces[city] ?? const <(String, String)>[];
    final spots = [
      ...hot[city] ?? const <PlaceCard>[],
      ...near[city] ?? const <PlaceCard>[],
    ].map((p) => (p.name, 'Cách ${p.distance}, ${p.rating} điểm'));
    final eateries = [
      ...(eatOptions(city)).map((o) => (o.name, '${o.distance}, ${money(o.priceVnd)}')),
      ...eats[city]?.map((p) => (p.name, 'Cách ${p.distance}, ${p.rating} điểm')) ?? const <(String, String)>[],
    ];
    return [...(isEatery ? eateries : [...nearby, ...spots, ...eateries])]
        .where((x) => !used.contains(x.$1))
        .toList();
  }

  static String legLabel(LegMode m) => switch (m) {
        LegMode.walk => 'Đi bộ',
        LegMode.motorbike => 'Xe máy',
        LegMode.car => 'Ô tô',
        LegMode.coach => 'Xe khách',
        LegMode.train => 'Tàu hoả',
        LegMode.boat => 'Tàu thuỷ',
        LegMode.plane => 'Máy bay',
        LegMode.taxi => 'Taxi, xe công nghệ',
      };

  static IconData legIcon(LegMode? m) => switch (m) {
        null || LegMode.walk => Icons.directions_walk,
        LegMode.motorbike => Icons.two_wheeler,
        LegMode.car => Icons.directions_car,
        LegMode.coach => Icons.directions_bus,
        LegMode.train => Icons.train,
        LegMode.boat => Icons.directions_boat,
        LegMode.plane => Icons.flight,
        LegMode.taxi => Icons.local_taxi,
      };

  static IconData kindIcon(StopKind k) => switch (k) {
        StopKind.eat => Icons.restaurant,
        StopKind.bed => Icons.bed_outlined,
        StopKind.move => Icons.directions_bus_outlined,
        StopKind.spot => Icons.place_outlined,
      };

  static StopKind kindOfType(int type) => switch (type) {
        0 => StopKind.eat,
        1 => StopKind.bed,
        _ => StopKind.spot,
      };
}
