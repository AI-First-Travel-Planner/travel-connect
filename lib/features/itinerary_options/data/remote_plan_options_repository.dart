import '../../../core/models/models.dart';
import '../../../core/result/result.dart';
import '../domain/plan_options_repository.dart';
import 'plan_option_mapper.dart';
import 'planner_api.dart';

/// Phương án chờ chọn trên `travel-backend`. Lỗi giữ nguyên `Failure` của `ApiClient`.
class RemotePlanOptionsRepository implements PlanOptionsRepository {
  const RemotePlanOptionsRepository({required this._api});

  final PlannerApi _api;

  @override
  Future<Result<List<PlanOption>>> list(String jobId) async => switch (await _api.getPlanOptions(jobId)) {
    Ok(:final value) => Ok(
      ([...value]..sort((a, b) => a.rank.compareTo(b.rank))).map((dto) => dto.toPlanOption()).toList(),
    ),
    Err(:final failure) => Err(failure),
  };

  @override
  Future<Result<void>> report({
    required String jobId,
    required String optionId,
    required String? reason,
    required String idempotencyKey,
  }) => _api.reportPlanOption(jobId, optionId, reason: reason, idempotencyKey: idempotencyKey);

  @override
  Future<Result<void>> select({
    required String tripId,
    required String jobId,
    required String optionId,
    required String idempotencyKey,
  }) => _api.selectPlanOption(tripId, jobId: jobId, optionId: optionId, idempotencyKey: idempotencyKey);
}
