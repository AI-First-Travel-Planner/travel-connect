import 'dart:math' as math;
import 'dart:ui' as ui show ClipOp;

import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_map_colors.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/map/map_types.dart';
import '../../../core/map/map_viewport.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_mascot.dart';
import '../domain/film_timeline.dart';
import '../domain/recap_film.dart';

const double _pinRadius = 13;
const double _footRadius = 15;
const double _ringWidth = 2;
const double _routeWidth = 5;
const double _casingWidth = 9;
const double _mascotWidth = 60;
const double _wideCardWidth = 320;

/// Tuyến chưa đi.
const double _aheadOpacity = 0.35;

Color _dayColor(int dayNumber) => AppColors.mapDay[(dayNumber - 1) % AppColors.mapDay.length];

/// Lớp phim trên nền bản đồ: tuyến, ghim, La Cà đứng giữa khung. Vị trí tính từ đúng tâm và mức phóng đang đặt cho
/// camera, không hỏi SDK, nên vẽ lại được vào ảnh (TASK-044).
class FilmLayer extends StatelessWidget {
  const FilmLayer({
    super.key,
    required this.timeline,
    required this.frame,
    this.keepClear,
    this.forVideo = false,
  });

  final FilmTimeline timeline;
  final FilmFrame frame;

  /// Chỗ logo của bản đồ: tuyến và ghim không vẽ đè lên (ADR-E05 S24).
  final Rect? keepClear;

  /// Khung video không cho biết phương tiện: dưới chân La Cà luôn là ghim (TASK-044 AC-8).
  final bool forVideo;

