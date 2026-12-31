import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_illustration.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/place_image.dart';
import 'planning_hero.dart';
import 'planning_scenery.dart';

/// Ảnh máy chủ của một nơi: [photo] để ghi công, [image] để tải trước và vẽ, cùng một khoá bộ đệm.
typedef PlanningServerPhoto = ({DestinationPhoto photo, ImageProvider image});

/// Ảnh máy chủ đang hiện và nơi của ảnh.
typedef PlanningShownPhoto = ({PlanningServerPhoto server, String place});

class PlanningBackdrop extends StatefulWidget {
  const PlanningBackdrop({
    super.key,
    required this.names,
    required this.step,
    required this.running,
    required this.faded,
    this.serverPhotos = const {},
    this.shown,
  });
  final List<String> names;
  final int step;
  final bool running, faded;

  /// Ảnh máy chủ theo tên nơi, đúng thứ tự máy chủ. Phần ảnh tự tải trước; ảnh nào tải xong mới được dùng.
  final Map<String, List<PlanningServerPhoto>> serverPhotos;

  /// Phần ảnh ghi vào đây ảnh máy chủ đang hiện, `null` khi là ảnh đóng gói hoặc cảnh vẽ.
  final ValueNotifier<PlanningShownPhoto?>? shown;

  /// Ảnh cao hơn khung chừng này để có chỗ lia.
  static const zoom = 1.24;

  @override
  State<PlanningBackdrop> createState() => _PlanningBackdropState();
}

/// [place] `null` là cảnh vẽ. Ngược lại có đúng một trong hai: [server], hoặc [photo] là khoá ảnh đóng gói.
typedef _Frame = ({String? place, String? photo, PlanningServerPhoto? server, int step, Alignment angle});

bool _samePicture(_Frame a, _Frame b) => a.photo == b.photo && a.server?.photo.url == b.server?.photo.url;

