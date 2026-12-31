import 'package:flutter/foundation.dart' show protected;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../data/trip_map_repository_provider.dart';
import '../domain/trip_map.dart';
import '../domain/trip_map_repository.dart';

/// Bản đồ của một chuyến cho RD-56. Lỗi giữ nguyên `Failure` trong `AsyncError` để màn tách lỗi và mất mạng.
final tripMapControllerProvider = AsyncNotifierProvider.autoDispose.family<TripMapController, TripMap, String>(
  TripMapController.new,
);

/// Bản đồ của chuyến được chia sẻ, theo mã chuyến chia sẻ (TASK-221).
final sharedTripMapControllerProvider = AsyncNotifierProvider.autoDispose.family<TripMapController, TripMap, String>(
  _SharedTripMapController.new,
);

class TripMapController extends AsyncNotifier<TripMap> {
  TripMapController(this.tripId);

  final String tripId;

  @protected
  TripMapRepository get source => ref.watch(tripMapRepositoryProvider);

  @override
  Future<TripMap> build() async {
    final repository = source;
    var result = await repository.load(tripId);
    // Lịch vừa đổi ở nơi khác: tải lại đúng một lần. Vẫn lệch thì dùng dữ liệu vừa tải (TASK-086 FR-T086-4).
    if (result case Ok(:final value) when !value.mapVersionMatches) {
      final again = await repository.load(tripId);
      if (again is Ok<TripMap>) result = again;
    }
    return switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  /// "Thử lại": nạp lại dữ liệu từ đầu, kể cả lần tự tải lại do lệch phiên bản.
  void reload() => ref.invalidateSelf();
}

class _SharedTripMapController extends TripMapController {
  _SharedTripMapController(super.sharedTripId);

  @override
  TripMapRepository get source => ref.watch(sharedTripMapRepositoryProvider);
}
