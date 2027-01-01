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
import 'expense_place_sheet.dart';

/// "13 thg 12", hôm nay thì thêm ", hôm nay".
String expenseDayLabel(AppLocalizations l10n, DateTime day, DateTime today) {
  final text = dayMonth(day);
  return DateUtils.isSameDay(day, today) ? l10n.expenseToday(text) : text;
}

/// Việc màn "Sửa chi tiêu" nhờ nơi mở làm qua state.
class ExpenseEditActions {
  const ExpenseEditActions({required this.save, required this.delete, required this.reload});

  final Future<Result<ExpenseAdded>> Function(ExpensePatch patch) save;
  final Future<Result<void>> Function() delete;

  /// Đọc bản mới của khoản đang sửa; `null` là đã bị người khác xoá.
  final Future<Result<TripExpense?>> Function() reload;
}

/// Màn "Thêm chi tiêu" (RD-22f, 22g, 57h) và "Sửa chi tiêu" (TASK-227).
///
/// Thêm: xong thì đóng và trả [ExpenseAdded] để nơi mở báo ngưỡng ngân sách. Sửa: đóng và trả câu cần báo.
class ExpenseFormScreen extends StatefulWidget {
  /// Mở từ tab Chi tiêu, menu nút giữa, nút cộng của lịch: chọn được ngày trong [days] và nơi trong [places]. Có [date]
  /// thì chọn sẵn ngày đó.
  const ExpenseFormScreen({
    super.key,
    required ExpenseDays this.days,
    this.date,
    this.places = const [],
    required Future<Result<ExpenseAdded>> Function(ExpenseDraft draft, String idempotencyKey) this.onSubmit,
  }) : activity = null,
       category = null,
       expense = null,
       actions = null;

  /// Mở từ một hoạt động (RD-57h): ngày và nơi theo hoạt động, chọn sẵn [category].
  const ExpenseFormScreen.forActivity({
    super.key,
    required ({String id, String placeName}) this.activity,
    required DateTime this.date,
    required this.category,
    required Future<Result<ExpenseAdded>> Function(ExpenseDraft draft, String idempotencyKey) this.onSubmit,
  }) : days = null,
       places = const [],
       expense = null,
       actions = null;

  /// Sửa hoặc xoá [expense].
  const ExpenseFormScreen.edit({
    super.key,
    required TripExpense this.expense,
    required ExpenseDays this.days,
    this.places = const [],
    required ExpenseEditActions this.actions,
  }) : activity = null,
       category = null,
       date = null,
       onSubmit = null;

  final ExpenseDays? days;
  final List<ExpensePlace> places;
  final ({String id, String placeName})? activity;
  final DateTime? date;
  final ExpenseCategory? category;
  final TripExpense? expense;
  final ExpenseEditActions? actions;
  final Future<Result<ExpenseAdded>> Function(ExpenseDraft draft, String idempotencyKey)? onSubmit;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

/// Nút trên dải lỗi.
enum _BannerAction { retrySave, retryDelete, reload, close }

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  /// Khoá của từng nội dung đã gửi trong lúc màn còn mở: gửi lại đúng nội dung nào thì dùng lại khoá đó, để lần gửi
  /// trước lỡ đã vào máy chủ cũng không thành hai khoản (TASK-226 §6 luật 6).
  final _keys = <(int, ExpenseCategory, DateTime, String, String?), String>{};

  /// Bản máy chủ đang sửa; `null` khi thêm mới. "Tải lại" thay bằng bản mới hơn.
  late TripExpense? _base = widget.expense;
  late final _amount = TextEditingController(text: _amountOf(_base));
  late final _description = TextEditingController(text: _descriptionOf(_base));
  late ExpenseCategory? _category = _base?.category ?? widget.category;
  late final DateTime _initialDate = _base?.date ?? widget.date ?? widget.days!.initial;
  late DateTime _date = _initialDate;
  late String? _placeId = _base?.activityId ?? widget.activity?.id;

  /// Phần đã gửi ở lần sửa gần nhất, để biết lần đó có vào máy chủ không sau khi "Tải lại".
  ExpensePatch? _sent;

  bool _showErrors = false;

