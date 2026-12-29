import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';

typedef TripManageKey = ({LocalTripSource source, String tripId});

/// Chuyến đang mở ở RD-11d. Đọc theo mã thay vì lấy dòng ở RD-11: danh sách có thể đã cũ, vd vừa chọn phương án
/// rồi mở từ RD-63. Lỗi ném nguyên `Failure` để màn tách trạng thái.
final tripManageDetailProvider = AsyncNotifierProvider.autoDispose
    .family<TripManageController, TripSummary, TripManageKey>(TripManageController.new);

class TripManageController extends AsyncNotifier<TripSummary> {
  TripManageController(this.key);

  final TripManageKey key;

  @override
  Future<TripSummary> build() async =>
      switch (await ref.watch(tripManageRepositoryProvider(key.source)).fetchTrip(key.tripId)) {
        Ok(:final value) => value,
        Err(:final failure) => throw failure,
      };
}
