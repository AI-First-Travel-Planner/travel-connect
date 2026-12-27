import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/time_wheel_dialog.dart';

/// Chiều cao một dòng của cột cuộn giờ, phút (RD-57d).
const activityWheelItemExtent = timeWheelItemExtent;

/// Giờ cuối cùng một hoạt động được kết thúc trong ngày (TASK-028 §6 "Giờ hợp lệ").
const _lastMinute = 23 * 60 + 59;

/// Thời lượng chọn nhanh ở tấm "Ở lại bao lâu?" (design RD-57).
const activityStayOptions = [30, 60, 90, 120, 150, 180, 240];

/// Hộp "Chọn giờ hoạt động": hai cột cuộn giờ và phút (bước 5 phút). Trả giờ bắt đầu mới, `null` khi Huỷ.
/// "Xong" khoá khi giờ bắt đầu cộng [length] vượt nửa đêm.
Future<int?> showActivityTimePicker(BuildContext context, {required int initial, required int length}) =>
    showTimeWheelDialog(
      context,
      title: L10n.activityPickTime,
      initial: initial,
      isValid: (start) => start + length <= _lastMinute,
      hourKey: const Key('activity-hour-wheel'),
      minuteKey: const Key('activity-minute-wheel'),
    );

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
/// nơi cuối khoá "Đưa xuống sau"; [canReorder] `false` thì ẩn cả hai (TASK-120 §11 A1). "Chuyển vào dự phòng" chưa có endpoint nên không hiện (TASK-028 §11 Q2).
class ActivityOptionsButton extends StatelessWidget {
  const ActivityOptionsButton({
    super.key,
    required this.canMoveUp,
    required this.canMoveDown,
    this.canReorder = true,
    required this.onSelected,
  });

  final bool canMoveUp;
  final bool canMoveDown;
  final bool canReorder;
  final ValueChanged<ActivityMenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ActivityMenuAction>(
      tooltip: L10n.activityOptions,
      icon: const Icon(Icons.more_horiz),
      onSelected: onSelected,
      itemBuilder: (context) => [
        if (canReorder) ...[
          PopupMenuItem(value: ActivityMenuAction.moveUp, enabled: canMoveUp, child: const Text(L10n.activityMoveUp)),
          PopupMenuItem(value: ActivityMenuAction.moveDown, enabled: canMoveDown, child: const Text(L10n.activityMoveDown)),
        ],
        PopupMenuItem(
          value: ActivityMenuAction.delete,
          child: Text(L10n.activityDelete, style: TextStyle(color: AppColors.error)),
        ),
      ],
    );
  }
}
