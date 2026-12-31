import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/trip_expense/domain/trip_expense.dart';
import '../../../core/shared/trip_expense/presentation/expense_inputs.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../state/expense_tab_controller.dart';
import 'budget_sheet.dart';
import 'expense_form_screen.dart';

export '../state/expense_tab_controller.dart' show ExpensePlace;

/// Khoản chi vừa ghi ở chỗ khác (RD-57). Từ tab Chi tiêu vẫn mở được bản đồ rồi RD-57 mà không rời tab, nên tab đang nằm
/// dưới phải đọc lại; tab không mở thì lệnh này không làm gì.
void reloadExpenseTab(WidgetRef ref, String tripId) => ref.invalidate(expenseTabProvider(tripId));

/// Tab Chi tiêu của chuyến trên máy chủ (RD-22). Nằm trong vùng cuộn chung với ảnh bìa của RD-63
/// (`SliverFillRemaining`), nên là cột thường, không tự cuộn.
class ExpenseTab extends ConsumerStatefulWidget {
  const ExpenseTab({
    super.key,
    required this.tripId,
    required this.firstDay,
    required this.lastDay,
    this.places = const [],
    this.canEdit = true,
    this.canSetBudget = false,
    this.onDenied,
  });

  final String tripId;

  /// Trưởng nhóm và Người sửa: ghi, sửa, xoá khoản chi. Người xem thì chỉ xem.
  final bool canEdit;

  /// Chỉ Trưởng nhóm: ngân sách nằm trên chuyến (`collab-api.md` §1.2).
  final bool canSetBudget;

  /// Máy chủ từ chối vì vai trò: nơi mở đọc lại vai trò.
  final VoidCallback? onDenied;

  /// Ngày đầu, ngày cuối của lịch đang mở.
  final DateTime firstDay;
  final DateTime lastDay;

  /// Các hoạt động trong lịch, để gắn khoản chi và hiện tên nơi.
  final List<ExpensePlace> places;

  @override
  ConsumerState<ExpenseTab> createState() => _ExpenseTabState();
}

class _ExpenseTabState extends ConsumerState<ExpenseTab> {
  bool _byCategory = false;

