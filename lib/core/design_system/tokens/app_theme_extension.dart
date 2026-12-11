import 'package:flutter/material.dart';

import 'app_colors.dart';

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
    surfaceVariant: AppColors.surfaceVariant,
    textMuted: AppColors.textMuted,
    warning: AppColors.warning,
    warningContainer: AppColors.warningContainer,
    onWarningContainer: AppColors.onWarningContainer,
    success: AppColors.success,
    info: AppColors.info,
    focus: AppColors.focus,
    mapDay: AppColors.mapDay,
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
