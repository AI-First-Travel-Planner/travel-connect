import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';
import '../../../core/shared/trip_members/domain/trip_access.dart';

final checkinTripRepositoryProvider = Provider<TripManageRepository>(
  (ref) => throw UnimplementedError('Gắn TripManageRepository ở data_overrides.dart'),
);

/// Chuyến gắn được bài check-in: đã bắt đầu, người dùng sửa được; đang đi trước, đã đi sau (`community-api.md` §2.12).
/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final checkinTripsProvider = FutureProvider.autoDispose<List<TripSummary>>((ref) async {
  final all = await loadTrips(ref.watch(checkinTripRepositoryProvider));
  return [
    for (final trip in all.items)
      if (!trip.isPending &&
          (trip.phase == TripPhase.ongoing || trip.phase == TripPhase.past) &&
          trip.myRole.canEditItinerary)
        trip,
  ];
}, retry: (_, _) => null);
