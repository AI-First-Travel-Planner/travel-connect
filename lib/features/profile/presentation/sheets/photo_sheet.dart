import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/media/image_source_client.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../state/avatar_controller.dart';
import '../../state/my_profile_controller.dart';

enum _Choice { library, camera, useDefault }

/// Mở tấm "Ảnh đại diện" (RD-36h) rồi làm việc đã chọn. Đang bận với ảnh thì không mở.
Future<void> showPhotoSheet(BuildContext context, WidgetRef ref) async {
  final avatar = ref.read(avatarControllerProvider.notifier);
  if (avatar.isBusy) return;
  avatar.clear();
  final hasPhoto = ref.read(myProfileControllerProvider).value?.avatar != null;
  final choice = await showAppSheet<_Choice>(context: context, child: _PhotoSheet(hasPhoto: hasPhoto));
  switch (choice) {
    case _Choice.library:
      await avatar.pick(ImageOrigin.gallery);
    case _Choice.camera:
      await avatar.pick(ImageOrigin.camera);
    case _Choice.useDefault:
      await avatar.remove();
    case null:
      break;
  }
}

/// App không xin quyền đọc ảnh nên không hiện lưới ảnh trong máy; thư viện và máy ảnh là của điện thoại (ADR-AP-03).
class _PhotoSheet extends StatelessWidget {
  const _PhotoSheet({required this.hasPhoto});

  final bool hasPhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, AppSpace.s2, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(L10n.mePhotoTitle, style: AppTypography.titleMd)),
              IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(AppIcons.x),
              ),
            ],
          ),
          _row(context, AppIcons.image, l10n.avatarPickLibrary, _Choice.library),
          _row(context, AppIcons.camera, l10n.avatarPickCamera, _Choice.camera),
          if (hasPhoto) _row(context, AppIcons.navMe, l10n.avatarUseDefault, _Choice.useDefault),
          const SizedBox(height: AppSpace.s2),
          Text(l10n.avatarAudience, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, IconData icon, String label, _Choice choice) => Semantics(
    button: true,
    child: InkWell(
      onTap: () => Navigator.pop(context, choice),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: AppSpace.s4),
            Expanded(child: Text(label, style: AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    ),
  );
}
