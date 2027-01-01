import '../../../core/map/map_types.dart';
import '../../../core/models/models.dart';

/// Loại nơi trên bản đồ (`route-api.md` §3.1). Giá trị lạ ở máy chủ thành `null`: màn ghi "chưa xác định".
enum TripMapPlaceType { attraction, dining, lodging }

/// Một nơi của ngày. `position == null` là nơi không định vị được: không có ghim, vẫn giữ [order] (R-05.10).
class TripMapStop {
  const TripMapStop({
    required this.activityId,
    required this.order,
    required this.name,
    this.placeId,
    this.type,
    this.position,
    this.startTime,
    this.rating,
    this.ratingCount,
    this.address,
  });

  final String activityId;

  /// Thứ tự trong ngày do máy chủ đánh, chung cho nơi có và không có toạ độ.
  final int order;
  final String name;

  /// Địa điểm trong kho, để đọc ảnh (TASK-145). `null` khi máy chủ không trả: không gọi mạng, không có dải ảnh.
  final String? placeId;
  final TripMapPlaceType? type;
  final MapLatLng? position;

  /// `HH:mm`; vắng khi lịch không có hoạt động này.
  final String? startTime;
  final double? rating;
  final int? ratingCount;

  /// `Place.address` của lịch trình: một dòng, đã cắt khoảng trắng hai đầu. Thiếu hoặc rỗng là `null`: màn ghi
  /// "Địa chỉ: chưa xác định", không thay bằng tên điểm đến (BR-01).
  final String? address;

  bool get hasPosition => position != null;
}

/// Chặng giữa hai nơi liền nhau. Thiếu thông tin nào thì `null`, không đoán và không nối đường thẳng.
class TripMapSegment {
  const TripMapSegment({
    required this.fromActivityId,
    required this.toActivityId,
    required this.hasLeg,
    this.routePoints,
    this.mode,
    this.minutes,
    this.meters,
    this.sourceName,
    this.isEstimate = false,
  });

  final String fromActivityId;
  final String toActivityId;

  /// Lịch có chặng giữa hai nơi, kể cả khi máy chủ chưa biết phương tiện, thời gian, quãng đường (TASK-087 FR-T087-3).
  final bool hasLeg;

  /// `null` khi đoạn vắng, `unavailable`, polyline hỏng hoặc không phải `polyline5`.
  final List<MapLatLng>? routePoints;
  final StopTravel? mode;
  final int? minutes;
  final int? meters;
  final String? sourceName;
  final bool isEstimate;
}

class TripMapDay {
  const TripMapDay({required this.date, required this.dayNumber, required this.stops, required this.segments});

  /// `null` khi người đăng chuyến chia sẻ ẩn ngày đi: màn chỉ ghi "Ngày {n}".
  final DateTime? date;

  /// Số ngày hiện cho người dùng, lấy từ `dayIndex` của lịch.
  final int dayNumber;
  final List<TripMapStop> stops;
  final List<TripMapSegment> segments;

  /// Phân biệt các ngày khi chọn tab. Ẩn ngày đi thì mọi [date] đều `null` nên phải dùng số ngày.
  Object get key => date ?? dayNumber;
}

class TripMap {
  const TripMap({required this.days, required this.mapVersionMatches, this.title});

  final List<TripMapDay> days;

  /// Tên chuyến được chia sẻ. Chuyến của mình thì màn mở ra đã có tên.
  final String? title;

  /// `ItineraryMap.itineraryVersion` bằng `Itinerary.version`. Lệch thì màn tải lại đúng một lần.
  final bool mapVersionMatches;
}
