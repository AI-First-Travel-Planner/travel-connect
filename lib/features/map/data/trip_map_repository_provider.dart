import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/shared/community/state/community_providers.dart';
import '../domain/trip_map_repository.dart';
import 'shared_trip_map_repository.dart';

/// Repository bản đồ chuyến đi; `data_overrides.dart` gắn bản nối backend.
/// Mặc định ném lỗi để quên override là biết ngay.
final tripMapRepositoryProvider = Provider<TripMapRepository>(
  (ref) => throw UnimplementedError('tripMapRepositoryProvider chưa được override'),
);

/// Bản đồ của chuyến được chia sẻ; dùng cổng chuyến chia sẻ đã gắn sẵn nên không cần override riêng.
final sharedTripMapRepositoryProvider = Provider<TripMapRepository>(
  (ref) => SharedTripMapRepository(trips: ref.watch(sharedTripRepositoryProvider)),
);
