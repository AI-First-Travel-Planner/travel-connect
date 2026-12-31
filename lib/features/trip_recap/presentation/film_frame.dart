import 'dart:math' as math;
import 'dart:ui' as ui show ClipOp, Gradient;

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
import 'film_vehicle.dart';

/// Ghim là chấm tròn viền trắng, nằm dẹt trên mặt đất.
const double _pinRadius = 9.5;
const double _pinRing = 2.5;
const double _footRadius = 15;
const double _ringWidth = 2;
const double _routeWidth = 5;
const double _casingWidth = 9;
const double _mascotWidth = 60;
const double _wideCardWidth = 320;

/// La Cà trên xe máy, số đo theo bản xem thử: mốc vị trí nằm ngang trục bánh xe.
const double _riderWidth = 66;
const Offset _riderOrigin = Offset(-32, -92);
const double _bikeWidth = 86;
const Offset _bikeOrigin = Offset(-42, -43);

/// Tuyến chưa đi.
const double _aheadOpacity = 0.35;

/// Dải trời cao 120dp ở khung cao 640dp, đặc 22% đầu rồi mờ dần.
const double _skyShare = 120 / 640;
const double _skySolid = 0.22;

/// Độ đậm của lớp tối phủ lên bản đồ sáng khi trời tối hẳn mà chưa có bản đồ tối.
const double _nightDim = 0.55;

/// Màu nền đổi dần giữa bảng sáng và bảng tối theo giờ trong phim, không theo giao diện của app.
Color _mix(double darkness, Color Function(AppColorPalette palette) pick) =>
    Color.lerp(pick(AppColorPalette.light), pick(AppColorPalette.dark), darkness)!;

/// Bảng cho chữ và biểu tượng: đổi hẳn ở giữa lúc chuyển, vì đổi dần thì có lúc chữ trùng màu nền.
AppColorPalette _ink(double darkness) => darkness < 0.5 ? AppColorPalette.light : AppColorPalette.dark;

/// Chữ màu nhấn nhạt dần về màu chữ chính ở giữa lúc chuyển: nền khi đó xám vừa, màu nhấn chìm mất.
Color _accent(double darkness, Color Function(AppColorPalette palette) pick) {
  final ink = _ink(darkness);
  return Color.lerp(ink.textPrimary, pick(ink), (darkness * 2 - 1).abs())!;
}

Color _dayColor(int dayNumber, double darkness) =>
    _mix(darkness, (p) => p.mapDay[(dayNumber - 1) % p.mapDay.length]);

/// Không vẽ lên chỗ logo của bản đồ (ADR-E05 S24).
void _clipAround(Canvas canvas, Size size, Rect? keepClear) {
  canvas.clipRect(Offset.zero & size);
  if (keepClear != null) canvas.clipRect(keepClear, clipOp: ui.ClipOp.difference);
}

/// Lớp phim trên nền bản đồ nghiêng: tuyến, ghim nằm dẹt trên mặt đất, dải trời, La Cà. Vị trí tính từ đúng camera
/// đang đặt cho bản đồ (`filmCamera`), không hỏi SDK, nên vẽ lại được vào ảnh (TASK-044).
class FilmLayer extends StatelessWidget {
  const FilmLayer({
    super.key,
    required this.timeline,
    required this.frame,
    this.keepClear,
    this.still = false,
    this.dim = 0,
  });

  final FilmTimeline timeline;
  final FilmFrame frame;

  /// Chỗ logo của bản đồ: tuyến, ghim, trời và lớp tối không vẽ đè lên.
  final Rect? keepClear;

  /// Máy bật giảm chuyển động: La Cà không nhún.
  final bool still;

  /// Độ tối phải phủ thêm lên bản đồ nền, khi bản đồ tối chưa có; 0 là không phủ.
  final double dim;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: CustomPaint(
        painter: _FilmPainter(timeline: timeline, frame: frame, keepClear: keepClear, dim: dim),
        child: _Rider(frame: frame, still: still),
      ),
    ),
  );
}

