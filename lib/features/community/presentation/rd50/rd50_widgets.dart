import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/widgets/place_image.dart';
import '../../data/rd50_filters.dart';
import '../../data/rd50_models.dart';

class Rd50PhotoView extends StatelessWidget {
  const Rd50PhotoView({
    super.key,
    required this.shot,
    this.placeName = 'Tên nơi',
    this.date = '',
    this.compact = false,
    this.full = false,
    this.showTag = true,
    this.constrainFrame = true,
  });

  final Rd50Photo shot;
  final String placeName;
  final String date;
  final bool compact;
  final bool full;
  final bool showTag;
  final bool constrainFrame;

  @override
  Widget build(BuildContext context) {
    final filter = Rd50Filters.colorFilterOf(shot.filter);
    final frame = shot.frame;
    final labelStyle = compact ? AppTypography.captionSm : AppTypography.bodyMd;
    final smallStyle = compact ? null : AppTypography.caption;
    final lightInk = AppColors.surface;

    Widget photo(ColorFilter? colorFilter) => ColorFiltered(
          colorFilter: colorFilter ?? ColorFilter.matrix(Rd50Filters.identity),
          child: Image.asset(
            'assets/photos/${shot.photo}.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => ColoredBox(
              color: AppColors.surfaceVariant,
              child: Center(child: Icon(Icons.landscape_outlined, color: AppColors.primary)),
            ),
          ),
        );

    if (frame == 0 || (compact && !showTag)) {
      return ClipRect(
        child: Transform(
          alignment: Alignment.center,
          transform: shot.mirror ? Matrix4.diagonal3Values(-1.0, 1.0, 1.0) : Matrix4.identity(),
          child: photo(filter),
        ),
      );
    }

    if (frame == 1) {
      final border = full ? 10.0 : (compact ? 5.0 : 10.0);
      final bottom = full ? 54.0 : (compact ? 24.0 : 54.0);
      final insetH = full ? 8.0 : (compact ? 8.0 : 8.0);
      return Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(full ? 6 : 4),
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                AppColors.textPrimary.withValues(alpha: 0.72),
                BlendMode.srcATop,
              ),
              child: Image.asset(
                'assets/photos/${shot.photo}.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
              constrainFrame ? MediaQuery.sizeOf(context).width * insetH / 100 : 8,
              constrainFrame ? MediaQuery.sizeOf(context).height * 0.07 : 12,
              constrainFrame ? MediaQuery.sizeOf(context).width * insetH / 100 : 8,
              constrainFrame ? MediaQuery.sizeOf(context).height * 0.09 : 12,
            ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(full ? 6 : 4),
                  boxShadow: AppShadows.dialog,
                ),
                padding: EdgeInsets.fromLTRB(border, border, border, bottom),
                child: ClipRect(
                  child: Transform(
                    alignment: Alignment.center,
                    transform: shot.mirror ? Matrix4.diagonal3Values(-1.0, 1.0, 1.0) : Matrix4.identity(),
                    child: photo(filter),
                  ),
                ),
              ),
            ),
          ),
          if (showTag)
            Positioned(
              left: constrainFrame ? MediaQuery.sizeOf(context).width * insetH / 100 + border + (full ? 16 : 8) : border + (full ? 16 : 8),
              right: constrainFrame ? MediaQuery.sizeOf(context).width * insetH / 100 + border + (full ? 16 : 8) : border + (full ? 16 : 8),
              bottom: constrainFrame
                  ? MediaQuery.sizeOf(context).height * 0.09 + (bottom - (compact ? 20 : 44))
                  : bottom - (compact ? 20 : 44),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      placeName,
                      style: labelStyle.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (date.isNotEmpty && !compact)
                    Flexible(child: Text(
                      date,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                    )),
                ],
              ),
            ),
        ],
      );
    }

    if (frame == 2) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Transform(
            alignment: Alignment.center,
            transform: shot.mirror ? Matrix4.diagonal3Values(-1.0, 1.0, 1.0) : Matrix4.identity(),
            child: photo(filter),
          ),
          if (showTag)
            Positioned(
              left: compact ? 6 : 14,
              right: compact ? 6 : 14,
              bottom: compact ? 6 : 14,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 14,
                  vertical: compact ? 6 : 10,
                ),
                decoration: BoxDecoration(
                  color: lightInk.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(compact ? 10 : 18),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: compact ? 12 : 20,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            placeName,
                            style: labelStyle.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (date.isNotEmpty && smallStyle != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 26, top: 2),
                        child: Text(
                          date,
                          style: smallStyle.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: AppColors.textPrimary),
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: compact ? 7 : 26),
            child: CustomPaint(painter: const _FilmStripPainter()),
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: compact ? 22 : 42),
            child: Transform(
              alignment: Alignment.center,
              transform: shot.mirror ? Matrix4.diagonal3Values(-1.0, 1.0, 1.0) : Matrix4.identity(),
              child: photo(filter),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilmStripPainter extends CustomPainter {
  const _FilmStripPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.onPrimary;
    const step = 26.0;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 12, 12), paint);
      canvas.drawRect(Rect.fromLTWH(x, size.height - 12, 12, 12), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FilmStripPainter oldDelegate) => false;
}

