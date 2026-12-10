import 'dart:ui';

/// Token màu theo vai trò — MASTER §3.1 (v0.3).
///
/// Mọi giá trị là màu trung tính TẠM, chưa phải nhận diện thương hiệu.
/// Có brand thì chỉ thay giá trị trong file này rồi chạy lại test tương phản.
abstract final class AppColors {
  static const Color primary = Color(0xFF37474F); // ⏳ chờ brand
  static const Color onPrimary = Color(0xFFFFFFFF); // ⏳ chờ brand
  static const Color background = Color(0xFFFAFAFA); // ⏳ chờ brand
  static const Color surface = Color(0xFFFFFFFF); // ⏳ chờ brand
  static const Color surfaceVariant = Color(0xFFF0F2F4); // ⏳ chờ brand
  static const Color border = Color(0xFF757575); // ⏳ chờ brand
  static const Color textPrimary = Color(0xFF212121); // ⏳ chờ brand
  static const Color textSecondary = Color(0xFF5F6368); // ⏳ chờ brand
  static const Color textMuted = Color(0xFF616161); // ⏳ chờ brand
  static const Color warning = Color(0xFFB26A00); // ⏳ chờ brand
  static const Color warningContainer = Color(0xFFFFF3E0); // ⏳ chờ brand
  static const Color onWarningContainer = Color(0xFF5D3A00); // ⏳ chờ brand
  static const Color error = Color(0xFFB3261E); // ⏳ chờ brand
  static const Color success = Color(0xFF2E7D32); // ⏳ chờ brand
  static const Color info = Color(0xFF1565C0); // ⏳ chờ brand
  static const Color focus = Color(0xFF0B57D0); // ⏳ chờ brand

  /// `color.map.day.1…14` — màu ghim theo ngày; luôn đi kèm số thứ tự.
  static const List<Color> mapDay = [
    Color(0xFF1565C0), // ⏳ chờ brand
    Color(0xFFC62828), // ⏳ chờ brand
    Color(0xFF2E7D32), // ⏳ chờ brand
    Color(0xFF6A1B9A), // ⏳ chờ brand
    Color(0xFFEF6C00), // ⏳ chờ brand
    Color(0xFF00838F), // ⏳ chờ brand
    Color(0xFFAD1457), // ⏳ chờ brand
    Color(0xFF4E342E), // ⏳ chờ brand
    Color(0xFF283593), // ⏳ chờ brand
    Color(0xFF558B2F), // ⏳ chờ brand
    Color(0xFF00695C), // ⏳ chờ brand
    Color(0xFF9E9D24), // ⏳ chờ brand
    Color(0xFF37474F), // ⏳ chờ brand
    Color(0xFF8E24AA), // ⏳ chờ brand
  ];
}