/// La Cà ở đúng chỗ đang đứng: ngồi xe máy ở chặng xe máy, còn lại đứng trên vòng tròn có biểu tượng.
class _Rider extends StatelessWidget {
  const _Rider({required this.frame, required this.still});

  final FilmFrame frame;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final bike = frame.onBike;
    final moving = frame.kind == FilmSegmentKind.move;
    final map = AppMapColors.of(Brightness.light);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final bob = !bike || still ? 0.0 : math.sin(frame.time * 11) * (moving ? 1.6 : 0.5);
        final at = Offset(size.width / 2, size.height * filmFootRatio(size) + bob);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (!bike)
              Positioned(
                key: const ValueKey('recap-foot'),
                left: at.dx - _footRadius,
                top: at.dy - _footRadius,
                child: Container(
                  width: _footRadius * 2,
                  height: _footRadius * 2,
                  decoration: BoxDecoration(
                    color: _dayColor(frame.dayNumber, frame.darkness),
                    shape: BoxShape.circle,
                    border: Border.all(color: map.mapRing, width: _ringWidth),
                    boxShadow: _shadow,
                  ),
                  child: Icon(moving ? _modeIcon(frame.move?.mode) : AppIcons.mapPinFill, size: 16, color: map.mapOnDay),
                ),
              ),
            // Khoá giữ nguyên nhân vật khi đổi giữa xe và vòng tròn, để không diễn lại động tác.
            Positioned(
              key: const ValueKey('recap-mascot'),
              left: at.dx + (bike ? _riderOrigin.dx : -_mascotWidth / 2),
              top: bike ? at.dy + _riderOrigin.dy : null,
              // Chân La Cà chờm lên mép trên vòng tròn 4dp.
              bottom: bike ? null : size.height - (at.dy - _footRadius + 4),
              child: AppMascot(size: bike ? _riderWidth : _mascotWidth, mood: MascotMood.happy),
            ),
            if (bike)
              Positioned(
                key: const ValueKey('recap-bike'),
                left: at.dx + _bikeOrigin.dx,
                top: at.dy + _bikeOrigin.dy,
                child: const FilmVehicle(width: _bikeWidth),
              ),
          ],
        );
      },
    );
  }
}

class _FilmPainter extends CustomPainter {
  const _FilmPainter({required this.timeline, required this.frame, required this.dim, this.keepClear});

  final FilmTimeline timeline;
  final FilmFrame frame;
  final double dim;
  final Rect? keepClear;

  @override
  void paint(Canvas canvas, Size size) {
    final darkness = frame.darkness;
    _clipAround(canvas, size, keepClear);
    if (dim > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = AppColorPalette.dark.background.withValues(alpha: _nightDim * dim),
      );
    }

    // Vẽ trên mặt đất rồi để ma trận chiếu ra màn: nét và chấm dẹt theo mặt đất, khớp với nền.
    final view = MapViewport.of(filmCamera(frame, size), size);
    final toScreen = view.homography;
    canvas
      ..save()
      ..transform(toScreen.canvasMatrix);

    final ahead = <(Path, Color)>[];
    final done = <(Path, Color)>[];
    for (final (index, segment) in timeline.segments.indexed) {
      final route = segment.route;
      if (route == null) continue;
      final color = _dayColor(segment.to.day.dayNumber, darkness);
      final traveled = timeline.traveled(index, frame);
      if (traveled.length < route.length || index >= frame.index) ahead.add((_path(view, route), color));
      if (traveled.length > 1) done.add((_path(view, traveled), color));
    }
    for (final (path, color) in ahead) {
      canvas.drawPath(path, _stroke(color.withValues(alpha: _aheadOpacity), _routeWidth));
    }
    // Viền trước, nét màu sau, để viền của tuyến này không đè lên tuyến khác.
    final casing = AppMapColors.of(Brightness.light).mapCasing;
    for (final (path, _) in done) {
      canvas.drawPath(path, _stroke(casing, _casingWidth));
    }
    for (final (path, color) in done) {
      canvas.drawPath(path, _stroke(color, _routeWidth));
    }