  @override
  Widget build(BuildContext context) {
    final map = AppMapColors.of(Theme.of(context).brightness);
    final moving = frame.kind == FilmSegmentKind.move;
    return ExcludeSemantics(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _FilmPainter(
            timeline: timeline,
            frame: frame,
            colors: map,
            keepClear: keepClear,
            numberStyle: DefaultTextStyle.of(
              context,
            ).style.merge(AppTypography.captionSm).copyWith(color: map.mapOnDay, fontWeight: FontWeight.w700),
          ),
          child: Center(
            child: SizedBox(
              width: _mascotWidth,
              height: _footRadius * 2,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    width: _footRadius * 2,
                    height: _footRadius * 2,
                    decoration: BoxDecoration(
                      color: _dayColor(frame.dayNumber),
                      shape: BoxShape.circle,
                      border: Border.all(color: map.mapRing, width: _ringWidth),
                      boxShadow: AppShadows.card,
                    ),
                    child: Icon(
                      moving && !forVideo ? _modeIcon(frame.move?.mode) : AppIcons.mapPinFill,
                      size: 16,
                      color: map.mapOnDay,
                    ),
                  ),
                  const Positioned(
                    bottom: _footRadius * 2 - 4,
                    child: AppMascot(size: _mascotWidth, mood: MascotMood.happy),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilmPainter extends CustomPainter {
  const _FilmPainter({
    required this.timeline,
    required this.frame,
    required this.colors,
    required this.numberStyle,
    this.keepClear,
  });

  final FilmTimeline timeline;
  final FilmFrame frame;
  final AppMapColors colors;
  final TextStyle numberStyle;
  final Rect? keepClear;

  @override
  void paint(Canvas canvas, Size size) {
    final view = MapViewport(center: frame.position, zoom: frame.zoom, size: size);
    canvas.clipRect(Offset.zero & size);
    if (keepClear case final rect?) canvas.clipRect(rect, clipOp: ui.ClipOp.difference);

    final ahead = <(Path, Color)>[];
    final done = <(Path, Color)>[];
    for (final (index, segment) in timeline.segments.indexed) {
      final route = segment.route;
      if (route == null) continue;
      final color = _dayColor(segment.to.day.dayNumber);
      final traveled = timeline.traveled(index, frame);
      if (traveled.length < route.length || index >= frame.index) ahead.add((_path(view, route), color));
      if (traveled.length > 1) done.add((_path(view, traveled), color));
    }
    for (final (path, color) in ahead) {
      canvas.drawPath(path, _stroke(color.withValues(alpha: _aheadOpacity), _routeWidth));
    }
    // Viền trước, nét màu sau, để viền của tuyến này không đè lên tuyến khác.
    for (final (path, _) in done) {
      canvas.drawPath(path, _stroke(colors.mapCasing, _casingWidth));
    }
    for (final (path, color) in done) {
      canvas.drawPath(path, _stroke(color, _routeWidth));
    }

    final visible = (Offset.zero & size).inflate(_pinRadius);
    for (final stop in timeline.stops) {
      final at = view.project(stop.stop.position);
      if (visible.contains(at)) _paintPin(canvas, at, stop);
    }
  }

  void _paintPin(Canvas canvas, Offset at, FilmStop stop) {
    canvas
      ..drawCircle(at, _pinRadius, Paint()..color = colors.mapRing)
      ..drawCircle(at, _pinRadius - _ringWidth, Paint()..color = _dayColor(stop.day.dayNumber));
    final number = TextPainter(
      text: TextSpan(text: '${stop.stop.order}', style: numberStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    number.paint(canvas, at - number.size.center(Offset.zero));
    number.dispose();
  }

  static Path _path(MapViewport view, List<MapLatLng> points) =>
      Path()..addPolygon(view.projectAll(points), false);

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(_FilmPainter old) =>
      old.frame != frame ||
      old.keepClear != keepClear ||
      old.timeline != timeline || old.colors != colors || old.numberStyle != numberStyle;
}

/// Thẻ ngày, đồng hồ, chữ lớn khi sang ngày và thẻ nơi, đặt quanh khung phim.
class FilmLabels extends StatelessWidget {
  const FilmLabels({super.key, required this.frame, required this.city, this.forVideo = false});

  final FilmFrame frame;
  final String city;

  /// Khung video chỉ có tên nơi và giờ: không địa chỉ, phương tiện, quãng đường (TASK-044 AC-8).
  final bool forVideo;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final minutes = frame.clockMinutes;
    return Padding(
      padding: const EdgeInsets.all(AppSpace.s3),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    // Không có thì Align cao hết khung và kéo cả hàng xuống giữa.
                    heightFactor: 1,
                    child: _Pill(
                      children: [
                        _DayTag(l.recapDay(frame.dayNumber)),
                        const SizedBox(width: AppSpace.s2),
                        Flexible(
                          child: Text(city, maxLines: 1, overflow: TextOverflow.ellipsis, style: _pillText),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                if (minutes != null)
                  _Pill(
                    children: [
                      Icon(AppIcons.sunFill, size: 18, color: AppColors.warning),
                      const SizedBox(width: AppSpace.s2),
                      Text(clock(minutes), style: _pillText),
                    ],
                  ),
              ],
            ),
          ),
          if (frame.nextDayNumber case final next?)
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s4),
                decoration: BoxDecoration(
                  color: AppOverlay.photoInk.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Text(
                  l.recapDay(next),
                  style: AppTypography.display.copyWith(color: AppOverlay.photoWhite),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final card = _StopCard(frame: frame, forVideo: forVideo);
                if (constraints.maxWidth <= constraints.maxHeight) {
                  return Align(alignment: Alignment.bottomCenter, child: card);
                }
                // Khung nằm ngang quá thấp cho thẻ trải hết bề rộng: thu về góc phải cho vừa chiều cao, chừa góc trái
                // cho logo bản đồ, chừa phía trên cho đồng hồ, chừa giữa cho La Cà.
                final width = math.min(_wideCardWidth, constraints.maxWidth / 2 - _mascotWidth);
                return Padding(
                  padding: EdgeInsets.only(top: MediaQuery.textScalerOf(context).scale(20) + AppSpace.s5),
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(width: width, child: card),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

TextStyle get _pillText =>
    AppTypography.label.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600);

class _Pill extends StatelessWidget {
  const _Pill({required this.children, this.color});

  final List<Widget> children;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: 6),
    decoration: BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(AppMetrics.pill),
      boxShadow: AppShadows.card,
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  );
}

class _DayTag extends StatelessWidget {
  const _DayTag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: 2),
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.primary),
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
    child: Text(
      text,
      style: AppTypography.captionSm.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
    ),
  );
}

class _StopCard extends StatelessWidget {
  const _StopCard({required this.frame, required this.forVideo});

  final FilmFrame frame;
  final bool forVideo;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final stop = frame.stop.stop;
    final secondary = AppTypography.caption.copyWith(color: AppColors.textSecondary);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpace.s2,
            runSpacing: AppSpace.s2,
            children: [
              _chip(AppIcons.calendar, l.recapDay(frame.dayNumber)),
              if (frame.kind == FilmSegmentKind.move) ...[
                if (!forVideo)
                  _chip(
                    _modeIcon(frame.move?.mode),
                    _moveText(l.recapMoving, frame.move),
                    background: AppColors.primary,
                    foreground: AppColors.onPrimary,
                  ),
                _chip(
                  AppIcons.navigationArrow,
                  l.recapHeading,
                  background: AppColors.warningContainer,
                  foreground: AppColors.onWarningContainer,
                ),
              ] else
                _chip(AppIcons.checkCircleFill, l.recapArrived, foreground: AppColors.success),
            ],
          ),
          const SizedBox(height: AppSpace.s2),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpace.s3),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              boxShadow: AppShadows.card,
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(AppIcons.mapPin, color: AppColors.textMuted),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stop.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                      ),
                      if (!forVideo)
                        Text(
                          stop.address ?? l.placeDetailAddressUnknown,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: secondary,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String text, {Color? background, Color? foreground}) => _Pill(
    color: background,
    children: [
      Icon(icon, size: 16, color: foreground ?? AppColors.textPrimary),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption.copyWith(
            color: foreground ?? AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}

/// "Đi bộ · 0.6 km"; thiếu phương tiện thì [unknown], thiếu quãng đường thì chỉ có tên.
String _moveText(String unknown, RecapMove? move) => [
  _modeLabel(move?.mode) ?? unknown,
  if (move?.meters case final meters?) km(meters),
].join(' · ');

String? _modeLabel(StopTravel? mode) => switch (mode) {
  StopTravel.walking => L10n.transportWalking,
  StopTravel.motorbike => L10n.transportMotorbike,
  StopTravel.taxi => L10n.transportTaxi,
  StopTravel.car => L10n.transportCar,
  StopTravel.coach => L10n.transportCoach,
  StopTravel.train => L10n.transportTrain,
  StopTravel.ferry => L10n.transportFerry,
  StopTravel.plane => L10n.transportPlane,
  null => null,
};

IconData _modeIcon(StopTravel? mode) => switch (mode) {
  StopTravel.walking => AppIcons.travelWalking,
  StopTravel.motorbike => AppIcons.travelMotorbike,
  StopTravel.taxi => AppIcons.travelTaxi,
  StopTravel.car => AppIcons.travelCar,
  StopTravel.coach => AppIcons.travelCoach,
  StopTravel.train => AppIcons.travelTrain,
  StopTravel.ferry => AppIcons.travelFerry,
  StopTravel.plane => AppIcons.travelPlane,
  null => AppIcons.path,
};
