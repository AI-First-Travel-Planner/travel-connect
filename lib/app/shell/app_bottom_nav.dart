import 'package:flutter/material.dart';

import '../../core/l10n/l10n_context.dart';
import '../../core/design_system/tokens/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../core/design_system/tokens/app_typography.dart';

/// Thanh điều hướng dưới kiểu "ôm nút" của prototype (`NAV`/`.bottomnav`):
/// khung trắng lượn cong ôm nút AI ở giữa, vệt chọn trượt theo mục đang mở.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onCreate,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onCreate;

  static const _icons = [
    (Icons.home_outlined, Icons.home),
    (Icons.explore_outlined, Icons.explore),
    (Icons.camera_alt_outlined, Icons.camera_alt),
    (Icons.group_outlined, Icons.group),
    (Icons.person_outline, Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [l10n.navHome, l10n.navExplore, l10n.navNew, l10n.navSocial, l10n.navMe];
    return SizedBox(
      height: AppMetrics.bottomNav + 22,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: AppMetrics.bottomNav,
            child: CustomPaint(
              painter: _NavPainter(),
              child: Row(
                children: List.generate(_icons.length, (i) {
                  final label = labels[i];
                  final (icon, activeIcon) = _icons[i];
                  if (i == 2) {
                    return Expanded(
                      child: _CenterButton(label: label, onTap: onCreate),
                    );
                  }
                  return Expanded(
                    child: _NavItem(
                      label: label,
                      icon: icon,
                      activeIcon: activeIcon,
                      selected: index == i,
                      onTap: () => onSelect(i),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: AppMotion.spring,
                curve: AppMotion.easeStandard,
                width: 54,
                height: 30,
                decoration: BoxDecoration(
                  color: selected ? AppColors.surfaceVariant : AppColors.surface.withValues(alpha: 0),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(selected ? activeIcon : icon, size: 24, color: color),
              ),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.captionSm.copyWith(
                    letterSpacing: -0.12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterButton extends StatelessWidget {
  const _CenterButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Transform.translate(
              offset: const Offset(0, -22),
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: Icon(Icons.auto_awesome, color: AppColors.onPrimary, size: 30),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: Transform.translate(
                  offset: const Offset(0, -16),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nền trắng có khấc cong ôm nút giữa (chép đường dẫn SVG của prototype, rộng 120 cao 60).
class _NavPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.surface
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;
    const notch = 120.0;
    const notchH = 60.0;
    final left = (w - notch) / 2;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(left + 11.16, 0)
      ..arcToPoint(Offset(left + 23.12, 11.02), radius: const Radius.circular(12))
      ..cubicTo(left + 23.12, 11.02, left + 32, notchH, left + 60, notchH)
      ..cubicTo(left + 88, notchH, left + 96.88, 11.02, left + 96.88, 11.02)
      ..arcToPoint(Offset(left + 108.84, 0), radius: const Radius.circular(12))
      ..lineTo(w, 0)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawShadow(path, AppColors.textPrimary.withValues(alpha: 0.10), 3, false);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _NavPainter oldDelegate) => false;
}
