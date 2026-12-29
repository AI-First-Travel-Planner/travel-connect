import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';
import '../../trips/data/rd13_data.dart';

const List<IconData> rd22GroupIcons = [
  Icons.restaurant_outlined,
  Icons.directions_car_outlined,
  Icons.bed_outlined,
  Icons.confirmation_number_outlined,
  Icons.shopping_bag_outlined,
  Icons.receipt_long_outlined,
];

const List<String> rd22CutLabels = ['Chia đều', 'Theo phần', 'Số tiền'];

class Rd22Member {
  const Rd22Member({required this.name, this.photo, this.real = false});

  final String name;
  final String? photo;
  final bool real;
}

class Rd22Settlement {
  const Rd22Settlement({required this.from, required this.to, required this.amount});

  final int from;
  final int to;
  final int amount;
}

class Rd22PaidRecord {
  const Rd22PaidRecord({required this.from, required this.to, required this.amount});

  final int from;
  final int to;
  final int amount;
}

int rd22GroupIconColorIndex(int group) => switch (group) {
      0 => 0,
      1 => 2,
      2 => 1,
      3 => 3,
      4 => 4,
      _ => 5,
    };

class Rd22Draft {
  Rd22Draft({
    this.id,
    this.amount = 0,
    this.note = '',
    this.group,
    this.day = -1,
    this.stopId,
    this.placeName = '',
    this.payer = 0,
    List<int>? shared,
    this.how = 0,
    Map<int, int>? weights,
    this.image,
    this.scan,
    this.settled = false,
  })  : shared = List<int>.of(shared ?? const [0]),
        weights = Map<int, int>.of(weights ?? const {});

  final String? id;
  int amount;
  String note;
  int? group;
  int day;
  int? stopId;
  String placeName;
  int payer;
  List<int> shared;
  int how;
  Map<int, int> weights;
  int? image;
  Rd54ScanResult? scan;
  bool settled;

  bool get canSave => amount > 0 && group != null && _splitValid;

  bool get _splitValid {
    if (how != 2 || amount <= 0) return true;
    return Rd22Split.sumWeights(weights, shared) == amount;
  }

  Rd22Draft copy({String? assignedId}) => Rd22Draft(
        id: assignedId ?? id,
        amount: amount,
        note: note,
        group: group,
        day: day,
        stopId: stopId,
        placeName: placeName,
        payer: payer,
        shared: shared,
        how: how,
        weights: weights,
        image: image,
        scan: scan,
        settled: settled,
      );

  String signature() => [
        id ?? '',
        amount,
        note,
        group,
        day,
        stopId,
        placeName,
        payer,
        shared.join(','),
        how,
        weights.entries.map((e) => '${e.key}:${e.value}').join(','),
        image,
        scan?.amount,
        scan?.title,
        scan?.group,
      ].join('|');
}

class Rd54BillLine {
  const Rd54BillLine(this.name, this.amount);

  final String name;
  final int? amount;
}

class Rd54Bill {
  const Rd54Bill({
    required this.seller,
    required this.date,
    required this.lines,
    required this.amount,
    required this.group,
    required this.title,
  });

  final String seller;
  final DateTime date;
  final List<Rd54BillLine> lines;
  final int? amount;
  final int group;
  final String title;
}

class Rd54ScanResult {
  const Rd54ScanResult({
    required this.image,
    required this.seller,
    required this.date,
    this.amount,
    this.group,
    this.title,
  });

  final int image;
  final String seller;
  final DateTime date;
  final int? amount;
  final int? group;
  final String? title;
}

class Rd22DayState {
  Rd22DayState();

  final List<Rd22Draft> expenses = <Rd22Draft>[];
  final List<String> extraMembers = <String>[];
  final List<Rd22PaidRecord> paid = <Rd22PaidRecord>[];
  int? budgetOverride;
  String groupBy = 'd';
  bool onlyUnsettled = false;
}

abstract final class Rd22Repository {
  static final Map<int, Rd22DayState> _states = {};
  static final Map<String, String> _photos = {};
  static int _seq = 0;

  static Rd22DayState stateOf(int tripId) =>
      _states.putIfAbsent(tripId, Rd22DayState.new);

  static String nextId() => 'e${++_seq}';

  static int? budgetOf(Trip trip) {
    final override = stateOf(trip.id).budgetOverride;
    return override ?? trip.budget;
  }

  static void setBudget(Trip trip, int? value) {
    stateOf(trip.id).budgetOverride = value;
    trip.budget = value;
  }

