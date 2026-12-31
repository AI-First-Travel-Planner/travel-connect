// TASK-120 · TC-13: một đường ghi lịch thật, lần đọc về muộn không đè lịch mới; bản hoàn tác (FR-T120-5).
// TASK-122 · TC-T122-5 → 8, 19 → 21: áp đề xuất của La Cà qua `ItineraryProposalApplier` (FR-T122-4).
// TASK-208 · TC-T208-19: `currentVersion` của cổng áp đề xuất.
// TASK-124 · TC-T124-8 → 14, 21, 23 → 25: Hoàn tác đề xuất (FR-T124-2, FR-T124-4).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/change_proposal.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';
import 'package:travel_connect/features/itinerary/state/activity_detail_controller.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';

import '../../../support/fake_server_itinerary.dart';

const _trip = 'trip-1';

/// Đồng hồ giả của Hoàn tác đề xuất (TASK-124 FR-T124-4).
class _Clock {
  DateTime now = DateTime(2026, 12, 1, 9);
}

ProviderContainer _container(FakeServerItinerary server, _Clock? clock) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      itineraryRepositoryProvider.overrideWithValue(server),
      itinerarySaveRepositoryProvider.overrideWithValue(server),
      if (clock != null) proposalClockProvider.overrideWithValue(() => clock.now),
    ],
  );
  addTearDown(container.dispose);
  container.listen(savedItineraryProvider(_trip), (_, _) {});
  return container;
}

