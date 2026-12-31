import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/network/uuid_v7.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/trip_expense/domain/trip_expense.dart';
import '../../../core/shared/trip_expense/presentation/expense_inputs.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../state/expense_tab_controller.dart';

/// "13 thg 12", hôm nay thì thêm ", hôm nay".
String expenseDayLabel(AppLocalizations l10n, DateTime day, DateTime today) {
  final text = dayMonth(day);
  return DateUtils.isSameDay(day, today) ? l10n.expenseToday(text) : text;
}

/// Màn "Thêm chi tiêu" (RD-22f, 22g, 57h). [onSubmit] ghi khoản chi qua state; xong thì đóng và trả [ExpenseAdded]
/// để nơi mở báo ngưỡng ngân sách.
class ExpenseFormScreen extends StatefulWidget {
  /// Mở từ tab Chi tiêu: chọn được ngày trong [days].
  const ExpenseFormScreen({super.key, required ExpenseDays this.days, required this.onSubmit})
      : activity = null,
        category = null,
        date = null;

  /// Mở từ một hoạt động (RD-57h): ngày và nơi theo hoạt động, chọn sẵn [category].
  const ExpenseFormScreen.forActivity({
    super.key,
    required ({String id, String placeName}) this.activity,
    required DateTime this.date,
    required this.category,
    required this.onSubmit,
  }) : days = null;

  final ExpenseDays? days;
  final ({String id, String placeName})? activity;
  final DateTime? date;
  final ExpenseCategory? category;
  final Future<Result<ExpenseAdded>> Function(ExpenseDraft draft, String idempotencyKey) onSubmit;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  /// Khoá của từng nội dung đã gửi trong lúc màn còn mở: gửi lại đúng nội dung nào thì dùng lại khoá đó, để lần gửi
  /// trước lỡ đã vào máy chủ cũng không thành hai khoản (TASK-226 §6 luật 6).
  final _keys = <(int, ExpenseCategory, DateTime, String), String>{};
  final _amount = TextEditingController();
  final _description = TextEditingController();
  late ExpenseCategory? _category = widget.category;
  late final DateTime _initialDate = widget.date ?? widget.days!.initial;
  late DateTime _date = _initialDate;

  bool _showErrors = false;
  bool _saving = false;
  Map<String, String> _fieldErrors = const {};
  Failure? _failure;

  /// Câu của trường không có ô trên màn (cụ thể hơn câu ngoài); `null` thì banner dùng câu của [_failure].
  String? _bannerText;

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  bool get _dirty =>
      _amount.text.isNotEmpty ||
      _description.text.trim().isNotEmpty ||
      _category != widget.category ||
      _date != _initialDate;

  List<String> get _missing => [
        if (parseMoney(_amount.text) == null) L10n.expenseMissingAmount,
        if (_category == null) L10n.expenseMissingCategory,
      ];

