import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_dimens.dart';
import '../design_system/tokens/app_typography.dart';
import '../l10n/strings.dart';
import 'app_button.dart';

/// Chiều cao một nấc của cột cuộn giờ, phút (RD-57d).
const timeWheelItemExtent = 44.0;

const _minuteStep = 5;

/// Bảng chọn giờ hai cột cuộn, phút theo nấc 5. Nhận và trả số phút từ 0 giờ, `null` khi Huỷ.
///
/// [initial] không rơi vào nấc 5 phút thì mở ở nấc ngay trước. "Xong" tắt khi [isValid] trả `false`.
Future<int?> showTimeWheelDialog(
  BuildContext context, {
  required String title,
  required int initial,
  bool Function(int minutes)? isValid,
  Key hourKey = const Key('time-hour-wheel'),
  Key minuteKey = const Key('time-minute-wheel'),
}) => showDialog<int>(
  context: context,
  builder: (_) => _TimeWheelDialog(
    title: title,
    initial: initial,
    isValid: isValid,
    hourKey: hourKey,
    minuteKey: minuteKey,
  ),
);

class _TimeWheelDialog extends StatefulWidget {
  const _TimeWheelDialog({
    required this.title,
    required this.initial,
    required this.isValid,
    required this.hourKey,
    required this.minuteKey,
  });

  final String title;
  final int initial;
  final bool Function(int minutes)? isValid;
  final Key hourKey;
  final Key minuteKey;

  @override
  State<_TimeWheelDialog> createState() => _TimeWheelDialogState();
}

class _TimeWheelDialogState extends State<_TimeWheelDialog> {
  late int _hour = widget.initial ~/ 60;
  late int _minute = (widget.initial % 60) ~/ _minuteStep;
  late final _hours = FixedExtentScrollController(initialItem: _hour);
  late final _minutes = FixedExtentScrollController(initialItem: _minute);

  int get _value => _hour * 60 + _minute * _minuteStep;

  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  Widget _wheel({
    required Key key,
    required String label,
    required FixedExtentScrollController controller,
    required int count,
    required String Function(int) text,
    required ValueChanged<int> onChanged,
  }) {
    return Semantics(
      label: label,
      child: ListWheelScrollView.useDelegate(
        key: key,
        controller: controller,
        itemExtent: timeWheelItemExtent,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: onChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: count,
          builder: (context, i) => Center(child: Text(text(i), style: AppTypography.titleMd)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final valid = widget.isValid?.call(_value) ?? true;
    String two(int v) => v.toString().padLeft(2, '0');
    return AlertDialog(
      title: Text(widget.title, style: AppTypography.titleMd),
      content: SizedBox(
        height: timeWheelItemExtent * 5,
        width: 240,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: timeWheelItemExtent,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _wheel(
                    key: widget.hourKey,
                    label: L10n.activityHour,
                    controller: _hours,
                    count: 24,
                    text: two,
                    onChanged: (i) => setState(() => _hour = i),
                  ),
                ),
                Text(':', style: AppTypography.titleMd),
                Expanded(
                  child: _wheel(
                    key: widget.minuteKey,
                    label: L10n.activityMinute,
                    controller: _minutes,
                    count: 60 ~/ _minuteStep,
                    text: (i) => two(i * _minuteStep),
                    onChanged: (i) => setState(() => _minute = i),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      actions: [
        AppButton(label: L10n.cancel, variant: AppButtonVariant.text, onPressed: () => Navigator.pop(context)),
        AppButton(label: L10n.done, onPressed: valid ? () => Navigator.pop(context, _value) : null),
      ],
    );
  }
}
