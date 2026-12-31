import '../../../core/map/map_types.dart';
import '../../../core/models/models.dart';
import '../../../core/result/result.dart';

/// Nguồn gốc của nơi (`Place.origin`). Chỉ [catalog] có chi tiết nơi và ảnh.
enum RecapPlaceOrigin { catalog, userManual, userPinned, unknown }

/// Ảnh của nơi, đã qua luật kiểm ở tầng data (TASK-223 §6 luật 1) nên luôn ghi công được.
/// [url] là URL ký: chỉ giữ trong bộ nhớ, không ghi nhật ký.
class RecapPhoto {
  const RecapPhoto({
    required this.url,
    required this.width,
    required this.height,
    required this.author,
    this.license,
    this.isExternal = false,
  });

  final Uri url;
  final int width;
  final int height;
  final String author;
  final String? license;

  /// Ảnh ngoài (Google Maps): chỉ hiện trên màn, không đưa vào video vì video được gửi ra ngoài app.
  final bool isExternal;

  /// Phần sau chữ "Ảnh:" của dòng ghi công.
  String get credit => license == null ? author : '$author · $license';
}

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
    this.placeId,
    this.origin = RecapPlaceOrigin.unknown,
    this.coverPhoto,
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

  final String? placeId;
  final RecapPlaceOrigin origin;

  /// Ảnh nhỏ có sẵn trong lịch trình; ảnh lớn lấy bằng [RecapRepository.placePhoto].
  final RecapPhoto? coverPhoto;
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

  /// Ảnh đầu của chi tiết nơi; `Ok(null)` khi nơi không có ảnh dùng được.
  Future<Result<RecapPhoto?>> placePhoto(String placeId);
}
