import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/utils/format.dart';

class Rd50Photo {
  Rd50Photo({
    required this.photo,
    this.filter = 0,
    this.frame = 0,
    this.ratio = 0,
    this.mirror = false,
  });

  final String photo;
  int filter;
  int frame;
  int ratio;
  bool mirror;

  Rd50Photo copy() => Rd50Photo(
        photo: photo,
        filter: filter,
        frame: frame,
        ratio: ratio,
        mirror: mirror,
      );

  String signature() => '$photo|$filter|$frame|$ratio|$mirror';
}

class Rd50Place {
  const Rd50Place({
    required this.name,
    this.address = '',
    this.lat,
    this.lng,
    this.photo,
    this.own = false,
    this.closed = false,
  });

  final String name;
  final String address;
  final double? lat;
  final double? lng;
  final String? photo;
  final bool own;
  final bool closed;

  List<double?> get at => [lat, lng];
}

class Rd50Cost {
  const Rd50Cost({
    required this.amount,
    required this.toExpenses,
    required this.showInPost,
  });

  final int amount;
  final bool toExpenses;
  final bool showInPost;
}

class Rd50RichText {
  const Rd50RichText(this.spans, this.plain);

  final List<Rd50Span> spans;
  final String plain;

  static const empty = Rd50RichText([], '');

  bool get isEmpty => plain.trim().isEmpty;

  String markup() => spans.map((s) => s.markup()).join();
}

class Rd50Span {
  const Rd50Span(this.text, {this.bold = false, this.italic = false, this.bullet = false});

  final String text;
  final bool bold;
  final bool italic;
  final bool bullet;

  String markup() {
    var out = text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
    if (bold) out = '<b>$out</b>';
    if (italic) out = '<i>$out</i>';
    if (bullet) out = '<li>$out</li>';
    return out;
  }

  TextStyle style(TextStyle base) {
    var style = base;
    if (bold) style = style.copyWith(fontWeight: FontWeight.w700);
    if (italic) style = style.copyWith(fontStyle: FontStyle.italic);
    return style;
  }
}

class Rd50Draft {
  Rd50Draft({
    List<Rd50Photo>? photos,
    this.current,
    this.captureCount = 0,
    this.filter = 0,
    this.category = 0,
    this.frame = 0,
    this.ratio = 0,
    this.flash = false,
    this.front = 0,
    this.place,
    this.query = '',
    this.text = Rd50RichText.empty,
    List<int>? scores,
    this.dayOffset = 0,
    this.see = 'all',
    this.cost,
    this.tripId,
    this.expanded = false,
    this.id,
    this.baseOrder = 0,
    this.originRoute = '',
    this.likes = 0,
    this.publishedAt,
    this.saved = false,
    List<String>? memoryIds,
    this.expenseId,
    this.expenseTripId,
    this.tripAuto = false,
  }) : photos = photos ?? <Rd50Photo>[],
        scores = List<int>.of(scores ?? const [0, 0, 0, 0]),
        memoryIds = List<String>.of(memoryIds ?? const []);
  final List<Rd50Photo> photos;
  int? current;
  int captureCount;
  int filter;
  int category;
  int frame;
  int ratio;
  bool flash;
  int front;
  Rd50Place? place;
  String query;
  Rd50RichText text;
  final List<int> scores;
  int dayOffset;
  String see;
  Rd50Cost? cost;
  int? tripId;
  bool tripAuto;
  bool expanded;
  String? id;
  double baseOrder;
  String originRoute;
  int likes;
  DateTime? publishedAt;
  bool saved;
  List<String> memoryIds;
  String? expenseId;
  int? expenseTripId;

  Rd50Photo? get editingPhoto => current == null ? null : (current! < photos.length ? photos[current!] : null);

  Rd50Photo previewPhoto() => editingPhoto ??
      Rd50Photo(
        photo: Rd50Data.sceneOf(this),
        filter: filter,
        frame: frame,
        ratio: ratio,
        mirror: front == 1,
      );

  String signature() => [
        for (final p in photos) p.signature(),
        text.markup(),
        scores.join(','),
        cost?.amount,
        cost?.toExpenses,
        cost?.showInPost,
        see,
        dayOffset,
        tripId,
        place?.name ?? '',
        place?.address ?? '',
      ].join('|');

