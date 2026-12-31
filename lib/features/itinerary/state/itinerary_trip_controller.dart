import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';

/// Chuyến của lịch đang mở, để lấy tên khi nơi mở RD-63 chỉ có mã chuyến (BUG-050): `GET itinerary` không có tên.
/// Tách khỏi provider của RD-11d và RD-31: hai màn đó cần đọc lại mỗi lần mở, còn RD-63 giữ bản này suốt lúc nằm dưới.
final itineraryTripProvider = FutureProvider.autoDispose
    .family<TripSummary, ({LocalTripSource source, String tripId})>(
      (ref, key) async => switch (await ref.watch(tripManageRepositoryProvider(key.source)).fetchTrip(key.tripId)) {
        Ok(:final value) => value,
        Err(:final failure) => throw failure,
      },
      retry: (_, _) => null,
    );
