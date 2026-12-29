import 'dart:math';

import '../../../app/app_state.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/me_content.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';
import 'rd04_data.dart';
import 'rd06_data.dart';

class Rd25Extra {
  const Rd25Extra({
    required this.photos,
    required this.texts,
    required this.attendees,
    required this.count,
    this.repeat = '',
    this.lunar,
    this.allDay = false,
    this.weekdays = const [],
    this.moons = const [],
    this.from,
    this.to,
  });

  final List<String> photos;
  final List<String> texts;
  final List<String> attendees;
  final int count;
  final String repeat;
  final String? lunar;
  final bool allDay;
  final List<int> weekdays;
  final List<DateTime> moons;
  final DateTime? from;
  final DateTime? to;
}

class Rd25Put {
  const Rd25Put({required this.duration, required this.start, required this.openHours, required this.note});

  final int? duration;
  final int? start;
  final (int, int)? openHours;
  final String note;
}

abstract final class Rd25Data {
  static final DateTime now = DateTime(2026, 12, 13, 9, 30);
  static final Set<int> joined = {};
  static final Set<int> saved = {};

  static final extras = <Rd25Extra>[
    Rd25Extra(
      photos: ['danang'],
      texts: [
        'Mỗi lượt kéo dài khoảng 15 phút. Phần phun lửa diễn ra trước, sau đó là phun nước. Hai bờ sông và các quán có sân thượng đều nhìn rõ.',
        'Cầu thường cấm xe trong lúc biểu diễn. Nếu đứng gần đầu rồng, bạn có thể bị ướt.',
      ],
      attendees: ['Thu Hà', 'Quốc Huy'],
      count: 128,
      repeat: 'Thứ bảy và chủ nhật hằng tuần',
      weekdays: [6, 7],
    ),
    Rd25Extra(
      photos: ['hoianst', 'hoian'],
      texts: [
        'Khu phố cổ chỉ dành cho người đi bộ. Hoa đăng bán dọc bờ sông, giá tuỳ nơi.',
        'Phố đông nhất từ 19:00 đến 20:30. Muốn chụp ảnh vắng người, bạn nên tới trước khi trời tối.',
      ],
      attendees: ['Minh Anh'],
      count: 76,
      repeat: 'Hằng tháng',
      lunar: 'Tối 14 âm lịch',
      moons: [DateTime(2026, 12, 22), DateTime(2027, 1, 21)],
    ),
    Rd25Extra(
      photos: ['haidang', 'nhinhaidang'],
      texts: ['Đi bộ từ chân núi mất khoảng 30 phút. Trên đỉnh nhìn được cả Bãi Trước và Bãi Sau.'],
      attendees: ['Lan Chi'],
      count: 19,
      repeat: 'Thứ bảy và chủ nhật hằng tuần',
      weekdays: [6, 7],
    ),
    Rd25Extra(
      photos: ['banhkhot', 'baisau'],
      texts: ['Ban tổ chức chưa công bố ngày, giờ và danh sách quầy.'],
      attendees: [],
      count: 0,
    ),
    Rd25Extra(
      photos: ['hue'],
      texts: ['Ban tổ chức chưa công bố ngày, giờ và chương trình.'],
      attendees: ['Nam Phong'],
      count: 8,
    ),
    Rd25Extra(
      photos: ['hoian', 'hoianst'],
      texts: [
        'Đèn đặt ngoài trời, xem tự do cả ngày. Lối đi bộ bắt đầu ở Chùa Cầu, dọc bờ sông tới chợ.',
        'Cuối tuần khá đông. Nếu đi cùng trẻ nhỏ, bạn nên tới lúc chiều muộn.',
      ],
      attendees: ['Thu Hà', 'Nam Phong'],
      count: 213,
      repeat: '',
      lunar: 'Đến hết rằm tháng Giêng',
      allDay: true,
      from: DateTime(2026, 12, 7),
      to: DateTime(2027, 2, 20),
    ),
  ];

