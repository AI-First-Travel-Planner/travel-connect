import 'dart:ui';

/// Một bảng màu đầy đủ theo vai trò (MASTER §3.1): bản sáng và bản tối.
///
/// Bản sáng giữ các giá trị trung tính tạm của dự án; bản tối lấy từ khối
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
    primary: Color(0xFF0862D2),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE6F0FD),
    onPrimaryContainer: Color(0xFF064EA8),
    background: Color(0xFFF1F6FC),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFE9F0F8),
    border: Color(0xFF6F8197),
    textPrimary: Color(0xFF0F2137),
    textSecondary: Color(0xFF4A5C73),
    textMuted: Color(0xFF52647B),
    warning: Color(0xFF8F4700),
    warningContainer: Color(0xFFFFEFD6),
    onWarningContainer: Color(0xFF572B00),
    error: Color(0xFFB3261E),
    success: Color(0xFF16703F),
    info: Color(0xFF1F5FA8),
    focus: Color(0xFF0B57D0),
    mapDay: [
      Color(0xFF0862D2),
      Color(0xFFB3400F),
      Color(0xFF16703F),
      Color(0xFF7A3FA8),
      Color(0xFFA3195B),
      Color(0xFF0B6576),
      Color(0xFF6B5200),
      Color(0xFF064EA8), // ⏳ chờ brand
      Color(0xFF8A5A00), // ⏳ chờ brand
      Color(0xFF155C49), // ⏳ chờ brand
      Color(0xFF7A1510), // ⏳ chờ brand
      Color(0xFF163963), // ⏳ chờ brand
      Color(0xFF472B0A), // ⏳ chờ brand
      Color(0xFF33465E), // ⏳ chờ brand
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

abstract final class AppExpenseColors {
  static const values = <Color>[
    Color(0xFFB3400F),
    Color(0xFF0862D2),
    Color(0xFF7A3FA8),
    Color(0xFF16703F),
    Color(0xFFA3195B),
    Color(0xFF6B5200),
  ];
}

abstract final class AppAvatarColors {
  static const avatarA = Color(0xFFFFE3D3);
  static const onAvatarA = Color(0xFF7A3210);
  static const avatarB = Color(0xFFDDF1E4);
  static const onAvatarB = Color(0xFF0D4B29);
  static const avatarC = Color(0xFFEADCF6);
  static const onAvatarC = Color(0xFF4F2470);
}
