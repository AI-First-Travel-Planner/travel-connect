// TASK-020 · TC-14: gọi `travel-backend` staging thật cho `GET /trip/destinations`, không mock. Bỏ qua khi không
// truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Ca có token (TASK-180 · TC-T180-17) cần `--dart-define=STAGING_ID_TOKEN=<token>` của một tài khoản thử.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/data/destination_api.dart';
import 'package:travel_connect/core/shared/destinations/data/remote_destination_catalog_repository.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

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

    test('TC-T180-17 · có token: có ít nhất một nơi có ảnh, ảnh nào cũng https và có tác giả', () async {
      final signedIn = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(_idToken));
      addTearDown(signedIn.close);

      final result = await RemoteDestinationCatalogRepository(api: DestinationApi(signedIn)).fetchAll();

      final photos = [
        for (final d in (result as Ok<List<Destination>>).value) ...[...d.photos, ?d.coverPhoto],
      ];
      expect(photos, isNotEmpty);
      for (final p in photos) {
        expect(p.url.scheme, 'https');
        expect(p.author, isNotEmpty);
      }
    }, skip: _idToken.isEmpty ? 'chưa truyền STAGING_ID_TOKEN' : null);
  });
}
