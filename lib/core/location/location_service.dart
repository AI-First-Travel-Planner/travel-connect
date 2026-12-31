import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Quyền đọc vị trí của app, đã tính cả lựa chọn "Ngừng dùng vị trí" ở Quyền riêng tư.
enum LocationAccess { granted, denied, deniedForever, serviceDisabled }

/// Mức chính xác cần đọc: [low] là gần đúng.
enum LocationPrecision { low, high }

/// Toạ độ vừa đọc. Chỉ giữ trong bộ nhớ lúc dùng, không lưu, không log (NFR-02).
class GeoPoint {
  const GeoPoint(this.lat, this.lng, {this.accuracyMeters});

  final double lat;
  final double lng;

  /// Bán kính vùng có thể lệch do máy báo, chỉ để hiện, không gửi đi đâu (TASK-225). `null` khi máy không báo.
  final double? accuracyMeters;

  @override
  String toString() => 'GeoPoint(…)';
}

/// Vị trí của máy, chỉ khi app đang mở (ADR-AP-04). Không hàm nào ném lỗi.
abstract interface class LocationService {
  /// Quyền hiện tại; không mở hộp xin quyền.
  Future<LocationAccess> check();

  /// Mở hộp xin quyền của hệ điều hành. Chỉ gọi khi người dùng bấm nút.
  Future<LocationAccess> request();

  /// Đang được cấp mức chính xác. Đọc lại sau mỗi lần xin: từ chối nâng mức thì quyền vẫn là đã cho.
  Future<bool> isPrecise();

  /// Đọc một lần; `null` khi chưa được dùng vị trí, lỗi hoặc quá giờ.
  Future<GeoPoint?> current({required LocationPrecision precision});

  /// Mở trang Cài đặt của app; `false` khi không mở được.
  Future<bool> openAppSettings();
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => throw UnimplementedError('Gắn LocationService ở data_overrides.dart'),
);