  Rd50Draft copyForEdit() {
    final copy = Rd50Draft(
      photos: [for (final p in photos) p.copy()],
      current: null,
      captureCount: captureCount,
      filter: filter,
      category: category,
      frame: frame,
      ratio: ratio,
      flash: flash,
      front: front,
      place: place,
      query: '',
      text: text,
      scores: List<int>.of(scores),
      dayOffset: dayOffset,
      see: see,
      cost: cost,
      tripId: tripId,
      tripAuto: tripAuto,
      id: id,
      baseOrder: baseOrder,
      originRoute: originRoute,
      likes: likes,
      publishedAt: publishedAt,
      saved: saved,
      memoryIds: List.of(memoryIds),
      expenseId: expenseId,
      expenseTripId: expenseTripId,
    );
    return copy;
  }
}

abstract final class Rd50Data {
  static const here = Rd50Place(
    name: 'Đường 2 Tháng 9',
    address: 'Hải Châu, Đà Nẵng, Việt Nam',
    lat: 16.0608,
    lng: 108.2238,
    own: true,
  );

  static const maxPhotos = 6;
  static const maxHistory = 4;

  static const categories = ['Du lịch', 'Tông màu', 'Phim', 'Đen trắng'];
  static const frames = ['Không khung', 'Ảnh lấy liền', 'Thẻ địa điểm', 'Cuộn phim'];
  static const ratios = ['3:2', '4:3', '1:1'];
  static const marks = ['Đồ ăn', 'Giá cả', 'Không gian', 'Dịch vụ'];
  static const markIcons = [Icons.restaurant_outlined, Icons.monetization_on_outlined, Icons.weekend_outlined, Icons.notifications_none];
  static const markTones = [2, 3, 4, 0];

  static const seeOptions = [
    ('all', 'Công khai', 'Mọi người xem được ở Khám phá', Icons.public),
    ('fr', 'Bạn bè', 'Chỉ bạn bè của bạn xem được', Icons.groups),
    ('me', 'Chỉ mình tôi', 'Không ai khác thấy bài này', Icons.lock_outline),
  ];

  static const roll = [
    'danang',
    'hoianst',
    'mykhe',
    'hue',
    'vungtau',
    'dalat',
    'sontra',
    'baisau',
    'haidang',
    'miquang',
    'cham',
    'hoian',
  ];

