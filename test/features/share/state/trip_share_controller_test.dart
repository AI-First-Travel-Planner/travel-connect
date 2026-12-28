// TASK-049 · TC-04, TC-04b: controller chia sẻ chuyến (Hoàn tác, gạt công tắc liên tiếp, đổi link, đổi phiên, cờ).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';

class _MockRepo extends Mock implements TripShareRepository {}

const _t = 't1';

TripShare _share({ShareLevel level = ShareLevel.private, bool showDates = false, bool showCost = false, String? link}) =>
    TripShare(
      tripId: _t,
      level: level,
      linkUrl: link ?? (level == ShareLevel.private ? null : 'https://x.test/s/a'),
      showDates: showDates,
      showCost: showCost,
    );

void main() {
  late _MockRepo repo;
  late ProviderContainer container;

  setUpAll(() => registerFallbackValue(ShareLevel.private));

  setUp(() {
    repo = _MockRepo();
    // Controller tự chặn mức link/public khi cờ tắt; các ca ghi chạy với cờ bật như bản dev, staging.
    container = ProviderContainer(
      overrides: [tripShareRepositoryProvider.overrideWithValue(repo), shareLevelsEnabledProvider.overrideWithValue(true)],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
  });

  Future<TripShareController> open() async {
    container.listen(tripShareControllerProvider(_t), (_, _) {});
    await container.read(tripShareControllerProvider(_t).future);
    return container.read(tripShareControllerProvider(_t).notifier);
  }

  TripShareState state() => container.read(tripShareControllerProvider(_t)).requireValue;

  group('TC-04 · ghi', () {
    test('đổi mức thành công rồi Hoàn tác: PUT lại mức và hai cờ cũ', () async {
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(_share(showCost: true)));
      when(
        () => repo.update(_t, level: ShareLevel.link, showDates: false, showCost: true),
      ).thenAnswer((_) async => Ok(_share(level: ShareLevel.link, showCost: true)));
      when(
        () => repo.update(_t, level: ShareLevel.private, showDates: false, showCost: true),
      ).thenAnswer((_) async => Ok(_share(showCost: true)));
      final c = await open();
      final before = state().share;

      final r = await c.setLevel(ShareLevel.link);
      expect(r, isA<Ok<TripShare>>());
      expect(state().share.level, ShareLevel.link);

      await c.restore(before);

      verifyInOrder([
        () => repo.update(_t, level: ShareLevel.link, showDates: false, showCost: true),
        () => repo.update(_t, level: ShareLevel.private, showDates: false, showCost: true),
      ]);
      expect(state().share.level, ShareLevel.private);
    });

    test('gạt ba lần khi máy chủ trả chậm: một PUT một lúc, PUT cuối mang vị trí cuối', () async {
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(_share(level: ShareLevel.link)));
      final pending = <Completer<Result<TripShare>>>[];
      final sent = <({bool dates, bool cost})>[];
      var running = 0;
      var maxRunning = 0;
      when(
        () => repo.update(
          _t,
          level: any(named: 'level'),
          showDates: any(named: 'showDates'),
          showCost: any(named: 'showCost'),
        ),
      ).thenAnswer((inv) {
        final dates = inv.namedArguments[#showDates] as bool;
        final cost = inv.namedArguments[#showCost] as bool;
        sent.add((dates: dates, cost: cost));
        running++;
        maxRunning = running > maxRunning ? running : maxRunning;
        final done = Completer<Result<TripShare>>();
        pending.add(done);
        return done.future.whenComplete(() => running--);
      });
      final c = await open();

      final first = c.setShowDates(true);
      unawaited(c.setShowCost(true));
      unawaited(c.setShowDates(false));
      expect(state().showDates, isFalse);
      expect(state().showCost, isTrue);
      expect(pending, hasLength(1));

      pending[0].complete(Ok(_share(level: ShareLevel.link, showDates: true)));
      await pumpEventQueue();
      expect(pending, hasLength(2));
      pending[1].complete(Ok(_share(level: ShareLevel.link, showCost: true)));
      expect(await first, isNull);

      expect(maxRunning, 1);
      expect(sent, [(dates: true, cost: false), (dates: false, cost: true)]);
      expect(state().share.showDates, isFalse);
      expect(state().share.showCost, isTrue);
    });

    test('ghi lỗi giữ mức và công tắc như trước', () async {
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(_share(level: ShareLevel.link)));
      when(
        () => repo.update(
          _t,
          level: any(named: 'level'),
          showDates: any(named: 'showDates'),
          showCost: any(named: 'showCost'),
        ),
      ).thenAnswer((_) async => const Err(OfflineFailure()));
      final c = await open();

      expect(await c.setShowDates(true), isA<OfflineFailure>());
      expect(state().showDates, isFalse);
      expect(state().share.showDates, isFalse);

      expect(await c.setLevel(ShareLevel.private), isA<Err<TripShare>>());
      expect(state().share.level, ShareLevel.link);
      expect(state().writing, isFalse);
    });

    test('409 COMMUNITY_TRIP_NOT_SHAREABLE: đánh dấu chưa chia sẻ được, giữ Riêng tư', () async {
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(_share()));
      when(
        () => repo.update(_t, level: ShareLevel.link, showDates: false, showCost: false),
      ).thenAnswer((_) async => const Err(ApiFailure(code: 'COMMUNITY_TRIP_NOT_SHAREABLE')));
      final c = await open();

      await c.setLevel(ShareLevel.link);

      expect(state().notShareable, isTrue);
      expect(state().share.level, ShareLevel.private);
    });

    test('đổi link lỗi mạng rồi thử lại: cùng key; thành công rồi bấm lần sau: key mới', () async {
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(_share(level: ShareLevel.link)));
      final keys = <String>[];
      var fail = true;
      when(() => repo.rotateLink(_t, idempotencyKey: any(named: 'idempotencyKey'))).thenAnswer((inv) async {
        keys.add(inv.namedArguments[#idempotencyKey] as String);
        return fail ? const Err(NetworkFailure()) : Ok(_share(level: ShareLevel.link, link: 'https://x.test/s/b'));
      });
      final c = await open();

      await c.rotateLink();
      fail = false;
      await c.rotateLink();
      await c.rotateLink();

      expect(keys, hasLength(3));
      expect(keys[0], keys[1]);
      expect(keys[2], isNot(keys[1]));
      expect(state().share.linkUrl, 'https://x.test/s/b');
    });

    test('409 COMMUNITY_SHARE_PRIVATE khi đổi link: đọc lại trạng thái', () async {
      var level = ShareLevel.link;
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(_share(level: level)));
      when(
        () => repo.rotateLink(_t, idempotencyKey: any(named: 'idempotencyKey')),
      ).thenAnswer((_) async => const Err(ApiFailure(code: 'COMMUNITY_SHARE_PRIVATE')));
      final c = await open();

      level = ShareLevel.private;
      await c.rotateLink();
      await container.read(tripShareControllerProvider(_t).future);

      verify(() => repo.fetch(_t)).called(2);
      expect(state().share.level, ShareLevel.private);
    });
  });

  group('TC-04 · gạt công tắc trong lúc đổi mức, đổi link', () {
    test('gạt khi đang đổi link: đổi link xong thì PUT mang vị trí cuối', () async {
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(_share(level: ShareLevel.link, showDates: true)));
      final rotation = Completer<Result<TripShare>>();
      when(() => repo.rotateLink(_t, idempotencyKey: any(named: 'idempotencyKey'))).thenAnswer((_) => rotation.future);
      when(
        () => repo.update(_t, level: ShareLevel.link, showDates: false, showCost: false),
      ).thenAnswer((_) async => Ok(_share(level: ShareLevel.link, link: 'https://x.test/s/b')));
      final c = await open();

      final rotating = c.rotateLink();
      final queued = c.setShowDates(false);
      rotation.complete(Ok(_share(level: ShareLevel.link, showDates: true, link: 'https://x.test/s/b')));
      await rotating;

      expect(await queued, isNull);
      verify(() => repo.update(_t, level: ShareLevel.link, showDates: false, showCost: false)).called(1);
      expect(state().share.showDates, isFalse);
      expect(state().showDates, isFalse);
      expect(state().writing, isFalse);
    });

    test('gạt khi đang đổi link, PUT sau đó lỗi: công tắc về vị trí máy chủ, lần gạt nhận lỗi', () async {
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(_share(level: ShareLevel.link, showDates: true)));
      final rotation = Completer<Result<TripShare>>();
      when(() => repo.rotateLink(_t, idempotencyKey: any(named: 'idempotencyKey'))).thenAnswer((_) => rotation.future);
      when(
        () => repo.update(_t, level: ShareLevel.link, showDates: false, showCost: false),
      ).thenAnswer((_) async => const Err(OfflineFailure()));
      final c = await open();

      final rotating = c.rotateLink();
      final queued = c.setShowDates(false);
      rotation.complete(Ok(_share(level: ShareLevel.link, showDates: true, link: 'https://x.test/s/b')));
      await rotating;

      expect(await queued, isA<OfflineFailure>());
      expect(state().showDates, isTrue);
      expect(state().share.showDates, isTrue);
    });

    test('gạt khi đang đổi mức, đổi mức lỗi: lần gạt nhận lỗi, không PUT thêm', () async {
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(_share()));
      final write = Completer<Result<TripShare>>();
      when(
        () => repo.update(_t, level: ShareLevel.link, showDates: false, showCost: false),
      ).thenAnswer((_) => write.future);
      final c = await open();

      final picking = c.setLevel(ShareLevel.link);
      final queued = c.setShowCost(true);
      write.complete(const Err(NetworkFailure()));
      await picking;

      expect(await queued, isA<NetworkFailure>());
      expect(state().showCost, isFalse);
      verify(
        () => repo.update(
          _t,
          level: any(named: 'level'),
          showDates: any(named: 'showDates'),
          showCost: any(named: 'showCost'),
        ),
      ).called(1);
    });

    test('gạt khi đang đổi mức, đổi mức thành công: lần gạt nhận null, PUT mang vị trí cuối', () async {
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(_share()));
      final write = Completer<Result<TripShare>>();
      when(
        () => repo.update(_t, level: ShareLevel.link, showDates: false, showCost: false),
      ).thenAnswer((_) => write.future);
      when(
        () => repo.update(_t, level: ShareLevel.link, showDates: false, showCost: true),
      ).thenAnswer((_) async => Ok(_share(level: ShareLevel.link, showCost: true)));
      final c = await open();

      final picking = c.setLevel(ShareLevel.link);
      final queued = c.setShowCost(true);
      write.complete(Ok(_share(level: ShareLevel.link)));
      await picking;

      expect(await queued, isNull);
      verify(() => repo.update(_t, level: ShareLevel.link, showDates: false, showCost: true)).called(1);
      expect(state().share.showCost, isTrue);
      expect(state().writing, isFalse);
    });

    test('gạt khi đang đổi link, máy chủ báo COMMUNITY_SHARE_PRIVATE: lần gạt nhận đúng lỗi đó, không PUT', () async {
      var fetches = 0;
      when(() => repo.fetch(_t)).thenAnswer(
        (_) async => Ok(fetches++ == 0 ? _share(level: ShareLevel.link, showDates: true) : _share()),
      );
      final rotation = Completer<Result<TripShare>>();
      when(() => repo.rotateLink(_t, idempotencyKey: any(named: 'idempotencyKey'))).thenAnswer((_) => rotation.future);
      final c = await open();

      final rotating = c.rotateLink();
      final queued = c.setShowDates(false);
      rotation.complete(const Err(ApiFailure(code: 'COMMUNITY_SHARE_PRIVATE')));
      await rotating;

      expect(await queued, isA<ApiFailure>().having((f) => f.code, 'code', 'COMMUNITY_SHARE_PRIVATE'));
      verifyNever(
        () => repo.update(
          _t,
          level: any(named: 'level'),
          showDates: any(named: 'showDates'),
          showCost: any(named: 'showCost'),
        ),
      );
    });
  });

  group('TC-04 · Idempotency-Key đổi link', () {
    test('lỗi mạng rồi đổi mức: lần đổi link sau dùng key mới', () async {
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(_share(level: ShareLevel.link)));
      final keys = <String>[];
      when(() => repo.rotateLink(_t, idempotencyKey: any(named: 'idempotencyKey'))).thenAnswer((inv) async {
        keys.add(inv.namedArguments[#idempotencyKey] as String);
        return const Err(NetworkFailure());
      });
      when(
        () => repo.update(_t, level: ShareLevel.private, showDates: false, showCost: false),
      ).thenAnswer((_) async => Ok(_share()));
      when(
        () => repo.update(_t, level: ShareLevel.link, showDates: false, showCost: false),
      ).thenAnswer((_) async => Ok(_share(level: ShareLevel.link, link: 'https://x.test/s/c')));
      final c = await open();

      await c.rotateLink();
      await c.setLevel(ShareLevel.private);
      await c.setLevel(ShareLevel.link);
      await c.rotateLink();

      expect(keys, hasLength(2));
      expect(keys[1], isNot(keys[0]));
    });

    test('COMMON_IDEMPOTENCY_IN_PROGRESS, 5xx: bấm lại giữ key; lỗi khác: key mới', () async {
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(_share(level: ShareLevel.link)));
      final keys = <String>[];
      final answers = <Result<TripShare>>[
        const Err(ApiFailure(code: 'COMMON_IDEMPOTENCY_IN_PROGRESS')),
        const Err(ServerFailure()),
        const Err(ApiFailure(code: 'COMMON_IDEMPOTENCY_KEY_MISMATCH')),
        Ok(_share(level: ShareLevel.link, link: 'https://x.test/s/d')),
      ];
      when(() => repo.rotateLink(_t, idempotencyKey: any(named: 'idempotencyKey'))).thenAnswer((inv) async {
        keys.add(inv.namedArguments[#idempotencyKey] as String);
        return answers.removeAt(0);
      });
      final c = await open();

      for (var i = 0; i < 4; i++) {
        await c.rotateLink();
      }

      expect(keys[1], keys[0]);
      expect(keys[2], keys[0]);
      expect(keys[3], isNot(keys[2]));
    });
  });

  group('TC-04b · cờ và đổi phiên', () {
    test('không override thì cờ SHARE_LEVELS_ENABLED tắt', () {
      final plain = ProviderContainer(overrides: [tripShareRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(plain.dispose);
      expect(plain.read(shareLevelsEnabledProvider), isFalse);
    });

    test('cờ tắt: controller không gửi mức link, public; vẫn cho về Riêng tư', () async {
      final off = ProviderContainer(
        overrides: [tripShareRepositoryProvider.overrideWithValue(repo), shareLevelsEnabledProvider.overrideWithValue(false)],
        retry: (_, _) => null,
      );
      addTearDown(off.dispose);
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(_share(level: ShareLevel.link)));
      when(
        () => repo.update(_t, level: ShareLevel.private, showDates: false, showCost: false),
      ).thenAnswer((_) async => Ok(_share()));
      off.listen(tripShareControllerProvider(_t), (_, _) {});
      await off.read(tripShareControllerProvider(_t).future);
      final c = off.read(tripShareControllerProvider(_t).notifier);

      expect(await c.setLevel(ShareLevel.public), isNull);
      expect(await c.restore(_share(level: ShareLevel.link)), isNull);
      expect(await c.setLevel(ShareLevel.private), isA<Ok<TripShare>>());

      verifyNever(() => repo.update(_t, level: ShareLevel.public, showDates: any(named: 'showDates'), showCost: any(named: 'showCost')));
      verifyNever(() => repo.update(_t, level: ShareLevel.link, showDates: any(named: 'showDates'), showCost: any(named: 'showCost')));
    });

    test('đóng rồi mở lại: gọi fetch lần hai, không giữ link của lần trước', () async {
      var answer = _share(level: ShareLevel.link, link: 'https://x.test/s/old');
      when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(answer));

      final sub = container.listen(tripShareControllerProvider(_t), (_, _) {});
      await container.read(tripShareControllerProvider(_t).future);
      sub.close();
      await container.pump();

      answer = _share();
      container.listen(tripShareControllerProvider(_t), (_, _) {});
      await container.read(tripShareControllerProvider(_t).future);

      verify(() => repo.fetch(_t)).called(2);
      expect(state().share.level, ShareLevel.private);
      expect(state().share.linkUrl, isNull);
    });
  });
}
