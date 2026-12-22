import '../../../core/result/result.dart';
import 'plan_job.dart';

/// Lượt lên lịch AI trên máy chủ (itinerary-api v0.11 §2.1, §2.2). Mọi lỗi về `Failure`, không throw.
abstract interface class PlannerRepository {
  /// `POST /planner/trips/{tripId}/plan-jobs`. Cùng [idempotencyKey] thì máy chủ trả lại lượt đã tạo, không gọi AI lần hai.
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey});

  /// `GET /planner/plan-jobs/{jobId}`.
  Future<Result<PlanJob>> get(String jobId);
}
