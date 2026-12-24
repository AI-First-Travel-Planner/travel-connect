import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/utils/format.dart';
import 'trip_sheet_frame.dart';

/// Số ngày của chuyến, tính cả ngày đi và ngày về.
const _maxDays = 14;

/// Tấm lịch tháng "Ngày đi và về" (RD-31d). Trả `null` khi đóng mà không chọn.
Future<DateTimeRange?> showTripDateSheet(BuildContext context, {DateTimeRange? initial, required DateTime today}) =>
    showModalBottomSheet<DateTimeRange>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _TripDateSheet(initial: initial, today: DateUtils.dateOnly(today)),
    );

class _TripDateSheet extends StatefulWidget {
  const _TripDateSheet({required this.initial, required this.today});

  final DateTimeRange? initial;
  final DateTime today;

  @override
  State<_TripDateSheet> createState() => _TripDateSheetState();
}

class _TripDateSheetState extends State<_TripDateSheet> {
  late DateTime? _start = _dateOnly(widget.initial?.start);
  late DateTime? _end = _dateOnly(widget.initial?.end);
  late DateTime _month = _monthOf(_start ?? widget.today);
  /// Khoảng đang có hoặc vừa chạm dài quá 14 ngày.
  late bool _tooLong = _start != null && _end != null && _daysBetween(_start!, _end!) >= _maxDays;

  /// Chuyến đang đi có ngày đi đã qua: vẫn chọn lại được từ ngày đó.
  late final DateTime _first = _start != null && _start!.isBefore(widget.today) ? _start! : widget.today;

  /// Xem được tới một năm sau, hoặc xa hơn nếu chuyến đã đặt xa hơn.
  late final DateTime _last = () {
    final yearAhead = DateUtils.addDaysToDate(widget.today, 365);
    return _end != null && _end!.isAfter(yearAhead) ? _end! : yearAhead;
  }();

  static DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);

  static DateTime? _dateOnly(DateTime? d) => d == null ? null : DateUtils.dateOnly(d);

  /// Tính theo ngày lịch, không theo giờ, để đổi giờ mùa không làm lệch.
  static int _daysBetween(DateTime a, DateTime b) =>
      DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

  void _tap(DateTime day) => setState(() {
    _tooLong = false;
    if (_start == null || _end != null || day.isBefore(_start!)) {
      _start = day;
      _end = null;
    } else if (_daysBetween(_start!, day) >= _maxDays) {
      _tooLong = true;
    } else {
      _end = day;
    }
  });

  void _move(int by) => setState(() => _month = DateUtils.addMonthsToMonthDate(_month, by));

  @override
  Widget build(BuildContext context) {
    final start = _start, end = _end;
    final picked = start != null && end != null && !_tooLong;
    return TripSheetFrame(
      title: L10n.dates,
      subtitle: start != null && end == null ? L10n.datesHintEnd : L10n.datesHintStart,
      error: _tooLong ? L10n.max14Days : null,
      doneLabel: picked ? L10n.chooseDays(_daysBetween(start, end) + 1) : L10n.chooseDates,
      onDone: picked ? () => Navigator.pop(context, DateTimeRange(start: start, end: end)) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: _month.isAfter(_monthOf(_first)) ? () => _move(-1) : null,
                tooltip: L10n.previousMonth,
                icon: const Icon(AppIcons.caretLeft),
              ),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    L10n.monthTitle(_month.month, _month.year),
                    textAlign: TextAlign.center,
                    style: AppTypography.titleMd,
                  ),
                ),
              ),
              IconButton(
                onPressed: _month.isBefore(_monthOf(_last)) ? () => _move(1) : null,
                tooltip: L10n.nextMonth,
                icon: const Icon(AppIcons.caretRight),
              ),
            ],
          ),
          ExcludeSemantics(
            child: Row(
              children: [
                for (final name in L10n.weekdaysShort)
                  Expanded(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s1),
          ..._weeks(),
        ],
      ),
    );
  }

  /// Các tuần của tháng đang xem, tuần bắt đầu từ thứ Hai.
  List<Widget> _weeks() {
    final lead = _month.weekday - 1;
    final count = DateUtils.getDaysInMonth(_month.year, _month.month);
    return [
      for (var from = 1 - lead; from <= count; from += 7)
        Row(
          children: [
            for (var day = from; day < from + 7; day++)
              Expanded(
                child: day < 1 || day > count
                    ? const SizedBox(height: AppSize.touchMin)
                    : _dayCell(DateTime(_month.year, _month.month, day)),
              ),
          ],
        ),
    ];
  }

  Widget _dayCell(DateTime day) {
    final start = _start, end = _end;
    final isStart = day == start, isEnd = day == end;
    final edge = isStart || isEnd;
    final ranged = start != null && end != null && start != end;
    final inside = ranged && !day.isBefore(start) && !day.isAfter(end);
    final enabled = !day.isBefore(_first) && !day.isAfter(_last);
    final band = inside ? AppColors.primaryContainer : null;
    return _DayCell(
      day: day,
      selected: edge || inside,
      edge: edge,
      today: day == widget.today,
      // Dải nền nối ngày đi với ngày về: nửa phải ở ngày đi, nửa trái ở ngày về.
      left: isStart ? null : band,
      right: isEnd ? null : band,
      onTap: enabled ? () => _tap(day) : null,
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.edge,
    required this.today,
    required this.left,
    required this.right,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;

  /// Ngày đi hoặc ngày về.
  final bool edge;
  final bool today;
  final Color? left;
  final Color? right;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    selected: selected,
    label: dayMonthYear(day),
    onTap: onTap,
    excludeSemantics: true,
    child: InkResponse(
      onTap: onTap,
      radius: 24,
      child: SizedBox(
        height: AppSize.touchMin,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              top: 4,
              bottom: 4,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final color in [left, right])
                    Expanded(child: color == null ? const SizedBox.shrink() : ColoredBox(color: color)),
                ],
              ),
            ),
            LayoutBuilder(
              builder: (context, box) {
                final size = min(42.0, box.maxWidth);
                return Container(
                  width: size,
                  height: size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: edge ? AppColors.primary : null,
                    border: today && !edge ? Border.all(color: AppColors.primary, width: 2) : null,
                  ),
                  child: Text(
                    '${day.day}',
                    style: AppTypography.body.copyWith(
                      fontWeight: edge ? FontWeight.w700 : FontWeight.w400,
                      color: edge
                          ? AppColors.onPrimary
                          : onTap == null
                          ? AppColors.textMuted.withValues(alpha: 0.5)
                          : AppColors.textPrimary,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}
