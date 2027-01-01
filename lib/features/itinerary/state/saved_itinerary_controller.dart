import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/assistant_proposal/domain/change_proposal.dart';
import '../data/itinerary_repository_provider.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_repository.dart';
import '../domain/itinerary_save.dart';

/// Lịch đã lưu của một chuyến trên máy chủ cho RD-63 (TASK-051 FR-T051-2). Lỗi ném nguyên `Failure` để màn
/// tách trạng thái. `autoDispose`: mỗi lần mở RD-63 đọc lại, không giữ bản cũ giữa hai lần mở (§6 luật 6).
final savedItineraryProvider = AsyncNotifierProvider.autoDispose.family<SavedItineraryController, Itinerary, String>(
  SavedItineraryController.new,
  dependencies: [itineraryRepositoryProvider, itinerarySaveRepositoryProvider, customActivityRepositoryProvider],
);

/// Lần đọc lại lịch đã lưu của một chuyến (BUG-031): đang đọc, và lỗi tạm thời của lần đọc lại gần nhất, tức số
/// đang hiện có thể đã cũ. Tách khỏi [savedItineraryProvider] để lỗi tạm thời không thành lỗi của lịch (RD-63
/// không báo hai lần). Sống cùng [SavedItineraryController].
final itineraryRefreshProvider = NotifierProvider.autoDispose
    .family<ItineraryRefreshNotifier, ItineraryRefresh, String>(ItineraryRefreshNotifier.new);

class ItineraryRefresh {
  const ItineraryRefresh({this.reading = false, this.failure});

  final bool reading;

  /// Khác `null`: lần đọc lại gần nhất lỗi tạm thời, chưa có bản mới nào sau đó.
  final Failure? failure;
}

class ItineraryRefreshNotifier extends Notifier<ItineraryRefresh> {
  ItineraryRefreshNotifier(this.tripId);

  final String tripId;

  @override
  ItineraryRefresh build() => const ItineraryRefresh();

  /// Bắt đầu đọc lại; giữ lỗi cũ để banner còn tới khi có kết quả.
  void start() => state = ItineraryRefresh(reading: true, failure: state.failure);

  void finish(Failure? failure) => state = ItineraryRefresh(failure: failure);

  /// Có bản mới từ máy chủ (đọc lần đầu hoặc lưu xong): bỏ dấu "đã cũ".
  void fresh() {
    if (state.failure != null) state = ItineraryRefresh(reading: state.reading);
  }
}

/// Chuyến hoặc lịch không còn trên máy chủ: khác với lỗi tạm thời, màn không được giữ bản cũ.
bool isItineraryGone(Failure failure) =>
    failure is ApiFailure && (failure.code == 'TRIP_NOT_FOUND' || failure.code == 'ITINERARY_NOT_FOUND');

/// Mất mạng, hết thời gian chờ, 5xx: không biết máy chủ đã nhận `PUT` hay `POST` hay chưa. `409
/// COMMON_IDEMPOTENCY_IN_PROGRESS` cũng vậy: lần gửi trước với cùng key còn đang xử lý, chưa phải thất bại.
bool isOutcomeUnknown(Failure failure) =>
    failure is OfflineFailure ||
    failure is NetworkFailure ||
    failure is ServerFailure ||
    (failure is ApiFailure && failure.code == 'COMMON_IDEMPOTENCY_IN_PROGRESS');

class SavedItineraryController extends AsyncNotifier<Itinerary> {
  SavedItineraryController(this.tripId);

  final String tripId;

  var _saving = false;
  Completer<void>? _writing;

  /// Lần ghi đang chạy; `null` là đang rảnh.
  Future<void>? get writing => _writing?.future;
  Future<Result<Itinerary>>? _reading;

  /// Lịch trong phản hồi của lần ghi thành công gần nhất trên máy này.
  Itinerary? _lastWrite;