Future<(ProviderContainer, SavedItineraryController)> _open(FakeServerItinerary server, {_Clock? clock}) async {
  final container = _container(server, clock);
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

  test('TC-13 (b), (c): đang lưu dở thì save(), patchActivity(), swapBackup() trả null, không gửi thêm', () async {
    final server = FakeServerItinerary(serverItinerary())..gate = Completer<void>();
    final (_, saved) = await _open(server);

    final first = saved.save(_late(server.current));
    expect(await saved.save(_late(server.current)), isNull);
    expect(await saved.patchActivity('b', const ActivityPatch(version: 5, isPinned: true)), isNull);
    expect(await saved.swapBackup('b', 5), isNull);
    server.gate!.complete();

    expect(await first, isA<Ok<Itinerary>>());
    expect(server.puts, hasLength(1));
    expect(server.pins, isEmpty);
    expect(server.swaps, isEmpty);
  });

  test('patchActivity: PATCH đúng version, state là lịch phản hồi', () async {
    final server = FakeServerItinerary(serverItinerary());
    final (container, saved) = await _open(server);

    await saved.patchActivity('b', const ActivityPatch(version: 5, isPinned: true));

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
      final other = saved.patchActivity('a', const ActivityPatch(version: 6, isPinned: true));

      expect(await editor.undo(token, serverBacked: true), isNull);
      expect(container.read(itineraryEditorProvider(_trip)), isNotNull);
      server.gate!.complete();
      server.gate = null;
      await other;

      final undone = await editor.undo(token, serverBacked: true) as Ok<ItineraryEdit>;
      expect(undone.value.itinerary.find('b')!.activity.startTime, 780);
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

  group('ItineraryProposalApplier (TASK-122)', () {
    ItineraryProposalApplier applierOf(ProviderContainer container) =>
        ItineraryProposalApplier(() => container.read(savedItineraryProvider(_trip).notifier));

    test('TC-T208-19: currentVersion là version của lịch; đang tải thì null; vừa lưu xong thì version mới', () async {
      final server = FakeServerItinerary(serverItinerary());
      final loading = Completer<Result<Itinerary>>();
      server.loadReplies.add(() => loading.future);
      final container = _container(server, null);
      final applier = applierOf(container);
      expect(applier.currentVersion, isNull);

      loading.complete(Ok(server.current));
      await container.read(savedItineraryProvider(_trip).future);
      expect(applier.currentVersion, 5);

      await container.read(savedItineraryProvider(_trip).notifier).save(_late(server.current));
      expect(applier.currentVersion, 6);
    });

    test('TC-T122-5: 200 → một lần PUT, state là lịch mới, ProposalApplied ở ngày đổi đầu tiên', () async {
      final server = FakeServerItinerary(serverItinerary());
      final (container, _) = await _open(server);

      final result = await applierOf(container).apply(_moveB());

      expect(server.puts, hasLength(1));
      final sent = server.puts.single;
      expect((sent.version, sent.validUntil), (5, _moveB().expiresAt));
      final held = container.read(savedItineraryProvider(_trip)).requireValue;
      expect(held.version, 6);
      expect(held.days[1].activities.single.id, 'b');
      expect(result, isA<ProposalApplied>().having((r) => r.firstChangedDate, 'firstChangedDate', DateTime(2026, 12, 2)));
    });

    test('TC-T122-6: 409 ITINERARY_VERSION_CONFLICT → ProposalConflict, reload() một lần', () async {
      final server = FakeServerItinerary(serverItinerary());
      final (container, _) = await _open(server);
      server.editElsewhere();
      final loads = server.loads;

      final result = await applierOf(container).apply(_moveB());

      expect(result, isA<ProposalConflict>());
      expect(server.loads, loads + 1);
      expect(container.read(savedItineraryProvider(_trip)).requireValue.version, 6, reason: 'RD-63 có bản mới');
    });

    test('TC-T122-7: 409 ITINERARY_PROPOSAL_EXPIRED → ProposalExpired, lịch không đổi', () async {
      final server = FakeServerItinerary(serverItinerary())
        ..failures.add(const ApiFailure(code: 'ITINERARY_PROPOSAL_EXPIRED'));
      final (container, _) = await _open(server);

      final result = await applierOf(container).apply(_moveB());

      expect(result, isA<ProposalExpired>());
      final held = container.read(savedItineraryProvider(_trip)).requireValue;
      expect(held.version, 5);
      expect(held.days[1].activities, isEmpty);
    });

    test('TC-T122-8: đang lưu dở → ProposalBusy, không gửi PUT lần hai', () async {
      final server = FakeServerItinerary(serverItinerary())..gate = Completer<void>();
      final (container, saved) = await _open(server);
      final first = saved.save(_late(server.current));

      final result = await applierOf(container).apply(_moveB());
      server.gate!.complete();
      await first;

      expect(result, isA<ProposalBusy>());
      expect(server.puts, hasLength(1));
    });

    test('lỗi khác (422) → ProposalFailed giữ nguyên Failure', () async {
      const invalid = ApiFailure(code: 'ITINERARY_VALIDATION_FAILED', messageVi: 'Nơi này không xếp được.');
      final server = FakeServerItinerary(serverItinerary())..failures.add(invalid);
      final (container, _) = await _open(server);

      final result = await applierOf(container).apply(_moveB());

      expect(result, isA<ProposalFailed>().having((r) => r.failure, 'failure', invalid));
    });

    test('TC-T122-19: lần 1 mất mạng nhưng đã lưu; lần 2 gặp 409, reload thấy đúng đề xuất → ProposalApplied', () async {
      final server = FakeServerItinerary(serverItinerary())..lateFailures.add(const OfflineFailure());
      final (container, _) = await _open(server);
      final applier = applierOf(container);
      final proposal = _moveB();

      final first = await applier.apply(proposal);
      final loads = server.loads;
      final second = await applier.apply(proposal);

      expect(first, isA<ProposalFailed>().having((r) => r.failure, 'failure', isA<OfflineFailure>()));
      expect(second, isA<ProposalApplied>().having((r) => r.firstChangedDate, 'firstChangedDate', DateTime(2026, 12, 2)));
      expect(server.loads, loads + 1);
    });

    test('TC-T122-20: như 19 nhưng lịch mới khác đề xuất → ProposalConflict', () async {
      final server = FakeServerItinerary(serverItinerary())..failures.add(const OfflineFailure());
      final (container, _) = await _open(server);
      final applier = applierOf(container);
      final proposal = _moveB();

      await applier.apply(proposal);
      server.editElsewhere();
      final second = await applier.apply(proposal);

      expect(second, isA<ProposalConflict>());
    });

    test('TC-T122-21: đề xuất chỉ đổi quán, lần 2 gặp 409 → ProposalConflict dù hoạt động trùng, reload một lần', () async {
      final server = FakeServerItinerary(serverItinerary())..lateFailures.add(const OfflineFailure());
      final (container, _) = await _open(server);
      final applier = applierOf(container);
      final proposal = _diningOnly(server.current);

      await applier.apply(proposal);
      final loads = server.loads;
      final second = await applier.apply(proposal);

      expect(second, isA<ProposalConflict>());
      expect(server.loads, loads + 1);
    });

    test('409 ở lần đầu (không có lần chưa rõ trước đó) → ProposalConflict, không đối chiếu', () async {
      final server = FakeServerItinerary(serverItinerary());
      final (container, _) = await _open(server);
      // Lịch máy chủ đã mang đúng đề xuất nhưng version khác: lần đầu không được coi là đã áp.
      server.current = server.current.copyWith(version: 9);

      expect(await applierOf(container).apply(_diningOnly(server.current, baseVersion: 5)), isA<ProposalConflict>());
    });
  });

  group('Hoàn tác đề xuất (TASK-124)', () {
    ItineraryProposalApplier applierOf(ProviderContainer container) =>
        ItineraryProposalApplier(() => container.read(savedItineraryProvider(_trip).notifier));

    /// Mở lịch năm hoạt động v7, áp [_retimeDrop] thành công (v8). Trả handle của lần áp.
    Future<(ProviderContainer, FakeServerItinerary, ItineraryProposalApplier, AppliedProposalHandle, _Clock)> applied({
      ChangeProposal Function(Itinerary current)? proposalOf,
    }) async {
      final server = FakeServerItinerary(_five());
      final clock = _Clock();
      final (container, _) = await _open(server, clock: clock);
      final applier = applierOf(container);
      final result = await applier.apply((proposalOf ?? _retimeDrop)(server.current));
      expect(result, isA<ProposalApplied>());
      return (container, server, applier, (result as ProposalApplied).handle, clock);
    }

    test('TC-T124-8: 200 → PUT thứ hai có version của lần áp, không validUntil, đủ 5 hoạt động cũ; ProposalUndone', () async {
      final before = _five();
      final (container, server, applier, handle, clock) = await applied();
      expect(handle.undoUntil, clock.now.add(const Duration(seconds: 5)));
      clock.now = clock.now.add(const Duration(seconds: 3));

      final result = await applier.undo(handle);

      expect(result, isA<ProposalUndone>());
      expect(server.puts, hasLength(2));
      final sent = server.puts.last;
      expect(sent.version, 8);
      expect(sent.validUntil, isNull);
      expect(
        [for (final d in sent.days) for (final a in d.activities) (a.placeId, a.startTime, a.endTime)],
        [for (final d in before.days) for (final a in d.activities) (a.place.id, a.startTime, a.endTime)],
      );
      final held = container.read(savedItineraryProvider(_trip)).requireValue;
      expect(held.version, 9);
      expect(held.find('a')!.activity.startTime, 540);
    });

    test('TC-T124-9: 409 lần đầu → ProposalUndoConflict, reload(); gọi lại → ProposalUndoExpired, không request', () async {
      final (_, server, applier, handle, _) = await applied();
      server.editElsewhere();
      final loads = server.loads;

      expect(await applier.undo(handle), isA<ProposalUndoConflict>());
      expect(server.puts, hasLength(2), reason: 'một lần áp, một lần Hoàn tác; không gửi lại với version mới');
      expect(server.loads, loads + 1);
      final puts = server.puts.length;
      expect(await applier.undo(handle), isA<ProposalUndoExpired>());
      expect(server.puts, hasLength(puts));
    });

    test('TC-T124-10: lần 1 mất mạng nhưng đã vào; lần 2 gặp 409, lịch mang đúng thân Hoàn tác → ProposalUndone', () async {
      final (_, server, applier, handle, _) = await applied();
      server.lateFailures.add(const OfflineFailure());

      final first = await applier.undo(handle);
      final second = await applier.undo(handle);

      expect(first, isA<ProposalUndoFailed>().having((r) => r.failure, 'failure', isA<OfflineFailure>()));
      expect(second, isA<ProposalUndone>());
    });

    test('TC-T124-11: như 10 nhưng lịch mới khác thân Hoàn tác → ProposalUndoConflict', () async {
      final (_, server, applier, handle, _) = await applied();
      server.failures.add(const OfflineFailure());

      await applier.undo(handle);
      server.editElsewhere();

      expect(await applier.undo(handle), isA<ProposalUndoConflict>());
    });

    test('TC-T124-12: quá 5 giây → ProposalUndoExpired, không request', () async {
      final (_, server, applier, handle, clock) = await applied();
      clock.now = clock.now.add(const Duration(seconds: 5));

      expect(await applier.undo(handle), isA<ProposalUndoExpired>());
      expect(server.puts, hasLength(1));
    });

    test('TC-T124-13: áp khi provider chưa có lịch → handle không có Hoàn tác; undo → ProposalUndoExpired', () async {
      final server = FakeServerItinerary(_five())..loadReplies.add(() => Completer<Result<Itinerary>>().future);
      final container = _container(server, _Clock());

      final result = await applierOf(container).apply(_retimeDrop(server.current));

      expect(result, isA<ProposalApplied>());
      final handle = (result as ProposalApplied).handle;
      expect(handle.undoUntil, isNull);
      expect(await applierOf(container).undo(handle), isA<ProposalUndoExpired>());
      expect(server.puts, hasLength(1));
    });

    test('TC-T124-25: lịch app cũ hơn baseVersion (máy khác vừa sửa) → áp vẫn lưu, không có Hoàn tác (Sang chốt 28/12)', () async {
      final server = FakeServerItinerary(_five());
      final (container, saved) = await _open(server, clock: _Clock());
      server.editElsewhere();
      expect(saved.current!.version, 7, reason: 'app còn giữ v7');

      final result = await applierOf(container).apply(_retimeDrop(server.current));

      expect(result, isA<ProposalApplied>());
      final handle = (result as ProposalApplied).handle;
      expect(handle.undoUntil, isNull);
      expect(await applierOf(container).undo(handle), isA<ProposalUndoExpired>());
      expect(server.puts, hasLength(1));
    });

    test('TC-T124-14: đang lưu dở → ProposalUndoBusy; handle chưa dùng, gọi lại được', () async {
      final (container, server, applier, handle, _) = await applied();
      server.gate = Completer<void>();
      final saved = container.read(savedItineraryProvider(_trip).notifier);
      final other = saved.patchActivity('a', const ActivityPatch(version: 999, isPinned: true));

      expect(await applier.undo(handle), isA<ProposalUndoBusy>());
      server.gate!.complete();
      await other;
      expect(await applier.undo(handle), isA<ProposalUndone>());
    });

    test('TC-T124-21: 422 → ProposalUndoRejected; gọi lại → ProposalUndoExpired, không request', () async {
      const invalid = ApiFailure(code: 'ITINERARY_VALIDATION_FAILED', messageVi: 'Nơi này không còn.');
      final (_, server, applier, handle, _) = await applied();
      server.failures.add(invalid);

      expect(await applier.undo(handle), isA<ProposalUndoRejected>().having((r) => r.failure, 'failure', invalid));
      final puts = server.puts.length;
      expect(await applier.undo(handle), isA<ProposalUndoExpired>());
      expect(server.puts, hasLength(puts));
    });

    test('TC-T124-23: áp kết luận qua đối chiếu (lần 1 mất mạng, lần 2 409) → không có Hoàn tác', () async {
      final server = FakeServerItinerary(_five())..lateFailures.add(const OfflineFailure());
      final (container, _) = await _open(server, clock: _Clock());
      final applier = applierOf(container);
      final proposal = _retimeDrop(server.current);

      await applier.apply(proposal);
      final result = await applier.apply(proposal);

      expect(result, isA<ProposalApplied>());
      final handle = (result as ProposalApplied).handle;
      expect(handle.undoUntil, isNull);
      final puts = server.puts.length;
      expect(await applier.undo(handle), isA<ProposalUndoExpired>());
      expect(server.puts, hasLength(puts));
    });

    test('TC-T124-24: đề xuất chỉ đổi quán; lần 1 mất mạng đã vào, lần 2 409 → ProposalUndoConflict, reload()', () async {
      final (_, server, applier, handle, _) = await applied(proposalOf: _diningOnly);
      server.lateFailures.add(const OfflineFailure());

      await applier.undo(handle);
      final loads = server.loads;

      expect(await applier.undo(handle), isA<ProposalUndoConflict>());
      expect(server.loads, loads + 1);
    });
  });
}

/// Lịch v7 năm hoạt động: ngày 1 có a 09:00–11:00, b 13:00–14:00, c 15:00–16:00; ngày 2 có d 09:00–10:00, e
/// 14:00–15:00; ngày 3 trống.
Itinerary _five() {
  final base = serverItinerary();
  return Itinerary(
    tripId: base.tripId,
    version: 7,
    days: [
      base.days[0].copyWith(
        activities: [
          serverActivity('a', 'Bảo tàng', 540, 660),
          serverActivity('b', 'Chợ Hàn', 780, 840),
          serverActivity('c', 'Cầu Rồng', 900, 960),
        ],
      ),
      base.days[1].copyWith(
        activities: [serverActivity('d', 'Ngũ Hành Sơn', 540, 600, day: 2), serverActivity('e', 'Hội An', 840, 900, day: 2)],
      ),
      base.days[2],
    ],
  );
}

/// Đề xuất trên [current]: dời a sang 10:00–12:00 và bỏ e.
ChangeProposal _retimeDrop(Itinerary current) => ChangeProposal(
  baseVersion: current.version,
  expiresAt: DateTime.utc(2026, 11, 30, 2),
  isExpired: false,
  changes: const [
    ProposalChange(kind: ProposalChangeKind.changeTime, activityId: 'a'),
    ProposalChange(kind: ProposalChangeKind.remove, activityId: 'e'),
  ],
  days: [
    for (final day in current.days)
      ProposalDay(
        date: day.date,
        activities: [
          for (final a in day.activities)
            if (a.id != 'e')
              ProposalActivity(
                id: a.id,
                placeId: a.place.id,
                startTime: a.id == 'a' ? 600 : a.startTime,
                endTime: a.id == 'a' ? 720 : a.endTime,
              ),
        ],
      ),
  ],
);

/// Đề xuất dời B "Chợ Hàn" sang 02/12 10:00–11:00 trên lịch mẫu v5.
ChangeProposal _moveB() => ChangeProposal(
  baseVersion: 5,
  expiresAt: DateTime.utc(2026, 11, 30, 2),
  isExpired: false,
  changes: [
    ProposalChange(
      kind: ProposalChangeKind.moveDay,
      activityId: 'b',
      before: ProposalPoint(date: DateTime(2026, 12, 1), startTime: 780, endTime: 840, placeId: 'p-b', placeName: 'Chợ Hàn'),
      after: ProposalPoint(date: DateTime(2026, 12, 2), startTime: 600, endTime: 660, placeId: 'p-b', placeName: 'Chợ Hàn'),
    ),
  ],
  days: [
    ProposalDay(
      date: DateTime(2026, 12, 1),
      activities: const [ProposalActivity(id: 'a', placeId: 'p-a', startTime: 540, endTime: 660)],
    ),
    ProposalDay(
      date: DateTime(2026, 12, 2),
      activities: const [ProposalActivity(id: 'b', placeId: 'p-b', startTime: 600, endTime: 660)],
    ),
    ProposalDay(date: DateTime(2026, 12, 3), activities: const []),
  ],
);

/// Đề xuất chỉ đổi quán ăn trưa ngày 1: hoạt động giữ nguyên như [current].
ChangeProposal _diningOnly(Itinerary current, {int? baseVersion}) => ChangeProposal(
  baseVersion: baseVersion ?? current.version,
  expiresAt: DateTime.utc(2026, 11, 30, 2),
  isExpired: false,
  changes: [
    ProposalChange(
      kind: ProposalChangeKind.changeDining,
      before: ProposalPoint(date: DateTime(2026, 12, 1), placeId: 'q1', placeName: 'Mì Quảng', meal: ProposalMealKind.lunch),
      after: ProposalPoint(date: DateTime(2026, 12, 1), placeId: 'q2', placeName: 'Cao lầu', meal: ProposalMealKind.lunch),
    ),
  ],
  days: [
    for (final day in current.days)
      ProposalDay(
        date: day.date,
        activities: [
          for (final a in day.activities)
            ProposalActivity(id: a.id, placeId: a.place.id, startTime: a.startTime, endTime: a.endTime),
        ],
        meals: isSameDate(day.date, DateTime(2026, 12, 1))
            ? const [ProposalMeal(meal: ProposalMealKind.lunch, selectedPlaceIds: ['q2'], alternativePlaceIds: [])]
            : null,
      ),
  ],
);
