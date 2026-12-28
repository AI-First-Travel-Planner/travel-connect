// TASK-050 · TC-01 → TC-03: controller đăng, lưu, gỡ bài và Hoàn tác, kiểm `caption` ba trạng thái (§5).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';

class _MockRepo extends Mock implements TripShareRepository {}

const _t = 't1';

typedef _Put = ({ShareLevel level, bool showDates, bool showCost, String caption});

/// `keep` là không gửi khoá, `null` là gửi `null`, còn lại là chữ gửi đi.
String _captionOf(CaptionEdit edit) => switch (edit) {
  CaptionKeep() => 'keep',
  CaptionClear() => 'null',
  CaptionSet(:final text) => 'set:$text',
};

void main() {
  late _MockRepo repo;
  late TripShare server;
  late List<_Put> puts;
  Failure? failure;

  setUpAll(() {
    registerFallbackValue(ShareLevel.private);
    registerFallbackValue(const CaptionKeep());
  });

  setUp(() {
    repo = _MockRepo();
    puts = [];
    failure = null;
    when(() => repo.fetch(_t)).thenAnswer((_) async => Ok(server));
    // Máy chủ giả: áp đúng ba trạng thái của `caption` như `TripShareService`.
    when(
      () => repo.update(
        _t,
        level: any(named: 'level'),
        showDates: any(named: 'showDates'),
        showCost: any(named: 'showCost'),
        caption: any(named: 'caption'),
      ),
    ).thenAnswer((call) async {
      final named = call.namedArguments;
      final edit = named[#caption] as CaptionEdit;
      puts.add((
        level: named[#level] as ShareLevel,
        showDates: named[#showDates] as bool,
        showCost: named[#showCost] as bool,
        caption: _captionOf(edit),
      ));
      if (failure case final f?) return Err(f);
      server = TripShare(
        tripId: _t,
        level: named[#level] as ShareLevel,
        showDates: named[#showDates] as bool,
        showCost: named[#showCost] as bool,
        caption: switch (edit) {
          CaptionKeep() => server.caption,
          CaptionClear() => null,
          CaptionSet(:final text) => text,
        },
      );
      return Ok(server);
    });
  });

  Future<(TripShareController, TripShareState Function())> open({bool enabled = true}) async {
    final container = ProviderContainer(
      overrides: [
        tripShareRepositoryProvider.overrideWithValue(repo),
        shareLevelsEnabledProvider.overrideWithValue(enabled),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    final provider = tripShareControllerProvider(_t);
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    return (container.read(provider.notifier), () => container.read(provider).requireValue);
  }

  group('TC-01 · đăng', () {
    test('cắt khoảng trắng hai đầu lời kể, gửi mức công khai và hai cờ của bản nháp', () async {
      server = const TripShare(tripId: _t, level: ShareLevel.link, showDates: true, showCost: false);
      final (c, state) = await open();

      final r = await c.publish(caption: '  Ăn là chính  ', showDates: false, showCost: true);

      expect(r, isA<Ok<TripShare>>());
      expect(puts, [(level: ShareLevel.public, showDates: false, showCost: true, caption: 'set:Ăn là chính')]);
      expect(state().share.level, ShareLevel.public);
      expect(state().showCost, isTrue);
    });

    for (final blank in ['', '   ']) {
      test('lời kể "$blank" gửi null', () async {
        server = const TripShare(tripId: _t, level: ShareLevel.link, showDates: false, showCost: false);
        final (c, _) = await open();

        await c.publish(caption: blank, showDates: false, showCost: false);

        expect(puts.single.caption, 'null');
      });
    }

    test('lỗi: giữ mức và hai cờ máy chủ đã xác nhận', () async {
      server = const TripShare(tripId: _t, level: ShareLevel.link, showDates: false, showCost: false);
      failure = const ServerFailure();
      final (c, state) = await open();

      final r = await c.publish(caption: 'A', showDates: true, showCost: true);

      expect(r, isA<Err<TripShare>>());
      expect(state().share.level, ShareLevel.link);
      expect(state().showDates, isFalse);
      expect(state().writing, isFalse);
    });

    test('cờ mức chia sẻ tắt: không gửi gì', () async {
      server = const TripShare(tripId: _t, level: ShareLevel.link, showDates: false, showCost: false);
      final (c, _) = await open(enabled: false);

      expect(await c.publish(caption: 'A', showDates: false, showCost: false), isNull);
      expect(puts, isEmpty);
    });
  });

  test('TC-02 · gỡ bài rồi Hoàn tác: cả hai lần không gửi khoá caption, lời kể còn', () async {
    server = const TripShare(
      tripId: _t,
      level: ShareLevel.public,
      showDates: true,
      showCost: false,
      caption: 'Đi biển',
    );
    final (c, state) = await open();
    final before = state().share;

    await c.setLevel(ShareLevel.link);
    await c.restore(before);

    expect(puts, [
      (level: ShareLevel.link, showDates: true, showCost: false, caption: 'keep'),
      (level: ShareLevel.public, showDates: true, showCost: false, caption: 'keep'),
    ]);
    expect(state().share.caption, 'Đi biển');
  });

  group('TC-03 · Hoàn tác đăng, sửa', () {
    test('sửa "A" thành "B" rồi Hoàn tác: gửi lại "A" và hai cờ cũ', () async {
      server = const TripShare(tripId: _t, level: ShareLevel.public, showDates: false, showCost: true, caption: 'A');
      final (c, state) = await open();
      final before = state().share;

      await c.publish(caption: 'B', showDates: true, showCost: false);
      await c.restorePost(before);

      expect(puts, [
        (level: ShareLevel.public, showDates: true, showCost: false, caption: 'set:B'),
        (level: ShareLevel.public, showDates: false, showCost: true, caption: 'set:A'),
      ]);
    });

    test('đăng từ Riêng tư, trước đó chưa có lời kể: Hoàn tác về riêng tư, caption null', () async {
      server = const TripShare(tripId: _t, level: ShareLevel.private, showDates: false, showCost: false);
      final (c, state) = await open();
      final before = state().share;

      await c.publish(caption: 'B', showDates: false, showCost: false);
      await c.restorePost(before);

      expect(puts.last, (level: ShareLevel.private, showDates: false, showCost: false, caption: 'null'));
      expect(state().share.caption, isNull);
    });
  });
}
