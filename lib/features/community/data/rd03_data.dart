import '../../../app/app_state.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/me_content.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/place_image.dart';
import '../data/rd08_data.dart';
import '../data/rd09_data.dart';
import '../../expenses/data/expense_models.dart';
import '../../trips/data/rd13_data.dart';
import '../../itinerary/data/itinerary_mock_data.dart';

class Rd03Message {
  Rd03Message({
    required this.id,
    this.author,
    this.day,
    this.hour,
    this.text,
    this.system = false,
    List<String>? likes,
    this.photo,
    this.postId,
    this.sharedTripId,
    this.placeName,
    this.placeSubtitle,
    this.ownPlace = false,
    this.pollKey,
    this.revoked = false,
    this.replyToId,
    this.botTag = false,
    this.lines = const [],
    this.reported = false,
    this.goAction,
    this.goLabel,
  }) : likes = List.of(likes ?? const []);

  final String id;
  final String? author;
  final String? day;
  final String? hour;
  String? text;
  bool system;
  final List<String> likes;
  String? photo;
  String? postId;
  String? sharedTripId;
  String? placeName;
  String? placeSubtitle;
  final bool ownPlace;
  String? pollKey;
  bool revoked;
  bool reported;
  String? replyToId;
  final bool botTag;
  List<(String, String)> lines;
  String? goAction;
  String? goLabel;

  bool get isMe => author == null;
  bool get isBot => author == Rd03Data.bot;
  bool get isSystem => system || reported;
  bool get isCard => photo != null ||
      postId != null ||
      sharedTripId != null ||
      placeName != null ||
      pollKey != null;
}

class Rd03Chat {
  Rd03Chat({
    required this.key,
    required this.name,
    this.tripId,
    this.avatarPhoto,
    this.avatarInitials = '',
    this.avatarTone = 'a',
    this.isGroup = false,
    this.memberCount = 2,
    this.username = '',
    this.sortOrder = 0,
    this.unread = 0,
    this.muted = false,
    this.seed = false,
    List<Rd03Message>? messages,
    String? draft,
  })  : messages = List.of(messages ?? const []),
        draft = draft ?? '';

  final String key;
  final String name;
  final int? tripId;
  final String? avatarPhoto;
  final String avatarInitials;
  final String avatarTone;
  final bool isGroup;
  int memberCount;
  final String username;
  int sortOrder;
  bool waitingBot = false;
  String? replyToId;
  int unread;
  bool muted;
  bool seed;
  final List<Rd03Message> messages;
  String draft;

  String get groupPrefix => isGroup ? 'g:' : 'd:';
}

class BotReply {
  const BotReply({
    required this.text,
    this.lines = const [],
    this.goAction,
    this.goLabel,
    this.place,
    this.placeSubtitle,
  });

  final String text;
  final List<(String, String)> lines;
  final String? goAction;
  final String? goLabel;
  final String? place;
  final String? placeSubtitle;
}

abstract final class Rd03Data {
  static const bot = 'ai';
  static const me = L10n.rd03You;
  static const groupDaNang = 'g:dn';
  static const groupVungTau = 'g:vt';
  static const sampleTripId = -31;
  static const directQuocHuy = 'd:Quốc Huy';
  static const directMinhAnh = 'd:Minh Anh';
  static const _welcomePollKey = 'dn-tonay';

  static final Map<String, Rd03Chat> _chats = {};
  static bool _initialized = false;

  static Map<String, Rd03Chat> get chats {
    if (!_initialized) reset();
    return _chats;
  }
  static final Map<String, Rd13Poll> sharedPolls = {};
  static int _sequence = 0;

  static String _nextId() => 'm${++_sequence}';

  static String groupKeyForTrip(int tripId) => 'g:trip$tripId';
  static String directKey(String name) => 'd:$name';

  static final Map<String, String> usernames = const {
    'Minh Anh': 'minhanh',
    'Quốc Huy': 'quochuy',
    'Thu Hà': 'thuha',
    'Nam Phong': 'namphong',
    'Lan Chi': 'lanchi',
  };

