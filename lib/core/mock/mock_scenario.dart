import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../result/failure.dart';

/// Kịch bản của bản dữ liệu giả, đổi được lúc chạy để thử đủ các trạng thái màn.
enum MockScenario { normal, empty, error, offline, quotaExceeded }

class MockScenarioNotifier extends Notifier<MockScenario> {
  @override
  MockScenario build() => MockScenario.normal;

  void select(MockScenario scenario) => state = scenario;
}

final mockScenarioProvider = NotifierProvider<MockScenarioNotifier, MockScenario>(MockScenarioNotifier.new);

/// Lỗi mà repository giả phải trả cho [scenario], dùng chung để mọi domain giả cư xử như nhau.
/// `empty` không phải lỗi: repository tự trả danh sách rỗng.
Failure? scenarioFailure(MockScenario scenario) => switch (scenario) {
      MockScenario.normal || MockScenario.empty => null,
      MockScenario.error => const ServerFailure(
          code: 'COMMON_INTERNAL_ERROR',
          messageVi: 'Có lỗi xảy ra, vui lòng thử lại.',
        ),
      MockScenario.offline => const OfflineFailure(),
      // plan.md §4, README §1.6: hết lượt lên lịch AI trong ngày.
      MockScenario.quotaExceeded => const ApiFailure(
          code: 'PLANNER_QUOTA_EXCEEDED',
          messageVi: 'Hết lượt lên lịch hôm nay.',
          messageEn: 'You have used all planning requests for today.',
        ),
    };
