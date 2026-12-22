import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/mock_planner.dart';

/// Tấm chọn mong muốn trước khi lên lịch lại (RD-62, dùng chung với Trang chủ).
Future<List<String>?> showRedoSheet(BuildContext context, {required String note}) {
  final wishes = <String>{};
  final controller = TextEditingController();
  return showAppSheet<List<String>>(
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
            Text(note, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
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
  ).whenComplete(controller.dispose);
}
