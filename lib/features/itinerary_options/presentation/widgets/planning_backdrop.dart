import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_illustration.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/place_image.dart';
import 'planning_hero.dart';
import 'planning_scenery.dart';

class PlanningBackdrop extends StatefulWidget {
  const PlanningBackdrop({
    super.key,
    required this.names,
    required this.step,
    required this.running,
    required this.faded,
  });
  final List<String> names;
  final int step;
  final bool running, faded;
  @override
  State<PlanningBackdrop> createState() => _PlanningBackdropState();
}

typedef _Frame = ({String? photo, int step, Alignment angle});

class _PlanningBackdropState extends State<PlanningBackdrop> with SingleTickerProviderStateMixin {
  static const _angles = [Alignment(.56, -1), Alignment(-.32, -.2), Alignment(.32, 1), Alignment(.88, 0)];
  late final _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400), value: 1);
  Timer? _timer;
  int _index = 0;
  late List<String> _places;
  late _Frame _previous, _current;
  bool _reduce = false;
  bool _visible = true;

  _Frame _frame(int index, int step) {
    final keys = _places.isEmpty ? <String>[] : PlaceImage.photosOf(_places[index]);
    final single = _places.length == 1;
    final photo = keys.isEmpty ? null : keys[single ? (step - 1) % keys.length : 0];
    return (photo: photo, step: step, angle: single && keys.length < 4 ? _angles[step - 1] : Alignment.center);
  }

  void _reset() {
    _timer?.cancel();
    _timer = null;
    _places = widget.names.where((name) => PlaceImage.photosOf(name).isNotEmpty).toList();
    _index = 0;
    _prefetched = null;
    _previous = _current = _frame(0, widget.step);
    _motion.value = 1;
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
    if (!listEquals(old.names, widget.names)) _reset();
    _sync();
  }

  // Lượt dừng thì khung hình đứng tại chỗ. Riêng pha mờ giữa hai ảnh chạy nốt, để không kẹt ở hai ảnh chồng nhau.
  void _sync() {
    if (_reduce) {
      _index = 0;
      _current = _frame(0, widget.step);
      _motion.value = 1;
    }
    if (!_visible || !widget.running || _reduce) {
      _timer?.cancel();
      _timer = null;
      final fading = !_motion.isCompleted && _previous.photo != _current.photo;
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
    } else if (widget.step != _current.step) {
      _change(_frame(0, widget.step));
    }
    if (!_motion.isCompleted && !_motion.isAnimating) _motion.forward();
    _preload();
  }

  Alignment get _angle =>
      Alignment.lerp(_previous.angle, _current.angle, Curves.fastOutSlowIn.transform(_motion.value))!;

  void _change(_Frame next) {
    // Đang lia dở thì lia tiếp từ góc đang hiện, không giật về đích cũ.
    _previous = (photo: _current.photo, step: _current.step, angle: _angle);
    _current = next;
    _motion.forward(from: 0);
  }

  String? _prefetched;
  void _preload() {
    if (_places.isEmpty) return;
    final next = _frame((_index + 1) % _places.length, widget.step % 4 + 1).photo;
    if (next != _current.photo && next != _prefetched) {
      _prefetched = next;
      unawaited(precacheImage(AssetImage('assets/photos/$next.jpg'), context, onError: (_, _) {}));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _motion.dispose();
    super.dispose();
  }

  Widget _picture(BuildContext context, Widget? child) {
    final t = _motion.value;
    final photo = _current.photo;
    if (photo == null) return PlanningScenery(step: _current.step, from: _previous.step, progress: t);
    final angle = _angle;
    final image = PlanningImage(photo: photo, step: _current.step, alignment: angle);
    final fade = const Interval(0, 1400 / 2400, curve: Curves.ease).transform(t);
    return ClipRect(
      child: FractionallySizedBox(
        heightFactor: 1.24,
        alignment: angle,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (fade < 1 && _previous.photo != photo)
              PlanningImage(photo: _previous.photo!, step: _previous.step, alignment: _previous.angle),
            Opacity(opacity: _previous.photo == photo ? 1 : fade, child: image),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Stack(
      fit: StackFit.expand,
      children: [
        PlanningPhoto(
          faded: widget.faded,
          child: AnimatedBuilder(animation: _motion, builder: _picture),
        ),
        if (widget.names.length > 1 && _places.isNotEmpty) PlanningLabel(_places[_index]),
      ],
    ),
  );
}

class PlanningImage extends StatelessWidget {
  const PlanningImage({super.key, required this.photo, required this.step, this.alignment = Alignment.center});
  final String photo;
  final int step;
  final Alignment alignment;
  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/photos/$photo.jpg',
    fit: BoxFit.cover,
    alignment: photo == 'danang' ? const Alignment(.76, 0) : alignment,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => PlanningScenery(step: step),
  );
}

class PlanningLabel extends StatelessWidget {
  const PlanningLabel(this.name, {super.key});
  final String name;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      top: MediaQuery.paddingOf(context).top + AppSpace.s3,
      left: AppSize.touchMin + AppSpace.s6,
      right: AppSpace.s4,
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