  @override
  Future<Itinerary> build() async {
    final repository = ref.watch(itineraryRepositoryProvider);
    final unclear = ref.read(unclearSavesProvider(tripId).notifier);
    // Giữ trạng thái đọc lại sống cùng controller: rời RD-64 rồi mở lại vẫn thấy đang đọc hoặc "đã cũ".
    ref.listen(itineraryRefreshProvider(tripId), (_, _) {});
    final written = _lastWrite;
    switch (await repository.load(tripId)) {
      case Ok(value: final loaded):
        final value = _newest(loaded, written);
        // Mở lại mà thấy lần lưu chưa rõ đã vào thì RD-63 báo một lần.
        if (ref.mounted) {
          unclear.reconcile(value);
          _refresh.fresh();
        }
        return value;
      case Err(:final failure):
        throw failure;
    }
  }

  ItineraryRefreshNotifier get _refresh => ref.read(itineraryRefreshProvider(tripId).notifier);

  /// Đọc lại mà không đưa màn về khung xương. Lỗi tạm thời giữ nguyên lịch cũ, không đặt lỗi (tránh màn báo
  /// hai lần) mà ghi vào [itineraryRefreshProvider]; chuyến hoặc lịch không còn thì đặt lỗi đó. Đang đọc dở thì
  /// dùng chung một lần đọc.
  Future<Result<Itinerary>> reload() {
    final pending = _reading;
    if (pending != null) return pending;
    _refresh.start();
    return _reading = _read().whenComplete(() => _reading = null);
  }

  /// Đọc một lần bắt đầu sau lời gọi này (BUG-031): lần đang đọc, của [reload] hay của `build`, có thể mang số
  /// trước khi sửa, nên chờ nó xong rồi đọc thêm. `null` khi controller đã bỏ trong lúc chờ.
  Future<Result<Itinerary>?> reloadFresh() async {
    final pending = _reading;
    if (pending != null) {
      await pending;
    } else if (state.isLoading) {
      try {
        await future;
      } on Object catch (_) {
        // Lỗi của lần đọc đó đã nằm trong state; lần đọc dưới đây quyết định số hiện ra.
      }
    }
    if (!ref.mounted) return null;
    return reload();
  }

  Future<Result<Itinerary>> _read() async {
    final repository = ref.read(itineraryRepositoryProvider);
    final unclear = ref.read(unclearSavesProvider(tripId).notifier);
    final written = _lastWrite;
    final result = await repository.load(tripId);
    if (!ref.mounted) return result;
    switch (result) {
      case Ok(value: final loaded):
        final value = _newest(loaded, written);
        unclear.reconcile(value);
        state = AsyncData(value);
        _refresh.finish(null);
        return Ok(value);
      case Err(:final failure):
        if (isItineraryGone(failure)) {
          state = AsyncError(failure, StackTrace.current);
          _refresh.finish(null);
        } else {
          _refresh.finish(failure);
        }
    }
    return result;
  }

  /// Có lần lưu xong trong lúc đọc ([written] là lần ghi cuối khi bắt đầu đọc) mà [loaded] cũ hơn thì giữ lịch vừa
  /// lưu (TASK-120 §6 luật 9). Không có lần lưu xen giữa thì tin máy chủ, kể cả `version` nhỏ hơn: lịch có thể
  /// vừa được dựng lại.
  Itinerary _newest(Itinerary loaded, Itinerary? written) {
    final last = _lastWrite;
    return last != null && !identical(last, written) && loaded.version < last.version ? last : loaded;
  }

  /// `version` sau lần ghi thành công gần nhất trên máy này; đọc được cả khi lịch đã bị bỏ khỏi bộ nhớ.
  int? get writtenVersion => _lastWrite?.version;

  /// Lịch đang giữ; `null` khi chưa đọc xong lần nào.
  Itinerary? get current => state.value;

  /// Giờ của Hoàn tác đề xuất (TASK-124 FR-T124-4).
  DateTime now() => ref.read(proposalClockProvider)();

