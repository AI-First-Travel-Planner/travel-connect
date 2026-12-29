import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/place_detail.dart';
import 'place_info_table.dart';

/// Ảnh đầu trang RD-06 (TASK-138): vuốt ngang từng ảnh, dòng ghi công theo ảnh đang xem.
/// Không có ảnh thì là khung theo loại, trình đọc bỏ qua.
class PlacePhotoGallery extends StatefulWidget {
  const PlacePhotoGallery({super.key, required this.place, required this.photos, required this.onOpenLink});

  final PlaceInfo place;
  final List<PlaceImage> photos;
  final void Function(Uri uri) onOpenLink;

  @override
  State<PlacePhotoGallery> createState() => _PlacePhotoGalleryState();
}

class _PlacePhotoGalleryState extends State<PlacePhotoGallery> {
  int _index = 0;

  Future<void> _openInfo(PlaceImage photo) async {
    final uri = await showAppSheet<Uri>(context: context, child: _PhotoInfoSheet(photo: photo));
    if (uri != null) widget.onOpenLink(uri);
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    if (photos.isEmpty) return _frame(PlaceKindFrame(place: widget.place, iconSize: 48));
    final l10n = context.l10n;
    final name = widget.place.name;
    final count = photos.length;
    final current = photos[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _frame(
          Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                // Dựng sẵn trang kề để vuốt sang là có ảnh.
                allowImplicitScrolling: true,
                itemCount: count,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => Semantics(
                  image: true,
                  label: count == 1
                      ? l10n.placeDetailPhotoSemantics(name)
                      : l10n.placeDetailPhotoSemanticsOf(i + 1, count, name),
                  child: PlacePhoto(photo: photos[i], place: widget.place, iconSize: 48),
                ),
              ),
              if (count > 1)
                Positioned(
                  right: AppSpace.s2,
                  bottom: AppSpace.s2,
                  child: ExcludeSemantics(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: AppSpace.s1),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Text(
                        l10n.placeDetailPhotoCounter(_index + 1, count),
                        style: AppTypography.caption.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        _CreditLine(
          photo: current,
          onTap: current.licenseUrl == null && current.sourceUrl == null ? null : () => _openInfo(current),
        ),
      ],
    );
  }

  Widget _frame(Widget child) => AspectRatio(
    aspectRatio: 16 / 9,
    child: ClipRRect(borderRadius: BorderRadius.circular(AppRadius.md), child: child),
  );
}

/// Khung theo loại nơi, thay cho ảnh khi chưa có, đang tải hoặc tải lỗi. Chỉ trang trí.
class PlaceKindFrame extends StatelessWidget {
  const PlaceKindFrame({super.key, required this.place, required this.iconSize});

  final PlaceInfo place;
  final double iconSize;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ColoredBox(
      color: AppColors.surfaceVariant,
      child: Center(child: Icon(placeKindIcon(place), size: iconSize, color: AppColors.textMuted)),
    ),
  );
}

/// Ảnh mạng của một nơi; đang tải hoặc tải lỗi thì hiện khung theo loại.
class PlacePhoto extends StatelessWidget {
  const PlacePhoto({super.key, required this.photo, required this.place, required this.iconSize});

  final PlaceImage photo;
  final PlaceInfo place;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final frame = PlaceKindFrame(place: place, iconSize: iconSize);
    return Image.network(
      photo.url.toString(),
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      frameBuilder: (_, child, loaded, _) => loaded == null ? frame : child,
      // Bắt buộc có: thiếu thì lỗi tải ảnh, có chứa URL ký, rơi vào nhật ký gỡ lỗi (TASK-138 §6.4).
      errorBuilder: (_, _, _) => frame,
    );
  }
}

/// "Ảnh: {tác giả} · {giấy phép}". [onTap] `null` thì chỉ là chữ.
class _CreditLine extends StatelessWidget {
  const _CreditLine({required this.photo, required this.onTap});

  final PlaceImage photo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Text(
      switch (photo.license) {
        final license? => l10n.placeDetailPhotoCredit(photo.author, license),
        null => l10n.placeDetailPhotoCreditOwn(photo.author),
      },
      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
    );
    if (onTap == null) {
      return Padding(padding: const EdgeInsets.only(top: AppSpace.s2), child: text);
    }
    return PlaceLinkRow(icon: AppIcons.caretRight, onTap: onTap, child: text);
  }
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

/// Tấm "Thông tin ảnh". Bấm một liên kết thì đóng tấm và trả về địa chỉ để nơi gọi mở.
class _PhotoInfoSheet extends StatelessWidget {
  const _PhotoInfoSheet({required this.photo});

  final PlaceImage photo;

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
            PlaceLinkRow(
              onTap: null,
              child: _LabelValue(label: l10n.placeDetailPhotoAuthor, value: photo.author),
            ),
            if (photo.license case final license?)
              PlaceLinkRow(
                onTap: open(photo.licenseUrl),
                child: _LabelValue(label: l10n.placeDetailPhotoLicense, value: license),
              ),
            if (photo.sourceUrl != null)
              PlaceLinkRow(
                onTap: open(photo.sourceUrl),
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
