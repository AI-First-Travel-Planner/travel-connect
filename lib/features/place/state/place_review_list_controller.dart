import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../domain/place_review.dart';
import 'place_review_controller.dart';

/// Các trang đánh giá đã tải, mới trước.
@immutable
class PlaceReviewList {
  const PlaceReviewList({
    required this.items,
    required this.total,
    required this.nextOffset,
    this.isEnded = false,
    this.isLoadingMore = false,
    this.moreFailure,
  });

  final List<PlaceReviewEntry> items;

  /// `pagination.total` của trang đầu, tính cả đánh giá của mình (§6 luật 2).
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
  PlaceReviewList copyWith({
    List<PlaceReviewEntry>? items,
    int? nextOffset,
    bool? isEnded,
    bool? isLoadingMore,
    Failure? moreFailure,
  }) => PlaceReviewList(
    items: items ?? this.items,
    total: total,
    nextOffset: nextOffset ?? this.nextOffset,
    isEnded: isEnded ?? this.isEnded,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    moreFailure: moreFailure,
  );
}

@immutable
class PlaceReviewListState {
  const PlaceReviewListState({this.list, this.isReading = false, this.failure});

  /// `null` khi chưa có gì hoặc lần đọc từ đầu gần nhất bị lỗi. Đang đọc lại thì còn danh sách cũ (§6 luật 9).
  final PlaceReviewList? list;

  /// Đang đọc từ trang đầu.
  final bool isReading;

  /// Lỗi của lần đọc từ đầu gần nhất.
  final Failure? failure;
}

/// Đánh giá của mọi người ở một nơi, dùng chung cho khối trên RD-06 và màn "Đánh giá" (FR-T186-1).
/// `autoDispose` theo `placeId`: mở lại trang thì đọc lại.
final placeReviewListProvider = NotifierProvider.autoDispose
    .family<PlaceReviewListController, PlaceReviewListState, String>(PlaceReviewListController.new);

class PlaceReviewListController extends Notifier<PlaceReviewListState> {
  PlaceReviewListController(this.placeId);

  static const pageSize = 20;

  final String placeId;

  /// Đổi mỗi lần đọc từ đầu, để kết quả của lượt trước và của tài khoản trước không ghi vào (§6 luật 4, 7).
  Object _token = Object();

  @override
  PlaceReviewListState build() {
    final session = ref.watch(communitySessionProvider);
    ref.watch(placeReviewRepositoryProvider);
    // Đổi tài khoản đưa `hideRevision` về 0; lúc đó danh sách tự dựng lại, không đọc thêm lần nữa.
    void reread() {
      if (identical(session, ref.read(communitySessionProvider))) reload();
    }

    // `hideRevision` chỉ đổi sau khi máy chủ nhận chặn; danh sách `blocked` đổi sớm hơn nên không nghe (§6 luật 10).
    ref.listen(communityInteractionsProvider.select((s) => s.hideRevision), (_, _) => reread());
    ref.listen(placeReviewRevisionProvider(placeId), (_, _) => reread());
    unawaited(_readFirst());
    return const PlaceReviewListState(isReading: true);
  }

  /// Đọc lại từ trang đầu, giữ danh sách cũ tới khi có kết quả.
  Future<void> reload() {
    state = PlaceReviewListState(list: state.list, isReading: true);
    return _readFirst();
  }

  Future<void> _readFirst() async {
    final token = _token = Object();
    final result = await _fetch(0);
    if (!ref.mounted || !identical(token, _token)) return;
    state = switch (result) {
      Ok(:final value) => PlaceReviewListState(
        list: PlaceReviewList(
          items: _merge(const [], value.items),
          total: value.total,
          nextOffset: pageSize,
          isEnded: value.items.isEmpty,
        ),
      ),
      Err(:final failure) => PlaceReviewListState(failure: failure),
    };
  }

  /// Tải trang kế; đang đọc lại, đang tải hoặc đã hết thì thôi.
  Future<void> loadMore() async {
    final current = state;
    final list = current.list;
    if (list == null || current.isReading || list.isLoadingMore || !list.hasMore) return;
    final token = _token;
    state = PlaceReviewListState(list: list.copyWith(isLoadingMore: true));
    final result = await _fetch(list.nextOffset);
    if (!ref.mounted || !identical(token, _token)) return;
    state = PlaceReviewListState(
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

  Future<Result<CommunityPage<PlaceReviewEntry>>> _fetch(int offset) =>
      ref.read(placeReviewRepositoryProvider).fetchReviews(placeId, limit: pageSize, offset: offset);

  static List<PlaceReviewEntry> _merge(List<PlaceReviewEntry> old, List<PlaceReviewEntry> more) {
    final ids = {for (final entry in old) entry.id};
    return [
      ...old,
      for (final entry in more)
        if (ids.add(entry.id)) entry,
    ];
  }
}
