import 'dart:ui';

import 'app_colors.dart';

/// Lớp phủ trên ảnh và màu trong suốt dùng chung.
///
/// Không phải token thương hiệu: đây là các lớp mờ đặt trên ảnh để chữ trắng
/// còn đọc được, giữ đúng giá trị bản vẽ đã duyệt. Màu được chép từ prototype
/// (`#081A36` là màu mực tối của bản vẽ) và chờ brand chốt lại.
abstract final class AppOverlay {
  /// Độ tương phản trên ảnh không đổi theo giao diện sáng/tối.
  static final Color photoInk = AppColorPalette.light.textPrimary;
  static final Color photoWhite = AppColorPalette.light.onPrimary;

  /// Không màu, để tắt nền khi cần.
  static const Color transparent = Color(0x00000000);

  /// Màu giấy in của trang A4 xem trước (RD-16b): như bản in, không đổi theo giao diện sáng/tối.
  static const Color paper = Color(0xFFFFFFFF);
  static const Color paperInk = Color(0xFF000000);
  static const Color paperRule = Color(0xFFBDBDBD);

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
}
