// TASK-120 · TC-13: một đường ghi lịch thật, lần đọc về muộn không đè lịch mới; bản hoàn tác (FR-T120-5).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';
import 'package:travel_connect/features/itinerary/state/activity_detail_controller.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';

import '../../../support/fake_server_itinerary.dart';

const _trip = 'trip-1';

Future<(ProviderContainer, SavedItineraryController)> _open(FakeServerItinerary server) async {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      itineraryRepositoryProvider.overrideWithValue(server),
      itinerarySaveRepositoryProvider.overrideWithValue(server),
    ],
  );
  addTearDown(container.dispose);
  container.listen(savedItineraryProvider(_trip), (_, _) {});
  await container.read(savedItineraryProvider(_trip).future);
  return (container, container.read(savedItineraryProvider(_trip).notifier));
}

ItinerarySaveDraft _late(Itinerary it) => ItinerarySaveDraft.from(it).retime('b', 900, 960);

void main() {
  test('TC-13 (a): reload() về muộn với version cũ hơn lần vừa lưu → giữ lịch mới', () async {
    final server = FakeServerItinerary(serverItinerary());
    final (container, saved) = await _open(server);
    final old = server.current;
    final slow = Completer<Result<Itinerary>>();
    server.loadReplies.add(() => slow.future);

    final reading = saved.reload();
    await saved.save(_late(old));
    slow.complete(Ok(old));
    await reading;

    final held = container.read(savedItineraryProvider(_trip)).requireValue;
    expect(held.version, 6);
    expect(held.find('b')!.activity.startTime, 900);
  });

  test('reload() không có lần lưu xen giữa thì nhận lịch máy chủ trả, kể cả version nhỏ hơn (lịch dựng lại)', () async {
    final server = FakeServerItinerary(serverItinerary());
    final (container, saved) = await _open(server);
    server.current = server.current.copyWith(version: 1);

    await saved.reload();

    expect(container.read(savedItineraryProvider(_trip)).requireValue.version, 1);
  });

  test('TC-13 (b), (c): đang lưu dở thì save() và setPinned() trả null, không gửi thêm', () async {
    final server = FakeServerItinerary(serverItinerary())..gate = Completer<void>();
    final (_, saved) = await _open(server);

    final first = saved.save(_late(server.current));
    expect(await saved.save(_late(server.current)), isNull);
    expect(await saved.setPinned('b', true, 5), isNull);
    server.gate!.complete();

    expect(await first, isA<Ok<Itinerary>>());
    expect(server.puts, hasLength(1));
    expect(server.pins, isEmpty);
  });

  test('setPinned: PATCH đúng version, state là lịch phản hồi', () async {
    final server = FakeServerItinerary(serverItinerary());
    final (container, saved) = await _open(server);

    await saved.setPinned('b', true, 5);

    expect(server.pins, [(activityId: 'b', isPinned: true, version: 5)]);
    expect(container.read(savedItineraryProvider(_trip)).requireValue.find('b')!.activity.isPinned, isTrue);
  });

  group('bản hoàn tác', () {
    /// Lưu một lần đổi giờ và ghi bản hoàn tác của nó.
    Future<(ItineraryEditor, String, ProviderContainer, SavedItineraryController)> edited(FakeServerItinerary server) async {
      final (container, saved) = await _open(server);
      final before = ItinerarySaveDraft.from(server.current);
      final after = (await saved.save(before.retime('b', 900, 960)) as Ok<Itinerary>).value;
      final editor = container.read(itineraryEditorProvider(_trip).notifier);
      final token = editor.record(kind: UndoKind.put, before: before, after: after, activityId: 'b');
      return (editor, token, container, saved);
    }

    test('TC-10 (d): đã có lần lưu khác, kể cả lần không đi qua RD-57 → không gửi gì', () async {
      final server = FakeServerItinerary(serverItinerary());
      final (editor, token, container, saved) = await edited(server);
      await saved.save(ItinerarySaveDraft.from(server.current).retime('a', 480, 600));

      expect(await editor.undo(token, serverBacked: true), isNull);
      expect(server.puts, hasLength(2));
      expect(container.read(itineraryEditorProvider(_trip)), isNull);
    });

    test('TC-10 (e): quá 5 giây → không gửi gì', () async {
      final server = FakeServerItinerary(serverItinerary());
      final (editor, token, container, _) = await edited(server);
      editor.now = () => DateTime.now().add(activityUndoDuration);

      expect(await editor.undo(token, serverBacked: true), isNull);
      expect(server.puts, hasLength(1));
      expect(container.read(itineraryEditorProvider(_trip)), isNull);
    });

    test('đang lưu dở → null và giữ bản hoàn tác; lưu xong thì hoàn tác được một lần', () async {
      final server = FakeServerItinerary(serverItinerary());
      final (editor, token, container, saved) = await edited(server);
      server
        ..gate = Completer<void>()
        ..failures.add(const ServerFailure());
      final other = saved.setPinned('a', true, 6);

      expect(await editor.undo(token, serverBacked: true), isNull);
      expect(container.read(itineraryEditorProvider(_trip)), isNotNull);
      server.gate!.complete();
      server.gate = null;
      await other;

      final undone = await editor.undo(token, serverBacked: true);
      expect((undone! as Ok<ItineraryEdit>).value.itinerary.find('b')!.activity.startTime, 780);
      expect(undone.value.undoToken, isNull);
      expect(server.puts.last.version, 6);
      expect(await editor.undo(token, serverBacked: true), isNull, reason: 'mỗi token một lần');
    });

    test('RD-63 đã đóng: hoàn tác vẫn gửi', () async {
      final server = FakeServerItinerary(serverItinerary());
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          itineraryRepositoryProvider.overrideWithValue(server),
          itinerarySaveRepositoryProvider.overrideWithValue(server),
        ],
      );
      addTearDown(container.dispose);
      final screen = container.listen(savedItineraryProvider(_trip), (_, _) {});
      await container.read(savedItineraryProvider(_trip).future);
      final before = ItinerarySaveDraft.from(server.current);
      final saved = container.read(savedItineraryProvider(_trip).notifier);
      final after = (await saved.save(before.remove('a')) as Ok<Itinerary>).value;
      final editor = container.read(itineraryEditorProvider(_trip).notifier);
      final token = editor.record(kind: UndoKind.put, before: before, after: after, activityId: 'a');
      screen.close();
      await container.pump();

      expect(await editor.undo(token, serverBacked: true), isA<Ok<ItineraryEdit>>());
      expect(server.current.days.first.activities.map((a) => a.place.name), ['Bảo tàng', 'Chợ Hàn']);
    });
  });
}
