import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';

/// Dữ liệu minh hoạ cho trợ lý La Cà (RD-28). Không gọi mạng; đề xuất sửa
/// lịch chỉ đổi chuyến người dùng đồng ý, trên state cục bộ của phiên chạy.
class AssistantData {
  AssistantData._();

  static const maxTurns = 20;

  static const photoPicks = [
    ('haidang', 'Hải đăng', 'Vũng Tàu'),
    ('hoianst', 'Phố cổ', 'Hội An'),
    ('sontra', 'Bán đảo Sơn Trà', 'Đà Nẵng'),
    ('tuongchua', 'Tượng Chúa Kitô', 'Vũng Tàu'),
    ('cham', 'Bảo tàng Chăm', 'Đà Nẵng'),
  ];

  static const startsHome = [
    (L10n.askStartWeekend, false),
    (L10n.askStartSea, false),
    (L10n.askStartPhoto, true),
  ];

  static const startsTrip = [
    (L10n.askStartLate, false),
    (L10n.askStartEat, false),
    (L10n.askStartLight, false),
  ];

  static const _goAny = [
    ('Đà Lạt', 'dalat', 'Se lạnh, hợp cà phê và đi bộ'),
    ('Vũng Tàu', 'vungtau', 'Biển gần, hợp đi cuối tuần'),
    ('Hà Nội', 'hanoi', 'Trời lạnh, nhiều món nóng'),
  ];

  static const _goSea = [
    ('Vũng Tàu', 'vungtau', 'Biển gần, hợp đi cuối tuần'),
    ('Hà Tiên', 'hatien', 'Biển êm, ít đông'),
  ];

  static const _goCool = [
    ('Đà Lạt', 'dalat', 'Mát quanh năm, nhiều rừng thông'),
    ('Hà Nội', 'hanoi', 'Đang mùa đông, hợp dạo phố cổ'),
  ];

  /// Món khác để đổi bữa ăn, chọn theo tên đang có.
  static const _otherEats = ['Cơm gà Bà Lành', 'Mì Quảng Chú Năm', 'Chè Hẻm', 'Bánh khọt Dì Tư'];

  /// Câu trả lời cho câu vừa gõ. [trip] là tên chuyến đang nói tới, null là hỏi
  /// chung; [plan] là chuyến thật để đề xuất sửa lịch trên đúng dữ liệu của nó.
  static AssistantReply reply(String text, {String? trip, Trip? plan}) {
    final q = text.toLowerCase().trim();
    bool has(List<String> words) => words.any(q.contains);

    final planMatch = RegExp(r'^(.+?)\s+(\d+) ngày$').firstMatch(text.trim());
    if (planMatch != null) {
      final place = planMatch.group(1)!;
      final days = int.parse(planMatch.group(2)!);
      return AssistantReply(
        say: L10n.askPlanFor(place, days),
        cards: [(place, _coverOf(place), L10n.askPlanTrip(place, days))],
        ask: [('$place 3 ngày', false), ('$place 2 ngày', false)],
      );
    }

    if (trip != null) {
      if (has(['chi phí', 'ngân sách', 'bao nhiêu tiền'])) {
        return const AssistantReply(say: L10n.askTripCostBody, go: L10n.askTripCost);
      }
      if (has(['muộn', 'trễ'])) return _shift(plan, 60, later: true);
      if (has(['sớm'])) return _shift(plan, -60, later: false);
      if (has(['ăn trưa', 'ăn tối', 'quán', 'món'])) return _swapEat(plan, dinner: has(['tối']));
      if (has(['nhẹ', 'thoải mái', 'đỡ mệt', 'thong thả', 'ít nơi'])) return _drop(plan);
    }

    final like = const ['Ăn chay', 'Không ăn cay', 'Đi chậm', 'Hay dậy muộn'].where((x) => q.contains(x.toLowerCase())).firstOrNull;
    if (like != null) return AssistantReply(say: L10n.askRememberOff, note: like);

    if (has(['biển'])) {
      return const AssistantReply(
        say: L10n.askSeaIntro,
        cards: _goSea,
        ask: [('Vũng Tàu 3 ngày', false), ('Hà Tiên 2 ngày', false)],
      );
    }
    if (has(['lạnh', 'se lạnh', 'mát', 'núi'])) {
      return const AssistantReply(
        say: L10n.askCoolIntro,
        cards: _goCool,
        ask: [('Đà Lạt 3 ngày', false), ('Hà Nội 3 ngày', false)],
      );
    }
    if (has(['đi đâu', 'gợi ý', 'nơi nào', 'chỗ nào', 'cuối tuần', 'nên đi'])) {
      return const AssistantReply(
        say: L10n.askAnyIntro,
        cards: _goAny,
        ask: [('Đà Lạt 3 ngày', false), ('Vũng Tàu 3 ngày', false)],
      );
    }

    return AssistantReply(
      say: trip != null ? L10n.askNoChange : L10n.askNoIdea,
      ask: trip != null ? startsTrip : startsHome.take(2).toList(),
    );
  }