  /// Đang lưu hoặc đang xoá: khoá cả màn.
  bool _saving = false;
  bool _reloading = false;
  Map<String, String> _fieldErrors = const {};
  ({String text, _BannerAction action})? _alert;

  static String _amountOf(TripExpense? e) => e == null ? '' : money(e.amountVnd).split(' ').first;

  /// Mô tả máy chủ tự điền thì để trống, để đổi nhóm không giữ tên nhóm cũ (TASK-227 §6 luật 3).
  static String _descriptionOf(TripExpense? e) => e == null || e.hasDefaultDescription ? '' : e.description;

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  bool get _busy => _saving || _reloading;

  ExpenseDays? get _days => switch (_base) {
        final base? => widget.days?.withOriginal(base.date),
        null => widget.days,
      };

  /// Phần khác với [base] (TASK-227 §6 luật 2).
  ExpensePatch _patchOf(TripExpense base) {
    final amount = parseMoney(_amount.text);
    final text = _description.text.trim();
    return ExpensePatch(
      version: base.version,
      amountVnd: amount == base.amountVnd ? null : amount,
      category: _category == base.category ? null : _category,
      description: text == _descriptionOf(base) ? null : (value: text.isEmpty ? null : text),
      date: DateUtils.isSameDay(_date, base.date) ? null : _date,
      activityId: _placeId == base.activityId ? null : (value: _placeId),
    );
  }

  bool get _dirty => switch (_base) {
        final base? => _amount.text != _amountOf(base) || !_patchOf(base).isEmpty,
        null => _amount.text.isNotEmpty ||
            _description.text.trim().isNotEmpty ||
            _category != widget.category ||
            _date != _initialDate ||
            _placeId != widget.activity?.id,
      };

  List<String> get _missing => [
        if (parseMoney(_amount.text) == null) L10n.expenseMissingAmount,
        if (_category == null) L10n.expenseMissingCategory,
      ];

