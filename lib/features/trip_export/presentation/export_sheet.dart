import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/shared/trip_export/domain/itinerary_sheet.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import 'itinerary_table_screen.dart';

/// Tấm "Xuất lịch trình" (RD-16). Chọn kiểu xuất thì đóng tấm rồi mở màn tương ứng với đúng [sheet].
Future<void> showExportSheet(BuildContext context, ItinerarySheet sheet) async {
  final l10n = context.l10n;
  final navigator = Navigator.of(context);
  final picked = await showAppSheet<bool>(
    context: context,
    child: _ExportOptions(
      title: l10n.itineraryMenuExport,
      icon: Icons.table_chart_outlined,
      label: l10n.exportTableTitle,
      hint: l10n.exportTableHint,
    ),
  );
  if (picked != true || !navigator.mounted) return;
  await navigator.push(MaterialPageRoute<void>(builder: (_) => ItineraryTableScreen(sheet: sheet)));
}

/// Tấm "Gửi bảng lịch trình" (RD-16c); `true` khi chọn "Ứng dụng khác".
Future<bool> showSendTableSheet(BuildContext context, String fileName) async {
  final l10n = context.l10n;
  final picked = await showAppSheet<bool>(
    context: context,
    child: _ExportOptions(
      title: l10n.exportSendTitle,
      subtitle: fileName,
      icon: AppIcons.shareNetwork,
      label: l10n.exportOtherApp,
      hint: l10n.exportOtherAppHint,
    ),
  );
  return picked ?? false;
}

class _ExportOptions extends StatelessWidget {
  const _ExportOptions({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.label,
    required this.hint,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s2, AppSpace.s5),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
                  if (subtitle case final text?)
                    Text(text, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            IconButton(
              tooltip: L10n.close,
              icon: Icon(AppIcons.close, color: AppColors.textPrimary),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.s2),
        InkWell(
          onTap: () => Navigator.of(context).pop(true),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
            child: Row(
              children: [
                Container(
                  width: AppSize.touchMin,
                  height: AppSize.touchMin,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(icon, size: AppMetrics.icon, color: AppColors.primary),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                      Text(hint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                Icon(AppIcons.caretRight, size: 20, color: AppColors.textSecondary),
                const SizedBox(width: AppSpace.s2),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
