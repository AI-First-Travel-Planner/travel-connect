import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import '../../../core/shared/trip_expense/domain/trip_expense.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';
import '../../../core/shared/trip_members/domain/trip_access.dart';

/// Chuyến chọn được ở tấm "Chi cho chuyến nào?" (TASK-229).
class QuickExpenseTrips {
  const QuickExpenseTrips({required this.trips, required this.hasOthers});

  /// Đang đi, sắp đi, đã đi, như Chuyến đi của tôi (RD-11).
  final List<TripSummary> trips;

  /// Có chuyến nhưng không chuyến nào ghi được, vd chỉ là Người xem.
  final bool hasOthers;
}

/// Đọc mới mỗi lần mở tấm. Bỏ chuyến chỉ được xem, chuyến đang chờ duyệt và chuyến thiếu ngày (§6 luật 2).
final quickExpenseTripsProvider = FutureProvider.autoDispose.family<QuickExpenseTrips, LocalTripSource>((
  ref,
  source,
) async {
  final all = (await loadTrips(ref.watch(tripManageRepositoryProvider(source)))).items;
  final trips = [
    for (final t in all)
      if (!t.isPending && t.startDate != null && t.endDate != null && t.myRole.canEditItinerary) t,
  ];
  return QuickExpenseTrips(trips: trips, hasOthers: trips.isEmpty && all.isNotEmpty);
}, retry: (_, _) => null);

/// Ghi khoản chi của một chuyến khi tab Chi tiêu của chuyến đó không mở.
typedef AddExpense = Future<Result<ExpenseAdded>> Function(ExpenseDraft draft, String idempotencyKey);

final addExpenseProvider = Provider.autoDispose.family<AddExpense, String>((ref, tripId) {
  final repository = ref.watch(tripExpenseRepositoryProvider) ?? (throw StateError('Chưa có kho chi tiêu'));
  return (draft, idempotencyKey) => repository.add(tripId, draft, idempotencyKey);
}, dependencies: [tripExpenseRepositoryProvider]);
