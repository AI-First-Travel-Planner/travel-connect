import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/media/image_source_client.dart';
import '../../../../core/media/photo_library.dart';
import '../../../../core/shared/media/presentation/media_permission_sheet.dart';
import '../../../../core/shared/media/presentation/photo_grid_sheet.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../state/avatar_controller.dart';
import '../../state/my_profile_controller.dart';

enum _Choice { grid, explainPhotos, systemPicker, camera, explainCamera, useDefault }

/// Mở tấm "Ảnh đại diện" (RD-36h) rồi làm việc đã chọn. Đang bận với ảnh thì không mở.
Future<void> showPhotoSheet(BuildContext context, WidgetRef ref) async {
  final avatar = ref.read(avatarControllerProvider.notifier);
  if (avatar.isBusy) return;
  avatar.clear();
  final hasPhoto = ref.read(myProfileControllerProvider).value?.avatar != null;
  final choice = await showAppSheet<_Choice>(context: context, child: _PhotoSheet(hasPhoto: hasPhoto));
  switch (choice) {
    case _Choice.grid:
      if (context.mounted) await _pickFromGrid(context, ref);
    case _Choice.explainPhotos:
      if (context.mounted) await _explainPhotos(context, ref);
    case _Choice.systemPicker:
      await avatar.pick(ImageOrigin.gallery);
    case _Choice.camera:
      await avatar.pick(ImageOrigin.camera);
    case _Choice.explainCamera:
      if (context.mounted) await _explainCamera(context, ref);
    case _Choice.useDefault:
      await avatar.remove();
    case null:
      break;
  }
}

Future<void> _explainCamera(BuildContext context, WidgetRef ref) async {
  final avatar = ref.read(avatarControllerProvider.notifier);
  final answer = await showCameraPermissionSheet(context);
  if (answer == PermissionAnswer.proceed) return avatar.pick(ImageOrigin.camera);
  if (!context.mounted) return;
  if (answer == PermissionAnswer.later) await showPhotoSheet(context, ref);
}

Future<void> _explainPhotos(BuildContext context, WidgetRef ref) async {
  final avatar = ref.read(avatarControllerProvider.notifier);
  final library = ref.read(photoLibraryProvider);
  final answer = await showPhotosPermissionSheet(context);
  switch (answer) {
    case PermissionAnswer.proceed:
      final access = await library.request();
      if (!context.mounted) return;
      if (access.canRead) {
        await _pickFromGrid(context, ref);
      } else {
        await avatar.pick(ImageOrigin.gallery);
      }
    case PermissionAnswer.later:
      await avatar.pick(ImageOrigin.gallery);
    case null:
      break;
  }
}

Future<void> _pickFromGrid(BuildContext context, WidgetRef ref) async {
  final avatar = ref.read(avatarControllerProvider.notifier);
  final cache = ref.read(photoCacheProvider);
  final result = await showPhotoGridSheet(context, emptyHint: context.l10n.avatarGridEmptyHint);
  switch (result) {
    case PhotoGridPicked(:final path):
      if (!await avatar.upload(path)) {
        cache
          ..clear()
          ..release();
      }
    case PhotoGridCamera(hasPermission: true):
      await avatar.pick(ImageOrigin.camera);
    case PhotoGridCamera(hasPermission: false):
      if (context.mounted) await _explainCamera(context, ref);
    case PhotoGridSystemPicker():
      await avatar.pick(ImageOrigin.gallery);
    case null:
      break;
  }
}

/// Lưới ảnh chỉ hiện khi đã cho quyền xem ảnh; từ chối thì dùng trình chọn ảnh của Android (ADR-AP-03).
class _PhotoSheet extends ConsumerStatefulWidget {
  const _PhotoSheet({required this.hasPhoto});

  final bool hasPhoto;

  @override
  ConsumerState<_PhotoSheet> createState() => _PhotoSheetState();
}

class _PhotoSheetState extends ConsumerState<_PhotoSheet> {
  bool _checking = false;

  /// Đọc quyền khi tấm còn mở, để chạm đúp không mở hai tấm; tấm đã đóng trước khi đọc xong thì thôi.
  Future<void> _choose(Future<_Choice> Function() readPermission) async {
    if (_checking) return;
    _checking = true;
    final choice = await readPermission();
    _checking = false;
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    Navigator.pop(context, choice);
  }

  Future<void> _chooseCamera() => _choose(() async {
    final granted = await ref.read(imageSourceClientProvider).hasCameraPermission();
    return granted ? _Choice.camera : _Choice.explainCamera;
  });

  Future<void> _chooseLibrary() => _choose(
    () async => switch (await ref.read(photoLibraryProvider).access()) {
      PhotoAccess.notAsked => _Choice.explainPhotos,
      PhotoAccess.denied => _Choice.systemPicker,
      PhotoAccess.limited || PhotoAccess.all => _Choice.grid,
    },
  );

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
          _row(AppIcons.image, l10n.avatarPickLibrary, _chooseLibrary),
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