  /// Ngày thứ [index] của chuyến, kẹp trong số ngày đang có.
  static int _dayIndex(Trip? plan, int index) {
    if (plan == null || plan.days.isEmpty) return 0;
    return index.clamp(0, plan.days.length - 1);
  }

  static AssistantReply _shift(Trip? plan, int minutes, {required bool later}) {
    if (plan == null || plan.days.isEmpty) {
      return AssistantReply(
        say: later ? L10n.askShiftLater(long(minutes.abs())) : L10n.askShiftEarlier(long(minutes.abs())),
        proposal: const [('Ngày 2', '08:00', '09:00')],
        cost: 0,
      );
    }
    final day = _dayIndex(plan, 1);
    final stops = plan.days[day].stops.where((s) => !s.pinned).toList();
    if (stops.isEmpty) {
      return const AssistantReply(say: L10n.askNoChange);
    }
    final pinned = plan.days[day].stops.where((s) => s.pinned).map((s) => s.name).toList();
    final edit = PlanEdit.shiftDay(
      day: day,
      minutes: minutes,
      beforeTimes: {for (final s in stops) s.id: s.time},
    );
    return AssistantReply(
      say: (later ? L10n.askShiftLater(long(minutes.abs())) : L10n.askShiftEarlier(long(minutes.abs()))) +
          (pinned.isEmpty ? '' : ' ${pinned.join(', ')} ${L10n.askPinnedKeep}'),
      proposal: [for (final s in stops) (s.name, clock(s.time), clock(s.time + minutes))],
      cost: 0,
      edit: edit,
    );
  }

  static AssistantReply _swapEat(Trip? plan, {required bool dinner}) {
    if (plan == null || plan.days.isEmpty) {
      return const AssistantReply(
        say: 'Đổi sang Cơm gà Bà Lành nhé?',
        proposal: [('Bữa trưa', 'Cao lầu Cô Sáu', 'Cơm gà Bà Lành')],
        cost: 10000,
      );
    }
    final day = _dayIndex(plan, 0);
    final eats = plan.days[day].stops.where((s) => s.kind == StopKind.eat && !s.pinned).toList();
    final stop = dinner ? eats.lastOrNull : eats.firstOrNull;
    if (stop == null) return const AssistantReply(say: L10n.askNoChange);
    final next = _otherEats.firstWhere((x) => x != stop.name, orElse: () => _otherEats.first);
    return AssistantReply(
      say: L10n.askSwapEat(next),
      proposal: [(dinner ? L10n.askDinner : L10n.askLunch, stop.name, next)],
      cost: 10000,
      edit: PlanEdit.swapEat(stopId: stop.id, newName: next),
    );
  }

  static AssistantReply _drop(Trip? plan) {
    if (plan == null || plan.days.isEmpty) {
      return const AssistantReply(
        say: 'Để ngày 2 thong thả hơn, mình bỏ bớt một nơi nhé?',
        proposal: [('Phố cổ', 'Ngày 2, 09:00', 'Bỏ')],
      );
    }
    final day = _dayIndex(plan, 1);
    final stops = plan.days[day].stops.where((s) => !s.pinned).toList();
    if (stops.isEmpty) return const AssistantReply(say: L10n.askNoChange);
    final stop = stops.last;
    return AssistantReply(
      say: L10n.askDropForLighter(stop.name),
      proposal: [(stop.name, 'Ngày ${day + 1}, ${clock(stop.time)}', L10n.askDrop)],
      edit: PlanEdit.dropStop(stopId: stop.id),
    );
  }

  static AssistantReply photoReply(int index) {
    final pick = photoPicks[index.clamp(0, photoPicks.length - 1)];
    return AssistantReply(
      say: 'Trông giống ${pick.$2} ở ${pick.$3}. ${L10n.askPhotoGuess}',
      cards: [(pick.$3, _coverOf(pick.$3), L10n.askHasPlace(pick.$2))],
      ask: [('Thêm ${pick.$2} vào ngày 1', false)],
    );
  }

  static String _coverOf(String place) => switch (place) {
        'Đà Lạt' => 'dalat',
        'Vũng Tàu' => 'vungtau',
        'Hà Nội' => 'hanoi',
        'Hà Tiên' => 'hatien',
        'Hội An' => 'hoianst',
        'Đà Nẵng' => 'danang',
        _ => 'palms',
      };
}

/// Loại sửa lịch mà trợ lý đề xuất (RD-28f).
enum PlanEditKind { shiftDay, swapEat, dropStop }

