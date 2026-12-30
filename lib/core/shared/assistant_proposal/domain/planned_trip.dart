/// Một điểm đến của [PlannedTrip], đúng id danh mục máy chủ.
typedef PlannedDestination = ({String id, String name});

/// Thông tin chuyến La Cà đã gom đủ qua chat (assistant-api §3.8, TASK-210). Chỉ để điền sẵn RD-31, chưa phải chuyến.
class PlannedTrip {
  const PlannedTrip({
    required this.destinations,
    required this.startDate,
    required this.endDate,
    required this.budgetVnd,
    this.departureTime,
    this.returnTime,
    this.travelerCount,
    this.interests = const [],
    this.preferredTransport,
    this.intercityTransport,
  });

  /// Theo thứ tự đi, ít nhất một nơi.
  final List<PlannedDestination> destinations;
  final DateTime startDate;
  final DateTime endDate;
  final int budgetVnd;

  /// Số phút trong ngày.
  final int? departureTime;
  final int? returnTime;
  final int? travelerCount;

  /// Mã `Interest`, `TransportMode` của contract; nơi nhận tự bỏ mã lạ.
  final List<String> interests;
  final String? preferredTransport;
  final String? intercityTransport;
}
