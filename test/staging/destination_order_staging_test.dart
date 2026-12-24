// TASK-083 · TC-22: gọi `travel-backend` staging thật cho `GET /routing/destination-order`, chỉ đọc, không mock.
// Bỏ qua khi không truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Ca có token chỉ chạy khi truyền thêm STAGING_ID_TOKEN (ID token còn hạn của tài khoản thử). Không commit, không in token.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/data/destination_api.dart';
import 'package:travel_connect/core/shared/destinations/data/remote_destination_catalog_repository.dart';
import 'package:travel_connect/features/trip_create/data/destination_order_api.dart';
import 'package:travel_connect/features/trip_create/data/remote_destination_order_repository.dart';
import 'package:travel_connect/features/trip_create/domain/destination_order.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');
const _ids = ['01900000-0000-7000-8000-000000000001', '01900000-0000-7000-8000-000000000002'];

void main() {
  group('route-api thứ tự điểm đến trên staging, không token', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    test('GET /routing/destination-order không có token thì bị từ chối bằng lỗi chưa đăng nhập', () async {
      final client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(null));
      addTearDown(client.close);

      final result = await RemoteDestinationOrderRepository(api: DestinationOrderApi(client)).fetch(_ids, 'private_car');

      expect((result as Err<DestinationOrder>).failure, isA<UnauthenticatedFailure>());
    });
  });

  group(
    'route-api thứ tự điểm đến trên staging, có token',
    skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null,
    () {
      test('hai nơi có thật trong danh mục: đọc được status, khớp DTO', () async {
        final client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(_idToken));
        addTearDown(client.close);
        final catalog = await RemoteDestinationCatalogRepository(api: DestinationApi(client)).fetchAll();
        final ids = [for (final d in (catalog as Ok).value.take(2)) d.id as String];

        final result = await RemoteDestinationOrderRepository(api: DestinationOrderApi(client)).fetch(ids, 'private_car');

        final order = (result as Ok<DestinationOrder>).value;
        // In để ghi vào journal (phiếu §11 "Chưa kiểm"): chỉ trạng thái, không token, không id.
        // ignore: avoid_print
        print('destination-order private_car: ${order.runtimeType}');
      });
    },
  );
}
