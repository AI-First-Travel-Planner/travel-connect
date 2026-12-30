/// Mô hình dữ liệu dùng chung giữa các feature (điểm đến, bản nháp chuyến, lịch trình).
/// Prototype: `man-31.js`, `man-62.js`, `man-63.js`, `man-11.js`.
library;

/// Một nơi chọn được: tên, tỉnh thành, toạ độ (có thể thiếu).
class Destination {
  const Destination({required this.name, required this.province, this.lat, this.lng});

  final String name;
  final String province;
  final double? lat;
  final double? lng;

  bool get hasCoords => lat != null && lng != null;

  @override
  bool operator ==(Object other) => other is Destination && other.name == name;

  @override
  int get hashCode => name.hashCode;
}

/// Nháp chuyến đang nhập ở màn Thông tin chuyến (RD-31) hoặc từ Trang chủ (RD-01).
class TripDraft {
  TripDraft({
    List<Destination>? destinations,
    this.start,
    this.end,
    this.budget,
    this.people,
    this.goTime,
    this.backTime,
    Set<int>? likes,
    Set<int>? far,
    Set<int>? near,
    this.hintDays,
  })  : destinations = List.of(destinations ?? const []),
        likes = Set.of(likes ?? const {}),
        far = Set.of(far ?? const {}),
        near = Set.of(near ?? const {});

  final List<Destination> destinations;
  DateTime? start;
  DateTime? end;
  int? budget;
  int? people;
  int? goTime;
  int? backTime;
  final Set<int> likes;
  final Set<int> far;
  final Set<int> near;

  /// Số ngày ước lượng khi chưa chọn ngày đi và về (chip "Mấy ngày" ở Trang chủ).
  int? hintDays;

  /// Nháp từ câu người dùng kể ở Trang chủ: nhận ra tên nơi có trong câu,
  /// theo đúng thứ tự chúng xuất hiện.
  factory TripDraft.fromPrompt({
    required String prompt,
    int? hintDays,
    int? people,
    int? budget,
  }) {
    final lower = prompt.toLowerCase();
    final found = <(int, Destination)>[];
    for (final d in _knownPlaces) {
      final at = lower.indexOf(d.name.toLowerCase());
      if (at >= 0) found.add((at, d));
    }
    found.sort((a, b) => a.$1.compareTo(b.$1));
    final parsedDays = _daysFromPrompt(lower);
    final parsedPeople = _peopleFromPrompt(lower);
    final parsedBudget = _budgetFromPrompt(lower);
    return TripDraft(
      destinations: found.map((x) => x.$2).toList(),
      hintDays: hintDays ?? parsedDays,
      people: people ?? parsedPeople,
      budget: budget ?? parsedBudget,
    );
  }

  static int? _daysFromPrompt(String lower) {
    final week = RegExp(r'(?:^|[^0-9])1\s*tuần(?![0-9])').firstMatch(lower);
    if (week != null) return 7;
    for (final m in RegExp(r'(\d{1,2})\s*ngày(?:\s*\d{1,2}\s*đêm)?').allMatches(lower)) {
      final n = int.tryParse(m.group(1)!);
      if (n != null && n >= 1 && n <= 14) return n;
    }
    return null;
  }

  static int? _peopleFromPrompt(String lower) {
    final digit = RegExp(r'(\d{1,2})\s*(?:người|người đi|khách)').firstMatch(lower);
    if (digit != null) {
      final n = int.tryParse(digit.group(1)!);
      if (n != null && n >= 1 && n <= 20) return n;
    }
    if (lower.contains('một mình') || lower.contains('1 mình') || lower.contains('đi một mình')) return 1;
    return null;
  }

  static int? _budgetFromPrompt(String lower) {
    final perPerson = RegExp(r'(?:mỗi người|một người|1 người|/người|mỗi khách|cho mỗi)').hasMatch(lower);
    if (perPerson) return null;
    final million = RegExp(r'(\d+(?:[.,]\d+)?)\s*(?:triệu|tr)\b').firstMatch(lower);
    if (million != null) {
      final value = double.tryParse(million.group(1)!.replaceAll(',', '.'));
      if (value != null && value > 0 && value <= 1000) return (value * 1000000).round();
    }
    return null;
  }