  /// Máy này đã ghi thành công một lần khác sau [after]: bản hoàn tác của [after] không còn dùng được.
  bool hasWrittenSince(Itinerary after) => (_lastWrite?.version ?? 0) > after.version;

  /// Gửi [draft] bằng `PUT`; xong thì state là lịch trong phản hồi. Đang lưu dở thì lần gọi này bị bỏ qua (`null`).
  ///
  /// [unclear] được ghi **trước khi** gửi. `200` xoá mọi bản ghi; 4xx ở lần gửi đầu của thân đó xoá bản ghi của
  /// nó; kết quả chưa rõ, hoặc 4xx khi gửi lại (lần trước có thể đã vào), thì giữ.
  Future<Result<Itinerary>?> save(ItinerarySaveDraft draft, {UnclearSave? unclear}) =>
      _write(() => ref.read(itinerarySaveRepositoryProvider).saveActivities(tripId, draft), unclear);

  /// Gửi [request] bằng `POST` với [idempotencyKey] (TASK-033). Dùng chung chốt "đang lưu" và cách ghi bản ghi chưa
  /// rõ với [save]: hai đường không chạy song song.
  Future<Result<Itinerary>?> addCustom(CustomActivityRequest request, String idempotencyKey, {UnclearSave? unclear}) =>
      _write(() => ref.read(customActivityRepositoryProvider).add(tripId, request, idempotencyKey), unclear);

  /// Cố định, ghi chú, ngân sách, dự phòng bằng `PATCH` (TASK-120 FR-T120-3, TASK-029), dùng chung chốt "đang lưu" để
  /// không tự gây `409`.
  Future<Result<Itinerary>?> patchActivity(String activityId, ActivityPatch patch) =>
      _write(() async => _saved(await ref.read(itineraryRepositoryProvider).updateActivity(tripId, activityId, patch)), null);

  /// Gửi ghi chú, ngân sách trong [patch] khi RD-57 đã đóng: đợi lần ghi đang chạy xong rồi gửi. Chỉ tăng
  /// [ActivityPatch.version] theo lần ghi của máy này, không lấy của bản vừa đọc về, để máy khác đã sửa thì ra `409` chứ
  /// không ghi đè. [resent]: lần trước chưa rõ kết quả, gặp `409` thì đọc lại xem đã vào chưa.
  Future<Result<Itinerary>> patchWhenFree(String activityId, ActivityPatch patch, {required bool resent}) async {
    Result<Itinerary>? result;
    while (result == null) {
      for (var busy = writing; busy != null; busy = writing) {
        await busy;
      }
      result = await patchActivity(
        activityId,
        ActivityPatch(version: math.max(patch.version, writtenVersion ?? 0), note: patch.note, budgetVnd: patch.budgetVnd),
      );
    }
    if (result case Err(failure: ApiFailure(code: _versionConflict)) when resent) {
      if (await reload() case Ok(:final value)) {
        final now = value.find(activityId)?.activity;
        if (now != null && patch.isReflectedIn(now)) return Ok(value);
      }
    }
    return result;
  }

  /// Đổi sang nơi dự phòng (§2.13), cùng chốt "đang lưu".
  Future<Result<Itinerary>?> swapBackup(String activityId, int version) =>
      _write(() async => _saved(await ref.read(itineraryRepositoryProvider).swapBackup(tripId, activityId, version)), null);

  /// Bỏ gợi ý chưa xếp giờ [suggestionId] (§2.12), cùng chốt "đang lưu". Lỗi không phải xung đột thì đọc lại: gợi ý
  /// không còn là đã xoá (mất mạng sau khi máy chủ nhận, hoặc `404 ITINERARY_SUGGESTION_NOT_FOUND`).
  Future<Result<Itinerary>?> removeSuggestion(String suggestionId, int version) async {
    final result = await _write(
      () => ref.read(itinerarySaveRepositoryProvider).removeSuggestion(tripId, suggestionId, version),
      null,
    );
    if (result case Err(:final failure) when !(failure is ApiFailure && failure.code == _versionConflict)) {
      if (!ref.mounted) return result;
      if (await reloadFresh() case Ok(:final value) when !value.unscheduledSuggestions.any((s) => s.id == suggestionId)) {
        return Ok(value);
      }
    }
    return result;
  }

