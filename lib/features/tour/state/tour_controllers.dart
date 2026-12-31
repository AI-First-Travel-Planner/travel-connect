import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/tour.dart';
import '../domain/tour_repository.dart';

/// Nguồn tour; `lib/core/di/data_overrides.dart` gắn bản nối backend, test gắn bản giả.
final tourRepositoryProvider = Provider<TourRepository>(
  (ref) => throw UnimplementedError('tourRepositoryProvider chưa được override'),
);

/// Danh sách tour của một điểm đến; [q] `null` là chưa tìm.
typedef TourQuery = ({String destinationId, String? q});

/// Các trang đã tải của một danh sách.
@immutable
class TourList {
  const TourList({
    required this.items,
    required this.total,
    required this.nextOffset,
    this.isEnded = false,
    this.isLoadingMore = false,
    this.moreFailure,
  });

  final List<TourSummary> items;

  /// `pagination.total` của lần đọc gần nhất.
  final int total;

  /// `offset` của trang kế, theo máy chủ.
  final int nextOffset;

  /// Máy chủ đã trả một trang rỗng: hết, dù [total] lớn hơn.
  final bool isEnded;
  final bool isLoadingMore;

  /// Lỗi của trang sau; các tour đã có vẫn giữ.
  final Failure? moreFailure;

  bool get hasMore => !isEnded && nextOffset < total;
}

/// Trang đầu là `build`; "Thử lại" là `ref.invalidate`. Lỗi ném ra `Failure` để `StateView.failure` phân loại.
final tourListProvider = AsyncNotifierProvider.autoDispose.family<TourListController, TourList, TourQuery>(
  TourListController.new,
  retry: (_, _) => null,
);

class TourListController extends AsyncNotifier<TourList> {
  TourListController(this.query);

  static const pageSize = 20;

  final TourQuery query;

  @override
  Future<TourList> build() async => switch (await _fetch(ref.watch(tourRepositoryProvider), 0)) {
    Ok(:final value) => _append(const [], value, 0),
    Err(:final failure) => throw failure,
  };

  /// Tải trang kế; đang tải hoặc đã hết thì thôi.
  Future<void> loadMore() async {
    final list = state.value;
    if (list == null || state.isLoading || list.isLoadingMore || !list.hasMore) return;
    TourList same({bool isLoadingMore = false, Failure? moreFailure}) => TourList(
      items: list.items,
      total: list.total,
      nextOffset: list.nextOffset,
      isLoadingMore: isLoadingMore,
      moreFailure: moreFailure,
    );
    final loading = same(isLoadingMore: true);
    state = AsyncData(loading);
    final result = await _fetch(ref.read(tourRepositoryProvider), list.nextOffset);
    // Đã đóng màn, hoặc danh sách vừa đọc lại từ đầu: bỏ trang này.
    if (!ref.mounted || !identical(state.value, loading)) return;
    state = AsyncData(switch (result) {
      Ok(:final value) => _append(list.items, value, list.nextOffset),
      Err(:final failure) => same(moreFailure: failure),
    });
  }

  Future<Result<TourPage>> _fetch(TourRepository repo, int offset) =>
      repo.fetchTours(query.destinationId, q: query.q, limit: pageSize, offset: offset);

  /// Danh sách ở máy chủ có thể đổi giữa hai trang: tour đã có thì không thêm lần nữa.
  static TourList _append(List<TourSummary> old, TourPage page, int offset) {
    final ids = {for (final tour in old) tour.id};
    return TourList(
      items: [
        ...old,
        for (final tour in page.items)
          if (ids.add(tour.id)) tour,
      ],
      total: page.total,
      nextOffset: offset + pageSize,
      isEnded: page.items.isEmpty,
    );
  }
}

/// Chi tiết một tour ở RD-19b. `autoDispose`: mở lại trang thì đọc lại, địa chỉ ảnh ký có hạn.
final tourDetailProvider = FutureProvider.autoDispose.family<Tour, String>((ref, tourId) async {
  final result = await ref.watch(tourRepositoryProvider).fetchTour(tourId);
  return switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };
}, retry: (_, _) => null);
