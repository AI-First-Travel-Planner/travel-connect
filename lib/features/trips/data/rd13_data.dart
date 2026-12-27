import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';

class Rd13Invite {
  const Rd13Invite({required this.name, required this.status});

  final String name;
  final String status;
}

class Rd13Request {
  const Rd13Request({required this.name, required this.username});

  final String name;
  final String username;
}

class Rd13Poll {
  Rd13Poll({
    required this.question,
    required this.options,
    Map<int, int>? votes,
    this.winner,
    this.day,
  }) : votes = votes ?? <int, int>{};

  final String question;
  final List<String> options;
  Map<int, int> votes;
  int? winner;
  final int? day;

  int count(int option) => votes.values.where((v) => v == option).length;

  int get totalVotes => votes.length;

  List<int> get leading {
    if (options.isEmpty) return const [];
    final max = options.asMap().keys.map(count).reduce((a, b) => a > b ? a : b);
    return options.asMap().keys.where((k) => count(k) == max).toList();
  }
}

class Rd13Log {
  const Rd13Log({
    required this.memberIndex,
    required this.text,
    required this.at,
    required this.hour,
    this.target,
    this.day,
  });

  final int memberIndex;
  final String text;
  final String at;
  final String hour;
  final String? target;
  final int? day;
}

class Rd13Clash {
  const Rd13Clash({
    required this.stopName,
    required this.day,
    required this.memberIndex,
    required this.time,
  });

  final String stopName;
  final int day;
  final int memberIndex;
  final int time;
}

class Rd13State {
  Rd13State({
    List<String>? members,
    Map<String, String>? accounts,
    List<Rd13Invite>? invites,
    List<Rd13Request>? requests,
    List<Rd13Poll>? polls,
    List<Rd13Log>? log,
    this.clash,
    this.payerCount,
    this.codeIndex = 0,
  })  : members = List.of(members ?? const ['Bạn']),
        accounts = Map.of(accounts ?? const {}),
        invites = List.of(invites ?? const []),
        requests = List.of(requests ?? const []),
        polls = List.of(polls ?? const []),
        log = List.of(log ?? const []);

  final List<String> members;
  final Map<String, String> accounts;
  final List<Rd13Invite> invites;
  final List<Rd13Request> requests;
  final List<Rd13Poll> polls;
  final List<Rd13Log> log;
  Rd13Clash? clash;
  int? payerCount;
  int codeIndex;

  int get linkedCount => members.where((n) => n == 'Bạn' || accounts.containsKey(n)).length;

  String memberName(int index) => index == 0 ? 'Bạn' : (index < members.length ? members[index] : '');

  String memberLabel(int index) {
    if (index == 0) return 'Bạn';
    final name = memberName(index);
    final acc = accounts[name];
    return acc == null ? name : '$name · @$acc';
  }

  List<int> paidIndexes(Trip trip) => const [];

  void removeMember(int index, {bool keepForExpenses = false, Trip? trip}) {
    if (index <= 0 || index >= members.length) return;
    final name = members.removeAt(index);
    accounts.remove(name);
    int shift(int k) => k > index ? k - 1 : k;
    Map<int, int> mapShift(Map<int, int> map) => Map.fromEntries(
          map.entries.where((e) => e.key != index).map((e) => MapEntry(shift(e.key), e.value)),
        );
    if (!keepForExpenses && trip != null) {
      for (final day in trip.days) {
        for (final stop in day.stops) {
          for (final e in stop.expenses) {
            e.dayIndex = e.dayIndex == null || e.dayIndex! <= index ? e.dayIndex : e.dayIndex! - 1;
            e.category = e.category == null || e.category! <= index ? e.category : e.category! - 1;
          }
        }
      }
    }
    for (final poll in polls) {
      poll.votes = mapShift(poll.votes);
    }
    if (clash?.memberIndex == index) {
      clash = null;
    } else if (clash != null && clash!.memberIndex > index) {
      clash = Rd13Clash(
        stopName: clash!.stopName,
        day: clash!.day,
        memberIndex: clash!.memberIndex - 1,
        time: clash!.time,
      );
    }
    final nextLog = <Rd13Log>[];
    for (final item in log) {
      if (item.memberIndex == index) continue;
      nextLog.add(
        Rd13Log(
          memberIndex: item.memberIndex > index ? item.memberIndex - 1 : item.memberIndex,
          text: item.text,
          at: item.at,
          hour: item.hour,
          target: item.target,
          day: item.day,
        ),
      );
    }
    log
      ..clear()
      ..addAll(nextLog);
  }

