import 'package:flutter/material.dart';

import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_dimens.dart';
import '../../design_system/tokens/app_typography.dart';
import '../../l10n/l10n_context.dart';
import '../../utils/format.dart';
import '../../widgets/app_widgets.dart';

// Tấm "Thêm vào chuyến đi" (RD-63m, RD-18f): chọn ngày, giờ bắt đầu, thời lượng. Không biết repository: nơi mở
// tấm đưa dữ liệu vào và nhận lựa chọn qua [ScheduleSheet.onSubmit].

const _step = 15;
const _emptyDayStart = 9 * 60;
const _lastMinute = 23 * 60 + 59;
const _fixedDurations = [30, 60, 90, 120, 180, 240];

/// Chưa chọn thời lượng thì giới hạn giờ bắt đầu tính như 30 phút.
const _assumedDuration = 30;

/// Một ngày của lịch; [latestEnd] là giờ kết thúc muộn nhất (phút sau nửa đêm), `null` khi ngày trống.
class ScheduleDay {
  const ScheduleDay({required this.date, this.latestEnd});

  final DateTime date;
  final int? latestEnd;
}

class ScheduleChoice {
  const ScheduleChoice({required this.date, required this.startTime, required this.durationMinutes});

  final DateTime date;
  final int startTime;
  final int durationMinutes;

  int get endTime => startTime + durationMinutes;
}

/// Tấm đang chờ một lần thêm.
class ScheduleSession {
  ScheduleSession._(this._isOpen, this._sending);

  final bool Function() _isOpen;
  final VoidCallback _sending;

  /// `false` khi người dùng đã đóng tấm: không được gửi gì nữa.
  bool get isOpen => _isOpen();

  /// Bắt đầu gửi lên máy chủ: từ đây khoá đóng tấm và các nút khác.
  void sending() => _sending();
}

typedef ScheduleSubmit = Future<ScheduleStep> Function(ScheduleChoice choice, ScheduleSession session);

/// Tấm làm gì sau một lần thêm: đóng, hoặc ở lại kèm banner.
class ScheduleStep {
  const ScheduleStep.close() : close = true, message = null, actionLabel = null, action = null;

  const ScheduleStep.stay({this.message, this.actionLabel, this.action}) : close = false;

  final bool close;
  final String? message;
  final String? actionLabel;
  final ScheduleSubmit? action;
}

class ScheduleSheet extends StatefulWidget {
  const ScheduleSheet({
    super.key,
    required this.tripName,
    required this.placeName,
    required this.durationMinutes,
    required this.hasOpeningHours,
    required this.days,
    required this.initialDate,
    required this.onSubmit,
    this.onChanged,
  });

  final String tripName;
  final String placeName;

  /// Thời lượng của nơi; `null` là chưa biết, người dùng phải tự chọn (R-05.4).
  final int? durationMinutes;
  final bool hasOpeningHours;
  final List<ScheduleDay> days;
  final DateTime initialDate;
  final ScheduleSubmit onSubmit;

  /// Lựa chọn hiện tại; `null` khi chưa chọn thời lượng.
  final ValueChanged<ScheduleChoice?>? onChanged;

  @override
  State<ScheduleSheet> createState() => _ScheduleSheetState();
}

class _ScheduleSheetState extends State<ScheduleSheet> {
  late DateTime _date = widget.initialDate;
  late int? _duration = widget.durationMinutes;
  late int _start = _defaultStart();
  var _adjusted = false;
  var _busy = false;
  var _sending = false;
  var _closed = false;
  ScheduleStep? _banner;

  ScheduleDay get _day => widget.days.firstWhere((d) => d.date == _date, orElse: () => widget.days.first);

  int get _span => _duration ?? _assumedDuration;

  /// Sau giờ kết thúc muộn nhất của ngày, làm tròn lên 15 phút, không quá mốc còn kết thúc trong ngày.
  int _defaultStart() {
    final end = _day.latestEnd;
    final after = end == null ? _emptyDayStart : ((end + _step - 1) ~/ _step) * _step;
    final latest = ((_lastMinute - _span) ~/ _step) * _step;
    return after > latest ? latest : after;
  }

  @override
  void initState() {
    super.initState();
    _report();
  }

  @override
  void didUpdateWidget(ScheduleSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Đọc lại lịch thì giữ lựa chọn; chỉ đổi khi ngày đang chọn không còn.
    if (widget.days.any((d) => d.date == _date)) return;
    _date = widget.days.first.date;
    // Đổi ngày mà chưa tự chỉnh giờ thì lấy giờ mặc định của ngày mới (FR-T032-5).
    if (!_adjusted) _start = _defaultStart();
    _report();
  }

  void _report() {
    final duration = _duration;
    widget.onChanged?.call(
      duration == null ? null : ScheduleChoice(date: _day.date, startTime: _start, durationMinutes: duration),
    );
  }

