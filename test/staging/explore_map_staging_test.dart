// TASK-133 · TC-T133-20: nơi tham quan và quán ăn của điểm đến đầu danh mục trên staging thật, chỉ đọc.
// Bỏ qua khi không truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
// Ca có token cần `--dart-define=STAGING_ID_TOKEN=<token>` của một tài khoản thử.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/data/destination_api.dart';
import 'package:travel_connect/core/shared/destinations/data/remote_destination_catalog_repository.dart';
import 'package:travel_connect/features/explore_map/data/explore_map_api.dart';
import 'package:travel_connect/features/explore_map/data/remote_explore_map_repository.dart';
import 'package:travel_connect/features/explore_map/domain/explore_map_repository.dart';
import 'package:travel_connect/features/explore_map/domain/explore_place.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

ApiClient _client(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return client;
}

void main() {
  test('không token: bị từ chối', () async {
    final repo = RemoteExploreMapRepository(api: ExploreMapApi(_client(null)));
    final result = await repo.fetchPlaces('01900000-0000-7000-8000-000000000003', ExplorePlaceKind.dining);
    expect((result as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('có token: hai loại đều đọc được', () async {
    final client = _client(_idToken);
    final catalog = await RemoteDestinationCatalogRepository(api: DestinationApi(client)).fetchAll();
    final city = (catalog as Ok<List<Destination>>).value.first;
    final repo = RemoteExploreMapRepository(api: ExploreMapApi(client));
    for (final kind in ExplorePlaceKind.values) {
      final page = (await repo.fetchPlaces(city.id!, kind) as Ok<ExplorePlacePage>).value;
      expect(page.items.every((p) => p.id.isNotEmpty && p.name.isNotEmpty && p.kind == kind), isTrue);
      expect(page.total, greaterThanOrEqualTo(page.items.length));
    }
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);
}
