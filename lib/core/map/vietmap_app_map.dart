// File duy nhất import `vietmap_flutter_gl` (rule 03 luật 4, AC-19). Đổi nhà cung cấp chỉ sửa file này.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_map_colors.dart';
import '../result/failure.dart';
import '../result/result.dart';
import 'app_map.dart';
import 'map_probe.dart';
import 'map_viewport.dart';
import 'pin_layer.dart';

/// Bản dựng thật của `appMapBuilderProvider`.
Widget buildVietmapMap(BuildContext context, AppMapPlatformArgs args) =>
    _VietmapView(args: args);

/// Điểm giữa nước Việt Nam, khung nhìn ban đầu trước khi màn gọi `fitAll`.
const _initialTarget = LatLng(16.0, 106.0);
const _initialZoom = 5.0;
const _singlePointSpan = 0.003;

LatLng _toLatLng(MapLatLng p) => LatLng(p.lat, p.lng);

/// Một nét vẽ của tuyến: nét viền rộng nằm dưới, nét màu ngày nằm trên (TASK-143 FR-T143-4).
@immutable
class RouteStroke {
  const RouteStroke({required this.points, required this.color, required this.width});

  final List<MapLatLng> points;
  final Color color;
  final double width;
}

const double _routeWidth = 5;
const double _casingWidth = 9;

/// Dựng danh sách nét vẽ, không phụ thuộc SDK để test được. Mọi viền đứng trước mọi nét màu để viền không đè lên
/// tuyến khác. Tuyến dưới hai điểm bị bỏ: không vẽ đường thẳng thay.
List<RouteStroke> buildRoutePolylines(
  List<MapRoute> routes,
  List<Color> dayColors,
  Color casing,
) {
  final drawable = [for (final r in routes) if (r.points.length >= 2) r];
  return [
    for (final r in drawable) RouteStroke(points: r.points, color: casing, width: _casingWidth),
    for (final r in drawable)
      RouteStroke(points: r.points, color: dayColors[r.colorIndex % dayColors.length], width: _routeWidth),
  ];
}

class _VietmapView extends StatefulWidget {
  const _VietmapView({required this.args});

  final AppMapPlatformArgs args;

  @override
  State<_VietmapView> createState() => _VietmapViewState();
}

class _VietmapViewState extends State<_VietmapView> {
  VietmapController? _controller;
  _VietmapAppMapController? _facade;
  bool _styleHandled = false;
  bool _ready = false;
  Future<void> _drawing = Future.value();

  @override
  void didUpdateWidget(_VietmapView old) {
    super.didUpdateWidget(old);
    // Chặn theo `_styleHandled`, không theo `_ready`: `_drawing` đã nối tiếp các lần vẽ nên lần đổi giữa chừng không mất.
    if (!_styleHandled) return;
    if (!listEquals(old.args.routes, widget.args.routes)) _redrawRoutes();
  }

  @override
  void dispose() {
    _facade?.disposed = true;
    _controller = null;
    super.dispose();
  }

  Future<void> _onStyleLoaded() async {
    final controller = _controller;
    if (controller == null || !mounted) return;
    if (_styleHandled) {
      // Plugin dựng lại bộ quản lý tuyến mỗi lần SDK nạp kiểu bản đồ (ví dụ sau khi mất mạng rồi có lại):
      // tuyến đã vẽ mất theo. Vẽ lại, nhưng không báo sẵn sàng lần nữa (Sang chốt 26/12/2026).
      await _hideNoise();
      await _redrawRoutes();
      return;
    }
    _styleHandled = true;
    // Ẩn xong mới báo sẵn sàng, để ảnh chụp đầu tiên không dính lớp phải ẩn.
    await _hideNoise();
    await _redrawRoutes();
    if (!mounted) return;
    setState(() => _ready = true);
    widget.args.onStyleLoaded(_facade!);
  }

  Future<void> _hideNoise() async {
    final controller = _controller;
    if (!widget.args.quiet || controller == null || !mounted) return;
    try {
      final ids = await controller.getLayerIds();
      for (final id in quietLayerIds(ids.whereType<String>(), quiet: true)) {
        await controller.setLayerVisibility(id, false);
      }
    } catch (e) {
      // Không ẩn được thì bản đồ chỉ nhiều chữ hơn, không chặn phim. Chỉ ghi kiểu lỗi.
      if (kDebugMode) debugPrint('Ẩn lớp bản đồ lỗi: ${e.runtimeType}');
    }
  }