    final visible = (Offset.zero & size).inflate(_pinRadius * 2);
    final ring = AppMapColors.of(Brightness.light).mapRing;
    for (final stop in timeline.stops) {
      final at = view.ground(stop.stop.position);
      if (toScreen.weightAt(at) < MapViewport.minWeight || !visible.contains(toScreen.map(at)!)) continue;
      canvas
        ..drawCircle(at, _pinRadius, Paint()..color = ring)
        ..drawCircle(at, _pinRadius - _pinRing, Paint()..color = _dayColor(stop.day.dayNumber, darkness));
    }
    canvas.restore();

    _paintSky(canvas, size, darkness);
  }

  void _paintSky(Canvas canvas, Size size, double darkness) {
    final sky = Color.lerp(AppMapColors.light.mapSky, AppMapColors.dark.mapSky, darkness)!;
    final height = size.height * _skyShare;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, height),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, height),
          [sky, sky, sky.withValues(alpha: 0)],
          const [0, _skySolid, 1],
        ),
    );
  }

  static Path _path(MapViewport view, List<MapLatLng> points) {
    final path = Path();
    for (final piece in view.groundPath(points)) {
      path.addPolygon(piece, false);
    }
    return path;
  }

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(_FilmPainter old) =>
      old.frame != frame || old.keepClear != keepClear || old.timeline != timeline || old.dim != dim;
}

/// Lớp tối kín khung lúc sang ngày.
class _VeilPainter extends CustomPainter {
  const _VeilPainter(this.opacity, this.keepClear);

  final double opacity;
  final Rect? keepClear;

  @override
  void paint(Canvas canvas, Size size) {
    _clipAround(canvas, size, keepClear);
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColorPalette.dark.background.withValues(alpha: opacity));
  }

  @override
  bool shouldRepaint(_VeilPainter old) => old.opacity != opacity || old.keepClear != keepClear;
}

/// Thẻ ngày, đồng hồ, lớp tối và chữ lớn khi sang ngày, thẻ nơi, đặt quanh khung phim. Màu theo giờ trong phim.
class FilmLabels extends StatelessWidget {
  const FilmLabels({
    super.key,
    required this.frame,
    required this.city,
    this.forVideo = false,
    this.keepClear,
    this.bottomRoom = 0,
  });

  final FilmFrame frame;
  final String city;

  /// Khung video chỉ có tên nơi và giờ: không địa chỉ, phương tiện, quãng đường (TASK-044 AC-8).
  final bool forVideo;

  /// Chỗ logo của bản đồ: lớp tối lúc sang ngày không phủ lên.
  final Rect? keepClear;

