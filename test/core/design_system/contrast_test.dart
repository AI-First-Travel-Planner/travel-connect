// TASK-001 · TC-01 — tương phản WCAG 2.1 (MASTER §3.1, §9).
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';

double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('Chữ ≥4.5:1', () {
    final pairs = <String, (Color, Color)>{
      'text.primary / background': (AppColors.textPrimary, AppColors.background),
      'text.secondary / background':
          (AppColors.textSecondary, AppColors.background),
      'text.muted / surface': (AppColors.textMuted, AppColors.surface),
      'on-primary / primary': (AppColors.onPrimary, AppColors.primary),
      'on-warning-container / warning-container':
          (AppColors.onWarningContainer, AppColors.warningContainer),
    };
    pairs.forEach((name, p) {
      test(name, () => expect(contrastRatio(p.$1, p.$2), greaterThanOrEqualTo(4.5)));
    });
  });

  group('Viền, icon ≥3:1', () {
    final pairs = <String, (Color, Color)>{
      'border / background': (AppColors.border, AppColors.background),
      'focus / background': (AppColors.focus, AppColors.background),
      'warning / background': (AppColors.warning, AppColors.background),
      'error / background': (AppColors.error, AppColors.background),
    };
    pairs.forEach((name, p) {
      test(name, () => expect(contrastRatio(p.$1, p.$2), greaterThanOrEqualTo(3.0)));
    });
  });
}