class Rd50Thumb extends StatelessWidget {
  const Rd50Thumb({super.key, required this.shot, this.size = 56, this.selected = false});

  final Rd50Photo shot;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: selected ? Border.all(color: AppColors.primary, width: 3) : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Rd50PhotoView(shot: shot, compact: true, showTag: false),
      );
}

class Rd50IconButton extends StatelessWidget {
  const Rd50IconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
    this.disabled = false,
    this.tonal = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool selected;
  final bool disabled;
  final bool tonal;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: !disabled,
        label: tooltip,
        child: Material(
          color: tonal ? AppColors.surface : AppColors.surface.withValues(alpha: 0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
          elevation: tonal ? AppElevation.card : 0,
          child: IconButton(
            onPressed: disabled ? null : onPressed,
            tooltip: tooltip,
            icon: Icon(
              icon,
              color: selected ? AppColors.warning : AppColors.textPrimary,
            ),
          ),
        ),
      );
}

class Rd50Chip extends StatelessWidget {
  const Rd50Chip({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.selected = false,
    this.compact = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool selected;
  final bool compact;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: selected ? AppColors.primary : AppColors.surface,
          shape: const StadiumBorder(),
          elevation: AppElevation.card,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(
                        icon,
                        size: 20,
                        color: selected ? AppColors.onPrimary : AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: AppTypography.bodyMd.copyWith(
                          color: selected ? AppColors.onPrimary : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class Rd50Sheet extends StatelessWidget {
  const Rd50Sheet({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
          boxShadow: AppShadows.sheet,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s4, AppSpace.s2),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: AppTypography.titleLg.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: AppSpace.s1),
                            Text(
                              subtitle!,
                              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: L10n.close,
                      icon: Icon(Icons.close, color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
              Flexible(child: child),
            ],
          ),
        ),
      );
}

class Rd50OptionRow extends StatelessWidget {
  const Rd50OptionRow({
    super.key,
    required this.label,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin + 12),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.s5,
                  vertical: AppSpace.s2,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: AppTypography.body.copyWith(
                              color: selected ? AppColors.primary : AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    Icon(
                      selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: selected ? AppColors.primary : AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class Rd50PlaceTile extends StatelessWidget {
  const Rd50PlaceTile({
    super.key,
    required this.place,
    required this.distance,
    required this.onTap,
  });

  final Rd50Place place;
  final String distance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: '${place.name}, $distance',
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 76),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.s4,
                  vertical: AppSpace.s2,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: SizedBox(
                        width: 56,
                        height: 56,
                        child: place.photo == null
                            ? ColoredBox(
                                color: AppColors.surfaceVariant,
                                child: Icon(Icons.place_outlined, color: AppColors.primary),
                              )
                            : PlacePhoto(name: place.photo!),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            place.name,
                            style: AppTypography.body.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            Rd50Data.addressOf(place),
                            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.s2),
                    Text(
                      distance,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class Rd50RichTextView extends StatelessWidget {
  const Rd50RichTextView({super.key, required this.text});

  final Rd50RichText text;

  @override
  Widget build(BuildContext context) {
    final base = AppTypography.body.copyWith(color: AppColors.textPrimary);
    final children = <InlineSpan>[];
    for (var i = 0; i < text.spans.length; i++) {
      final span = text.spans[i];
      if (span.bullet) children.add(const TextSpan(text: '• '));
      children.add(TextSpan(text: span.text, style: span.style(base)));
      if (i + 1 < text.spans.length) children.add(const TextSpan(text: '\n'));
    }
    return RichText(text: TextSpan(children: children));
  }
}

String rd50FormatKm(Rd50Place place) {
  final d = Rd50Data.distanceOf(place);
  return d == null ? '' : Rd50Data.kmText(d);
}

String rd50DateLabel(int offset) => Rd50Data.dayLabel(offset);
