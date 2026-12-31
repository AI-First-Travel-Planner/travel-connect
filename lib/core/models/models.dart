/// Mô hình dữ liệu dùng chung giữa các feature (điểm đến, bản nháp chuyến, lịch trình).
/// Prototype: `man-31.js`, `man-62.js`, `man-63.js`, `man-11.js`.
library;

import '../map/map_types.dart';
import '../shared/stay_choices/domain/stay_choices.dart';
import '../shared/trip_cost/domain/cost_estimate.dart';

/// Ảnh điểm đến từ máy chủ (`Photo`, trip-api v0.5 §3.1), đã qua luật kiểm ở mapper nên luôn ghi công được.
/// [url] là URL ký: chỉ giữ trong bộ nhớ, không ghi nhật ký.
class DestinationPhoto {
  const DestinationPhoto({
    required this.url,
    required this.width,
    required this.height,
    required this.author,
    this.license,
    this.licenseUrl,
    this.sourceUrl,
  });

  final Uri url;
  final int width;
  final int height;
  final String author;
  final String? license;
  final Uri? licenseUrl;
  final Uri? sourceUrl;
}

/// Một nơi chọn được: tên, tỉnh thành, toạ độ (có thể thiếu).
class Destination {
  const Destination({
    this.id,
    this.code,
    required this.name,
    required this.province,
    this.lat,
    this.lng,
    this.photos = const [],
    this.coverPhoto,
  });

  /// `id` của danh mục máy chủ (`GET /trip/destinations`, TASK-020). Null với nơi lấy từ danh sách trong app
  /// hoặc từ câu kể ở RD-01.
  final String? id;

  /// Khoá kỹ thuật của máy chủ (`ha_noi`…); chỉ giữ lại, app không dùng cho logic.
  final String? code;
  final String name;

  /// Tỉnh thành. Contract không có field này nên nơi từ máy chủ để chuỗi rỗng.
  final String province;
  final double? lat;
  final double? lng;

  /// Ảnh ngang, ảnh đại diện đứng đầu; rỗng khi máy chủ chưa có hoặc nơi không đọc từ danh mục.
  final List<DestinationPhoto> photos;

  /// Ảnh vuông nhỏ của `photos[0]`, dùng ở danh sách.
  final DestinationPhoto? coverPhoto;

  bool get hasCoords => lat != null && lng != null;

  /// Cả hai có `id` thì so `id`; còn lại so tên như trước, để nháp từ RD-01 (không có `id`) vẫn khớp nơi máy chủ.
  @override
  bool operator ==(Object other) {
    if (other is! Destination) return false;
    if (id != null && other.id != null) return id == other.id;
    return name == other.name;
  }

