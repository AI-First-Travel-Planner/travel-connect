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
import 'film_cover.dart';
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
  Future<AppMapController>? darkMap,
  VideoPhotoLoader? photos,
  FilmStory? story,
});

/// Tải ảnh cho một lượt dựng, dừng khi [cancelled] xong. `null` khi đã dừng.
typedef VideoPhotoLoader = Future<FilmPictures?> Function(Future<void> cancelled);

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
        darkMap: r.darkMap,
        photos: r.photos,
        story: r.story,
      ),
);

typedef _Backdrop = ({ui.Image image, MapViewport viewport});
typedef _Shot = ({FilmFrame frame, String city, _Backdrop? backdrop, _Backdrop? darkBackdrop});

/// Ảnh nền đang dùng của một kiểu bản đồ; [planned] là chỗ đã xin chụp, [backdrop] giữ camera và kích thước thật của
/// ảnh nhận được.
class _Slot {
  MapViewport? planned;
  _Backdrop? backdrop;
}

/// Khung hình của phim: nền chụp từ [map] (kiểu sáng) và [darkMap] (kiểu tối, chỉ có khi phim cần), lớp phim và thẻ vẽ
/// ngoài màn hình. Đây là bản đồ riêng cho lượt dựng, không phải bản đồ người dùng đang xem.
class FilmFrameSource implements VideoFrameSource {
  FilmFrameSource({
    required ui.FlutterView view,
    required ThemeData theme,
    required this.timeline,
    required this.spec,
    required this.cityOf,
    required this.map,
    this.darkMap,
    this.photos,
    this.story,
  }) {
    _shot = ValueNotifier((frame: timeline.frameAt(0), city: '', backdrop: null, darkBackdrop: null));
    _renderer = FrameRenderer(
      view: view,
      size: spec.shape.size,
      pixelRatio: videoPixelRatio,
      child: videoFrameScope(
        theme: theme,
        size: spec.shape.size,
        child: ValueListenableBuilder(
          valueListenable: _shot,
          builder: (_, shot, _) => VideoFrameView(
            timeline: timeline,
            pictures: _pictures,
            story: story,
            frame: shot.frame,
            city: shot.city,
            backdrop: shot.backdrop,
            darkBackdrop: shot.darkBackdrop,
          ),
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
  final Future<AppMapController>? darkMap;
  final VideoPhotoLoader? photos;

  /// Chữ của bìa và thẻ kết.
  final FilmStory? story;

  /// Ảnh nơi đã tải trước, dùng cho mọi khung.
  FilmPictures _pictures = const FilmPictures();

  /// Xong khi nguồn khung bị bỏ (huỷ, rời màn, dựng xong): lượt tải ảnh đang dở dừng theo.
  final _gone = Completer<void>();

  late final ValueNotifier<_Shot> _shot;
  late final FrameRenderer _renderer;
  late final AppLifecycleListener _lifecycle;
  AppMapController? _controller;

  /// `null` khi phim không cần kiểu tối, hoặc bản đồ tối lỗi: khung tối phủ lớp tối lên nền sáng.
  AppMapController? _darkController;
  final _light = _Slot();
  final _dark = _Slot();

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
    // Ảnh nơi tải cùng lúc với bản đồ (TASK-223 FR-T223-4).
    final pictures = photos?.call(_gone.future).then((value) {
      if (value == null) return;
      if (_disposed) {
        value.dispose();
      } else {
        _pictures = value;
      }
    });
    // Chờ cả hai bản đồ cùng lúc. Bản đồ tối lỗi thì vẫn dựng được (TASK-222 §7).
    final dark = darkMap
        ?.timeout(_mapTimeout)
        .then<AppMapController?>((controller) => controller, onError: (Object _) => null);
    try {
      _controller = await map.timeout(_mapTimeout);
    } on TimeoutException {
      return const Err(UnsupportedFailure());
    }
    _darkController = await dark;
    await pictures;
    return const Ok(null);
  }

  @override
  Future<Result<Uint8List>> frame(int index) async {
    await _resumed?.future;
    final frame = timeline.frameAt(spec.filmTimeOf(index));
    // Bìa che kín khung thì không cần nền bản đồ.
    final covered = story != null && frame.coverOpacity >= 1;
    var wantsDark = !covered && usesDarkMap(frame.darkness);
    if (wantsDark && _darkController != null) {
      if (await _refresh(_dark, _darkController!, index) case Err()) _darkController = null;
    }
    wantsDark = wantsDark && _darkController != null;
    final wantsLight = !covered && (!wantsDark || usesLightMap(frame.darkness));
    if (wantsLight) {
      if (await _refresh(_light, _controller!, index) case Err(:final failure)) return Err(failure);
    }
    if (_disposed) return const Err(UnsupportedFailure());
    _shot.value = (
      frame: frame,
      city: cityOf(frame),
      backdrop: wantsLight ? _light.backdrop : null,
      darkBackdrop: wantsDark ? _dark.backdrop : null,
    );
    return Ok(await _renderer.render());
  }

  /// Chụp nền mới cho [slot] khi ảnh đang có không dùng được cho khung [index].
  Future<Result<void>> _refresh(_Slot slot, AppMapController controller, int index) async {
    final planned = backdropFor(timeline, spec, index, slot.planned);
    if (identical(planned, slot.planned)) return const Ok(null);
    final snapshot = await _capture(controller, planned);
    if (snapshot case Err(:final failure)) return Err(failure);
    final MapSnapshot(:image, :viewport) = (snapshot as Ok<MapSnapshot>).value;
    final codec = await ui.instantiateImageCodec(image);
    final decoded = (await codec.getNextFrame()).image;
    codec.dispose();
    if (_disposed) {
      decoded.dispose();
      return const Err(UnsupportedFailure());
    }
    slot.backdrop?.image.dispose();
    slot
      ..backdrop = (image: decoded, viewport: viewport)
      ..planned = planned;
    return const Ok(null);
  }

  /// App bị ẩn lúc đang chụp thì bản đồ ngừng vẽ và ảnh là của camera cũ: bỏ, chờ quay lại rồi chụp lại.
  Future<Result<MapSnapshot>> _capture(AppMapController controller, MapViewport planned) async {
    final camera = MapCamera(
      center: planned.center,
      zoom: planned.zoom,
      pitch: planned.pitch,
      bearing: planned.bearing,
    );
    while (true) {
      final hides = _hides;
      final snapshot = await controller.capture(camera);
      if (_disposed || hides == _hides) return snapshot;
      await _resumed?.future;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    if (!_gone.isCompleted) _gone.complete();
    _resumed?.complete();
    _resumed = null;
    _lifecycle.dispose();
    _renderer.dispose();
    _shot.dispose();
    _light.backdrop?.image.dispose();
    _dark.backdrop?.image.dispose();
    _pictures.dispose();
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

/// Một khung video: bản đồ, ngày, thành phố, ảnh và thẻ nơi như phim trên màn, hình La Cà và dòng ghi công; không chi
/// phí, người đi cùng, thanh điều khiển. Đang chuyển sáng tối thì ảnh tối chồng lên ảnh sáng theo độ tối.
class VideoFrameView extends StatelessWidget {
  const VideoFrameView({
    super.key,
    required this.timeline,
    required this.frame,
    required this.city,
    this.backdrop,
    this.darkBackdrop,
    this.pictures = const FilmPictures(),
    this.story,
  });

  final FilmStory? story;
  final FilmTimeline timeline;
  final FilmFrame frame;
  final String city;
  final ({ui.Image image, MapViewport viewport})? backdrop;
  final ({ui.Image image, MapViewport viewport})? darkBackdrop;
  final FilmPictures pictures;

  @override
  Widget build(BuildContext context) {
    final spot = filmSpot(timeline, frame, pictures);
    final night = frame.darkness >= 0.5;
    final ink = night ? AppColorPalette.dark.textPrimary : AppOverlay.photoInk;
    final halo = night ? AppColorPalette.dark.background : AppOverlay.photoWhite;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (backdrop case final backdrop?) CustomPaint(painter: _BackdropPainter(backdrop, frame, 1)),
        if (darkBackdrop case final dark?)
          CustomPaint(painter: _BackdropPainter(dark, frame, backdrop == null ? 1 : frame.darkness)),
        FilmLayer(
          timeline: timeline,
          frame: frame,
          dim: darkBackdrop == null ? frame.darkness : 0,
          spot: spot,
          avatar: switch (story?.name) {
            final name? => FilmAvatar(name: name, image: pictures.avatarImage),
            null => null,
          },
        ),
        FilmLabels(
          story: story,
          frame: frame,
          city: city,
          forVideo: true,
          bottomRoom: _creditRoom,
          pictures: pictures,
          spot: spot,
          enter: filmCardEnter(timeline, frame),
        ),
        Positioned(
          left: AppSpace.s3,
          right: AppSpace.s3,
          bottom: AppSpace.s2,
          child: Text(
            context.l10n.recapMapCredit,
            textAlign: TextAlign.center,
            style: AppTypography.micro.copyWith(
              color: ink,
              fontWeight: FontWeight.w600,
              shadows: [for (var i = 0; i < 3; i++) Shadow(color: halo, blurRadius: 3)],
            ),
          ),
        ),
        // Bìa nằm trên cả dòng ghi công bản đồ: dòng đó hiện dần cùng bản đồ.
        if (story case final story? when frame.coverOpacity > 0)
          Opacity(
            opacity: frame.coverOpacity,
            child: FilmCover(
              story: story,
              elapsed: frame.elapsed,
              photo: pictures.coverImage,
              credit: switch (pictures.cover) {
                final cover? => context.l10n.recapPhotoCredit(cover.credit),
                null => null,
              },
              avatar: pictures.avatarImage,
            ),
          ),
      ],
    );
  }
}

/// Vẽ lại ảnh chụp cho camera của khung đang dựng.
class _BackdropPainter extends CustomPainter {
  const _BackdropPainter(this.backdrop, this.frame, this.opacity);

  final ({ui.Image image, MapViewport viewport}) backdrop;
  final FilmFrame frame;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final image = backdrop.image;
    final shot = backdrop.viewport;
    final view = MapViewport.of(filmCamera(frame, size), size);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..transform(backdropTransform(shot, view).canvasMatrix)
      ..clipPath(Path()..addPolygon(backdropClip(shot, view), true))
      ..drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Offset.zero & shot.size,
        Paint()
          ..filterQuality = FilterQuality.medium
          // Chỉ độ đục của màu này tác động lên ảnh.
          ..color = AppOverlay.photoInk.withValues(alpha: opacity),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_BackdropPainter old) =>
      old.backdrop != backdrop || old.frame != frame || old.opacity != opacity;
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
