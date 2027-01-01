import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';
import '../../../core/shared/trip_members/domain/trip_access.dart';

/// Số chuyến sẽ mất khi xoá tài khoản, cho màn Xoá tài khoản (RD-74, TASK-176). `null` khi chưa đếm được.
///
/// Danh sách của máy chủ gồm cả chuyến của người khác mà mình là thành viên (`trip-api` v0.6, B-41): đọc hết các trang,
/// chỉ đếm chuyến mình làm Trưởng nhóm.
/// Mỗi lần mở màn đọc một lần: `autoDispose` để mở lại thì đọc mới, `ref.read` để repository đổi
/// không kéo theo lời gọi nào.
final accountTripCountProvider = FutureProvider.autoDispose.family<int?, LocalTripSource>(
  (ref, source) async {
    try {
      final trips = await loadTrips(ref.read(tripManageRepositoryProvider(source)));
      return trips.items.where((trip) => trip.myRole.canManageTrip).length;
    } on Failure {
      return null;
    }
  },
  retry: (_, _) => null,
);