  static List<Rd22Member> membersOf(int tripId) {
    final people = Rd13Data.stateOf(tripId);
    final state = stateOf(tripId);
    return [
      for (var i = 0; i < people.members.length; i++)
        Rd22Member(
          name: people.memberName(i),
          photo: i == 0 ? _photos['me'] : _photos[people.members[i]],
          real: true,
        ),
      for (final name in state.extraMembers)
        Rd22Member(name: name, photo: _photos[name]),
    ];
  }

  static String? photoOf(String name) => _photos[name];

  static void setPhoto(String name, String? photo) {
    if (photo == null) {
      _photos.remove(name);
    } else {
      _photos[name] = photo;
    }
  }

  static void addExtraMember(int tripId, String name) {
    final state = stateOf(tripId);
    if (membersOf(tripId).any((m) => m.name.toLowerCase() == name.toLowerCase())) return;
    state.extraMembers.add(name);
  }

  static List<Rd22Draft> expensesOf(int tripId) => stateOf(tripId).expenses;

  static void save(int tripId, Rd22Draft draft) {
    final list = stateOf(tripId).expenses;
    final index = draft.id == null ? -1 : list.indexWhere((x) => x.id == draft.id);
    final stored = draft.copy(assignedId: draft.id ?? nextId())
      ..note = draft.note.trim();
    if (index >= 0) {
      list[index] = stored;
    } else {
      list.add(stored);
    }
  }

  static Rd22Draft? removeAt(int tripId, int index) {
    final list = stateOf(tripId).expenses;
    if (index < 0 || index >= list.length) return null;
    return list.removeAt(index);
  }

  static void insertAt(int tripId, int index, Rd22Draft draft) {
    final list = stateOf(tripId).expenses;
    list.insert(index.clamp(0, list.length), draft);
  }

  static int spent(int tripId) => expensesOf(tripId).fold<int>(0, (t, x) => t + x.amount);

  static int spentOfStop(Trip trip, int stopId) {
    for (final day in trip.days) {
      for (final stop in day.stops) {
        if (stop.id == stopId) return stop.expenses.fold<int>(0, (t, x) => t + x.amount);
      }
    }
    return 0;
  }

  static void syncFromStops(Trip trip) {
    Rd13Data.seed(trip);
    final state = stateOf(trip.id);
    for (var d = 0; d < trip.days.length; d++) {
      for (final stop in trip.days[d].stops) {
        for (final e in stop.expenses) {
          final count = state.expenses.where((x) =>
              x.stopId == stop.id && x.amount == e.amount && x.note == e.note).length;
          final occurrence = stop.expenses.take(stop.expenses.indexOf(e)).where((x) =>
              x.amount == e.amount && x.note == e.note).length;
          if (count > occurrence) continue;
          state.expenses.add(Rd22Draft(
            id: nextId(),
            amount: e.amount,
            note: e.note,
            group: e.category,
            day: e.dayIndex ?? d,
            stopId: stop.id,
            placeName: stop.name,
            payer: 0,
            shared: List<int>.of(Rd13Data.stateOf(trip.id).members.asMap().keys),
            settled: true,
          ));
        }
      }
    }
  }

  static void updateStop(Trip trip, Rd22Draft entry, {Rd22Draft? previous}) {
    for (final day in trip.days) {
      for (final stop in day.stops) {
        if (stop.id != entry.stopId) continue;
        final value = TripExpense(
          amount: entry.amount,
          note: entry.note,
          category: entry.group,
          dayIndex: entry.day,
        );
        final index = previous == null ? -1 : stop.expenses.indexWhere(
          (e) => e.amount == previous.amount && e.note == previous.note,
        );
        if (index < 0) {
          stop.expenses.add(value);
        } else {
          stop.expenses[index] = value;
        }
        return;
      }
    }
  }

  static void unlinkStop(Trip trip, Rd22Draft entry) {
    for (final day in trip.days) {
      for (final stop in day.stops) {
        if (stop.id != entry.stopId) continue;
        final index = stop.expenses.indexWhere(
          (e) => e.amount == entry.amount && e.note == entry.note,
        );
        if (index >= 0) stop.expenses.removeAt(index);
        return;
      }
    }
  }

