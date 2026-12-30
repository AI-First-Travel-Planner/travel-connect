// TASK-051 · TC-11 (eval, rule 07): gọi `travel-backend` staging thật cho lịch trình đã lưu, không mock.
// Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
// Ca không token luôn chạy khi có API_BASE_URL. Ca đọc lịch cần thêm
//   --dart-define=STAGING_ID_TOKEN=<ID token tài khoản thử> --dart-define=STAGING_TRIP_ID=<chuyến đã chọn phương án>
// TASK-032 · TC-28: tìm nơi cần STAGING_ID_TOKEN. Ca ghi thử cần thêm
//   --dart-define=STAGING_EDIT_TRIP_ID=<chuyến RIÊNG để ghi thử, có ít nhất một hoạt động cố định>
// Chỉ ca ghi thử sửa lịch, và tự dọn. Chỉ dùng tài khoản dành cho test; biến không commit (§11 Q2).
// TASK-033 · TC-26: thêm nơi tự nhập bằng `POST …/itinerary/activities`, cùng STAGING_EDIT_TRIP_ID. Chỉ chạy được khi
//   backend đã có route (B-20); chưa có thì ca này đỏ, và PR của TASK-033 chưa được merge.
// TASK-120 · TC-14: đổi giờ, cố định, `version` cũ, hoàn tác xoá; cùng STAGING_EDIT_TRIP_ID, cần một ngày có từ hai
//   hoạt động. Hoàn tác xoá cấp id mới cho nơi được khôi phục.
// TASK-166 · TC-T166-13: đổi chỗ ở rồi hoàn tác; cùng STAGING_EDIT_TRIP_ID, cần một điểm đến có từ hai chỗ ở gợi ý.
// TASK-030 · TC-30: chặng trong ngày của STAGING_TRIP_ID; chuyến cần một ngày có từ hai hoạt động.
// TASK-142 · TC-T142-12: ảnh bìa nơi trong lịch của STAGING_TRIP_ID; chỉ in số nơi có ảnh, không in URL ký.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_api.dart';
import 'package:travel_connect/features/itinerary/data/remote_itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');
const _tripId = String.fromEnvironment('STAGING_TRIP_ID');
const _editTripId = String.fromEnvironment('STAGING_EDIT_TRIP_ID');

/// Điểm đến Đà Nẵng theo `trip-api.md` §2.1.
const _daNangId = String.fromEnvironment('STAGING_DA_NANG_ID', defaultValue: '01900000-0000-7000-8000-000000000002');

const _anyTrip = '01900000-0000-7000-8000-0000000b0001';

RemoteItineraryRepository _repo(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return RemoteItineraryRepository(api: ItineraryApi(client));
}

Map<String, ItineraryActivity> _activities(Itinerary itinerary) => {
  for (final day in itinerary.days)
    for (final a in day.activities) a.id: a,
};

/// Mọi hoạt động cũ còn đủ, đúng nơi, ngày, giờ và `isPinned`.
void _expectSame(Map<String, ItineraryActivity> now, Map<String, ItineraryActivity> old) {
  for (final MapEntry(key: id, value: before) in old.entries) {
    final a = now[id];
    expect(a, isNotNull, reason: 'mất hoạt động $id');
    expect(
      (a!.place.id, a.date, a.startTime, a.endTime, a.isPinned),
      (before.place.id, before.date, before.startTime, before.endTime, before.isPinned),
    );
  }
}

