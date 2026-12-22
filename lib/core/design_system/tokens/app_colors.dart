import 'dart:ui';

/// Một bảng màu đầy đủ theo vai trò (MASTER §3.1): bản sáng và bản tối.
///
/// Bản sáng theo artboard MASTER §3.1 (trừ màu bản đồ), giữ nhãn tạm
/// tới khi chốt thương hiệu. Bản tối lấy từ khối
/// `.view.dark` của prototype (`spikes/design/app.css`) và
/// `spikes/design/design-system/tokens.css`.
class AppColorPalette {
  const AppColorPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.error,
    required this.success,
    required this.info,
    required this.focus,
    required this.mapDay,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color error;
  final Color success;
  final Color info;
  final Color focus;
  final List<Color> mapDay;

  static const light = AppColorPalette(
    primary: Color(0xFF0862D2), // ⏳ chờ brand
    onPrimary: Color(0xFFFFFFFF), // ⏳ chờ brand
    primaryContainer: Color(0xFFE6F0FD), // ⏳ chờ brand
    onPrimaryContainer: Color(0xFF064EA8), // ⏳ chờ brand
    background: Color(0xFFF1F6FC), // ⏳ chờ brand
    surface: Color(0xFFFFFFFF), // ⏳ chờ brand
    surfaceVariant: Color(0xFFE9F0F8), // ⏳ chờ brand
    border: Color(0xFF6F8197), // ⏳ chờ brand
    textPrimary: Color(0xFF0F2137), // ⏳ chờ brand
    textSecondary: Color(0xFF4A5C73), // ⏳ chờ brand
    textMuted: Color(0xFF52647B), // ⏳ chờ brand
    warning: Color(0xFF8F4700), // ⏳ chờ brand
    warningContainer: Color(0xFFFFEFD6), // ⏳ chờ brand
    onWarningContainer: Color(0xFF572B00), // ⏳ chờ brand
    error: Color(0xFFB3261E), // ⏳ chờ brand
    success: Color(0xFF16703F), // ⏳ chờ brand
    info: Color(0xFF1F5FA8), // ⏳ chờ brand
    focus: Color(0xFF0B57D0), // ⏳ chờ brand
    mapDay: [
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
    ],
  );

  /// Bản tối theo prototype: nền xanh đêm, chữ sáng, chủ đạo xanh nhạt hơn.
  static const dark = AppColorPalette(
    primary: Color(0xFF4C95EE),
    onPrimary: Color(0xFF0F2137),
    primaryContainer: Color(0xFF163963),
    onPrimaryContainer: Color(0xFFC9DFFB),
    background: Color(0xFF0B1828),
    surface: Color(0xFF15263B),
    surfaceVariant: Color(0xFF21354D),
    border: Color(0xFF8799AE),
    textPrimary: Color(0xFFEEF4FB),
    textSecondary: Color(0xFFB4C3D4),
    textMuted: Color(0xFF9DAEC1),
    warning: Color(0xFFFFB86B),
    warningContainer: Color(0xFF472B0A),
    onWarningContainer: Color(0xFFFFE3C2),
    error: Color(0xFFFF9A92),
    success: Color(0xFF6FD69C),
    info: Color(0xFF7FB2F2),
    focus: Color(0xFF7FB2F2),
    mapDay: [
      Color(0xFF7FB2F2),
      Color(0xFFFF8A80),
      Color(0xFF6FD69C),
      Color(0xFFD3A6F0),
      Color(0xFFFFB86B),
      Color(0xFF6FD3E0),
      Color(0xFFFF9EC4),
      Color(0xFFD7BFA8),
      Color(0xFFA8B9F5),
      Color(0xFFB8D48A),
      Color(0xFF7ED4C4),
      Color(0xFFE5DD7E),
      Color(0xFFB4C3D4),
      Color(0xFFE0A6EF),
    ],
  );
}

AppColorPalette _current = AppColorPalette.light;

/// Token màu theo vai trò đang dùng; đổi theo giao diện sáng/tối của app.
abstract final class AppColors {
  static const ai = Color(0xFFFFC22E);

  static AppColorPalette get palette => _current;

  /// Đổi bảng màu theo giao diện đang chọn.
  static void apply(Brightness brightness) {
    _current = brightness == Brightness.dark ? AppColorPalette.dark : AppColorPalette.light;
  }

  static void reset() => _current = AppColorPalette.light;

  static Color get primary => _current.primary;
  static Color get onPrimary => _current.onPrimary;
  static Color get primaryContainer => _current.primaryContainer;
  static Color get onPrimaryContainer => _current.onPrimaryContainer;
  static Color get background => _current.background;
  static Color get surface => _current.surface;
  static Color get surfaceVariant => _current.surfaceVariant;
  static Color get border => _current.border;
  static Color get textPrimary => _current.textPrimary;
  static Color get textSecondary => _current.textSecondary;
  static Color get textMuted => _current.textMuted;
  static Color get warning => _current.warning;
  static Color get warningContainer => _current.warningContainer;
  static Color get onWarningContainer => _current.onWarningContainer;
  static Color get error => _current.error;
  static Color get success => _current.success;
  static Color get info => _current.info;
  static Color get focus => _current.focus;
  static List<Color> get mapDay => _current.mapDay;
}