  Future<void> _redrawRoutes() {
    // Nối tiếp các lần vẽ. Mỗi lần xoá hết tuyến rồi vẽ lại từ đầu: seam là chủ duy nhất của tuyến, và plugin tạo
    // bộ quản lý mới mỗi lần nạp kiểu bản đồ nên danh sách `Line` giữ từ trước có thể trỏ vào bộ cũ.
    return _drawing = _drawing.then((_) async {
      try {
        await _drawRoutes();
      } catch (e) {
        // Plugin dựng lại bộ quản lý tuyến mỗi lần SDK nạp kiểu bản đồ, trong lúc đó gọi vẽ có thể ném lỗi.
        // Lỗi vẽ tuyến không được làm hỏng chuỗi vẽ, chặn ghim hiện hay chặn `onReady`.
        // Chỉ ghi kiểu lỗi, không ghi nội dung vì có thể chứa URL kèm khoá.
        if (kDebugMode) debugPrint('Vẽ tuyến lỗi: ${e.runtimeType}');
      }
    });
  }

  Future<void> _drawRoutes() async {
    final controller = _controller;
    if (controller == null || !mounted) return;
    await controller.clearPolylines();
    if (!mounted) return;
    final strokes = buildRoutePolylines(
      widget.args.routes,
      AppColors.mapDay,
      AppMapColors.of(widget.args.dark ? Brightness.dark : Brightness.light).mapCasing,
    );
    final options = [
      for (final stroke in strokes)
        PolylineOptions(
          geometry: [for (final p in stroke.points) _toLatLng(p)],
          polylineColor: stroke.color,
          polylineWidth: stroke.width,
        ),
    ];
    if (options.isNotEmpty) await controller.addPolylines(options);
  }

  @override
  Widget build(BuildContext context) {
    final args = widget.args;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        _facade?.update(
          size: constraints.biggest,
          dpr: dpr,
          reduceMotion: reduceMotion,
        );
        final controller = _controller;
        return Stack(
          children: [
            VietmapGL(
              styleString: vietmapStyleUrl(args.mapKey, dark: args.dark),
              initialCameraPosition: const CameraPosition(
                target: _initialTarget,
                zoom: _initialZoom,
              ),
              trackCameraPosition: true,
              myLocationEnabled: false,
              rotateGesturesEnabled: false,
              tiltGesturesEnabled: false,
              scrollGesturesEnabled: args.interactive,
              zoomGesturesEnabled: args.interactive,
              logoViewMargins: math.Point(12, args.insets.bottom + 12),
              attributionButtonMargins: math.Point(12, args.insets.bottom + 12),
              onMapCreated: (c) {
                _controller = c;
                _facade = _VietmapAppMapController(c)
                  ..update(
                    size: constraints.biggest,
                    dpr: dpr,
                    reduceMotion: reduceMotion,
                  );
              },
              onStyleLoadedCallback: _onStyleLoaded,
              onMapIdle: () => _facade?.onIdle(),
            ),
            if (_ready && controller != null)
              PinLayer(
                pins: args.pins,
                camera: controller,
                onPinTap: args.onPinTap,
                project: (points) async {
                  final pixels = await controller.toScreenLocationBatch([for (final p in points) _toLatLng(p)]);
                  // Chờ khung bản đồ native vẽ xong, như `MarkerLayer` của plugin, để ghim không chạy trước nền.
                  await Future<void>.delayed(const Duration(milliseconds: 20));
                  // SDK trả điểm ảnh của máy; đổi về dp.
                  return [for (final p in pixels) Offset(p.x / dpr, p.y / dpr)];
                },
              ),
          ],
        );
      },
    );
  }
}

class _VietmapAppMapController implements AppMapController {
  _VietmapAppMapController(this._controller);

  final VietmapController _controller;
  Size _size = Size.zero;
  double _dpr = 1;
  bool _reduceMotion = false;

  /// Bản đồ đã bị gỡ: màn còn giữ controller mà gọi vào thì không làm gì.
  bool disposed = false;

