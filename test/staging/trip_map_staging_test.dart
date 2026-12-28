// TASK-086 · TC-29 (eval, rule 07): gọi `travel-backend` staging thật cho bản đồ chuyến đi, không mock.
// Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
// Ca không token luôn chạy khi có API_BASE_URL. Ca đọc bản đồ cần thêm
//   --dart-define=STAGING_ID_TOKEN=<ID token tài khoản thử> --dart-define=STAGING_TRIP_ID=<chuyến đã chọn phương án>
// Thiếu biến thì tự bỏ qua. Chỉ dùng tài khoản dành cho test; biến không commit.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_api.dart';
import 'package:travel_connect/features/itinerary/data/remote_itinerary_repository.dart';
import 'package:travel_connect/features/map/data/remote_trip_map_repository.dart';
import 'package:travel_connect/features/map/data/trip_map_api.dart';
import 'package:travel_connect/features/map/domain/trip_map.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');
const _tripId = String.fromEnvironment('STAGING_TRIP_ID');

const _anyTrip = '01900000-0000-7000-8000-0000000b0001';

ApiClient _client(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return client;
}

void main() {
  group('bản đồ chuyến đi trên staging, không token', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    test('GET itinerary/map không token → chưa đăng nhập', () async {
      final repo = RemoteTripMapRepository(api: TripMapApi(_client(null)));

      final result = await repo.load(_anyTrip);

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });
  });

  group(
    'bản đồ chuyến đi trên staging, có token',
    skip: (_baseUrl.isEmpty || _idToken.isEmpty || _tripId.isEmpty) ? 'chưa truyền STAGING_ID_TOKEN, STAGING_TRIP_ID' : null,
    () {
      test('đọc trọn: số nơi mỗi ngày bằng số hoạt động của lịch', () async {
        final client = _client(_idToken);
        final mapResult = await RemoteTripMapRepository(api: TripMapApi(client)).load(_tripId);
        final itinerary = await RemoteItineraryRepository(api: ItineraryApi(client)).load(_tripId);

        final map = (mapResult as Ok<TripMap>).value;
        final days = (itinerary as Ok).value.days as List<dynamic>;

        expect(map.days, hasLength(days.length));
        for (var i = 0; i < days.length; i++) {
          final activities = days[i].activities as List<dynamic>;
          expect(map.days[i].stops, hasLength(activities.length), reason: 'ngày ${i + 1}');
        }
      });

      // TASK-147 · TC-T147-9: địa chỉ thật của nơi (`Place.address`) trong lịch trình staging.
      test('TC-T147-9 địa chỉ của nơi: null, hoặc không rỗng và không quá 255 ký tự', () async {
        final result = await RemoteTripMapRepository(api: TripMapApi(_client(_idToken))).load(_tripId);

        final stops = [for (final d in (result as Ok<TripMap>).value.days) ...d.stops];
        for (final stop in stops) {
          final address = stop.address;
          if (address == null) continue;
          expect(address.trim(), isNotEmpty);
          expect(address.length, lessThanOrEqualTo(255));
        }
        final withAddress = stops.where((s) => s.address != null).length;
        // Ghi lại để biết staging đã trả địa chỉ chưa (phiếu §11 Q3); không ghi nội dung địa chỉ.
        // ignore: avoid_print
        print('TC-T147-9: $withAddress/${stops.length} nơi có địa chỉ');
      });
    },
  );
}
