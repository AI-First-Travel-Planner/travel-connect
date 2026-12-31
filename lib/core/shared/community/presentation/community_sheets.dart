import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_dimens.dart';
import '../../../design_system/tokens/app_icons.dart';
import '../../../design_system/tokens/app_overlay.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/l10n_context.dart';
import '../../../widgets/app_widgets.dart';
import '../domain/community_models.dart';

/// Tấm chọn lý do báo cáo người, bài, bình luận (AC-KP-71.3): chạm một lý do là gửi, đóng tấm là thôi.
Future<ReportReason?> showReportSheet(BuildContext context, {required String title, required String subtitle}) =>
    showAppSheet<ReportReason>(
      context: context,
      child: Builder(
        builder: (context) {
          final l10n = context.l10n;
          return CommunitySheet(
            title: title,
            subtitle: subtitle,
            child: Column(
              children: [
                for (final reason in ReportReason.values)
                  CommunitySheetRow(
                    title: switch (reason) {
                      ReportReason.impersonation => l10n.communityReportImpersonation,
                      ReportReason.offensive => l10n.communityReportOffensive,
                      ReportReason.spam => l10n.communityReportSpam,
                      ReportReason.wrongPlaceInfo => l10n.communityReportWrongPlace,
                    },
                    onTap: () => Navigator.pop(context, reason),
                  ),
              ],
            ),
          );
        },
      ),
    );

/// Tấm "Báo cáo bài này?" dùng ở RD-60, RD-09, RD-10.
Future<ReportReason?> showReportPostSheet(BuildContext context, String authorName) => showReportSheet(
      context,
      title: context.l10n.communityReportPostTitle,
      subtitle: context.l10n.communityReportPostBody(authorName),
    );

/// Khung tấm trượt: tiêu đề, câu phụ, nút đóng; nội dung cuộn khi chữ to hoặc màn thấp.
class CommunitySheet extends StatelessWidget {
  const CommunitySheet({super.key, required this.title, this.subtitle, required this.child});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: AppSpace.s3, bottom: AppSpace.s5 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, 0, AppSpace.s2, AppSpace.s2),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.titleSm),
                      if (subtitle case final subtitle?)
                        Text(subtitle, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                AppIconButton(
                  key: const Key('community-sheet-close'),
                  icon: AppIcons.x,
                  label: context.l10n.communityClose,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Flexible(child: SingleChildScrollView(child: child)),
        ],
      ),
    );
  }
}

class CommunitySheetRow extends StatelessWidget {
  const CommunitySheetRow({super.key, required this.title, this.subtitle, this.locked = false, required this.onTap});

  final String title;
  final String? subtitle;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = locked ? AppColors.onPrimaryContainer : AppColors.textPrimary;
    return Semantics(
      button: true,
      enabled: !locked,
      child: Material(
        color: locked ? AppColors.primaryContainer : AppOverlay.transparent,
        child: InkWell(
          onTap: locked ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 68),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s2),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppTypography.titleMd.copyWith(color: foreground)),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: AppTypography.bodySm
                                .copyWith(color: locked ? foreground : AppColors.textSecondary),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.s2),
                  Icon(locked ? AppIcons.check : AppIcons.caretRight, size: 20, color: foreground),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
