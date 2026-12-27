// TASK-123 · TC-12: xem trước tối ưu (`POST …/itinerary/optimizations`, `itinerary-api.md` v0.13 §2.10), áp dụng và
// hoàn tác bằng `PUT …/activities` (§2.8) trên `travel-backend` staging thật, không mock.
// Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json \
//     --dart-define=STAGING_ID_TOKEN=<ID token tài khoản thử> --dart-define=STAGING_EDIT_TRIP_ID=<chuyến RIÊNG để ghi thử>
// Thiếu biến thì bỏ qua. Ca (d) ghi lịch rồi tự trả lại như cũ, kể cả khi hỏng giữa chừng (như TASK-032 TC-28).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_api.dart';
import 'package:travel_connect/features/itinerary/data/remote_itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_optimization.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');
const _editTripId = String.fromEnvironment('STAGING_EDIT_TRIP_ID');

(RemoteItineraryRepository, ApiClient) _repo() {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(_idToken));
  addTearDown(client.close);
  return (RemoteItineraryRepository(api: ItineraryApi(client)), client);
}

Future<Itinerary> _load(RemoteItineraryRepository repo) async =>
    ((await repo.load(_editTripId)) as Ok<Itinerary>).value;

void main() {
  group(
    'TC-12 · tối ưu lịch trên staging',
    skip: _baseUrl.isEmpty || _idToken.isEmpty || _editTripId.isEmpty
        ? 'cần API_BASE_URL, STAGING_ID_TOKEN, STAGING_EDIT_TRIP_ID'
        : null,
    () {
      test('(a) POST với version đang giữ → 200, baseVersion bằng version gửi, đủ mọi ngày', () async {
        final (repo, _) = _repo();
        final held = await _load(repo);

        final result = await repo.preview(_editTripId, held.version);

        final opt = (result as Ok<ItineraryOptimization>).value;
        expect(opt.baseVersion, held.version);
        expect(OptimizationOutcome.values, contains(opt.outcome));
        expect(opt.days.map((d) => d.dayIndex), held.days.map((d) => d.dayIndex));
      });

      test('(b) POST với version cũ → 409 ITINERARY_VERSION_CONFLICT', () async {
        final (repo, _) = _repo();
        final held = await _load(repo);

        final result = await repo.preview(_editTripId, held.version - 1);

        expect((result as Err).failure, isA<ApiFailure>().having((f) => f.code, 'code', 'ITINERARY_VERSION_CONFLICT'));
      });

      test('(c) goal lạ → 422 COMMON_VALIDATION_FAILED', () async {
        final (repo, client) = _repo();
        final held = await _load(repo);

        final result = await client.postWithoutIdempotency(
          ItineraryApiPaths.optimizations(_editTripId),
          body: {'version': held.version, 'goal': 'cheaper'},
          parse: (data) => data,
        );

        expect((result as Err).failure, isA<ApiFailure>().having((f) => f.code, 'code', 'COMMON_VALIDATION_FAILED'));
      });

      test('(d) improved: áp dụng ngày đầu changed rồi hoàn tác; lịch trở lại như trước', () async {
        final (repo, _) = _repo();
        final before = await _load(repo);
        final opt = ((await repo.preview(_editTripId, before.version)) as Ok<ItineraryOptimization>).value;
        if (opt.outcome != OptimizationOutcome.improved) {
          markTestSkipped('chuyến thử không có ngày nào bớt được thời gian đi đường (${opt.outcome.name})');
          return;
        }
        final first = opt.changedDays.first;
        final off = {for (final d in opt.changedDays.skip(1)) d.dayIndex};
        final snapshot = ItinerarySaveDraft.restoreOf(before);
        var restored = false;
        addTearDown(() async {
          if (restored) return;
          final now = await _load(repo);
          await repo.saveActivities(_editTripId, snapshot.undoOnto(now));
        });

        final applied = await repo.saveActivities(_editTripId, opt.applyTo(before, off));
        final after = (applied as Ok<Itinerary>).value;
        expect(after.version, before.version + 1);
        for (final a in first.activities.where((a) => a.startTime != a.previousStartTime)) {
          final hit = after.find(a.activityId)!.activity;
          expect((hit.startTime, hit.endTime, hit.isManuallyEdited), (a.startTime, a.endTime, true));
        }

        final undone = await repo.saveActivities(_editTripId, snapshot.undoOnto(after));
        restored = true;
        final back = (undone as Ok<Itinerary>).value;
        for (final day in before.days) {
          for (final a in day.activities) {
            final hit = back.find(a.id)!.activity;
            expect((hit.startTime, hit.endTime, hit.isManuallyEdited), (a.startTime, a.endTime, a.isManuallyEdited));
          }
        }
      });
    },
  );
}
