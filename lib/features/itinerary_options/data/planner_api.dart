import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/plan_job_dto.dart';

/// Đường dẫn planner, khớp `itinerary-api.md` v0.11 §2.1, §2.2.
abstract final class PlannerApiPaths {
  static String planJobs(String tripId) => '/api/app/v1/planner/trips/$tripId/plan-jobs';
  static String planJob(String jobId) => '/api/app/v1/planner/plan-jobs/$jobId';
}

/// Client HTTP typed cho lượt lên lịch. Chỉ tầng `data` gọi lớp này (rule 03).
class PlannerApi {
  const PlannerApi(this._client);

  final ApiClient _client;

  Future<Result<PlanJobDto>> createPlanJob(String tripId, {required String idempotencyKey}) => _client.post(
    PlannerApiPaths.planJobs(tripId),
    body: const <String, dynamic>{},
    idempotencyKey: idempotencyKey,
    parse: _parse,
  );

  Future<Result<PlanJobDto>> getPlanJob(String jobId) => _client.get(PlannerApiPaths.planJob(jobId), parse: _parse);

  static PlanJobDto _parse(Object? data) => PlanJobDto.fromJson(data! as Map<String, dynamic>);
}
