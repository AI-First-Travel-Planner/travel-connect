import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';
import '../../profile/presentation/widgets/visited_map.dart';
import '../data/rd09_data.dart';
import '../data/rd10_data.dart';

class Rd08Profile {
  const Rd08Profile({
    required this.name,
    required this.username,
    this.followers = 0,
    this.bio = '',
    this.followsMe = false,
  });

  final String name;
  final String username;
  final int followers;
  final String bio;
  final bool followsMe;
}

class Rd08PostEntry {
  const Rd08PostEntry({
    required this.post,
    required this.sortKey,
    required this.city,
  });

  final Rd09Post post;
  final int sortKey;
  final String? city;
}

class Rd08TripEntry {
  const Rd08TripEntry({
    required this.trip,
    required this.sortKey,
    required this.cities,
  });

  final Rd10SharedTrip trip;
  final int sortKey;
  final List<String> cities;
}

class Rd08Together {
  const Rd08Together({
    required this.key,
    required this.city,
    required this.photo,
    required this.past,
    required this.count,
  });

  final String key;
  final String city;
  final String photo;
  final bool past;
  final int count;
}

abstract final class Rd08Data {
  static const profiles = <String, Rd08Profile>{
    'Minh Anh': Rd08Profile(
      name: 'Minh Anh',
      username: 'minhanh',
      followers: 128,
      bio: 'Ăn là chính, đi là phụ. Đà Nẵng và quanh đó.',
      followsMe: true,
    ),
    'Quốc Huy': Rd08Profile(
      name: 'Quốc Huy',
      username: 'quochuy',
      followers: 64,
      bio: 'Đi biển quanh năm, thích chỗ vắng.',
      followsMe: true,
    ),
    'Thu Hà': Rd08Profile(
      name: 'Thu Hà',
      username: 'thuha',
      followers: 212,
      bio: 'Hay đi cùng cả nhà, có hai bạn nhỏ.',
    ),
    'Nam Phong': Rd08Profile(name: 'Nam Phong', username: 'namphong', followers: 37),
    'Lan Chi': Rd08Profile(name: 'Lan Chi', username: 'lanchi', followers: 5),
  };

  static const placeCities = <String, String>{
    'Phố cổ': 'Hội An',
    'Chùa Cầu': 'Hội An',
    'Chợ Hội An': 'Hội An',
    'Làng gốm Thanh Hà': 'Hội An',
    'Làng rau Trà Quế': 'Hội An',
    'Biển An Bàng': 'Hội An',
    'Cao lầu Cô Sáu': 'Hội An',
    'Cơm gà Bà Lành': 'Hội An',
    'Mì Quảng Chú Năm': 'Hội An',
    'Cà phê Góc Phố': 'Hội An',
    'Café Phố Hội': 'Hội An',
    'Chè bắp Cẩm Nam': 'Hội An',
    'Phố đèn lồng': 'Hội An',
    'Lớp nấu ăn Trà Quế': 'Hội An',
    'Ngũ Hành Sơn': 'Đà Nẵng',
    'Biển Mỹ Khê': 'Đà Nẵng',
    'Bảo tàng Chăm': 'Đà Nẵng',
    'Cầu Rồng': 'Đà Nẵng',
    'Bán đảo Sơn Trà': 'Đà Nẵng',
    'Chùa Linh Ứng': 'Đà Nẵng',
    'Chợ Hàn': 'Đà Nẵng',
    'Mì Quảng Cô Bảy': 'Đà Nẵng',
    'Mì Quảng Bà Mua': 'Đà Nẵng',
    'Bún chả cá Ông Tư': 'Đà Nẵng',
    'Bánh xèo Dì Lan': 'Đà Nẵng',
    'Bánh mì Cô Tư': 'Đà Nẵng',
    'Hải sản Cô Năm': 'Đà Nẵng',
    'Cà phê Sân Thượng': 'Đà Nẵng',
    'Sơn Trà Marina': 'Đà Nẵng',
    'Khu nghỉ Hàng Dừa': 'Đà Nẵng',
    'Ngọ Môn': 'Huế',
    'Đại Nội': 'Huế',
    'Chùa Thiên Mụ': 'Huế',
    'Lăng Khải Định': 'Huế',
    'Bãi Sau': 'Vũng Tàu',
    'Bãi Trước': 'Vũng Tàu',
    'Hải đăng': 'Vũng Tàu',
    'Tượng Chúa Kitô': 'Vũng Tàu',
    'Mũi Nghinh Phong': 'Vũng Tàu',
    'Hòn Bà': 'Vũng Tàu',
    'Bạch Dinh': 'Vũng Tàu',
    'Chợ Xóm Lưới': 'Vũng Tàu',
    'Bánh khọt Dì Tư': 'Vũng Tàu',
    'Bánh khọt Gốc Vú Sữa': 'Vũng Tàu',
    'Lẩu cá đuối Hai Lúa': 'Vũng Tàu',
    'Bún riêu Cô Út': 'Vũng Tàu',
    'Bãi biển Trần Phú': 'Nha Trang',
    'Bún cá Cô Ba': 'Nha Trang',
    'Tháp Bà Ponagar': 'Nha Trang',
    'Hải sản Chú Sáu': 'Nha Trang',
    'Hòn Mun': 'Nha Trang',
    'Hòn Tằm': 'Nha Trang',
    'Chợ đêm Nha Trang': 'Nha Trang',
    'Viện Hải dương học': 'Nha Trang',
    'Nem nướng Dì Hoa': 'Nha Trang',
    'Tắm bùn khoáng': 'Nha Trang',
    'Quảng trường 2 Tháng 4': 'Nha Trang',
    'Hòn Chồng': 'Nha Trang',
    'Hồ Hoàn Kiếm': 'Hà Nội',
    'Phố cổ Hà Nội': 'Hà Nội',
    'Văn Miếu': 'Hà Nội',
    'Hồ Tây': 'Hà Nội',
    'Chùa Trấn Quốc': 'Hà Nội',
    'Bảo tàng Dân tộc học': 'Hà Nội',
    'Chợ Đồng Xuân': 'Hà Nội',
  };

