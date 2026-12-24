import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/place_image.dart';
import '../../itinerary/presentation/detail_screen.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../trips/presentation/trips_screen.dart';
import '../data/mock_planner.dart';
import '../state/plan_options_controller.dart';
import 'planning_screen.dart';

/// Mã lỗi nghĩa là phương án của lượt này không còn trên máy chủ (TASK-022 §7).
const _goneCodes = {'PLANNER_OPTIONS_DISCARDED', 'PLANNER_JOB_NOT_FOUND'};

bool _isGone(Object? error) => error is ApiFailure && _goneCodes.contains(error.code);

/// So sánh phương án (RD-62): các phương án trên cùng một màn, theo đúng thứ
/// tự máy chủ trả về. Chạm để mở, các thẻ còn lại vẫn thấy tên và chi phí.
///
/// Job có `jobId` và `serverTripId` thì đọc phương án từ máy chủ (TASK-022);
/// không có thì dùng phương án đã nằm sẵn trong job (bản dữ liệu giả).
class OptionsScreen extends ConsumerStatefulWidget {
  const OptionsScreen({super.key, required this.job});

  final PlanningJob job;

  @override
  ConsumerState<OptionsScreen> createState() => _OptionsScreenState();
}

class _OptionsScreenState extends ConsumerState<OptionsScreen> {
  int _selected = 0;
  /// Chỉ số phương án đang gửi Chọn; RD-63e cũng nghe để khoá nút (BUG-024).
  final _choosing = ValueNotifier<int?>(null);
  String? _goneMessage;
  final _reported = <int>{};

  PlanningJob get _job => widget.job;

  bool get _remote => _job.jobId != null && _job.serverTripId != null;

  PlanOptionsController get _controller => ref.read(planOptionsControllerProvider(_job.jobId!).notifier);

