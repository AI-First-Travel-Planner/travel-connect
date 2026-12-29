// TASK-050 · TC-11: đăng, gỡ bài trên `travel-backend` staging thật (community-api §2.5), không mock. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json --dart-define=STAGING_ID_TOKEN=<token>
//
// Thiếu API_BASE_URL hoặc STAGING_ID_TOKEN thì bỏ qua. Ca này đưa một chuyến của tài khoản thử lên Khám phá trong
// chốc lát rồi đưa về Riêng tư: chỉ dùng tài khoản dành cho test.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/features/share/data/remote_trip_share_repository.dart';
import 'package:travel_connect/features/share/data/trip_share_api.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

void main() {
  group(
    'đăng bài trên staging, có token',
    skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null,
    () {
      test('đăng kèm lời kể → gỡ về Chỉ link, lời kể còn → về Riêng tư', () async {
        final client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(_idToken));
        addTearDown(client.close);
        final trips = RemoteTripManageRepository(api: TripManageApi(client));
        final repo = RemoteTripShareRepository(api: TripShareApi(client));
        final list = ((await trips.fetchTrips(limit: 50)) as Ok<TripListResult>).value.items;
        // Bỏ qua chuyến đang chia sẻ: dọn về Riêng tư sẽ làm hỏng link hoặc bài đang có.
        TripShare? found;
        for (final t in list.where((t) => t.canDelete && t.scheduleStatus == ScheduleStatus.saved)) {
          final share = ((await repo.fetch(t.id)) as Ok<TripShare>).value;
          if (share.level == ShareLevel.private) {
            found = share;
            break;
          }
        }
        if (found == null) {
          markTestSkipped('tài khoản thử chưa có chuyến Riêng tư của mình đã lưu lịch trình');
          return;
        }
        final before = found;
        final tripId = before.tripId;
        // Dọn cả khi một bước giữa đỏ, để chuyến không kẹt ở Công khai; trả cả lời kể cũ.
        addTearDown(() async {
          final cleaned = await repo.update(
            tripId,
            level: ShareLevel.private,
            showDates: before.showDates,
            showCost: before.showCost,
            caption: before.caption == null ? const CaptionClear() : CaptionSet(before.caption!),
          );
          expect(cleaned, isA<Ok<TripShare>>(), reason: 'chuyến thử $tripId chưa về Riêng tư, cần dọn tay');
        });

        final caption = 'Thử đăng ${generateUuidV7()}';
        final posted = await repo.update(
          tripId,
          level: ShareLevel.public,
          showDates: false,
          showCost: false,
          caption: CaptionSet(caption),
        );
        expect(posted, isA<Ok<TripShare>>());
        final public = ((await repo.fetch(tripId)) as Ok<TripShare>).value;
        expect(public.level, ShareLevel.public);
        expect(public.caption, caption);

        await repo.update(tripId, level: ShareLevel.link, showDates: false, showCost: false);
        final link = ((await repo.fetch(tripId)) as Ok<TripShare>).value;
        expect(link.level, ShareLevel.link);
        expect(link.caption, caption);
        expect(link.publishedAt, isNotNull);
      });
    },
  );
}
