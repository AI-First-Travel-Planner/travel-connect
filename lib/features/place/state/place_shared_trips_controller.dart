import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/shared_post_revision.dart';
import '../domain/place_shared_trips.dart';

/// Nguồn lịch trình công khai; `lib/core/di/data_overrides.dart` gắn bản nối backend, test gắn bản giả.
final placeSharedTripRepositoryProvider = Provider<PlaceSharedTripRepository>(
  (ref) => throw UnimplementedError('placeSharedTripRepositoryProvider chưa được override'),
);

/// Các trang đã tải.
@immutable
class PlaceSharedTripList {
  const PlaceSharedTripList({
    required this.items,
    required this.total,
    required this.nextOffset,
    this.isEnded = false,
    this.isLoadingMore = false,
    this.moreFailure,
  });

  final List<SharedTripSummary> items;

  /// `pagination.total` của trang đầu: số hiện ở đầu trang, không phải số dòng đã tải (§6 luật 2).
  final int total;

  /// `offset` của trang kế, theo máy chủ.
  final int nextOffset;

  /// Máy chủ đã trả một trang rỗng: hết, dù `total` lớn hơn.
  final bool isEnded;
  final bool isLoadingMore;

  /// Lỗi của trang sau; các dòng đã có vẫn giữ.
  final Failure? moreFailure;

  bool get hasMore => !isEnded && nextOffset < total;

  /// [moreFailure] không truyền thì xoá.
  PlaceSharedTripList copyWith({
    List<SharedTripSummary>? items,
    int? nextOffset,
    bool? isEnded,
    bool? isLoadingMore,
    Failure? moreFailure,
  }) => PlaceSharedTripList(
    items: items ?? this.items,
    total: total,
    nextOffset: nextOffset ?? this.nextOffset,
    isEnded: isEnded ?? this.isEnded,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    moreFailure: moreFailure,
  );
}

@immutable
class PlaceSharedTrips {
  const PlaceSharedTrips({this.list, this.isReading = false, this.failure});

  /// `null` khi chưa có gì hoặc lần đọc từ đầu gần nhất bị lỗi. Đang đọc lại thì còn danh sách cũ.
  final PlaceSharedTripList? list;

  /// Đang đọc từ trang đầu.
  final bool isReading;

  /// Lỗi của lần đọc từ đầu gần nhất.
  final Failure? failure;
}

/// Lịch trình công khai của một nơi ở RD-06. `autoDispose` theo `placeId`: mở lại trang thì đọc lại.
final placeSharedTripsProvider = NotifierProvider.autoDispose
    .family<PlaceSharedTripsController, PlaceSharedTrips, String>(PlaceSharedTripsController.new);

class PlaceSharedTripsController extends Notifier<PlaceSharedTrips> {
  PlaceSharedTripsController(this.placeId);

  static const pageSize = 20;

  final String placeId;

  /// Đổi mỗi lần đọc từ đầu, để kết quả của lượt trước và của tài khoản trước không ghi vào (§6 luật 5).
  Object _token = Object();

  @override
  PlaceSharedTrips build() {
    final session = ref.watch(communitySessionProvider);
    ref.watch(placeSharedTripRepositoryProvider);
    // Đổi tài khoản đưa `hideRevision` về 0; lúc đó trang này tự dựng lại, không đọc thêm lần nữa.
    void reread() {
      if (identical(session, ref.read(communitySessionProvider))) reload();
    }

    ref.listen(communityInteractionsProvider.select((s) => s.hideRevision), (_, _) => reread());
    ref.listen(sharedPostRevisionProvider, (_, _) => reread());
    unawaited(_readFirst());
    return const PlaceSharedTrips(isReading: true);
  }

  /// Đọc lại từ trang đầu, giữ danh sách cũ tới khi có kết quả.
  Future<void> reload() {
    state = PlaceSharedTrips(list: state.list, isReading: true);
    return _readFirst();
  }

  Future<void> _readFirst() async {
    final token = _token = Object();
    final result = await _fetch(0);
    if (!ref.mounted || !identical(token, _token)) return;
    state = switch (result) {
      Ok(:final value) => PlaceSharedTrips(
        list: PlaceSharedTripList(
          items: _merge(const [], value.items),
          total: value.total,
          nextOffset: pageSize,
          isEnded: value.items.isEmpty,
        ),
      ),
      Err(:final failure) => PlaceSharedTrips(failure: failure),
    };
  }

  /// Tải trang kế; đang đọc, đang tải hoặc đã hết thì thôi.
  Future<void> loadMore() async {
    final current = state;
    final list = current.list;
    if (list == null || current.isReading || list.isLoadingMore || !list.hasMore) return;
    final token = _token;
    state = PlaceSharedTrips(list: list.copyWith(isLoadingMore: true));
    final result = await _fetch(list.nextOffset);
    if (!ref.mounted || !identical(token, _token)) return;
    state = PlaceSharedTrips(
      list: switch (result) {
        Ok(:final value) => list.copyWith(
          items: _merge(list.items, value.items),
          nextOffset: list.nextOffset + pageSize,
          isEnded: value.items.isEmpty,
        ),
        Err(:final failure) => list.copyWith(moreFailure: failure),
      },
    );
  }

  Future<Result<CommunityPage<SharedTripSummary>>> _fetch(int offset) =>
      ref.read(placeSharedTripRepositoryProvider).fetch(placeId, limit: pageSize, offset: offset);

  static List<SharedTripSummary> _merge(List<SharedTripSummary> old, List<SharedTripSummary> more) {
    final ids = {for (final trip in old) trip.id};
    return [
      ...old,
      for (final trip in more)
        if (ids.add(trip.id)) trip,
    ];
  }
}
