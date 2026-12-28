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
    container = ProviderContainer(
      overrides: [tripShareRepositoryProvider.overrideWithValue(repo)],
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

  group('TC-04b · cờ và đổi phiên', () {
    test('không override thì cờ SHARE_LEVELS_ENABLED tắt', () {
      expect(container.read(shareLevelsEnabledProvider), isFalse);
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
