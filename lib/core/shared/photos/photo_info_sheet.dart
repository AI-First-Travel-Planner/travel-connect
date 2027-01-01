import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_dimens.dart';
import '../../design_system/tokens/app_icons.dart';
import '../../design_system/tokens/app_overlay.dart';
import '../../design_system/tokens/app_typography.dart';
import '../../l10n/l10n_context.dart';
import '../../links/external_link_opener.dart';
import '../../models/models.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/app_widgets.dart';

/// Mở tấm "Thông tin ảnh" (TASK-138, TASK-180). Bấm một liên kết thì đóng tấm và trả về địa chỉ để nơi gọi mở.
/// [placeName] hiện dưới tiêu đề; bỏ trống khi trang đã nói rõ là ảnh của nơi nào (RD-06).
Future<Uri?> showPhotoInfoSheet(
  BuildContext context, {
  String? placeName,
  required String author,
  String? license,
  Uri? licenseUrl,
  Uri? sourceUrl,
}) => showAppSheet<Uri>(
  context: context,
  child: _PhotoInfoSheet(
    placeName: placeName,
    author: author,
    license: license,
    licenseUrl: licenseUrl,
    sourceUrl: sourceUrl,
  ),
);

enum _InfoStyle { onPhoto, plain, thumb }

/// Nút ⓘ ghi công ảnh điểm đến: mở tấm "Thông tin ảnh" của [photo], rồi mở liên kết người dùng chọn. Chỉ dựng khi ảnh
/// máy chủ đang hiện.
class PhotoInfoButton extends ConsumerWidget {
  /// Nút tròn trắng đặt trên ảnh.
  const PhotoInfoButton({super.key, required this.photo, required this.placeName, this.onOpen})
    : _style = _InfoStyle.onPhoto,
      child = null;

  /// Nút ở cuối dòng danh sách, không nền.
  const PhotoInfoButton.plain({super.key, required this.photo, required this.placeName})
    : _style = _InfoStyle.plain,
      child = null,
      onOpen = null;

  /// Cả ảnh nhỏ [child] là nút, dấu ⓘ ở góc dưới phải. [child] phải cao, rộng từ 48dp.
  const PhotoInfoButton.thumb({super.key, required this.photo, required this.placeName, required Widget this.child})
    : _style = _InfoStyle.thumb,
      onOpen = null;

  final DestinationPhoto photo;
  final String placeName;
  final Widget? child;
  final _InfoStyle _style;

  /// Gọi trước khi tấm mở, vd để dừng phim đang chạy.
  final VoidCallback? onOpen;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    onOpen?.call();
    // Lấy trước khi chờ: ảnh có thể đã đổi và nút đã gỡ khi tấm đóng.
    final opener = ref.read(externalLinkOpenerProvider);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.placeDetailLinkFailed;
    final uri = await showPhotoInfoSheet(
      context,
      placeName: placeName,
      author: photo.author,
      license: photo.license,
      licenseUrl: photo.licenseUrl,
      sourceUrl: photo.sourceUrl,
    );
    if (uri == null || await opener.open(uri) || !messenger.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(failed)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = context.l10n.destinationPhotoInfo(placeName);
    final shape = _style == _InfoStyle.thumb
        ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md))
        : const CircleBorder();
    return Semantics(
      // Nút riêng: thiếu thì nhãn nhập vào thẻ hoặc dòng chứa nó.
      container: true,
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: shape,
            onTap: () => _open(context, ref),
            child: switch (_style) {
              _InfoStyle.onPhoto => SizedBox.square(
                dimension: AppSize.touchMin,
                child: Center(child: _dot(size: 32, icon: 18)),
              ),
              _InfoStyle.plain => SizedBox.square(
                dimension: AppSize.touchMin,
                child: Icon(AppIcons.info, size: AppMetrics.icon, color: AppColors.textSecondary),
              ),
              _InfoStyle.thumb => Stack(
                alignment: Alignment.bottomRight,
                children: [child!, _dot(size: 20, icon: 14)],
              ),
            },
          ),
        ),
      ),
    );
  }

  Widget _dot({required double size, required double icon}) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: AppOverlay.photoWhite, shape: BoxShape.circle),
    child: Icon(AppIcons.info, size: icon, color: AppOverlay.photoInk),
  );
}

/// Dòng bấm được cao ít nhất 48dp, [icon] ở cuối dòng. [onTap] `null` thì là dòng chữ, không có icon.
class PlaceLinkRow extends StatelessWidget {
  const PlaceLinkRow({super.key, required this.child, required this.onTap, this.icon = AppIcons.arrowSquareOut});

  final Widget child;
  final VoidCallback? onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSize.touchMin),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s1),
        child: Row(
          children: [
            Expanded(child: child),
            if (onTap != null) ...[
              const SizedBox(width: AppSpace.s2),
              ExcludeSemantics(child: Icon(icon, size: 20, color: AppColors.textSecondary)),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) return MergeSemantics(child: row);
    return Semantics(
      // Nút riêng: thiếu thì nhãn nhập vào nút trùm cả dải ảnh.
      container: true,
      button: true,
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(AppRadius.sm), child: row),
    );
  }
}

class _PhotoInfoSheet extends StatelessWidget {
  const _PhotoInfoSheet({
    required this.placeName,
    required this.author,
    required this.license,
    required this.licenseUrl,
    required this.sourceUrl,
  });

  final String? placeName;
  final String author;
  final String? license;
  final Uri? licenseUrl;
  final Uri? sourceUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    VoidCallback? open(Uri? uri) => uri == null ? null : () => Navigator.of(context).pop(uri);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, AppSpace.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.placeDetailPhotoInfo,
                    style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                  ),
                ),
                AppIconButton(
                  icon: AppIcons.x,
                  label: l10n.communityClose,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            if (placeName case final name?)
              Text(name, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
            PlaceLinkRow(
              onTap: null,
              child: _LabelValue(label: l10n.placeDetailPhotoAuthor, value: author),
            ),
            if (license case final license?)
              PlaceLinkRow(
                onTap: open(licenseUrl),
                child: _LabelValue(label: l10n.placeDetailPhotoLicense, value: license),
              ),
            if (sourceUrl != null)
              PlaceLinkRow(
                onTap: open(sourceUrl),
                child: Text(
                  l10n.placeDetailPhotoSource,
                  style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LabelValue extends StatelessWidget {
  const _LabelValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
      Text(value, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
    ],
  );
}