  static DateTime defaultStartDate() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day).add(const Duration(days: 7));
  }

  static const _knownPlaces = <Destination>[
    Destination(name: 'Đà Nẵng', province: 'Đà Nẵng'),
    Destination(name: 'Hội An', province: 'Đà Nẵng'),
    Destination(name: 'Huế', province: 'Huế'),
    Destination(name: 'Đà Lạt', province: 'Lâm Đồng'),
    Destination(name: 'Nha Trang', province: 'Khánh Hoà'),
    Destination(name: 'Hà Nội', province: 'Hà Nội'),
    Destination(name: 'Vũng Tàu', province: 'TP. Hồ Chí Minh'),
    Destination(name: 'Hồ Chí Minh', province: 'TP. Hồ Chí Minh'),
    Destination(name: 'Hà Tiên', province: 'An Giang'),
    Destination(name: 'Sa Pa', province: 'Lào Cai'),
    Destination(name: 'Ninh Bình', province: 'Ninh Bình'),
    Destination(name: 'Hạ Long', province: 'Quảng Ninh'),
    Destination(name: 'Quy Nhơn', province: 'Gia Lai'),
    Destination(name: 'Phan Thiết', province: 'Lâm Đồng'),
    Destination(name: 'Cần Thơ', province: 'Cần Thơ'),
    Destination(name: 'Phú Quốc', province: 'An Giang'),
    Destination(name: 'Lý Sơn', province: 'Quảng Ngãi'),
  ];

  int get dayCount =>
      start != null && end != null ? end!.difference(start!).inDays + 1 : (hintDays ?? 2);

  bool get hasDates => start != null && end != null;

  TripDraft copy() => TripDraft(
        destinations: destinations,
        start: start,
        end: end,
        budget: budget,
        people: people,
        goTime: goTime,
        backTime: backTime,
        likes: likes,
        far: far,
        near: near,
        hintDays: hintDays,
      );
}

enum StopKind { spot, eat, bed, move }

enum LegMode {
  walk(12, 0, 0),
  motorbike(3, 3000, 0),
  car(2.3, 5000, 0),
  coach(0, null, 0),
  train(0, null, 0),
  boat(0, null, 0),
  plane(0, null, 0),
  taxi(2.3, 15000, 30000);

  const LegMode(this.minutesPerKm, this.feePerKm, this.minFee);

  final double minutesPerKm;
  final int? feePerKm;
  final int minFee;

  static const cityOrder = [LegMode.walk, LegMode.motorbike, LegMode.taxi, LegMode.car];
  static const farOrder = [LegMode.coach, LegMode.train, LegMode.boat, LegMode.plane];

  int minutesFor(double km) => (km * minutesPerKm).round();

  int? costFor(double km) {
    final rate = feePerKm;
    if (rate == null) return null;
    final raw = km * rate < minFee ? minFee.toDouble() : km * rate;
    return (raw / 1000).ceil() * 1000;
  }
}

/// Một hoạt động trong ngày.
class Stop {
  Stop({
    required this.id,
    required this.name,
    required this.time,
    required this.length,
    required this.kind,
    required this.address,
    this.pinned = false,
    this.mine = false,
    this.note,
    this.entryFee,
    this.leg,
    this.type,
    this.openHours,
    this.budget,
    this.backups = const [],
    this.memos = const [],
  });

  final int id;
  String name;
  int time;
  int length;
  StopKind kind;
  String address;
  bool pinned;
  bool mine;
  String? note;
  int? entryFee;
  LegMode? leg;

  /// Loại địa điểm người dùng chọn (chỉ số trong danh sách loại của màn thêm nơi).
  int? type;
  (int, int)? openHours;
  int? budget;
  List<String> backups;
  List<String> memos;
  List<TripExpense> expenses = [];

  Stop clone() => Stop(
        id: id,
        name: name,
        time: time,
        length: length,
        kind: kind,
        address: address,
        pinned: pinned,
        mine: mine,
        note: note,
        entryFee: entryFee,
        leg: leg,
        type: type,
        openHours: openHours,
        budget: budget,
        backups: backups,
        memos: memos,
      )..expenses.addAll(expenses);
}

/// Một khoản chi ghi cho một hoạt động (tab Chi tiêu của chuyến đi, RD-22 / RD-57h).
class TripExpense {
  TripExpense({required this.amount, required this.note, this.dayIndex, this.category});

  final int amount;
  final String note;
  int? dayIndex;
  int? category;

  TripExpense clone() => TripExpense(amount: amount, note: note, dayIndex: dayIndex, category: category);
}

/// Một ngày của lịch trình.
/// Một chuyến đi lại trong ngày (RD-58): từ một nơi đến một nơi, có giờ đi, giờ tới.
class TripMove {
  TripMove({
    required this.id,
    required this.from,
    required this.to,
    required this.mode,
    required this.time,
    required this.arrival,
    this.note = '',
    this.distanceKm = 0,
  });

  final int id;
  String from;
  String to;
  LegMode mode;
  int time;
  int arrival;
  String note;
  double distanceKm;

  TripMove clone() => TripMove(
        id: id,
        from: from,
        to: to,
        mode: mode,
        time: time,
        arrival: arrival,
        note: note,
        distanceKm: distanceKm,
      );
}

