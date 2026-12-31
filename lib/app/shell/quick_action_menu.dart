import 'package:flutter/material.dart';

import '../../core/design_system/tokens/app_colors.dart';
import '../../core/design_system/tokens/app_dimens.dart';
import '../../core/design_system/tokens/app_icons.dart';
import '../../core/design_system/tokens/app_overlay.dart';
import '../../core/design_system/tokens/app_typography.dart';
import '../../core/l10n/l10n_context.dart';
import '../../core/theme/app_spacing.dart';

/// Việc làm nhanh mở từ nút giữa thanh dưới, theo thứ tự từ trên xuống.
enum QuickAction { checkIn, addExpense, joinTrip, createTrip }

/// Mục đã có màn. Mục còn lại hiện mờ kèm "Sắp có"; làm xong màn nào thì thêm vào đây (B-32).
const _ready = {QuickAction.checkIn, QuickAction.joinTrip, QuickAction.createTrip};

/// Phủ nền tối và bung các mục phía trên nút giữa. Trả về mục đã chọn, `null` khi đóng.
///
/// [discBottom] là khoảng từ đáy màn tới đáy nút giữa, để dấu X nằm đúng chỗ nút.
Future<QuickAction?> showQuickActionMenu(BuildContext context, {required double discBottom, required double discSize}) {
  return showGeneralDialog<QuickAction>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.quickClose,
    barrierColor: AppOverlay.photoScrim.last,
    transitionDuration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.base,
    pageBuilder: (_, animation, _) => _QuickActionMenu(animation: animation, discBottom: discBottom, discSize: discSize),
    // Từng mục tự chuyển động theo [animation], không mờ cả khối.
    transitionBuilder: (_, _, _, child) => child,
  );
}

class _QuickActionMenu extends StatelessWidget {
  const _QuickActionMenu({required this.animation, required this.discBottom, required this.discSize});

  final Animation<double> animation;
  final double discBottom;
  final double discSize;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = MediaQuery.sizeOf(context);
    final left = size.width * 0.24;
    const actions = QuickAction.values;

    return Stack(
      children: [
        Positioned(
          left: left,
          right: AppSize.layoutGutter,
          top: MediaQuery.viewPaddingOf(context).top,
          bottom: discBottom + discSize + AppSpace.s3,
          // Vùng cuộn nằm trên nền tối: chạm chỗ trống cũng đóng như chạm nền.
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => Navigator.pop(context),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: SingleChildScrollView(
                reverse: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, action) in actions.indexed)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.s3),
                        child: _Rise(
                          animation: animation,
                          // Mục gần nút giữa bung trước.
                          order: actions.length - 1 - i,
                          child: _ActionPill(
                            icon: switch (action) {
                              QuickAction.checkIn => AppIcons.camera,
                              QuickAction.addExpense => AppIcons.coins,
                              QuickAction.joinTrip => AppIcons.userPlus,
                              QuickAction.createTrip => AppIcons.calendar,
                            },
                            label: switch (action) {
                              QuickAction.checkIn => l10n.quickCheckIn,
                              QuickAction.addExpense => l10n.quickAddExpense,
                              QuickAction.joinTrip => l10n.quickJoinTrip,
                              QuickAction.createTrip => l10n.quickCreateTrip,
                            },
                            onTap: _ready.contains(action) ? () => Navigator.pop(context, action) : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: discBottom,
          child: Center(
            child: _CloseDisc(animation: animation, size: discSize, label: l10n.quickClose),
          ),
        ),
      ],
    );
  }
}

/// Trượt lên và hiện dần, mục sau trễ hơn mục trước một nhịp.
class _Rise extends StatelessWidget {
  const _Rise({required this.animation, required this.order, required this.child});

  final Animation<double> animation;
  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = order * 0.15;
    final t = animation.drive(CurveTween(curve: Interval(start, start + 0.55, curve: AppMotion.easeStandard)));
    return FadeTransition(
      opacity: t,
      child: SlideTransition(
        position: t.drive(Tween(begin: const Offset(0, 0.5), end: Offset.zero)),
        child: child,
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;

  /// `null` khi mục chưa có màn.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final soon = context.l10n.quickSoon;
    final ready = onTap != null;
    return Semantics(
      button: true,
      enabled: ready,
      label: ready ? label : '$label, $soon',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: ready ? AppColors.surface : AppColors.surfaceVariant,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // Mục tắt vẫn nhận chạm để không lọt xuống lớp dưới làm đóng menu.
          onTap: onTap ?? () {},
          splashFactory: ready ? null : NoSplash.splashFactory,
          highlightColor: ready ? null : AppOverlay.transparent,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s2, AppSpace.s2, AppSpace.s5, AppSpace.s2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: ready ? AppColors.primaryContainer : AppColors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: AppMetrics.icon, color: ready ? AppColors.primary : AppColors.textMuted),
                ),
                const SizedBox(width: AppSpace.s3),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: ready ? AppColors.textPrimary : AppColors.textMuted,
                        ),
                      ),
                      if (!ready) Text(soon, style: AppTypography.captionSm.copyWith(color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dấu X đè đúng lên nút giữa, xoay vào khi mở.
class _CloseDisc extends StatelessWidget {
  const _CloseDisc({required this.animation, required this.size, required this.label});

  final Animation<double> animation;
  final double size;
  final String label;

  @override
  Widget build(BuildContext context) {
    void close() => Navigator.pop(context);
    return Semantics(
      button: true,
      label: label,
      onTap: close,
      excludeSemantics: true,
      child: Material(
        color: AppColors.primary,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: close,
          customBorder: const CircleBorder(),
          child: SizedBox.square(
            dimension: size,
            child: RotationTransition(
              turns: animation.drive(Tween(begin: -0.125, end: 0)),
              child: Icon(AppIcons.close, size: 30, color: AppColors.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
