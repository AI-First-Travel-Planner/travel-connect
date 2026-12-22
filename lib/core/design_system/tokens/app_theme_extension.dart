import 'package:flutter/material.dart';

/// Vai trò màu MASTER §3.1 không có sẵn trong [ColorScheme].
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.surfaceVariant,
    required this.textMuted,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.success,
    required this.info,
    required this.focus,
    required this.mapDay,
  });

  static const AppSemanticColors light = AppSemanticColors(
    surfaceVariant: Color(0xFFE9F0F8),
    textMuted: Color(0xFF52647B),
    warning: Color(0xFF8F4700),
    warningContainer: Color(0xFFFFEFD6),
    onWarningContainer: Color(0xFF572B00),
    success: Color(0xFF16703F),
    info: Color(0xFF1F5FA8),
    focus: Color(0xFF0B57D0),
    mapDay: [
      Color(0xFF1565C0),
      Color(0xFFC62828),
      Color(0xFF2E7D32),
      Color(0xFF6A1B9A),
      Color(0xFFEF6C00),
      Color(0xFF00838F),
      Color(0xFFAD1457),
      Color(0xFF4E342E),
      Color(0xFF283593),
      Color(0xFF558B2F),
      Color(0xFF00695C),
      Color(0xFF9E9D24),
      Color(0xFF37474F),
      Color(0xFF8E24AA),
    ],
  );

  static const AppSemanticColors dark = AppSemanticColors(
    surfaceVariant: Color(0xFF21354D),
    textMuted: Color(0xFF9DAEC1),
    warning: Color(0xFFFFB86B),
    warningContainer: Color(0xFF472B0A),
    onWarningContainer: Color(0xFFFFE3C2),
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

  final Color surfaceVariant;
  final Color textMuted;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color success;
  final Color info;
  final Color focus;
  final List<Color> mapDay;

  @override
  AppSemanticColors copyWith({
    Color? surfaceVariant,
    Color? textMuted,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? success,
    Color? info,
    Color? focus,
    List<Color>? mapDay,
  }) {
    return AppSemanticColors(
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      textMuted: textMuted ?? this.textMuted,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      success: success ?? this.success,
      info: info ?? this.info,
      focus: focus ?? this.focus,
      mapDay: mapDay ?? this.mapDay,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      success: Color.lerp(success, other.success, t)!,
      info: Color.lerp(info, other.info, t)!,
      focus: Color.lerp(focus, other.focus, t)!,
      mapDay: t < 0.5 ? mapDay : other.mapDay,
    );
  }
}
