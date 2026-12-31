import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_dimens.dart';
import '../design_system/tokens/app_map_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../l10n/l10n_context.dart';
import '../result/result.dart';
import '../theme/app_spacing.dart';
import '../widgets/app_button.dart';
import 'map_probe.dart';
import 'map_types.dart';
import 'map_viewport.dart';
import 'vietmap_app_map.dart';

export 'map_types.dart';

/// Điều khiển camera, trả về khi bản đồ sẵn sàng (`AppMap.onReady`).
abstract interface class AppMapController {
  /// Đưa mọi điểm vào vùng không bị che; một điểm thì canh giữa; danh sách rỗng thì không làm gì.
  Future<void> fitAll(List<MapLatLng> points, MapInsets insets);

  /// Điểm có nằm trong vùng không bị che không.
  Future<bool> isVisible(MapLatLng point, MapInsets insets);

  /// Lướt tới điểm; hệ thống bật giảm chuyển động thì nhảy thẳng.
  Future<void> ensureVisible(MapLatLng point, MapInsets insets);

  /// Đặt camera ngay, không chuyển động: tâm nằm giữa cả khung bản đồ. Dùng cho phim RD-15 (TASK-043, TASK-222).
  Future<void> moveTo(MapCamera camera);

  /// Đặt camera như [moveTo], chờ bản đồ vẽ xong rồi chụp cả vùng bản đồ, không kèm logo (TASK-044). Quá giờ chờ thì
  /// chụp phần đang có.
  Future<Result<MapSnapshot>> capture(MapCamera camera);
}

/// Ảnh chụp vùng bản đồ. [viewport] là camera và kích thước dp lúc chụp, để đặt ảnh đúng chỗ ở khung khác.
class MapSnapshot {
  const MapSnapshot({required this.image, required this.viewport});

  /// JPEG hoặc PNG.
  final Uint8List image;
  final MapViewport viewport;
}

/// Tham số một lần dựng bản đồ của nhà cung cấp. `AppMap` quyết định lúc nào dựng; bản dựng thật nằm ở
/// `vietmap_app_map.dart`, test thay bằng bản ghi lời gọi (`test/support/recording_app_map.dart`).
class AppMapPlatformArgs {
  const AppMapPlatformArgs({
    required this.mapKey,
    required this.pins,
    required this.routes,
    required this.insets,
    required this.onPinTap,
    required this.onStyleLoaded,
    this.dark = false,
    this.interactive = true,
    this.quiet = false,
  });

  final String mapKey;
  final List<MapPin> pins;
  final List<MapRoute> routes;
  final MapInsets insets;
  final ValueChanged<String> onPinTap;

  /// Gọi khi kiểu bản đồ nạp xong và ghim, tuyến đã vẽ. Có thể gọi nhiều lần; `AppMap` chỉ nhận lần đầu.
  final void Function(AppMapController controller) onStyleLoaded;

  /// Bản đồ nền tối (công tắc "Giao diện tối" của app đang bật).
  final bool dark;

  /// `false` thì người dùng không kéo, phóng được.
  final bool interactive;

  /// Ẩn lớp địa điểm, biển số đường của bản đồ nền (`quietLayerIds`).
  final bool quiet;
}

typedef AppMapPlatformBuilder = Widget Function(
  BuildContext context,
  AppMapPlatformArgs args,
);

/// Khoá `public tile` của Vietmap, truyền bằng `--dart-define` (ADR-E05 S20). Không dùng khoá `default` của Backend.
final mapKeyProvider = Provider<String>(
  (ref) => const String.fromEnvironment('VIETMAP_TILE_KEY'),
);

final mapKeyProbeProvider = Provider<MapKeyProber>(
  (ref) => MapKeyProbe().check,
);

final appMapBuilderProvider = Provider<AppMapPlatformBuilder>(
  (ref) => buildVietmapMap,
);

/// Kết quả `ok` của kiểm khoá giữ trong cả phiên (ADR-E05 S23: tối đa hai yêu cầu mỗi phiên cho việc kiểm).
class MapKeySession {
  bool verified = false;
}

