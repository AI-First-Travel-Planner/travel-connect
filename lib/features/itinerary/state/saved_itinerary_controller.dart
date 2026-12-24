import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../data/itinerary_repository_provider.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_save.dart';

/// Lịch đã lưu của một chuyến trên máy chủ cho RD-63 (TASK-051 FR-T051-2). Lỗi ném nguyên `Failure` để màn
/// tách trạng thái. `autoDispose`: mỗi lần mở RD-63 đọc lại, không giữ bản cũ giữa hai lần mở (§6 luật 6).
final savedItineraryProvider = AsyncNotifierProvider.autoDispose.family<SavedItineraryController, Itinerary, String>(
  SavedItineraryController.new,
  dependencies: [itineraryRepositoryProvider, itinerarySaveRepositoryProvider],
);

/// Chuyến hoặc lịch không còn trên máy chủ: khác với lỗi tạm thời, màn không được giữ bản cũ.
bool isItineraryGone(Failure failure) =>
    failure is ApiFailure && (failure.code == 'TRIP_NOT_FOUND' || failure.code == 'ITINERARY_NOT_FOUND');

/// Mất mạng, hết thời gian chờ, 5xx: không biết máy chủ đã nhận `PUT` hay chưa.
bool isOutcomeUnknown(Failure failure) =>
    failure is OfflineFailure || failure is NetworkFailure || failure is ServerFailure;

class SavedItineraryController extends AsyncNotifier<Itinerary> {
  SavedItineraryController(this.tripId);

  final String tripId;

  var _saving = false;
  Future<Result<Itinerary>>? _reading;

  @override
  Future<Itinerary> build() async {
    final repository = ref.watch(itineraryRepositoryProvider);
    final unclear = ref.read(unclearSavesProvider(tripId).notifier);
    final notice = ref.read(itineraryNoticeProvider(tripId).notifier);
    switch (await repository.load(tripId)) {
      case Ok(:final value):
        if (ref.mounted) {
          // Mở lại mà thấy lần lưu chưa rõ đã vào thì RD-63 báo một lần.
          final saved = unclear.reconcile(value);
          if (saved.isNotEmpty) notice.show(SaveConfirmed(saved.last));
        }
        return value;
      case Err(:final failure):
        throw failure;
    }
  }

  /// Đọc lại mà không đưa màn về khung xương. Lỗi tạm thời giữ nguyên lịch cũ, không đặt lỗi (tránh màn báo
  /// hai lần); chuyến hoặc lịch không còn thì đặt lỗi đó. Đang đọc dở thì dùng chung một lần đọc.
  Future<Result<Itinerary>> reload() => _reading ??= _read().whenComplete(() => _reading = null);

  Future<Result<Itinerary>> _read() async {
    final repository = ref.read(itineraryRepositoryProvider);
    final unclear = ref.read(unclearSavesProvider(tripId).notifier);
    final result = await repository.load(tripId);
    if (!ref.mounted) return result;
    switch (result) {
      case Ok(:final value):
        unclear.reconcile(value);
        state = AsyncData(value);
      case Err(:final failure):
        if (isItineraryGone(failure)) state = AsyncError(failure, StackTrace.current);
    }
    return result;
  }

  /// Gửi [draft]; xong thì state là lịch trong phản hồi. Đang lưu dở thì lần gọi này bị bỏ qua (`null`).
  ///
  /// [unclear] được ghi **trước khi** gửi. `200` xoá mọi bản ghi; 4xx ở lần gửi đầu của thân đó xoá bản ghi của
  /// nó; kết quả chưa rõ, hoặc 4xx khi gửi lại (lần trước có thể đã vào), thì giữ.
  Future<Result<Itinerary>?> save(ItinerarySaveDraft draft, {UnclearSave? unclear}) async {
    if (_saving) return null;
    _saving = true;
    final records = ref.read(unclearSavesProvider(tripId).notifier);
    final firstSend = unclear != null && !records.contains(unclear);
    if (unclear != null) records.add(unclear);
    try {
      final result = await ref.read(itinerarySaveRepositoryProvider).saveActivities(tripId, draft);
      switch (result) {
        case Ok(:final value):
          records.clear();
          if (ref.mounted) state = AsyncData(value);
        case Err(:final failure):
          if (firstSend && !isOutcomeUnknown(failure)) records.remove(unclear);
      }
      return result;
    } finally {
      _saving = false;
    }
  }
}

/// Các lần lưu chưa rõ kết quả của một chuyến (TASK-032 §6 luật 6). Không `autoDispose`: còn khi đóng tấm hay
/// rời RD-63; tắt app thì mất (§11 A9).
final unclearSavesProvider = NotifierProvider.family<UnclearSaves, List<UnclearSave>, String>(UnclearSaves.new);

class UnclearSaves extends Notifier<List<UnclearSave>> {
  UnclearSaves(this.tripId);

  final String tripId;

  @override
  List<UnclearSave> build() => const [];

  bool contains(UnclearSave record) => state.contains(record);

  void add(UnclearSave record) {
    if (!state.contains(record)) state = [...state, record];
  }

  void remove(UnclearSave record) => state = [
    for (final r in state)
      if (r != record) r,
  ];

  void clear() => state = const [];

  /// Hàm đối chiếu chung của `build()`, `reload()`: bỏ bản ghi đã rõ, trả các lần đã vào lịch.
  List<UnclearSave> reconcile(Itinerary current) {
    if (state.isEmpty) return const [];
    final checks = [for (final r in state) (record: r, check: r.checkAgainst(current))];
    state = [
      for (final c in checks)
        if (c.check == SaveCheck.pending) c.record,
    ];
    return [
      for (final c in checks)
        if (c.check == SaveCheck.saved) c.record,
    ];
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

final itineraryNoticeProvider = NotifierProvider.family<ItineraryNotice, SaveNotice?, String>(ItineraryNotice.new);

class ItineraryNotice extends Notifier<SaveNotice?> {
  ItineraryNotice(this.tripId);

  final String tripId;

  @override
  SaveNotice? build() => null;

  void show(SaveNotice notice) => state = notice;

  /// Lấy ra và xoá: mỗi câu chỉ hiện một lần.
  SaveNotice? take() {
    final notice = state;
    if (notice != null) state = null;
    return notice;
  }
}
