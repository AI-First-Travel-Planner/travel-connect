import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../data/itinerary_repository_provider.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_save.dart';
import 'saved_itinerary_controller.dart';

typedef PlaceQuery = ({String destinationId, ActivityKind? type, String? q});

/// Danh sách nơi của tấm RD-18 (TASK-032 FR-T032-2). Mỗi chữ tìm một khoá, nên phản hồi của chữ cũ tự bị bỏ.
final placeSearchProvider = FutureProvider.autoDispose.family<List<ActivityPlace>, PlaceQuery>((ref, query) async {
  final repository = ref.watch(placeSearchRepositoryProvider);
  return switch (await repository.search(query.destinationId, type: query.type, q: query.q)) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };
});

/// "Tìm gần đây" riêng từng chuyến, chỉ sống tới khi tắt app (§11 A4).
final recentPlaceSearchesProvider = NotifierProvider.family<RecentPlaceSearches, List<String>, String>(
  RecentPlaceSearches.new,
);

class RecentPlaceSearches extends Notifier<List<String>> {
  RecentPlaceSearches(this.tripId);

  final String tripId;

  @override
  List<String> build() => const [];

  void remember(String query) => state = [query, ...state.where((q) => q != query)].take(4).toList();

  void clear() => state = const [];
}

/// Lựa chọn trong tấm "Thêm vào chuyến đi".
class AddChoice {
  const AddChoice({
    required this.placeId,
    required this.placeName,
    required this.date,
    required this.startTime,
    required this.endTime,
  });

  final String placeId;
  final String placeName;
  final DateTime date;
  final int startTime;
  final int endTime;

  bool matches(UnclearSave record) =>
      placeId == record.placeId &&
      isSameDate(date, record.date) &&
      startTime == record.startTime &&
      endTime == record.endTime;
}

/// Thân đã gửi, giữ để "Thử lại" gửi đúng nó.
class PendingPut {
  const PendingPut(this.draft, this.record);

  final ItinerarySaveDraft draft;
  final UnclearSave record;
}

enum AddAction { retry, reload }

sealed class AddOutcome {
  const AddOutcome();
}

/// Nơi của [record] đã vào lịch; [asChosen] = `false` khi người dùng đã đổi lựa chọn sau lần gửi đó.
final class AddDone extends AddOutcome {
  const AddDone(this.record, {required this.asChosen});

  final UnclearSave record;
  final bool asChosen;
}

/// Chuyến hoặc lịch không còn: đóng tấm.
final class AddGone extends AddOutcome {
  const AddGone();
}

/// Tấm ở lại; [failure] `null` là không có gì để báo.
final class AddStay extends AddOutcome {
  const AddStay({this.failure, this.action, this.pending, this.record});

  final Failure? failure;
  final AddAction? action;
  final PendingPut? pending;

  /// Lần lưu còn chưa rõ, để câu báo nêu tên nơi.
  final UnclearSave? record;
}

/// Thêm một nơi vào lịch trên máy chủ. Luật để không thêm trùng (TASK-032 §6 luật 6): chỉ [retry] gửi thẳng thân
/// cũ; mọi đường khác đọc lại và đối chiếu trước.
final addToItineraryProvider = Provider.family<AddToItinerary, String>(
  AddToItinerary.new,
  dependencies: [savedItineraryProvider],
);

class AddToItinerary {
  AddToItinerary(this._ref, this.tripId);

  final Ref _ref;
  final String tripId;

  SavedItineraryController get _controller => _ref.read(savedItineraryProvider(tripId).notifier);

  List<UnclearSave> get _records => _ref.read(unclearSavesProvider(tripId));

  UnclearSave? _untold(String placeId, Itinerary current) =>
      _ref.read(itineraryNoticeProvider(tripId).notifier).untold(placeId, current);

  /// Một lần bấm "Thêm vào chuyến đi".
  Future<AddOutcome> add(AddChoice choice, {required bool Function() isOpen, required void Function() onSending}) =>
      _alive(() async {
        // Đã vào lịch mà người dùng chưa được báo: coi là đã thêm, báo thay vì gửi lần nữa.
        final shown = _ref.read(savedItineraryProvider(tripId)).value;
        final untold = shown == null ? null : _untold(choice.placeId, shown);
        if (untold != null) return AddDone(untold, asChosen: choice.matches(untold));

        final Itinerary current;
        if (_records.isNotEmpty) {
          switch (await _check()) {
            case Err(:final failure):
              return _readFailed(failure);
            case Ok(value: final read):
              final done = _savedFor(read.saved, choice.placeId);
              if (done != null) return AddDone(done, asChosen: choice.matches(done));
              if (!isOpen()) return const AddStay();
              current = read.current;
          }
        } else {
          final value = _ref.read(savedItineraryProvider(tripId));
          final error = value.error;
          final held = value.value;
          if (held == null || (error is Failure && isItineraryGone(error))) return const AddGone();
          current = held;
        }
        // Ngày đang chọn không còn sau khi đọc lại: tấm đã đổi sang ngày khác, người dùng chọn lại.
        if (!current.days.any((d) => isSameDate(d.date, choice.date))) return const AddStay();

        final put = PendingPut(
          ItinerarySaveDraft.from(current).add(
            date: choice.date,
            placeId: choice.placeId,
            startTime: choice.startTime,
            endTime: choice.endTime,
          ),
          UnclearSave.on(
            current,
            placeId: choice.placeId,
            placeName: choice.placeName,
            date: choice.date,
            startTime: choice.startTime,
            endTime: choice.endTime,
          ),
        );
        onSending();
        return _send(put, choice, again: false);
      });

