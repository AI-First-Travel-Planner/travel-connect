import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/network/uuid_v7.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/trip_expense/domain/trip_expense.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/code_point_limit.dart';
import '../domain/itinerary.dart';

/// Hậu tố tiền lấy từ [money] (MASTER §8) để ô nhập và chữ hiển thị không lệch nhau.
final String moneySuffix = money(0).split(' ').last;

/// Chấm nghìn khi gõ (AC-LT-28.2): chỉ giữ chữ số; gõ quá [maxValue] thì giữ số cũ.
class ThousandsFormatter extends TextInputFormatter {
  const ThousandsFormatter({required this.maxValue});

  final int maxValue;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '').replaceFirst(RegExp(r'^0+'), '');
    if (digits.length > maxValue.toString().length || (digits.isNotEmpty && int.parse(digits) > maxValue)) {
      return oldValue;
    }
    final text = digits.isEmpty ? '' : money(int.parse(digits)).split(' ').first;
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

/// Số tiền tối đa của một khoản chi (`expense.md` §2.3).
const expenseAmountMax = 10000000000;

/// Ngân sách tối đa của một hoạt động (`itinerary-api.md` v0.21 §2.9).
const activityBudgetMax = 10000000000;

/// Số trong ô tiền; trống là `null`.
int? parseMoney(String text) {
  final digits = text.replaceAll('.', '');
  return digits.isEmpty ? null : int.tryParse(digits);
}

IconData expenseCategoryIcon(ExpenseCategory category) => switch (category) {
      ExpenseCategory.food => Icons.restaurant,
      ExpenseCategory.transport => Icons.directions_bus,
      ExpenseCategory.lodging => Icons.bed_outlined,
      ExpenseCategory.tickets => Icons.confirmation_number_outlined,
      ExpenseCategory.shopping => Icons.shopping_bag_outlined,
      ExpenseCategory.other => Icons.more_horiz,
    };

/// Nhóm chọn sẵn theo loại nơi, như quy tắc check-in (`checkin.md` §2, TASK-029 §11 A3).
ExpenseCategory? expenseCategoryFor(ActivityKind kind) => switch (kind) {
      ActivityKind.dining => ExpenseCategory.food,
      ActivityKind.lodging => ExpenseCategory.lodging,
      ActivityKind.attraction || ActivityKind.tour => ExpenseCategory.tickets,
      ActivityKind.unknown => null,
    };

String _failureText(BuildContext context, Failure failure) => switch (failure) {
      OfflineFailure() => context.l10n.stateOfflineMessage,
      ApiFailure() => failure.displayMessage ?? context.l10n.stateErrorMessage,
      _ => context.l10n.stateErrorMessage,
    };

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, this.sub, required this.children});

  final String title;
  final String? sub;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: AppTypography.titleMd),
          if (sub != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(sub!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
            ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

/// Tấm "Thêm dự phòng" (RD-57f). [load] trả tối đa bốn nơi; `null` khi hoạt động không còn.
Future<ActivityPlace?> showBackupSheet(
  BuildContext context, {
  required Future<Result<List<ActivityPlace>>?> Function() load,
}) =>
    showAppSheet<ActivityPlace>(context: context, child: _BackupSheet(load: load));

class _BackupSheet extends StatefulWidget {
  const _BackupSheet({required this.load});

  final Future<Result<List<ActivityPlace>>?> Function() load;

  @override
  State<_BackupSheet> createState() => _BackupSheetState();
}

class _BackupSheetState extends State<_BackupSheet> {
  late Future<Result<List<ActivityPlace>>?> _future = widget.load();

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: L10n.activityBackupAdd,
      sub: L10n.activityBackupHint,
      children: [
        FutureBuilder<Result<List<ActivityPlace>>?>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return switch (snap.data) {
              null || Ok(value: []) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(L10n.activityBackupNone, style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                ),
              Ok(:final value) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final place in value)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        minTileHeight: 56,
                        title: Text(place.name, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
                        subtitle: place.rating == null
                            ? null
                            : Text(
                                L10n.activityRatingPoints(place.rating!.toStringAsFixed(1)),
                                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                              ),
                        trailing: Icon(Icons.add_circle_outline, color: AppColors.primary),
                        onTap: () => Navigator.of(context).pop(place),
                      ),
                  ],
                ),
              Err(:final failure) => AppBanner(
                  text: _failureText(context, failure),
                  tone: AppBannerTone.error,
                  action: TextButton(
                    // Khối lệnh, không dùng `=>`: setState không được nhận closure trả Future.
                    onPressed: () => setState(() {
                      _future = widget.load();
                    }),
                    style: TextButton.styleFrom(foregroundColor: AppColors.onPrimary),
                    child: Text(L10n.retry),
                  ),
                ),
            };
          },
        ),
      ],
    );
  }
}

