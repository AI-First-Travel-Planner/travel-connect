import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/models.dart';
import '../../../core/network/uuid_v7.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/activity_extras/state/activity_extras_provider.dart';
import '../domain/lost_extras.dart';
import '../domain/plan_options_repository.dart';

/// Repository phương án; `data_overrides.dart` gắn bản nối backend. Mặc định ném lỗi để quên override là biết ngay.
final planOptionsRepositoryProvider = Provider<PlanOptionsRepository>(
  (ref) => throw UnimplementedError('planOptionsRepositoryProvider chưa được override'),
);

/// Trần chờ một lần gửi Chọn. Client chỉ giới hạn từng chặng, không giới hạn tổng, mà RD-62 khoá quay lại
/// trong lúc chờ (BUG-026). Phải lớn hơn kết nối 15s cộng chờ phản hồi 30s của `ApiClient`.
const _selectTimeout = Duration(seconds: 60);
const _extrasTimeout = Duration(seconds: 5);

/// Phương án của một lượt cho RD-62 (TASK-022 FR-T022-1, 4, 5). Khoá theo `jobId`.
final planOptionsControllerProvider =
    AsyncNotifierProvider.autoDispose.family<PlanOptionsController, List<PlanOption>, String>(
  PlanOptionsController.new,
  // Chỉ đọc lại khi người dùng bấm Thử lại, như cấu hình chung ở bootstrap.dart.
  retry: (_, _) => null,
);

class PlanOptionsController extends AsyncNotifier<List<PlanOption>> {
  PlanOptionsController(this.jobId);

  final String jobId;

  /// Một key cho mỗi phương án được chọn trong phiên màn; thử lại sau lỗi giữ nguyên key (§6, rule 04).
  final _selectKeys = <String, String>{};

  PlanOptionsRepository get _repository => ref.read(planOptionsRepositoryProvider);

  @override
  Future<List<PlanOption>> build() async {
    final result = await ref.watch(planOptionsRepositoryProvider).list(jobId);
    return switch (result) {
      // Job đã xong luôn có ít nhất một phương án (§2.4); rỗng là máy chủ trả sai, hiện như lỗi để còn Thử lại.
      Ok(:final value) when value.isEmpty => throw const ServerFailure(),
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  /// "Thử lại": đọc lại cùng `jobId`.
  void reload() => ref.invalidateSelf();

  /// Mỗi lần gửi từ tấm báo là một key mới; máy chủ tự chống trùng theo (tài khoản, phương án).
  Future<Result<void>> report(PlanOption option, String? reason) => _repository.report(
    jobId: jobId,
    optionId: option.serverId!,
    reason: reason,
    idempotencyKey: generateUuidV7(),
  );

  /// Nơi sẽ mất ghi chú, ngân sách, dự phòng nếu chọn [option]; `null` là chưa đọc được lịch đang có. Chỉ để nhắc nên
  /// chờ tối đa [_extrasTimeout]: trong lúc đọc RD-62 khoá nút và Quay lại.
  Future<List<String>?> lostExtrasOf(String tripId, PlanOption option) async =>
      switch (await ref
          .read(activityExtrasLookupProvider)
          .of(tripId)
          .timeout(_extrasTimeout, onTimeout: () => const Err(NetworkFailure()))) {
        Ok(:final value) => lostExtras(option, value),
        Err() => null,
      };

  /// Quá [_selectTimeout] thì trả lỗi mạng; máy chủ có thể vẫn chọn xong, chọn lại cùng key là nhận đúng kết quả đó.
  Future<Result<void>> select(String tripId, PlanOption option) {
    final optionId = option.serverId!;
    return _repository
        .select(
          tripId: tripId,
          jobId: jobId,
          optionId: optionId,
          idempotencyKey: _selectKeys[optionId] ??= generateUuidV7(),
        )
        .timeout(_selectTimeout, onTimeout: () => const Err(NetworkFailure()));
  }
}