  String codeFor(String city) {
    final letters = Rd13Data.bare(city).replaceAll(RegExp(r'[^a-z]'), '');
    final prefix = letters.length >= 2 ? letters.substring(0, 2).toUpperCase() : 'CH';
    return '$prefix${Rd13Data.codes[codeIndex % Rd13Data.codes.length]}';
  }
}

abstract final class Rd13Data {
  static const users = <String, String>{
    'Minh Anh': 'minhanh',
    'Quốc Huy': 'quochuy',
    'Thu Hà': 'thuha',
    'Nam Phong': 'namphong',
    'Lan Chi': 'lanchi',
  };

  static const codes = ['7K2M', '4Q9T', '8HX3'];
  static const joinCodes = <String, String>{'NT8Q2M': 'Nam Phong'};
  static const questionHints = ['Mình đi đâu?', 'Mình ăn ở đâu?', 'Mình ở đâu?'];

  static final Map<int, Rd13State> states = {};
  static final List<String> pendingJoinCodes = [];

  static const placeOptions = <(String, String)>[
    ('Bánh xèo Dì Lan', 'danang'),
    ('Bún chả cá Ông Tư', 'miquang'),
    ('Mì Quảng Cô Bảy', 'miquang'),
    ('Cà phê sáng', 'hoian'),
    ('Bánh khọt nóng', 'vungtau'),
    ('Lẩu cá đuối', 'vungtau'),
    ('Khách sạn Sông Xanh', 'danang'),
    ('Homestay Gần Biển', 'mykhe'),
    ('Chợ Hàn', 'hoianst'),
    ('Bán đảo Sơn Trà', 'sontra'),
  ];

  static String bare(String input) {
    const groups = {
      'a': 'àáạảãâầấậẩẫăằắặẳẵ',
      'e': 'èéẹẻẽêềếểễ',
      'i': 'ìíịỉĩ',
      'o': 'òóọỏõôồốộổỗơờớợởỡ',
      'u': 'ùúụủũưừứựửữ',
      'y': 'ỳýỵỷỹ',
      'd': 'đ',
    };
    var out = input.toLowerCase();
    groups.forEach((plain, accented) {
      for (final ch in accented.split('')) {
        out = out.replaceAll(ch, plain);
      }
    });
    return out;
  }

  static bool matches(String text, String query) => bare(text).contains(bare(query.replaceFirst(RegExp(r'^@'), '')));

  static String initials(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    return words.length <= 1
        ? (words.isEmpty ? '?' : words.first.substring(0, 1).toUpperCase())
        : (words[words.length - 2].substring(0, 1) + words.last.substring(0, 1)).toUpperCase();
  }

  static String photoFor(String name) {
    for (final (option, photo) in placeOptions) {
      if (bare(option) == bare(name)) return photo;
    }
    if (name.startsWith('Mì Quảng')) return 'miquang';
    return '';
  }

  static String kindLabelFor(String name) {
    if (name.contains('Khách sạn') || name.contains('Homestay') || name.contains('Căn hộ')) return 'Chỗ ở';
    if (name.contains('Bánh') || name.contains('Mì') || name.contains('Cà phê') || name.contains('Lẩu')) return 'Ăn uống';
    return 'Địa điểm';
  }

  static int kindIndexFor(String name) {
    if (name.contains('Khách sạn') || name.contains('Homestay') || name.contains('Căn hộ')) return 2;
    if (name.contains('Bánh') || name.contains('Mì') || name.contains('Cà phê') || name.contains('Lẩu')) return 1;
    return 0;
  }

  static String nowTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  static String nowDayLabel() {
    final now = DateTime.now();
    return '${now.day} thg ${now.month}';
  }

  static String tomorrowLabel() {
    final d = DateTime.now().add(const Duration(days: 1));
    return '${d.day} thg ${d.month}';
  }

