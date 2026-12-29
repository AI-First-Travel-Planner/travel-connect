import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'app_map.dart';

/// Nửa bề ngang ghim đang chọn (20dp) cộng khoảng hở tới thẻ nổi (6dp).
const double _pinClearance = 26;

/// Cả ghim, không chỉ tâm ghim, nằm trong vùng không bị thanh trên và tấm dưới che.
bool pinIsClear(Offset pin, Size size, MapInsets insets) =>
    pin.dx >= 0 &&
    pin.dx <= size.width &&
    pin.dy - _pinClearance >= insets.top &&
    pin.dy + _pinClearance <= size.height - insets.bottom;

/// Đệm khi canh mọi ghim vào khung: ghim ở mép khung vẫn đạt [pinIsClear], nên không phải dời bản đồ lần nữa.
/// Vùng trống quá thấp thì bớt đệm trên để khung không bị âm.
MapInsets fitPadding(Size size, MapInsets insets) {
  const edge = _pinClearance + 2;
  const minHeight = 24.0;
  final bottom = insets.bottom + edge;
  final top = insets.top + edge;
  final room = size.height - bottom - minHeight;
  return MapInsets(top: top > room ? (room < 0 ? 0 : room) : top, bottom: bottom);
}

/// Điểm trên màn mà camera phải nhắm tới để ghim ở [pin] về giữa vùng không bị che (giữa màn có thể đang bị tấm che).
Offset cameraCenterFor(Offset pin, Size size, MapInsets insets) {
  final clearCenter = (insets.top + size.height - insets.bottom) / 2;
  return pin.translate(0, size.height / 2 - clearCenter);
}

/// Mã các ghim được hiện tên. Xét theo thứ tự danh sách: tên đè lên một ghim khác hoặc một tên đã hiện thì ẩn
/// (AC-KP-66.4).
Set<String> visiblePinNames(List<({String id, Offset at, Size name})> pins) {
  Rect nameRect(({String id, Offset at, Size name}) p) => Rect.fromLTWH(
    p.at.dx - p.name.width / 2,
    p.at.dy + MapPinMarker.radius + MapPinMarker.nameGap,
    p.name.width,
    p.name.height,
  );
  final shown = <String>{};
  final taken = <Rect>[];
  for (final pin in pins) {
    final rect = nameRect(pin);
    final overPin = pins.any(
      (o) => o.id != pin.id && rect.overlaps(Rect.fromCircle(center: o.at, radius: MapPinMarker.radius)),
    );
    if (overPin || taken.any(rect.overlaps)) continue;
    shown.add(pin.id);
    taken.add(rect);
  }
  return shown;
}

/// Lớp ghim trên bản đồ. Thay `MarkerLayer` của SDK: lớp đó gắn khoá ngẫu nhiên mỗi lần cập nhật nên ghim bị dựng
/// lại từ đầu, chuyển động chạy lại ở mọi lần màn vẽ lại. Ở đây khoá theo nơi, ghim giữ nguyên trạng thái.
class PinLayer extends StatefulWidget {
  const PinLayer({super.key, required this.pins, required this.camera, required this.project, required this.onPinTap});

  final List<MapPin> pins;

  /// Báo mỗi khi camera đổi.
  final Listenable camera;

  /// Đổi toạ độ sang điểm trên màn (dp), cùng thứ tự với danh sách vào.
  final Future<List<Offset>> Function(List<MapLatLng> points) project;
  final ValueChanged<String> onPinTap;

  /// Khoảng cách giữa hai ghim liền nhau khi nảy ra.
  static const Duration enterStep = Duration(milliseconds: 50);

  /// Ghim có biểu tượng cuối cùng bắt đầu nảy không muộn hơn mốc này, dù có nhiều ghim.
  static const Duration enterSpan = Duration(milliseconds: 300);

  @override
  State<PinLayer> createState() => _PinLayerState();
}

class _PinLayerState extends State<PinLayer> {
  Map<String, Offset> _at = const {};
  final Map<String, Size> _nameSizes = {};
  TextScaler? _nameScaler;
  int _asked = 0;
  int _applied = 0;

  @override
  void initState() {
    super.initState();
    widget.camera.addListener(_project);
    _project();
  }

  @override
  void didUpdateWidget(PinLayer old) {
    super.didUpdateWidget(old);
    if (old.camera != widget.camera) {
      old.camera.removeListener(_project);
      widget.camera.addListener(_project);
    }
    if (!_samePlaces(old.pins, widget.pins)) _project();
  }

