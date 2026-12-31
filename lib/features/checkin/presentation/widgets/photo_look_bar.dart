import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../domain/photo_look.dart';
import '../../domain/photo_painter.dart';

/// Ảnh có bộ lọc và khung, vừa trong chỗ được cấp. Vẽ bằng [paintPhotoLook] nên giống bản tải.
class PhotoLookView extends StatefulWidget {
  const PhotoLookView({super.key, required this.image, required this.look, required this.caption});

  final ImageProvider image;
  final PhotoLook look;
  final PhotoCaption caption;

  @override
  State<PhotoLookView> createState() => _PhotoLookViewState();
}

class _PhotoLookViewState extends State<PhotoLookView> {
  late final _listener = ImageStreamListener(_onImage, onError: (_, _) => _onImage(null, false));
  ImageStream? _stream;
  ImageInfo? _info;
  bool _isBroken = false;

  void _onImage(ImageInfo? info, bool _) => setState(() {
    _info?.dispose();
    _info = info;
    _isBroken = info == null;
  });

  void _resolve() {
    final stream = widget.image.resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _info?.dispose();
    _info = null;
    _isBroken = false;
    _stream = stream..addListener(_listener);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(PhotoLookView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _resolve();
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _info?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _info?.image;
    if (image == null) {
      return _isBroken
          ? Icon(AppIcons.image, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant)
          : const SizedBox.expand();
    }
    final size = photoLookSize(Size(image.width.toDouble(), image.height.toDouble()), widget.look.frame);
    return Center(
      child: AspectRatio(
        aspectRatio: size.aspectRatio,
        child: RepaintBoundary(
          child: CustomPaint(painter: _LookPainter((image: image, look: widget.look, caption: widget.caption))),
        ),
      ),
    );
  }
}

class _LookPainter extends CustomPainter {
  const _LookPainter(this.photo);

  final ({ui.Image image, PhotoLook look, PhotoCaption caption}) photo;

  @override
  void paint(Canvas canvas, Size size) =>
      paintPhotoLook(canvas, size, image: photo.image, look: photo.look, caption: photo.caption);

  @override
  bool shouldRepaint(_LookPainter oldDelegate) => oldDelegate.photo != photo;
}

final _pill = BorderRadius.circular(AppSize.touchMin / 2);

/// Nút "Khung ảnh", bốn nhóm và dải bộ lọc dưới ảnh đang xem (RD-50 bước 1). Chỉ dùng trên nền tối.
class PhotoLookBar extends StatefulWidget {
  const PhotoLookBar({
    super.key,
    required this.photoId,
    required this.look,
    required this.onFilter,
    required this.onOpenFrames,
  });

  /// Ảnh đang xem. Sang ảnh khác thì mở nhóm có bộ lọc của ảnh đó.
  final String photoId;
  final PhotoLook look;
  final ValueChanged<PhotoFilter> onFilter;
  final VoidCallback onOpenFrames;

  @override
  State<PhotoLookBar> createState() => _PhotoLookBarState();
}

class _PhotoLookBarState extends State<PhotoLookBar> {
  late PhotoFilterGroup _group = widget.look.filter.group ?? PhotoFilterGroup.travel;
  final _selectedGroup = GlobalKey();
  final _selectedFilter = GlobalKey();

  @override
  void initState() {
    super.initState();
    _revealSelected();
  }

  @override
  void didUpdateWidget(PhotoLookBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.photoId == oldWidget.photoId) return;
    _group = widget.look.filter.group ?? _group;
    _revealSelected();
  }

  /// Mục đang chọn nằm ngoài màn thì cuộn tới. Cuộn riêng hai dải, không cuộn cả màn.
  void _revealSelected() => WidgetsBinding.instance.addPostFrameCallback((_) {
    for (final key in [_selectedGroup, _selectedFilter]) {
      final item = key.currentContext;
      if (item == null) continue;
      for (final policy in const [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        Scrollable.of(item).position.ensureVisible(item.findRenderObject()!, alignmentPolicy: policy);
      }
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Rail(
          children: [
            _LookButton(
              label: l10n.checkinFrame,
              icon: AppIcons.image,
              onTap: widget.onOpenFrames,
              decoration: BoxDecoration(color: AppColorPalette.dark.primaryContainer, borderRadius: _pill),
              color: AppColorPalette.dark.onPrimaryContainer,
              opensSheet: true,
            ),
            for (final group in PhotoFilterGroup.values)
              _LookButton(
                key: group == _group ? _selectedGroup : null,
                label: _groupName(l10n, group),
                isSelected: group == _group,
                onTap: () => setState(() => _group = group),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: colors.primary,
                      width: 3,
                      style: group == _group ? BorderStyle.solid : BorderStyle.none,
                    ),
                  ),
                ),
                color: group == _group ? colors.primary : colors.onSurfaceVariant,
              ),
          ],
        ),
        const SizedBox(height: AppSpace.s2),
        _Rail(
          // Sang nhóm khác thì về đầu dải.
          key: ValueKey(_group),
          children: [
            for (final filter in PhotoFilter.values)
              if (filter.group == null || filter.group == _group)
                _LookButton(
                  key: filter == widget.look.filter ? _selectedFilter : null,
                  label: _filterName(l10n, filter),
                  icon: _filterIcon(filter),
                  isSelected: filter == widget.look.filter,
                  onTap: () => widget.onFilter(filter),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    border: Border.all(
                      color: filter == widget.look.filter ? colors.primary : colors.surfaceContainerHighest,
                      width: 2,
                    ),
                    borderRadius: _pill,
                  ),
                  color: colors.onSurface,
                ),
          ],
        ),
      ],
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(spacing: AppSpace.s2, children: children),
  );
}