  static const cities = <String, ({double lat, double lng})>{
    'Hội An': (lat: 15.8794, lng: 108.328),
    'Đà Nẵng': (lat: 16.0612, lng: 108.2275),
    'Huế': (lat: 16.4637, lng: 107.5909),
    'Vũng Tàu': (lat: 10.346, lng: 107.0843),
    'Nha Trang': (lat: 12.2388, lng: 109.1967),
    'Hà Nội': (lat: 21.0285, lng: 105.8542),
    'Đà Lạt': (lat: 11.9404, lng: 108.4583),
    'Hồ Chí Minh': (lat: 10.7769, lng: 106.7009),
  };

  static final togetherTrips = <String, ({
    String city,
    String photo,
    List<String> members,
    DateTime start,
    int days,
    bool past,
  })>{
    'dn': (
      city: 'Đà Nẵng',
      photo: 'danang',
      members: ['Bạn', 'Minh Anh'],
      start: DateTime(2026, 12, 12),
      days: 3,
      past: false,
    ),
    'vt': (
      city: 'Vũng Tàu',
      photo: 'baisau',
      members: ['Bạn', 'Thu Hà', 'Quốc Huy', 'Lan Chi'],
      start: DateTime(2026, 11, 7),
      days: 2,
      past: true,
    ),
  };

  static final Set<String> blocked = {};
  static final Set<String> reported = {};

  static Rd08Profile? profileOf(String name) => profiles[name];

  static Rd09Author? authorOf(String name) {
    for (final a in Rd09Data.authors.values) {
      if (a.name == name) return a;
    }
    return null;
  }

  static int dayKey(String when) {
    final slash = RegExp(r'(\d+)\/(\d+)\/(\d+)').firstMatch(when);
    if (slash != null) {
      return DateTime(
        int.parse(slash.group(3)!),
        int.parse(slash.group(2)!),
        int.parse(slash.group(1)!),
      ).millisecondsSinceEpoch;
    }
    final month = RegExp(r'(\d+) thg (\d+)').firstMatch(when);
    if (month != null) {
      return DateTime(2026, int.parse(month.group(2)!), int.parse(month.group(1)!))
          .millisecondsSinceEpoch;
    }
    return 0;
  }

  static List<Rd08PostEntry> postsOf(String name) {
    final list = <Rd08PostEntry>[];
    for (final post in Rd09Data.posts) {
      if (post.author.name != name) continue;
      if (Rd09Data.hidden.contains(post.id) ||
          Rd08Data.blocked.contains(name)) {
        continue;
      }
      list.add(Rd08PostEntry(
        post: post,
        sortKey: dayKey(post.when),
        city: placeCities[post.place],
      ));
    }
    list.sort((a, b) => b.sortKey.compareTo(a.sortKey));
    return list;
  }

