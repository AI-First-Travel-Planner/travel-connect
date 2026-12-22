/// Dữ liệu tạo chuyến gửi `POST /trip/trips` (trip-api v0.2 §3.2) và chuyến vừa tạo (§3.4, chỉ phần app dùng).
library;

/// Mã `Interest` (account-api §3.3) theo đúng thứ tự `TravelOptions.likes`.
const interestCodes = [
  'food',
  'nature',
  'beach',
  'culture_history',
  'shopping',
  'entertainment',
  'photography',
  'relaxation',
];

/// Mã `TransportMode` nhóm "Đi trong thành phố", theo thứ tự `TravelOptions.moveNear`.
const nearTransportCodes = ['walking', 'motorbike', 'taxi_ride_hailing', 'private_car'];

/// Mã `TransportMode` nhóm "Đi giữa các thành phố", theo thứ tự `TravelOptions.moveFar` (BRULE-ATP-32).
const farTransportCodes = ['plane', 'train', 'coach', 'private_car'];

/// `TripInput` §3.2. Ngày dạng `YYYY-MM-DD`; trường tuỳ chọn trống là `null`, không bao giờ là mảng rỗng.
/// So sánh theo giá trị: bộ gửi dùng để biết người dùng có sửa form sau lần gửi lỗi hay không (giữ hay đổi key).
class TripInput {
  const TripInput({
    required this.destinationIds,
    required this.startDate,
    required this.endDate,
    required this.budgetVnd,
    this.departureTime,
    this.returnTime,
    this.travelerCount,
    this.interests,
    this.preferredTransport,
    this.intercityTransport,
  });

  final List<String> destinationIds;
  final String startDate;
  final String endDate;
  final int budgetVnd;
  final String? departureTime;
  final String? returnTime;
  final int? travelerCount;
  final List<String>? interests;
  final String? preferredTransport;
  final String? intercityTransport;

  @override
  bool operator ==(Object other) =>
      other is TripInput &&
      _sameList(destinationIds, other.destinationIds) &&
      startDate == other.startDate &&
      endDate == other.endDate &&
      budgetVnd == other.budgetVnd &&
      departureTime == other.departureTime &&
      returnTime == other.returnTime &&
      travelerCount == other.travelerCount &&
      _sameList(interests, other.interests) &&
      preferredTransport == other.preferredTransport &&
      intercityTransport == other.intercityTransport;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(destinationIds),
    startDate,
    endDate,
    budgetVnd,
    departureTime,
    returnTime,
    travelerCount,
    interests == null ? null : Object.hashAll(interests!),
    preferredTransport,
    intercityTransport,
  );
}

bool _sameList(List<String>? a, List<String>? b) {
  if (a == null || b == null) return a == b;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Chuyến vừa tạo: `id` cho màn chờ AI (TASK-021 tạo lượt AI), `version` giữ cho TASK-026.
class CreatedTrip {
  const CreatedTrip({required this.id, required this.version});

  final String id;
  final int version;
}

/// Kết quả đổi nháp: đủ để gửi, hoặc có nơi không có trong danh mục máy chủ (không gửi request).
sealed class TripInputResult {
  const TripInputResult();
}

final class TripInputReady extends TripInputResult {
  const TripInputReady(this.input);

  final TripInput input;
}

final class TripInputUnsupported extends TripInputResult {
  const TripInputUnsupported(this.names);

  /// Tên các nơi không khớp danh mục, theo thứ tự nháp.
  final List<String> names;
}