  @override
  void initState() {
    super.initState();
    if (!_remote) return;
    // "Xem và chỉnh" và savePlan đọc phương án từ job, nên chép kết quả máy chủ vào đó.
    ref.listenManual(planOptionsControllerProvider(_job.jobId!), (_, next) {
      final options = next.value;
      if (options == null) return;
      _job.options = options;
      if (_selected >= options.length) _selected = 0;
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _choosing.dispose();
    super.dispose();
  }

  String _failureText(Failure failure) => switch (failure) {
    OfflineFailure() => context.l10n.stateOfflineMessage,
    _ => failure.displayMessage ?? context.l10n.stateErrorMessage,
  };

  void _markGone(Failure failure) => setState(() => _goneMessage = _failureText(failure));

  void _reopenTrips() {
    final navigator = Navigator.of(context);
    navigator.popUntil((r) => r.isFirst);
    navigator.push(MaterialPageRoute<void>(builder: (_) => const TripsScreen()));
  }

  /// Đường chọn chung của RD-62 và RD-63e; RD-63e (nếu đang mở) nằm trên màn này.
  Future<void> _confirm(int index) async {
    final options = _job.options;
    final option = options[index];
    final ok = await showAppDialog(
      context: context,
      title: '${L10n.optionsPickTitle} “${option.name}”?',
      message: option.isAlternative ? L10n.optionsPickAlternativeBody : L10n.optionsPickBodyFor(options.length),
      cancel: L10n.optionsReview,
      confirm: L10n.optionsChoose,
    );
    if (ok != true || !mounted) return;
    if (!_remote) {
      AppScope.read(context).savePlan(_job.trip, option);
      Navigator.of(context).popUntil((r) => r.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.optionsSaved)));
      return;
    }

    setState(() => _choosing.value = index);
    final result = await _controller.select(_job.serverTripId!, option);
    if (!mounted) return;
    setState(() => _choosing.value = null);
    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case Ok():
        final navigator = Navigator.of(context);
        // savePlan xoá `AppState.results` để RD-11 không mở lại RD-62; lịch hiện ra đọc từ máy chủ (TASK-051 FR-T051-3).
        AppScope.read(context).savePlan(_job.trip, option);
        final tripId = _job.serverTripId!;
        final title = _job.trip.title;
        final city = _job.trip.destinations.firstOrNull?.name;
        final localTrip = _job.trip;
        navigator.popUntil((r) => r.isFirst);
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => ItineraryScreen.server(tripId: tripId, title: title, city: city, localTrip: localTrip),
          ),
        );
        messenger
          ..removeCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text(L10n.optionsSaved)));
      case Err(:final failure) when _isGone(failure):
        _markGone(failure);
        // Phương án không còn thì RD-63e cũng đóng để thấy "Mở lại chuyến".
        final route = ModalRoute.of(context);
        if (route != null && route.isActive) Navigator.of(context).popUntil((r) => r == route);
      case Err(:final failure) when failure is ApiFailure && failure.code == 'TRIP_NOT_FOUND':
        messenger
          ..removeCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(_failureText(failure))));
        _reopenTrips();
      case Err(:final failure):
        // Giữ key của phương án này: bấm Chọn lại là thử lại cùng yêu cầu.
        messenger
          ..removeCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(_failureText(failure))));
    }
  }

  void _openDetail(int index) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => DetailScreen(
        job: _job,
        optionIndex: index,
        onChoose: _remote ? () => _confirm(index) : null,
        choosing: _choosing,
      ),
    ));
  }

  void _redo() {
    final state = AppScope.read(context);
    if (state.running != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.planningOtherTrip)));
      return;
    }
    _showWishSheet();
  }

  Future<void> _showWishSheet() async {
    final wishes = <String>{};
    final controller = TextEditingController();
    final result = await showAppSheet<List<String>>(
      context: context,
      child: StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(L10n.optionsWishTitle, style: AppTypography.titleMd)),
                  IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final w in MockPlanner.wishes)
                    AppChip(
                      label: w,
                      selected: wishes.contains(w),
                      onPressed: () => setSheet(() => wishes.contains(w) ? wishes.remove(w) : wishes.add(w)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: L10n.optionsWishHint,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Kết quả mới sẽ thay ba phương án này.',
                style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: L10n.redo,
                icon: Icons.auto_awesome,
                block: true,
                onPressed: () => Navigator.pop(ctx, [...wishes, if (controller.text.trim().isNotEmpty) controller.text.trim()]),
              ),
            ],
          ),
        ),
      ),
    );
    controller.dispose();
    if (result == null || !mounted) return;
    _job
      ..round += 1
      ..wishes = result;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => PlanningScreen(draft: _job.draft, existingJob: _restartJob()),
    ));
  }

  /// Lượt mới dùng chung chuyến đã tạo, chạy lại màn chờ rồi cập nhật chính job này.
  PlanningJob _restartJob() {
    final state = AppScope.read(context);
    _job
      ..done = false
      ..options = const [];
    state
      ..running = _job
      ..results = null;
    return _job;
  }

  Future<void> _flag(int index) async {
    final option = _job.options[index];
    final outcome = await showAppSheet<Result<void>>(
      context: context,
      child: _FlagSheet(
        send: (reason) => _remote ? _controller.report(option, reason) : Future.value(const Ok(null)),
        failureText: _failureText,
      ),
    );
    if (!mounted || outcome == null) return;
    switch (outcome) {
      case Ok():
        setState(() => _reported.add(index));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.optionsFlagSent)));
      case Err(:final failure):
        _markGone(failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gone = _goneMessage;
    if (gone != null) return _scaffold(title: _title(const []), body: _GoneView(message: gone, onReopen: _reopenTrips));
    if (!_remote) return _scaffold(title: _title(_job.options), body: _list(_job.options));

    final value = ref.watch(planOptionsControllerProvider(_job.jobId!));
    final error = value.hasError && !value.isLoading ? value.error : null;
    if (_isGone(error)) {
      return _scaffold(
        title: _title(const []),
        body: _GoneView(message: _failureText(error! as Failure), onReopen: _reopenTrips),
      );
    }
    return _scaffold(
      title: _title(value.value ?? const []),
      body: AsyncStateView<List<PlanOption>>(
        value: value,
        isEmpty: (_) => false,
        onRetry: _controller.reload,
        data: _list,
      ),
    );
  }

  Widget _title(List<PlanOption> options) {
    final alternative = options.any((o) => o.isAlternative);
    final count = options.isEmpty ? _job.optionCount ?? 3 : options.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          alternative ? L10n.optionsAlternativeTitle : L10n.optionsQuestion,
          style: AppTypography.headlineSm.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 2),
        Text(
          alternative ? L10n.optionsAlternativeSub : '${L10n.optionsSubFor(count)} ${_job.trip.title}',
          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  /// Đầu màn theo artboard: tiêu đề lớn, nút đóng tròn nền trắng bên phải, không thanh AppBar.
  Widget _scaffold({required Widget title, required Widget body}) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
            child: Row(
              children: [
                Expanded(child: title),
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.card,
                  ),
                  child: IconButton(
                    // Đang gửi Chọn thì không rời màn: máy chủ đã chọn mà máy chưa chép phương án.
                    onPressed: _choosing.value == null ? () => Navigator.of(context).popUntil((r) => r.isFirst) : null,
                    tooltip: 'Đóng, về Trang chủ',
                    iconSize: 24,
                    constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                    // Màu ở IconButton để khi khoá (onPressed null) nút vẫn xám theo theme.
                    color: AppColors.textPrimary,
                    icon: const Icon(Icons.close),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: body),
        ],
      ),
    ),
  );

  Widget _list(List<PlanOption> options) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
    children: [
      for (var i = 0; i < options.length; i++) ...[
        _OptionCard(
          option: options[i],
          cover: PlaceImage.keyFor(_job.trip.destinations.firstOrNull?.name ?? ''),
          crop: _OptionCard.crops[i % _OptionCard.crops.length],
          open: i == _selected,
          reported: _reported.contains(i),
          choosing: _choosing.value == i,
          onOpen: () => i == _selected ? _openDetail(i) : setState(() => _selected = i),
          onChoose: _choosing.value == null ? () => _confirm(i) : null,
          onView: () => _openDetail(i),
          onFlag: () => _flag(i),
        ),
        const SizedBox(height: 12),
      ],
      Center(
        child: TextButton.icon(
          onPressed: _choosing.value == null ? _redo : null,
          icon: const Icon(Icons.auto_awesome),
          label: const Text(L10n.optionsRedo),
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
        ),
      ),
    ],
  );
}

