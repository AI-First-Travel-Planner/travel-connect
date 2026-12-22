import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/place_image.dart';
import '../data/option_photos.dart';
import 'options_screen.dart';

/// AI đang lên lịch trình (RD-61): cảnh trời – đồi – La Cà kể việc,
/// rời màn vẫn chạy, xong thì mừng 2,6 giây rồi tự mở màn chọn phương án.
class PlanningScreen extends StatefulWidget {
  const PlanningScreen({super.key, required this.draft, this.existingJob});

  final TripDraft draft;

  /// Mở lại lượt đang chạy từ Trang chủ.
  final PlanningJob? existingJob;

  @override
  State<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends State<PlanningScreen> {
  late PlanningJob _job;
  AppState? _state;
  bool _started = false;
  bool _leaving = false;
  Timer? _celebrate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = AppScope.read(context);
      _state = state;
      final job = widget.existingJob ?? state.running;
      if (job != null) {
        _job = job;
      } else {
        final trip = state.addTrip(widget.draft);
        _job = PlanningJob(draft: widget.draft, trip: trip);
        state.startPlanning(_job);
      }
      _started = true;
      state.addListener(_onChange);
      setState(() {});
      if (_job.done) _scheduleCelebration();
    });
  }

  void _onChange() {
    if (!mounted || !_started) return;
    setState(() {});
    if (_job.done) _scheduleCelebration();
  }

  void _scheduleCelebration() {
    if (_celebrate != null) return;
    _celebrate = Timer(const Duration(milliseconds: 2600), () {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) _openOptions();
    });
  }

  void _openOptions() {
    if (!mounted || _leaving) return;
    _leaving = true;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => OptionsScreen(job: _job)));
  }

  void _minimize() {
    Navigator.of(context).pop();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text(L10n.planningStillRunning)));
  }

  @override
  void dispose() {
    _celebrate?.cancel();
    _state?.removeListener(_onChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_started) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    final done = _job.done;
    final place = _job.trip.destinations.isEmpty ? null : _job.trip.destinations.first;
    final name = place?.name ?? L10n.tripNewShort;
    final sub = [
      if (_job.draft.hasDates) '${_job.draft.dayCount} ngày',
      if (_job.draft.people != null) '${_job.draft.people} người',
    ].join(', ');

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _Sky(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final h = box.maxHeight;
                final w = math.min(box.maxWidth, 430.0);
                final globeTop = h * 0.286;
                final tellTop = globeTop + 188;
                final walkerTop = tellTop + 46;
                final footTop = math.max(h * 0.831, walkerTop + 140 + 4);
                final mascotSize = math.min(
                  done ? 184.0 : 204.0,
                  math.min(h * 0.2394, (footTop - walkerTop - 4) / 1.142),
                ).clamp(140.0, 204.0);
                return Center(
                  child: SizedBox(
                    width: w,
                    height: h,
                    child: Stack(
                      children: [
                        Positioned(
                          top: h * 0.10,
                          left: 0,
                          right: 0,
                          child: _Say(done: done, name: name, sub: sub),
                        ),
                        Positioned(
                          top: globeTop,
                          left: 16,
                          right: 16,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: done
                                  ? _Fan(photos: OptionPhotos.pick(_job.options, place?.name))
                                  : _Globe(place: place),
                            ),
                          ),
                        ),
                        Positioned(
                          top: tellTop,
                          left: 16,
                          right: 16,
                          child: Center(child: _Tell(done: done)),
                        ),
                        Positioned(
                          top: walkerTop,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: AppMascot(size: mascotSize, mood: done ? MascotMood.happy : MascotMood.hi),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          top: footTop,
                          child: _Foot(done: done),
                        ),
                        Positioned(
                          left: 12,
                          top: 44,
                          child: IconButton(
                            onPressed: _minimize,
                            tooltip: L10n.planningMinimize,
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.onPrimary.withValues(alpha: 0.2),
                              foregroundColor: AppColors.onPrimary,
                            ),
                            icon: const Icon(Icons.keyboard_arrow_down),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Sky extends StatelessWidget {
  const _Sky();

  @override
  Widget build(BuildContext context) {
    final base = AppColors.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.30, 0.54, 0.70, 1],
          colors: [
            base,
            Color.alphaBlend(base.withValues(alpha: 0.55), AppColors.surface),
            Color.alphaBlend(base.withValues(alpha: 0.28), AppColors.surface),
            Color.alphaBlend(AppColors.warningContainer, AppColors.surface),
            AppColors.warningContainer,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 120,
            child: DecoratedBox(
              decoration: BoxDecoration(color: Color.alphaBlend(AppColors.success.withValues(alpha: 0.6), AppColors.textPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Say extends StatelessWidget {
  const _Say({required this.done, required this.name, required this.sub});

  final bool done;
  final String name;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final base = AppTypography.display;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Text(
            done ? L10n.planningReady : L10n.planning,
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w600),
          ),
          Transform.rotate(
            angle: -3 * math.pi / 180,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: base.copyWith(
                    color: AppColors.warningContainer,
                    fontWeight: FontWeight.w700,
                    shadows: [
                      Shadow(color: AppColors.textPrimary, offset: const Offset(0, 5), blurRadius: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (sub.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              sub,
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }
}

class _Globe extends StatefulWidget {
  const _Globe({this.place});

  final Destination? place;

  @override
  State<_Globe> createState() => _GlobeState();
}

class _GlobeState extends State<_Globe> with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();

  static const _orbit = [
    Icons.photo_camera_outlined,
    Icons.bed_outlined,
    Icons.restaurant_outlined,
    Icons.directions_car_outlined,
    Icons.beach_access_outlined,
  ];

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 188,
      height: 188,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.onPrimary,
                shape: BoxShape.circle,
                boxShadow: AppShadows.globe,
              ),
              padding: const EdgeInsets.all(6),
              child: ClipOval(
                child: ColoredBox(
                  color: AppColors.warningContainer,
                  child: widget.place == null
                      ? Center(child: Icon(Icons.map_outlined, size: 84, color: AppColors.textPrimary))
                      : PlaceImage(name: PlaceImage.keyFor(widget.place!.name)),
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _spin,
            builder: (_, _) => Transform.rotate(
              angle: _spin.value * 2 * math.pi,
              child: SizedBox(
                width: 188,
                height: 188,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    for (var i = 0; i < _orbit.length; i++)
                      Transform.translate(
                        offset: Offset(
                          112 * math.cos(2 * math.pi * i / _orbit.length - math.pi / 2),
                          112 * math.sin(2 * math.pi * i / _orbit.length - math.pi / 2),
                        ),
                        child: Transform.rotate(
                          angle: -_spin.value * 2 * math.pi,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              shape: BoxShape.circle,
                              boxShadow: AppShadows.card,
                            ),
                            child: Icon(_orbit[i], size: 20, color: AppColors.primary),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Fan extends StatelessWidget {
  const _Fan({this.photos = const []});

  final List<String> photos;

  static const _turns = [(-94.0, -8.0), (0.0, 0.0), (94.0, 8.0)];

  @override
  Widget build(BuildContext context) {
    final count = photos.isEmpty ? _turns.length : photos.length.clamp(1, 3);
    final start = (_turns.length - count) ~/ 2;
    final order = [for (var i = 0; i < count; i++) i];
    if (count == 3) order..removeAt(1)..add(1);
    return SizedBox(
      width: 300,
      height: 170,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          for (final i in order)
            Positioned(
              top: 8,
              child: Transform.translate(
                offset: Offset(_turns[start + i].$1, 0),
                child: Transform.rotate(
                  angle: _turns[start + i].$2 * math.pi / 180,
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: 112,
                    height: 156,
                    decoration: BoxDecoration(
                      color: AppColors.onPrimary,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: AppShadows.dialog,
                    ),
                    padding: const EdgeInsets.all(5),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(17),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          PlaceImage(name: _photoAt(i)),
                          Positioned(
                            left: 8,
                            top: 8,
                            child: Container(
                              width: 32,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: AppColors.warningContainer, shape: BoxShape.circle),
                              child: Text('${i + 1}',
                                  style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _photoAt(int i) => photos.isEmpty ? 'palms' : photos[i % photos.length];
}

class _Tell extends StatelessWidget {
  const _Tell({required this.done});

  final bool done;

  static const _items = [
    (Icons.place_outlined, L10n.planningStepPlace),
    (Icons.schedule, L10n.planningStepTime),
    (Icons.route, L10n.planningStepRoute),
    (Icons.restaurant_outlined, L10n.planningStepFood),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: 250,
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppShadows.card,
        ),
        child: done
            ? FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.celebration_outlined, size: 20, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(
                      L10n.planningOptions,
                      maxLines: 1,
                      style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                  ],
                ),
              )
            : _Steps(items: _items),
      ),
    );
  }
}

class _Steps extends StatefulWidget {
  const _Steps({required this.items});

  final List<(IconData, String)> items;

  @override
  State<_Steps> createState() => _StepsState();
}

class _StepsState extends State<_Steps> {
  Timer? _timer;
  int _i = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) setState(() => _i = (_i + 1) % widget.items.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (icon, text) = widget.items[_i];
    return AnimatedSwitcher(
      duration: AppMotion.base,
      child: Row(
        key: ValueKey(_i),
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _Foot extends StatelessWidget {
  const _Foot({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: done
            ? [TextSpan(text: L10n.planningOpening)]
            : [
                TextSpan(text: '${L10n.planningQuick}\n', style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
                TextSpan(text: L10n.planningKeepUsing),
              ],
      ),
      textAlign: TextAlign.center,
      style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
    );
  }
}