  static void addFromStop(
    Trip trip, {
    required int dayIndex,
    required int stopId,
    required String stopName,
    required int amount,
    required String note,
    int? category,
  }) {
    final members = Rd13Data.stateOf(trip.id).members;
    final draft = Rd22Draft(
      amount: amount,
      note: note,
      group: category,
      day: dayIndex,
      stopId: stopId,
      placeName: stopName,
      payer: 0,
      shared: List<int>.of(members.asMap().keys),
    );
    save(trip.id, draft);
    final item = TripExpense(amount: amount, note: note, dayIndex: dayIndex, category: category);
    for (final day in trip.days) {
      for (final stop in day.stops) {
        if (stop.id == stopId) {
          stop.expenses.add(item);
          return;
        }
      }
    }
  }

  static void deleteFromStop(Trip trip, String id) {
    final list = stateOf(trip.id).expenses;
    final index = list.indexWhere((x) => x.id == id);
    if (index < 0) return;
    final draft = list.removeAt(index);
    if (draft.stopId == null) return;
    for (final day in trip.days) {
      for (final stop in day.stops) {
        if (stop.id != draft.stopId) continue;
        final idx = stop.expenses.indexWhere((e) => e.amount == draft.amount && e.note == draft.note);
        if (idx >= 0) stop.expenses.removeAt(idx);
        return;
      }
    }
  }
}

abstract final class Rd22Split {
  static int sumWeights(Map<int, int> weights, List<int> shared) =>
      shared.fold<int>(0, (t, i) => t + (weights[i] ?? 0));

  static Map<int, int> cut(Rd22Draft x) {
    if (x.shared.isEmpty) return {};
    if (x.how == 2) {
      return {for (final i in x.shared) i: max(0, x.weights[i] ?? 0)};
    }
    int w(int i) => x.how == 1 ? max(1, x.weights[i] ?? 1) : 1;
    final all = x.shared.fold<int>(0, (t, i) => t + w(i));
    if (all <= 0) return {for (final i in x.shared) i: 0};
    final result = <int, int>{for (final i in x.shared) i: (x.amount * w(i)) ~/ all};
    final sum = result.values.fold<int>(0, (t, v) => t + v);
    final receiver = x.shared.contains(x.payer) ? x.payer : x.shared.first;
    result[receiver] = (result[receiver] ?? 0) + (x.amount - sum);
    return result;
  }

  static bool sharedWithOthers(Rd22Draft x) => x.shared.any((i) => i != x.payer);

  static List<int> balances(int tripId) {
    final members = Rd22Repository.membersOf(tripId);
    final b = List<int>.filled(members.length, 0);
    for (final x in Rd22Repository.expensesOf(tripId)) {
      if (x.payer < 0 || x.payer >= b.length) continue;
      b[x.payer] += x.amount;
      cut(x).forEach((i, v) {
        if (i >= 0 && i < b.length) b[i] -= v;
      });
    }
    for (final r in Rd22Repository.stateOf(tripId).paid) {
      if (r.from < b.length) b[r.from] += r.amount;
      if (r.to < b.length) b[r.to] -= r.amount;
    }
    return b;
  }

  static List<Rd22Settlement> due(int tripId) {
    final b = balances(tripId);
    final list = <Rd22Settlement>[];
    for (;;) {
      if (b.isEmpty) break;
      var from = 0;
      var to = 0;
      for (var i = 1; i < b.length; i++) {
        if (b[i] < b[from]) from = i;
        if (b[i] > b[to]) to = i;
      }
      final v = min(-b[from], b[to]);
      if (v <= 0) break;
      b[from] += v;
      b[to] -= v;
      list.add(Rd22Settlement(from: from, to: to, amount: v));
    }
    return list;
  }

  static int paidBy(int tripId, int member) => Rd22Repository.expensesOf(tripId)
      .where((x) => x.payer == member)
      .fold<int>(0, (t, x) => t + x.amount);

  static int partOf(int tripId, int member) => Rd22Repository.expensesOf(tripId)
      .fold<int>(0, (t, x) => t + (cut(x)[member] ?? 0));

  static int myPart(int tripId) => partOf(tripId, 0);

  static List<int> sanitizeShared(List<int> shared, int count) {
    final seen = <int>{};
    final out = <int>[];
    for (final i in shared) {
      if (i >= 0 && i < count && seen.add(i)) out.add(i);
    }
    out.sort();
    return out;
  }
}

abstract final class Rd22Format {
  static String digits(int value) => value == 0 ? '' : money(value).replaceAll(' ₫', '');