  void _choose(VoidCallback change) {
    setState(change);
    _report();
  }

  Future<void> _run(ScheduleSubmit submit) async {
    final duration = _duration;
    if (_busy || duration == null) return;
    setState(() {
      _busy = true;
      _banner = null;
    });
    final step = await submit(
      ScheduleChoice(date: _day.date, startTime: _start, durationMinutes: duration),
      ScheduleSession._(() => mounted && !_closed, () {
        if (mounted) setState(() => _sending = true);
      }),
    );
    if (!mounted || _closed) return;
    if (step.close) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = false;
      _sending = false;
      _banner = step;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final duration = _duration;
    final ready = duration != null && _start + duration <= _lastMinute;
    final banner = _banner;
    final message = banner?.message;
    final action = banner?.action;
    final own = widget.durationMinutes;
    final durations = {..._fixedDurations, ?own}.toList()..sort();

    return PopScope(
      canPop: !_sending,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _closed = true;
      },
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s1, AppSpace.s1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.scheduleTitle, style: AppTypography.titleMd),
                        Text(
                          widget.placeName,
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _sending ? null : () => Navigator.of(context).maybePop(),
                    tooltip: l10n.placeSheetClose,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _tripCard(context),
                    _heading(l10n.scheduleChooseDay),
                    Wrap(
                      spacing: AppSpace.s2,
                      runSpacing: AppSpace.s2,
                      children: [
                        for (final (i, day) in widget.days.indexed)
                          KeyedSubtree(
                            key: ValueKey('schedule-day-$i'),
                            child: AppChip(
                              label: dayMonth(day.date),
                              selected: day.date == _day.date,
                              onPressed: _busy
                                  ? null
                                  : () => _choose(() {
                                      _date = day.date;
                                      if (!_adjusted) _start = _defaultStart();
                                    }),
                            ),
                          ),
                      ],
                    ),
                    _heading(l10n.scheduleStartTime),
                    Row(
                      children: [
                        IconButton.outlined(
                          onPressed: _busy || _start < _step
                              ? null
                              : () => _choose(() {
                                  _start -= _step;
                                  _adjusted = true;
                                }),
                          tooltip: l10n.scheduleEarlier,
                          icon: const Icon(Icons.remove),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                          child: Text(
                            clock(_start),
                            key: const ValueKey('schedule-start'),
                            style: AppTypography.titleMd,
                          ),
                        ),
                        IconButton.outlined(
                          onPressed: _busy || _start + _step + _span > _lastMinute
                              ? null
                              : () => _choose(() {
                                  _start += _step;
                                  _adjusted = true;
                                }),
                          tooltip: l10n.scheduleLater,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    _heading(l10n.scheduleStayLength),
                    if (own == null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.s2),
                        child: Text(l10n.scheduleMissingDuration, style: AppTypography.bodySm),
                      ),
                    Wrap(
                      spacing: AppSpace.s2,
                      runSpacing: AppSpace.s2,
                      children: [for (final m in durations) _durationChip(m)],
                    ),
                    if (!widget.hasOpeningHours)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.s3),
                        child: Text(
                          l10n.scheduleMissingHours,
                          style: AppTypography.bodySm.copyWith(color: AppColors.warning),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (message != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s2),
                child: Semantics(
                  liveRegion: true,
                  child: AppBanner(
                    text: message,
                    tone: AppBannerTone.warning,
                    action: action == null
                        ? null
                        : TextButton(
                            onPressed: _busy ? null : () => _run(action),
                            child: Text(banner!.actionLabel!),
                          ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s4, AppSpace.s3),
              child: AppButton(
                key: const ValueKey('schedule-submit'),
                label: l10n.scheduleTitle,
                block: true,
                busy: _busy,
                onPressed: ready ? () => _run(widget.onSubmit) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Chip làm giờ kết thúc vượt 23:59 thì khoá.
  Widget _durationChip(int minutes) {
    final fits = _start + minutes <= _lastMinute;
    final chip = AppChip(
      label: long(minutes),
      selected: minutes == _duration,
      onPressed: fits && !_busy ? () => _choose(() => _duration = minutes) : null,
    );
    return fits ? chip : Semantics(enabled: false, child: Opacity(opacity: .4, child: chip));
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.s4, bottom: AppSpace.s2),
    child: Text(text, style: AppTypography.label),
  );

  Widget _tripCard(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpace.s3),
    decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.md)),
    child: Row(
      children: [
        Icon(Icons.luggage_outlined, color: AppColors.primary),
        const SizedBox(width: AppSpace.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.scheduleTrip, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
              Text(widget.tripName, style: AppTypography.label),
              Text(
                dateRange(widget.days.first.date, widget.days.last.date),
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