/// Phương án của lượt không còn (410/404): chỉ còn đường về danh sách chuyến (TASK-022 Q6).
class _GoneView extends StatelessWidget {
  const _GoneView({required this.message, required this.onReopen});

  final String message;
  final VoidCallback onReopen;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.info_outline, size: 40, color: AppColors.textSecondary),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: AppTypography.bodyMd),
          const SizedBox(height: 16),
          AppButton(label: L10n.optionsReopenTrip, onPressed: onReopen),
        ],
      ),
    ),
  );
}

/// Tấm báo phương án. Đóng với `Ok` khi gửi xong, với `Err` khi phương án không còn;
/// lỗi khác hiện ngay trong tấm để người dùng gửi lại.
class _FlagSheet extends StatefulWidget {
  const _FlagSheet({required this.send, required this.failureText});

  final Future<Result<void>> Function(String? reason) send;
  final String Function(Failure) failureText;

  @override
  State<_FlagSheet> createState() => _FlagSheetState();
}

class _FlagSheetState extends State<_FlagSheet> {
  final _reason = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final text = _reason.text.trim();
    final result = await widget.send(text.isEmpty ? null : text);
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.pop(context, result);
      case Err(:final failure) when _isGone(failure):
        Navigator.pop(context, result);
      case Err(:final failure):
        setState(() {
          _sending = false;
          _error = widget.failureText(failure);
        });
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(L10n.optionsFlag, style: AppTypography.titleMd)),
            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
          ],
        ),
        Text(L10n.optionsFlagBody, style: AppTypography.bodySm),
        const SizedBox(height: 12),
        TextField(
          controller: _reason,
          minLines: 3,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: L10n.optionsFlagReason,
            border: OutlineInputBorder(),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: AppTypography.captionSm.copyWith(color: AppColors.error)),
        ],
        const SizedBox(height: 12),
        AppButton(label: L10n.optionsFlagSend, block: true, busy: _sending, onPressed: _sending ? null : _send),
      ],
    ),
  );
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    required this.cover,
    required this.crop,
    required this.open,
    required this.reported,
    required this.choosing,
    required this.onOpen,
    required this.onChoose,
    required this.onView,
    required this.onFlag,
  });

  final PlanOption option;

  /// Khoá ảnh điểm đến của chuyến; cả ba thẻ dùng chung, mỗi thẻ cắt một góc ([crop]).
  final String cover;
  final Alignment crop;
  final bool open;
  final bool reported;
  final bool choosing;
  final VoidCallback onOpen;
  final VoidCallback? onChoose;
  final VoidCallback onView;
  final VoidCallback onFlag;

  /// Góc cắt theo bản chạy thử (`man-62.js`: 20% 90%, 85% 85%, 50% 70%).
  static const crops = [Alignment(-0.6, 0.8), Alignment(0.7, 0.7), Alignment(0, 0.4)];

  static const _closedHeight = 104.0;
  static const _openHeight = 208.0;

  static String _violationText(PlanViolationType type) => switch (type) {
    PlanViolationType.outsideOpeningHours => L10n.optionsViolationOpening,
    PlanViolationType.timeOverlap => L10n.optionsViolationOverlap,
    PlanViolationType.unknown => L10n.optionsViolationOther,
  };

  static String _violationLine(PlanViolation v) {
    final where = [
      if (v.dayIndex != null) 'Ngày ${v.dayIndex}',
      if (v.placeName != null) v.placeName!,
    ];
    final what = _violationText(v.type);
    if (where.isEmpty) return what;
    if (where.length == 1) return '${where.single} — $what';
    return '${where[0]}: ${where[1]} — $what';
  }

  String get _costLine {
    final who = option.travelerCountAssumed ? '· ${option.who}' : option.who;
    return '${L10n.optionsEstimate} ${money(option.estimatedCost)} $who'.trim();
  }

  Widget _warning(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.warning),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: AppTypography.captionSm.copyWith(color: AppColors.warning, fontWeight: FontWeight.w600)),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final over = option.overBudgetVnd;
    final onImage = AppColors.onPrimary;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Chiều cao là mức tối thiểu như `min-height` của bản chạy thử: chữ to 130% thì thẻ giãn, không tràn.
          AnimatedSize(
            duration: AppMotion.slow,
            curve: AppMotion.easeStandard,
            alignment: Alignment.topCenter,
            child: Stack(
              children: [
                Positioned.fill(
                  child: PlaceImage(name: cover, alignment: crop, overlay: true),
                ),
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: onOpen,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: open ? _openHeight : _closedHeight,
                        minWidth: double.infinity,
                      ),
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 56, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Chip nền cảnh báo: chữ trắng trên ảnh sẽ mất phân biệt bằng màu.
                              if (option.isAlternative)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: AppColors.warningContainer,
                                      borderRadius: BorderRadius.circular(AppRadius.sm),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      child: Text(
                                        L10n.optionsAlternativeLabel,
                                        style: AppTypography.captionSm.copyWith(
                                          color: AppColors.onWarningContainer,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              Text(
                                option.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleLg.copyWith(color: onImage, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                _costLine,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodyMd.copyWith(color: onImage, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Như bản chạy thử: chỉ thẻ đang mở có nút cờ (Sang chốt 23/12).
                if (open)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Opacity(
                      opacity: reported ? 0.6 : 1,
                      child: Material(
                        shape: const CircleBorder(),
                        color: AppColors.textPrimary.withValues(alpha: 0.5),
                        child: IconButton(
                          onPressed: reported ? null : onFlag,
                          tooltip: reported ? L10n.optionsFlagDone : L10n.optionsFlagTooltip,
                          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                          icon: Icon(reported ? Icons.flag : Icons.flag_outlined, size: 22, color: onImage),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var k = 0; k < option.preview.length; k++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Cột nhãn tối thiểu 66 như bản chạy thử, giãn khi chữ to thay vì bẻ "Ngày" / "1".
                          ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 66),
                            child: Text(
                              'Ngày ${k + 1}',
                              softWrap: false,
                              style: AppTypography.bodyMd.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option.preview[k],
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (option.violations.isNotEmpty) ...[
                    _warning(Icons.error_outline, L10n.optionsViolationCount(option.violations.length)),
                    for (final v in option.violations)
                      Padding(
                        padding: const EdgeInsets.only(left: 22, top: 2),
                        child: Text(_violationLine(v), style: AppTypography.captionSm),
                      ),
                  ],
                  if (option.overBudget)
                    _warning(
                      Icons.warning_amber_rounded,
                      over == null ? L10n.optionsOverBudget : '${L10n.optionsOverBudget} ${money(over)}',
                    ),
                  if (option.incomplete) _warning(Icons.info_outline, L10n.optionsIncomplete),
                  if (option.excludesIntercity)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(L10n.optionsIntercity, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                    ),
                  if (option.days.length > 3 || option.missing.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        [
                          if (option.days.length > 3) 'Còn ${option.days.length - 3} ngày nữa',
                          if (option.missing.isNotEmpty) '${L10n.optionsMissing} ${option.missing.join(', ')}',
                        ].join('. '),
                        style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: L10n.optionsViewDay,
                          variant: AppButtonVariant.tonal,
                          onPressed: onView,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppButton(label: L10n.optionsChoose, busy: choosing, onPressed: onChoose),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