/// Tấm "Thêm ghi chú": trả nội dung đã cắt khoảng trắng; huỷ là `null`. Ghi chú là PII, không log.
Future<String?> showNoteSheet(BuildContext context, {String? initial}) =>
    showAppSheet<String>(context: context, child: _NoteSheet(initial: initial));

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({this.initial});

  final String? initial;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _controller = TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text.trim();
    return _SheetFrame(
      title: L10n.activityNoteAdd,
      children: [
        AppField(
          label: L10n.activityNote,
          child: TextField(
            key: const Key('activity-note-field'),
            controller: _controller,
            autofocus: true,
            minLines: 2,
            maxLines: 5,
            // Máy chủ đếm 500 theo mã ký tự, không theo ký tự hiển thị (itinerary-api §2.9).
            inputFormatters: const [CodePointLimit(500)],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: L10n.activityNoteHint,
            ),
          ),
        ),
        const SizedBox(height: 16),
        AppButton(
          label: L10n.activityNoteSave,
          block: true,
          onPressed: text.isEmpty ? null : () => Navigator.of(context).pop(text),
        ),
      ],
    );
  }
}

/// Tấm "Ngân sách cho nơi này": trả số > 0; huỷ là `null`.
Future<int?> showBudgetSheet(BuildContext context, {int? initial}) =>
    showAppSheet<int>(context: context, child: _BudgetSheet(initial: initial));

class _BudgetSheet extends StatefulWidget {
  const _BudgetSheet({this.initial});

  final int? initial;