  @override
  Widget build(BuildContext context) {
    final provider = expenseTabProvider(widget.tripId);
    final value = ref.watch(provider);
    if (value case AsyncError(error: ApiFailure(code: 'TRIP_NOT_FOUND'), isLoading: false)) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s5),
          child: Text(context.l10n.tripNotFound, style: AppTypography.body, textAlign: TextAlign.center),
        ),
      );
    }
    return AsyncStateView(
      value: value,
      isEmpty: (_) => false,
      onRetry: () => ref.invalidate(provider),
      data: _content,
    );
  }

  Widget _content(ExpenseBook book) {
    final l10n = context.l10n;
    final days = ExpenseDays(first: widget.firstDay, last: widget.lastDay, today: ref.watch(expenseClockProvider)());
    final placeNames = {for (final p in widget.places) p.activityId: p.name};
    final budget = book.summary.budget?.spendingBudgetVnd;
    final groups = _byCategory ? groupExpensesByCategory(book.items) : groupExpensesByDay(book.items, days.first);
    return Padding(
      // Chừa đáy để nút "+" không che khoản cuối.
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.expenseSpent, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              ),
              if (book.items.isNotEmpty || widget.canSetBudget)
                PopupMenuButton<VoidCallback>(
                  icon: Icon(AppIcons.dotsThree, color: AppColors.textPrimary),
                  tooltip: l10n.expenseMenu,
                  onSelected: (action) => action(),
                  itemBuilder: (_) => [
                    if (book.items.isNotEmpty)
                      PopupMenuItem(
                        value: () => setState(() => _byCategory = !_byCategory),
                        child: Text(_byCategory ? l10n.expenseViewByDay : l10n.expenseViewByCategory),
                      ),
                    if (widget.canSetBudget)
                      PopupMenuItem(
                        value: () => _editBudget(budget),
                        child: Text(budget == null ? l10n.expenseBudgetSet : l10n.expenseBudgetEdit),
                      ),
                  ],
                )
              else
                const SizedBox(height: AppSize.touchMin),
            ],
          ),
          _Total(summary: book.summary, tripEnded: days.ended),
          if (budget == null && widget.canSetBudget)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s3),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppButton(
                  label: l10n.expenseBudgetSet,
                  variant: AppButtonVariant.tonal,
                  onPressed: () => _editBudget(null),
                ),
              ),
            ),
          if (book.items.isEmpty)
            _Empty(canAdd: widget.canEdit)
          else
            for (final group in groups)
              _Group(
                group: group,
                today: days.today,
                placeNames: placeNames,
                onOpen: widget.canEdit ? (e) => _edit(e, days) : null,
              ),
        ],
      ),
    );
  }

  Future<void> _editBudget(int? current) async {
    final messenger = ScaffoldMessenger.of(context);
    final provider = expenseTabProvider(widget.tripId);
    final controller = ref.read(provider.notifier);
    final message = await showTripBudgetSheet(
      context,
      current: current,
      load: controller.fetchBudget,
      save: controller.setBudget,
      onDenied: () => widget.onDenied?.call(),
    );
    if (message == null) return;
    // Khối tổng cần số đã dùng và ngưỡng theo ngân sách mới. Đọc lại lỗi thì tab báo lỗi, ngân sách vẫn đã lưu.
    if (mounted) ref.invalidate(provider);
    if (messenger.mounted) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Vai trò vừa bị đổi ở máy khác: báo nơi mở đọc lại để ẩn nút.
  Result<T> _checkRole<T>(Result<T> result) {
    if (result case Err(failure: ApiFailure(code: 'TRIP_NOT_EDITOR')) when mounted) widget.onDenied?.call();
    return result;
  }

  /// Mở "Sửa chi tiêu"; màn trả về câu cần báo, `null` khi chỉ đóng.
  Future<void> _edit(TripExpense expense, ExpenseDays days) async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(expenseTabProvider(widget.tripId).notifier);
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ExpenseFormScreen.edit(
          expense: expense,
          days: days,
          places: widget.places,
          actions: ExpenseEditActions(
            save: (patch) async => _checkRole(await controller.edit(expense.id, patch)),
            delete: () async => _checkRole(await controller.remove(expense.id)),
            reload: () => controller.reread(expense.id),
          ),
        ),
      ),
    );
    if (message == null || !messenger.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Nút "+" của tab, chồng lên lịch ở chỗ nút cộng của tab Lịch trình. Chỉ hiện khi tab đã đọc xong.
class ExpenseAddButton extends ConsumerWidget {
  const ExpenseAddButton({
    super.key,
    required this.tripId,
    required this.firstDay,
    required this.lastDay,
    this.places = const [],
    this.onDenied,
  });

  final String tripId;
  final DateTime firstDay;
  final DateTime lastDay;
  final List<ExpensePlace> places;

  /// Như [ExpenseTab.onDenied].
  final VoidCallback? onDenied;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(expenseTabProvider(tripId));
    if (!value.hasValue || value.hasError) return const SizedBox.shrink();
    return FloatingActionButton(
      heroTag: null,
      onPressed: () => _add(context, ref),
      tooltip: L10n.expenseAdd,
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.onPrimary,
      shape: const CircleBorder(),
      child: const Icon(AppIcons.plus, size: 28),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final days = ExpenseDays(first: firstDay, last: lastDay, today: ref.read(expenseClockProvider)());
    final controller = ref.read(expenseTabProvider(tripId).notifier);
    final added = await Navigator.of(context).push<ExpenseAdded>(
      MaterialPageRoute(
        builder: (_) => ExpenseFormScreen(
          days: days,
          places: places,
          onSubmit: (draft, idempotencyKey) async {
            final result = await controller.add(draft, idempotencyKey);
            if (result case Err(failure: ApiFailure(code: 'TRIP_NOT_EDITOR'))) onDenied?.call();
            return result;
          },
        ),
      ),
    );
    if (added == null || !messenger.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(expenseSavedText(added))));
  }
}

/// Khối tổng: đã chi, ngân sách, thanh tiến độ, câu báo.
class _Total extends StatelessWidget {
  const _Total({required this.summary, required this.tripEnded});