/// Một thay đổi cụ thể trên chuyến: dời giờ cả ngày, đổi quán, bỏ một nơi.
/// [matches] kiểm lịch còn đúng như lúc đề xuất trước khi áp dụng.
class PlanEdit {
  PlanEdit({
    required this.kind,
    this.day = 0,
    this.minutes = 0,
    this.stopId,
    this.newName,
    Map<int, int> beforeTimes = const {},
  }) : beforeTimes = Map.of(beforeTimes);

  PlanEdit.shiftDay({required this.day, required this.minutes, required Map<int, int> beforeTimes})
      : kind = PlanEditKind.shiftDay,
        stopId = null,
        newName = null,
        beforeTimes = Map.of(beforeTimes);

  PlanEdit.swapEat({required int this.stopId, required String this.newName})
      : kind = PlanEditKind.swapEat,
        day = 0,
        minutes = 0,
        beforeTimes = const {};

  PlanEdit.dropStop({required int this.stopId})
      : kind = PlanEditKind.dropStop,
        day = 0,
        minutes = 0,
        newName = null,
        beforeTimes = const {};

  final PlanEditKind kind;
  final int day;
  final int minutes;
  final int? stopId;
  final String? newName;
  final Map<int, int> beforeTimes;

  Stop? _find(Trip trip, int id) {
    for (final d in trip.days) {
      for (final s in d.stops) {
        if (s.id == id) return s;
      }
    }
    return null;
  }

  /// Lịch trình còn đúng như lúc đề xuất không.
  bool matches(Trip trip) {
    switch (kind) {
      case PlanEditKind.shiftDay:
        if (day >= trip.days.length) return false;
        for (final e in beforeTimes.entries) {
          final s = trip.days[day].stops.where((x) => x.id == e.key).firstOrNull;
          if (s == null || s.time != e.value) return false;
        }
        return beforeTimes.isNotEmpty;
      case PlanEditKind.swapEat:
      case PlanEditKind.dropStop:
        return stopId != null && _find(trip, stopId!) != null;
    }
  }

  /// Áp dụng lên đúng chuyến này; trả về false khi không đổi được gì.
  bool apply(Trip trip) {
    if (!matches(trip)) return false;
    switch (kind) {
      case PlanEditKind.shiftDay:
        final stops = trip.days[day].stops;
        final moved = stops.where((s) => !s.pinned).toList();
        if (moved.any((s) => s.time + minutes < 300 || s.time + minutes > 1380)) return false;
        for (final s in moved) {
          s.time += minutes;
        }
        stops.sort((a, b) => a.time.compareTo(b.time));
        return true;
      case PlanEditKind.swapEat:
        final s = _find(trip, stopId!);
        if (s == null || newName == null) return false;
        s.name = newName!;
        return true;
      case PlanEditKind.dropStop:
        for (final d in trip.days) {
          final at = d.stops.indexWhere((x) => x.id == stopId);
          if (at >= 0) {
            d.stops.removeAt(at);
            return true;
          }
        }
        return false;
    }
  }
}

class AssistantReply {
  const AssistantReply({
    required this.say,
    this.ask = const [],
    this.cards = const [],
    this.proposal = const [],
    this.note,
    this.go,
    this.cost,
    this.edit,
  });

  final String say;
  final List<(String, bool)> ask;
  final List<(String, String, String)> cards;
  final List<(String, String?, String)> proposal;
  final String? note;
  final String? go;
  final int? cost;
  final PlanEdit? edit;
}

enum ProposalState { pending, ok, no }

class AssistantMessage {
  AssistantMessage.me({required this.me, this.pic})
      : say = null,
        ask = const [],
        cards = const [],
        proposal = const [],
        state = ProposalState.pending,
        note = null,
        go = null,
        cost = null,
        edit = null;

  AssistantMessage.la({
    required this.say,
    this.ask = const [],
    this.cards = const [],
    this.proposal = const [],
    this.note,
    this.go,
    this.cost,
    this.edit,
  })  : me = null,
        pic = null,
        state = ProposalState.pending;

  final String? me;
  final String? pic;
  final String? say;
  final List<(String, bool)> ask;
  final List<(String, String, String)> cards;
  final List<(String, String?, String)> proposal;
  ProposalState state;
  String? note;
  final String? go;
  final int? cost;
  PlanEdit? edit;

  bool get isMe => say == null;
  bool get hasProposal => proposal.isNotEmpty;
}

/// Một cuộc trò chuyện với La Cà trong phiên chạy. [tripId] null là hỏi chung;
/// mỗi cuộc gắn một chuyến nên nội dung các chuyến không trộn vào nhau.
class AssistantChat {
  AssistantChat({required this.tripId, this.tripTitle = ''});

  final int? tripId;
  String tripTitle;
  final List<AssistantMessage> messages = [];

  bool get isEmpty => messages.isEmpty;

  String get title {
    for (final m in messages) {
      final text = (m.me ?? '').trim();
      if (text.isNotEmpty) return text;
      if (m.pic != null) return L10n.askSent;
    }
    return L10n.askNewChat;
  }
}