  @override
  State<_BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<_BudgetSheet> {
  late final _controller = TextEditingController(
    text: widget.initial == null ? '' : money(widget.initial!).split(' ').first,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = parseMoney(_controller.text);
    return _SheetFrame(
      title: L10n.activityBudgetTitle,
      children: [
        AppField(
          label: L10n.expenseAmount,
          child: TextField(
            key: const Key('activity-budget-field'),
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: const [ThousandsFormatter(maxValue: activityBudgetMax)],
            onChanged: (_) => setState(() {}),
            style: AppTypography.titleMd,
            decoration: InputDecoration(border: InputBorder.none, suffixText: moneySuffix),
          ),
        ),
        const SizedBox(height: 16),
        AppButton(
          label: L10n.activityBudgetSave,
          block: true,
          onPressed: value == null || value <= 0 ? null : () => Navigator.of(context).pop(value),
        ),
      ],
    );
  }
}

/// Màn "Thêm chi tiêu" mở từ một hoạt động (RD-57h, rút gọn theo TASK-029 §11 A3).
/// [onSubmit] ghi khoản chi qua state; xong thì đóng và trả [ExpenseAdded] để RD-57 báo ngưỡng ngân sách.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({
    super.key,
    required this.placeName,
    required this.kind,
    required this.date,
    required this.activityId,
    required this.onSubmit,
  });

  final String placeName;
  final ActivityKind kind;
  final DateTime date;
  final String activityId;
  final Future<Result<ExpenseAdded>> Function(ExpenseDraft draft, String idempotencyKey) onSubmit;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  /// Một key cho mỗi lần mở màn; "Thử lại" dùng lại (rule 04, `expense.md` §2.3).
  final String _idempotencyKey = generateUuidV7();
  final _amount = TextEditingController();
  final _description = TextEditingController();
  late final ExpenseCategory? _initialCategory = expenseCategoryFor(widget.kind);
  late ExpenseCategory? _category = _initialCategory;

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
      _amount.text.isNotEmpty || _description.text.trim().isNotEmpty || _category != _initialCategory;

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
        date: widget.date,
        description: text.isEmpty ? null : text,
        activityId: widget.activityId,
      ),
      _idempotencyKey,
    );
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        Navigator.of(context).pop(value);
      case Err(:final failure):
        setState(() {
          _saving = false;
          // Lỗi theo trường hiện dưới ô của trường đó (TASK-029 §7); trường không có ô thì lên banner.
          final fieldErrors = failure is ApiFailure ? failure.fieldErrors : const <FieldError>[];
          final rest = [for (final e in fieldErrors) if (!_expenseFields.contains(e.field)) e];
          _fieldErrors = {
            for (final e in fieldErrors)
              if (_expenseFields.contains(e.field))
                e.field: e.messageVi.trim().isEmpty ? _failureText(context, failure) : e.messageVi,
          };
          if (fieldErrors.isEmpty || rest.isNotEmpty) {
            _failure = failure;
            final text = rest.isEmpty ? '' : rest.first.messageVi.trim();
            _bannerText = text.isEmpty ? null : text;
          }
        });
    }
  }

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

  /// Trường của `POST expenses` (`expense.md` §2.3) có chỗ hiện lỗi trên màn này.
  static const _expenseFields = {'amountVnd', 'description', 'category', 'date'};

  Widget? _banner(BuildContext context) {
    final failure = _failure;
    if (failure == null) return null;
    // Hoạt động đã bị xoá: không tự gửi lại không gắn hoạt động (TASK-029 §11 Q7), chỉ cho đóng.
    final gone = failure is ApiFailure && failure.code == 'EXPENSE_ACTIVITY_INVALID';
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppBanner(
        text: _bannerText ?? _failureText(context, failure),
        tone: AppBannerTone.error,
        action: TextButton(
          onPressed: gone ? () => Navigator.of(context).pop() : _submit,
          style: TextButton.styleFrom(foregroundColor: AppColors.onPrimary),
          child: Text(gone ? L10n.close : L10n.retry),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final missing = _missing;
    final amountError = _fieldErrors['amountVnd'] ??
        (_showErrors && parseMoney(_amount.text) == null ? L10n.expenseAmountRequired : null);
    final categoryError =
        _fieldErrors['category'] ?? (_showErrors && _category == null ? L10n.expenseCategoryRequired : null);
    final dateError = _fieldErrors['date'];
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(tooltip: L10n.close, icon: const Icon(Icons.close), onPressed: _close),
          title: Text(L10n.expenseAdd),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            ?_banner(context),
            AppField(
              label: L10n.expenseAmount,
              error: amountError,
              child: TextField(
                key: const Key('expense-amount-field'),
                controller: _amount,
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
            _ReadOnlyRow(icon: Icons.calendar_today_outlined, label: L10n.expenseDate, value: dayMonth(widget.date)),
            if (dateError != null) _FieldErrorText(dateError),
            _ReadOnlyRow(icon: Icons.place_outlined, label: L10n.expenseWhere, value: widget.placeName),
          ],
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

/// Lỗi dưới một nhóm không phải ô nhập (lưới nhóm chi phí, dòng ngày chi), cùng kiểu chữ lỗi của `AppField`.
class _FieldErrorText extends StatelessWidget {
  const _FieldErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(text, style: AppTypography.bodySm.copyWith(color: AppColors.error)),
    );
  }
}

class _ReadOnlyRow extends StatelessWidget {
  const _ReadOnlyRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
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
        ],
      ),
    );
  }
}
