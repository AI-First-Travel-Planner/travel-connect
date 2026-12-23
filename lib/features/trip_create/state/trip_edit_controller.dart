import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/trip_detail.dart';
import '../domain/trip_edit_repository.dart';

/// Provider nền: mặc định ném lỗi để quên override là biết ngay. Gắn ở `data_overrides.dart`.
final tripEditRepositoryProvider = Provider<TripEditRepository>(
  (ref) => throw UnimplementedError('tripEditRepositoryProvider chưa được override'),
);

/// Một chuyến đang sửa ở RD-31. `autoDispose`: mỗi lần mở đọc lại để có `version` mới nhất.
final tripEditControllerProvider = AsyncNotifierProvider.autoDispose.family<TripEditController, TripDetail, String>(
  TripEditController.new,
);

class TripEditController extends AsyncNotifier<TripDetail> {
  TripEditController(this.tripId);

  final String tripId;

  @override
  Future<TripDetail> build() async => switch (await ref.watch(tripEditRepositoryProvider).fetch(tripId)) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };

  /// Gửi [patch]. Được thì bản trả về (có `version` mới) thay bản đang giữ; lỗi thì giữ nguyên để màn xử lý.
  Future<Result<TripDetail>> save(TripPatch patch) async {
    Result<TripDetail> result;
    try {
      result = await ref.read(tripEditRepositoryProvider).update(tripId, patch);
    } catch (_) {
      // Lỗi bất ngờ: không để màn kẹt ở "đang gửi", không ném xuyên lớp (rule 04).
      result = const Err(ServerFailure());
    }
    if (result case Ok(:final value) when ref.mounted) state = AsyncData(value);
    return result;
  }
}
