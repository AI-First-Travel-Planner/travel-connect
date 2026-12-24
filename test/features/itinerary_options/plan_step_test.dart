// TASK-082 · TC-04: quy đổi `PlanJob.stage` sang bước 1 đến 4 của màn chờ RD-61.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_step.dart';

void main() {
  test('bốn giai đoạn của máy chủ ứng với bốn bước', () {
    expect(nextPlanStep(1, PlanJobStage.analyzingRequest), 1);
    expect(nextPlanStep(1, PlanJobStage.loadingPlaceData), 2);
    expect(nextPlanStep(1, PlanJobStage.generatingCandidates), 3);
    expect(nextPlanStep(1, PlanJobStage.validatingAndCosting), 4);
  });

  test('trống hoặc lạ: giữ bước đang hiện', () {
    for (var step = 1; step <= planStepCount; step++) {
      expect(nextPlanStep(step, null), step);
      expect(nextPlanStep(step, PlanJobStage.unknown), step);
    }
  });

  test('giai đoạn thuộc bước trước: không lùi', () {
    expect(nextPlanStep(3, PlanJobStage.loadingPlaceData), 3);
    expect(nextPlanStep(4, PlanJobStage.analyzingRequest), 4);
  });
}
