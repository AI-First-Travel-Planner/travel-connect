import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/plan_job_dto.dart';
import 'dto/plan_option_dto.dart';

/// Đường dẫn planner, khớp `itinerary-api.md` v0.11 §2.1, §2.2, §2.4 → §2.6.
abstract final class PlannerApiPaths {
  static String planJobs(String tripId) => '/api/app/v1/planner/trips/$tripId/plan-jobs';
  static String planJob(String jobId) => '/api/app/v1/planner/plan-jobs/$jobId';
  static String planOptions(String jobId) => '${planJob(jobId)}/options';
  static String planOptionReport(String jobId, String optionId) => '${planOptions(jobId)}/$optionId/report';
  static String itinerarySelection(String tripId) => '/api/app/v1/itinerary/trips/$tripId/itinerary/selection';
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

  /// §2.4: tối đa 3 phương án nên lấy một trang (TASK-022 FR-T022-1).
  Future<Result<List<PlanOptionDto>>> getPlanOptions(String jobId) => _client.get(
    PlannerApiPaths.planOptions(jobId),
    query: const {'limit': 3, 'offset': 0},
    parse: (data) => [for (final item in data! as List) PlanOptionDto.fromJson(item as Map<String, dynamic>)],
  );

  /// §2.5. Thân báo cáo không cần đọc: `201` và `200` đều là đã ghi nhận.
  Future<Result<void>> reportPlanOption(
    String jobId,
    String optionId, {
    required String? reason,
    required String idempotencyKey,
  }) => _client.post(
    PlannerApiPaths.planOptionReport(jobId, optionId),
    body: {'reason': reason},
    idempotencyKey: idempotencyKey,
    parse: _ignore,
  );

  /// §2.6. Thân `Itinerary` để TASK-023 đọc; phiếu này chỉ cần biết đã chọn.
  Future<Result<void>> selectPlanOption(
    String tripId, {
    required String jobId,
    required String optionId,
    required String idempotencyKey,
  }) => _client.post(
    PlannerApiPaths.itinerarySelection(tripId),
    body: {'jobId': jobId, 'optionId': optionId},
    idempotencyKey: idempotencyKey,
    parse: _ignore,
  );

  static PlanJobDto _parse(Object? data) => PlanJobDto.fromJson(data! as Map<String, dynamic>);

  static void _ignore(Object? _) {}
}
