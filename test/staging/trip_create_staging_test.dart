// TASK-025 · TC-22: gọi `travel-backend` staging thật cho `POST /trip/trips`, không mock. Bỏ qua khi không truyền
// API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Chỉ gồm ca không cần token; ca có token (201, gửi lại cùng key trả cùng id, rồi DELETE dọn) chạy khi có tài khoản
// đăng nhập thật (§11 Q4).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/trip_create/data/remote_trip_create_repository.dart';
import 'package:travel_connect/features/trip_create/data/trip_create_api.dart';
import 'package:travel_connect/features/trip_create/domain/trip_input.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');

void main() {
  late ApiClient client;
  late RemoteTripCreateRepository repo;

  setUp(() {
    client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(null));
    repo = RemoteTripCreateRepository(api: TripCreateApi(client));
  });
  tearDown(() => client.close());

  group('trip-api tạo chuyến trên staging', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    test('POST /trip/trips không có token thì bị từ chối bằng lỗi chưa đăng nhập', () async {
      final day = DateTime.now().add(const Duration(days: 7)).toIso8601String().substring(0, 10);
      final result = await repo.create(
        TripInput(
          destinationIds: const ['01900000-0000-7000-8000-000000000002'],
          startDate: day,
          endDate: day,
          budgetVnd: 1000000,
        ),
        idempotencyKey: generateUuidV7(),
      );

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });
  });
}
