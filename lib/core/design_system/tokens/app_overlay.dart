import 'dart:ui';

/// Lớp phủ trên ảnh và màu trong suốt dùng chung.
///
/// Không phải token thương hiệu: đây là các lớp mờ đặt trên ảnh để chữ trắng
/// còn đọc được, giữ đúng giá trị bản vẽ đã duyệt. Màu được chép từ prototype
/// (`#081A36` là màu mực tối của bản vẽ) và chờ brand chốt lại.
abstract final class AppOverlay {
  /// Không màu, để tắt nền khi cần.
  static const Color transparent = Color(0x00000000);

  /// Lớp tối dưới chữ trên ảnh bìa (3 mốc).
  static const List<Color> scrim = [
    Color(0x00081A36), // ⏳ chờ brand
    Color(0x9E081A36), // ⏳ chờ brand
    Color(0xD1081A36), // ⏳ chờ brand
  ];

  /// Lớp tối ngắn cho thẻ chuyến đi.
  static const List<Color> scrimShort = [
    transparent,
    Color(0xCC081A36), // ⏳ chờ brand
  ];

  /// Lớp tối trên ảnh điểm đến.
  static const List<Color> photoScrim = [
    Color(0x59000000), // ⏳ chờ brand
    Color(0xB3000000), // ⏳ chờ brand
  ];

  /// Nền nút tròn và thanh tab nằm trên ảnh bìa (prototype `rgba(8,26,54,.5–.55)`).
  static const Color bar = Color(0x8C081A36); // ⏳ chờ brand

  /// Viền mảnh của thanh tab trên ảnh bìa (prototype `rgba(255,255,255,.3)`).
  static const Color hairline = Color(0x4DFFFFFF); // ⏳ chờ brand
}