class _PlanningBackdropState extends State<PlanningBackdrop> with SingleTickerProviderStateMixin {
  static const _angles = [Alignment(.56, -1), Alignment(-.32, -.2), Alignment(.32, 1), Alignment(.88, 0)];
  late final _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400), value: 1);
  Timer? _timer;
  int _index = 0;
  late List<String> _places;
  late _Frame _previous, _current;
  bool _reduce = false;
  bool _visible = true;

  /// Ảnh máy chủ đã thử tải và đã tải xong, kèm cỡ giải mã. Ảnh lỗi chỉ nằm trong [_tried]: không thử lại trong màn.
  final _tried = <ImageProvider>{};
  final _ready = <ImageProvider>{};
  bool _loading = false;

  /// Giữ tới khi đóng màn để ảnh đã tải không bị đẩy khỏi bộ đệm.
  final _streams = <(ImageStream, ImageStreamListener)>[];

  List<PlanningServerPhoto> _readyOf(String place) => [
    for (final p in widget.serverPhotos[place] ?? const <PlanningServerPhoto>[])
      if (_ready.contains(p.image)) p,
  ];

  /// Nơi có ảnh để hiện, theo thứ tự chuyến.
  List<String> _withPhotos() =>
      widget.names.where((name) => _readyOf(name).isNotEmpty || PlaceImage.photosOf(name).isNotEmpty).toList();

  _Frame _frame(int index, int step) {
    final place = _places.isEmpty ? null : _places[index];
    final single = _places.length == 1;
    // Có ảnh máy chủ thì chỉ dùng ảnh máy chủ, không trộn với ảnh đóng gói.
    final server = place == null ? const <PlanningServerPhoto>[] : _readyOf(place);
    final keys = place == null || server.isNotEmpty ? const <String>[] : PlaceImage.photosOf(place);
    final count = server.length + keys.length;
    final at = single ? (step - 1) % count : 0;
    return (
      place: place,
      photo: keys.isEmpty ? null : keys[at],
      server: server.isEmpty ? null : server[at],
      step: step,
      angle: single && count < 4 ? _angles[step - 1] : Alignment.center,
    );
  }

  void _reset() {
    _timer?.cancel();
    _timer = null;
    _prefetched = null;
    _index = 0;
    _places = _withPhotos();
    _current = _frame(0, widget.step);
    // Ảnh còn trong bộ đệm thì xong ngay ở đây và có từ khung hình đầu.
    _loadNext();
    _places = _withPhotos();
    _previous = _current = _frame(0, widget.step);
    _motion.value = 1;
  }

  /// Thêm nơi vừa có ảnh vào vòng, giữ nguyên nơi đang hiện.
  void _refreshPlaces() {
    _places = _withPhotos();
    _index = max(0, _places.indexOf(_current.place ?? ''));
  }

  /// Một nơi thì cần tối đa bốn ảnh. Nhiều nơi thì mỗi nơi chỉ hiện ảnh đầu, nơi đang hiện tải trước.
  Iterable<PlanningServerPhoto> get _queue {
    final names = widget.names;
    if (names.length == 1) return (widget.serverPhotos[names.single] ?? const []).take(4);
    return [?_current.place, ...names].expand((name) => (widget.serverPhotos[name] ?? const []).take(1));
  }

  /// Tải lần lượt từng ảnh. Lượt đã dừng thì thôi: khung đứng tại chỗ nên không cần thêm ảnh.
  void _loadNext() {
    while (!_loading && widget.running) {
      final image = _queue.map((p) => p.image).where((image) => !_tried.contains(image)).firstOrNull;
      if (image == null) return;
      _tried.add(image);
      _loading = true;
      // Còn trong lời gọi này là đang dựng cây: nơi gọi tự dùng kết quả, không `setState`.
      var inCall = true;
      void settle() {
        _loading = false;
        if (inCall) return;
        _loadNext();
        setState(() {
          _refreshPlaces();
          _sync();
        });
      }

      // Giữ `onError`: lỗi tải mà không ai nghe thì vào nhật ký gỡ lỗi, kèm URL ký.
      final listener = ImageStreamListener((info, _) {
        info.dispose();
        if (_ready.add(image)) settle();
      }, onError: (_, _) => settle());
      final stream = image.resolve(ImageConfiguration.empty)..addListener(listener);
      _streams.add((stream, listener));
      inCall = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = ModalRoute.isCurrentOf(context) ?? true;
    _reduce = MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(PlanningBackdrop old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.names, widget.names)) {
      _reset();
    } else {
      _loadNext();
      _refreshPlaces();
    }
    _sync();
  }

  // Lượt dừng thì khung hình đứng tại chỗ. Riêng pha mờ giữa hai ảnh chạy nốt, để không kẹt ở hai ảnh chồng nhau.
  void _sync() {
    // Đang là cảnh vẽ mà có ảnh thì thay ngay, không mờ dần vì khung trước không có ảnh. Ảnh khác đợi lần đổi khung.
    if (widget.running && _current.place == null && _places.isNotEmpty) {
      _previous = _current = _frame(_index, widget.step);
      _motion.value = 1;
    }
    if (_reduce) {
      if (widget.step != _current.step) _current = _frame(_index, widget.step);
      _motion.value = 1;
    }
    if (!_visible || !widget.running || _reduce) {
      _timer?.cancel();
      _timer = null;
      final fading = !_motion.isCompleted && !_samePicture(_previous, _current);
      if (!_visible || _reduce || !fading) {
        _motion.stop();
      } else if (!_motion.isAnimating) {
        _motion.forward();
      }
      return;
    }
    if (_places.length > 1) {
      _timer ??= Timer.periodic(const Duration(milliseconds: 3600), (_) {
        setState(() {
          _index = (_index + 1) % _places.length;
          _change(_frame(_index, widget.step));
          _preload();
        });
      });
    } else {
      _timer?.cancel();
      _timer = null;
      if (widget.step != _current.step) _change(_frame(0, widget.step));
    }
    if (!_motion.isCompleted && !_motion.isAnimating) _motion.forward();
    _preload();
  }

  Alignment get _angle =>
      Alignment.lerp(_previous.angle, _current.angle, Curves.fastOutSlowIn.transform(_motion.value))!;

  void _change(_Frame next) {
    // Đang lia dở thì lia tiếp từ góc đang hiện, không giật về đích cũ.
    _previous = (
      place: _current.place,
      photo: _current.photo,
      server: _current.server,
      step: _current.step,
      angle: _angle,
    );
    _current = next;
    _motion.forward(from: 0);
  }

  String? _prefetched;
  void _preload() {
    if (_places.isEmpty) return;
    final next = _frame((_index + 1) % _places.length, widget.step % 4 + 1).photo;
    if (next != null && next != _current.photo && next != _prefetched) {
      _prefetched = next;
      unawaited(precacheImage(AssetImage('assets/photos/$next.jpg'), context, onError: (_, _) {}));
    }
  }

  /// Báo ảnh đang hiện cho nút ⓘ và thẻ xoè. Ghi sau khung hình: hàm này chạy trong lúc dựng cây.
  void _report() {
    if (widget.shown == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final (:place, :server, photo: _, step: _, angle: _) = _current;
      widget.shown?.value = place == null || server == null ? null : (server: server, place: place);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final (stream, listener) in _streams) {
      stream.removeListener(listener);
    }
    _motion.dispose();
    super.dispose();
  }

  Widget _picture(BuildContext context, Widget? child) {
    final t = _motion.value;
    if (_current.place == null) return PlanningScenery(step: _current.step, from: _previous.step, progress: t);
    final angle = _angle;
    final same = _samePicture(_previous, _current);
    final fade = const Interval(0, 1400 / 2400, curve: Curves.ease).transform(t);
    return ClipRect(
      child: FractionallySizedBox(
        heightFactor: PlanningBackdrop.zoom,
        alignment: angle,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (fade < 1 && !same) _image(_previous, _previous.angle),
            Opacity(opacity: same ? 1 : fade, child: _image(_current, angle)),
          ],
        ),
      ),
    );
  }

  Widget _image(_Frame frame, Alignment alignment) =>
      PlanningImage(photo: frame.photo, image: frame.server?.image, step: frame.step, alignment: alignment);

  @override
  Widget build(BuildContext context) {
    _report();
    final place = _current.place;
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          PlanningPhoto(
            faded: widget.faded,
            child: AnimatedBuilder(animation: _motion, builder: _picture),
          ),
          if (widget.names.length > 1 && place != null) PlanningLabel(place, besideInfo: _current.server != null),
        ],
      ),
    );
  }
}

