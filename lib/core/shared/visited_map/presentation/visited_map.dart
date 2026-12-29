import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_dimens.dart';
import '../../../design_system/tokens/app_illustration.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/strings.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/svg_path.dart';
import '../data/vietnam_outline.dart';
import '../domain/visited_city.dart';

/// Gom các thành phố sát nhau thành một ghim (hai thành phố gần nhau thì chung
/// một ghim, chạm vào thấy cả hai) — `pins36` của prototype.
List<List<VisitedCity>> groupPins(List<VisitedCity> cities, double zoom) {
  final groups = <List<VisitedCity>>[];
  final points = <Offset>[];
  for (final city in cities) {
    final p = Offset(mapX(city.lng), mapY(city.lat));
    final at = points.indexWhere((q) => (q - p).distance * zoom < 64);
    if (at >= 0) {
      groups[at].add(city);
    } else {
      groups.add([city]);
      points.add(p);
    }
  }
  return groups;
}

/// Bản đồ Việt Nam với ghim các thành phố đã tới (`.mp36` của prototype).
///
/// Vẽ theo khung 336 x 372 của thiết kế rồi co giãn vừa khung chứa, nên ghim
/// luôn nằm đúng nơi.
class VisitedMap extends StatelessWidget {
  const VisitedMap({
    super.key,
    required this.cities,
    this.zoom = 1,
    this.offsetX = -4,
    this.offsetY = -14,
    this.origin,
    this.showTags = false,
    this.onCity,
    this.onOpenBig,
  });

  final List<VisitedCity> cities;
  final double zoom;
  final double offsetX;
  final double offsetY;

  /// Góc trên trái của khung bản đồ tính bằng điểm trên màn; có thì thay [offsetX], [offsetY] (bản đồ lớn tự canh).
  final Offset? origin;

  /// Hiện nhãn tên thành phố dưới ghim (chỉ ở bản đồ lớn).
  final bool showTags;
  final void Function(List<VisitedCity> cities)? onCity;
  final VoidCallback? onOpenBig;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        // Co giãn khung gốc vừa khung chứa, giữ đúng tỉ lệ của thiết kế.
        final scale = math.min(width / mapWidth, height / mapHeight);
        final z = zoom * scale;
        final ox = origin?.dx ?? offsetX * scale + (width - mapWidth * scale) / 2;
        final oy = origin?.dy ?? offsetY * scale + (height - mapHeight * scale) / 2;
        final pins = groupPins(cities, z);

        return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: ColoredBox(
            color: AppIllustration.mapSea,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _MapPainter(scale: z, strokeWidth: scale / z, offset: Offset(ox, oy)),
                  ),
                ),
                for (final (name, lat, lng) in seaLabels)
                  Positioned(
                    left: ox + mapX(lng) * z,
                    top: oy + mapY(lat) * z,
                    child: FractionalTranslation(
                      translation: const Offset(-0.5, -0.5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(name, style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600, color: AppIllustration.mapSeaText)),
                          Text(L10n.meMapVietnam, style: AppTypography.captionSm.copyWith(fontWeight: FontWeight.w500, color: AppIllustration.mapSeaText)),
                        ],
                      ),
                    ),
                  ),
                for (final group in pins)
                  _Pin(
                    cities: group,
                    left: ox + mapX(group.first.lng) * z,
                    top: oy + mapY(group.first.lat) * z,
                    showTag: showTags,
                    boardWidth: width,
                    onTap: onCity == null ? null : () => onCity!(group),
                  ),
                if (onOpenBig != null)
                  Positioned(
                    right: AppSpace.s2,
                    top: AppSpace.s2,
                    child: Semantics(
                      container: true,
                      button: true,
                      label: L10n.meOpenBigMap,
                      child: Material(
                        color: AppColors.surface,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: onOpenBig,
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Icon(Icons.open_in_full, size: 22, color: AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({
    required this.cities,
    required this.left,
    required this.top,
    required this.showTag,
    required this.boardWidth,
    this.onTap,
  });

  final List<VisitedCity> cities;
  final double left;
  final double top;
  final bool showTag;
  final double boardWidth;
  final VoidCallback? onTap;

  String get _tag {
    final extra = cities.length - 1;
    return '${cities.first.name}${extra > 0 ? ' ${L10n.meAndMorePlaces(extra)}' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final label = _tag;
    final labelWidth = label.length * 3.9 + 17;
    final tagLeft = left > -21 && left < boardWidth - 21 ? left : null;
    return Positioned(
      left: left - 24,
      top: top - 24,
      child: Semantics(
        container: true,
        button: onTap != null,
        label: cities.map((c) => c.name).join(', '),
        child: GestureDetector(
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  margin: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 3),
                    color: AppColors.surfaceVariant,
                    image: cities.first.photo == null
                        ? null
                        : DecorationImage(
                            image: AssetImage('assets/photos/${cities.first.photo}.jpg'),
                            fit: BoxFit.cover,
                          ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textPrimary.withValues(alpha: 0.35),
                        offset: const Offset(0, 3),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: cities.first.photo == null
                      ? Icon(Icons.place, size: 20, color: AppColors.primary)
                      : null,
                ),
                if (cities.length > 1)
                  Positioned(
                    right: -3,
                    top: -3,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 22),
                      height: 22,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppMetrics.pill),
                      ),
                      child: Text(
                        '${cities.length}',
                        style: AppTypography.captionSm.copyWith(fontWeight: FontWeight.w700, color: AppColors.onPrimary),
                      ),
                    ),
                  ),
                if (showTag && tagLeft != null)
                  Positioned(
                    left: 24 + math.max(labelWidth, math.min(boardWidth - labelWidth, tagLeft)) - tagLeft,
                    top: 46,
                    // Nhãn vẽ lặp tên đã có ở nhãn của nút.
                    child: ExcludeSemantics(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Vẽ đường biên Việt Nam và các nước lân cận.
class _MapPainter extends CustomPainter {
  const _MapPainter({required this.scale, required this.strokeWidth, required this.offset});

  final double scale;

  /// Theo đơn vị khung: chia cho mức phóng để nét không dày lên khi phóng to (`non-scaling-stroke` của prototype).
  final double strokeWidth;
  final Offset offset;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);

    final neighbour = Paint()
      ..style = PaintingStyle.fill
      ..color = AppIllustration.mapLand;
    final neighbourLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..color = AppIllustration.mapLandLine;
    final vietnam = Paint()
      ..style = PaintingStyle.fill
      ..color = AppIllustration.mapVietnam;
    final vietnamLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..color = AppIllustration.mapVietnamLine;

    final around = parseSvgPath(neighbourOutline);
    canvas.drawPath(around, neighbour);
    canvas.drawPath(around, neighbourLine);

    final vn = parseSvgPath(vietnamOutline);
    canvas.drawPath(vn, vietnam);
    canvas.drawPath(vn, vietnamLine);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) =>
      old.scale != scale || old.strokeWidth != strokeWidth || old.offset != offset;
}
