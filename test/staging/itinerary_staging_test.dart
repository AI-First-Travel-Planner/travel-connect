// TASK-051 · TC-11 (eval, rule 07): gọi `travel-backend` staging thật cho lịch trình đã lưu, không mock.
// Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
// Ca không token luôn chạy khi có API_BASE_URL. Ca đọc lịch cần thêm
//   --dart-define=STAGING_ID_TOKEN=<ID token tài khoản thử> --dart-define=STAGING_TRIP_ID=<chuyến đã chọn phương án>
// Chỉ đọc, không sửa gì trên máy chủ. Chỉ dùng tài khoản dành cho test; biến không commit (§11 Q2).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_api.dart';
import 'package:travel_connect/features/itinerary/data/remote_itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');
const _tripId = String.fromEnvironment('STAGING_TRIP_ID');

const _anyTrip = '01900000-0000-7000-8000-0000000b0001';

RemoteItineraryRepository _repo(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return RemoteItineraryRepository(api: ItineraryApi(client));
}

void main() {
  group('lịch trình trên staging, không token', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    test('GET itinerary không token → chưa đăng nhập', () async {
      final result = await _repo(null).load(_anyTrip);

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });
  });

  group(
    'lịch trình trên staging, có token tài khoản thử',
    skip: _baseUrl.isEmpty || _idToken.isEmpty || _tripId.isEmpty
        ? 'cần API_BASE_URL, STAGING_ID_TOKEN, STAGING_TRIP_ID'
        : null,
    () {
      test('TC-11: GET itinerary của chuyến đã chọn phương án đọc trọn: ngày, id, giờ, tên nơi', () async {
        final result = await _repo(_idToken).load(_tripId);

        final itinerary = (result as Ok<Itinerary>).value;
        expect(itinerary.tripId, _tripId);
        expect(itinerary.days, isNotEmpty);
        for (final day in itinerary.days) {
          for (final activity in day.activities) {
            expect(activity.id, isNotEmpty);
            expect(activity.endTime, greaterThanOrEqualTo(activity.startTime));
            expect(activity.place.name, isNotEmpty);
          }
        }
      });
    },
  );
}
