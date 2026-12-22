import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_theme_extension.dart';
import 'package:travel_connect/core/widgets/app_button.dart';

void main() {
  const colors = AppColorPalette.light;
  test('Light theme uses the artboard palette', () {
    const semantic = AppSemanticColors.light;
    expect(colors.primary, const Color(0xFF0862D2));
    expect(semantic.surfaceVariant, colors.surfaceVariant);
    expect(semantic.textMuted, colors.textMuted);
    expect(semantic.warning, colors.warning);
    expect(semantic.warningContainer, colors.warningContainer);
    expect(semantic.onWarningContainer, colors.onWarningContainer);
    expect(semantic.success, colors.success);
    expect(semantic.info, colors.info);
    expect(semantic.focus, colors.focus);
  });

  final variants = {
    AppButtonVariant.primary: (colors.primary, colors.onPrimary),
    AppButtonVariant.tonal: (colors.primaryContainer, colors.onPrimaryContainer),
    AppButtonVariant.secondary: (colors.surface, colors.primary),
    AppButtonVariant.text: (colors.surface.withValues(alpha: 0), colors.primary),
    AppButtonVariant.destructive: (colors.error, colors.onPrimary),
  };

  for (final variant in variants.keys) {
    final (background, foreground) = variants[variant]!;
    for (final state in ['enabled', 'busy', 'disabled']) {
      testWidgets('AppButton ${variant.name} $state', (tester) async {
        final disabled = state == 'disabled';
        final busy = state == 'busy';
        var taps = 0;
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: AppButton(
                label: 'Lưu',
                icon: Icons.add,
                variant: variant,
                busy: busy,
                onPressed: disabled ? null : () => taps++,
              ),
            ),
          ),
        );
        final button = find.byType(AppButton);
        final material = tester.widget<Material>(
          find.descendant(of: button, matching: find.byType(Material)),
        );
        final shape = material.shape! as RoundedRectangleBorder;
        final ink = disabled ? colors.textMuted : foreground;
        expect(material.color, disabled ? colors.surfaceVariant : background);
        expect(tester.widget<Text>(find.text('Lưu')).style?.color, ink);
        if (busy) {
          final spinner = tester.widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          );
          expect(spinner.color, ink);
        } else {
          expect(IconTheme.of(tester.element(find.byIcon(Icons.add))).color, ink);
        }
        expect(
          shape.side,
          !disabled && variant == AppButtonVariant.secondary
              ? BorderSide(color: colors.border)
              : BorderSide.none,
        );
        expect(shape.borderRadius, BorderRadius.circular(16));
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
        await tester.tap(button);
        expect(taps, state == 'enabled' ? 1 : 0);
      });
    }
  }
}
