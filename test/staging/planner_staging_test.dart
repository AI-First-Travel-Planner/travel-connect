// TASK-021 · TC-21: gọi `travel-backend` staging thật cho `POST plan-jobs` và `GET plan-jobs/{id}`, không mock.
// Bỏ qua khi không truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Chỉ gồm ca không cần token (cả hai route trả 401). Ca có token (tạo chuyến, `POST plan-jobs` → 202 `queued`, gửi lại
// cùng key trả cùng `id`, hỏi tới terminal, rồi `DELETE /trip/trips/{id}` dọn) chưa chạy được vì chưa có tài khoản
// đăng nhập thật cho test (TASK-021 §11 Q10).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary_options/data/planner_api.dart';
import 'package:travel_connect/features/itinerary_options/data/remote_planner_repository.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');

void main() {
  late ApiClient client;
  late RemotePlannerRepository repo;

  setUp(() {
    client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(null));
    repo = RemotePlannerRepository(api: PlannerApi(client));
  });
  tearDown(() => client.close());

  group('itinerary-api lượt lên lịch trên staging', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    test('POST /planner/trips/{tripId}/plan-jobs không có token thì bị từ chối bằng lỗi chưa đăng nhập', () async {
      final result = await repo.start(generateUuidV7(), idempotencyKey: generateUuidV7());

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });

    test('GET /planner/plan-jobs/{jobId} không có token thì bị từ chối bằng lỗi chưa đăng nhập', () async {
      final result = await repo.get(generateUuidV7());

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });
  });
}
