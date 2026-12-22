import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';

/// Chiều cao một dòng của cột cuộn giờ, phút (RD-57d).
const activityWheelItemExtent = 44.0;

/// Giờ cuối cùng một hoạt động được kết thúc trong ngày (TASK-028 §6 "Giờ hợp lệ").
const _lastMinute = 23 * 60 + 59;
const _minuteStep = 5;

/// Thời lượng chọn nhanh ở tấm "Ở lại bao lâu?" (design RD-57).
const activityStayOptions = [30, 60, 90, 120, 150, 180, 240];

/// Hộp "Chọn giờ hoạt động": hai cột cuộn giờ và phút (bước 5 phút). Trả giờ bắt đầu mới, `null` khi Huỷ.
/// "Xong" khoá khi giờ bắt đầu cộng [length] vượt nửa đêm.
Future<int?> showActivityTimePicker(BuildContext context, {required int initial, required int length}) =>
    showDialog<int>(context: context, builder: (_) => _TimePickerDialog(initial: initial, length: length));

class _TimePickerDialog extends StatefulWidget {
  const _TimePickerDialog({required this.initial, required this.length});

  final int initial;
  final int length;

  @override
  State<_TimePickerDialog> createState() => _TimePickerDialogState();
}

class _TimePickerDialogState extends State<_TimePickerDialog> {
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
        itemExtent: activityWheelItemExtent,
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
    final valid = _value + widget.length <= _lastMinute;
    String two(int v) => v.toString().padLeft(2, '0');
    return AlertDialog(
      title: Text(L10n.activityPickTime, style: AppTypography.titleMd),
      content: SizedBox(
        height: activityWheelItemExtent * 5,
        width: 240,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: activityWheelItemExtent,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _wheel(
                    key: const Key('activity-hour-wheel'),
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
                    key: const Key('activity-minute-wheel'),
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

/// Tấm "Ở lại bao lâu?": chip đang chọn sáng; chip làm hoạt động vượt nửa đêm bị khoá ([maxLength]).
Future<int?> showStaySheet(BuildContext context, {required int? current, required int maxLength}) =>
    showAppSheet<int>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(L10n.activityStayFor, style: AppTypography.titleMd),
            const SizedBox(height: 12),
            Builder(
              builder: (context) => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final minutes in activityStayOptions)
                    ChoiceChip(
                      label: Text(long(minutes)),
                      selected: minutes == current,
                      onSelected: minutes > maxLength ? null : (_) => Navigator.pop(context, minutes),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

/// Tấm "Chuyển sang ngày khác": mỗi ngày một dòng, ngày đang ở có dấu tích. Trả vị trí ngày được chọn.
Future<int?> showMoveDaySheet(
  BuildContext context, {
  required List<({DateTime date, int dayIndex})> days,
  required int current,
}) =>
    showAppSheet<int>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Text(L10n.activityMoveDay, style: AppTypography.titleMd),
            ),
            Flexible(
              child: Builder(
                builder: (context) => ListView(
                  shrinkWrap: true,
                  children: [
                    for (final (index, day) in days.indexed)
                      ListTile(
                        title: Text('${L10n.dayN} ${day.dayIndex}'),
                        subtitle: Text(L10n.activityDayRow(weekdayLong(day.date), day.date.day, day.date.month)),
                        trailing: index == current ? Icon(Icons.check, color: AppColors.primary) : null,
                        selected: index == current,
                        onTap: () => Navigator.pop(context, index),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

enum ActivityMenuAction { moveUp, moveDown, delete }

/// Nút ba chấm "Tuỳ chọn hoạt động" mở menu nổi cạnh nút (RD-57g). Nơi đầu ngày khoá "Đưa lên trước",
/// nơi cuối khoá "Đưa xuống sau". "Chuyển vào dự phòng" chưa có endpoint nên không hiện (TASK-028 §11 Q2).
class ActivityOptionsButton extends StatelessWidget {
  const ActivityOptionsButton({super.key, required this.canMoveUp, required this.canMoveDown, required this.onSelected});

  final bool canMoveUp;
  final bool canMoveDown;
  final ValueChanged<ActivityMenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ActivityMenuAction>(
      tooltip: L10n.activityOptions,
      icon: const Icon(Icons.more_horiz),
      onSelected: onSelected,
      itemBuilder: (context) => [
        PopupMenuItem(value: ActivityMenuAction.moveUp, enabled: canMoveUp, child: const Text(L10n.activityMoveUp)),
        PopupMenuItem(value: ActivityMenuAction.moveDown, enabled: canMoveDown, child: const Text(L10n.activityMoveDown)),
        PopupMenuItem(
          value: ActivityMenuAction.delete,
          child: Text(L10n.activityDelete, style: TextStyle(color: AppColors.error)),
        ),
      ],
    );
  }
}