  static Result<Itinerary> _saved(Result<ItineraryEdit> result) => switch (result) {
    Ok(:final value) => Ok(value.itinerary),
    Err(:final failure) => Err(failure),
  };

  Future<Result<Itinerary>?> _write(Future<Result<Itinerary>> Function() send, UnclearSave? unclear) async {
    if (_saving) return null;
    _saving = true;
    final writing = _writing = Completer<void>();
    final records = ref.read(unclearSavesProvider(tripId).notifier);
    final firstSend = unclear != null && !records.contains(unclear);
    if (unclear != null) records.add(unclear);
    final session = records.session;
    try {
      final result = await send();
      switch (result) {
        case Ok(:final value):
          _lastWrite = value;
          if (records.session == session) records.clear();
          if (ref.mounted) {
            state = AsyncData(value);
            _refresh.fresh();
          }
        case Err(:final failure):
          if (firstSend && !isOutcomeUnknown(failure) && records.session == session) records.remove(unclear);
      }
      return result;
    } finally {
      _saving = false;
      _writing = null;
      writing.complete();
    }
  }
}

/// Dấu một lần áp đề xuất của La Cà: [itinerary] là lịch phản hồi, hoặc lịch vừa đọc lại khi kết luận lần gửi
/// chưa rõ đã vào. Có [before] (lịch chụp ngay trước `save`) thì Hoàn tác được tới [undoUntil] (TASK-124 FR-T124-2).
/// Chỉ ở bộ nhớ của RD-28; không log (NFR-02).
class ItineraryAppliedProposal extends AppliedProposalHandle {
  ItineraryAppliedProposal(this.itinerary, {this.before, this.proposal, DateTime? undoUntil})
    : _undoUntil = before == null || proposal == null ? null : undoUntil;

  final Itinerary itinerary;
  final Itinerary? before;
  final ChangeProposal? proposal;
  final DateTime? _undoUntil;

  /// Đã kết thúc (§6 luật 2): Hoàn tác xong, xung đột hoặc bị từ chối.
  var _finished = false;

  /// Lần Hoàn tác trước chưa rõ kết quả (mất mạng, 5xx): có thể đã vào máy chủ.
  var _unclear = false;

  @override
  DateTime? get undoUntil => _undoUntil;
}

const _proposalExpired = 'ITINERARY_PROPOSAL_EXPIRED';
const _versionConflict = 'ITINERARY_VERSION_CONFLICT';

/// Áp đề xuất của La Cà vào lịch đã lưu (TASK-122 FR-T122-4). Đi qua [SavedItineraryController.save], chung chốt
/// "đang lưu" với các thao tác sửa của RD-57, nên RD-63 tự vẽ lại theo state. Mỗi lần mở RD-28 theo chuyến một bản.
class ItineraryProposalApplier implements ProposalApplier {
  ItineraryProposalApplier(this._controller);

  final SavedItineraryController Function() _controller;

  /// Đề xuất mà lần gửi trước chưa rõ kết quả (mất mạng, 5xx): có thể đã vào máy chủ.
  final _unclear = Set<ChangeProposal>.identity();

  @override
  int? get currentVersion => _controller().current?.version;

