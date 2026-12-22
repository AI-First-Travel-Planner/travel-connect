import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/mock_planner.dart';
import 'options_screen.dart';

/// AI đang lên lịch trình (RD-61): chờ, rời màn vẫn chạy, báo khi xong.
/// Mỗi lúc chỉ chạy một lượt, như prototype.
class PlanningScreen extends StatefulWidget {
  const PlanningScreen({super.key, required this.draft, this.existingJob, this.serverTripId});

  final TripDraft draft;

  /// Mở lại lượt đang chạy từ Trang chủ.
  final PlanningJob? existingJob;

  /// Chuyến đã tạo trên máy chủ từ RD-31 (TASK-025): lượt giả không tạo chuyến cục bộ nữa, chuyến chỉ có trên máy
  /// chủ. TASK-021 dùng `id` này để tạo lượt AI thật. `null` (Trang chủ, mở lại lượt) thì giữ hành vi cũ.
  final String? serverTripId;

  @override
  State<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends State<PlanningScreen> {
  Timer? _timer;
  late PlanningJob _job;

  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    if (widget.existingJob != null) {
      _job = widget.existingJob!;
    } else if (state.running != null) {
      _job = state.running!;
    } else {
      // Không tạo chuyến trong lúc build: AppState.addTrip phát notifyListeners
      // sẽ làm ancestor markNeedsBuild giữa build (lỗi setState during build).
      _job = PlanningJob(draft: widget.draft, trip: state.previewTrip(widget.draft));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // Chuyến từ máy chủ: giữ chuyến xem trước, phương án chọn ở màn giả chỉ gắn vào đó (Sang chốt 22/12).
        final trip = widget.serverTripId == null ? state.addTrip(widget.draft) : _job.trip;
        _job = PlanningJob(draft: widget.draft, trip: trip);
        state.running = _job;
        _timer = Timer(const Duration(seconds: 2), () => _finish(state));
        setState(() {});
      });
    }
    if (_job.done) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openOptions();
      });
    }
  }

  void _finish(AppState state) {
    if (!mounted) return;
    final job = _job;
    job
      ..options = MockPlanner.plan(widget.draft, round: job.round, wish: job.wishes)
      ..done = true;
    state
      ..running = null
      ..results = job;
    setState(() {});
    // Mừng một chút rồi tự mở màn chọn phương án.
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) _openOptions();
    });
  }

  void _openOptions() {
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => OptionsScreen(job: _job)));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = _job.done;
    final city = _job.trip.destinations.isEmpty ? 'Chuyến mới' : _job.trip.destinations.first.name;
    final sub = [
      if (_job.draft.hasDates) '${_job.draft.dayCount} ngày',
      if (_job.draft.people != null) '${_job.draft.people} người',
    ].join(', ');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down),
          tooltip: L10n.planningMinimize,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(done ? L10n.planningReady : L10n.planning),
      ),
      body: AnimatedContainer(
        duration: AppMotion.slow,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.surfaceVariant, AppColors.background],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Column(
                  children: [
                    Text(done ? L10n.planningReady : L10n.planning, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text(
                      city,
                      textAlign: TextAlign.center,
                      style: AppTypography.numeral.copyWith(color: AppColors.textPrimary, letterSpacing: -1),
                    ),
                    if (sub.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(sub, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    ],
                    const SizedBox(height: 24),
                    _Globe(done: done),
                    const SizedBox(height: 24),
                    _Tell(done: done),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: done
                  ? AppButton(
                      label: L10n.planningChoices,
                      icon: Icons.auto_awesome,
                      block: true,
                      onPressed: _openOptions,
                    )
                  : Column(
                      children: [
                        Text(
                          L10n.planningQuick,
                          textAlign: TextAlign.center,
                          style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          L10n.planningKeepUsing,
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        AppButton(
                          label: L10n.planningMinimize,
                          variant: AppButtonVariant.text,
                          icon: Icons.keyboard_arrow_down,
                          block: true,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quả địa cầu có ảnh điểm đến và các biểu tượng bay quanh (bản Flutter của `.globe`).
class _Globe extends StatefulWidget {
  const _Globe({required this.done});

  final bool done;

  @override
  State<_Globe> createState() => _GlobeState();
}

class _GlobeState extends State<_Globe> with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 12));

  @override
  void initState() {
    super.initState();
    if (!widget.done) _spin.repeat();
  }

  @override
  void didUpdateWidget(covariant _Globe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.done) {
      _spin.stop();
    } else if (!_spin.isAnimating) {
      _spin.repeat();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const orbit = [Icons.photo_camera_outlined, Icons.hotel_outlined, Icons.restaurant_outlined, Icons.directions_car_outlined, Icons.beach_access_outlined];
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surfaceVariant, width: 6),
              boxShadow: AppShadows.card,
            ),
            child: Icon(widget.done ? Icons.check_rounded : Icons.map_outlined, size: 56, color: AppColors.primary),
          ),
          AnimatedBuilder(
            animation: _spin,
            builder: (_, _) => Transform.rotate(
              angle: _spin.value * 2 * math.pi,
              child: SizedBox(
                width: 220,
                height: 220,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    for (var i = 0; i < orbit.length; i++)
                      Transform.translate(
                        offset: Offset(
                          100 * math.cos(2 * math.pi * i / orbit.length),
                          100 * math.sin(2 * math.pi * i / orbit.length),
                        ),
                        child: Transform.rotate(
                          angle: -_spin.value * 2 * math.pi,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.card),
                            child: Icon(orbit[i], size: 20, color: AppColors.primary),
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

/// Việc AI làm, kể lần lượt; xong thì thay bằng lời chúc.
class _Tell extends StatelessWidget {
  const _Tell({required this.done});

  final bool done;

  static const _items = [
    (Icons.place_outlined, 'Mình chọn nơi đáng ghé'),
    (Icons.schedule, 'Xếp giờ cho thong thả'),
    (Icons.route, 'Tính đường đi lại'),
    (Icons.restaurant_outlined, 'Tìm quán ăn gần đó'),
  ];

  @override
  Widget build(BuildContext context) {
    if (done) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.celebration_outlined, color: AppColors.primary),
          const SizedBox(width: 8),
          Flexible(child: Text(L10n.planningOptions, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600))),
        ],
      );
    }
    return Column(
      children: [
        for (var i = 0; i < _items.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_items[i].$1, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Flexible(child: Text(_items[i].$2, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary))),
              ],
            ),
          ),
      ],
    );
  }
}
