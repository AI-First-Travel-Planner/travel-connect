import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'sheet_shell.dart';

const _muted = Color(0xFF64748B);
const _disabled = Color(0xFFCBD5E1);
const _band = Color(0xFFE6F4F1);
const _border = Color(0xFFE2E8F0);

enum RangeField { depart, returning }

class DateRangeValue {
  const DateRangeValue({required this.depart, required this.returnDate});

  final DateTime depart;
  final DateTime returnDate;

  int get days => returnDate.difference(depart).inDays + 1;

  int get nights => returnDate.difference(depart).inDays;
}

String formatDdMmYyyy(DateTime date) {
  final dd = date.day.toString().padLeft(2, '0');
  final mm = date.month.toString().padLeft(2, '0');
  return '$dd/$mm/${date.year}';
}

Future<DateRangeValue?> showDateRangeSheet(
  BuildContext context, {
  DateTime? depart,
  DateTime? returnDate,
  RangeField focus = RangeField.depart,
}) {
  return showModalBottomSheet<DateRangeValue>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x800F172A),
    builder: (_) => _DateRangeSheet(
      depart: depart,
      returnDate: returnDate,
      focus: focus,
    ),
  );
}

class _DateRangeSheet extends StatefulWidget {
  const _DateRangeSheet({
    this.depart,
    this.returnDate,
    required this.focus,
  });

  final DateTime? depart;
  final DateTime? returnDate;
  final RangeField focus;

  @override
  State<_DateRangeSheet> createState() => _DateRangeSheetState();
}

class _DateRangeSheetState extends State<_DateRangeSheet> {
  late DateTime? _depart = widget.depart;
  late DateTime? _returnDate = widget.returnDate;
  late RangeField _focus = widget.focus;

  late DateTime _month = _startMonth;

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime get _startMonth {
    final base = widget.depart ?? widget.returnDate ?? DateTime.now();
    return DateTime(base.year, base.month);
  }

  bool get _canPrev {
    final first = DateTime(_today.year, _today.month);
    return _month.isAfter(first);
  }

  bool get _canNext => _month.isBefore(DateTime(_today.year + 5, 12));

  bool _same(DateTime a, DateTime? b) =>
      b != null && a.year == b.year && a.month == b.month && a.day == b.day;

  bool get _complete => _depart != null && _returnDate != null;

  void _tapDay(DateTime day) {
    if (day.isBefore(_today)) return;
    setState(() {
      if (_focus == RangeField.depart || _depart == null) {
        _depart = day;
        if (_returnDate != null && _returnDate!.isBefore(day)) {
          _returnDate = null;
        }
        _focus = _returnDate == null ? RangeField.returning : _focus;
      } else {
        if (day.isBefore(_depart!)) {
          _depart = day;
          _returnDate = null;
          _focus = RangeField.returning;
        } else {
          _returnDate = day;
          _focus = RangeField.depart;
        }
      }
    });
  }

  void _reset() {
    setState(() {
      _depart = null;
      _returnDate = null;
      _focus = RangeField.depart;
      _month = DateTime(_today.year, _today.month);
    });
  }

