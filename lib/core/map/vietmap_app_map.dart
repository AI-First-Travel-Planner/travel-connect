// File duy nhất import `vietmap_flutter_gl` (rule 03 luật 4, AC-19). Đổi nhà cung cấp chỉ sửa file này.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

import '../design_system/tokens/app_colors.dart';
import 'app_map.dart';
import 'map_probe.dart';

/// Bản dựng thật của `appMapBuilderProvider`.
Widget buildVietmapMap(BuildContext context, AppMapPlatformArgs args) =>
    _VietmapView(args: args);

/// Điểm giữa nước Việt Nam, khung nhìn ban đầu trước khi màn gọi `fitAll`.
const _initialTarget = LatLng(16.0, 106.0);
const _initialZoom = 5.0;
const _singlePointSpan = 0.003;

LatLng _toLatLng(MapLatLng p) => LatLng(p.lat, p.lng);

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
  List<Line> _lines = const [];
  Future<void> _drawing = Future.value();

  @override
  void didUpdateWidget(_VietmapView old) {
    super.didUpdateWidget(old);
    if (!_ready) return;
    if (!listEquals(old.args.routes, widget.args.routes)) _redrawRoutes();
  }

  @override
  void dispose() {
    _controller = null;
    super.dispose();
  }

  Future<void> _onStyleLoaded() async {
    // SDK có thể báo nạp xong nhiều lần (Vietmap sửa lỗi liên quan ở 4.1.2): chỉ vẽ và báo sẵn sàng một lần.
    final controller = _controller;
    if (_styleHandled || controller == null || !mounted) return;
    _styleHandled = true;
    await _redrawRoutes();
    if (!mounted) return;
    setState(() => _ready = true);
    widget.args.onStyleLoaded(_facade!);
  }

  Future<void> _redrawRoutes() {
    // Nối tiếp các lần vẽ để lần đổi sau luôn xoá đúng cái của lần trước.
    return _drawing = _drawing.then((_) async {
      final controller = _controller;
      if (controller == null || !mounted) return;
      if (_lines.isNotEmpty) await controller.removePolylines(_lines);
      final colors = AppColors.mapDay;
      final options = [
        for (final route in widget.args.routes)
          PolylineOptions(
            geometry: [for (final p in route.points) _toLatLng(p)],
            polylineColor: colors[route.colorIndex % colors.length],
            polylineWidth: 5,
          ),
      ];
      _lines = options.isEmpty
          ? const []
          : await controller.addPolylines(options);
    });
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
        // Ghim đang chọn nằm trên cùng.
        final pins = [...args.pins]
          ..sort((a, b) => (a.selected ? 1 : 0).compareTo(b.selected ? 1 : 0));
        return Stack(
          children: [
            VietmapGL(
              styleString: vietmapStyleUrl(args.mapKey),
              initialCameraPosition: const CameraPosition(
                target: _initialTarget,
                zoom: _initialZoom,
              ),
              trackCameraPosition: true,
              myLocationEnabled: false,
              rotateGesturesEnabled: false,
              tiltGesturesEnabled: false,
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
            ),
            if (_ready && controller != null)
              MarkerLayer(
                ignorePointer: false,
                mapController: controller,
                markers: [
                  for (final pin in pins)
                    Marker(
                      latLng: _toLatLng(pin.position),
                      width: 48,
                      height: 48,
                      child: MapPinMarker(pin: pin, onPinTap: args.onPinTap),
                    ),
                ],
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
    if (points.isEmpty) return;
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
    final update = CameraUpdate.newLatLngBounds(
      LatLngBounds(
        southwest: LatLng(south, west),
        northeast: LatLng(north, east),
      ),
      left: 48,
      top: insets.top + 48,
      right: 48,
      bottom: insets.bottom + 48,
    );
    await _move(update);
  }

  @override
  Future<bool> isVisible(MapLatLng point, MapInsets insets) async {
    if (_size.isEmpty) return false;
    final pixel = await _controller.toScreenLocation(_toLatLng(point));
    // SDK trả điểm ảnh của máy; đổi về dp để so với vùng không bị che.
    final x = pixel.x / _dpr;
    final y = pixel.y / _dpr;
    return x >= 0 &&
        x <= _size.width &&
        y >= insets.top &&
        y <= _size.height - insets.bottom;
  }

  @override
  Future<void> ensureVisible(MapLatLng point, MapInsets insets) =>
      _move(CameraUpdate.newLatLng(_toLatLng(point)));

  Future<void> _move(CameraUpdate update) async {
    if (_reduceMotion) {
      await _controller.moveCamera(update);
    } else {
      await _controller.animateCamera(update);
    }
  }
}