final mapKeySessionProvider = Provider<MapKeySession>((ref) => MapKeySession());

const _loadTimeout = Duration(seconds: 15);
const _probeTimeout = Duration(seconds: 10);

enum _Phase {
  probing,
  keyEmpty,
  keyRejected,
  unavailable,
  mounting,
  timedOut,
  ready,
}

/// Vùng bản đồ. Quy tắc nhà cung cấp, quyền, log, khoá nằm ở TASK-031; màn dùng widget này, không import SDK.
class AppMap extends ConsumerStatefulWidget {
  const AppMap({
    super.key,
    required this.pins,
    required this.routes,
    required this.insets,
    required this.onPinTap,
    required this.onReady,
    this.reloadCount = 0,
    this.dark = false,
    this.interactive = true,
    this.semanticsLabel,
    this.quiet = false,
  });

  final List<MapPin> pins;
  final List<MapRoute> routes;
  final MapInsets insets;
  final ValueChanged<String> onPinTap;
  final ValueChanged<AppMapController> onReady;

  /// Nhãn cho trình đọc màn hình; không truyền thì đọc là bản đồ kéo được.
  final String? semanticsLabel;

  /// Màn tăng số này để yêu cầu nạp lại. Chỉ có tác dụng khi đang lỗi có thể thử lại.
  final int reloadCount;

  /// Dùng kiểu bản đồ tối. Đổi giá trị này lúc đang chạy thì dựng lại bản đồ với kiểu mới.
  final bool dark;

  /// `false` thì camera chỉ đổi theo `AppMapController`, người dùng không kéo, phóng được.
  final bool interactive;

  /// Bản đồ nền chỉ còn đường, nước và tên; ẩn địa điểm, biển số đường (phim RD-15).
  final bool quiet;

  @override
  ConsumerState<AppMap> createState() => _AppMapState();
}

class _AppMapState extends ConsumerState<AppMap> {
  _Phase _phase = _Phase.probing;
  int _mountId = 0;
  int _generation = 0;
  bool _readyCalled = false;
  Timer? _loadTimer;

  @override
  void initState() {
    super.initState();
    final key = ref.read(mapKeyProvider);
    if (key.isEmpty) {
      _phase = _Phase.keyEmpty;
    } else if (ref.read(mapKeySessionProvider).verified) {
      _beginMount();
    } else {
      _runProbe(key);
    }
  }

  @override
  void didUpdateWidget(AppMap old) {
    super.didUpdateWidget(old);
    if (widget.reloadCount != old.reloadCount) _retry();
    // Kiểu nền đổi: dựng lại SDK với kiểu mới. Chưa có SDK (đang dò khoá, báo lỗi) thì lần dựng sau tự dùng kiểu mới.
    if (widget.dark != old.dark && _hasSdk) _beginMount();
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    super.dispose();
  }

  bool get _hasSdk =>
      _phase == _Phase.mounting ||
      _phase == _Phase.timedOut ||
      _phase == _Phase.ready;

  bool get _canRetry =>
      _phase == _Phase.unavailable || _phase == _Phase.timedOut;

  void _retry() {
    if (!_canRetry) return;
    _loadTimer?.cancel();
    setState(() => _phase = _Phase.probing);
    _runProbe(ref.read(mapKeyProvider));
  }

  Future<void> _runProbe(String key) async {
    final generation = ++_generation;
    MapKeyStatus status;
    try {
      status = await ref.read(mapKeyProbeProvider)(key).timeout(_probeTimeout);
    } catch (_) {
      status = MapKeyStatus.unavailable;
    }
    if (!mounted || generation != _generation) return;
    switch (status) {
      case MapKeyStatus.ok:
        ref.read(mapKeySessionProvider).verified = true;
        setState(_beginMount);
      case MapKeyStatus.keyRejected:
        setState(() => _phase = _Phase.keyRejected);
      case MapKeyStatus.unavailable:
        setState(() => _phase = _Phase.unavailable);
    }
  }