  /// Hằng số: hai nơi cùng `id` khác tên bằng nhau, một nơi thiếu `id` cùng tên cũng bằng, nên không có trường
  /// nào băm được mà giữ đúng luật `==`. Danh sách nơi nhỏ (≤5 đã chọn, danh mục vài chục) nên không ảnh hưởng.
  @override
  int get hashCode => 0;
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
    String? budget,
  }) {
    final lower = prompt.toLowerCase();
    final found = <(int, Destination)>[];
    for (final d in _knownPlaces) {
      final spoken = _spokenNames[d.name];
      final at = spoken == null ? _firstWord(lower, d.name) : _firstDestinationMention(lower, spoken);
      if (at >= 0) found.add((at, d));
    }
    found.sort((a, b) => a.$1.compareTo(b.$1));
    return TripDraft(
      destinations: found.map((x) => x.$2).toList(),
      hintDays: hintDays,
      people: people,
    );
  }

  /// Cách gọi trong câu kể của nơi máy chủ đặt tên khác; khoá là tên đúng như danh mục máy chủ (BUG-025).
  /// Chỉ khớp trọn từ. "Thành phố Hồ Chí Minh" khớp qua "Hồ Chí Minh". Không nhận "HCM" đứng một mình vì còn là
  /// viết tắt tên người ("đường HCM", "lăng HCM").
  static const _spokenNames = {
    'TP.HCM': ['TP.HCM', 'TP. HCM', 'TP HCM', 'TPHCM', 'Hồ Chí Minh', 'Sài Gòn'],
  };

  /// Vị trí đầu tiên trong [lower] có một tên của [names] đứng trọn từ và được nhắc như nơi đến; không có thì -1.
  /// Bỏ qua lần nhắc ngay sau "từ" (nơi xuất phát), "lăng", "đường", "khách sạn", "bảo tàng" (tên địa danh khác),
  /// "bác", "chủ tịch" (tên người).
  /// Tiền tố "thành phố", "TP." thuộc về lần nhắc, để "từ TP. Hồ Chí Minh" cũng bị bỏ qua.
  /// `\b` chỉ hiểu chữ ASCII nên chặn hai đầu bằng lớp chữ và số Unicode.
  static int _firstDestinationMention(String lower, List<String> names) {
    const letter = r'[\p{L}\p{M}\p{N}]';
    final any = names.map((name) => RegExp.escape(name.toLowerCase())).join('|');
    final mentions = RegExp('(?<!$letter)(?:(?:thành phố|tp\\.?)\\s*)?(?:$any)(?!$letter)', unicode: true);
    final notGoing = RegExp('(?<!$letter)(?:từ|lăng|đường|khách\\s+sạn|bác|chủ\\s+tịch|bảo\\s+tàng)\\s+\$', unicode: true);
    for (final mention in mentions.allMatches(lower)) {
      if (!notGoing.hasMatch(lower.substring(0, mention.start))) return mention.start;
    }
    return -1;
  }

  /// Vị trí đầu tiên [name] đứng trọn từ trong [lower], không có thì -1: "thuế" không phải Huế (BUG-048).
  static int _firstWord(String lower, String name) {
    const letter = r'[\p{L}\p{M}\p{N}]';
    return lower.indexOf(RegExp('(?<!$letter)${RegExp.escape(name.toLowerCase())}(?!$letter)', unicode: true));
  }

  static const _knownPlaces = <Destination>[
    Destination(name: 'Đà Nẵng', province: 'Đà Nẵng'),
    Destination(name: 'Hội An', province: 'Đà Nẵng'),
    Destination(name: 'Huế', province: 'Huế'),
    Destination(name: 'Đà Lạt', province: 'Lâm Đồng'),
    Destination(name: 'Nha Trang', province: 'Khánh Hoà'),
    Destination(name: 'Hà Nội', province: 'Hà Nội'),
    Destination(name: 'Vũng Tàu', province: 'TP. Hồ Chí Minh'),
    Destination(name: 'TP.HCM', province: 'TP. Hồ Chí Minh'),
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

/// Phương tiện của chặng tới một nơi: tám phương tiện của PRD FR-LT-31. Đặt ở `core` vì [Stop] không được
/// import `TransportMode` của feature lịch trình (rule 03 luật 3).
enum StopTravel { walking, motorbike, taxi, car, coach, train, ferry, plane }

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
    this.activityId,
    this.placeId,
    this.legMeters,
    this.legMode,
    this.position,
  });

  final int id;

  /// `Activity.id` (UUID) khi nơi đọc từ lịch đã lưu trên máy chủ: mở RD-57 bằng id này (TASK-051).
  final String? activityId;

  /// `Place.id` của nơi có trong kho địa điểm, ở phương án đang xem: chạm thẻ mở RD-06. `null` là nơi tự thêm hoặc không rõ (BUG-051).
  final String? placeId;
  String name;
  int time;
  int length;
  StopKind kind;
  String address;
  bool pinned;
  bool mine;
  String? note;
  int? entryFee;

  /// Quãng đường của chặng `intracity` tới nơi này (`Leg.distance`); `null` là chưa biết hoặc không có chặng.
  final int? legMeters;

  /// Phương tiện của chặng đó; `null` là chưa chọn.
  final StopTravel? legMode;

  /// `Place.coordinates`; `null` là chưa định vị được.
  final MapLatLng? position;
}

