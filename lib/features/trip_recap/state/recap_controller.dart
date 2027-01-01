import 'package:flutter/foundation.dart' show protected;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../data/shared_trip_recap_repository.dart';
import '../domain/recap_film.dart';

/// `data_overrides.dart` gắn bản nối backend. Mặc định ném lỗi để quên override là biết ngay.
final recapRepositoryProvider = Provider<RecapRepository>(
  (ref) => throw UnimplementedError('recapRepositoryProvider chưa được override'),
);

/// Phim của chuyến được chia sẻ; dùng cổng chuyến chia sẻ đã gắn sẵn nên không cần override riêng.
final sharedRecapRepositoryProvider = Provider<RecapRepository>(
  (ref) => SharedTripRecapRepository(trips: ref.watch(sharedTripRepositoryProvider)),
);

/// Phim của một chuyến cho RD-15. Lỗi giữ nguyên `Failure` trong `AsyncError` để màn tách lỗi và mất mạng.
final recapControllerProvider = AsyncNotifierProvider.autoDispose.family<RecapController, RecapFilm, String>(
  RecapController.new,
);

/// Phim của chuyến được chia sẻ, theo mã chuyến chia sẻ (TASK-221).
final sharedRecapControllerProvider = AsyncNotifierProvider.autoDispose.family<RecapController, RecapFilm, String>(
  _SharedRecapController.new,
);

class RecapController extends AsyncNotifier<RecapFilm> {
  RecapController(this.tripId);

  final String tripId;

  @protected
  RecapRepository get source => ref.watch(recapRepositoryProvider);

  @override
  Future<RecapFilm> build() async => switch (await source.load(tripId)) {
    Ok(:final value) => value,
    // Chưa có lịch trình thì chưa có gì để nhìn lại (R-10.1), không phải lỗi.
    Err(failure: ApiFailure(code: 'ITINERARY_NOT_FOUND')) => const RecapFilm(days: []),
    Err(:final failure) => throw failure,
  };

  void reload() => ref.invalidateSelf();
}

class _SharedRecapController extends RecapController {
  _SharedRecapController(super.sharedTripId);

  @override
  RecapRepository get source => ref.watch(sharedRecapRepositoryProvider);
}