  void _beginMount() {
    _phase = _Phase.mounting;
    _mountId++;
    _readyCalled = false;
    _loadTimer?.cancel();
    _loadTimer = Timer(_loadTimeout, () {
      if (mounted && _phase == _Phase.mounting) {
        setState(() => _phase = _Phase.timedOut);
      }
    });
  }

  void _onStyleLoaded(AppMapController controller) {
    if (!mounted) return;
    _loadTimer?.cancel();
    if (_phase == _Phase.mounting || _phase == _Phase.timedOut) {
      setState(() => _phase = _Phase.ready);
    }
    if (_readyCalled) {
      return;
    }
    _readyCalled = true;
    widget.onReady(controller);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticsLabel ?? context.l10n.mapSemanticsLabel,
      container: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_hasSdk)
            KeyedSubtree(
              key: ValueKey(_mountId),
              child: ref.watch(appMapBuilderProvider)(
                context,
                AppMapPlatformArgs(
                  mapKey: ref.read(mapKeyProvider),
                  pins: widget.pins,
                  routes: widget.routes,
                  insets: widget.insets,
                  onPinTap: widget.onPinTap,
                  onStyleLoaded: _onStyleLoaded,
                  dark: widget.dark,
                  interactive: widget.interactive,
                  quiet: widget.quiet,
                ),
              ),
            ),
          if (_phase != _Phase.ready) _overlay(context),
        ],
      ),
    );
  }

  Widget _overlay(BuildContext context) {
    final loading = _phase == _Phase.probing || _phase == _Phase.mounting;
    if (loading) {
      return Semantics(
        label: context.l10n.stateLoading,
        child: ColoredBox(
          color: AppColors.surfaceVariant,
          child: const SizedBox.expand(),
        ),
      );
    }
    return ColoredBox(
      color: AppColors.surfaceVariant,
      child: Padding(
        padding: EdgeInsets.only(
          top: widget.insets.top,
          bottom: widget.insets.bottom,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.mapLoadFailed,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (_canRetry) ...[
                const SizedBox(height: AppSpace.s3),
                AppButton(
                  label: context.l10n.stateRetry,
                  variant: AppButtonVariant.tonal,
                  onPressed: _retry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ghim tròn đánh số hoặc có biểu tượng. Là widget Flutter nên trình đọc màn hình đọc được từng ghim và test không cần SDK.
/// Ghim đang chọn có thẻ nổi ngay trên ghim (TASK-143): tên, địa chỉ, ngày; thẻ không nhận chạm và không đọc riêng.
class MapPinMarker extends StatefulWidget {
  const MapPinMarker({
    super.key,
    required this.pin,
    required this.onPinTap,
    this.enterDelay,
    this.showName = false,
    this.onTapUp,
  });

  final MapPin pin;
  final ValueChanged<String> onPinTap;

  /// Có thì ghim nảy ra lúc mới xuất hiện, sau khoảng chờ này. Vắng thì hiện ngay.
  final Duration? enterDelay;

  /// Hiện tên dưới ghim; chỉ ghim có biểu tượng.
  final bool showName;

  /// Có thì nhận điểm chạm thay cho [onPinTap], để lớp ghim tự chọn ghim gần nhất khi vùng chạm chồng nhau.
  final GestureTapUpCallback? onTapUp;

  /// Vùng chạm.
  static const double box = 48;

  /// Nửa bề ngang ghim chưa chọn, tính cả viền.
  static const double radius = 15;

  /// Bề ngang tối đa của tên, và khoảng hở giữa ghim với tên.
  static const double nameMaxWidth = 112;
  static const double nameGap = 2;

  static TextStyle get nameStyle => AppTypography.captionSm.copyWith(
    color: AppColors.textPrimary,
    fontWeight: FontWeight.w600,
    // Viền chữ cùng màu nền để tên đọc được trên mọi nền bản đồ.
    shadows: [for (var i = 0; i < 3; i++) Shadow(color: AppColors.surface, blurRadius: 3)],
  );

  @override
  State<MapPinMarker> createState() => _MapPinMarkerState();
}

class _MapPinMarkerState extends State<MapPinMarker> with SingleTickerProviderStateMixin {
  late final AnimationController _enter;
  late final Animation<double> _enterScale;

  @override
  void initState() {
    super.initState();
    final delay = widget.enterDelay ?? Duration.zero;
    final total = delay + AppMotion.slow;
    _enter = AnimationController(vsync: this, duration: total, value: widget.enterDelay == null ? 1 : 0);
    _enterScale = CurvedAnimation(
      parent: _enter,
      curve: Interval(delay.inMicroseconds / total.inMicroseconds, 1, curve: Curves.easeOutBack),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1;
    } else if (!_enter.isCompleted && !_enter.isAnimating) {
      _enter.forward();
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pin = widget.pin;
    final colors = AppColors.mapDay;
    final color = colors[pin.colorIndex % colors.length];
    final map = AppMapColors.of(Theme.of(context).brightness);
    final diameter = pin.selected ? 40.0 : 30.0;
    final marker = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTapUp == null ? () => widget.onPinTap(pin.id) : null,
      onTapUp: widget.onTapUp,
      child: SizedBox(
        width: MapPinMarker.box,
        height: MapPinMarker.box,
        child: Center(
          child: ScaleTransition(
            key: const ValueKey('map-pin-enter'),
            scale: _enterScale,
            child: AnimatedContainer(
              key: const ValueKey('map-pin-dot'),
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.spring,
              curve: Curves.easeOutBack,
              width: diameter,
              height: diameter,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: map.mapRing, width: 3),
              ),
              child: pin.icon != null
                  ? Icon(pin.icon, size: 16, color: map.mapOnDay)
                  : Text(
                      pin.label,
                      style: AppTypography.label.copyWith(
                        color: map.mapOnDay,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      label: pin.icon != null ? pin.title : context.l10n.mapPinSemantics(pin.label, pin.title),
      // Trình đọc màn hình mở đúng ghim đang đọc, không qua điểm chạm.
      onTap: widget.onTapUp == null ? null : () => widget.onPinTap(pin.id),
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          marker,
          if (widget.showName)
            Positioned(
              top: MapPinMarker.box / 2 + MapPinMarker.radius + MapPinMarker.nameGap,
              left: (MapPinMarker.box - MapPinMarker.nameMaxWidth) / 2,
              width: MapPinMarker.nameMaxWidth,
              child: IgnorePointer(
                child: Text(
                  pin.title,
                  key: ValueKey('map-pin-name-${pin.id}'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: MapPinMarker.nameStyle,
                ),
              ),
            ),
          if (pin.hasCallout)
            Positioned(
              left: 0,
              right: 0,
              // Cao đúng một ô ghim: OverflowBox bên trong cần khung hữu hạn, thẻ tràn lên phía trên.
              height: MapPinMarker.box,
              bottom: MapPinMarker.box - (MapPinMarker.box - diameter) / 2 + _PinCallout.gap,
              child: _PinCallout(pin: pin, color: color),
            ),
        ],
      ),
    );
  }
}

/// Thẻ nổi và mũi nhọn, bung ra từ phía ghim. Thẻ có thể dịch ngang để nằm trong màn, mũi nhọn luôn ở giữa ghim.
class _PinCallout extends StatefulWidget {
  const _PinCallout({required this.pin, required this.color});

  final MapPin pin;
  final Color color;

  static const double gap = 6;

  /// Bề ngang tối đa ở cỡ chữ 100%; cỡ chữ lớn thì nở theo, không quá 70% màn.
  static const double _maxWidth = 212;
  static const Size _arrow = Size(14, 8);

  @override
  State<_PinCallout> createState() => _PinCalloutState();
}

class _PinCalloutState extends State<_PinCallout> with SingleTickerProviderStateMixin {
  late final AnimationController _show = AnimationController(vsync: this, duration: AppMotion.base);
  late final Animation<double> _fade = CurvedAnimation(parent: _show, curve: AppMotion.easeStandard);
  late final Animation<double> _grow = Tween<double>(begin: 0.9, end: 1).animate(_fade);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _show.value = 1;
    } else if (!_show.isCompleted && !_show.isAnimating) {
      _show.forward();
    }
  }

  @override
  void dispose() {
    _show.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final textScale = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            OverflowBox(
              alignment: Alignment.bottomCenter,
              minWidth: 0,
              maxWidth: math.min(_PinCallout._maxWidth * textScale, screenWidth * 0.7),
              minHeight: 0,
              maxHeight: double.infinity,
              child: MapPinCallout(
                screenWidth: screenWidth,
                child: FadeTransition(
                  key: const ValueKey('map-callout-card-fade'),
                  opacity: _fade,
                  child: ScaleTransition(
                    scale: _grow,
                    alignment: Alignment.bottomCenter,
                    child: _CalloutCard(pin: widget.pin, color: widget.color),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              height: _PinCallout._arrow.height,
              // Chồng lên viền dưới của thẻ đúng bề dày viền để hai phần liền nhau.
              bottom: _CalloutCard.borderWidth - _PinCallout._arrow.height,
              child: Center(
                child: FadeTransition(
                  opacity: _fade,
                  child: CustomPaint(
                    key: const ValueKey('map-callout-arrow'),
                    size: _PinCallout._arrow,
                    painter: _ArrowPainter(fill: AppColors.surface, border: widget.color),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({required this.fill, required this.border});

  final Color fill;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height - 1)
      ..lineTo(size.width, 0);
    canvas
      ..drawPath(path, Paint()..color = fill)
      ..drawPath(
        path,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = _CalloutCard.borderWidth,
      );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.fill != fill || old.border != border;
}

class _CalloutCard extends StatelessWidget {
  const _CalloutCard({required this.pin, required this.color});

  final MapPin pin;

  /// Màu ngày, cùng màu nét tuyến.
  final Color color;

  static const double borderWidth = 2;
  static const double _radius = 12;

  @override
  Widget build(BuildContext context) {
    final small = AppTypography.captionSm.copyWith(color: AppColors.textSecondary);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: color, width: borderWidth),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pin.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
          ),
          Text(pin.calloutSubtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
          Text(pin.calloutMeta!, maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
        ],
      ),
    );
  }
}

/// Giữ thẻ nổi trong màn: ghim sát mép thì thẻ dịch vào trong lúc vẽ, ghim không dịch (TASK-143 §6).
/// Dịch ở bước vẽ vì chỉ lúc đó mới biết vị trí trên màn của ghim, và bản đồ dời ghim liên tục khi kéo.
class MapPinCallout extends SingleChildRenderObjectWidget {
  const MapPinCallout({
    super.key,
    required this.screenWidth,
    this.margin = AppSpace.s2,
    super.child,
  });

  final double screenWidth;
  final double margin;

  @override
  RenderCalloutShift createRenderObject(BuildContext context) =>
      RenderCalloutShift(screenWidth, margin);

  @override
  void updateRenderObject(BuildContext context, RenderCalloutShift renderObject) {
    renderObject
      ..screenWidth = screenWidth
      ..margin = margin;
  }
}

class RenderCalloutShift extends RenderShiftedBox {
  RenderCalloutShift(this._screenWidth, this._margin) : super(null);

  double _screenWidth;
  double _margin;

  /// Độ dịch ngang của lần vẽ gần nhất; dương là dịch sang phải.
  double paintShift = 0;

  set screenWidth(double value) {
    if (value == _screenWidth) return;
    _screenWidth = value;
    markNeedsPaint();
  }

  set margin(double value) {
    if (value == _margin) return;
    _margin = value;
    markNeedsPaint();
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(child.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    final left = localToGlobal(Offset.zero).dx;
    final right = left + size.width;
    var shift = 0.0;
    if (left < _margin) {
      shift = _margin - left;
    } else if (right > _screenWidth - _margin) {
      shift = _screenWidth - _margin - right;
    }
    paintShift = shift;
    context.paintChild(child, offset + Offset(shift, 0));
  }

  /// Báo cho `localToGlobal` của con (và test) biết con được vẽ lệch `paintShift`.
  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    super.applyPaintTransform(child, transform);
    transform.translateByDouble(paintShift, 0, 0, 1);
  }
}
