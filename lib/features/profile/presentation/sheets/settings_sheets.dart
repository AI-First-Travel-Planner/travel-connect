import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/me_profile.dart';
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

/// Tấm nhập mã giới thiệu (RD-39 m).
Future<String?> showReferralSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => const _ReferralSheet(),
  );
}

/// Tấm góp ý và báo lỗi (RD-39 n); trả `true` khi đã gửi.
Future<bool?> showFeedbackSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => const _FeedbackSheet(),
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

class _ReferralSheet extends StatefulWidget {
  const _ReferralSheet();

  @override
  State<_ReferralSheet> createState() => _ReferralSheetState();
}

class _ReferralSheetState extends State<_ReferralSheet> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    final raw = _code.text.trim();
    if (raw.isEmpty) return;
    final user = raw.replaceFirst(RegExp('^inv-', caseSensitive: false), '').toLowerCase();
    if (!MeProfile.usedUsernames.contains(user)) {
      setState(() => _error = L10n.settingsReferralNotFound);
      return;
    }
    Navigator.pop(context, 'INV-$user');
  }

  @override
  Widget build(BuildContext context) {
    final filled = _code.text.trim().isNotEmpty;
    return _SheetFrame(
      title: L10n.settingsReferralTitle,
      children: [
        Text(L10n.settingsReferralHint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: AppSpace.s4),
        AppField(
          label: L10n.settingsReferralLabel,
          error: _error,
          child: TextField(
            controller: _code,
            autofocus: true,
            textCapitalization: TextCapitalization.none,
            maxLength: 40,
            decoration: const InputDecoration(
              hintText: L10n.settingsReferralPlaceholder,
              border: InputBorder.none,
              counterText: '',
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        AppButton(
          label: L10n.settingsReferralSubmit,
          block: true,
          onPressed: filled ? _submit : null,
        ),
      ],
    );
  }
}

class _FeedbackSheet extends StatefulWidget {
  const _FeedbackSheet();

  @override
  State<_FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<_FeedbackSheet> {
  final _content = TextEditingController();
  int _kind = 0;

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filled = _content.text.trim().isNotEmpty;
    return _SheetFrame(
      title: L10n.settingsFeedbackTitle,
      children: [
        Wrap(
          spacing: AppSpace.s2,
          runSpacing: AppSpace.s2,
          children: [
            for (final (i, label) in [(0, L10n.settingsFeedbackKind), (1, L10n.settingsFeedbackBug)])
              AppChip(
                label: label,
                selected: _kind == i,
                onPressed: () => setState(() => _kind = i),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.s4),
        AppField(
          label: L10n.settingsFeedbackContent,
          child: TextField(
            controller: _content,
            minLines: 4,
            maxLines: 6,
            maxLength: 1000,
            decoration: InputDecoration(
              hintText: _kind == 0 ? L10n.settingsFeedbackHint : L10n.settingsFeedbackBugHint,
              border: InputBorder.none,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        AppButton(
          label: L10n.settingsFeedbackSend,
          block: true,
          onPressed: filled ? () => Navigator.pop(context, true) : null,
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
