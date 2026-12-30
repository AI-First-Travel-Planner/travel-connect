import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/recap_film.dart';

/// `data_overrides.dart` gắn bản nối backend. Mặc định ném lỗi để quên override là biết ngay.
final recapRepositoryProvider = Provider<RecapRepository>(
  (ref) => throw UnimplementedError('recapRepositoryProvider chưa được override'),
);

/// Phim của một chuyến cho RD-15. Lỗi giữ nguyên `Failure` trong `AsyncError` để màn tách lỗi và mất mạng.
final recapControllerProvider = AsyncNotifierProvider.autoDispose.family<RecapController, RecapFilm, String>(
  RecapController.new,
);

class RecapController extends AsyncNotifier<RecapFilm> {
  RecapController(this.tripId);

  final String tripId;

  @override
  Future<RecapFilm> build() async => switch (await ref.watch(recapRepositoryProvider).load(tripId)) {
    Ok(:final value) => value,
    // Chưa có lịch trình thì chưa có gì để nhìn lại (R-10.1), không phải lỗi.
    Err(failure: ApiFailure(code: 'ITINERARY_NOT_FOUND')) => const RecapFilm(days: []),
    Err(:final failure) => throw failure,
  };

  void reload() => ref.invalidateSelf();
}
