import '../../../models/models.dart';

/// Một điểm đến của [PartialTrip]. [id] `null` khi tên đọc từ câu người dùng, chưa tra danh mục máy chủ.
typedef PartialDestination = ({String? id, String name});

/// Phần thông tin chuyến đã có ở cuộc hỏi chung, có thể chưa đủ (TASK-211). Chỉ để điền sẵn RD-31.
class PartialTrip {
  const PartialTrip({
    this.destinations = const [],
    this.startDate,
    this.endDate,
    this.budgetVnd,
    this.departureTime,
    this.returnTime,
    this.travelerCount,
    this.interests = const [],
    this.preferredTransport,
    this.intercityTransport,
  });

  /// Nơi đến và số người trong các câu người dùng đã nói, cũ trước mới sau. Mỗi phần lấy ở câu gần nhất có nhắc
  /// (TASK-211 §6 luật 2).
  factory PartialTrip.fromWords(List<String> messages) {
    final newestFirst = messages.reversed;
    return PartialTrip(
      destinations: newestFirst.map(_placesIn).where((places) => places.isNotEmpty).firstOrNull ?? const [],
      travelerCount: newestFirst.map(_peopleIn).nonNulls.firstOrNull,
    );
  }

  static const maxTravelers = 20;
  static const maxDestinations = 5;

  /// Theo thứ tự đi; rỗng khi chưa biết.
  final List<PartialDestination> destinations;

  /// Hai ngày cùng có hoặc cùng trống.
  final DateTime? startDate;
  final DateTime? endDate;
  final int? budgetVnd;

  /// Số phút trong ngày.
  final int? departureTime;
  final int? returnTime;
  final int? travelerCount;

  /// Mã `Interest`, `TransportMode` của contract; nơi nhận tự bỏ mã lạ.
  final List<String> interests;
  final String? preferredTransport;
  final String? intercityTransport;

  /// Tối đa [maxDestinations] nơi, theo thứ tự nhắc.
  static List<PartialDestination> _placesIn(String message) => [
    for (final name in {
      for (final d in TripDraft.fromPrompt(prompt: message).destinations) d.name,
    }.take(maxDestinations))
      (id: null, name: name),
  ];

  /// Số đứng trọn: không lấy phần đuôi của "45", "1.005".
  static final _people = RegExp(r'(?<!\d)(?<!\d[.,])(\d{1,3})\s*người|một mình', caseSensitive: false);

  /// Số tiền đứng ngay trước "1 người" là giá theo đầu người: "3 triệu 1 người", "3tr5 1 người", "500.000 VNĐ/1 người".
  /// Phải có chữ số, để "Lâm Đồng 1 người" vẫn là một người.
  static final _priceBefore = RegExp(
    r'(?:\d\s*(?:triệu|tr|nghìn|ngàn|k|đồng|đ|vnđ|vnd)(?:\d+|\s*rưỡi)?(?:\s*(?:đồng|đ|vnđ|vnd))?\s*/?|\d{3}\s*/)\s*$',
    caseSensitive: false,
  );

  static int? _peopleIn(String message) => _people
      .allMatches(message)
      .where((m) => m[1] != '1' || !_priceBefore.hasMatch(message.substring(0, m.start)))
      .map((m) => m[1] == null ? 1 : int.parse(m[1]!))
      .where((count) => count >= 1 && count <= maxTravelers)
      .lastOrNull;
}
