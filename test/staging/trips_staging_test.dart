// TASK-019 · TC-13: gọi `travel-backend` staging thật cho trip-api, không mock. Bỏ qua khi không truyền
// API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Chỉ gồm ca không cần token: danh sách và xoá chuyến cần tài khoản đăng nhập thật, chưa có ở CI.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');

void main() {
  late ApiClient client;
  late RemoteTripManageRepository repo;

  setUp(() {
    client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(null));
    repo = RemoteTripManageRepository(api: TripManageApi(client));
  });
  tearDown(() => client.close());

  group('trip-api trên staging', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    test('GET /trip/trips không có token thì bị từ chối bằng lỗi chưa đăng nhập', () async {
      final result = await repo.fetchTrips();

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });

    test('GET /trip/trips/{id} không có token thì bị từ chối bằng lỗi chưa đăng nhập (TASK-163 TC-20)', () async {
      final result = await repo.fetchTrip('01900000-0000-7000-8000-0000000b0001');

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });

    test('DELETE /trip/trips/{id} không có token cũng bị từ chối, không xoá được gì', () async {
      final result = await repo.deleteTrip('01900000-0000-7000-8000-0000000b0001');

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });
  });
}