  static Rd25Extra extraOf(Rd04Event event) => extras[event.index];

  static DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  static bool onDate(Rd04Event event, DateTime day) {
    final x = extraOf(event);
    if (x.weekdays.contains(day.weekday)) return true;
    if (x.moons.any((m) => _sameDay(m, day))) return true;
    final from = x.from;
    final to = x.to;
    if (from != null && to != null) {
      final d = dateOnly(day);
      return !d.isBefore(dateOnly(from)) && !d.isAfter(dateOnly(to));
    }
    return false;
  }

  static bool leftAt(Rd04Event event, int n) {
    if (n < 0) return false;
    if (!onDate(event, addDays(now, n))) return false;
    if (n > 0) return true;
    final t = extraOf(event).timeOf(event);
    return t == null || t.$2 > 570;
  }

  static int? nextInDays(Rd04Event event) {
    for (var n = 0; n < 90; n++) {
      if (leftAt(event, n)) return n;
    }
    return null;
  }

  static String fullDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  static String dayLabel(int n) {
    if (n == 0) return L10n.rd25Today;
    if (n == 1) return L10n.rd25Tomorrow;
    return weekdayLong(addDays(now, n));
  }

  static String whenOf(Rd04Event event) {
    final x = extraOf(event);
    if (x.from != null && x.to != null) return '${fullDate(x.from!)} – ${fullDate(x.to!)}';
    final n = nextInDays(event);
    if (n == null) return L10n.rd25NoDate;
    return '${dayLabel(n)}, ${fullDate(addDays(now, n))}';
  }

  static String rowWhenOf(Rd04Event event) {
    final w = whenOf(event);
    final stripped = w.replaceAllMapped(
      RegExp(r', (\d{2}/\d{2})/\d{4}$'),
      (m) => ' ${m[1]}',
    );
    final t = event.time;
    return t == null ? stripped : '$stripped, ${clock(t.$1)}';
  }

  static String hourOf(Rd04Event event) {
    final x = extraOf(event);
    if (x.allDay) return L10n.rd25AllDay;
    final t = event.time;
    return t == null ? L10n.rd25HourUnknown : '${clock(t.$1)} – ${clock(t.$2)}';
  }

  static String feeOf(Rd04Event event) {
    final fee = event.fee;
    if (fee == 0) return L10n.rd25Free;
    if (fee != null) return money(fee);
    return L10n.rd25TicketUnknownShort;
  }

  static ({String label, String status}) tagOf(Rd04Event event) {
    final n = nextInDays(event);
    if (n == null) return (label: L10n.rd25UnknownDate, status: 'no');
    final x = extraOf(event);
    if (x.from != null && !x.from!.isAfter(now)) {
      return (label: L10n.rd25Ongoing, status: 'on');
    }
    if (n == 0) {
      final start = event.time?.$1 ?? 0;
      return (label: start >= 1080 ? L10n.rd25Tonight : L10n.rd25Today, status: 'to');
    }
    return (label: L10n.rd25DaysLeft(n), status: 'to');
  }

  static String statusOf(Rd04Event event) => tagOf(event).status;

  static List<int> keep25(List<int> ids, int filter) {
    final wd = now.weekday % 7;
    final sat = 6 - wd;
    final end = DateTime(now.year, now.month + 1, 0).day - now.day;
    bool ok(Rd04Event e) => switch (filter) {
          0 => true,
          1 => leftAt(e, 0),
          2 => [if (wd != 0) 0, sat, sat + 1].any((n) => leftAt(e, n)),
          _ => (nextInDays(e) ?? 99) <= end,
        };
    final kept = ids.where((i) => ok(Rd04Data.events[i])).toList();
    kept.sort((a, b) {
      final an = nextInDays(Rd04Data.events[a]) ?? 99;
      final bn = nextInDays(Rd04Data.events[b]) ?? 99;
      return an.compareTo(bn);
    });
    return kept;
  }

  static List<String> palsOf(Rd04Event event, Set<String> blocked) =>
      extraOf(event).attendees.where((n) => !blocked.contains(n)).toList();