  static final places = <Rd50Place>[
    Rd50Place(name: 'Bảo tàng Chăm', address: '2 Tháng 9, Hải Châu, Đà Nẵng, Việt Nam', lat: 16.0605, lng: 108.2233, photo: 'cham'),
    Rd50Place(name: 'Cầu Rồng', address: 'Bạch Đằng, Hải Châu, Đà Nẵng, Việt Nam', lat: 16.0612, lng: 108.2275, photo: 'danang'),
    Rd50Place(name: 'Biển Mỹ Khê', address: 'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng, Việt Nam', lat: 16.0610, lng: 108.2470, photo: 'mykhe'),
    Rd50Place(name: 'Chợ Hàn', address: '119 Trần Phú, Hải Châu, Đà Nẵng, Việt Nam', lat: 16.0682, lng: 108.2245, photo: 'danang'),
    Rd50Place(name: 'Mì Quảng Cô Bảy', address: '32 Hoàng Văn Thụ, Hải Châu, Đà Nẵng, Việt Nam', lat: 16.0655, lng: 108.2200, photo: 'miquang'),
    Rd50Place(name: 'Mì Quảng Bà Mua', address: '19 Trần Bình Trọng, Hải Châu, Đà Nẵng, Việt Nam', lat: 16.0592, lng: 108.2195, photo: 'miquang'),
    Rd50Place(name: 'Mì Quảng Chú Năm', address: '115 Trần Cao Vân, Cẩm Phô, Hội An, Việt Nam', lat: 15.8805, lng: 108.3215, photo: 'miquang'),
    Rd50Place(name: 'Bún chả cá Ông Tư', address: '113 Nguyễn Chí Thanh, Hải Châu, Đà Nẵng, Việt Nam', lat: 16.0700, lng: 108.2160, photo: 'miquang'),
    Rd50Place(name: 'Bánh xèo Dì Lan', address: '23 Hoàng Diệu, Hải Châu, Đà Nẵng, Việt Nam', lat: 16.0580, lng: 108.2165, photo: 'miquang'),
    Rd50Place(name: 'Bánh mì Cô Tư', address: '47 Phan Tứ, Ngũ Hành Sơn, Đà Nẵng, Việt Nam', lat: 16.0560, lng: 108.2420, photo: 'miquang'),
    Rd50Place(name: 'Hải sản Cô Năm', address: 'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng, Việt Nam', lat: 16.0750, lng: 108.2465, photo: 'sontra'),
    Rd50Place(name: 'Cà phê Sân Thượng', address: '88 Bạch Đằng, Hải Châu, Đà Nẵng, Việt Nam', lat: 16.0690, lng: 108.2252, photo: 'danang'),
    Rd50Place(name: 'Ngũ Hành Sơn', address: 'Ngũ Hành Sơn, Đà Nẵng, Việt Nam', lat: 16.0040, lng: 108.2635, photo: 'sontra'),
    Rd50Place(name: 'Bán đảo Sơn Trà', address: 'Sơn Trà, Đà Nẵng, Việt Nam', lat: 16.1200, lng: 108.2770, photo: 'sontra'),
    Rd50Place(name: 'Sơn Trà Marina', address: 'Hồ Xanh, Thọ Quang, Sơn Trà, Đà Nẵng, Việt Nam', lat: 16.1080, lng: 108.2560, photo: 'sontra'),
    Rd50Place(name: 'Chùa Linh Ứng', address: 'Hoàng Sa, Thọ Quang, Sơn Trà, Đà Nẵng, Việt Nam', lat: 16.1003, lng: 108.2777, photo: 'sontra'),
    Rd50Place(name: 'Khách sạn Sông Xanh', address: '96 Bạch Đằng, Hải Châu, Đà Nẵng, Việt Nam', lat: 16.0675, lng: 108.2250, photo: 'danang'),
    Rd50Place(name: 'Homestay Gần Biển', address: '12 An Thượng 4, Ngũ Hành Sơn, Đà Nẵng, Việt Nam', lat: 16.0590, lng: 108.2440, photo: 'mykhe'),
    Rd50Place(name: 'Căn hộ Mỹ Khê', address: 'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng, Việt Nam', lat: 16.0635, lng: 108.2455, photo: 'mykhe'),
    Rd50Place(name: 'Khu nghỉ Hàng Dừa', address: 'Trường Sa, Ngũ Hành Sơn, Đà Nẵng, Việt Nam', lat: 16.0100, lng: 108.2650, photo: 'palms'),
    Rd50Place(name: 'Bãi Sau', address: 'Thắng Tam, Vũng Tàu, TP. Hồ Chí Minh, Việt Nam', lat: 10.3380, lng: 107.0930, photo: 'baisau'),
    Rd50Place(name: 'Bãi Trước', address: 'Phường 2, Vũng Tàu, TP. Hồ Chí Minh, Việt Nam', lat: 10.3445, lng: 107.0725, photo: 'vungtau'),
    Rd50Place(name: 'Bánh khọt Gốc Vú Sữa', address: '14 Nguyễn Trường Tộ, Phường 2, Vũng Tàu, Việt Nam', lat: 10.3435, lng: 107.0790, photo: 'banhkhot'),
    Rd50Place(name: 'Phố cổ', address: 'Minh An, Hội An, Đà Nẵng, Việt Nam', lat: 15.8773, lng: 108.3290, photo: 'hoian'),
    Rd50Place(name: 'Chùa Cầu', address: '186 Trần Phú, Minh An, Hội An, Việt Nam', lat: 15.8771, lng: 108.3260, photo: 'hoian'),
    Rd50Place(name: 'Café Phố Hội', address: '62 Trần Phú, Minh An, Hội An, Đà Nẵng, Việt Nam', lat: 15.8774, lng: 108.3270, photo: 'hoianst'),
    Rd50Place(name: 'Cao lầu Cô Sáu', address: '26 Thái Phiên, Minh An, Hội An, Việt Nam', lat: 15.8802, lng: 108.3285, photo: 'hoian'),
    Rd50Place(name: 'Cơm gà Bà Lành', address: '22 Phan Châu Trinh, Minh An, Hội An, Việt Nam', lat: 15.8790, lng: 108.3295, photo: 'hoian'),
    Rd50Place(name: 'Chè bắp Cẩm Nam', address: 'Đường Cẩm Nam, Cẩm Nam, Hội An, Việt Nam', lat: 15.8715, lng: 108.3345, photo: 'hoian', closed: true),
    Rd50Place(name: 'Hồ Hoàn Kiếm', address: 'Đinh Tiên Hoàng, Hoàn Kiếm, Hà Nội, Việt Nam', lat: 21.0287, lng: 105.8523, photo: 'hanoi'),
    Rd50Place(name: 'Phở Cụ Tùng', address: '49 Bát Đàn, Hoàn Kiếm, Hà Nội, Việt Nam', lat: 21.0330, lng: 105.8460, photo: 'hanoi'),
    Rd50Place(name: 'Hồ Xuân Hương', address: 'Trần Quốc Toản, Phường 1, Đà Lạt, Việt Nam', lat: 11.9420, lng: 108.4460, photo: 'dalat'),
    Rd50Place(name: 'Thác Datanla', address: 'Đèo Prenn, Phường 3, Đà Lạt, Việt Nam', lat: 11.9030, lng: 108.4490, photo: 'dalat'),
    Rd50Place(name: 'Bãi biển Trần Phú', address: 'Trần Phú, Lộc Thọ, Nha Trang, Việt Nam', lat: 12.2400, lng: 109.1970, photo: 'nhatrang'),
    Rd50Place(name: 'Chợ Bến Thành', address: 'Lê Lợi, Quận 1, Hồ Chí Minh, Việt Nam', lat: 10.7725, lng: 106.6980, photo: 'hcm'),
    Rd50Place(name: 'Mũi Nai', address: 'Phường Pháo Đài, Hà Tiên, An Giang, Việt Nam', lat: 10.3800, lng: 104.4490, photo: 'hatien'),
    Rd50Place(name: 'Ngọ Môn', address: 'Đường 23 Tháng 8, Phú Hậu, Huế, Việt Nam', lat: 16.4675, lng: 107.5790, photo: 'hue'),
    Rd50Place(name: 'Đại Nội', address: 'Đường 23 Tháng 8, Phú Hậu, Huế, Việt Nam', lat: 16.4698, lng: 107.5774, photo: 'hue'),
  ];

