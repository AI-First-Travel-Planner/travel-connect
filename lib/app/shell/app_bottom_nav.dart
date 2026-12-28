import 'package:flutter/material.dart';

import '../../core/l10n/l10n_context.dart';
import '../../core/design_system/tokens/app_colors.dart';
import '../../core/design_system/tokens/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../core/design_system/tokens/app_typography.dart';

/// Thanh điều hướng dưới theo prototype (`spikes/design/design-system/nav.js`, `nav.css`):
/// thanh trắng nổi cách mép 10, hai đầu bo 28, khấc tròn ôm nút máy ảnh ở giữa (không chữ),
/// vệt chọn trượt theo mục đang mở, phía trên có lớp mờ dần về màu nền màn.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.index, required this.onSelect, required this.onCreate, this.discKey});

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onCreate;

  /// Khoá của đĩa nút giữa, để nơi gọi đo chỗ của nút.
  final Key? discKey;

  static const _icons = [
    (AppIcons.navHome, AppIcons.navHomeFill),
    (AppIcons.navExplore, AppIcons.navExploreFill),
    null,
    (AppIcons.navSocial, AppIcons.navSocialFill),
    (AppIcons.navMe, AppIcons.navMeFill),
  ];

  /// Lớp mờ phía trên thanh (`::before`, inset -34px), cũng là chỗ đĩa máy ảnh nhô lên.
  static const double _fadeAbove = 34;
  static const double _margin = 10;
  static const double _barMin = 68;
  static const double _discRise = 24;
  static const double _disc = 60;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [l10n.navHome, l10n.navExplore, l10n.navNew, l10n.navSocial, l10n.navMe];
    final bottom = _margin + MediaQuery.viewPaddingOf(context).bottom;
    final still = MediaQuery.disableAnimationsOf(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.background.withValues(alpha: 0), AppColors.background],
                  stops: const [0, 0.46],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(_margin, _fadeAbove, _margin, bottom),
          child: CustomPaint(
            painter: _NavPainter(surface: AppColors.surface, shadow: AppColors.textPrimary),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _barMin),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Stack(
                  children: [
                    Positioned(
                      top: 7,
                      left: 0,
                      right: 0,
                      height: 34,
                      child: AnimatedAlign(
                        duration: still ? Duration.zero : AppMotion.spring,
                        curve: AppMotion.easeStandard,
                        alignment: Alignment(-1 + index * 0.5, 0),
                        child: FractionallySizedBox(
                          widthFactor: 1 / 5,
                          child: Center(
                            child: Container(
                              width: 52,
                              height: 34,
                              decoration: BoxDecoration(
                                color: index == 2 ? AppColors.primaryContainer.withValues(alpha: 0) : AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(17),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: List.generate(_icons.length, (i) {
                          final pair = _icons[i];
                          if (pair == null) {
                            // Chỗ của nút máy ảnh; nhãn đọc màn hình nằm ở đĩa bên trên.
                            return Expanded(child: ExcludeSemantics(child: InkWell(onTap: onCreate)));
                          }
                          return Expanded(
                            child: _NavItem(
                              label: labels[i],
                              icon: pair.$1,
                              activeIcon: pair.$2,
                              selected: index == i,
                              onTap: () => onSelect(i),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: _fadeAbove - _discRise,
          left: 0,
          right: 0,
          child: Center(child: _CreateDisc(key: discKey, label: labels[2], onTap: onCreate)),
        ),
      ],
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
      // Nhãn đã nằm trong Semantics; không loại chữ con ra thì đọc mỗi mục hai lần.
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.only(top: 11, bottom: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(selected ? activeIcon : icon, size: 26, color: color),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.captionSm.copyWith(
                  letterSpacing: -0.12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Đĩa máy ảnh 60dp nhô 24dp khỏi thanh. Không chữ; trình đọc màn hình đọc nhãn "Tạo mới".
class _CreateDisc extends StatelessWidget {
  const _CreateDisc({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.55),
              offset: const Offset(0, 8),
              blurRadius: 18,
              spreadRadius: -4,
            ),
          ],
        ),
        child: Material(
          color: AppColors.primary,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: AppBottomNav._disc,
              height: AppBottomNav._disc,
              child: Icon(AppIcons.navCreate, size: 30, color: AppColors.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nền thanh: hai đầu bo 28, khấc ở giữa chép path SVG của prototype
/// (`M0 0H11.16A12 12 0 0 1 23.12 11.02A37 37 0 0 0 96.88 11.02A12 12 0 0 1 108.84 0H120`).
class _NavPainter extends CustomPainter {
  _NavPainter({required this.surface, required this.shadow});

  final Color surface;
  final Color shadow;

  static const _notch = 120.0;
  static const _r = Radius.circular(28);

  Path _shape(Size size) {
    final w = size.width;
    final h = size.height;
    final left = (w - _notch) / 2;
    return Path()
      ..moveTo(0, 28)
      ..arcToPoint(const Offset(28, 0), radius: _r)
      ..lineTo(left + 11.16, 0)
      ..arcToPoint(Offset(left + 23.12, 11.02), radius: const Radius.circular(12))
      ..arcToPoint(Offset(left + 96.88, 11.02), radius: const Radius.circular(37), clockwise: false)
      ..arcToPoint(Offset(left + 108.84, 0), radius: const Radius.circular(12))
      ..lineTo(w - 28, 0)
      ..arcToPoint(Offset(w, 28), radius: _r)
      ..lineTo(w, h - 28)
      ..arcToPoint(Offset(w - 28, h), radius: _r)
      ..lineTo(28, h)
      ..arcToPoint(Offset(0, h - 28), radius: _r)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _shape(size);
    // Hai lớp bóng như `drop-shadow(0 8px 18px …) drop-shadow(0 1px 2px …)` của prototype.
    canvas.drawPath(
      path.shift(const Offset(0, 8)),
      Paint()
        ..color = shadow.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawPath(
      path.shift(const Offset(0, 1)),
      Paint()
        ..color = shadow.withValues(alpha: 0.10)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1),
    );
    canvas.drawPath(path, Paint()..color = surface);
  }

  @override
  bool shouldRepaint(covariant _NavPainter old) => old.surface != surface || old.shadow != shadow;
}
