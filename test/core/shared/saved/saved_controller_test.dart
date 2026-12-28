// TASK-148 · TC-T148-2, 20, 24 và FR-T148-1, 3: danh sách nơi đã lưu dùng chung, lịch trình đã lưu theo trang.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/saved/domain/saved_models.dart';
import 'package:travel_connect/core/shared/saved/state/saved_controller.dart';

import '../../../support/fake_saved_repository.dart';

ProviderContainer _container(FakeSavedRepository repo) {
  final container = ProviderContainer(
    overrides: [savedRepositoryProvider.overrideWithValue(repo)],
    retry: (_, _) => null,
  );
  addTearDown(container.dispose);
  return container;
}

const _notFound = ApiFailure(code: 'COMMUNITY_PLACE_NOT_FOUND', messageVi: 'Không tìm thấy địa điểm.');

void main() {
  group('nơi đã lưu', () {
    test('TC-T148-2 · total 60: lật hai trang offset 0 rồi 50, đủ 60 nơi', () async {
      final repo = FakeSavedRepository(places: [
        for (var i = 0; i < 60; i++) savedPlace('p$i', savedAt: DateTime.utc(2026, 12, 1).add(Duration(hours: i))),
      ]);
      final container = _container(repo);

      final saved = await container.read(savedPlacesProvider.future);

      expect(repo.calls, ['places:0', 'places:50']);
      expect(saved.items, hasLength(60));
    });

    test('trang về rỗng trước khi đủ total thì dừng', () async {
      final repo = _ShortRepository();
      final container = _container(repo);

      final saved = await container.read(savedPlacesProvider.future);

      expect(repo.calls, ['places:0', 'places:50']);
      expect(saved.items, hasLength(50));
    });

    test('lưu gần nhất trước', () async {
      final repo = FakeSavedRepository(places: [
        savedPlace('cu', savedAt: DateTime.utc(2026, 12, 1)),
        savedPlace('moi', savedAt: DateTime.utc(2026, 12, 9)),
      ]);
      final container = _container(repo);

      final saved = await container.read(savedPlacesProvider.future);

      expect([for (final p in saved.items) p.id], ['moi', 'cu']);
    });

    test('TC-T148-20 · lưu rồi đọc lại trong phiên: nơi có ngay, không gọi GET thêm', () async {
      final repo = FakeSavedRepository(catalog: {'p1': savedPlace('p1', name: 'Chợ Hàn')});
      final container = _container(repo);
      await container.read(savedPlacesProvider.future);

      final failure = await container.read(savedPlacesProvider.notifier).save(savedPlace('p1', name: 'Chợ Hàn'), note: 'Ai giới thiệu');

      expect(failure, isNull);
      final saved = container.read(savedPlacesProvider).requireValue;
      expect(saved.of('p1')?.note, 'Ai giới thiệu');
      expect(repo.calls.where((c) => c.startsWith('places:')), ['places:0']);
    });

    test('lưu: có ngay trên màn trong lúc chờ, khoá nơi đó; xong thì mở khoá', () async {
      final repo = FakeSavedRepository()..gate = Completer<void>();
      final container = _container(repo);
      await container.read(savedPlacesProvider.future);
      final notifier = container.read(savedPlacesProvider.notifier);

      final pending = notifier.save(savedPlace('p1'), note: '  Đi sớm  ');
      final during = container.read(savedPlacesProvider).requireValue;
      expect(during.of('p1')?.note, 'Đi sớm');
      expect(during.isBusy('p1'), isTrue);

      repo.gate!.complete();
      await pending;
      expect(container.read(savedPlacesProvider).requireValue.isBusy('p1'), isFalse);
      expect(repo.calls.last, 'put:p1:Đi sớm');
    });

    test('ghi chú chỉ có khoảng trắng thì không gửi ghi chú', () async {
      final repo = FakeSavedRepository();
      final container = _container(repo);
      await container.read(savedPlacesProvider.future);

      await container.read(savedPlacesProvider.notifier).save(savedPlace('p1'), note: '   ');

      expect(repo.calls.last, 'put:p1:');
      expect(container.read(savedPlacesProvider).requireValue.of('p1')?.note, isNull);
    });

    test('đang có lệnh cho một nơi thì lệnh thứ hai bị bỏ qua', () async {
      final repo = FakeSavedRepository()..gate = Completer<void>();
      final container = _container(repo);
      await container.read(savedPlacesProvider.future);
      final notifier = container.read(savedPlacesProvider.notifier);

      final first = notifier.save(savedPlace('p1'));
      await notifier.remove('p1');
      repo.gate!.complete();
      await first;

      expect(repo.calls.where((c) => !c.startsWith('places:')), ['put:p1:']);
      expect(container.read(savedPlacesProvider).requireValue.of('p1'), isNotNull);
    });

    test('lưu lỗi mạng: trả lại như trước, trả Failure', () async {
      final repo = FakeSavedRepository()..saveFailure = const NetworkFailure();
      final container = _container(repo);
      await container.read(savedPlacesProvider.future);

      final failure = await container.read(savedPlacesProvider.notifier).save(savedPlace('p1'), note: 'A');

      expect(failure, isA<NetworkFailure>());
      expect(container.read(savedPlacesProvider).requireValue.of('p1'), isNull);
    });

    test('sửa ghi chú lỗi: ghi chú cũ trở lại', () async {
      final repo = FakeSavedRepository(places: [savedPlace('p1', note: 'A')])..saveFailure = const NetworkFailure();
      final container = _container(repo);
      await container.read(savedPlacesProvider.future);

      await container.read(savedPlacesProvider.notifier).save(savedPlace('p1'), note: 'B');

      expect(container.read(savedPlacesProvider).requireValue.of('p1')?.note, 'A');
    });

    test('TC-T148-25 · lưu gặp 404 COMMUNITY_PLACE_NOT_FOUND: nơi không có trong danh sách', () async {
      final repo = FakeSavedRepository(places: [savedPlace('p1', note: 'A')])..saveFailure = _notFound;
      final container = _container(repo);
      await container.read(savedPlacesProvider.future);

      final failure = await container.read(savedPlacesProvider.notifier).save(savedPlace('p1'), note: 'B');

      expect((failure as ApiFailure).code, 'COMMUNITY_PLACE_NOT_FOUND');
      expect(container.read(savedPlacesProvider).requireValue.of('p1'), isNull);
    });

    test('bỏ lưu: mất ngay, lỗi thì trở lại với ghi chú cũ', () async {
      final repo = FakeSavedRepository(places: [savedPlace('p1', note: 'A')])
        ..gate = Completer<void>()
        ..removeFailure = const NetworkFailure();
      final container = _container(repo);
      await container.read(savedPlacesProvider.future);

      final pending = container.read(savedPlacesProvider.notifier).remove('p1');
      expect(container.read(savedPlacesProvider).requireValue.of('p1'), isNull);
      repo.gate!.complete();

      expect(await pending, isA<NetworkFailure>());
      expect(container.read(savedPlacesProvider).requireValue.of('p1')?.note, 'A');
    });

    test('bỏ lưu gặp 404: nơi vẫn ra khỏi danh sách', () async {
      final repo = FakeSavedRepository(places: [savedPlace('p1')])..removeFailure = _notFound;
      final container = _container(repo);
      await container.read(savedPlacesProvider.future);

      await container.read(savedPlacesProvider.notifier).remove('p1');

      expect(container.read(savedPlacesProvider).requireValue.of('p1'), isNull);
    });

    test('đổi tài khoản thì bỏ hết và tải lại', () async {
      final repo = FakeSavedRepository(places: [savedPlace('p1')]);
      final container = _container(repo);
      await container.read(savedPlacesProvider.future);
      repo.places.clear();

      container.invalidate(communitySessionProvider);
      final saved = await container.read(savedPlacesProvider.future);

      expect(saved.items, isEmpty);
      expect(repo.calls, ['places:0', 'places:0']);
    });

    test('kết quả lưu của tài khoản trước không ghi vào tài khoản mới', () async {
      final repo = FakeSavedRepository()..gate = Completer<void>();
      final container = _container(repo);
      await container.read(savedPlacesProvider.future);

      final pending = container.read(savedPlacesProvider.notifier).save(savedPlace('p1'));
      container.invalidate(communitySessionProvider);
      await container.read(savedPlacesProvider.future);
      repo.places.clear();
      repo.gate!.complete();
      await pending;

      expect(container.read(savedPlacesProvider).requireValue.of('p1'), isNull);
    });
  });

  group('lịch trình đã lưu', () {
    test('trang đầu 20 mục, kèm total', () async {
      final repo = FakeSavedRepository(trips: [for (var i = 0; i < 25; i++) savedTrip('t$i')]);
      final container = _container(repo);
      final sub = container.listen(savedTripsProvider, (_, _) {});
      addTearDown(sub.close);

      final trips = await container.read(savedTripsProvider.future);

      expect(repo.calls, ['trips:0']);
      expect(trips.items, hasLength(20));
      expect(trips.total, 25);
      expect(trips.hasMore, isTrue);
    });

    test('TC-T148-24 · trang sau lỗi mạng: giữ 20 mục, có lỗi; thử lại thì đủ 25', () async {
      final repo = FakeSavedRepository(trips: [for (var i = 0; i < 25; i++) savedTrip('t$i')]);
      final container = _container(repo);
      final sub = container.listen(savedTripsProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(savedTripsProvider.future);
      final notifier = container.read(savedTripsProvider.notifier);

      repo.tripsFailure = const OfflineFailure();
      await notifier.loadMore();
      final failed = container.read(savedTripsProvider).requireValue;
      expect(failed.items, hasLength(20));
      expect(failed.moreFailure, isA<OfflineFailure>());

      await notifier.loadMore();
      final done = container.read(savedTripsProvider).requireValue;
      expect(done.items, hasLength(25));
      expect(done.moreFailure, isNull);
      expect(done.hasMore, isFalse);
      expect(repo.calls, ['trips:0', 'trips:20', 'trips:20']);
    });

    test('đã đủ total thì không tải thêm', () async {
      final repo = FakeSavedRepository(trips: [savedTrip('t1')]);
      final container = _container(repo);
      final sub = container.listen(savedTripsProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(savedTripsProvider.future);

      await container.read(savedTripsProvider.notifier).loadMore();

      expect(repo.calls, ['trips:0']);
    });
  });
}

/// `total` nói 80 nhưng trang thứ hai về rỗng.
class _ShortRepository extends FakeSavedRepository {
  _ShortRepository()
      : super(places: [
          for (var i = 0; i < 50; i++) savedPlace('p$i', savedAt: DateTime.utc(2026, 12, 1).add(Duration(hours: i))),
        ]);

  @override
  Future<Result<CommunityPage<SavedPlace>>> fetchPlaces({required int limit, required int offset}) async {
    final page = await super.fetchPlaces(limit: limit, offset: offset);
    return switch (page) {
      Ok(:final value) => Ok(CommunityPage(items: value.items, total: 80)),
      Err() => page,
    };
  }
}