  Future<void> _submit() async {
    if (_saving) return;
    final amount = parseMoney(_amount.text);
    final category = _category;
    if (amount == null || category == null) {
      setState(() => _showErrors = true);
      return;
    }
    final text = _description.text.trim();
    final content = (amount, category, _date, text);
    setState(() {
      _saving = true;
      _failure = null;
      _bannerText = null;
      _fieldErrors = const {};
    });
    final result = await widget.onSubmit(
      ExpenseDraft(
        amountVnd: amount,
        category: category,
        date: _date,
        description: text.isEmpty ? null : text,
        activityId: widget.activity?.id,
      ),
      _keys[content] ??= generateUuidV7(),
    );
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        Navigator.of(context).pop(value);
      case Err(:final failure):
        if (failure is ApiFailure && failure.code == 'COMMON_IDEMPOTENCY_KEY_MISMATCH') _keys.remove(content);
        setState(() => _showFailure(failure));
    }
  }

  /// Lỗi theo trường hiện dưới ô của trường đó; trường không có ô thì lên banner.
  void _showFailure(Failure failure) {
    _saving = false;
    final fieldErrors = failure is ApiFailure ? failure.fieldErrors : const <FieldError>[];
    final rest = [for (final e in fieldErrors) if (!_fields.contains(e.field)) e];
    _fieldErrors = {
      for (final e in fieldErrors)
        if (_fields.contains(e.field)) e.field: e.messageVi.trim().isEmpty ? _failureText(failure) : e.messageVi,
    };
    if (fieldErrors.isEmpty || rest.isNotEmpty) {
      _failure = failure;
      final text = rest.isEmpty ? '' : rest.first.messageVi.trim();
      _bannerText = text.isEmpty ? null : text;
    }
  }

  String _failureText(Failure failure) => switch (failure) {
        OfflineFailure() => context.l10n.stateOfflineMessage,
        ApiFailure() => failure.displayMessage ?? context.l10n.stateErrorMessage,
        _ => context.l10n.stateErrorMessage,
      };

  Future<void> _close() async {
    if (!_dirty) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await showAppDialog(
      context: context,
      title: L10n.expenseDiscardTitle,
      cancel: L10n.expenseStay,
      confirm: L10n.expenseDiscard,
      destructive: true,
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  Future<void> _pickDate(ExpenseDays days) async {
    FocusScope.of(context).unfocus();
    final picked = await showAppSheet<DateTime>(context: context, child: _DateSheet(days: days, selected: _date));
    if (picked != null && mounted) setState(() => _date = picked);
  }

  /// Trường của `POST expenses` (`expense-api.md` §2.3) có chỗ hiện lỗi trên màn này.
  static const _fields = {'amountVnd', 'description', 'category', 'date'};

  /// Gửi lại cũng không được: hoạt động đã bị xoá, chuyến không còn, hoặc chỉ được xem.
  static const _closeOnly = {'EXPENSE_ACTIVITY_INVALID', 'TRIP_NOT_FOUND', 'TRIP_NOT_EDITOR'};

  Widget? _banner() {
    final failure = _failure;
    if (failure == null) return null;
    final closeOnly = failure is ApiFailure && _closeOnly.contains(failure.code);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppBanner(
        text: _bannerText ?? _failureText(failure),
        tone: AppBannerTone.error,
        action: TextButton(
          onPressed: closeOnly ? () => Navigator.of(context).pop() : _submit,
          style: TextButton.styleFrom(foregroundColor: AppColors.onPrimary),
          child: Text(closeOnly ? L10n.close : L10n.retry),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final missing = _missing;
    final days = widget.days;
    final activity = widget.activity;
    final amountError = _fieldErrors['amountVnd'] ??
        (_showErrors && parseMoney(_amount.text) == null ? L10n.expenseAmountRequired : null);
    final categoryError =
        _fieldErrors['category'] ?? (_showErrors && _category == null ? L10n.expenseCategoryRequired : null);
    final dateError = _fieldErrors['date'];
    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        // Đang gửi thì chưa cho đóng: khoản có thể đã vào máy chủ mà nơi mở không biết.
        if (!didPop && !_saving) _close();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            tooltip: L10n.close,
            icon: const Icon(Icons.close),
            onPressed: _saving ? null : _close,
          ),
          title: Text(L10n.expenseAdd),
        ),
        body: AbsorbPointer(
          absorbing: _saving,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              ?_banner(),
              AppField(
                label: L10n.expenseAmount,
                error: amountError,
                child: TextField(
                  key: const Key('expense-amount-field'),
                  controller: _amount,
                  readOnly: _saving,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [ThousandsFormatter(maxValue: expenseAmountMax)],
                  onChanged: (_) => setState(() {}),
                  style: AppTypography.titleLg,
                  decoration: InputDecoration(border: InputBorder.none, suffixText: moneySuffix),
                ),
              ),
              const SizedBox(height: 20),
              Text(L10n.expenseCategory, style: AppTypography.label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in ExpenseCategory.values)
                    AppChip(
                      label: c.label,
                      icon: expenseCategoryIcon(c),
                      selected: _category == c,
                      onPressed: () => setState(() => _category = c),
                    ),
                ],
              ),
              if (categoryError != null) _FieldErrorText(categoryError),
              const SizedBox(height: 20),
              AppField(
                label: L10n.expenseDescription,
                error: _fieldErrors['description'],
                child: TextField(
                  key: const Key('expense-description-field'),
                  controller: _description,
                  readOnly: _saving,
                  maxLength: 100,
                  maxLengthEnforcement: MaxLengthEnforcement.enforced,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: L10n.expenseDescriptionHint,
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (days != null)
                InkWell(
                  key: const Key('expense-date-row'),
                  onTap: () => _pickDate(days),
                  child: Semantics(
                    button: true,
                    child: _InfoRow(
                      icon: Icons.calendar_today_outlined,
                      label: L10n.expenseDate,
                      value: _date.isBefore(days.first)
                          ? context.l10n.expenseBeforeTrip
                          : expenseDayLabel(context.l10n, _date, days.today),
                      trailing: Icon(AppIcons.caretRight, size: 20, color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                _InfoRow(icon: Icons.calendar_today_outlined, label: L10n.expenseDate, value: dayMonth(_date)),
              if (dateError != null) _FieldErrorText(dateError),
              if (activity != null)
                _InfoRow(icon: Icons.place_outlined, label: L10n.expenseWhere, value: activity.placeName),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (missing.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      L10n.expenseMissing(missing),
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                // Thiếu ô thì nút mờ nhưng vẫn bấm được để hiện lỗi dưới ô (MASTER §5).
                Opacity(
                  opacity: missing.isEmpty ? 1 : 0.5,
                  child: AppButton(label: L10n.expenseAdd, block: true, busy: _saving, onPressed: _submit),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tấm "Ngày chi": trước chuyến đi, rồi từng ngày của chuyến.
class _DateSheet extends StatelessWidget {
  const _DateSheet({required this.days, required this.selected});

  final ExpenseDays days;
  final DateTime selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget option(String label, DateTime value, {required bool isSelected, String? hint}) => ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.s4 + AppSpace.s1),
          title: Text(label, style: AppTypography.body),
          subtitle: hint == null
              ? null
              : Text(hint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          selected: isSelected,
          trailing: isSelected ? Icon(Icons.check, color: AppColors.primary) : null,
          onTap: () => Navigator.of(context).pop(value),
        );
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4 + AppSpace.s1, 0, AppSpace.s4, AppSpace.s2),
              child: Text(L10n.expenseDate, style: AppTypography.titleMd),
            ),
            option(
              l10n.expenseBeforeTrip,
              days.beforeTrip,
              isSelected: selected.isBefore(days.first),
              hint: l10n.expenseBeforeTripHint,
            ),
            for (final day in days.tripDays)
              option(expenseDayLabel(l10n, day, days.today), day, isSelected: day == selected),
          ],
        ),
      ),
    );
  }
}

/// Lỗi dưới một nhóm không phải ô nhập (nhóm chi phí, ngày chi), cùng kiểu chữ lỗi của `AppField`.
class _FieldErrorText extends StatelessWidget {
  const _FieldErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(text, style: AppTypography.bodySm.copyWith(color: AppColors.error)),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value, this.trailing});

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 4), trailing!],
          ],
        ),
      );
}