  @override
  Future<ProposalApplyResult> apply(ChangeProposal proposal) async {
    final controller = _controller();
    final draft = ItinerarySaveDraft.fromProposal(proposal);
    final retry = _unclear.contains(proposal);
    // Chụp ngay trước khi gửi (TASK-124 §6 luật 1). Lịch app cũ hơn bản đề xuất dựa vào thì không giữ: thân áp gửi
    // `baseVersion` nên vẫn lưu được, còn Hoàn tác sẽ xoá phần sửa ở nơi khác (Sang chốt 28/12).
    final current = controller.current;
    final before = current?.version == proposal.baseVersion ? current : null;
    switch (await controller.save(draft)) {
      case null:
        return const ProposalBusy();
      case Ok(:final value):
        _unclear.remove(proposal);
        final handle = ItineraryAppliedProposal(
          value,
          before: before,
          proposal: proposal,
          undoUntil: controller.now().add(proposalUndoWindow),
        );
        return ProposalApplied(handle, proposal.firstChangedDate);
      case Err(failure: ApiFailure(code: _proposalExpired)):
        _unclear.remove(proposal);
        return const ProposalExpired();
      case Err(failure: ApiFailure(code: _versionConflict)):
        _unclear.remove(proposal);
        final reloaded = await controller.reload();
        // Lần trước có thể đã lưu: lịch mới mang đúng hoạt động của đề xuất thì coi là đã áp (TASK-120 §6 luật 5).
        // Đề xuất chỉ đổi quán, chỗ ở thì không đối chiếu được (§6 luật 8).
        if (retry && proposal.touchesActivities) {
          if (reloaded case Ok(:final value) when draft.isReflectedIn(value)) {
            return ProposalApplied(ItineraryAppliedProposal(value), proposal.firstChangedDate);
          }
        }
        return const ProposalConflict();
      case Err(:final failure):
        // Máy chủ kiểm `version` trước: 4xx khác nghĩa là lần trước chưa vào.
        if (isOutcomeUnknown(failure)) {
          _unclear.add(proposal);
        } else {
          _unclear.remove(proposal);
        }
        return ProposalFailed(failure);
    }
  }

  /// Hoàn tác lần áp của [handle] (TASK-124 FR-T124-4): gửi thân [ItinerarySaveDraft.undoProposal] qua
  /// [SavedItineraryController.save]. `409` không gửi đè; chỉ mạng, 5xx, đang lưu dở mới cho Hoàn tác lại.
  @override
  Future<ProposalUndoResult> undo(AppliedProposalHandle handle) async {
    if (handle is! ItineraryAppliedProposal) return const ProposalUndoExpired();
    final controller = _controller();
    final (before, proposal, until) = (handle.before, handle.proposal, handle.undoUntil);
    if (handle._finished || before == null || proposal == null || until == null || !controller.now().isBefore(until)) {
      return const ProposalUndoExpired();
    }
    final draft = ItinerarySaveDraft.undoProposal(before, proposal, handle.itinerary);
    final retry = handle._unclear;
    switch (await controller.save(draft)) {
      case null:
        return const ProposalUndoBusy();
      case Ok():
        handle._finished = true;
        return const ProposalUndone();
      case Err(failure: ApiFailure(code: _versionConflict)):
        handle._finished = true;
        final reloaded = await controller.reload();
        // Lần trước có thể đã vào: lịch mang đúng thân Hoàn tác thì coi là đã hoàn tác (TASK-120 §6 luật 5).
        // Đề xuất chỉ đổi quán, chỗ ở thì không đối chiếu được (TASK-124 §6 luật 7).
        if (retry && proposal.touchesActivities) {
          if (reloaded case Ok(:final value) when draft.isReflectedIn(value)) return const ProposalUndone();
        }
        return const ProposalUndoConflict();
      case Err(:final failure) when isOutcomeUnknown(failure):
        handle._unclear = true;
        return ProposalUndoFailed(failure);
      case Err(:final failure):
        handle._finished = true;
        return ProposalUndoRejected(failure);
    }
  }
}

/// Các lần lưu chưa rõ kết quả của một chuyến (TASK-032 §6 luật 6). Không `autoDispose`: còn khi đóng tấm hay
/// rời RD-63; tắt app thì mất (§11 A9).
final unclearSavesProvider = NotifierProvider.family<UnclearSaves, List<UnclearSave>, String>(UnclearSaves.new);

class UnclearSaves extends Notifier<List<UnclearSave>> {
  UnclearSaves(this.tripId);

  final String tripId;

