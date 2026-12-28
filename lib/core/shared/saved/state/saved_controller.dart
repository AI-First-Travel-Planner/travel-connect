import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../../community/state/community_providers.dart';
import '../domain/saved_models.dart';
import '../domain/saved_repository.dart';

// Mặc định ném lỗi: quên gắn ở `data_overrides.dart` là biết ngay.
final savedRepositoryProvider = Provider<SavedRepository>((ref) => throw UnimplementedError('savedRepositoryProvider'));

/// Mã lỗi khi nơi không còn (community-api §4): bỏ nơi khỏi danh sách (TASK-148 §7).
const placeNotFoundCode = 'COMMUNITY_PLACE_NOT_FOUND';

/// Nơi đã lưu của phiên, lưu gần nhất trước, kèm các nơi đang có lệnh lưu hoặc bỏ lưu chạy.
@immutable
class SavedPlaces {
  const SavedPlaces({this.items = const [], this.busy = const {}});

  final List<SavedPlace> items;
  final Set<String> busy;

  SavedPlace? of(String placeId) => items.where((p) => p.id == placeId).firstOrNull;
  bool isBusy(String placeId) => busy.contains(placeId);
}

/// Danh sách nơi đã lưu dùng chung (FR-T148-1, §11 D1): RD-06 và Đã lưu cùng đọc một chỗ, lưu ở đâu cũng đổi ở đây.
/// Không tự huỷ, để mở lại trong phiên không tải lại (TC-T148-20). Đổi tài khoản thì dựng lại.
final savedPlacesProvider = AsyncNotifierProvider<SavedPlacesController, SavedPlaces>(SavedPlacesController.new);

/// Lưu, bỏ lưu đổi ngay trên màn; lỗi thì trả lại như cũ và trả [Failure] cho màn báo, `null` là xong.
class SavedPlacesController extends AsyncNotifier<SavedPlaces> {
  static const pageSize = 50;

  /// Đổi mỗi lần dựng lại, để kết quả của tài khoản trước không ghi vào trạng thái mới.
  Object _session = Object();

  @override
  Future<SavedPlaces> build() async {
    ref.watch(communitySessionProvider);
    final repo = ref.watch(savedRepositoryProvider);
    _session = Object();
    final byId = <String, SavedPlace>{};
    // Lật tới hết `total` hoặc trang rỗng; không có trần số trang (§11 A2). `offset` theo máy chủ, không theo số mục
    // còn lại sau khi bỏ mục lạ.
    for (var offset = 0;; offset += pageSize) {
      switch (await repo.fetchPlaces(limit: pageSize, offset: offset)) {
        case Err(:final failure):
          throw failure;
        case Ok(:final value):
          for (final p in value.items) {
            byId.putIfAbsent(p.id, () => p);
          }
          if (value.items.isEmpty || offset + pageSize >= value.total) return SavedPlaces(items: _sorted(byId.values));
      }
    }
  }

  /// Lưu mới hoặc thay ghi chú bằng [note]. Nơi đang có lệnh chạy, hoặc chưa biết trạng thái lưu, thì bỏ qua.
  Future<Failure?> save(SavedPlace place, {String? note}) async {
    final current = state.value;
    if (current == null || current.isBusy(place.id)) return null;
    final session = _session;
    final before = current.of(place.id);
    final trimmed = trimNote(note);
    _write(place.id, place.copyWith(note: trimmed, savedAt: DateTime.now().toUtc()), busy: true);
    final result = await ref.read(savedRepositoryProvider).savePlace(place.id, trimmed);
    if (!_isCurrent(session)) return null;
    switch (result) {
      case Ok(:final value):
        _write(place.id, value, busy: false);
        return null;
      case Err(:final failure):
        _write(place.id, _isNotFound(failure) ? null : before, busy: false);
        return failure;
    }
  }

