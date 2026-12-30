import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/media/image_source_client.dart';
import '../../../../core/shared/media/presentation/media_permission_sheet.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../state/avatar_controller.dart';
import '../../state/my_profile_controller.dart';

enum _Choice { library, camera, explainCamera, useDefault }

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
    case _Choice.explainCamera:
      if (!context.mounted) return;
      final answer = await showCameraPermissionSheet(context);
      if (answer == PermissionAnswer.proceed) await avatar.pick(ImageOrigin.camera);
      if (answer == PermissionAnswer.later && context.mounted) await showPhotoSheet(context, ref);
    case _Choice.useDefault:
      await avatar.remove();
    case null:
      break;
  }
}

/// App không xin quyền đọc ảnh nên không hiện lưới ảnh trong máy; thư viện và máy ảnh là của điện thoại (ADR-AP-03).
class _PhotoSheet extends ConsumerStatefulWidget {
  const _PhotoSheet({required this.hasPhoto});

  final bool hasPhoto;

  @override
  ConsumerState<_PhotoSheet> createState() => _PhotoSheetState();
}

class _PhotoSheetState extends ConsumerState<_PhotoSheet> {
  bool _checkingCamera = false;

  /// Đọc quyền khi tấm còn mở, để chạm đúp không mở hai tấm; tấm đã đóng trước khi đọc xong thì thôi.
  Future<void> _chooseCamera() async {
    if (_checkingCamera) return;
    _checkingCamera = true;
    final granted = await ref.read(imageSourceClientProvider).hasCameraPermission();
    _checkingCamera = false;
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    Navigator.pop(context, granted ? _Choice.camera : _Choice.explainCamera);
  }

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
          _row(AppIcons.image, l10n.avatarPickLibrary, () => Navigator.pop(context, _Choice.library)),
          _row(AppIcons.camera, l10n.avatarPickCamera, _chooseCamera),
          if (widget.hasPhoto)
            _row(AppIcons.navMe, l10n.avatarUseDefault, () => Navigator.pop(context, _Choice.useDefault)),
          const SizedBox(height: AppSpace.s2),
          Text(l10n.avatarAudience, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, VoidCallback onTap) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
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