  void update({
    required Size size,
    required double dpr,
    required bool reduceMotion,
  }) {
    _size = size;
    _dpr = dpr;
    _reduceMotion = reduceMotion;
  }

  @override
  Future<void> fitAll(List<MapLatLng> points, MapInsets insets) async {
    if (points.isEmpty || disposed) return;
    var south = points.first.lat, north = points.first.lat;
    var west = points.first.lng, east = points.first.lng;
    for (final p in points) {
      south = math.min(south, p.lat);
      north = math.max(north, p.lat);
      west = math.min(west, p.lng);
      east = math.max(east, p.lng);
    }
    if (points.length == 1 || (north == south && east == west)) {
      // Một điểm: mở khung nhỏ quanh điểm để padding canh giữa trong vùng không bị che.
      south -= _singlePointSpan;
      north += _singlePointSpan;
      west -= _singlePointSpan;
      east += _singlePointSpan;
    }
    final padding = _size.isEmpty ? insets : fitPadding(_size, insets);
    final update = CameraUpdate.newLatLngBounds(
      LatLngBounds(
        southwest: LatLng(south, west),
        northeast: LatLng(north, east),
      ),
      left: 48,
      top: padding.top,
      right: 48,
      bottom: padding.bottom,
    );
    await _move(update);
  }

  @override
  Future<bool> isVisible(MapLatLng point, MapInsets insets) async {
    if (_size.isEmpty || disposed) return false;
    final pixel = await _controller.toScreenLocation(_toLatLng(point));
    if (disposed) return false;
    // SDK trả điểm ảnh của máy; đổi về dp để so với vùng không bị che.
    return pinIsClear(Offset(pixel.x / _dpr, pixel.y / _dpr), _size, insets);
  }

  @override
  Future<void> ensureVisible(MapLatLng point, MapInsets insets) async {
    if (disposed) return;
    final pixel = await _controller.toScreenLocation(_toLatLng(point));
    if (disposed) return;
    final center = cameraCenterFor(Offset(pixel.x / _dpr, pixel.y / _dpr), _size, insets);
    final target = await _controller.toLatLng(math.Point(center.dx * _dpr, center.dy * _dpr));
    if (disposed) return;
    await _move(CameraUpdate.newLatLng(target));
  }

  @override
  Future<void> moveTo(MapCamera camera) async {
    if (disposed) return;
    await _controller.moveCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: _toLatLng(camera.center),
          zoom: camera.zoom,
          tilt: camera.pitch,
          bearing: camera.bearing % 360,
        ),
      ),
    );
  }

  static const _idleTimeout = Duration(seconds: 2);

  /// Khung cuối báo vẽ xong trước khi lên hình; plugin cần chừng này để ảnh chụp có khung đó (`MapViewCapturer`).
  static const _settle = Duration(milliseconds: 100);
  static const _captureRatio = 2;

  Completer<void>? _idle;

  void onIdle() {
    final idle = _idle;
    if (idle != null && !idle.isCompleted) idle.complete();
  }

  @override
  Future<Result<MapSnapshot>> capture(MapCamera camera) async {
    if (disposed || _size.isEmpty) return const Err(UnsupportedFailure());
    final size = _size;
    try {
      await moveTo(camera);
      // Sau `moveTo`, để tín hiệu của camera trước không bị nhận nhầm.
      final idle = _idle = Completer<void>();
      await idle.future.timeout(_idleTimeout, onTimeout: () {});
      await Future<void>.delayed(_settle);
      if (disposed) return const Err(UnsupportedFailure());
      final image = await _controller.captureMapView(
        width: (size.width * _captureRatio).round(),
        height: (size.height * _captureRatio).round(),
        quality: 92,
        skipIfUnchanged: false,
      );
      if (image == null) return const Err(UnsupportedFailure());
      return Ok(
        MapSnapshot(
          image: image,
          viewport: MapViewport.of(camera, size),
        ),
      );
    } on PlatformException {
      return const Err(UnsupportedFailure());
    }
  }

  Future<void> _move(CameraUpdate update) async {
    if (_reduceMotion) {
      await _controller.moveCamera(update);
    } else {
      await _controller.animateCamera(update);
    }
  }
}
