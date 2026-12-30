import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/map/app_map.dart';
import '../../../core/map/map_viewport.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/film_timeline.dart';
import '../domain/video_export.dart';
import '../state/video_export_controller.dart';
import 'film_frame.dart';

/// Chỗ cho dòng ghi công ở đáy khung video.
const double _creditRoom = 18;

typedef VideoFrameRequest = ({
  ui.FlutterView view,
  ThemeData theme,
  FilmTimeline timeline,
  VideoSpec spec,
  String Function(FilmFrame frame) cityOf,
  Future<AppMapController> map,
});

/// Test thay bằng nguồn khung không cần bản đồ.
final videoFrameSourceProvider = Provider<VideoFrameSource Function(VideoFrameRequest request)>(
  (_) =>
      (r) => FilmFrameSource(
        view: r.view,
        theme: r.theme,
        timeline: r.timeline,
        spec: r.spec,
        cityOf: r.cityOf,
        map: r.map,
      ),
);

typedef _Backdrop = ({ui.Image image, MapViewport viewport});
typedef _Shot = ({FilmFrame frame, String city, _Backdrop? backdrop});

/// Khung hình của phim: nền chụp từ [map], lớp phim và thẻ vẽ ngoài màn hình. [map] là bản đồ riêng cho lượt dựng,
/// không phải bản đồ người dùng đang xem.
class FilmFrameSource implements VideoFrameSource {
  FilmFrameSource({
    required ui.FlutterView view,
    required ThemeData theme,
    required this.timeline,
    required this.spec,
    required this.cityOf,
    required this.map,
  }) {
    _shot = ValueNotifier((frame: timeline.frameAt(0), city: '', backdrop: null));
    _renderer = FrameRenderer(
      view: view,
      size: spec.shape.size,
      pixelRatio: videoPixelRatio,
      child: videoFrameScope(
        theme: theme,
        size: spec.shape.size,
        child: ValueListenableBuilder(
          valueListenable: _shot,
          builder: (_, shot, _) =>
              VideoFrameView(timeline: timeline, frame: shot.frame, city: shot.city, backdrop: shot.backdrop),
        ),
      ),
    );
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
  }

  /// Hơn giờ chờ của `AppMap` (15 giây), vì `AppMap` không báo ra ngoài khi nạp lỗi.
  static const _mapTimeout = Duration(seconds: 20);

  final FilmTimeline timeline;
  final VideoSpec spec;
  final String Function(FilmFrame frame) cityOf;
  final Future<AppMapController> map;

  late final ValueNotifier<_Shot> _shot;
  late final FrameRenderer _renderer;
  late final AppLifecycleListener _lifecycle;
  AppMapController? _controller;

  /// Chỗ đã xin chụp; [_backdrop] giữ camera và kích thước thật của ảnh nhận được.
  MapViewport? _planned;
  _Backdrop? _backdrop;

  /// Có khi app đang ở nền: Flutter và bản đồ không vẽ, nên chờ quay lại.
  Completer<void>? _resumed;

  /// Số lần app bị ẩn, để biết một lần chụp có bị cắt ngang không.
  int _hides = 0;
  bool _disposed = false;

  void _onLifecycle(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      if (_resumed == null) _hides++;
      _resumed ??= Completer<void>();
    } else if (state == AppLifecycleState.resumed) {
      _resumed?.complete();
      _resumed = null;
    }
  }

  @override
  Future<Result<void>> prepare() async {
    try {
      _controller = await map.timeout(_mapTimeout);
      return const Ok(null);
    } on TimeoutException {
      return const Err(UnsupportedFailure());
    }
  }

  @override
  Future<Result<Uint8List>> frame(int index) async {
    await _resumed?.future;
    final planned = backdropFor(timeline, spec, index, _planned);
    if (!identical(planned, _planned)) {
      final snapshot = await _capture(planned);
      if (snapshot case Err(:final failure)) return Err(failure);
      final MapSnapshot(:image, :viewport) = (snapshot as Ok<MapSnapshot>).value;
      final codec = await ui.instantiateImageCodec(image);
      final decoded = (await codec.getNextFrame()).image;
      codec.dispose();
      if (_disposed) {
        decoded.dispose();
        return const Err(UnsupportedFailure());
      }
      _backdrop?.image.dispose();
      _backdrop = (image: decoded, viewport: viewport);
      _planned = planned;
    }
    if (_disposed) return const Err(UnsupportedFailure());
    final frame = timeline.frameAt(spec.filmTimeOf(index));
    _shot.value = (frame: frame, city: cityOf(frame), backdrop: _backdrop);
    return Ok(await _renderer.render());
  }

  /// App bị ẩn lúc đang chụp thì bản đồ ngừng vẽ và ảnh là của camera cũ: bỏ, chờ quay lại rồi chụp lại.
  Future<Result<MapSnapshot>> _capture(MapViewport planned) async {
    while (true) {
      final hides = _hides;
      final snapshot = await _controller!.capture(planned.center, planned.zoom);
      if (_disposed || hides == _hides) return snapshot;
      await _resumed?.future;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _resumed?.complete();
    _resumed = null;
    _lifecycle.dispose();
    _renderer.dispose();
    _shot.dispose();
    _backdrop?.image.dispose();
  }
}