  static bool _samePlaces(List<MapPin> a, List<MapPin> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id || a[i].position != b[i].position) return false;
    }
    return true;
  }

  @override
  void dispose() {
    widget.camera.removeListener(_project);
    super.dispose();
  }

  Future<void> _project() async {
    final pins = widget.pins;
    if (pins.isEmpty) {
      // Bỏ toạ độ cũ và lời gọi còn dở: ghim quay lại sau đó không được hiện thoáng ở chỗ cũ.
      _applied = ++_asked;
      _at = const {};
      return;
    }
    final turn = ++_asked;
    final List<Offset> points;
    try {
      points = await widget.project([for (final p in pins) p.position]);
    } catch (_) {
      // Bản đồ vừa bị gỡ hoặc đang nạp lại kiểu: giữ vị trí cũ, lần camera đổi sau sẽ chiếu lại.
      return;
    }
    // Lời gọi chồng nhau khi kéo nhanh: bỏ kết quả về muộn hơn lần đã áp dụng.
    if (!mounted || turn < _applied || points.length != pins.length) return;
    _applied = turn;
    setState(() => _at = {for (var i = 0; i < pins.length; i++) pins[i].id: points[i]});
  }

  Size _nameSize(MapPin pin, TextScaler scaler) {
    if (scaler != _nameScaler) {
      _nameSizes.clear();
      _nameScaler = scaler;
    }
    return _nameSizes.putIfAbsent(pin.title, () {
      final painter = TextPainter(
        text: TextSpan(text: pin.title, style: DefaultTextStyle.of(context).style.merge(MapPinMarker.nameStyle)),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: MapPinMarker.nameMaxWidth);
      final size = painter.size;
      painter.dispose();
      return size;
    });
  }

  /// Vùng chạm 48dp của các ghim có thể chồng nhau: chọn ghim có tâm gần điểm chạm nhất.
  void _tapNearest(Offset global, List<({int index, MapPin pin, Offset at})> shown) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final at = box.globalToLocal(global);
    final hits = [
      for (final e in shown)
        if (e.pin.icon != null &&
            Rect.fromCenter(center: e.at, width: MapPinMarker.box, height: MapPinMarker.box).contains(at))
          e,
    ];
    if (hits.isEmpty) return;
    final nearest = hits.reduce((a, b) => (b.at - at).distance < (a.at - at).distance ? b : a);
    widget.onPinTap(nearest.pin.id);
  }

  Duration _enterDelay(MapPin pin, int index) {
    if (pin.icon == null || widget.pins.length < 2) return PinLayer.enterStep * index;
    final step = math.min(
      PinLayer.enterStep.inMicroseconds,
      PinLayer.enterSpan.inMicroseconds ~/ (widget.pins.length - 1),
    );
    return Duration(microseconds: step * index);
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final shown = [
      for (var i = 0; i < widget.pins.length; i++)
        if (_at[widget.pins[i].id] case final at?) (index: i, pin: widget.pins[i], at: at),
    ];
    final names = visiblePinNames([
      for (final e in shown)
        if (e.pin.icon != null) (id: e.pin.id, at: e.at, name: _nameSize(e.pin, scaler)),
    ]);
    final layer = Stack(
      children: [
        // Ghim đang chọn vẽ sau cùng để nằm trên ghim khác.
        for (final e in [...shown.where((e) => !e.pin.selected), ...shown.where((e) => e.pin.selected)])
          Positioned(
            // Kèm nhãn: từ "Tất cả" ("1·3") sang một ngày ("3") là ghim mới, được nảy ra lại.
            key: ValueKey('map-pin-slot-${e.pin.id}-${e.pin.label}'),
            left: e.at.dx - MapPinMarker.box / 2,
            top: e.at.dy - MapPinMarker.box / 2,
            width: MapPinMarker.box,
            height: MapPinMarker.box,
            child: MapPinMarker(
              key: ValueKey('map-pin-${e.pin.id}'),
              pin: e.pin,
              onPinTap: widget.onPinTap,
              enterDelay: _enterDelay(e.pin, e.index),
              showName: names.contains(e.pin.id),
              onTapUp: e.pin.icon == null ? null : (d) => _tapNearest(d.globalPosition, shown),
            ),
          ),
      ],
    );
    // Lớp có nhiều ghim gần như phủ kín bản đồ: cho bản đồ bên dưới cùng nhận ngón tay để vẫn kéo, phóng được từ
    // trên ghim. Chạm nhanh thì ghim thắng. Ghim đánh số (RD-56) giữ cách cũ.
    return widget.pins.any((p) => p.icon != null) ? _HitThrough(child: layer) : layer;
  }
}

/// Nhận con trỏ như thường nhưng không chặn lớp bên dưới trong cùng `Stack`.
class _HitThrough extends SingleChildRenderObjectWidget {
  const _HitThrough({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHitThrough();
}

class _RenderHitThrough extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    super.hitTest(result, position: position);
    return false;
  }
}
