import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';

Future<T?> openCheckinSheet<T>(BuildContext context, Widget sheet) {
  FocusManager.instance.primaryFocus?.unfocus();
  // Không dùng `showAppSheet`: tấm đó không nhích lên khi bàn phím bật sau lúc mở.
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
      child: sheet,
    ),
  );
}

class CheckinSheet extends StatelessWidget {
  const CheckinSheet({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s5),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              icon: const Icon(AppIcons.x),
            ),
          ],
        ),
        ...children,
      ],
    ),
  );
}

/// Tấm chọn một trong vài mục; trả giá trị đã chọn. Mỗi mục: giá trị, nhãn, câu giải thích.
class CheckinOptionSheet<T> extends StatelessWidget {
  const CheckinOptionSheet({
    super.key,
    required this.title,
    this.notes = const [],
    required this.selected,
    required this.options,
  });

  final String title;

  /// Các câu dưới tên tấm.
  final List<String> notes;

  /// `null` là không đánh dấu mục nào.
  final T? selected;
  final List<(T, String, String?)> options;

  @override
  Widget build(BuildContext context) => CheckinSheet(
    title: title,
    children: [
      for (final note in notes) CheckinSheetNote(note),
      for (final (value, label, body) in options)
        MergeSemantics(
          child: Semantics(
            button: true,
            selected: value == selected,
            child: InkWell(
              onTap: () => Navigator.pop(context, value),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                            if (body != null)
                              Text(body, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      if (value == selected) Icon(AppIcons.check, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class CheckinSheetNote extends StatelessWidget {
  const CheckinSheetNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.s2),
    child: Text(text, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
  );
}