/// Những thứ một cây widget ngoài app cần: cỡ chữ 100%, chữ tiếng Việt, giao diện.
Widget videoFrameScope({required ThemeData theme, required Size size, required Widget child}) => MediaQuery(
  data: MediaQueryData(size: size, devicePixelRatio: videoPixelRatio),
  child: Localizations(
    locale: const Locale('vi'),
    delegates: const [
      AppLocalizations.delegate,
      DefaultMaterialLocalizations.delegate,
      DefaultWidgetsLocalizations.delegate,
    ],
    child: Theme(
      data: theme,
      child: Material(color: AppColors.surfaceVariant, child: child),
    ),
  ),
);

/// Một khung video: chỉ bản đồ, ngày, thành phố, tên nơi, giờ và dòng ghi công (AC-8, AC-9).
class VideoFrameView extends StatelessWidget {
  const VideoFrameView({
    super.key,
    required this.timeline,
    required this.frame,
    required this.city,
    this.backdrop,
  });

  final FilmTimeline timeline;
  final FilmFrame frame;
  final String city;
  final ({ui.Image image, MapViewport viewport})? backdrop;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (backdrop case final backdrop?) CustomPaint(painter: _BackdropPainter(backdrop, frame)),
      FilmLayer(timeline: timeline, frame: frame, forVideo: true),
      Padding(
        padding: const EdgeInsets.only(bottom: _creditRoom),
        child: FilmLabels(frame: frame, city: city, forVideo: true),
      ),
      Positioned(
        left: AppSpace.s3,
        right: AppSpace.s3,
        bottom: AppSpace.s2,
        child: Text(
          context.l10n.recapMapCredit,
          textAlign: TextAlign.center,
          style: AppTypography.micro.copyWith(
            color: AppOverlay.photoInk,
            fontWeight: FontWeight.w600,
            shadows: [for (var i = 0; i < 3; i++) Shadow(color: AppOverlay.photoWhite, blurRadius: 3)],
          ),
        ),
      ),
    ],
  );
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter(this.backdrop, this.frame);

  final ({ui.Image image, MapViewport viewport}) backdrop;
  final FilmFrame frame;

  @override
  void paint(Canvas canvas, Size size) {
    final image = backdrop.image;
    canvas
      ..clipRect(Offset.zero & size)
      ..drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        backdropRect(backdrop.viewport, MapViewport(center: frame.position, zoom: frame.zoom, size: size)),
        Paint()..filterQuality = FilterQuality.medium,
      );
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.backdrop != backdrop || old.frame != frame;
}

/// Dựng một cây widget ngoài màn hình rồi lấy điểm ảnh, để làm khung video mà không đụng tới màn đang hiện (TASK-044).
class FrameRenderer {
  FrameRenderer({required ui.FlutterView view, required this.size, required this.pixelRatio, required Widget child}) {
    _root = RenderView(
      view: view,
      configuration: ViewConfiguration(logicalConstraints: BoxConstraints.tight(size), devicePixelRatio: 1),
      child: _boundary,
    );
    _pipeline.rootNode = _root;
    _root.prepareInitialFrame();
    _element = RenderObjectToWidgetAdapter<RenderBox>(
      container: _boundary,
      child: child,
    ).attachToRenderTree(_build);
  }

  final Size size;
  final double pixelRatio;
  final _boundary = RenderRepaintBoundary();
  final _pipeline = PipelineOwner();
  final _focus = FocusManager();
  late final _build = BuildOwner(focusManager: _focus);
  late final RenderView _root;
  late final RenderObjectToWidgetElement<RenderBox> _element;

  /// Vẽ lại phần đã đổi rồi trả điểm ảnh RGBA, từng hàng từ trên xuống.
  Future<Uint8List> render() async {
    _build
      ..buildScope(_element)
      ..finalizeTree();
    _pipeline
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
    final image = await _boundary.toImage(pixelRatio: pixelRatio);
    try {
      final data = await image.toByteData();
      return data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } finally {
      image.dispose();
    }
  }

  void dispose() {
    // Gỡ cây con để các widget bên trong được dispose.
    RenderObjectToWidgetAdapter<RenderBox>(container: _boundary).attachToRenderTree(_build, _element);
    _build
      ..buildScope(_element)
      ..finalizeTree();
    _pipeline.rootNode = null;
    _root.dispose();
    _pipeline.dispose();
    _focus.dispose();
  }
}