  static final Map<String, Rd09Author> people = const {
    'Minh Anh': Rd09Author('MA', 'b', 'Minh Anh'),
    'Quốc Huy': Rd09Author('QH', 'a', 'Quốc Huy'),
    'Thu Hà': Rd09Author('TH', 'c', 'Thu Hà'),
    'Nam Phong': Rd09Author('NP', 'c', 'Nam Phong'),
    'Lan Chi': Rd09Author('LC', 'a', 'Lan Chi'),
  };

  static void reset() {
    _initialized = true;
    _chats.clear();
    sharedPolls.clear();
    _sequence = 0;
    _seed();
  }

  static void _seed() {
    final poll = Rd13Poll(
      question: 'Tối nay ăn ở đâu?',
      options: const ['Bánh xèo Dì Lan', 'Bún chả cá Ông Tư', 'Mì Quảng Cô Bảy'],
      votes: {1: 1},
    );
    sharedPolls[_welcomePollKey] = poll;

    final yesterday = yesterdayLabel();
    final monthDay = monthDayLabel();

    chats[groupDaNang] = Rd03Chat(
      key: groupDaNang,
      name: 'Đà Nẵng',
      avatarPhoto: 'danang',
      isGroup: true,
      memberCount: 2,
      sortOrder: -2,
      unread: 2,
      seed: true,
      messages: [
        Rd03Message(id: _nextId(), system: true, text: L10n.rd03HelloSystem, day: monthDay),
        Rd03Message(
          id: _nextId(),
          author: bot,
          day: monthDay,
          hour: '20:15',
          text: L10n.rd03HelloBot('Đà Nẵng'),
        ),
        Rd03Message(
          id: _nextId(),
          author: 'Minh Anh',
          day: yesterday,
          hour: '21:05',
          text: 'Mình đổi giờ Cầu Rồng một chút cho kịp bữa tối nhé',
        ),
        Rd03Message(
          id: _nextId(),
          day: yesterday,
          hour: '21:08',
          text: 'Được đó, đi sau bữa tối cho đỡ vội',
          likes: const ['Minh Anh'],
        ),
        Rd03Message(
          id: _nextId(),
          author: 'Minh Anh',
          day: L10n.rd03Today,
          hour: '07:50',
          pollKey: _welcomePollKey,
        ),
        Rd03Message(
          id: _nextId(),
          author: 'Minh Anh',
          day: L10n.rd03Today,
          hour: '08:12',
          text: 'Ngày cuối mình ghé Sơn Trà nhé, đường đẹp lắm',
        ),
      ],
    );

    chats[directQuocHuy] = Rd03Chat(
      key: directQuocHuy,
      name: 'Quốc Huy',
      avatarInitials: 'QH',
      avatarTone: 'a',
      username: usernames['Quốc Huy'] ?? '',
      sortOrder: -1,
      unread: 1,
      seed: true,
      messages: [
        Rd03Message(
          id: _nextId(),
          author: 'Quốc Huy',
          day: L10n.rd03Today,
          hour: '08:30',
          text: 'Mình thấy lời mời đi Đà Nẵng rồi, để xem lịch làm rồi trả lời nhé',
        ),
      ],
    );

    chats[directMinhAnh] = Rd03Chat(
      key: directMinhAnh,
      name: 'Minh Anh',
      avatarInitials: 'MA',
      avatarTone: 'b',
      username: usernames['Minh Anh'] ?? '',
      sortOrder: -3,
      seed: true,
      messages: [
        Rd03Message(id: _nextId(), author: 'Minh Anh', day: monthDay, hour: '12:40', postId: 'p2'),
        Rd03Message(
          id: _nextId(),
          author: 'Minh Anh',
          day: monthDay,
          hour: '12:41',
          text: 'Quán này ngon, hôm nào mình dẫn bạn đi',
        ),
        Rd03Message(
          id: _nextId(),
          day: monthDay,
          hour: '13:02',
          text: 'Nhìn ngon quá, đi sớm cho khỏi chờ nhé',
        ),
      ],
    );

    chats[groupVungTau] = Rd03Chat(
      key: groupVungTau,
      name: 'Vũng Tàu',
      avatarPhoto: 'baisau',
      isGroup: true,
      memberCount: 4,
      sortOrder: -4,
      seed: true,
      messages: [
        Rd03Message(id: _nextId(), author: 'Quốc Huy', day: '8 thg 11', hour: '19:20', photo: 'haidang'),
        Rd03Message(
          id: _nextId(),
          author: 'Quốc Huy',
          day: '8 thg 11',
          hour: '19:20',
          text: 'Gửi cả nhà ảnh trên hải đăng',
        ),
        Rd03Message(
          id: _nextId(),
          author: 'Thu Hà',
          day: '8 thg 11',
          hour: '20:01',
          text: 'Chuyến sau rủ thêm Minh Anh nhé',
          likes: const ['Quốc Huy'],
        ),
        Rd03Message(id: _nextId(), day: '8 thg 11', hour: '20:05', text: 'Nhất trí'),
      ],
    );
  }