class PlanDay {
  PlanDay({required this.date, required this.stops, List<TripMove>? moves})
      : moves = moves ?? <TripMove>[];

  final DateTime date;
  final List<Stop> stops;
  final List<TripMove> moves;
}

/// Lý do một phương án lịch chưa ổn (RD-62).
enum PlanIssueKind { overBudget, clash, outsideHours, missingInfo }

/// Một điểm vi phạm của phương án, tính từ dữ liệu lịch.
class PlanIssue {
  const PlanIssue(this.kind, {this.place, this.amount});

  final PlanIssueKind kind;
  final String? place;
  final int? amount;
}

/// Phương án lịch do AI đề xuất (RD-62).
class PlanOption {
  PlanOption({
    required this.name,
    required this.summary,
    required this.estimatedCost,
    required this.who,
    required this.days,
    required this.overBudget,
    required this.missing,
    this.issues = const [],
    this.alternative,
    this.desc = '',
    this.stayIndex = 0,
    List<String>? ideas,
    List<String>? spare,
  })  : ideas = ideas ?? [],
        spare = spare ?? [];

  final String name;
  final String summary;
  final int estimatedCost;
  final String who;
  final List<PlanDay> days;
  final bool overBudget;
  final List<String> missing;
  final List<PlanIssue> issues;
  String? alternative;

  /// Bản đang xem/sửa của phương án: mô tả, chỗ ở, nơi chưa xếp giờ và dự phòng.
  /// Chỉ chép sang chuyến khi người dùng chọn lịch này.
  String desc;
  int stayIndex;
  final List<String> ideas;
  final List<String> spare;

  bool get hasIssues => issues.isNotEmpty;

  int get activityCount => days.fold(0, (total, day) => total + day.stops.length);

  List<String> get preview => days
      .take(3)
      .map((day) => day.stops.map((stop) => stop.name).join(', '))
      .toList();
}

/// Ai xem được một chuyến (`SEE14` của prototype, màn chia sẻ RD-14).
enum TripPrivacy { me, link, all }

/// Chuyến đã lưu.
class Trip {
  Trip({
    required this.id,
    required this.destinations,
    required this.start,
    required this.end,
    this.budget,
    this.people,
    this.goTime,
    this.backTime,
    Set<int>? likes,
    Set<int>? far,
    Set<int>? near,
    this.planName,
    this.see = TripPrivacy.me,
    List<PlanDay>? days,
    this.planStart,
    this.planEnd,
    List<Destination>? planDestinations,
    this.desc = '',
    this.stayIndex = 0,
    List<String>? ideas,
    List<String>? spare,
  })  : days = days ?? [],
        planDestinations = planDestinations == null ? null : List.of(planDestinations),
        ideas = ideas ?? [],
        spare = spare ?? [],
        likes = Set.of(likes ?? const {}),
        far = Set.of(far ?? const {}),
        near = Set.of(near ?? const {});

  final int id;
  final List<Destination> destinations;
  final DateTime start;
  final DateTime end;
  int? budget;
  int? people;

  int? goTime;
  int? backTime;
  final Set<int> likes;
  final Set<int> far;
  final Set<int> near;
  String? planName;

  /// Ai xem được chuyến; mặc định riêng tư như prototype.
  TripPrivacy see;
  final List<PlanDay> days;

  DateTime? planStart;
  DateTime? planEnd;
  List<Destination>? planDestinations;

  /// Mô tả chuyến, gõ ở đầu màn lịch từng ngày.
  String desc;

  /// Chỗ ở đang chọn trong danh sách chỗ ở của thành phố.
  int stayIndex;

  /// Nơi chưa xếp giờ và nơi dự phòng, theo đúng thứ tự đã thêm.
  final List<String> ideas;
  final List<String> spare;

  bool get planMismatch {
    if (!hasPlan) return false;
    if (planStart == null || planEnd == null) return false;
    final sameDates = planStart == start && planEnd == end;
    final planned = planDestinations;
    final samePlaces = planned == null ||
        planned.map((d) => d.name).join('|') == destinations.map((d) => d.name).join('|');
    return !sameDates || !samePlaces;
  }

  bool get hasPlan => days.isNotEmpty;
  bool get idle => !hasPlan;

  String get title => destinations.isEmpty
      ? 'Chuyến mới'
      : destinations.take(2).map((d) => d.name).join(', ') +
          (destinations.length > 2 ? ' và ${destinations.length - 2} nơi' : '');

  int get dayCount => end.difference(start).inDays + 1;

  TripDraft toDraft() => TripDraft(
        destinations: destinations,
        start: start,
        end: end,
        budget: budget,
        people: people,
        goTime: goTime,
        backTime: backTime,
        likes: likes,
        far: far,
        near: near,
      );
}
