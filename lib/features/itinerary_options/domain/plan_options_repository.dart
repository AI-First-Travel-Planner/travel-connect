import '../../../core/models/models.dart';
import '../../../core/result/result.dart';

/// Phương án chờ chọn của một lượt (itinerary-api v0.11 §2.4 → §2.6). Tách khỏi `PlannerRepository`
/// để các bản giả của lượt không phải đổi theo (TASK-022 §1). Mọi lỗi về `Failure`, không throw.
abstract interface class PlanOptionsRepository {
  /// `GET /planner/plan-jobs/{jobId}/options?limit=3`, xếp theo `rank` tăng dần.
  Future<Result<List<PlanOption>>> list(String jobId);

  /// `POST /planner/plan-jobs/{jobId}/options/{optionId}/report`. `201` và `200` đều là thành công.
  Future<Result<void>> report({
    required String jobId,
    required String optionId,
    required String? reason,
    required String idempotencyKey,
  });

  /// `POST /itinerary/trips/{tripId}/itinerary/selection`. Cùng [idempotencyKey] thì máy chủ trả lại kết quả cũ.
  Future<Result<void>> select({
    required String tripId,
    required String jobId,
    required String optionId,
    required String idempotencyKey,
  });
}
