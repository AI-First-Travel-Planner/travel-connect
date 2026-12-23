import '../../../core/l10n/strings.dart';

/// Dữ liệu minh hoạ cho trợ lý La Cà (RD-28). Không gọi mạng, không sửa
/// lịch trình thật; Giai đoạn 2 mới nối vào máy chủ.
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

  /// Câu trả lời cho câu vừa gõ. [trip] là tên chuyến đang nói tới, null là hỏi chung.
  static AssistantReply reply(String text, {String? trip}) {
    final q = text.toLowerCase().trim();
    bool has(List<String> words) => words.any(q.contains);

    final plan = RegExp(r'^(.+?)\s+(\d+) ngày$').firstMatch(text.trim());
    if (plan != null) {
      final place = plan.group(1)!;
      final days = int.parse(plan.group(2)!);
      return AssistantReply(
        say: L10n.askPlanFor(place, days),
        cards: [(place, _coverOf(place), L10n.askPlanTrip(place, days))],
        ask: [('$place 3 ngày', false), ('$place 2 ngày', false)],
      );
    }

    if (trip != null) {
      if (has(['chi phí', 'ngân sách', 'bao nhiêu tiền'])) {
        return const AssistantReply(say: 'Chi phí từng chuyến nằm ở tab Chi tiêu của lịch trình.', go: L10n.askTripCost);
      }
      if (has(['muộn', 'trễ'])) {
        return const AssistantReply(
          say: 'Dời ngày 2 muộn hơn 1 giờ nhé?',
          proposal: [
            ('Ngày 2', 'Bắt đầu 08:00', 'Bắt đầu 09:00'),
            ('Phố cổ', '09:00', '10:00'),
          ],
          cost: 0,
        );
      }
      if (has(['sớm'])) {
        return const AssistantReply(
          say: 'Dời ngày 2 sớm hơn 1 giờ nhé?',
          proposal: [
            ('Ngày 2', 'Bắt đầu 08:00', 'Bắt đầu 07:00'),
            ('Phố cổ', '09:00', '08:00'),
          ],
          cost: 0,
        );
      }
      if (has(['ăn trưa', 'ăn tối', 'quán', 'món'])) {
        final dinner = has(['tối']);
        return AssistantReply(
          say: 'Đổi sang Cơm gà Bà Lành nhé?',
          proposal: [
            (dinner ? 'Bữa tối' : 'Bữa trưa', 'Cao lầu Cô Sáu', 'Cơm gà Bà Lành'),
          ],
          cost: 10000,
        );
      }
      if (has(['nhẹ', 'thoải mái', 'đỡ mệt', 'thong thả', 'ít nơi'])) {
        return const AssistantReply(
          say: 'Để ngày 2 thong thả hơn, mình chuyển Phố cổ sang mục dự phòng nhé?',
          proposal: [
            ('Phố cổ', 'Ngày 2, 09:00', 'Để dự phòng'),
          ],
        );
      }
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

class AssistantReply {
  const AssistantReply({
    required this.say,
    this.ask = const [],
    this.cards = const [],
    this.proposal = const [],
    this.note,
    this.go,
    this.cost,
  });

  final String say;
  final List<(String, bool)> ask;
  final List<(String, String, String)> cards;
  final List<(String, String?, String)> proposal;
  final String? note;
  final String? go;
  final int? cost;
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
        cost = null;

  AssistantMessage.la({
    required this.say,
    this.ask = const [],
    this.cards = const [],
    this.proposal = const [],
    this.note,
    this.go,
    this.cost,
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

  bool get isMe => say == null;
  bool get hasProposal => proposal.isNotEmpty;
}