  /// Đổi mỗi khi danh sách bị xoá vì đăng xuất: `PUT` của phiên cũ về muộn không đụng vào bản ghi của phiên mới.
  /// Không dùng `ref.mounted` được, vì Riverpod dùng lại đúng notifier này sau `invalidate`.
  Object get session => _session;
  var _session = Object();

  @override
  List<UnclearSave> build() {
    ref.onDispose(() => _session = Object());
    return const [];
  }

  bool contains(UnclearSave record) => state.contains(record);

  void add(UnclearSave record) {
    if (!state.contains(record)) state = [...state, record];
  }

  void remove(UnclearSave record) => state = [
    for (final r in state)
      if (r != record) r,
  ];

  void clear() => state = const [];

  /// Hàm đối chiếu chung của `build()`, `reload()`: bỏ bản ghi đã rõ. Lần đã vào lịch chuyển sang
  /// [itineraryNoticeProvider] để còn nhớ là người dùng chưa được báo.
  void reconcile(Itinerary current) {
    if (state.isEmpty) return;
    final checks = [for (final r in state) (record: r, check: r.checkAgainst(current))];
    state = [
      for (final c in checks)
        if (c.check == SaveCheck.pending) c.record,
    ];
    ref.read(itineraryNoticeProvider(tripId).notifier).confirm([
      for (final c in checks)
        if (c.check == SaveCheck.saved) c.record,
    ]);
  }
}

/// Câu RD-63 phải báo khi không còn tấm nào để báo.
sealed class SaveNotice {
  const SaveNotice();
}

/// Lần lưu trước đã vào lịch.
final class SaveConfirmed extends SaveNotice {
  const SaveConfirmed(this.record);

  final UnclearSave record;
}

/// Đọc lại lỗi sau khi tấm đã đóng: chưa biết nơi đó đã được thêm hay chưa.
final class SaveStillUnclear extends SaveNotice {
  const SaveStillUnclear(this.record);

  final UnclearSave record;
}

/// Những điều còn phải nói với người dùng: [confirmed] là các lần lưu đã vào lịch, [unclear] là lần còn chưa rõ.
typedef PendingNotices = ({List<UnclearSave> confirmed, UnclearSave? unclear});

/// Một câu chỉ bỏ khi người dùng đã thấy nó. Chừng nào còn trong [PendingNotices.confirmed], thêm lại đúng nơi
/// đó không được gửi lên máy chủ (TASK-032 §6 luật 6).
final itineraryNoticeProvider = NotifierProvider.family<ItineraryNotice, PendingNotices, String>(ItineraryNotice.new);

class ItineraryNotice extends Notifier<PendingNotices> {
  ItineraryNotice(this.tripId);

  final String tripId;

  @override
  PendingNotices build() => (confirmed: const [], unclear: null);

  void confirm(List<UnclearSave> saved) {
    if (saved.isEmpty) return;
    state = (confirmed: [...state.confirmed, ...saved], unclear: state.unclear);
  }

  void stillUnclear(UnclearSave record) => state = (confirmed: state.confirmed, unclear: record);

  /// Lần lưu của [key] còn thấy trong [current] mà người dùng chưa được báo.
  UnclearSave? untold(PlaceKey key, Itinerary current) =>
      state.confirmed.where((r) => r.key == key && r.checkAgainst(current) == SaveCheck.saved).lastOrNull;

  /// Lấy ra và xoá câu kế tiếp: lần đã vào lịch trước, rồi tới lần còn chưa rõ.
  SaveNotice? take() {
    final (:confirmed, :unclear) = state;
    if (confirmed.isNotEmpty) {
      state = (confirmed: const [], unclear: unclear);
      return SaveConfirmed(confirmed.last);
    }
    if (unclear == null) return null;
    state = (confirmed: confirmed, unclear: null);
    return SaveStillUnclear(unclear);
  }

  /// Đã báo kết quả một lần thêm: nơi đã vào lịch nằm trên màn, không báo thêm.
  void clear() => state = build();
}