  static int attendeeCount(Rd04Event event) =>
      extraOf(event).count + (joined.contains(event.index) ? 1 : 0);

  static List<Trip> tripsOf(AppState app) {
    final today = dateOnly(now);
    final list = app.trips
        .where((t) => t.hasPlan && !dateOnly(t.end).isBefore(today))
        .toList();
    return list.reversed.toList();
  }

  static int fitInTrip(Rd04Event event, Trip trip) {
    if (trip.days.isEmpty) return -1;
    final d0 = dateOnly(now).difference(dateOnly(trip.start)).inDays;
    if (nextInDays(event) == null) return d0.clamp(0, trip.days.length - 1);
    for (var x = 0; x < trip.days.length; x++) {
      if (leftAt(event, x - d0)) return x;
    }
    return -1;
  }

  static int inTripDay(Trip trip, Rd04Event event) {
    for (var i = 0; i < trip.days.length; i++) {
      if (trip.days[i].stops.any((s) => s.name == event.name)) return i;
    }
    return -1;
  }

  static bool inTripIdeas(Trip trip, Rd04Event event) =>
      trip.ideas.contains(event.name) || trip.spare.contains(event.name);

  static Rd25Put putOf(Rd04Event event) {
    final x = extraOf(event);
    final t = event.time;
    final len = t == null ? null : max(30, t.$2 - t.$1);
    final (int, int)? open = t != null && len != null
        ? (t.$1, t.$1 + len)
        : x.allDay
            ? (0, 1440)
            : null;
    return Rd25Put(duration: len, start: t?.$1, openHours: open, note: event.tip);
  }

  static bool isSaved(Rd04Event event) => saved.contains(event.index);

  static bool isJoined(Rd04Event event) => joined.contains(event.index);

  static SavedItem _savedItem(Rd04Event event) => SavedItem(
        id: 'ev${event.index}',
        kind: SavedKind.event,
        title: event.name,
        sub: '${event.place}, ${event.city}',
        photo: event.photo,
        note: joined.contains(event.index) ? L10n.rd25Joining : null,
      );

  static void _syncSaved(AppState app, Rd04Event event) {
    app.saved.removeWhere((s) => s.id == 'ev${event.index}');
    if (saved.contains(event.index) || joined.contains(event.index)) {
      app.saved.add(_savedItem(event));
    }
    app.refresh();
  }

  static bool toggleSaved(AppState app, Rd04Event event) {
    final value = !saved.contains(event.index);
    if (value) {
      saved.add(event.index);
    } else {
      saved.remove(event.index);
    }
    _syncSaved(app, event);
    return value;
  }

  static bool toggleJoined(AppState app, Rd04Event event) {
    final value = !joined.contains(event.index);
    if (value) {
      joined.add(event.index);
    } else {
      joined.remove(event.index);
    }
    _syncSaved(app, event);
    return value;
  }

  static void removeSavedEntry(AppState app, SavedItem item) {
    final index = int.tryParse(item.id.replaceFirst('ev', ''));
    if (index != null) {
      saved.remove(index);
      joined.remove(index);
    }
    app.saved.removeWhere((s) => s.id == item.id);
    app.refresh();
  }

  static void restoreSavedEntry(AppState app, SavedItem item) {
    final index = int.tryParse(item.id.replaceFirst('ev', ''));
    if (index != null) {
      saved.add(index);
      if (item.note == L10n.rd25Joining) joined.add(index);
    }
    if (!app.saved.contains(item)) app.saved.add(item);
    app.refresh();
  }

  static String addressOf(Rd04Event event) {
    final geo = Rd06Data.geo[Rd06Data.cleanName(event.place)];
    if (geo != null) return Rd06Data.addressOf(event.place, city: event.city);
    return '${event.city}, Việt Nam';
  }
}

extension Rd25ExtraX on Rd25Extra {
  (int, int)? timeOf(Rd04Event event) => event.time;
}
