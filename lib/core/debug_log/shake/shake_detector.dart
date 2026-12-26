import 'dart:math' as math;

/// Một mẫu gia tốc thô (m/s², **có** trọng lực) — Android `TYPE_ACCELEROMETER`.
class AccelSample {
  const AccelSample(this.x, this.y, this.z, this.time);

  /// Giờ của cảm biến, không phải giờ lúc xử lý: luồng sự kiện dồn cục cũng không lệch.
  final DateTime time;

  /// Trục x.
  final double x;

  /// Trục y.
  final double y;

  /// Trục z.
  final double z;

  /// Độ lớn theo g (máy nằm yên ≈ 1.0).
  double get gForce => math.sqrt(x * x + y * y + z * z) / _standardGravity;

  static const double _standardGravity = 9.80665;
}

/// Nhận cú lắc từ luồng gia tốc — thuần Dart, không đụng phần cứng.
///
/// Kích hoạt khi có ít nhất [minHits] mẫu vượt [thresholdG] trong cửa sổ
/// [hitWindow]: một cú va (đặt máy xuống bàn) chỉ ra MỘT đỉnh, lắc thật ra
/// nhiều đỉnh liên tiếp. Sau mỗi lần kích hoạt, im [cooldown].
class ShakeDetector {
  /// Tạo detector.
  ShakeDetector({
    this.thresholdG = 2.7,
    this.minHits = 2,
    this.hitWindow = const Duration(milliseconds: 500),
    this.cooldown = const Duration(seconds: 1),
  }) : assert(thresholdG > 1, 'ngưỡng phải > 1g (máy nằm yên đã là 1g)'),
       assert(minHits >= 1, 'minHits phải >= 1');

  /// Ngưỡng g. Tăng nếu mở nhầm khi đi bộ; giảm nếu phải lắc quá mạnh.
  final double thresholdG;

  /// Số đỉnh cần trong [hitWindow].
  final int minHits;

  /// Cửa sổ gom đỉnh.
  final Duration hitWindow;

  /// Khoảng im tối thiểu giữa hai lần kích hoạt.
  final Duration cooldown;

  final List<DateTime> _hits = <DateTime>[];
  DateTime? _lastTrigger;

  /// Đưa một tín hiệu vào; trả `true` nếu đây là cú lắc cần mở màn.
  bool add(AccelSample sample) {
    if (sample.gForce < thresholdG) return false;
    if (_inCooldown(sample.time)) return false;
    _hits
      ..add(sample.time)
      ..removeWhere((t) => sample.time.difference(t) > hitWindow);
    if (_hits.length < minHits) return false;
    return _trigger(sample.time);
  }

  /// Quên trạng thái (app vào nền rồi quay lại).
  void reset() {
    _hits.clear();
    _lastTrigger = null;
  }

  bool _trigger(DateTime time) {
    if (_inCooldown(time)) return false;
    _hits.clear();
    _lastTrigger = time;
    return true;
  }

  bool _inCooldown(DateTime time) {
    final last = _lastTrigger;
    return last != null && time.difference(last) < cooldown;
  }
}
