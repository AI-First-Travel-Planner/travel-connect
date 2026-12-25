import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';

/// Nút chính của chân màn và tấm trượt: cao ít nhất 54dp.
class TripMainAction extends StatelessWidget {
  const TripMainAction({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ConstrainedBox(constraints: const BoxConstraints(minHeight: 54), child: child);
}

/// Khung chung của các tấm trượt RD-31: tay nắm, tiêu đề, nội dung cuộn được, nút chốt.
class TripSheetFrame extends StatelessWidget {
  const TripSheetFrame({
    super.key,
    required this.title,
    required this.onDone,
    required this.child,
    this.subtitle,
    this.error,
    this.doneLabel = L10n.done,
    this.secondary,
  });

  final String title;
  final String? subtitle;

  /// Thay [subtitle] khi có, nằm ngoài vùng cuộn nên luôn nhìn thấy.
  final String? error;
  final String doneLabel;

  /// `null` thì nút mờ.
  final VoidCallback? onDone;

  /// Nút phụ dưới nút chốt, cùng nằm ngoài vùng cuộn.
  final Widget? secondary;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Bàn phím mở thì tấm nằm trên bàn phím.
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: (MediaQuery.sizeOf(context).height - insets) * 0.85),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(AppMetrics.pill),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppTypography.titleSm),
                        if (error != null)
                          Semantics(
                            liveRegion: true,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(AppIcons.warningFill, size: 18, color: AppColors.warning),
                                const SizedBox(width: AppSpace.s2),
                                Expanded(
                                  child: Text(error!, style: AppTypography.bodySm.copyWith(color: AppColors.warning)),
                                ),
                              ],
                            ),
                          )
                        else if (subtitle != null)
                          Text(subtitle!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: L10n.close,
                    icon: const Icon(AppIcons.close),
                  ),
                ],
              ),
              Flexible(child: SingleChildScrollView(child: child)),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.s4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TripMainAction(child: AppButton(label: doneLabel, block: true, onPressed: onDone)),
                      if (secondary != null) ...[const SizedBox(height: AppSpace.s2), secondary!],
                    ],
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
