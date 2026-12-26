import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/app_widgets.dart';

/// Tên ngôn ngữ theo mã đã lưu.
String languageLabel(String code) {
  final i = L10n.languageCodes.indexOf(code);
  return i < 0 ? L10n.languageNames.first : L10n.languageNames[i];
}

/// Ký hiệu và tên tiền tệ theo mã đã lưu.
String currencyLabel(String code) {
  final i = L10n.currencyCodes.indexOf(code);
  if (i < 0) return code;
  return '${L10n.currencySymbols[i]} ${L10n.currencyNames[i]}';
}

/// Tấm chọn ngôn ngữ (RD-39 b).
Future<String?> showLanguageSheet(BuildContext context, {required String current}) {
  return showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => _PickerSheet(
      title: L10n.settingsLanguageTitle,
      options: [
        for (final code in L10n.languageCodes) (code, languageLabel(code)),
      ],
      current: current,
    ),
  );
}

/// Tấm chọn tiền tệ (RD-39 c).
Future<String?> showCurrencySheet(BuildContext context, {required String current}) {
  return showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => _PickerSheet(
      title: L10n.settingsCurrencyTitle,
      options: [
        for (var i = 0; i < L10n.currencyCodes.length; i++)
          (L10n.currencyCodes[i], '${L10n.currencySymbols[i]}  ${L10n.currencyNames[i]}'),
      ],
      current: current,
      note: L10n.settingsCurrencyNote,
    ),
  );
}

class _PickerSheet extends StatelessWidget {
  const _PickerSheet({required this.title, required this.options, required this.current, this.note});

  final String title;
  final List<(String, String)> options;
  final String current;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: title,
      children: [
        Wrap(
          spacing: AppSpace.s2,
          runSpacing: AppSpace.s2,
          children: [
            for (final (value, label) in options)
              AppChip(
                label: label,
                selected: value == current,
                onPressed: () => Navigator.pop(context, value),
              ),
          ],
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.s3),
            child: Text(note!, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          ),
      ],
    );
  }
}

/// Khung chung của các tấm Cài đặt: tiêu đề, nút đóng và phần thân cuộn được.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: AppTypography.titleMd)),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: children,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
