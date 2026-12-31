import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../domain/checkin_photo.dart';
import '../../domain/photo_look.dart';
import '../../domain/photo_painter.dart';

/// Ảnh để hiện trên màn, giải mã ở cỡ vừa đủ. Ảnh lớn và ảnh nhỏ dùng chung nên chỉ giải mã một lần. `null` khi ảnh đang
/// chuẩn bị hoặc máy chủ không trả URL.
ImageProvider? checkinPhotoImage(CheckinPhoto photo) => switch (photo) {
  CheckinPhoto(:final bytes?) => ResizeImage(MemoryImage(bytes), width: 1080, policy: ResizeImagePolicy.fit),
  CheckinPhoto(:final url?) => NetworkImage(url),
  _ => null,
};

/// Dải ảnh nhỏ của bài check-in, theo thứ tự đăng (RD-50). Màu theo `Theme` nên dùng được trên nền tối và nền sáng.
class CheckinPhotoStrip extends StatelessWidget {
  const CheckinPhotoStrip({super.key, required this.photos, this.viewingId, this.onTap, this.onAdd});

  final List<CheckinPhoto> photos;

  /// Ảnh đang xem, có viền.
  final String? viewingId;

  /// `null`: dải chỉ để xem.
  final ValueChanged<CheckinPhoto>? onTap;

  /// `null`: không có ô "+".
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: AppSpace.s2,
      children: [
        for (final (i, photo) in photos.indexed)
          _Thumbnail(
            key: ValueKey(photo.id),
            photo: photo,
            number: i + 1,
            isViewing: photo.id == viewingId,
            onTap: onTap == null ? null : () => onTap!(photo),
          ),
        if (onAdd != null) _AddTile(onTap: onAdd!),
      ],
    ),
  );
}

final _shape = BorderRadius.circular(AppRadius.sm);

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    super.key,
    required this.photo,
    required this.number,
    required this.isViewing,
    required this.onTap,
  });

  final CheckinPhoto photo;
  final int number;
  final bool isViewing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final status = switch (photo.status) {
      CheckinPhotoStatus.preparing || CheckinPhotoStatus.rendering => l10n.checkinPhotoPreparing,
      CheckinPhotoStatus.uploading => l10n.checkinPhotoUploading,
      CheckinPhotoStatus.checking => l10n.checkinPhotoChecking,
      CheckinPhotoStatus.failed => l10n.checkinPhotoFailed,
      CheckinPhotoStatus.idle || CheckinPhotoStatus.ready => null,
    };
    Widget? picture;
    if (checkinPhotoImage(photo) case final image?) {
      picture = Image(image: image, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink());
      // Ảnh nhỏ chỉ có màu của bộ lọc: khung ở cỡ này không nhìn rõ.
      if (photo.look.filter != PhotoFilter.original) {
        picture = ColorFiltered(
          colorFilter: ColorFilter.matrix(photoColorMatrix(photo.look.filter)),
          child: picture,
        );
      }
    }
    return Semantics(
      container: true,
      button: onTap != null,
      image: onTap == null,
      label: [l10n.photoGridItem(number), ?status, if (isViewing) l10n.checkinPhotoViewing].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: AppSize.touchMin,
          height: AppSize.touchMin,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: colors.surfaceContainerHighest, borderRadius: _shape),
          foregroundDecoration: isViewing
              ? BoxDecoration(border: Border.all(color: colors.primary, width: 3), borderRadius: _shape)
              : null,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ?picture,
              if (status != null)
                ColoredBox(
                  color: AppOverlay.photoInk.withValues(alpha: 0.55),
                  child: Center(
                    child: photo.isBusy
                        ? SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppOverlay.photoWhite),
                          )
                        : Icon(AppIcons.warning, size: 24, color: AppOverlay.photoWhite),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      container: true,
      button: true,
      label: context.l10n.checkinAddPhoto,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: _shape,
        child: Container(
          width: AppSize.touchMin,
          height: AppSize.touchMin,
          decoration: BoxDecoration(border: Border.all(color: color, width: 2), borderRadius: _shape),
          child: Icon(AppIcons.plus, color: color),
        ),
      ),
    );
  }
}
