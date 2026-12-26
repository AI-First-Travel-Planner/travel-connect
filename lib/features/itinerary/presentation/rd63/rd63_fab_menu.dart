import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_mascot.dart';

/// RD-63l menu nổi của nút +, bám sát `OVER.fab63` trong man-63.js:
/// số mục thay đổi theo ngữ cảnh lịch đã lưu / phương án đang xem.
class Rd63FabMenu extends StatefulWidget {
  const Rd63FabMenu({
    super.key,
    required this.saved,
    required this.onClose,
    required this.onPick,
    this.assistCenter,
  });

  final bool saved;
  final VoidCallback onClose;
  final ValueChanged<String> onPick;
  final Offset? assistCenter;

  @override
  State<Rd63FabMenu> createState() => _Rd63FabMenuState();
}

class _Rd63FabMenuState extends State<Rd63FabMenu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.base,
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<(String label, IconData icon, String action, bool primary)> get _items =>
      [
        (L10n.attraction, Icons.map_outlined, 'add18_0', false),
        (L10n.findTour, Icons.attractions_outlined, 'add18_3', false),
        (L10n.hotels, Icons.bed_outlined, 'add18_2', false),
        (L10n.restaurants, Icons.restaurant_outlined, 'add18_1', false),
        (L10n.travelTime, Icons.directions_bus_outlined, 'leg', false),
        (L10n.tabsSpend, Icons.account_balance_wallet_outlined, 'pay', false),
        (L10n.scanBill, Icons.document_scanner_outlined, 'bill', false),
        (L10n.checkin, Icons.add_location_alt_outlined, 'checkin', !widget.saved),
      ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final items = _items;
    final fabBottom = widget.saved ? AppSpace.s5 : 100.0;
    final menuHeight = items.length * 48.0 + 56 + 24;
    final maxAvailable =
        size.height -
        MediaQuery.paddingOf(context).top -
        MediaQuery.paddingOf(context).bottom -
        fabBottom -
        24.0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onClose();
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: FadeTransition(
              opacity: _controller,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onClose,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary.withValues(alpha: 0.32),
                  ),
                ),
              ),
            ),
          ),
          if (widget.assistCenter != null)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _MaskPainter(
                    center: widget.assistCenter!,
                    radius: 24.0,
                    color: AppColors.textPrimary.withValues(alpha: 0.32),
                  ),
                ),
              ),
            ),
          Positioned(
            right: AppSpace.s4,
            bottom: fabBottom,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = Curves.easeOut.transform(_controller.value);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Transform.translate(
                      offset: Offset(0, (1 - t) * 24),
                      child: Opacity(
                        opacity: t,
                        child: Container(
                          width: 210,
                          constraints: BoxConstraints(
                            maxHeight: math.min(menuHeight, maxAvailable),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpace.s1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            boxShadow: AppShadows.dialog,
                          ),
                          child: Material(
                            color: AppColors.surface.withValues(alpha: 0),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final item in items)
                                    SizedBox(
                                      height: 48,
                                      child: InkWell(
                                        onTap: () {
                                          widget.onClose();
                                          widget.onPick(item.$3);
                                        },
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            const SizedBox(width: AppSpace.s4),
                                            Expanded(
                                              child: Text(
                                                item.$1,
                                                textAlign: TextAlign.right,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTypography.bodySm
                                                    .copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: item.$4
                                                          ? AppColors.onPrimary
                                                          : AppColors
                                                                .textPrimary,
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(width: AppSpace.s2),
                                            Icon(
                                              item.$2,
                                              size: 20,
                                              color: item.$4
                                                  ? AppColors.onPrimary
                                                  : AppColors.primary,
                                            ),
                                            const SizedBox(width: AppSpace.s3),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.s2),
                    Semantics(
                      button: true,
                      label: L10n.close,
                      child: GestureDetector(
                        onTap: widget.onClose,
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            boxShadow: AppShadows.dialog,
                          ),
                          child: Icon(
                            Icons.close,
                            color: AppColors.onPrimary,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: EdgeInsets.only(
                    right: AppSpace.s4 + 56 + AppSpace.s2,
                    bottom: fabBottom + 16,
                  ),
                  child: Opacity(
                    opacity: Curves.easeOut.transform(_controller.value),
                    child: const AppMascot(size: 44, mood: MascotMood.hi),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MaskPainter extends CustomPainter {
  const _MaskPainter({
    required this.center,
    required this.radius,
    required this.color,
  });

  final Offset center;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(color, BlendMode.srcOver);
    canvas.drawCircle(center, radius, Paint()..blendMode = BlendMode.clear);
  }

  @override
  bool shouldRepaint(covariant _MaskPainter old) =>
      old.center != center || old.radius != radius || old.color != color;
}
