import '../../../core/l10n/strings.dart';
import '../../../core/utils/format.dart';
import '../../trips/data/rd13_data.dart';
import '../data/rd08_data.dart';
import '../data/rd09_data.dart';
import '../data/rd10_data.dart';

class Rd04Event {
  const Rd04Event({
    required this.index,
    required this.name,
    required this.photo,
    required this.when,
    required this.place,
    required this.city,
    required this.kind,
    required this.summary,
    this.time,
    this.fee,
    this.tip = '',
  });

  final int index;
  final String name;
  final String photo;
  final String? when;
  final String place;
  final String city;
  final String kind;
  final String summary;
  final (int, int)? time;
  final int? fee;
  final String tip;

  String get whenLabel => when ?? L10n.rd04TimeUnknown;
}

class Rd04Place {
  const Rd04Place({
    required this.name,
    this.photo,
    this.rating,
    this.reviews = '',
    this.address,
  });

  final String name;
  final String? photo;
  final double? rating;
  final String reviews;
  final String? address;
}

class Rd04Stay {
  const Rd04Stay({
    required this.name,
    required this.price,
    this.address,
  });

  final String name;
  final int price;
  final String? address;
}

class Rd04Tour {
  const Rd04Tour({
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

class Rd04Trip {
  const Rd04Trip({required this.trip});

  final Rd10SharedTrip trip;

  String get id => trip.id;
  String get title => trip.title;
  String get photo => trip.pics.first;
  int get days => trip.day.length;
  String get author => trip.author;
  int get likes => trip.likes;
  int get uses => Rd10Data.uses(trip);
}

class Rd04State {
  static final _recent = List<String>.of(L10n.initialRecent);
  static final _events = <String>{};

  Rd04State({
    this.query = '',
    this.tab = 0,
    List<String>? recent,
  }) : recent = recent ?? _recent;

  String query;
  int tab;
  final List<String> recent;
  final Set<String> savedEvents = _events;

  void keepQuery() {
    final q = query.trim();
    if (q.isEmpty) return;
    final bare = Rd13Data.bare(q);
    recent.removeWhere((x) => Rd13Data.bare(x) == bare);
    recent.insert(0, q);
    if (recent.length > 6) recent.removeRange(6, recent.length);
  }

  void setQuery(String value) {
    query = value;
    tab = 0;
  }

  void clearAllRecent() => recent.clear();
}

abstract final class Rd04Data {
  static const hints = [
    'Đà Nẵng',
    'Hội An',
    'Vũng Tàu',
    'Cà phê',
    'Bánh khọt',
    'Biển',
  ];

  static const events = <Rd04Event>[
    Rd04Event(
      index: 0,
      name: 'Cầu Rồng phun lửa',
      photo: 'danang',
      when: '21:00 thứ bảy và chủ nhật',
      place: 'Cầu Rồng',
      city: 'Đà Nẵng',
      kind: 'Biểu diễn',
      summary: 'Đầu rồng phun lửa rồi phun nước, ngay trên sông Hàn.',
      time: (1260, 1275),
      fee: 0,
      tip: 'Tới sớm 30 phút để có chỗ đứng gần đầu rồng',
    ),
    Rd04Event(
      index: 1,
      name: 'Đêm phố cổ thả đèn hoa đăng',
      photo: 'hoianst',
      when: 'Tối 14 âm lịch hằng tháng',
      place: 'Phố cổ',
      city: 'Hội An',
      kind: 'Lễ hội',
      summary: 'Phố cổ tắt bớt đèn điện, thắp đèn lồng và thả hoa đăng trên sông Hoài.',
      time: (1080, 1290),
      tip: 'Đẹp nhất sau 19:00, khi phố tắt bớt đèn điện',
    ),
    Rd04Event(
      index: 2,
      name: 'Ngắm bình minh trên Hải đăng',
      photo: 'haidang',
      when: '5:30 sáng cuối tuần',
      place: 'Hải đăng',
      city: 'Vũng Tàu',
      kind: 'Ngắm cảnh',
      summary: 'Cùng đi bộ lên Hải đăng đón mặt trời mọc.',
      time: (330, 390),
      tip: 'Đường lên dốc, nên mang nước và áo khoác mỏng',
    ),
    Rd04Event(
      index: 3,
      name: 'Tuần lễ ẩm thực biển',
      photo: 'banhkhot',
      when: null,
      place: 'Bãi Sau',
      city: 'Vũng Tàu',
      kind: 'Ẩm thực',
      summary: 'Các quầy món biển và bánh khọt bên Bãi Sau.',
    ),
    Rd04Event(
      index: 4,
      name: 'Đêm nhạc bên sông Hương',
      photo: 'hue',
      when: null,
      place: 'Đại Nội',
      city: 'Huế',
      kind: 'Âm nhạc',
      summary: 'Đêm nhạc ngoài trời bên sông Hương.',
    ),
    Rd04Event(
      index: 5,
      name: 'Không gian đèn lồng sông Hoài',
      photo: 'hoian',
      when: '07/12/2026 – 20/02/2027',
      place: 'Chùa Cầu',
      city: 'Hội An',
      kind: 'Triển lãm',
      summary: 'Các cụm đèn lồng nghệ thuật đặt dọc bờ sông Hoài.',
      fee: 0,
      tip: 'Đẹp nhất sau khi lên đèn buổi tối',
    ),
  ];

  static const _hot = <Rd04Place>[
    Rd04Place(name: 'Biển Mỹ Khê', photo: 'mykhe', rating: 4.7, reviews: '4.699', address: 'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng'),
    Rd04Place(name: 'Bảo tàng Chăm', photo: 'cham', rating: 4.3, reviews: '5.118', address: '02 Đường 2 Tháng 9, Hải Châu, Đà Nẵng'),
    Rd04Place(name: 'Phố cổ', photo: 'hoianst', rating: 4.7, reviews: '29.436', address: 'Trần Phú, Minh An, Hội An'),
    Rd04Place(name: 'Tượng Chúa Kitô', photo: 'tuongchua', rating: 4.6, reviews: '9.210', address: 'Đường Hạ Long, Phường 2, Vũng Tàu'),
    Rd04Place(name: 'Hải đăng', photo: 'haidang', rating: 4.5, reviews: '6.034', address: 'Hải Đăng, Phường 2, Vũng Tàu'),
    Rd04Place(name: 'Bánh khọt Dì Tư', photo: 'banhkhot', rating: 4.2, reviews: '3.580', address: '14 Hoàng Hoa Thám, Phường 2, Vũng Tàu'),
    Rd04Place(name: 'Cầu Rồng', photo: 'danang', rating: 4.6, reviews: '20.320', address: 'Nguyễn Văn Linh, Hải Châu, Đà Nẵng'),
    Rd04Place(name: 'Bán đảo Sơn Trà', photo: 'sontra', rating: 4.8, reviews: '1.276', address: 'Thọ Quang, Sơn Trà, Đà Nẵng'),
    Rd04Place(name: 'Hòn Bà', photo: 'honba', rating: 4.4, reviews: '2.118', address: 'Đường Hạ Long, Phường 2, Vũng Tàu'),
    Rd04Place(name: 'Bãi Sau', photo: 'baisau', rating: 4.3, reviews: '22.448', address: 'Thuỳ Vân, Thắng Tam, Vũng Tàu'),
    Rd04Place(name: 'Mì Quảng Chú Năm', photo: 'miquang', rating: 4.4, reviews: '1.785', address: '115 Trần Cao Vân, Cẩm Phô, Hội An'),
    Rd04Place(name: 'Cà phê Góc Phố', photo: 'hoian', rating: 4.1, reviews: '4.014', address: '130 Trần Phú, Minh An, Hội An'),
  ];

  static const _sites = <Rd04Place>[
    Rd04Place(name: 'Chùa Cầu', address: '186 Trần Phú, Minh An, Hội An'),
    Rd04Place(name: 'Chợ Hội An', address: 'Trần Quý Cáp, Minh An, Hội An'),
    Rd04Place(name: 'Làng gốm Thanh Hà', address: 'Phạm Phán, Thanh Hà, Hội An'),
    Rd04Place(name: 'Làng rau Trà Quế', address: 'Thôn Trà Quế, Cẩm Hà, Hội An'),
    Rd04Place(name: 'Biển An Bàng', address: 'Đường Nguyễn Phan Vinh, Cẩm An, Hội An'),
    Rd04Place(name: 'Ngũ Hành Sơn', address: '81 Huyền Trân Công Chúa, Ngũ Hành Sơn, Đà Nẵng'),
    Rd04Place(name: 'Bãi Trước', address: 'Quang Trung, Phường 1, Vũng Tàu'),
    Rd04Place(name: 'Mũi Nghinh Phong', address: 'Đường Hạ Long, Phường 2, Vũng Tàu'),
    Rd04Place(name: 'Bạch Dinh', address: '4 Trần Phú, Phường 1, Vũng Tàu'),
    Rd04Place(name: 'Chợ Xóm Lưới', address: 'Nguyễn Công Trứ, Phường 1, Vũng Tàu'),
    Rd04Place(name: 'Đại Nội', address: 'Huế'),
    Rd04Place(name: 'Chùa Thiên Mụ', address: 'Huế'),
    Rd04Place(name: 'Lăng Khải Định', address: 'Huế'),
    Rd04Place(name: 'Hồ Xuân Hương', address: 'Đà Lạt'),
    Rd04Place(name: 'Chợ Đà Lạt', address: 'Đà Lạt'),
    Rd04Place(name: 'Thác Datanla', address: 'Đà Lạt'),
    Rd04Place(name: 'Tháp Bà Ponagar', address: 'Nha Trang'),
    Rd04Place(name: 'Hòn Chồng', address: 'Nha Trang'),
    Rd04Place(name: 'Chợ Đầm', address: 'Nha Trang'),
    Rd04Place(name: 'Hồ Hoàn Kiếm', address: 'Hà Nội'),
    Rd04Place(name: 'Văn Miếu', address: 'Hà Nội'),
    Rd04Place(name: 'Chợ Đồng Xuân', address: 'Hà Nội'),
    Rd04Place(name: 'Thạch Động', address: 'Hà Tiên'),
    Rd04Place(name: 'Mũi Nai', address: 'Hà Tiên'),
    Rd04Place(name: 'Chợ Hà Tiên', address: 'Hà Tiên'),
    Rd04Place(name: 'Chợ Bến Thành', address: 'Hồ Chí Minh'),
    Rd04Place(name: 'Dinh Độc Lập', address: 'Hồ Chí Minh'),
    Rd04Place(name: 'Bưu điện Thành phố', address: 'Hồ Chí Minh'),
  ];

  static const _stays = <Rd04Stay>[
    Rd04Stay(name: 'Nhà vườn An Nhiên', price: 450000, address: '48 Trần Nhân Tông, Cẩm Thanh, Hội An'),
    Rd04Stay(name: 'Khách sạn Phố Hoài', price: 620000, address: '75 Hùng Vương, Cẩm Phô, Hội An'),
    Rd04Stay(name: 'Homestay Lá Dừa', price: 380000, address: '12 Tống Văn Sương, Cẩm Thanh, Hội An'),
    Rd04Stay(name: 'Khách sạn Sóng Xanh', price: 520000, address: '151 Thuỳ Vân, Thắng Tam, Vũng Tàu'),
    Rd04Stay(name: 'Homestay Gió Biển', price: 350000, address: '33 Phan Chu Trinh, Phường 2, Vũng Tàu'),
    Rd04Stay(name: 'Căn hộ Bãi Sau', price: 680000, address: '89 Thuỳ Vân, Thắng Tam, Vũng Tàu'),
    Rd04Stay(name: 'Khách sạn trung tâm', price: 480000),
    Rd04Stay(name: 'Nhà nghỉ gần chợ', price: 320000),
    Rd04Stay(name: 'Homestay Yên', price: 390000),
  ];

  static const _tours = <Rd04Tour>[
    Rd04Tour(name: 'Bán đảo Sơn Trà nửa ngày', photo: 'sontra', price: 455000, rating: 4.7, reviews: '543'),
    Rd04Tour(name: 'Phố cổ lúc lên đèn', photo: 'hoianst', price: 135000, rating: 4.7, reviews: '1.000'),
    Rd04Tour(name: 'Đà Nẵng trong một ngày', photo: 'danang', price: 425000, rating: 4.6, reviews: '812'),
    Rd04Tour(name: 'Hải đăng lúc mặt trời mọc', photo: 'haidang', price: 180000, rating: 4.6, reviews: '312'),
    Rd04Tour(name: 'Chèo thuyền quanh Hòn Bà', photo: 'honba', price: 350000, rating: 4.5, reviews: '204'),
  ];

  static const tabLabels = [
    'Người dùng',
    'Bài viết',
    'Lịch trình',
    'Địa điểm',
    'Lưu trú',
    'Tour',
    'Sự kiện',
  ];

  static int countBadge(int count) => count > 99 ? 99 : count;

  static String badge(int count) => count > 99 ? '99+' : '$count';

  static String starText(double? rating, String reviews) {
    if (rating == null) return L10n.rd04RatingUnknown;
    return reviews.isEmpty ? '$rating' : '$rating ($reviews)';
  }

  static List<String> get people => Rd08Data.profiles.keys.toList();

  static String handleOf(String name) =>
      Rd08Data.profiles[name]?.username ?? Rd13Data.bare(name).replaceAll(' ', '');

  static String bioOf(String name) => Rd08Data.profiles[name]?.bio ?? '';

  static int followersOf(String name) => Rd08Data.profiles[name]?.followers ?? 0;

  static List<Rd09Post> get posts => Rd09Data.posts
      .where((p) => p.place.isNotEmpty && p.privacy != 'me' &&
          !Rd09Data.hidden.contains(p.id) && !Rd08Data.isMuted(p.author.name))
      .toList();

  static List<Rd04Trip> get trips =>
      [for (final entry in Rd10Data.list.entries) if (Rd10Data.visible(entry.value)) Rd04Trip(trip: entry.value)];

  static List<Rd04Place> get places {
    final seen = <String>{};
    return [
      for (final p in _hot) if (seen.add(p.name)) p,
      for (final p in _sites) if (seen.add(p.name)) p,
    ];
  }

  static List<Rd04Stay> get stays => _stays;

  static List<Rd04Tour> get tours => _tours;

  static List<Rd04Event> get allEvents => events;

  static bool _has(String query, String? value) =>
      value != null && value.isNotEmpty && Rd13Data.bare(value.toLowerCase()).contains(query);

  static List<List<Object>> resultsFor(String raw) {
    final q = Rd13Data.bare(raw.trim().toLowerCase());
    if (q.isEmpty) return List.generate(7, (_) => <Object>[]);
    return [
      people.where((n) => _has(q, n) || _has(q, handleOf(n)) || _has(q, bioOf(n))).toList(),
      posts.where((p) => _has(q, p.place) || _has(q, p.address) || _has(q, p.text) || _has(q, p.author.name)).toList(),
      trips.where((t) =>
          _has(q, t.title) ||
          _has(q, t.trip.city) ||
          _has(q, t.author) ||
          t.trip.day.any((d) => _has(q, d))).toList(),
      places.where((p) => _has(q, p.name) || _has(q, p.address)).toList(),
      stays.where((b) => _has(q, b.name) || _has(q, b.address)).toList(),
      tours.where((t) => _has(q, t.name)).toList(),
      events.where((e) => _has(q, e.name) || _has(q, e.place) || _has(q, e.city)).toList(),
    ];
  }
}

abstract final class Rd60Data {
  static const String city = 'Đà Nẵng';

  static String _keyOf(Rd09Post post) => 'post:${post.id}';

  static String _keyOfTrip(Rd10SharedTrip trip) => 'trip:${trip.id}';

  static List<({String key, Rd09Post? post, Rd10SharedTrip? trip})> _all() {
    final out = <({String key, Rd09Post? post, Rd10SharedTrip? trip})>[];
    final seen = <String>{};
    for (final p in Rd09Data.posts) {
      if (p.privacy == 'me') continue;
      if (seen.add(_keyOf(p))) out.add((key: _keyOf(p), post: p, trip: null));
    }
    for (final entry in Rd10Data.list.entries) {
      final trip = entry.value;
      if (!Rd10Data.visible(trip)) continue;
      if (seen.add(_keyOfTrip(trip))) out.add((key: _keyOfTrip(trip), post: null, trip: trip));
    }
    return out;
  }

  static List<({String key, Rd09Post? post, Rd10SharedTrip? trip})> feedFor(int tab) {
    final all = _all().where((e) {
      final author = e.post?.author.name ?? e.trip?.author ?? '';
      return !Rd09Data.hidden.contains(e.key) &&
          !Rd09Data.hidden.contains(e.post?.id ?? '') &&
          !Rd09Data.hidden.contains(e.trip?.id ?? '') &&
          !Rd09Data.mutedAuthors.contains(author) &&
          !Rd10Data.mutedAuthors.contains(author);
    }).toList();
    if (tab == 0) {
      return all.where((e) => (e.post?.km ?? 0) <= 15 || e.trip != null).toList()
        ..sort((a, b) {
          final ak = a.post?.km ?? (a.trip?.city == city ? 0 : 999);
          final bk = b.post?.km ?? (b.trip?.city == city ? 0 : 999);
          return ak.compareTo(bk);
        });
    }
    if (tab == 2) {
      return all.where((e) {
        final author = e.post?.author.name ?? e.trip?.author ?? '';
        return Rd09Data.following.contains(author) || Rd10Data.following.contains(author);
      }).toList()
        ..sort((a, b) => _timeOf(a).compareTo(_timeOf(b)));
    }
    return all..sort((a, b) => _timeOf(a).compareTo(_timeOf(b)));
  }

  static double _timeOf(({String key, Rd09Post? post, Rd10SharedTrip? trip}) e) {
    final p = e.post;
    if (p != null) return p.order > 0 ? p.order : -100 - p.order.abs();
    final t = e.trip!;
    return t.id == 't1' ? 1.5 : 10;
  }

  static String keyOfPost(Rd09Post post) => _keyOf(post);

  static String keyOfTrip(Rd10SharedTrip trip) => _keyOfTrip(trip);

  static void hide(String key, {required bool undo}) {
    if (undo) {
      Rd09Data.hidden.remove(key);
      Rd10Data.hidden.remove(key);
    } else {
      Rd09Data.hidden.add(key);
      Rd10Data.hidden.add(key);
    }
  }

  static void muteAuthor(String name, {required bool undo}) {
    if (undo) {
      Rd09Data.mutedAuthors.remove(name);
      Rd10Data.mutedAuthors.remove(name);
    } else {
      Rd09Data.mutedAuthors.add(name);
      Rd10Data.mutedAuthors.add(name);
    }
  }

  static String authorOf(({String key, Rd09Post? post, Rd10SharedTrip? trip}) e) =>
      e.post?.author.name ?? e.trip?.author ?? '';

  static String whenOf(({String key, Rd09Post? post, Rd10SharedTrip? trip}) e) =>
      e.post?.when ?? e.trip?.when ?? '';

  static String titleOf(({String key, Rd09Post? post, Rd10SharedTrip? trip}) e) =>
      e.post?.place ?? e.trip?.title ?? '';

  static String photoOf(({String key, Rd09Post? post, Rd10SharedTrip? trip}) e) =>
      e.post?.photo ?? e.trip?.pics.firstOrNull ?? '';

  static int likesOf(({String key, Rd09Post? post, Rd10SharedTrip? trip}) e) =>
      e.post?.likes ?? e.trip?.likes ?? 0;

  static String tripMeta(Rd10SharedTrip trip) {
    final stops = trip.day.fold<int>(
      0,
      (sum, line) => sum + line.split(',').where((x) => x.trim().isNotEmpty).length,
    );
    return '${trip.day.length} ${L10n.rd60Days} · $stops ${L10n.rd60Stops} · ${trip.people} ${L10n.rd60People}';
  }

  static String moneyOf(int value) => money(value);
}