/// Một ngày của lịch trình.
class PlanDay {
  PlanDay({required this.date, required this.stops, this.dining = const [], this.lodging, this.destinationId});

  final DateTime date;
  final List<Stop> stops;

  /// Quán ăn gợi ý của ngày (TASK-096); rỗng thì không có mục "Ăn uống trong ngày".
  final List<StayChoice> dining;

  /// Chỗ ở gợi ý cho đêm của ngày: `null` là không có dòng "Đêm" (ngày cuối), rỗng là chưa xác định.
  final List<StayChoice>? lodging;

  /// Điểm đến của ngày trên máy chủ; `null` với ngày thêm trong app.
  final String? destinationId;
}

enum PlanViolationType { outsideOpeningHours, timeOverlap, unknown }

/// Một chỗ chưa đúng yêu cầu của phương án thay thế (`violations[]`, AC-AI-20.7).
class PlanViolation {
  const PlanViolation({required this.type, this.dayIndex, this.placeName});

  final PlanViolationType type;

  /// Ngày (1 = ngày đi) và tên nơi của hoạt động vi phạm; `null` khi không tìm thấy `activityId`.
  final int? dayIndex;
  final String? placeName;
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
    this.serverId,
    this.jobId,
    this.rank,
    this.isAlternative = false,
    this.violations = const [],
    this.overBudgetVnd,
    this.travelerCountAssumed = false,
    this.excludesIntercity = false,
    this.incomplete = false,
    this.costEstimate,
  });

  final String name;
  final String summary;
  final int estimatedCost;
  final String who;
  final List<PlanDay> days;
  final bool overBudget;
  final List<String> missing;

  /// Các field dưới lấy từ máy chủ (TASK-022, `itinerary-api.md` §3.2, §3.8).
  final String? serverId;
  final String? jobId;
  final int? rank;

  /// `kind = alternative`: không có lịch đúng hết yêu cầu (AC-AI-20.7).
  final bool isAlternative;
  final List<PlanViolation> violations;

  /// Số tiền vượt ngân sách; `null` khi không biết.
  final int? overBudgetVnd;

  /// "Tạm tính 1 người" (MASTER bảng nhãn).
  final bool travelerCountAssumed;

  /// "Chưa gồm chi phí di chuyển liên tỉnh".
  final bool excludesIntercity;

  /// "Ước tính chưa đủ".
  final bool incomplete;

  /// Chi phí chi tiết theo nhóm cho RD-64 của phương án (TASK-097); `null` với phương án không đến từ máy chủ.
  /// Là số lúc tạo phương án, không tính lại sau khi chọn.
  final CostEstimate? costEstimate;

  int get activityCount => days.fold(0, (total, day) => total + day.stops.length);

  List<String> get preview => days
      .take(3)
      .map((day) => day.stops.map((stop) => stop.name).join(', '))
      .toList();
}

/// Chuyến đã lưu.
class Trip {
  Trip({
    required this.id,
    required this.destinations,
    required this.start,
    required this.end,
    this.budget,
    this.people,
    this.planName,
    List<PlanDay>? days,
  }) : days = days ?? [];

  final int id;
  final List<Destination> destinations;
  final DateTime start;
  final DateTime end;
  int? budget;
  int? people;
  String? planName;

  final List<PlanDay> days;

  /// Tên điểm đến theo `id` của máy chủ; nơi không có `id` thì không có ở đây.
  Map<String, String> get cityNames => {for (final d in destinations) ?d.id: d.name};

  bool get hasPlan => days.isNotEmpty;
  bool get idle => !hasPlan;

  String get title => destinations.isEmpty
      ? 'Chuyến mới'
      : destinations.take(2).map((d) => d.name).join(', ') +
          (destinations.length > 2 ? ' và ${destinations.length - 2} nơi' : '');

  int get dayCount => end.difference(start).inDays + 1;
}