  /// Chừa thêm ở đáy cho dòng ghi công của video.
  final double bottomRoom;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final minutes = frame.clockMinutes;
    final darkness = frame.darkness;
    final padding = EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s3, AppSpace.s3, AppSpace.s3 + bottomRoom);
    final pillText = AppTypography.label.copyWith(color: _ink(darkness).textPrimary, fontWeight: FontWeight.w600);
    return Stack(
      fit: StackFit.expand,
      children: [
        Padding(
          padding: padding,
          child: Align(
            alignment: Alignment.topCenter,
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    // Không có thì Align cao hết khung và kéo cả hàng xuống giữa.
                    heightFactor: 1,
                    child: _Pill(
                      color: _mix(darkness, (p) => p.surface),
                      children: [
                        _DayTag(l.recapDay(frame.dayNumber), _accent(darkness, (p) => p.primary)),
                        const SizedBox(width: AppSpace.s2),
                        Flexible(
                          child: Text(city, maxLines: 1, overflow: TextOverflow.ellipsis, style: pillText),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                if (minutes != null)
                  _Pill(
                    color: _mix(darkness, (p) => p.surface),
                    children: [
                      Icon(
                        darkness < 0.5 ? AppIcons.sunFill : AppIcons.moonFill,
                        size: 18,
                        color: darkness < 0.5 ? AppColorPalette.light.warning : AppColors.ai,
                      ),
                      const SizedBox(width: AppSpace.s2),
                      Text(clock(minutes), style: pillText),
                    ],
                  ),
              ],
            ),
          ),
        ),
        if (frame.veil > 0) CustomPaint(painter: _VeilPainter(frame.veil, keepClear)),
        Padding(
          padding: padding,
          child: frame.nextDayNumber == null
              ? LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth > constraints.maxHeight;
                    // Khung video vuông giữ thẻ ở đáy như khung dọc, chỉ thu gọn: tên nơi còn đủ chỗ, không che La Cà.
                    final card = _StopCard(frame: frame, forVideo: forVideo, compact: forVideo && wide);
                    if (!wide || forVideo) {
                      return Align(alignment: Alignment.bottomCenter, child: card);
                    }
                    // Khung nằm ngang quá thấp cho thẻ trải hết bề rộng: thu về góc phải cho vừa chiều cao, chừa góc
                    // trái cho logo bản đồ, chừa phía trên cho đồng hồ, chừa giữa cho La Cà.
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
                )
              : Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s4),
                    decoration: BoxDecoration(
                      color: AppOverlay.photoInk.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Text(
                      l.recapDay(frame.nextDayNumber!),
                      style: AppTypography.display.copyWith(color: AppOverlay.photoWhite),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Bóng của thẻ, lấy mực của bảng sáng để video giống nhau ở mọi giao diện.
List<BoxShadow> get _shadow => [
  BoxShadow(color: AppOverlay.photoInk.withValues(alpha: 0.06), offset: const Offset(0, 1), blurRadius: 2),
  BoxShadow(color: AppOverlay.photoInk.withValues(alpha: 0.08), offset: const Offset(0, 4), blurRadius: 14),
];

class _Pill extends StatelessWidget {
  const _Pill({required this.children, required this.color});

  final List<Widget> children;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: 6),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppMetrics.pill),
      boxShadow: _shadow,
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  );
}

class _DayTag extends StatelessWidget {
  const _DayTag(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: 2),
    decoration: BoxDecoration(
      border: Border.all(color: color),
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
    child: Text(
      text,
      style: AppTypography.captionSm.copyWith(color: color, fontWeight: FontWeight.w700),
    ),
  );
}

class _StopCard extends StatelessWidget {
  const _StopCard({required this.frame, required this.forVideo, required this.compact});

  final FilmFrame frame;
  final bool forVideo;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final stop = frame.stop.stop;
    final darkness = frame.darkness;
    final ink = _ink(darkness);
    final surface = _mix(darkness, (p) => p.surface);
    final secondary = AppTypography.caption.copyWith(color: _accent(darkness, (p) => p.textSecondary));
    final gap = compact ? 6.0 : AppSpace.s2;
    final thumb = compact ? 40.0 : 56.0;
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
              _chip(AppIcons.calendar, l.recapDay(frame.dayNumber), background: surface, foreground: ink.textPrimary),
              if (frame.kind == FilmSegmentKind.move) ...[
                if (!forVideo)
                  _chip(
                    _modeIcon(frame.move?.mode),
                    _moveText(l.recapMoving, frame.move),
                    background: _mix(darkness, (p) => p.primary),
                    foreground: ink.onPrimary,
                  ),
                _chip(
                  AppIcons.navigationArrow,
                  l.recapHeading,
                  background: _mix(darkness, (p) => p.warningContainer),
                  foreground: ink.onWarningContainer,
                ),
              ] else
                _chip(
                  AppIcons.checkCircleFill,
                  l.recapArrived,
                  background: surface,
                  foreground: _accent(darkness, (p) => p.success),
                ),
            ],
          ),
          SizedBox(height: gap),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(compact ? AppSpace.s2 : AppSpace.s3),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              boxShadow: _shadow,
            ),
            child: Row(
              children: [
                Container(
                  width: thumb,
                  height: thumb,
                  decoration: BoxDecoration(
                    color: _mix(darkness, (p) => p.surfaceVariant),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(AppIcons.mapPin, color: _accent(darkness, (p) => p.textMuted)),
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
                        style: AppTypography.titleMd.copyWith(color: ink.textPrimary),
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

  Widget _chip(IconData icon, String text, {required Color background, required Color foreground}) => _Pill(
    color: background,
    children: [
      Icon(icon, size: 16, color: foreground),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption.copyWith(color: foreground, fontWeight: FontWeight.w600),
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