  /// Bỏ lưu. Lỗi thì nơi trở lại với ghi chú cũ; nơi không còn (`404`) thì vẫn bỏ.
  Future<Failure?> remove(String placeId) async {
    final current = state.value;
    final before = current?.of(placeId);
    if (current == null || before == null || current.isBusy(placeId)) return null;
    final session = _session;
    _write(placeId, null, busy: true);
    final result = await ref.read(savedRepositoryProvider).unsavePlace(placeId);
    if (!_isCurrent(session)) return null;
    switch (result) {
      case Ok():
        _write(placeId, null, busy: false);
        return null;
      case Err(:final failure):
        _write(placeId, _isNotFound(failure) ? null : before, busy: false);
        return failure;
    }
  }

  bool _isCurrent(Object session) => ref.mounted && identical(session, _session);

  static bool _isNotFound(Failure failure) => failure is ApiFailure && failure.code == placeNotFoundCode;

  void _write(String placeId, SavedPlace? place, {required bool busy}) {
    final current = state.requireValue;
    final items = [for (final p in current.items) if (p.id != placeId) p, ?place];
    state = AsyncData(SavedPlaces(
      items: _sorted(items),
      busy: busy ? {...current.busy, placeId} : ({...current.busy}..remove(placeId)),
    ));
  }

  static List<SavedPlace> _sorted(Iterable<SavedPlace> items) =>
      [...items]..sort((a, b) => b.savedAt.compareTo(a.savedAt));
}

/// Lịch trình đã lưu đã tải, theo trang (FR-T148-3).
@immutable
class SavedTrips {
  const SavedTrips({
    required this.items,
    required this.total,
    required this.nextOffset,
    this.isLoadingMore = false,
    this.moreFailure,
  });

  final List<SavedTrip> items;

  /// `pagination.total` lúc tải trang đầu.
  final int total;

  /// `offset` của trang kế, theo máy chủ.
  final int nextOffset;
  final bool isLoadingMore;

  /// Lỗi của trang sau; các mục đã có vẫn giữ.
  final Failure? moreFailure;

  bool get hasMore => nextOffset < total;

  SavedTrips copyWith({List<SavedTrip>? items, int? nextOffset, bool? isLoadingMore, Failure? moreFailure}) => SavedTrips(
        items: items ?? this.items,
        total: total,
        nextOffset: nextOffset ?? this.nextOffset,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        moreFailure: moreFailure,
      );
}

/// Tải lại mỗi lần mở Đã lưu, để chuyến vừa lưu ở bảng tin có mặt. Bỏ lưu đi qua `communityInteractionsProvider`
/// (TASK-109), màn ẩn mục có `isSaved` trong phiên là `false`.
final savedTripsProvider =
    AsyncNotifierProvider.autoDispose<SavedTripsController, SavedTrips>(SavedTripsController.new);

class SavedTripsController extends AsyncNotifier<SavedTrips> {
  static const pageSize = 20;

  Object _session = Object();

  @override
  Future<SavedTrips> build() async {
    ref.watch(communitySessionProvider);
    final repo = ref.watch(savedRepositoryProvider);
    _session = Object();
    return switch (await repo.fetchTrips(limit: pageSize, offset: 0)) {
      Ok(:final value) => SavedTrips(items: value.items, total: value.total, nextOffset: pageSize),
      Err(:final failure) => throw failure,
    };
  }

  /// Tải trang kế; đang tải hoặc đã hết thì thôi.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.isLoadingMore || !current.hasMore) return;
    final session = _session;
    state = AsyncData(current.copyWith(isLoadingMore: true));
    final result = await ref.read(savedRepositoryProvider).fetchTrips(limit: pageSize, offset: current.nextOffset);
    if (!ref.mounted || !identical(session, _session)) return;
    final latest = state.requireValue;
    state = AsyncData(switch (result) {
      Ok(:final value) => latest.copyWith(
          items: [
            ...latest.items,
            for (final t in value.items)
              if (!latest.items.any((old) => old.post.id == t.post.id)) t,
          ],
          nextOffset: current.nextOffset + pageSize,
          isLoadingMore: false,
        ),
      Err(:final failure) => latest.copyWith(isLoadingMore: false, moreFailure: failure),
    });
  }
}