  static List<Rd08TripEntry> tripsOf(String name) {
    final list = <Rd08TripEntry>[];
    for (final trip in Rd10Data.list.values) {
      if (trip.author != name) continue;
      if (Rd10Data.hidden.contains(trip.id) ||
          Rd08Data.blocked.contains(name)) {
        continue;
      }
      final found = [
        for (final part in trip.title.split(', '))
          if (cities.containsKey(part)) part,
      ];
      if (found.isEmpty && cities.containsKey(trip.city)) found.add(trip.city);
      list.add(Rd08TripEntry(
        trip: trip,
        sortKey: dayKey(trip.when),
        cities: found,
      ));
    }
    list.sort((a, b) => b.sortKey.compareTo(a.sortKey));
    return list;
  }

  static int likesOf(String name) {
    var total = 0;
    for (final e in postsOf(name)) {
      total += e.post.likes + (Rd09Data.postLiked.contains(e.post.id) ? 1 : 0);
    }
    for (final e in tripsOf(name)) {
      total += e.trip.likes + (Rd10Data.liked.contains(e.trip.id) ? 1 : 0);
    }
    return total;
  }

  static List<VisitedCity> visitedCitiesOf(String name) {
    final map = <String, VisitedCity>{};
    void add(String? city, String? photo) {
      if (city == null || !cities.containsKey(city)) return;
      map.putIfAbsent(city, () => VisitedCity(
            name: city,
            lat: cities[city]!.lat,
            lng: cities[city]!.lng,
            photo: photo,
          ));
    }

    for (final e in postsOf(name)) {
      add(e.city, e.post.photo);
    }
    for (final e in tripsOf(name)) {
      final photo = e.trip.pics.isEmpty ? null : e.trip.pics.first;
      if (e.cities.isEmpty) {
        add(e.trip.city, photo);
      } else {
        for (final city in e.cities) {
          add(city, photo);
        }
      }
    }
    return map.values.toList();
  }

  static List<Rd08Together> togetherWith(String name) {
    final list = <Rd08Together>[];
    for (final entry in togetherTrips.entries) {
      if (!entry.value.members.contains(name) || Rd08Data.blocked.contains(name)) continue;
      final sameCount = togetherTrips.values
          .where((t) => t.members.contains(name))
          .length;
      list.add(Rd08Together(
        key: entry.key,
        city: entry.value.city,
        photo: entry.value.photo,
        past: entry.value.past,
        count: sameCount,
      ));
    }
    list.sort((a, b) {
      final x = togetherTrips[a.key]!.start;
      final y = togetherTrips[b.key]!.start;
      return y.compareTo(x);
    });
    return list;
  }

  static String togetherLabel(Rd08Together item) =>
      item.count > 1
          ? '${item.count} ${L10n.rd08TripsUnit}, ${L10n.rd08Latest} ${item.city}'
          : '${L10n.rd08TripWord} ${item.city}';

  static String togetherTitle(Rd08Together item) =>
      item.past ? L10n.rd08WentWithYou : L10n.rd08GoingWithYou;

  static Trip? togetherTrip(String key, String name) {
    final data = togetherTrips[key];
    if (data == null) return null;
    final start = data.start;
    final spots = <PlanDay>[
      for (var d = 0; d < data.days; d++)
        PlanDay(
          date: start.add(Duration(days: d)),
          stops: <Stop>[],
        ),
    ];
    return Trip(
      id: key == 'dn' ? -801 : -802,
      destinations: [Destination(name: data.city, province: '')],
      start: start,
      end: start.add(Duration(days: data.days - 1)),
      people: data.members.length,
      days: spots,
      stayIndex: 0,
      planName: data.city,
      see: TripPrivacy.all,
    );
  }

  static String inviteDate(Trip trip) {
    final range = dateRange(trip.start, trip.end);
    return range.isEmpty ? L10n.rd09PlanAi : range;
  }

  static bool isFollowing(String name) =>
      Rd09Data.following.contains(name) ||
      Rd10Data.following.contains(name);

  static bool isMuted(String name) =>
      Rd09Data.mutedAuthors.contains(name) ||
      Rd10Data.mutedAuthors.contains(name);

  static void setFollowing(String name, bool following) {
    if (following) {
      Rd09Data.following.add(name);
      Rd10Data.following.add(name);
    } else {
      Rd09Data.following.remove(name);
      Rd10Data.following.remove(name);
    }
  }

  static void setMuted(String name, {required bool muted}) {
    Rd09Data.mutedAuthors.removeWhere((n) => n == name);
    Rd10Data.mutedAuthors.removeWhere((n) => n == name);
    if (muted) {
      Rd09Data.mutedAuthors.add(name);
      Rd10Data.mutedAuthors.add(name);
    }
  }
}
