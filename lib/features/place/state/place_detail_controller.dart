import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../domain/place_detail.dart';
import '../domain/place_repository.dart';

/// Nguồn địa điểm; `lib/core/di/data_overrides.dart` gắn bản nối backend, test gắn bản giả.
final placeRepositoryProvider = Provider<PlaceRepository>(
  (ref) => throw UnimplementedError('placeRepositoryProvider chưa được override'),
);

/// Đồng hồ UTC để tính "hôm nay" theo giờ Việt Nam (§6.1). Test override để cố định ngày.
final placeUtcNowProvider = Provider<DateTime Function()>(
  (_) =>
      () => DateTime.now().toUtc(),
);

/// Chi tiết một nơi. `autoDispose` theo `placeId`: hai trang của hai nơi trên ngăn xếp không dùng chung state.
/// Lỗi hiện kèm Thử lại nên không để Riverpod tự thử lại.
final placeDetailProvider = FutureProvider.autoDispose.family<PlaceDetail, String>(
  (ref, placeId) async => switch (await ref.watch(placeRepositoryProvider).fetchDetail(placeId)) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  },
  retry: (_, _) => null,
);

typedef NearbyQuery = ({String placeId, PlaceKind type});

/// Một dải nơi gần. Lỗi thì thành rỗng: dải ẩn, trang vẫn mở, không tự thử lại (§6.6).
final placeNearbyProvider = FutureProvider.autoDispose.family<List<NearbyPlace>, NearbyQuery>(
  (ref, query) async => switch (await ref.watch(placeRepositoryProvider).fetchNearby(query.placeId, query.type)) {
    Ok(:final value) => value,
    Err() => const <NearbyPlace>[],
  },
);