class PlanningImage extends StatelessWidget {
  const PlanningImage({super.key, this.photo, this.image, required this.step, this.alignment = Alignment.center})
    : assert(photo != null || image != null);

  /// Khoá ảnh đóng gói, bỏ qua khi có [image].
  final String? photo;

  /// Ảnh máy chủ.
  final ImageProvider? image;
  final int step;
  final Alignment alignment;
  @override
  Widget build(BuildContext context) => Image(
    image: image ?? AssetImage('assets/photos/$photo.jpg'),
    fit: BoxFit.cover,
    alignment: image == null && photo == 'danang' ? const Alignment(.76, 0) : alignment,
    excludeFromSemantics: true,
    // Ảnh máy chủ lỗi thì nền nhạt, không về cảnh vẽ: nút ⓘ đang ghi công ảnh máy chủ (TASK-180 §6.2).
    errorBuilder: (_, _, _) =>
        image == null ? PlanningScenery(step: step) : ColoredBox(color: AppColors.surfaceVariant),
  );
}

class PlanningLabel extends StatelessWidget {
  const PlanningLabel(this.name, {super.key, this.besideInfo = false});
  final String name;

  /// Góc phải đang có nút ⓘ: nhãn lùi sang trái nút.
  final bool besideInfo;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      top: MediaQuery.paddingOf(context).top + AppSpace.s3,
      left: AppSize.touchMin + AppSpace.s6,
      right: besideInfo ? AppSpace.s3 + AppSize.touchMin : AppSpace.s4,
    ),
    child: Align(
      alignment: Alignment.topRight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppIllustration.shadow.withValues(alpha: .72),
          borderRadius: BorderRadius.circular(AppMetrics.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: AppSpace.s3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.place_outlined, size: 18, color: AppIllustration.onPhoto),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm.copyWith(color: AppIllustration.onPhoto, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
