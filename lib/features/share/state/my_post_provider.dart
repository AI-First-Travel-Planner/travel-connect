import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';
import 'my_trip_shares_provider.dart';

/// Bài của mình cần tra ra chuyến. [opening] là lần mở: mỗi lần bấm tra lại từ đầu, vì mức xem có thể vừa đổi ở máy
/// khác (TASK-179 §6 luật 1).
typedef MyPostKey = ({LocalTripSource source, String sharedTripId, Object opening});

/// Mã chuyến đã tra ra theo mã bài, chỉ trong bộ nhớ; hết phiên là bỏ. Bài về Riêng tư thì `me/shares` không còn dòng
/// của bài, nhưng chủ bài vẫn mở được chuyến (TASK-236 §6 luật 1, 2).
final _knownTripIdsProvider = Provider<Map<String, String>>((ref) {
  ref.watch(communitySessionProvider);
  return {};
});

/// Chuyến ứng với bài của mình; `null` khi không còn chuyến nào ứng với bài. Lỗi ném nguyên `Failure`, gồm
/// `TRIP_NOT_FOUND` khi chuyến mất giữa hai lần đọc.
///
/// Dùng `read`: hết phiên thì cổng dữ liệu ra bản mới, `watch` sẽ tra lại khi khung còn trượt ra (BUG-041).
final myPostTripProvider = FutureProvider.autoDispose.family<TripSummary?, MyPostKey>((ref, key) async {
  final session = ref.read(communitySessionProvider);
  final trips = ref.read(tripManageRepositoryProvider(key.source));
  final listed = switch (await ref.read(myTripSharesRepositoryProvider).findTripId(key.sharedTripId)) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };
  // Khung đã đóng hoặc hết phiên trong lúc chờ: không gọi máy chủ thêm, không nhớ.
  if (!ref.mounted || !identical(ref.read(communitySessionProvider), session)) throw const NetworkFailure();
  final known = ref.read(_knownTripIdsProvider);
  final tripId = listed ?? known[key.sharedTripId];
  if (tripId == null) return null;
  known[key.sharedTripId] = tripId;
  return switch (await trips.fetchTrip(tripId)) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };
}, retry: (_, _) => null);