  static final List<String> searchHistory = ['Cầu Rồng', 'cà phê'];

  static const cityCenters = <String, List<double>>{
    'Hội An': [15.8794, 108.328],
    'Đà Nẵng': [16.0612, 108.2275],
    'Huế': [16.4637, 107.5909],
    'Vũng Tàu': [10.346, 107.0843],
    'Nha Trang': [12.2388, 109.1967],
    'Hà Nội': [21.0285, 105.8542],
    'Đà Lạt': [11.9404, 108.4583],
    'Hà Tiên': [10.383, 104.4875],
    'Hồ Chí Minh': [10.7769, 106.7009],
    'Sài Gòn': [10.7769, 106.7009],
  };

  static final Map<String, String> placePhotos = {
    for (final p in places) if (p.photo != null) p.name: p.photo!,
  };

  static const pinnedAddress = 'Đã ghim trên bản đồ';

  static double distanceKm(List<double?> a, List<double?> b) {
    final x = a[0], y = a[1], u = b[0], v = b[1];
    if (x == null || y == null || u == null || v == null) return 0;
    final dx = (x - u) * 111.2;
    final dy = (y - v) * 111.2 * cos(x * pi / 180);
    return sqrt(dx * dx + dy * dy);
  }

  static String kmText(double d) {
    if (d < 1) {
      final m = (d * 100).round() * 10;
      return '${m < 10 ? 10 : m} m';
    }
    if (d < 10) return '${(d * 10).round() / 10} km';
    return '${d.round()} km';
  }

  static double? distanceOf(Rd50Place? place) => place?.lat == null || place?.lng == null
      ? null
      : distanceKm([place!.lat, place.lng], [here.lat, here.lng]);