class _LookButton extends StatelessWidget {
  const _LookButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.decoration,
    required this.color,
    this.icon,
    this.isSelected,
    this.opensSheet = false,
  });

  final String label;
  final VoidCallback onTap;
  final BoxDecoration decoration;
  final Color color;
  final IconData? icon;

  /// `null`: nút thường, không phải mục để chọn.
  final bool? isSelected;

  /// Nút mở tấm: có mũi tên lên.
  final bool opensSheet;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    selected: isSelected,
    label: label,
    onTap: onTap,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
        decoration: decoration,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSpace.s1,
          children: [
            if (icon != null) Icon(icon, size: 20, color: color),
            Text(
              label,
              style: AppTypography.bodySm.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
            if (opensSheet) RotatedBox(quarterTurns: 2, child: Icon(AppIcons.caretDown, size: 16, color: color)),
          ],
        ),
      ),
    ),
  );
}

/// Tấm "Khung ảnh": bốn mẫu trên chính ảnh đang xem. Chọn thì đóng và trả [PhotoFrame].
class PhotoFrameSheet extends StatelessWidget {
  const PhotoFrameSheet({super.key, required this.image, required this.look, required this.caption});

  final ImageProvider image;
  final PhotoLook look;
  final PhotoCaption caption;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20, right: AppSpace.s2),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(header: true, child: Text(l10n.checkinFrame, style: AppTypography.titleMd)),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(AppIcons.x),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, AppSpace.s2, 20, AppSpace.s4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpace.s3,
              children: [
                for (final frame in PhotoFrame.values)
                  _FrameSample(
                    label: _frameName(l10n, frame),
                    isSelected: frame == look.frame,
                    onTap: () => Navigator.pop(context, frame),
                    child: PhotoLookView(image: image, look: (filter: look.filter, frame: frame), caption: caption),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FrameSample extends StatelessWidget {
  const _FrameSample({required this.label, required this.isSelected, required this.onTap, required this.child});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final shape = BorderRadius.circular(AppRadius.md);
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 128,
          child: Column(
            spacing: AppSpace.s2,
            children: [
              Container(
                height: 184,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(color: colors.surfaceContainerHighest, borderRadius: shape),
                foregroundDecoration: isSelected
                    ? BoxDecoration(border: Border.all(color: colors.primary, width: 3), borderRadius: shape)
                    : null,
                child: child,
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTypography.bodySm.copyWith(
                  color: isSelected ? colors.primary : colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _groupName(AppLocalizations l10n, PhotoFilterGroup group) => switch (group) {
  PhotoFilterGroup.travel => l10n.checkinFilterTravel,
  PhotoFilterGroup.tone => l10n.checkinFilterTone,
  PhotoFilterGroup.film => l10n.checkinFilterFilm,
  PhotoFilterGroup.mono => l10n.checkinFilterMono,
};

/// Như prototype: chỉ "Gốc" và nhóm Du lịch có biểu tượng.
IconData? _filterIcon(PhotoFilter filter) => switch (filter) {
  PhotoFilter.original => AppIcons.prohibit,
  PhotoFilter.sea => AppIcons.waves,
  PhotoFilter.dalat => AppIcons.mountains,
  PhotoFilter.oldTown => AppIcons.bank,
  PhotoFilter.food => AppIcons.forkKnife,
  _ => null,
};

String _filterName(AppLocalizations l10n, PhotoFilter filter) => switch (filter) {
  PhotoFilter.original => l10n.checkinFilterOriginal,
  PhotoFilter.sea => l10n.checkinFilterSea,
  PhotoFilter.dalat => l10n.checkinFilterDalat,
  PhotoFilter.oldTown => l10n.checkinFilterOldTown,
  PhotoFilter.food => l10n.checkinFilterFood,
  PhotoFilter.warm => l10n.checkinFilterWarm,
  PhotoFilter.cool => l10n.checkinFilterCool,
  PhotoFilter.vivid => l10n.checkinFilterVivid,
  PhotoFilter.clear => l10n.checkinFilterClear,
  PhotoFilter.oldFilm => l10n.checkinFilterOldFilm,
  PhotoFilter.faded => l10n.checkinFilterFaded,
  PhotoFilter.night => l10n.checkinFilterNight,
  PhotoFilter.mono => l10n.checkinFilterMono,
  PhotoFilter.highContrast => l10n.checkinFilterHighContrast,
  PhotoFilter.sepia => l10n.checkinFilterSepia,
};

String _frameName(AppLocalizations l10n, PhotoFrame frame) => switch (frame) {
  PhotoFrame.none => l10n.checkinFrameNone,
  PhotoFrame.instant => l10n.checkinFrameInstant,
  PhotoFrame.placeCard => l10n.checkinFramePlaceCard,
  PhotoFrame.film => l10n.checkinFrameFilm,
};