  Future<void> _submit() async {
    if (_busy) return;
    final amount = parseMoney(_amount.text);
    final category = _category;
    if (amount == null || category == null) {
      setState(() => _showErrors = true);
      return;
    }
    final base = _base;
    final patch = base == null ? null : _patchOf(base);
    if (patch != null && patch.isEmpty) return;
    setState(() {
      _saving = true;
      _alert = null;
      _fieldErrors = const {};
    });
    if (patch != null) {
      _sent = patch;
      final result = await widget.actions!.save(patch);
      if (mounted) _saved(result);
      return;
    }
    final text = _description.text.trim();
    final content = (amount, category, _date, text, _placeId);
    final result = await widget.onSubmit!(
      ExpenseDraft(
        amountVnd: amount,
        category: category,
        date: _date,
        description: text.isEmpty ? null : text,
        activityId: _placeId,
      ),
      _keys[content] ??= generateUuidV7(),
    );
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        Navigator.of(context).pop(value);
      case Err(:final failure):
        if (failure case ApiFailure(code: 'COMMON_IDEMPOTENCY_KEY_MISMATCH')) _keys.remove(content);
        setState(() => _showFailure(failure, retry: _BannerAction.retrySave));
    }
  }

  void _saved(Result<ExpenseAdded> result) {
    switch (result) {
      case Ok(:final value):
        Navigator.of(context).pop(expenseSavedText(value));
      case Err(failure: ApiFailure(code: 'EXPENSE_NOT_FOUND')):
        Navigator.of(context).pop(context.l10n.expenseGone);
      case Err(:final failure):
        final conflict = failure is ApiFailure && failure.code == 'EXPENSE_VERSION_CONFLICT';
        setState(() => _showFailure(failure, retry: conflict ? _BannerAction.reload : _BannerAction.retrySave));
    }
  }

  Future<void> _confirmDelete() async {
    final base = _base;
    if (_busy || base == null) return;
    final l10n = context.l10n;
    final confirmed = await showAppDialog(
      context: context,
      title: l10n.expenseDeleteTitle,
      message: l10n.expenseDeleteMessage(base.title, money(base.amountVnd)),
      confirm: L10n.delete,
      destructive: true,
    );
    if (confirmed == true && mounted) await _delete();
  }

  Future<void> _delete() async {
    if (_busy) return;
    setState(() {
      _saving = true;
      _alert = null;
      _fieldErrors = const {};
    });
    final result = await widget.actions!.delete();
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop(context.l10n.expenseDeleted);
      case Err(:final failure):
        setState(() => _showFailure(failure, retry: _BannerAction.retryDelete));
    }
  }

  /// Lấy bản mới sau khi người khác vừa sửa. Ô người dùng đã đổi thì giữ, ô chưa đụng theo bản mới; không tự gửi lại
  /// (TASK-227 §6 luật 4).
  Future<void> _reload() async {
    final old = _base;
    if (_busy || old == null) return;
    setState(() => _reloading = true);
    final result = await widget.actions!.reload();
    if (!mounted) return;
    switch (result) {
      case Err(:final failure):
        setState(() {
          _reloading = false;
          final gone = failure is ApiFailure && _closeOnly.contains(failure.code);
          _alert = (text: _failureText(failure), action: gone ? _BannerAction.close : _BannerAction.reload);
        });
      case Ok(value: null):
        Navigator.of(context).pop(context.l10n.expenseGone);
      case Ok(value: final fresh?):
        final mine = _patchOf(old);
        setState(() {
          _reloading = false;
          _alert = null;
          _base = fresh;
          // Ô tiền đang để trống là người dùng đang sửa dở, không phải chưa đụng.
          if (mine.amountVnd == null && _amount.text.isNotEmpty) _amount.text = _amountOf(fresh);
          if (mine.category == null) _category = fresh.category;
          if (mine.description == null) _description.text = _descriptionOf(fresh);
          if (mine.date == null) _date = fresh.date;
          if (mine.activityId == null) _placeId = fresh.activityId;
        });
        // Bản mới đã đúng như phần vừa gửi và không còn gì khác để lưu: lần gửi trước đã vào máy chủ.
        final sent = _sent;
        if (sent != null && _isIn(fresh, sent) && _missing.isEmpty && _patchOf(fresh).isEmpty) {
          Navigator.of(context).pop(L10n.expenseSaved);
        }
    }
  }

  /// [expense] đã có đủ các giá trị của [patch].
  static bool _isIn(TripExpense expense, ExpensePatch patch) =>
      (patch.amountVnd == null || patch.amountVnd == expense.amountVnd) &&
      (patch.category == null || patch.category == expense.category) &&
      (patch.date == null || DateUtils.isSameDay(patch.date, expense.date)) &&
      (patch.activityId == null || patch.activityId!.value == expense.activityId) &&
      switch (patch.description) {
        null => true,
        (value: null) => expense.hasDefaultDescription,
        (value: final text) => text == expense.description,
      };

  /// Lỗi theo trường hiện dưới ô của trường đó; trường không có ô thì lên dải lỗi.
  void _showFailure(Failure failure, {required _BannerAction retry}) {
    _saving = false;
    final code = failure is ApiFailure ? failure.code : null;
    // Nơi vừa bị xoá khỏi lịch: bỏ gắn, giữ các ô khác để lưu lại. Mở từ chính hoạt động đó thì không gửi lại được.
    if (code == 'EXPENSE_ACTIVITY_INVALID' && widget.activity == null) {
      _placeId = null;
      _fieldErrors = {'activityId': _failureText(failure)};
      return;
    }
    final fieldErrors = failure is ApiFailure ? failure.fieldErrors : const <FieldError>[];
    final rest = [for (final e in fieldErrors) if (!_fields.contains(e.field)) e];
    _fieldErrors = {
      for (final e in fieldErrors)
        if (_fields.contains(e.field)) e.field: e.messageVi.trim().isEmpty ? _failureText(failure) : e.messageVi,
    };
    if (fieldErrors.isNotEmpty && rest.isEmpty) return;
    final text = rest.isEmpty ? '' : rest.first.messageVi.trim();
    _alert = (
      text: text.isEmpty ? _failureText(failure) : text,
      action: _closeOnly.contains(code) ? _BannerAction.close : retry,
    );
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

  Future<void> _pickPlace() async {
    FocusScope.of(context).unfocus();
    final picked = await showExpensePlaceSheet(context, places: widget.places, selected: _placeId, day: _date);
    if (picked == null || !mounted) return;
    setState(() {
      _placeId = picked.activityId;
      _fieldErrors = {..._fieldErrors}..remove('activityId');
    });
  }

  /// Trường của `POST`, `PATCH expenses` (`expense-api.md` §2.3) có chỗ hiện lỗi trên màn này.
  static const _fields = {'amountVnd', 'description', 'category', 'date', 'activityId'};

  /// Gửi lại cũng không được: hoạt động đã bị xoá, chuyến không còn, hoặc chỉ được xem.
  static const _closeOnly = {'EXPENSE_ACTIVITY_INVALID', 'TRIP_NOT_FOUND', 'TRIP_NOT_EDITOR'};

  Widget? _banner() {
    final alert = _alert;
    if (alert == null) return null;
    final (label, onPressed) = switch (alert.action) {
      _BannerAction.retrySave => (L10n.retry, _submit),
      _BannerAction.retryDelete => (L10n.retry, _delete),
      _BannerAction.reload => (L10n.reload, _reload),
      _BannerAction.close => (L10n.close, () => Navigator.of(context).pop()),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppBanner(
        text: alert.text,
        tone: AppBannerTone.error,
        action: _reloading
            ? Padding(
                padding: const EdgeInsets.all(AppSpace.s3),
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.onPrimary),
                ),
              )
            : TextButton(
                onPressed: onPressed,
                style: TextButton.styleFrom(foregroundColor: AppColors.onPrimary),
                child: Text(label),
              ),
      ),
    );
  }

  /// Tên nơi đang gắn. Lịch đang mở không có mã này (vừa bị đổi ở nơi khác) thì ghi "chưa xác định", không coi là chưa
  /// gắn.
  String _placeName(AppLocalizations l10n) => switch (_placeId) {
        null => l10n.expensePickPlace,
        final id => widget.places.where((p) => p.activityId == id).firstOrNull?.name ?? l10n.notDetermined,
      };

  @override
  Widget build(BuildContext context) {
    final missing = _missing;
    final days = _days;
    final activity = widget.activity;
    final editing = _base != null;
    // Sửa mà chưa đổi gì thì chưa có gì để lưu.
    final unchanged = editing && missing.isEmpty && !_dirty;
    final amountError = _fieldErrors['amountVnd'] ??
        (_showErrors && parseMoney(_amount.text) == null ? L10n.expenseAmountRequired : null);
    final categoryError =
        _fieldErrors['category'] ?? (_showErrors && _category == null ? L10n.expenseCategoryRequired : null);
    final dateError = _fieldErrors['date'];
    final placeError = _fieldErrors['activityId'];
    return PopScope(
      canPop: !_dirty && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        // Đang gửi thì chưa cho đóng: khoản có thể đã vào máy chủ mà nơi mở không biết.
        if (!didPop && !_busy) _close();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            tooltip: L10n.close,
            icon: const Icon(Icons.close),
            onPressed: _busy ? null : _close,
          ),
          title: Text(editing ? context.l10n.expenseEditTitle : L10n.expenseAdd),
          actions: [
            if (editing)
              IconButton(
                tooltip: context.l10n.expenseDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: _busy ? null : _confirmDelete,
              ),
          ],
        ),
        body: AbsorbPointer(
          absorbing: _busy,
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
                  readOnly: _busy,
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
                  readOnly: _busy,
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
                _InfoRow(icon: Icons.place_outlined, label: L10n.expenseWhere, value: activity.placeName)
              else if (widget.places.isNotEmpty || _placeId != null)
                InkWell(
                  key: const Key('expense-place-row'),
                  onTap: _pickPlace,
                  child: Semantics(
                    button: true,
                    child: _InfoRow(
                      icon: Icons.place_outlined,
                      label: L10n.expenseWhere,
                      value: _placeName(context.l10n),
                      trailing: Icon(AppIcons.caretRight, size: 20, color: AppColors.textSecondary),
                    ),
                  ),
                ),
              if (placeError != null) _FieldErrorText(placeError),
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
                  child: AppButton(
                    label: editing ? L10n.save : L10n.expenseAdd,
                    block: true,
                    busy: _saving,
                    onPressed: unchanged || _reloading ? null : _submit,
                  ),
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
