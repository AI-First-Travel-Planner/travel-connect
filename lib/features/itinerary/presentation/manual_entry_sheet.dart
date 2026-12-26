import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/app_widgets.dart';

// Nội dung "Nhập thủ công" (RD-18g) nằm thay chỗ nội dung tìm trong cùng tấm trượt RD-18 (TASK-033 FR-T033-1), nên
// `add_to_itinerary_sheet.dart` giữ tên, lỗi và việc mở RD-63m; file này chỉ vẽ.

/// Tên hoạt động dài tối đa 60 ký tự theo design (contract cho 100).
const manualNameMax = 60;

/// Thân tấm: "Quay lại tìm kiếm", ô tên, ba chip điền nhanh.
class ManualEntryBody extends StatelessWidget {
  const ManualEntryBody({
    super.key,
    required this.controller,
    required this.error,
    required this.onChanged,
    required this.onBack,
  });

  final TextEditingController controller;

  /// Câu của máy chủ dưới ô tên; `null` là không có lỗi.
  final String? error;
  final ValueChanged<String> onChanged;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chips = [l10n.manualChipWalk, l10n.manualChipShop, l10n.manualChipFriends];
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s4),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: l10n.manualBack,
            icon: Icons.arrow_back,
            variant: AppButtonVariant.text,
            onPressed: onBack,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.s2, bottom: AppSpace.s2),
          child: Text(l10n.manualNameLabel, style: AppTypography.label),
        ),
        TextField(
          key: const ValueKey('manual-name'),
          controller: controller,
          onChanged: onChanged,
          inputFormatters: [LengthLimitingTextInputFormatter(manualNameMax)],
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(hintText: l10n.manualNameHint, errorText: error),
        ),
        const SizedBox(height: AppSpace.s3),
        Wrap(
          spacing: AppSpace.s2,
          runSpacing: AppSpace.s2,
          children: [
            for (final chip in chips)
              AppChip(
                label: chip,
                selected: controller.text == chip,
                onPressed: () {
                  controller.text = chip;
                  onChanged(chip);
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// Nút chính "Chọn ngày và giờ"; khoá khi tên trống hoặc chỉ có khoảng trắng (AC-2).
class ManualEntryFooter extends StatelessWidget {
  const ManualEntryFooter({super.key, required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s3),
      child: AppButton(
        key: const ValueKey('manual-schedule'),
        label: context.l10n.manualChooseTime,
        block: true,
        onPressed: enabled ? onPressed : null,
      ),
    ),
  );
}
