import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';

/// Tổng số chuyến của tài khoản theo máy chủ, cho màn Xoá tài khoản (RD-74, TASK-176). `null` khi chưa đếm được.
///
/// Mỗi lần mở màn đọc một lần: `autoDispose` để mở lại thì đọc mới, `ref.read` để dọn phiên làm mới repository
/// không kéo theo lời gọi nào. Chỉ cần tổng nên xin một dòng, không đọc hết các trang.
final accountTripCountProvider = FutureProvider.autoDispose.family<int?, LocalTripSource>(
  (ref, source) async => switch (await ref.read(tripManageRepositoryProvider(source)).fetchTrips(limit: 1)) {
    Ok(:final value) => value.pagination.total,
    Err() => null,
  },
  retry: (_, _) => null,
);
