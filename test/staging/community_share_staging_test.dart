// TASK-049 · TC-13: gọi `travel-backend` staging thật cho community-api §2.5, không mock. Bỏ qua khi không truyền
// API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Ca không token luôn chạy khi có API_BASE_URL. Ca bật link, đổi link, về riêng tư cần ID token của một tài khoản thử;
// truyền thêm `--dart-define=STAGING_ID_TOKEN=<token>` thì chạy, không truyền thì bỏ qua. Ca này đổi mức chia sẻ
// của một chuyến của tài khoản thử và trả về Riêng tư ở cuối: chỉ dùng tài khoản dành cho test.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/features/share/data/remote_my_trip_shares_repository.dart';
import 'package:travel_connect/features/share/data/remote_trip_share_repository.dart';
import 'package:travel_connect/features/share/data/trip_share_api.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

void main() {
  final clients = <ApiClient>[];
  ApiClient client(String? token) {
    final c = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
    clients.add(c);
    return c;
  }

  tearDown(() {
    for (final c in clients) {
      c.close();
    }
    clients.clear();
  });

  group('chia sẻ chuyến trên staging, không token', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    test('GET /community/trips/{tripId}/share bị từ chối bằng lỗi chưa đăng nhập', () async {
      final repo = RemoteTripShareRepository(api: TripShareApi(client(null)));

      final result = await repo.fetch(generateUuidV7());

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });

    test('TC-T172-14 · GET /community/me/shares bị từ chối bằng lỗi chưa đăng nhập', () async {
      final repo = RemoteMyTripSharesRepository(api: TripShareApi(client(null)));

      expect((await repo.fetchLevels() as Err).failure, isA<UnauthenticatedFailure>());
    });
  });

  group(
    'chia sẻ chuyến trên staging, có token',
    skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null,
    () {
      test('TC-T172-14 · đọc được mức của mọi chuyến đang chia sẻ, chỉ có link hoặc public', () async {
        final repo = RemoteMyTripSharesRepository(api: TripShareApi(client(_idToken)));

        final levels = (await repo.fetchLevels() as Ok<Map<String, ShareLevel?>>).value;
        expect(levels.values, everyElement(anyOf(ShareLevel.link, ShareLevel.public)));
      });

      test('TC-T179-15 · từ mã bài tra ngược ra đúng chuyến', () async {
        final repo = RemoteMyTripSharesRepository(api: TripShareApi(client(_idToken)));
        final levels = (await repo.fetchLevels() as Ok<Map<String, ShareLevel?>>).value;
        if (levels.isEmpty) {
          markTestSkipped('tài khoản thử chưa chia sẻ chuyến nào');
          return;
        }
        final tripId = levels.keys.first;
        final share = (await RemoteTripShareRepository(api: TripShareApi(client(_idToken))).fetch(tripId)
                as Ok<TripShare>)
            .value;

        expect((await repo.findTripId(share.sharedTripId!) as Ok<String?>).value, tripId);
      });

      test('GET → bật link → đổi link → về riêng tư', () async {
        final trips = RemoteTripManageRepository(api: TripManageApi(client(_idToken)));
        final list = ((await trips.fetchTrips(limit: 50)) as Ok<TripListResult>).value.items;
        final candidates = list.where((t) => t.canDelete && t.scheduleStatus == ScheduleStatus.saved);
        if (candidates.isEmpty) {
          markTestSkipped('tài khoản thử chưa có chuyến của mình đã lưu lịch trình');
          return;
        }
        final repo = RemoteTripShareRepository(api: TripShareApi(client(_idToken)));
        // Bỏ qua chuyến đang Công khai: ca này sẽ gỡ nó khỏi Khám phá rồi đăng lại.
        TripShare? found;
        for (final t in candidates) {
          final share = ((await repo.fetch(t.id)) as Ok<TripShare>).value;
          if (share.level != ShareLevel.public) {
            found = share;
            break;
          }
        }
        if (found == null) {
          markTestSkipped('mọi chuyến đã lưu lịch trình của tài khoản thử đang Công khai');
          return;
        }
        final current = found;
        final tripId = current.tripId;
        // Trả chuyến thử về mức ban đầu, kể cả khi ca lỗi giữa chừng; ghi lại `private` y hệt cũ vẫn thành công (§6).
        addTearDown(() async {
          await repo.update(tripId, level: current.level, showDates: current.showDates, showCost: current.showCost);
        });

        final link = ((await repo.update(
          tripId,
          level: ShareLevel.link,
          showDates: current.showDates,
          showCost: current.showCost,
        )) as Ok<TripShare>).value;
        expect(link.level, ShareLevel.link);
        expect(link.linkUrl, isNotNull);

        final rotated = ((await repo.rotateLink(tripId, idempotencyKey: generateUuidV7())) as Ok<TripShare>).value;
        expect(rotated.linkUrl, isNotNull);
        expect(rotated.linkUrl, isNot(link.linkUrl));

        final private = ((await repo.update(
          tripId,
          level: ShareLevel.private,
          showDates: rotated.showDates,
          showCost: rotated.showCost,
        )) as Ok<TripShare>).value;
        expect(private.level, ShareLevel.private);
        expect(private.linkUrl, isNull);
      });
    },
  );
}
