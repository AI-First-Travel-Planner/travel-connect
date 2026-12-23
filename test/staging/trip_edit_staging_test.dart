// TASK-026 · TC-21: gọi `travel-backend` staging thật cho `GET`, `PATCH /trip/trips/{id}`, không mock. Bỏ qua khi
// không truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Ca có token chỉ chạy khi truyền thêm STAGING_ID_TOKEN (ID token còn hạn của tài khoản thử); nó tạo một chuyến,
// sửa, rồi DELETE dọn. Không commit, không in token.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/features/trip_create/data/remote_trip_create_repository.dart';
import 'package:travel_connect/features/trip_create/data/remote_trip_edit_repository.dart';
import 'package:travel_connect/features/trip_create/data/trip_create_api.dart';
import 'package:travel_connect/features/trip_create/data/trip_edit_api.dart';
import 'package:travel_connect/features/trip_create/domain/trip_detail.dart';
import 'package:travel_connect/features/trip_create/domain/trip_input.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');
const _missingId = '01900000-0000-7000-8000-0000000b0001';

void main() {
  group('trip-api sửa chuyến trên staging, không token', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    late ApiClient client;
    late RemoteTripEditRepository repo;

    setUp(() {
      client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(null));
      repo = RemoteTripEditRepository(api: TripEditApi(client));
    });
    tearDown(() => client.close());

    test('GET /trip/trips/{id} không có token thì bị từ chối bằng lỗi chưa đăng nhập', () async {
      final result = await repo.fetch(_missingId);

      expect((result as Err<TripDetail>).failure, isA<UnauthenticatedFailure>());
    });

    test('PATCH /trip/trips/{id} không có token thì bị từ chối bằng lỗi chưa đăng nhập', () async {
      final result = await repo.update(_missingId, const TripPatch(version: 1, changes: {'budgetVnd': 1000000}));

      expect((result as Err<TripDetail>).failure, isA<UnauthenticatedFailure>());
    });
  });

  group(
    'trip-api sửa chuyến trên staging, có token',
    skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null,
    () {
      test('tạo → PATCH đổi ngân sách 200, version + 1 → PATCH version cũ 409 → DELETE dọn', () async {
        final client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(_idToken));
        addTearDown(client.close);
        final day = DateTime.now().add(const Duration(days: 7)).toIso8601String().substring(0, 10);
        final created = await RemoteTripCreateRepository(api: TripCreateApi(client)).create(
          TripInput(
            destinationIds: const ['01900000-0000-7000-8000-000000000002'],
            startDate: day,
            endDate: day,
            budgetVnd: 1000000,
          ),
          idempotencyKey: generateUuidV7(),
        );
        final trip = (created as Ok<CreatedTrip>).value;
        final repo = RemoteTripEditRepository(api: TripEditApi(client));
        try {
          final patch = TripPatch(version: trip.version, changes: const {'budgetVnd': 2000000});
          final updated = await repo.update(trip.id, patch);
          expect((updated as Ok<TripDetail>).value.version, trip.version + 1);
          expect(updated.value.budgetVnd, 2000000);

          final stale = await repo.update(trip.id, patch);
          expect(((stale as Err<TripDetail>).failure as ApiFailure).code, 'TRIP_VERSION_CONFLICT');
        } finally {
          await RemoteTripManageRepository(api: TripManageApi(client)).deleteTrip(trip.id);
        }
      });
    },
  );
}
