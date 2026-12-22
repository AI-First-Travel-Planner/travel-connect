// TASK-020 · TC-14: gọi `travel-backend` staging thật cho `GET /trip/destinations`, không mock. Bỏ qua khi không
// truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Chỉ gồm ca không cần token; ca có token (200, khớp DTO, total ≥ 1) chạy khi có tài khoản đăng nhập thật.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/data/destination_api.dart';
import 'package:travel_connect/core/shared/destinations/data/remote_destination_catalog_repository.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');

void main() {
  late ApiClient client;
  late RemoteDestinationCatalogRepository repo;

  setUp(() {
    client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(null));
    repo = RemoteDestinationCatalogRepository(api: DestinationApi(client));
  });
  tearDown(() => client.close());

  group('trip-api danh mục điểm đến trên staging', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    test('GET /trip/destinations không có token thì bị từ chối bằng lỗi chưa đăng nhập', () async {
      final result = await repo.fetchAll();

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });
  });
}
