import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_dimens.dart';
import '../../../design_system/tokens/app_icons.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/l10n_context.dart';
import '../../../widgets/app_widgets.dart';

/// Người dùng trả lời tấm giải thích quyền; đóng tấm thì không có trả lời.
enum PermissionAnswer { proceed, later }

/// Giải thích vì sao cần máy ảnh, trước hộp xin quyền của Android (NFR-06, TASK-177). Chỉ mở khi chưa có quyền.
Future<PermissionAnswer?> showCameraPermissionSheet(BuildContext context) =>
    showAppSheet<PermissionAnswer>(context: context, child: const _CameraPermissionSheet());

class _CameraPermissionSheet extends StatelessWidget {
  const _CameraPermissionSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, AppSpace.s2, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.cameraPermissionTitle, style: AppTypography.titleMd)),
              IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(AppIcons.x),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s2),
          Text(l10n.cameraPermissionBody, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpace.s4),
          AppButton(
            label: l10n.permissionContinue,
            block: true,
            onPressed: () => Navigator.pop(context, PermissionAnswer.proceed),
          ),
          const SizedBox(height: AppSpace.s2),
          AppButton(
            label: l10n.permissionLater,
            variant: AppButtonVariant.text,
            block: true,
            onPressed: () => Navigator.pop(context, PermissionAnswer.later),
          ),
        ],
      ),
    );
  }
}
