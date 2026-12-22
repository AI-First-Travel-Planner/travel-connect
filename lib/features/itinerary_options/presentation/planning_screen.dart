import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/mock_planner.dart';
import '../state/plan_job_controller.dart';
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

  // Lượt thật (TASK-021). `null` khi chạy lượt giả.
  ProviderContainer? _container;
  ProviderSubscription<PlanJobState>? _subscription;
  ScaffoldMessengerState? _messenger;

  /// Chưa nhận lượt thì giữ "đang gửi": bộ điều khiển có thể còn giữ trạng thái của lượt trước.
  PlanJobState _real = const PlanStarting();

  /// Lượt thật khi có `serverTripId` (từ RD-31) hoặc lượt mở lại có chuyến trên máy chủ (Trang chủ).
  bool get _isReal => widget.serverTripId != null || widget.existingJob?.serverTripId != null;

  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    if (_isReal) {
      _job =
          widget.existingJob ??
          PlanningJob(
            draft: widget.draft,
            trip: state.previewTrip(widget.draft),
            serverTripId: widget.serverTripId,
          );
      _container = ProviderScope.containerOf(context, listen: false);
      // Sau khung đầu: bộ điều khiển đổi trạng thái và AppState phát thông báo, không làm trong lúc dựng cây.
      WidgetsBinding.instance.addPostFrameCallback((_) => _claimRealJob());
      return;
    }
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_container == null) return;
    // `ScaffoldMessenger.of` không gọi được trong `initState`. Đây là messenger của `MaterialApp`, sống lâu hơn route,
    // nên bộ điều khiển báo được cả khi màn chờ đã đóng (FR-T021-5).
    final messenger = ScaffoldMessenger.of(context);
    _messenger = messenger;
    _container!
        .read(planJobControllerProvider.notifier)
        .bind(
          app: AppScope.read(context),
          notify: (message) => messenger.showSnackBar(SnackBar(content: Text(message))),
        );
  }

  void _claimRealJob() {
    if (!mounted) return;
    final container = _container!;
    final controller = container.read(planJobControllerProvider.notifier);
    final existing = widget.existingJob;
    if (existing != null) {
      controller.attach(existing);
    } else {
      unawaited(controller.start(tripId: widget.serverTripId!, appJob: _job));
    }
    _subscription = container.listen<PlanJobState>(planJobControllerProvider, (_, next) => _onReal(next));
    _onReal(container.read(planJobControllerProvider));
  }

  void _onReal(PlanJobState next) {
    if (!mounted) return;
    final wasDone = _real is PlanSucceeded;
    setState(() => _real = next);
    if (next is PlanSucceeded && !wasDone) {
      // Mừng một chút rồi tự mở màn chọn phương án.
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 1800), () {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) _openOptions();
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

  bool get _inProgress => switch (_real) {
    PlanStarting() || PlanIdle() => true,
    PlanRunning(:final timedOut) => !timedOut,
    _ => false,
  };

  /// Thu nhỏ lượt thật: về màn gốc, AI vẫn chạy. RD-31 rời khỏi ngăn nên không tạo chuyến thứ hai (§11 Q4).
  void _minimize() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _messenger?.showSnackBar(const SnackBar(content: Text(L10n.planningMinimizedToast)));
  }

  void _goHome() => Navigator.of(context).popUntil((route) => route.isFirst);

  void _onBack() {
    if (_inProgress) {
      _minimize();
    } else {
      _goHome();
    }
  }

  PlanJobController get _controller => _container!.read(planJobControllerProvider.notifier);

  @override
  void dispose() {
    _timer?.cancel();
    _subscription?.close();
    _container?.read(planJobControllerProvider.notifier).detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final real = _isReal;
    final done = real ? _real is PlanSucceeded : _job.done;
    final failed = real && _real is PlanFailed;
    final city = _job.trip.destinations.isEmpty ? 'Chuyến mới' : _job.trip.destinations.first.name;
    final sub = [
      if (_job.draft.hasDates) '${_job.draft.dayCount} ngày',
      if (_job.draft.people != null) '${_job.draft.people} người',
    ].join(', ');
    final headline = done
        ? L10n.planningReady
        : failed
        ? L10n.planningFailedTitle
        : L10n.planning;
    final count = real && _real is PlanSucceeded ? (_real as PlanSucceeded).optionCount : 3;
    final problem = real ? _problem(context) : null;

    final scaffold = Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down),
          tooltip: L10n.planningMinimize,
          onPressed: real ? _onBack : () => Navigator.of(context).pop(),
        ),
        title: Text(headline),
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
                    Text(headline, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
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
                    if (problem != null)
                      problem
                    else ...[
                      _Globe(done: done),
                      const SizedBox(height: 24),
                      _Tell(
                        done: done,
                        doneText: real && _real is PlanSucceeded
                            ? (count == null ? L10n.planningOptionsNoCount : L10n.planningOptionsCount(count))
                            : L10n.planningOptions,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (problem == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: done
                    ? AppButton(
                        label: real && _real is PlanSucceeded
                            ? (count == null ? L10n.planningChoicesNoCount : L10n.planningChoicesCount(count))
                            : L10n.planningChoices,
                        icon: Icons.auto_awesome,
                        block: true,
                        onPressed: _openOptions,
                      )
                    : Column(
                        children: [
                          if (real && _real is PlanRunning && (_real as PlanRunning).pollError != null) ...[
                            AppBanner(
                              text: (_real as PlanRunning).offline
                                  ? context.l10n.stateOfflineMessage
                                  : context.l10n.stateErrorMessage,
                              tone: AppBannerTone.error,
                              action: TextButton(onPressed: _controller.pollNow, child: const Text(L10n.retry)),
                            ),
                            const SizedBox(height: 12),
                          ],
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
                            onPressed: real ? _minimize : () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
              ),
          ],
        ),
      ),
    );
    if (!real) return scaffold;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: scaffold,
    );
  }

  /// Trạng thái lỗi thay vùng giữa màn: câu, "Thử lại" (nếu thử lại được) và "Về Trang chủ" (TASK-021 §4).
  /// `null` khi lượt đang chạy hoặc đã xong.
  Widget? _problem(BuildContext context) {
    final l10n = context.l10n;
    return switch (_real) {
      PlanFailed(:final message) => _ProblemPanel(
        title: L10n.planningFailedTitle,
        message: message ?? l10n.stateErrorMessage,
        onRetry: _controller.retryAfterFailure,
        onHome: _goHome,
      ),
      PlanStartFailed(:final isOffline, :final retryable, :final serverMessage) => _ProblemPanel(
        message: isOffline ? l10n.stateOfflineMessage : (serverMessage ?? l10n.stateErrorMessage),
        mood: isOffline ? MascotMood.sleep : MascotMood.oops,
        onRetry: retryable ? _controller.retryStart : null,
        onHome: _goHome,
      ),
      PlanRunning(:final timedOut) when timedOut => _ProblemPanel(
        message: l10n.stateErrorMessage,
        onRetry: _controller.pollNow,
        onHome: _goHome,
      ),
      PlanCancelled() => _ProblemPanel(message: L10n.planningCancelled, mood: MascotMood.think, onHome: _goHome),
      PlanLost() => _ProblemPanel(message: l10n.stateErrorMessage, onHome: _goHome),
      _ => null,
    };
  }
}