  void _confirm() {
    if (!_complete) return;
    Navigator.of(context).pop(
      DateRangeValue(depart: _depart!, returnDate: _returnDate!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nights = _complete ? _returnDate!.difference(_depart!).inDays : 0;
    final days = _complete ? nights + 1 : 0;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SheetShell(
        title: 'Chọn ngày',
        onClose: () => Navigator.of(context).pop(),
        footer: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
          ),
          child: Row(
            children: [
              OutlinedButton(
                onPressed: _complete || _depart != null ? _reset : null,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Đặt lại'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: _complete ? _confirm : null,
                    child: const Text('Xác nhận'),
                  ),
                ),
              ),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _DateBox(
                    label: 'Ngày đi',
                    value: _depart,
                    active: _focus == RangeField.depart,
                    onTap: () => setState(() => _focus = RangeField.depart),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DateBox(
                    label: 'Ngày về',
                    value: _returnDate,
                    active: _focus == RangeField.returning,
                    onTap: () => setState(() => _focus = RangeField.returning),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 24,
              child: Text(
                _complete
                    ? '$days ngày $nights đêm'
                    : 'Chọn ngày đi rồi chọn ngày về',
                style: TextStyle(
                  fontSize: 13,
                  height: 20 / 13,
                  fontWeight: _complete ? FontWeight.w600 : FontWeight.w400,
                  color: _complete ? AppColors.primary : _muted,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _MonthHeader(
              month: _month,
              canPrev: _canPrev,
              canNext: _canNext,
              onPrev: () => setState(() {
                _month = DateTime(_month.year, _month.month - 1);
              }),
              onNext: () => setState(() {
                _month = DateTime(_month.year, _month.month + 1);
              }),
            ),
            const SizedBox(height: 8),
            const _WeekdayRow(),
            const SizedBox(height: 4),
            _MonthGrid(
              month: _month,
              today: _today,
              depart: _depart,
              returnDate: _returnDate,
              same: _same,
              onTap: _tapDay,
            ),
          ],
        ),
      ),
    );
  }
}

class _DateBox extends StatelessWidget {
  const _DateBox({
    required this.label,
    required this.value,
    required this.active,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFF0FDFA) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? AppColors.primary : _border,
            width: active ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                height: 16 / 12,
                color: _muted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value == null ? 'Chọn ngày' : formatDdMmYyyy(value!),
              style: TextStyle(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w600,
                color: value == null
                    ? const Color(0xFF94A3B8)
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.month,
    required this.canPrev,
    required this.canNext,
    required this.onPrev,
    required this.onNext,
  });

  final DateTime month;
  final bool canPrev;
  final bool canNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Tháng ${month.month} năm ${month.year}',
            style: const TextStyle(
              fontSize: 15,
              height: 22 / 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        IconButton(
          onPressed: canPrev ? onPrev : null,
          icon: const Icon(Icons.chevron_left),
          tooltip: 'Tháng trước',
        ),
        IconButton(
          onPressed: canNext ? onNext : null,
          icon: const Icon(Icons.chevron_right),
          tooltip: 'Tháng sau',
        ),
      ],
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  const _WeekdayRow();

  static const _labels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final label in _labels)
          Expanded(
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w500,
                  color: _muted,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.today,
    required this.depart,
    required this.returnDate,
    required this.same,
    required this.onTap,
  });

  final DateTime month;
  final DateTime today;
  final DateTime? depart;
  final DateTime? returnDate;
  final bool Function(DateTime, DateTime?) same;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final firstWeekday = DateTime(month.year, month.month, 1).weekday;
    final leading = firstWeekday - 1;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final total = ((leading + daysInMonth) / 7).ceil() * 7;
    final cells = <Widget>[];
    for (var i = 0; i < total; i++) {
      final dayNumber = i - leading + 1;
      if (dayNumber < 1 || dayNumber > daysInMonth) {
        cells.add(const SizedBox(height: 44));
      } else {
        final day = DateTime(month.year, month.month, dayNumber);
        cells.add(
          Expanded(
            child: _DayCell(
              day: day,
              isToday: same(day, today),
              isDepart: same(day, depart),
              isReturn: same(day, returnDate),
              inRange: depart != null &&
                  returnDate != null &&
                  day.isAfter(depart!) &&
                  day.isBefore(returnDate!),
              bandLeft: depart != null &&
                  returnDate != null &&
                  same(day, depart) &&
                  !same(day, returnDate),
              bandRight: depart != null &&
                  returnDate != null &&
                  same(day, returnDate) &&
                  !same(day, depart),
              disabled: day.isBefore(today),
              onTap: () => onTap(day),
            ),
          ),
        );
      }
    }
    return Column(
      children: [
        for (var row = 0; row < cells.length ~/ 7; row++)
          Row(
            children: [
              for (var col = 0; col < 7; col++) cells[row * 7 + col],
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isDepart,
    required this.isReturn,
    required this.inRange,
    required this.bandLeft,
    required this.bandRight,
    required this.disabled,
    required this.onTap,
  });

  final DateTime day;
  final bool isToday;
  final bool isDepart;
  final bool isReturn;
  final bool inRange;
  final bool bandLeft;
  final bool bandRight;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final endpoint = isDepart || isReturn;
    return SizedBox(
      height: 44,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: disabled ? null : onTap,
        child: Stack(
          children: [
            if (inRange)
              const Positioned.fill(child: ColoredBox(color: _band)),
            if (bandLeft)
              const Positioned.fill(
                child: Row(
                  children: [
                    Expanded(child: SizedBox.expand()),
                    Expanded(child: ColoredBox(color: _band)),
                  ],
                ),
              ),
            if (bandRight)
              const Positioned.fill(
                child: Row(
                  children: [
                    Expanded(child: ColoredBox(color: _band)),
                    Expanded(child: SizedBox.expand()),
                  ],
                ),
              ),
            Center(
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: endpoint ? AppColors.primary : Colors.transparent,
                  shape: BoxShape.circle,
                  border: isToday && !endpoint
                      ? Border.all(color: AppColors.primary, width: 1.5)
                      : null,
                ),
                child: Text(
                  '${day.day}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: endpoint ? FontWeight.w600 : FontWeight.w400,
                    color: endpoint
                        ? Colors.white
                        : disabled
                        ? _disabled
                        : isToday
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