  static String yesterdayLabel() {
    final d = DateTime.now().subtract(const Duration(days: 1));
    return '${d.day} thg ${d.month}';
  }

  static String formatHour(int minutes) => clock(minutes);

  static Rd13State stateOf(int tripId) => states.putIfAbsent(tripId, () => Rd13State());

  static void seed(Trip trip) {
    if (states.containsKey(trip.id)) return;
    final city = trip.destinations.isEmpty ? '' : trip.destinations.first.name;
    if (city == 'Đà Nẵng') {
      states[trip.id] = Rd13State(
        members: const ['Bạn', 'Minh Anh'],
        accounts: const {'Minh Anh': 'minhanh'},
        invites: const [
          Rd13Invite(name: 'Quốc Huy', status: 'sent'),
          Rd13Invite(name: 'Lan Chi', status: 'old'),
        ],
        requests: const [Rd13Request(name: 'Thu Hà', username: 'thuha')],
        polls: [
          Rd13Poll(
            question: 'Tối nay ăn ở đâu?',
            options: const ['Bánh xèo Dì Lan', 'Bún chả cá Ông Tư', 'Mì Quảng Cô Bảy'],
            votes: const {1: 1},
            day: trip.hasPlan ? 1 : null,
          ),
        ],
        log: [
          Rd13Log(memberIndex: 1, text: 'đã thêm Bán đảo Sơn Trà vào ngày 3', at: nowDayLabel(), hour: '08:12', day: 2),
          Rd13Log(memberIndex: 1, text: 'đã tạo bình chọn Tối nay ăn ở đâu?', at: nowDayLabel(), hour: '07:50', target: 'polls'),
          Rd13Log(memberIndex: 0, text: 'đã đổi giờ Cầu Rồng', at: yesterdayLabel(), hour: '21:05', day: 0),
          Rd13Log(memberIndex: 1, text: 'đã ghi Taxi từ sân bay, 150.000 ₫', at: yesterdayLabel(), hour: '20:20', target: 'spend'),
        ],
        clash: trip.hasPlan
            ? const Rd13Clash(stopName: 'Chợ Hàn', day: 2, memberIndex: 1, time: 990)
            : null,
        payerCount: 2,
        codeIndex: 0,
      );
    } else if (city == 'Vũng Tàu') {
      states[trip.id] = Rd13State(
        members: const ['Bạn', 'Thu Hà', 'Quốc Huy', 'Lan Chi'],
        accounts: const {'Thu Hà': 'thuha', 'Quốc Huy': 'quochuy'},
        polls: [
          Rd13Poll(
            question: 'Tối nay ăn ở đâu?',
            options: const ['Lẩu cá đuối', 'Bánh khọt nóng'],
            votes: const {0: 1, 1: 2, 2: 0, 3: 1},
            winner: 1,
            day: trip.hasPlan ? 0 : null,
          ),
        ],
        log: [
          Rd13Log(memberIndex: 1, text: 'đã thêm Bãi Sau vào ngày 1', at: nowDayLabel(), hour: '09:10', day: 0),
          Rd13Log(memberIndex: 2, text: 'đã ghi vé hải đăng', at: yesterdayLabel(), hour: '18:40', target: 'spend'),
        ],
        payerCount: 4,
        codeIndex: 1,
      );
    } else {
      states[trip.id] = Rd13State(
        codeIndex: trip.id.abs() % Rd13Data.codes.length,
      );
    }
  }

  static List<(String, String)> searchUsers(Rd13State state, String query) {
    final q = query.trim();
    if (q.isEmpty) return users.entries.map((e) => (e.key, e.value)).toList();
    return users.entries
        .where((e) => matches(e.key, q) || matches(e.value, q))
        .map((e) => (e.key, e.value))
        .toList();
  }

  static List<(String, String)> placeOptionsFor(Rd13State state, int kind, String query) {
    final q = bare(query.trim());
    return placeOptions
        .where((x) => q.isEmpty ? kindIndexFor(x.$1) == kind : matches(x.$1, q))
        .map((x) => (x.$1, x.$2))
        .toList();
  }
}