  final ExpenseSummary summary;
  final bool tripEnded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final budget = summary.budget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: AppSpace.s2,
          children: [
            Text(money(summary.totalSpentVnd), style: AppTypography.titleXl.copyWith(color: AppColors.textPrimary)),
            if (budget != null)
              Text(
                l10n.expenseOfBudget(money(budget.spendingBudgetVnd)),
                style: AppTypography.body.copyWith(color: AppColors.textSecondary),
              ),
          ],
        ),
        if (budget != null) ..._budget(l10n, budget),
      ],
    );
  }

  List<Widget> _budget(AppLocalizations l10n, ExpenseBudget budget) {
    final remaining = budget.remainingVnd;
    final near = budget.threshold == BudgetThreshold.reached80 && !tripEnded;
    // `usedPercent` làm tròn xuống nên không phân biệt được đúng 100% với vượt: xét theo số còn lại.
    final (color, alert, tone) = switch (remaining) {
      < 0 => (AppColors.error, l10n.expenseOverBudget(money(-remaining)), AppBannerTone.error),
      0 => (AppColors.warning, l10n.expenseUsedPercent(100), AppBannerTone.warning),
      _ when near => (AppColors.warning, l10n.expenseNearBudget(money(remaining)), AppBannerTone.warning),
      _ => (AppColors.primary, null, null),
    };
    return [
      const SizedBox(height: AppSpace.s3),
      Semantics(
        label: l10n.expenseUsedPercent(budget.usedPercent),
        excludeSemantics: true,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppMetrics.pill),
          child: LinearProgressIndicator(
            value: (budget.usedPercent / 100).clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: AppColors.primaryContainer,
            color: color,
          ),
        ),
      ),
      const SizedBox(height: AppSpace.s2),
      if (alert != null && tone != null)
        AppBanner(text: alert, tone: tone)
      else
        Text(
          l10n.expenseRemaining(money(remaining)),
          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
        ),
    ];
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.canAdd});

  /// Người xem không ghi được nên không mời thêm khoản chi.
  final bool canAdd;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s5),
        child: Column(
          children: [
            const ExcludeSemantics(child: AppMascot(size: 132)),
            const SizedBox(height: AppSpace.s4),
            Text(context.l10n.tripSpendEmpty, style: AppTypography.titleMd, textAlign: TextAlign.center),
            if (canAdd) ...[
              const SizedBox(height: AppSpace.s1),
              Text(
                context.l10n.tripSpendEmptyHint,
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      );
}

class _Group extends StatelessWidget {
  _Group({required this.group, required this.today, required this.placeNames, required this.onOpen})
      : super(key: Key('expense-group-${group.key}'));

  final ExpenseGroup group;
  final DateTime today;

  /// Tên nơi theo mã hoạt động.
  final Map<String, String> placeNames;

  /// `null` khi chỉ được xem.
  final ValueChanged<TripExpense>? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = switch (group) {
      ExpenseGroup(:final category?) => category.label,
      ExpenseGroup(:final day?) => expenseDayLabel(l10n, day, today),
      _ => l10n.expenseBeforeTrip,
    };
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTypography.titleSm)),
              const SizedBox(width: AppSpace.s2),
              _Amount(group.totalVnd, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: AppSpace.s2),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              boxShadow: AppShadows.card,
            ),
            child: Material(
              type: MaterialType.transparency,
              borderRadius: BorderRadius.circular(AppRadius.md),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, e) in group.items.indexed) ...[
                    if (i > 0) Divider(height: 1, color: AppColors.surfaceVariant),
                    _Row(
                      expense: e,
                      placeName: placeNames[e.activityId],
                      onTap: switch (onOpen) {
                        final open? => () => open(e),
                        null => null,
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  _Row({required this.expense, required this.placeName, required this.onTap})
      : super(key: Key('expense-${expense.id}'));

  final TripExpense expense;

  /// `null` khi không gắn nơi nào.
  final String? placeName;

  /// `null` khi chỉ được xem.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final sub = placeName ?? expense.category.label;
    return Semantics(
      container: true,
      button: onTap != null,
      label: '${expense.title}, $sub, ${money(expense.amountVnd)}',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s3),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(expenseCategoryIcon(expense.category), size: 20, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.title,
                      style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      sub,
                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              _Amount(expense.amountVnd, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Số tiền ở mép phải: số quá dài với cỡ chữ lớn thì thu nhỏ, chừa chỗ cho tên khoản chi.
class _Amount extends StatelessWidget {
  const _Amount(this.vnd, {required this.style});

  final int vnd;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.45),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Text(money(vnd), style: style),
        ),
      );
}