  /// "Thử lại": gửi đúng thân cũ, cùng `version`, nên máy chủ nhận nhiều nhất một lần.
  Future<AddOutcome> retry(PendingPut put, AddChoice choice, {required void Function() onSending}) =>
      _alive(() async {
        final held = _ref.read(savedItineraryProvider(tripId)).value;
        // Lần đọc khác đã thấy nó vào lịch: không gửi nữa.
        if (!_records.contains(put.record) && held != null && put.record.checkAgainst(held) == SaveCheck.saved) {
          return AddDone(put.record, asChosen: choice.matches(put.record));
        }
        onSending();
        return _send(put, choice, again: true);
      });

  /// "Tải lại" trong tấm: chỉ đọc và đối chiếu.
  Future<AddOutcome> reload(AddChoice choice) => _alive(() async {
    switch (await _check()) {
      case Err(:final failure):
        return _readFailed(failure);
      case Ok(:final value):
        final done = _savedFor(value.saved, choice.placeId) ?? _untold(choice.placeId, value.current);
        return done == null ? const AddStay() : AddDone(done, asChosen: choice.matches(done));
    }
  });

  /// Tấm của [placeId] vừa đóng; `null` là không có gì để báo.
  Future<AddOutcome?> sheetClosed(String placeId, AddChoice? choice) async {
    final records = _records;
    if (records.isEmpty) return null;
    return _alive(() async {
      switch (await _check()) {
        case Err(:final failure):
          if (isItineraryGone(failure)) return const AddGone();
          return AddStay(
            failure: failure,
            action: AddAction.reload,
            record: _savedFor(records, placeId) ?? records.last,
          );
        case Ok(:final value):
          final done = _savedFor(value.saved, placeId) ?? value.saved.lastOrNull;
          return done == null ? null : AddDone(done, asChosen: choice != null && choice.matches(done));
      }
    });
  }

  Future<AddOutcome> _send(PendingPut put, AddChoice choice, {required bool again}) async {
    final result = await _controller.save(put.draft, unclear: put.record);
    switch (result) {
      case null:
        return const AddStay();
      case Ok():
        return AddDone(put.record, asChosen: choice.matches(put.record));
      case Err(:final failure):
        if (isItineraryGone(failure)) {
          await _controller.reload();
          return const AddGone();
        }
        if (isOutcomeUnknown(failure)) return AddStay(failure: failure, action: AddAction.retry, pending: put);
        // 4xx khi gửi lại, hoặc 409 lúc còn lần lưu khác chưa rõ: lần trước có thể đã vào, đọc lại rồi mới kết luận.
        if (again || (_isConflict(failure) && _records.isNotEmpty)) {
          switch (await _check(again ? put.record : null)) {
            case Err(failure: final readFailure):
              return _readFailed(readFailure);
            case Ok(:final value):
              final done = _savedFor(value.saved, choice.placeId);
              if (done != null) return AddDone(done, asChosen: choice.matches(done));
          }
        }
        return AddStay(failure: failure, action: _needsReload(failure) ? AddAction.reload : null);
    }
  }

  /// Đọc lại rồi đối chiếu; trả lịch vừa đọc và các lần lưu (kể cả [extra]) đã thấy trong đó.
  Future<Result<({Itinerary current, List<UnclearSave> saved})>> _check([UnclearSave? extra]) async {
    final records = {..._records, ?extra};
    switch (await _controller.reload()) {
      case Ok(:final value):
        // Đối chiếu cả ở đây: màn bị huỷ giữa lúc đọc thì controller không làm.
        _ref.read(unclearSavesProvider(tripId).notifier).reconcile(value);
        return Ok((
          current: value,
          saved: [
            for (final r in records)
              if (r.checkAgainst(value) == SaveCheck.saved) r,
          ],
        ));
      case Err(:final failure):
        return Err(failure);
    }
  }

  UnclearSave? _savedFor(List<UnclearSave> records, String placeId) =>
      records.where((r) => r.placeId == placeId).lastOrNull;

  AddOutcome _readFailed(Failure failure) =>
      isItineraryGone(failure) ? const AddGone() : AddStay(failure: failure, action: AddAction.reload);

  /// Giữ lịch của màn sống suốt thao tác, kể cả khi người dùng rời màn giữa chừng.
  Future<T> _alive<T>(Future<T> Function() run) async {
    final keep = _ref.listen(savedItineraryProvider(tripId), (_, _) {});
    try {
      return await run();
    } finally {
      keep.close();
    }
  }
}

bool _isConflict(Failure failure) => failure is ApiFailure && failure.code == 'ITINERARY_VERSION_CONFLICT';

/// Lịch app đang giữ đã lệch máy chủ: phải đọc lại trước khi thêm tiếp.
bool _needsReload(Failure failure) =>
    _isConflict(failure) ||
    (failure is ApiFailure &&
        failure.fieldErrors.any(
          (e) => e.code == 'ITINERARY_DAYS_MISMATCH' || e.code == 'ITINERARY_ACTIVITY_NOT_FOUND',
        ));