  static String monthDayLabel() {
    final now = DateTime.now();
    return '${now.day} thg ${now.month}';
  }

  static String yesterdayLabel() {
    final now = DateTime.now().subtract(const Duration(days: 1));
    return '${now.day} thg ${now.month}';
  }

  static String nowHour() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  static bool isBlocked(String name, AppState? app) =>
      Rd08Data.blocked.contains(name) || (app?.blocked.contains(name) ?? false);

  static bool _isSeed(AppState? app) => !(app?.me.following.isNotEmpty ?? false) && (app?.trips.isEmpty ?? true);

  static String cityOf(Trip trip) => trip.destinations.isEmpty
      ? trip.title
      : trip.destinations.first.name;

  static String coverOf(Trip trip) {
    for (final d in trip.destinations) {
      final key = PlaceImage.keyFor(d.name);
      if (key != 'palms') return key;
    }
    return 'danang';
  }

  static List<Rd03Message> helloFor(Trip trip) {
    final city = cityOf(trip);
    return [
      Rd03Message(id: _nextId(), system: true, text: L10n.rd03HelloSystem, day: monthDayLabel()),
      Rd03Message(
        id: _nextId(),
        author: bot,
        day: monthDayLabel(),
        hour: nowHour(),
        text: L10n.rd03HelloBot(city),
        botTag: true,
      ),
    ];
  }

  static void ensureRealTrips(Iterable<Trip> trips, AppState? app) {
    for (final trip in trips) {
      Rd13Data.seed(trip);
      final state = Rd13Data.stateOf(trip.id);
      final linked = state.linkedCount;
      if (linked < 2) continue;
      final key = groupKeyForTrip(trip.id);
      final existing = chats[key];
      if (existing == null) {
        chats[key] = Rd03Chat(
          key: key,
          name: cityOf(trip),
          tripId: trip.id,
          avatarPhoto: coverOf(trip),
          isGroup: true,
          memberCount: linked,
          sortOrder: -9,
          messages: helloFor(trip),
        );
      } else {
        existing.memberCount = linked;
      }
    }
  }

  static Rd03Chat? chatOf(String key) => chats[key];

  static Rd03Chat openDirect(String name, AppState? app) {
    final key = directKey(name);
    final existing = chats[key];
    if (existing != null) return existing;
    final chat = Rd03Chat(
      key: key,
      name: name,
      avatarInitials: initialsOf(name),
      avatarTone: toneOf(name),
      username: usernames[name] ?? '',
      sortOrder: -8,
    );
    chats[key] = chat;
    return chat;
  }