/// Khối lỗi ở giữa màn chờ: linh vật, câu, "Thử lại" (có thể không có) và "Về Trang chủ".
class _ProblemPanel extends StatelessWidget {
  const _ProblemPanel({this.title, required this.message, this.mood = MascotMood.oops, this.onRetry, required this.onHome});

  final String? title;
  final String message;
  final MascotMood mood;
  final VoidCallback? onRetry;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ExcludeSemantics(child: AppMascot(size: 120, mood: mood)),
        const SizedBox(height: AppSpace.s4),
        // liveRegion: trạng thái đổi thì trình đọc màn hình đọc lại câu.
        Semantics(
          liveRegion: true,
          child: Column(
            children: [
              if (title != null) ...[
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                ),
                const SizedBox(height: AppSpace.s2),
              ],
              Text(message, textAlign: TextAlign.center, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s5),
        if (onRetry != null) ...[
          AppButton(label: L10n.retry, block: true, onPressed: onRetry),
          const SizedBox(height: AppSpace.s2),
        ],
        AppButton(
          label: L10n.planningHome,
          variant: onRetry == null ? AppButtonVariant.primary : AppButtonVariant.text,
          block: true,
          onPressed: onHome,
        ),
      ],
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
  const _Tell({required this.done, required this.doneText});

  final bool done;
  final String doneText;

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
          Flexible(child: Text(doneText, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600))),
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
