import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/trip_expense/domain/trip_expense.dart';
import '../../../core/shared/trip_expense/presentation/expense_inputs.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';

/// Tấm "Ngân sách cả chuyến" (RD-22, TASK-228). Trả câu cần báo, `null` khi chỉ đóng.
///
/// [current] là ngân sách đang hiện trên khối tổng; tấm đọc lại chuyến bằng [load] để lấy số và `version` mới nhất.
/// [onDenied] gọi khi máy chủ báo người này không phải Trưởng nhóm nữa.
Future<String?> showTripBudgetSheet(
  BuildContext context, {
  required int? current,
  required Future<Result<SpendingBudget>> Function() load,
  required Future<Result<void>> Function(int version, int budgetVnd) save,
  required VoidCallback onDenied,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  // Kéo tấm xuống gọi thẳng pop, `PopScope` không chặn được: đang lưu mà kéo thì mất câu báo (BUG-065).
  enableDrag: false,
  // Đệm theo bàn phím bằng context của tấm, để tấm được dựng lại khi bàn phím mở.
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: _BudgetSheet(current: current, load: load, save: save, onDenied: onDenied),
  ),
);

class _BudgetSheet extends StatefulWidget {
  const _BudgetSheet({required this.current, required this.load, required this.save, required this.onDenied});

  final int? current;
  final Future<Result<SpendingBudget>> Function() load;
  final Future<Result<void>> Function(int version, int budgetVnd) save;
  final VoidCallback onDenied;

  @override
  State<_BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<_BudgetSheet> {
  late final _amount = TextEditingController(text: _text(widget.current));

  /// Bản đọc gần nhất của chuyến; `null` khi chưa đọc được, lúc đó chưa lưu được.
  SpendingBudget? _trip;
  bool _touched = false;
  bool _loading = true;
  bool _saving = false;

  /// Chuyến vừa bị sửa ở nơi khác, đang chờ "Tải lại".
  bool _conflict = false;
  String? _error;

  /// Đóng tấm. Tấm đã bị đóng từ trước thì thôi, kẻo đóng luôn màn bên dưới.
  void _close([String? message]) {
    if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.of(context).pop(message);
  }

  static String _text(int? vnd) => vnd == null ? '' : money(vnd).split(' ').first;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!_loading) setState(() => _loading = true);
    final result = await widget.load();
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        final wasConflict = _conflict;
        setState(() {
          _loading = false;
          _trip = value;
          _error = null;
          _conflict = false;
          if (!_touched) _amount.text = _text(value.budgetVnd);
        });
        // Lần lưu trước đã vào máy chủ, hoặc người khác đặt đúng số này.
        if (wasConflict && parseMoney(_amount.text) == value.budgetVnd) {
          _close(context.l10n.expenseBudgetSaved);
        }
      case Err(failure: ApiFailure(code: 'TRIP_NOT_FOUND')):
        _close();
      case Err(:final failure):
        setState(() {
          _loading = false;
          _error = _failureText(failure);
        });
    }
  }

  Future<void> _save() async {
    final trip = _trip;
    final amount = parseMoney(_amount.text);
    if (trip == null || amount == null || _saving || _loading) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final result = await widget.save(trip.version, amount);
    if (!mounted) return;
    switch (result) {
      case Ok():
        _close(context.l10n.expenseBudgetSaved);
      case Err(failure: ApiFailure(code: 'TRIP_NOT_FOUND')):
        _close();
      case Err(failure: ApiFailure(code: 'TRIP_NOT_OWNER') && final failure):
        widget.onDenied();
        _close(_failureText(failure));
      case Err(:final failure):
        setState(() {
          _saving = false;
          _conflict = failure is ApiFailure && failure.code == 'TRIP_VERSION_CONFLICT';
          // Phải đọc lại mới có `version` dùng được.
          if (_conflict) _trip = null;
          _error = _failureText(failure);
        });
    }
  }

  String _failureText(Failure failure) => switch (failure) {
    OfflineFailure() => context.l10n.stateOfflineMessage,
    // Máy chủ kiểm lại cả chuyến khi sửa, nên lỗi có thể ở phần khác của chuyến: vẫn hiện câu của lỗi đó.
    ApiFailure(fieldErrors: [final first, ...]) when first.messageVi.trim().isNotEmpty => first.messageVi,
    ApiFailure() => failure.displayMessage ?? context.l10n.stateErrorMessage,
    _ => context.l10n.stateErrorMessage,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trip = _trip;
    final amount = parseMoney(_amount.text);
    final ready = trip != null && !_loading && amount != null && amount > 0 && amount != trip.budgetVnd;
    return PopScope(
      canPop: !_saving,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, AppSpace.s4, 20, AppSpace.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.expenseBudgetTitle, style: AppTypography.titleMd),
              const SizedBox(height: AppSpace.s4),
              AppField(
                label: L10n.expenseAmount,
                error: _error,
                child: TextField(
                  key: const Key('expense-budget-field'),
                  controller: _amount,
                  autofocus: true,
                  readOnly: _saving,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [ThousandsFormatter(maxValue: expenseAmountMax)],
                  onChanged: (_) => setState(() => _touched = true),
                  style: AppTypography.titleLg,
                  decoration: InputDecoration(border: InputBorder.none, suffixText: moneySuffix),
                ),
              ),
              if (_error != null && trip == null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _loading ? null : _load,
                    child: Text(_conflict ? L10n.reload : L10n.retry),
                  ),
                ),
              const SizedBox(height: AppSpace.s4),
              AppButton(
                label: l10n.expenseBudgetSave,
                block: true,
                busy: _saving,
                onPressed: ready || _saving ? _save : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
