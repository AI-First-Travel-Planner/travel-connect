import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/trip_expense/domain/trip_expense.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../state/expense_tab_controller.dart';
import '../state/quick_expense_controller.dart';
import 'expense_form_screen.dart';

/// Kết quả luồng ghi nhanh, để nơi mở báo và đi tiếp: `expense` không tự mở màn của tính năng khác.
sealed class QuickExpenseResult {
  const QuickExpenseResult();
}

class QuickExpenseSaved extends QuickExpenseResult {
  const QuickExpenseSaved({required this.trip, required this.added});

  final TripSummary trip;
  final ExpenseAdded added;
}

/// Chưa có chuyến nào để ghi: người dùng chọn tạo lịch trình.
class QuickExpenseCreateTrip extends QuickExpenseResult {
  const QuickExpenseCreateTrip();
}

/// Ghi khoản chi từ menu nút giữa (TASK-229): hỏi chi cho chuyến nào, một chuyến thì vào thẳng biểu mẫu. `null` khi bỏ
/// dở.
Future<QuickExpenseResult?> openQuickExpense(BuildContext context, LocalTripSource source) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context);
  final picked = await showAppSheet<({TripSummary? trip})>(context: context, child: _TripSheet(source: source));
  if (picked == null || !navigator.mounted) return null;
  final trip = picked.trip;
  if (trip == null) return const QuickExpenseCreateTrip();
  final days = ExpenseDays(
    first: DateTime.parse(trip.startDate!),
    last: DateTime.parse(trip.endDate!),
    today: container.read(expenseClockProvider)(),
  );
  final added = await navigator.push<ExpenseAdded>(
    // Không có dòng "Ở đâu": muốn có phải đọc thêm lịch của chuyến, làm chậm lối ghi nhanh (§11 A2).
    MaterialPageRoute(builder: (_) => ExpenseFormScreen(days: days, onSubmit: container.read(addExpenseProvider(trip.id)))),
  );
  return added == null ? null : QuickExpenseSaved(trip: trip, added: added);
}

/// Ghi khoản chi cho ngày đang xem, từ nút cộng của lịch (RD-63l). Trả `null` khi bỏ dở.
///
/// [onDenied] gọi khi máy chủ báo người này chỉ được xem.
Future<ExpenseAdded?> openDayExpense(
  BuildContext context, {
  required String tripId,
  required DateTime firstDay,
  required DateTime lastDay,
  required DateTime day,
  required List<ExpensePlace> places,
  required VoidCallback onDenied,
}) {
  final container = ProviderScope.containerOf(context, listen: false);
  final add = container.read(addExpenseProvider(tripId));
  final days = ExpenseDays(first: firstDay, last: lastDay, today: container.read(expenseClockProvider)());
  return Navigator.of(context).push<ExpenseAdded>(
    MaterialPageRoute(
      builder: (_) => ExpenseFormScreen(
        days: days,
        date: DateTime(day.year, day.month, day.day),
        places: places,
        onSubmit: (draft, idempotencyKey) async {
          final result = await add(draft, idempotencyKey);
          if (result case Err(failure: ApiFailure(code: 'TRIP_NOT_EDITOR'))) onDenied();
          return result;
        },
      ),
    ),
  );
}

/// Tấm "Chi cho chuyến nào?". Trả chuyến đã chọn, hoặc `trip` là `null` khi bấm "Tạo lịch trình".
class _TripSheet extends ConsumerWidget {
  const _TripSheet({required this.source});

  final LocalTripSource source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = quickExpenseTripsProvider(source);
    final value = ref.watch(provider);
    // Có đúng một chuyến thì không hỏi. Người dùng vừa bỏ tấm mà danh sách về lúc tấm đang trượt ra thì không pop nữa:
    // lệnh đó sẽ đóng màn bên dưới (BUG-065).
    ref.listen(provider, (_, next) {
      if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
      if (next case AsyncData(value: QuickExpenseTrips(trips: [final only]))) Navigator.of(context).pop((trip: only));
    });
    final error = value.hasError && !value.isLoading ? value.error : null;
    final list = value.isLoading ? null : value.value;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4 + AppSpace.s1, AppSpace.s4, AppSpace.s4, AppSpace.s2),
              child: Text(l10n.expensePickTrip, style: AppTypography.titleMd),
            ),
            if (error != null)
              Flexible(child: StateView.failure(error, onRetry: () => ref.invalidate(provider)))
            else if (list == null || list.trips.length == 1)
              const Padding(
                padding: EdgeInsets.all(AppSpace.s6),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (list.trips.isEmpty)
              _NoTrips(onlyViewing: list.hasOthers)
            else
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: AppSpace.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [for (final trip in list.trips) _TripRow(trip: trip)],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NoTrips extends StatelessWidget {
  const _NoTrips({required this.onlyViewing});

  final bool onlyViewing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4 + AppSpace.s1, AppSpace.s2, AppSpace.s4 + AppSpace.s1, AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            onlyViewing ? l10n.expenseNoEditableTrips : l10n.expenseNoTrips,
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpace.s4),
          AppButton(
            label: l10n.quickCreateTrip,
            block: true,
            onPressed: () => Navigator.of(context).pop<({TripSummary? trip})>((trip: null)),
          ),
        ],
      ),
    );
  }
}

class _TripRow extends StatelessWidget {
  _TripRow({required this.trip}) : super(key: Key('quick-expense-${trip.id}'));

  final TripSummary trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = trip.title ?? l10n.notDetermined;
    final range = dateRange(DateTime.parse(trip.startDate!), DateTime.parse(trip.endDate!));
    final ongoing = trip.phase == TripPhase.ongoing;
    void pick() => Navigator.of(context).pop<({TripSummary? trip})>((trip: trip));
    return Semantics(
      button: true,
      label: [title, range, if (ongoing) l10n.expenseTripOngoing].join(', '),
      onTap: pick,
      excludeSemantics: true,
      child: InkWell(
        onTap: pick,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4 + AppSpace.s1, vertical: AppSpace.s3),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
                      Text(range, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                      if (ongoing) ...[
                        const SizedBox(height: AppSpace.s1),
                        AppStatusChip(label: l10n.expenseTripOngoing, tone: AppStatusTone.going),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                Icon(AppIcons.caretRight, size: 20, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