  static bool isVerified(Rd50Draft draft) {
    final place = draft.place;
    if (place == null || place.lat == null || place.lng == null) return false;
    final d = distanceKm([place.lat, place.lng], [here.lat, here.lng]);
    return d < 1 && draft.dayOffset == 0;
  }

  static String verificationMessage(Rd50Draft draft) {
    final place = draft.place;
    if (place == null || place.lat == null || place.lng == null) {
      return 'Nơi này chưa có vị trí trên bản đồ. Bài sẽ ghi "Chưa xác thực vị trí".';
    }
    final d = distanceKm([place.lat, place.lng], [here.lat, here.lng]);
    if (d >= 1) {
      return 'Bạn đang cách địa điểm này ${kmText(d)}. Bài sẽ ghi "Chưa xác thực vị trí".';
    }
    return 'Check-in cho ngày đã qua. Bài sẽ ghi "Chưa xác thực vị trí".';
  }

  static Rd50Place? placeNamed(String name) {
    for (final p in places) {
      if (p.name == name) return p;
    }
    return null;
  }

  static String addressOf(Rd50Place place) =>
      place.address.isEmpty ? 'Địa chỉ: chưa xác định' : place.address;

  static String photoOf(String name) => placePhotos[name] ?? 'palms';

  static List<Rd50Place> nearby() {
    final list = List<Rd50Place>.of(places.where((p) => !p.closed));
    list.sort((a, b) {
      final da = distanceKm([a.lat, a.lng], [here.lat, here.lng]);
      final db = distanceKm([b.lat, b.lng], [here.lat, here.lng]);
      return da.compareTo(db);
    });
    return list;
  }

  static List<Rd50Place> search(String query) {
    final q = bare(query.trim());
    if (q.isEmpty) return const [];
    return nearby().where((p) => bare('${p.name} ${p.address}').contains(q)).take(8).toList();
  }

  static String sceneOf(Rd50Draft draft) {
    final extra = <String>[
      if (draft.place != null && !draft.place!.own) photoOf(draft.place!.name),
      'cham',
      'danang',
      'miquang',
      'sontra',
      'mykhe',
      ...roll,
    ];
    final list = <String>[...{for (final p in extra) p}];
    return list[(draft.captureCount + draft.front * 3) % list.length];
  }

  static void rememberSearch(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    searchHistory.removeWhere((x) => x == q);
    searchHistory.insert(0, q);
    if (searchHistory.length > maxHistory) searchHistory.removeRange(maxHistory, searchHistory.length);
  }

  static DateTime dayOf(int offset) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day).subtract(Duration(days: offset));
  }

  static String frameDate(int offset) => dayMonth(dayOf(offset));

  static String dayLabel(int offset) => switch (offset) {
        0 => 'Hôm nay',
        1 => 'Hôm qua',
        _ => dayMonth(dayOf(offset)),
      };

  static String daySubLabel(int offset) => switch (offset) {
        0 => dayMonth(dayOf(offset)),
        1 => dayMonth(dayOf(offset)),
        _ => weekdayShort(dayOf(offset)),
      };

  static String whenLabel(Rd50Draft draft) {
    final see = seeOptions.firstWhere((x) => x.$1 == draft.see);
    final date = draft.dayOffset == 0 ? 'Vừa xong' : dayLabel(draft.dayOffset);
    return draft.see == 'all' ? date : '$date · ${see.$2}';
  }

  static int categoryOfPlace(Rd50Place? place) {
    if (place == null) return 3;
    final n = place.name;
    if (n.contains('Mì Quảng') ||
        n.contains('Bún') ||
        n.contains('Bánh') ||
        n.contains('Cơm') ||
        n.contains('Hải sản') ||
        n.contains('Cà phê') ||
        n.contains('Café') ||
        n.contains('Chè')) {
      return 0;
    }
    if (n.contains('Chuyến') || n.contains('Taxi') || n.contains('Xe')) return 1;
    if (n.contains('Khách sạn') || n.contains('Homestay') || n.contains('Căn hộ') || n.contains('Khu nghỉ')) return 2;
    if (n.contains('Vé') || n.contains('Bảo tàng')) return 3;
    return 4;
  }
}
