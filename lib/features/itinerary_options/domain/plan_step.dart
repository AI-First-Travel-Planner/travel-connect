import 'plan_job.dart';

/// Số bước hiện ở màn chờ RD-61.
const planStepCount = 4;

/// Bước (1 đến [planStepCount]) sau khi máy chủ báo [stage], khi màn đang hiện bước [current].
/// Chỉ tiến, không lùi; [stage] trống hoặc lạ thì giữ nguyên.
int nextPlanStep(int current, PlanJobStage? stage) {
  final step = switch (stage) {
    PlanJobStage.analyzingRequest => 1,
    PlanJobStage.loadingPlaceData => 2,
    PlanJobStage.generatingCandidates => 3,
    PlanJobStage.validatingAndCosting => 4,
    PlanJobStage.unknown || null => current,
  };
  return step > current ? step : current;
}
