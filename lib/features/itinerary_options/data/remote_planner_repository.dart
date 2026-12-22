import '../../../core/result/result.dart';
import '../domain/plan_job.dart';
import '../domain/planner_repository.dart';
import 'planner_api.dart';
import 'dto/plan_job_dto.dart';

/// Lượt lên lịch trên `travel-backend`. Lỗi giữ nguyên `Failure` của `ApiClient`.
class RemotePlannerRepository implements PlannerRepository {
  const RemotePlannerRepository({required this._api});

  final PlannerApi _api;

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async =>
      _toDomain(await _api.createPlanJob(tripId, idempotencyKey: idempotencyKey));

  @override
  Future<Result<PlanJob>> get(String jobId) async => _toDomain(await _api.getPlanJob(jobId));

  Result<PlanJob> _toDomain(Result<PlanJobDto> result) => switch (result) {
    Ok(:final value) => Ok(value.toDomain()),
    Err(:final failure) => Err(failure),
  };
}