  static int parseDigits(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits.substring(0, min(digits.length, 10))) ?? 0;
  }

  static String formatDigits(String raw) {
    final v = parseDigits(raw);
    return digits(v);
  }

  static String when(Trip trip, int day, {DateTime? today}) {
    if (day < 0) return L10n.rd22BeforeTrip;
    if (day >= trip.days.length) return L10n.rd22DayTitle(day);
    final now = today ?? DateTime.now();
    final target = trip.days[day].date;
    final isToday = target.year == now.year && target.month == now.month && target.day == now.day;
    return isToday ? L10n.rd22DayToday(day) : L10n.rd22DayTitle(day);
  }

  static String placeOf(Trip trip, Rd22Draft x) {
    if (x.stopId != null) {
      for (final day in trip.days) {
        for (final s in day.stops) {
          if (s.id == x.stopId) return s.name;
        }
      }
    }
    return x.placeName;
  }

  static String subtitle(Trip trip, Rd22Draft x, List<Rd22Member> members, {bool many = true}) {
    if (many && x.payer < members.length) {
      final name = members[x.payer].name;
      return Rd22Split.sharedWithOthers(x)
          ? L10n.rd22PaidSplit(name, x.shared.length)
          : L10n.rd22Paid(name, '');
    }
    final place = placeOf(trip, x);
    if (place.isNotEmpty) return place;
    return x.group == null ? L10n.expense : L10n.expenseCategories[x.group!];
  }

  static String displayNote(Trip trip, Rd22Draft x) {
    final note = x.note.trim();
    if (note.isNotEmpty) return note;
    return x.group == null ? L10n.expense : L10n.expenseCategories[x.group!];
  }

  static double progress(int spent, int? budget) {
    if (budget == null || budget <= 0) return 0;
    return spent / budget;
  }

  static String status(int spent, int? budget, {bool ended = false}) {
    if (budget == null || budget <= 0) return '';
    final p = spent / budget;
    if (p > 1) return 'over';
    if (p >= 0.8 && !ended) return 'warn';
    return '';
  }
}

abstract final class Rd22Catalog {
  static final List<Rd54Bill> bills = [
    Rd54Bill(
      seller: 'HẢI SẢN CÔ BA',
      date: DateTime(2026, 12, 12),
      lines: const [
        Rd54BillLine('Nghêu hấp sả', 85000),
        Rd54BillLine('Mực nướng', 160000),
        Rd54BillLine('Cơm chiên', 70000),
        Rd54BillLine('Nước suối', 30000),
      ],
      amount: 345000,
      group: 0,
      title: 'Hải sản Cô Ba',
    ),
    Rd54Bill(
      seller: 'TAXI SÔNG HÀN',
      date: DateTime(2026, 12, 13),
      lines: const [Rd54BillLine('Cước 6,1 km', 92000)],
      amount: 92000,
      group: 1,
      title: 'Taxi Sông Hàn',
    ),
    Rd54Bill(
      seller: 'QUÀ CHỢ HÀN',
      date: DateTime(2026, 12, 13),
      lines: const [
        Rd54BillLine('Bánh dừa nướng', null),
        Rd54BillLine('Rong biển', null),
      ],
      amount: null,
      group: 4,
      title: 'Quà chợ Hàn',
    ),
  ];

  static const List<Object> shots = [0, 1, 2, 'miquang', 'danang'];

  static int get shotCount => shots.length;

  static Rd54ScanResult? scanOf(int image) {
    if (image < 1 || image > shots.length) return null;
    final shot = shots[image - 1];
    if (shot is! int) return null;
    final bill = bills[shot];
    return Rd54ScanResult(
      image: image,
      seller: bill.seller,
      date: bill.date,
      amount: bill.amount,
      group: bill.group,
      title: bill.title,
    );
  }

  static bool isBill(int image) => scanOf(image) != null;

  static String photoKey(int image) {
    if (image < 1 || image > shots.length) return 'palms';
    final shot = shots[image - 1];
    return shot is String ? shot : 'palms';
  }
}

abstract final class Rd54Fill {
  static void apply({
    required Rd22Draft draft,
    required Trip trip,
    required int image,
  }) {
    final scan = Rd22Catalog.scanOf(image);
    if (scan == null) return;
    final previous = draft.scan;
    final day = DateUtils.dateOnly(scan.date).difference(DateUtils.dateOnly(trip.start)).inDays;
    if (draft.amount == 0) draft.amount = scan.amount ?? 0;
    if (draft.note.isEmpty || draft.note == previous?.title) {
      draft.note = scan.title ?? scan.seller;
    }
    if (draft.group == null || draft.group == previous?.group) {
      draft.group = scan.group;
    }
    if (day >= 0 && day < trip.days.length) draft.day = day;
    draft.image = image;
    draft.scan = scan;
  }
}
