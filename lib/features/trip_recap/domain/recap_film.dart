import '../../../core/map/map_types.dart';
import '../../../core/models/models.dart';
import '../../../core/result/result.dart';

/// Một nơi trong phim: luôn có toạ độ, nơi không định vị được đã bị bỏ từ tầng data.
class RecapStop {
  const RecapStop({
    required this.activityId,
    required this.order,
    required this.name,
    required this.position,
    this.address,
    this.startTime,
    this.endTime,
  });

  final String activityId;

  /// Thứ tự trong ngày do máy chủ đánh, cùng số với ghim ở RD-56.
  final int order;
  final String name;
  final MapLatLng position;
  final String? address;

  /// `HH:mm`.
  final String? startTime;
  final String? endTime;
}

/// Đường từ một nơi tới nơi kế trong cùng ngày. Thiếu thông tin nào thì `null`, không đoán.
class RecapMove {
  const RecapMove({
    required this.fromActivityId,
    required this.toActivityId,
    this.path,
    this.mode,
    this.meters,
    this.minutes,
    this.sourceName,
  });

  final String fromActivityId;
  final String toActivityId;

  /// `null` khi không có tuyến: phim không vẽ đường thay.
  final List<MapLatLng>? path;
  final StopTravel? mode;
  final int? meters;
  final int? minutes;

  /// Nguồn của tuyến, thời gian, quãng đường; để ghi công khi là OpenStreetMap (ADR-E05 S8).
  final String? sourceName;
}

class RecapDay {
  const RecapDay({
    required this.dayNumber,
    required this.stops,
    required this.moves,
    this.destinationId,
    this.cityName,
  });

  final int dayNumber;
  final String? destinationId;

  /// Tên ở thẻ góc trên của chuyến được chia sẻ. Chuyến của mình tra theo [destinationId].
  final String? cityName;
  final List<RecapStop> stops;

  /// `moves[i]` nối `stops[i]` với `stops[i + 1]`.
  final List<RecapMove> moves;
}

/// Dữ liệu phim nhìn lại một chuyến (RD-15). Chỉ gồm ngày còn ít nhất một nơi.
class RecapFilm {
  const RecapFilm({required this.days, this.clockFollowsSchedule = false});

  final List<RecapDay> days;

  /// Lúc đang đi, đồng hồ chạy giữa hai giờ có trong lịch thay vì theo số phút của chặng. Dùng cho chuyến được chia sẻ,
  /// vì máy chủ không trả chặng (TASK-221).
  final bool clockFollowsSchedule;

  bool get isEmpty => days.isEmpty;
}

abstract interface class RecapRepository {
  Future<Result<RecapFilm>> load(String tripId);
}