void main() {
  group('lịch trình trên staging, không token', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    test('GET itinerary không token → chưa đăng nhập', () async {
      final result = await _repo(null).load(_anyTrip);

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });

    test('TC-28: tìm nơi không token → chưa đăng nhập', () async {
      final result = await _repo(null).search(_daNangId, q: 'bien');

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });
  });

  group(
    'tìm nơi trên staging, có token',
    skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'cần API_BASE_URL, STAGING_ID_TOKEN' : null,
    () {
      for (final q in ['bien', 'biển']) {
        test('TC-28: tìm "$q" ở Đà Nẵng có "Bãi biển Mỹ Khê"', () async {
          final result = await _repo(_idToken).search(_daNangId, q: q);

          expect((result as Ok<List<ActivityPlace>>).value.map((p) => p.name), contains('Bãi biển Mỹ Khê'));
        });
      }
    },
  );

  group(
    'ghi thử lịch trên staging',
    skip: _baseUrl.isEmpty || _idToken.isEmpty || _editTripId.isEmpty
        ? 'cần API_BASE_URL, STAGING_ID_TOKEN, STAGING_EDIT_TRIP_ID'
        : null,
    () {
      test('TC-28: thêm một nơi giữ nguyên mọi hoạt động cũ và ghim, rồi dọn', () async {
        final repo = _repo(_idToken);
        final before = (await repo.load(_editTripId) as Ok<Itinerary>).value;
        final old = _activities(before);
        expect(old.values.where((a) => a.isPinned), isNotEmpty, reason: 'chuyến thử cần ít nhất một hoạt động cố định');

        // Đăng ký dọn trước khi `PUT`: ca thử hỏng giữa chừng vẫn trả lịch về như đầu.
        addTearDown(() async {
          final latest = (await repo.load(_editTripId) as Ok<Itinerary>).value;
          final draft = ItinerarySaveDraft.from(latest);
          final cleaned = ItinerarySaveDraft(
            version: draft.version,
            days: [
              for (final day in draft.days)
                DraftDay(
                  date: day.date,
                  activities: [
                    for (final a in day.activities)
                      if (old.containsKey(a.id)) a,
                  ],
                ),
            ],
          );
          final restored = (await repo.saveActivities(_editTripId, cleaned) as Ok<Itinerary>).value;
          _expectSame(_activities(restored), old);
          expect(_activities(restored), hasLength(old.length));
        });

        final day = before.days.first;
        final places = (await repo.search(day.destinationId) as Ok<List<ActivityPlace>>).value;
        final added = ItinerarySaveDraft.from(
          before,
        ).add(date: day.date, placeId: places.first.id, startTime: 6 * 60, endTime: 6 * 60 + 30);

        expect(await repo.saveActivities(_editTripId, added), isA<Ok<Itinerary>>());

        final after = _activities((await repo.load(_editTripId) as Ok<Itinerary>).value);
        expect(after, hasLength(old.length + 1));
        _expectSame(after, old);
      });
    },
  );

  group(
    'ghi thử nơi tự nhập trên staging (TASK-033)',
    skip: _baseUrl.isEmpty || _idToken.isEmpty || _editTripId.isEmpty
        ? 'cần API_BASE_URL, STAGING_ID_TOKEN, STAGING_EDIT_TRIP_ID'
        : null,
    () {
      test('TC-26: thêm nơi tự nhập rồi đọc lại thấy; thêm nơi có sẵn sau đó vẫn được', () async {
        final repo = _repo(_idToken);
        final before = (await repo.load(_editTripId) as Ok<Itinerary>).value;
        final old = _activities(before);

        // Dọn trước hết: ca hỏng giữa chừng vẫn trả lịch về như đầu.
        addTearDown(() async {
          final latest = (await repo.load(_editTripId) as Ok<Itinerary>).value;
          final draft = ItinerarySaveDraft.from(latest);
          final cleaned = ItinerarySaveDraft(
            version: draft.version,
            days: [
              for (final day in draft.days)
                DraftDay(
                  date: day.date,
                  activities: [
                    for (final a in day.activities)
                      if (old.containsKey(a.id)) a,
                  ],
                ),
            ],
          );
          expect(await repo.saveActivities(_editTripId, cleaned), isA<Ok<Itinerary>>());
        });

        final day = before.days.first;
        const name = 'Thăm nhà cô Ba (thử)';
        final added = await repo.add(
          _editTripId,
          CustomActivityRequest(
            itineraryVersion: before.version,
            name: name,
            kind: ActivityKind.attraction,
            date: day.date,
            startTime: 6 * 60,
            endTime: 7 * 60,
          ),
          generateUuidV7(),
        );

        final afterAdd = (added as Ok<Itinerary>).value;
        final custom = _activities(afterAdd).values.where((a) => !old.containsKey(a.id)).single;
        expect(custom.place.name, name);
        expect(custom.place.origin, PlaceOrigin.userManual);
        expect(custom.place.id, isNotEmpty);
        final reread = (await repo.load(_editTripId) as Ok<Itinerary>).value;
        expect(_activities(reread).containsKey(custom.id), isTrue);

        final places = (await repo.search(day.destinationId) as Ok<List<ActivityPlace>>).value;
        final withPlace = ItinerarySaveDraft.from(
          reread,
        ).add(date: day.date, placeId: places.first.id, startTime: 8 * 60, endTime: 8 * 60 + 30);
        expect(await repo.saveActivities(_editTripId, withPlace), isA<Ok<Itinerary>>());
      });
    },
  );

  group(
    'sửa lịch trên staging (TASK-120)',
    skip: _baseUrl.isEmpty || _idToken.isEmpty || _editTripId.isEmpty
        ? 'cần API_BASE_URL, STAGING_ID_TOKEN, STAGING_EDIT_TRIP_ID'
        : null,
    () {
      test('TC-14: chồng giờ có cảnh báo, cố định, version cũ bị 409, hoàn tác xoá đưa nơi trở lại', () async {
        final repo = _repo(_idToken);
        final start = (await repo.load(_editTripId) as Ok<Itinerary>).value;
        final original = ItinerarySaveDraft.from(start);
        final day = start.days.firstWhere((d) => d.activities.length >= 2);
        final first = day.activities[0];
        final second = day.activities[1];

        // Ca hỏng giữa chừng vẫn trả giờ và danh sách nơi về như đầu.
        addTearDown(() async {
          final latest = (await repo.load(_editTripId) as Ok<Itinerary>).value;
          if (original.isReflectedIn(latest)) return;
          expect(await repo.saveActivities(_editTripId, original.undoOnto(latest)), isA<Ok<Itinerary>>());
        });

        final overlapped = (await repo.saveActivities(
          _editTripId,
          original.retime(second.id, first.startTime, first.startTime + second.length),
        ) as Ok<Itinerary>).value;
        expect(
          overlapped.find(second.id)!.activity.warnings.map((w) => w.type),
          contains(WarningType.timeOverlap),
        );

        var held = overlapped;
        for (final pinned in [!second.isPinned, second.isPinned]) {
          final edit = await repo.updateActivity(
            _editTripId,
            second.id,
            ActivityPatch(version: held.version, isPinned: pinned),
          );
          final next = (edit as Ok<ItineraryEdit>).value.itinerary;
          expect(next.version, held.version + 1);
          expect(next.find(second.id)!.activity.isPinned, pinned);
          held = next;
        }

        final stale = await repo.saveActivities(_editTripId, original);
        expect((stale as Err).failure, isA<ApiFailure>().having((f) => f.code, 'code', 'ITINERARY_VERSION_CONFLICT'));

        final before = ItinerarySaveDraft.from(held);
        final removed = (await repo.saveActivities(_editTripId, before.remove(second.id)) as Ok<Itinerary>).value;
        expect(removed.find(second.id), isNull);
        final undo = before.undoOnto(removed);
        final restored = (await repo.saveActivities(_editTripId, undo) as Ok<Itinerary>).value;
        expect(undo.isReflectedIn(restored), isTrue);
      });
    },
  );

  group(
    'đổi chỗ ở trên staging (TASK-166)',
    skip: _baseUrl.isEmpty || _idToken.isEmpty || _editTripId.isEmpty
        ? 'cần API_BASE_URL, STAGING_ID_TOKEN, STAGING_EDIT_TRIP_ID'
        : null,
    () {
      test('TC-T166-13: chọn chỗ hạng 2, đọc lại thấy đứng đầu và dùng tính chi phí; hoàn tác về danh sách cũ', () async {
        final repo = _repo(_idToken);
        final start = (await repo.load(_editTripId) as Ok<Itinerary>).value;
        final MapEntry(key: destinationId, value: rooms) = start.lodgingOptions.entries.firstWhere(
          (e) => e.value.length >= 2,
          orElse: () => fail('chuyến thử cần một điểm đến có từ hai chỗ ở gợi ý'),
        );
        final old = [for (final c in rooms) c.id];
        List<String> idsOf(Itinerary itinerary) => [
          for (final c in itinerary.lodgingOptions[destinationId] ?? const []) c.id,
        ];
        final before = ItinerarySaveDraft.from(start).withLodging(destinationId, old);

        // Ca hỏng giữa chừng vẫn trả chỗ ở về như đầu.
        addTearDown(() async {
          final latest = (await repo.load(_editTripId) as Ok<Itinerary>).value;
          if (idsOf(latest).join() == old.join()) return;
          expect(await repo.saveActivities(_editTripId, before.undoOnto(latest)), isA<Ok<Itinerary>>());
        });

        final picked = old[1];
        final saved = (await repo.saveActivities(
          _editTripId,
          before.withLodging(destinationId, swapLodging(rooms, picked)),
        ) as Ok<Itinerary>).value;
        final reread = (await repo.load(_editTripId) as Ok<Itinerary>).value;
        final first = reread.lodgingOptions[destinationId]!.first;
        expect((first.id, first.isUsedForCost), (picked, true));
        _expectSame(_activities(reread), _activities(start));

        expect(await repo.saveActivities(_editTripId, before.undoOnto(saved)), isA<Ok<Itinerary>>());
        final restored = (await repo.load(_editTripId) as Ok<Itinerary>).value;
        expect(idsOf(restored), old);
      });
    },
  );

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

      test('TC-30: Day.legs[] có chặng intracity; số nào có thì không âm', () async {
        final itinerary = ((await _repo(_idToken).load(_tripId)) as Ok<Itinerary>).value;

        final legs = [
          for (final day in itinerary.days)
            for (final leg in day.legs)
              if (leg.scope == LegScope.intracity) leg,
        ];
        expect(legs, isNotEmpty);
        for (final leg in legs) {
          for (final value in [leg.durationMinutes, leg.distanceMeters, leg.costVnd]) {
            expect(value ?? 0, isNonNegative);
          }
        }
      });

      test('TC-T142-12: ảnh bìa đọc được là https có tên máy chủ', () async {
        final itinerary = ((await _repo(_idToken).load(_tripId)) as Ok<Itinerary>).value;

        final places = [for (final a in _activities(itinerary).values) a.place];
        final photos = [for (final p in places) ?p.coverPhotoUrl];
        // Không để `expect` in URL ký khi trượt.
        expect(photos.every((u) => u.scheme == 'https' && u.host.isNotEmpty), isTrue);
        // ignore: avoid_print
        print('Nơi có ảnh bìa: ${photos.length}/${places.length}');
      });
    },
  );
}