  static Rd03Chat openGroup(Trip trip, AppState? app) {
    ensureRealTrips([trip], app);
    final key = groupKeyForTrip(trip.id);
    return chats.putIfAbsent(
      key,
      () => Rd03Chat(
        key: key,
        name: cityOf(trip),
        tripId: trip.id,
        avatarPhoto: coverOf(trip),
        isGroup: true,
        memberCount: Rd13Data.stateOf(trip.id).linkedCount,
        messages: helloFor(trip),
      ),
    );
  }

  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.length <= 1) return words.isEmpty ? '?' : words.first.substring(0, 1).toUpperCase();
    return (words[words.length - 2].substring(0, 1) + words.last.substring(0, 1)).toUpperCase();
  }

  static String toneOf(String name) {
    const tones = ['a', 'b', 'c'];
    var sum = 0;
    for (final unit in name.runes) {
      sum += unit;
    }
    return tones[sum % tones.length];
  }

  static List<Rd03Chat> visibleChats(AppState? app) {
    ensureRealTrips(app?.trips ?? const [], app);
    final seeds = _isSeed(app);
    return chats.values
        .where((c) =>
            c.messages.isNotEmpty &&
            (seeds || !c.seed) &&
            (c.isGroup || !isBlocked(c.name, app)))
        .toList()
      ..sort((a, b) => b.sortOrder.compareTo(a.sortOrder));
  }

  static List<String> peopleFor(AppState? app) {
    final names = <String>[
      ...(app?.me.following ?? const <String>[]),
      ...Rd09Data.friends,
      ...usernames.keys,
    ];
    return names.toSet().where((n) => n != me && !isBlocked(n, app)).toList();
  }

  static Rd03Message append(Rd03Chat chat, Rd03Message message) {
    chat.messages.add(message);
    chat.sortOrder = ++_sequence;
    chat.seed = false;
    return message;
  }

  static Rd03Message sendText(Rd03Chat chat, String text, {String? replyToId}) {
    final clean = text.trim().substring(0, text.trim().length > 500 ? 500 : text.trim().length);
    chat.draft = '';
    return append(
      chat,
      Rd03Message(
        id: _nextId(),
        day: L10n.rd03Today,
        hour: nowHour(),
        text: clean,
        replyToId: replyToId,
      ),
    );
  }

  static Rd03Message sendPhoto(Rd03Chat chat, String photo) =>
      append(chat, Rd03Message(id: _nextId(), day: L10n.rd03Today, hour: nowHour(), photo: photo));

  static Rd03Message sendPlace(Rd03Chat chat, String name, {String? subtitle, bool own = false}) =>
      append(
        chat,
        Rd03Message(
          id: _nextId(),
          day: L10n.rd03Today,
          hour: nowHour(),
          placeName: name,
          placeSubtitle: subtitle,
          ownPlace: own,
        ),
      );

  static Rd03Message sendPost(Rd03Chat chat, String postId) =>
      append(chat, Rd03Message(id: _nextId(), day: L10n.rd03Today, hour: nowHour(), postId: postId));

  static Rd03Message sendSharedTrip(Rd03Chat chat, String tripId) =>
      append(chat, Rd03Message(id: _nextId(), day: L10n.rd03Today, hour: nowHour(), sharedTripId: tripId));

  static Rd03Message sendPoll(Rd03Chat chat, Rd13Poll poll, String key) {
    sharedPolls[key] = poll;
    return append(chat, Rd03Message(id: _nextId(), day: L10n.rd03Today, hour: nowHour(), pollKey: key));
  }

  static bool isMuted(Rd03Chat chat, AppState? app) =>
      chat.muted || Rd08Data.isMuted(chat.name);

  static void setMuted(Rd03Chat chat, bool muted, AppState? app) {
    chat.muted = muted;
    Rd08Data.setMuted(chat.name, muted: muted);
  }

  static void deleteChat(String key) => chats.remove(key);

  static void restoreChat(Rd03Chat chat) => chats[chat.key] = chat;

  static void revoke(Rd03Message message) {
    message.revoked = true;
    message.likes.clear();
  }

  static void restoreRevoked(Rd03Message message) => message.revoked = false;

  static void report(Rd03Message message) {
    message.reported = true;
    message.system = true;
    message.text = L10n.rd03Reported;
    message.likes.clear();
    message.revoked = false;
    message.photo = null;
    message.placeName = null;
    message.placeSubtitle = null;
    message.pollKey = null;
    message.postId = null;
    message.sharedTripId = null;
    message.replyToId = null;
    message.lines = const [];
    message.goAction = null;
    message.goLabel = null;
  }

  static Rd03Message? findMessage(Rd03Chat chat, String? id) {
    if (id == null) return null;
    for (final m in chat.messages) {
      if (m.id == id) return m;
    }
    return null;
  }

  static Trip? tripFor(Rd03Chat chat, AppState? app) {
    if (chat.tripId != null) {
      return app?.trips.where((t) => t.id == chat.tripId).firstOrNull;
    }
    return chat.key == groupDaNang ? sampleTrip : chat.key == groupVungTau ? sampleTripVungTau : null;
  }

  static Trip get sampleTrip {
    _sampleTrip ??= _buildSampleTrip();
    Rd13Data.seed(_sampleTrip!);
    return _sampleTrip!;
  }

  static Trip? _sampleTrip;

  static Trip get sampleTripVungTau {
    _sampleTripVungTau ??= _buildSampleTripVungTau();
    Rd13Data.seed(_sampleTripVungTau!);
    return _sampleTripVungTau!;
  }

  static Trip? _sampleTripVungTau;

  static Stop _sampleStop(int id, String name, int time, StopKind kind, {int length = 60}) => Stop(
        id: id,
        name: name,
        time: time,
        length: length,
        kind: kind,
        address: ItineraryMockData.addressOf(name, ''),
      );

  static Trip _buildSampleTrip() {
    final start = DateTime(2026, 12, 10);
    final days = <List<(String, int, StopKind)>>[
      [
        ('Khách sạn Sông Xanh', 480, StopKind.bed),
        ('Mì Quảng Cô Bảy', 540, StopKind.eat),
        ('Bảo tàng Chăm', 570, StopKind.spot),
        ('Bún chả cá Ông Tư', 720, StopKind.eat),
        ('Cầu Rồng', 1230, StopKind.spot),
      ],
      [
        ('Bánh xèo Dì Lan', 450, StopKind.eat),
        ('Biển Mỹ Khê', 600, StopKind.spot),
        ('Chợ Hàn', 930, StopKind.spot),
        ('Cà phê sáng', 1020, StopKind.eat),
      ],
      [
        ('Bán đảo Sơn Trà', 420, StopKind.spot),
        ('Chùa Linh Ứng', 540, StopKind.spot),
        ('Hải sản Cô Năm', 720, StopKind.eat),
        ('Ngũ Hành Sơn', 870, StopKind.spot),
      ],
    ];
    var id = 1;
    return Trip(
      id: sampleTripId,
      destinations: const [Destination(name: 'Đà Nẵng', province: 'Đà Nẵng')],
      start: start,
      end: start.add(Duration(days: days.length - 1)),
      people: 2,
      budget: 3000000,
      planName: 'Đà Nẵng',
      days: [
        for (var d = 0; d < days.length; d++)
          PlanDay(
            date: start.add(Duration(days: d)),
            stops: [
              for (final (name, time, kind) in days[d])
                _sampleStop(id++, name, time, kind)
                  ..leg = name == days[d].first.$1 ? null : LegMode.motorbike,
            ],
          ),
      ],
      planStart: start,
      planEnd: start.add(Duration(days: days.length - 1)),
      planDestinations: const [Destination(name: 'Đà Nẵng', province: 'Đà Nẵng')],
    );
  }

  static Trip _buildSampleTripVungTau() {
    final start = DateTime(2026, 11, 8);
    final days = <List<(String, int, StopKind)>>[
      [
        ('Bánh khọt nóng', 450, StopKind.eat),
        ('Bãi Sau', 600, StopKind.spot),
        ('Hải đăng Vũng Tàu', 1080, StopKind.spot),
        ('Lẩu cá đuối', 1140, StopKind.eat),
      ],
    ];
    var id = 101;
    return Trip(
      id: -32,
      destinations: const [Destination(name: 'Vũng Tàu', province: 'TP. Hồ Chí Minh')],
      start: start,
      end: start,
      people: 4,
      days: [
        for (var d = 0; d < days.length; d++)
          PlanDay(
            date: start.add(Duration(days: d)),
            stops: [
              for (final (name, time, kind) in days[d])
                _sampleStop(id++, name, time, kind)
                  ..leg = name == days[d].first.$1 ? null : LegMode.motorbike,
            ],
          ),
      ],
      planStart: start,
      planEnd: start,
      planDestinations: const [Destination(name: 'Vũng Tàu', province: 'TP. Hồ Chí Minh')],
    );
  }

  static List<String> mentionNames(Rd03Chat chat, AppState? app) {
    if (!chat.isGroup) return const [];
    final trip = tripFor(chat, app);
    final state = trip == null ? null : Rd13Data.stateOf(trip.id);
    if (state == null) return [bot];
    return [bot, ...state.members.where((n) => n != me)];
  }

  static List<(String, String, String)> spotsFor(Rd03Chat chat, AppState? app) {
    final trip = tripFor(chat, app);
    if (trip != null && trip.hasPlan) {
      final rows = <(String, String, String)>[];
      for (var d = 0; d < trip.days.length; d++) {
        for (final stop in trip.days[d].stops) {
          rows.add((
            stop.name,
            '${L10n.rd03Day(d + 1)}, ${clock(stop.time)}',
            Rd03PlaceCatalog.photoFor(stop.name),
          ));
        }
      }
      return rows;
    }
    return Rd03PlaceCatalog.saved(app);
  }

  static const photoRoll = [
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

  static const askPrompts = [
    L10n.rd03AskToday,
    L10n.rd03AskNextMeal,
    L10n.rd03AskSpend,
  ];

  static BotReply botReply(AppState? app, String raw, {Trip? trip}) {
    final j = trip ?? (app?.trips.isNotEmpty == true ? app!.trips.last : null) ?? sampleTrip;
    if (!j.hasPlan) {
      return BotReply(text: L10n.rd03BotNoPlan);
    }
    final q = Rd13Data.bare(raw.replaceFirst(RegExp(r'^@la c[àa]'), ''));
    bool matches(String pattern) => RegExp(pattern).hasMatch(q);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var d = -1;
    for (var i = 0; i < j.days.length; i++) {
      final date = j.days[i].date;
      if (DateTime(date.year, date.month, date.day) == today) {
        d = i;
        break;
      }
    }
    final left = d >= 0
        ? j.days[d].stops.where((s) => s.time > 570).toList()
        : <Stop>[];
    final noon = matches('trua');
    final eve = q.contains('toi nay') || q.contains('toi') || q.contains('buoi toi');
    final pool = [
      ...left,
      ...j.days.skip(d + 1 < 0 ? 0 : d + 1).expand((day) => day.stops),
    ];
    final eat = pool.where((s) => s.kind == StopKind.eat || Rd13Data.kindIndexFor(s.name) == 1).firstOrNull;
    final k = d >= 0 && left.contains(eat)
        ? d
        : j.days.indexWhere((day) => day.stops.contains(eat));

    if (matches('thoi tiet|mua khong|co mua|nang khong')) {
      return BotReply(text: L10n.rd03BotWeather);
    }
    if (matches('da chi|chi tieu|bao nhieu|het tien|ngan sach')) {
      var total = Rd22Repository.spent(j.id);
      if (total == 0) {
        for (final day in j.days) {
          for (final stop in day.stops) {
            for (final e in stop.expenses) {
              total += e.amount;
            }
          }
        }
      }
      return total > 0
          ? BotReply(
              text: L10n.rd03BotSpend(money(total)),
              goAction: 'spend',
              goLabel: L10n.rd03OpenSpend,
            )
          : BotReply(
              text: L10n.rd03BotNoSpend,
              goAction: 'spend',
              goLabel: L10n.rd03OpenSpendEmpty,
            );
    }
    if (matches(r'\b(doi|bo|them|doi gio|chuyen|xoa|sua)\b')) {
      return BotReply(
        text: L10n.rd03BotEditPlan,
        goAction: 'itinerary',
        goLabel: L10n.rd03OpenItinerary,
      );
    }
    if (j.end.isBefore(today)) {
      return BotReply(
        text: L10n.rd03BotTripEnded,
        goAction: 'itinerary',
        goLabel: L10n.rd03ReviewItinerary,
      );
    }
    if (matches(r'\b(quan|mon|bua|an (gi|o|toi|trua|sang))\b')) {
      if (eat == null) return BotReply(text: L10n.rd03BotNoMeal);
      final meal = noon ? L10n.rd03BotMealNoon : eve ? L10n.rd03BotMealEve : L10n.rd03BotMealNext;
      final day = k < 0 ? L10n.rd03Today : k == d ? L10n.rd03Today : L10n.rd03Day(k + 1);
      return BotReply(text: L10n.rd03BotMeal(meal, eat.name, day, clock(eat.time)),
          place: eat.name, placeSubtitle: eat.address);
    }
    if (matches('di dau|hom nay|lich|tiep theo|ke tiep|may gio')) {
      if (d < 0) {
        return BotReply(
          text: L10n.rd03BotTripStarts(dm(j.start)),
          goAction: 'itinerary',
          goLabel: L10n.rd03OpenItinerary,
        );
      }
      if (left.isEmpty) return BotReply(text: L10n.rd03BotNoActivities);
      return BotReply(
        text: L10n.rd03BotTodayPlaces(left.length),
        lines: [for (final s in left) (clock(s.time), s.name)],
        goAction: 'itinerary',
        goLabel: L10n.rd03OpenItinerary,
      );
    }
    return BotReply(text: L10n.rd03BotUnknown);
  }

  static List<Rd03Message> botResponses(AppState? app, String raw, {Trip? trip}) {
    final reply = botReply(app, raw, trip: trip);
    final list = <Rd03Message>[
      Rd03Message(
        id: _nextId(),
        author: bot,
        day: L10n.rd03Today,
        hour: nowHour(),
        text: reply.text,
        lines: reply.lines,
        goAction: reply.goAction,
        goLabel: reply.goLabel,
      ),
    ];
    if (reply.place != null) {
      list.add(
        Rd03Message(
          id: _nextId(),
          author: bot,
          day: L10n.rd03Today,
          hour: nowHour(),
          placeName: reply.place,
          placeSubtitle: reply.placeSubtitle,
        ),
      );
    }
    return list;
  }

  static bool asksBot(String text) =>
      Rd13Data.bare(text).contains('@la ca');

  static String searchText(Rd03Message message) =>
      message.text ?? sharedPolls[message.pollKey]?.question ?? message.placeName ?? '';

  static String normalize(String input) => Rd13Data.bare(input).trim();

  static void markRead(Rd03Chat chat) {
    chat.unread = 0;
  }

  static String senderName(Rd03Message message) {
    if (message.isBot) return L10n.rd03AssistantName;
    return message.author ?? me;
  }

  static String preview(Rd03Message message) {
    if (message.reported) return L10n.rd03Reported;
    if (message.revoked) return L10n.rd03Revoked;
    final key = message.pollKey;
    if (key != null) {
      final poll = sharedPolls[key];
      return poll == null
          ? L10n.rd03PollDeleted
          : '${L10n.rd03PollPrefix} ${poll.question}';
    }
    if (message.photo != null) return L10n.rd03SentPhoto;
    if (message.sharedTripId != null) return L10n.rd03SentTrip;
    final postId = message.postId;
    if (postId != null) {
      final place = Rd09Data.postOf(postId)?.place ?? L10n.rd03PlaceFallback;
      return L10n.rd03SentPost(place);
    }
    if (message.placeName != null) {
      return '${L10n.rd03SentPlace} ${message.placeName}';
    }
    return message.text ?? '';
  }

  static String listRowSubtitle(Rd03Chat chat) {
    final message = chat.messages.lastOrNull;
    if (message == null) return L10n.rd03Greeting;
    final body = preview(message);
    if (message.isSystem || (!chat.isGroup && !message.isMe)) return body;
    return '${senderName(message)}: $body';
  }

  static String listRowTime(Rd03Chat chat) {
    final message = chat.messages.lastOrNull;
    if (message == null) return '';
    final day = message.day;
    if (day == null || day == L10n.rd03Today) return message.hour ?? '';
    return day == yesterdayLabel() ? L10n.rd03Yesterday : day;
  }

  static void toggleLike(Rd03Chat chat, Rd03Message message) {
    if (message.revoked || message.isSystem || !chat.messages.contains(message)) {
      return;
    }
    if (!message.likes.remove(me)) message.likes.add(me);
  }

  static List<Rd03Message> searchInChat(Rd03Chat chat, String query) {
    final q = normalize(query);
    if (q.isEmpty) return [];
    return [
      for (final m in chat.messages.reversed)
        if (!m.revoked && !m.isSystem && normalize(searchText(m)).contains(q)) m,
    ];
  }

  static List<(Rd03Chat, Rd03Message)> searchAll(
    Iterable<Rd03Chat> chats,
    String query,
  ) => [
    for (final chat in chats)
      for (final message in searchInChat(chat, query)) (chat, message),
  ];
}

abstract final class Rd03PlaceCatalog {
  static List<(String, String, String)> saved(AppState? app) {
    if (app == null) return [];
    return [
      for (final item in app.saved)
        if (item.kind == SavedKind.place)
          (item.title, item.sub, item.photo ?? photoFor(item.title)),
    ];
  }

  static String photoFor(String name) {
    final photo = Rd09Data.posts.where((p) => p.place == name).firstOrNull?.photo;
    if (photo != null && photo.isNotEmpty) return photo;
    final key = Rd13Data.photoFor(name);
    return key.isEmpty ? PlaceImage.keyFor(name) : key;
  }
}
