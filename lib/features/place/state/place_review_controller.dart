import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../domain/place_review.dart';

/// Nguồn đánh giá; `lib/core/di/data_overrides.dart` gắn bản nối backend, test gắn bản giả.
final placeReviewRepositoryProvider = Provider<PlaceReviewRepository>(
  (ref) => throw UnimplementedError('placeReviewRepositoryProvider chưa được override'),
);

/// Điểm chung và đánh giá của mình ở một nơi.
@immutable
class PlaceReviews {
  const PlaceReviews({required this.overall, required this.mine, required this.isSending});

  /// `null` khi đọc lại sau khi gửi, xoá bị lỗi: số cũ đã sai nên không giữ (§6 luật 3).
  final PlaceReviewSummary? overall;

  /// `null` khi mình chưa chấm. Theo kết quả vừa gửi, không chờ đọc lại.
  final PlaceReview? mine;

  /// Còn lệnh gửi, xoá hoặc Hoàn tác của nơi này đang chạy: khoá sao và nút sửa, vì [mine] sắp cũ. Mở màn viết từ bản cũ
  /// thì lưu, xoá rồi Hoàn tác sẽ ghi đè bản mới (§6 luật 5).
  final bool isSending;
}

/// Đánh giá của một nơi ở RD-06; `null` khi đang tải hoặc đọc lúc mở trang lỗi, khi đó khối ẩn (FR-T184-2).
/// `autoDispose` theo `placeId`: mỗi nơi giữ riêng, mở lại trang thì đọc lại.
final placeReviewProvider = NotifierProvider.autoDispose.family<PlaceReviewController, PlaceReviews?, String>(
  PlaceReviewController.new,
);

class PlaceReviewController extends Notifier<PlaceReviews?> {
  PlaceReviewController(this.placeId);

  final String placeId;

  /// Lần đọc mới nhất; lần cũ về muộn thì bỏ (§6 luật 3).
  Object _latest = Object();

  late PlaceReviewActions _actions;

  @override
  PlaceReviews? build() {
    final session = ref.watch(communitySessionProvider);
    final repo = ref.watch(placeReviewRepositoryProvider);
    _actions = ref.watch(placeReviewActionsProvider);
    final open = _actions._open;
    open[placeId] = this;
    ref.onDispose(() {
      if (identical(open[placeId], this)) open.remove(placeId);
    });
    // Máy chủ tính điểm theo người xem, nên chặn hoặc bỏ chặn xong thì đọc lại (TASK-186 FR-T186-6). Đổi tài khoản đưa
    // `hideRevision` về 0; lúc đó trang tự dựng lại, không đọc thêm lần nữa.
    ref.listen(communityInteractionsProvider.select((s) => s.hideRevision), (_, _) {
      if (identical(session, ref.read(communitySessionProvider))) reread();
    });
    _read(repo, (summary) => summary == null ? null : _reviews(summary, summary.myReview));
    return null;
  }

  /// Đọc lại điểm chung, giữ điểm cũ tới khi có kết quả. Đã biết phần của mình thì giữ, vì có thể vừa gửi.
  Future<void> reread() => _read(ref.read(placeReviewRepositoryProvider), (summary) {
    final known = state;
    if (known != null) return _reviews(summary, known.mine);
    return summary == null ? null : _reviews(summary, summary.myReview);
  });

  Future<void> _read(PlaceReviewRepository repo, PlaceReviews? Function(PlaceReviewSummary? summary) next) async {
    final token = _latest = Object();
    final result = await repo.fetchSummary(placeId);
    if (!ref.mounted || !identical(token, _latest)) return;
    state = next(switch (result) {
      Ok(:final value) => value,
      Err() => null,
    });
  }

  /// Phần của mình đổi ngay, điểm cũ giữ tới khi đọc lại xong.
  void _applyMine(PlaceReview? review) {
    state = _reviews(state?.overall, review);
    unawaited(_read(ref.read(placeReviewRepositoryProvider), (summary) => _reviews(summary, review)));
  }

  /// Lệnh vừa bắt đầu hoặc vừa xong.
  void _syncSending() {
    if (state case final current?) state = _reviews(current.overall, current.mine);
  }

  PlaceReviews _reviews(PlaceReviewSummary? overall, PlaceReview? mine) =>
      PlaceReviews(overall: overall, mine: mine, isSending: _actions._tail.containsKey(placeId));
}

/// Số lần đánh giá của mình ở một nơi đổi trên máy chủ (gửi, sửa, xoá, Hoàn tác); danh sách nghe để đọc lại.
final placeReviewRevisionProvider = NotifierProvider.family<PlaceReviewRevision, int, String>(
  (_) => PlaceReviewRevision(),
);

class PlaceReviewRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

/// Kết quả một lệnh gửi, xoá hoặc Hoàn tác.
sealed class ReviewResult {
  const ReviewResult();
}

final class ReviewDone extends ReviewResult {
  const ReviewDone({this.undo});

  /// Gửi lại đánh giá vừa xoá; `null` khi không có gì để hoàn tác.
  final Future<ReviewResult> Function()? undo;
}

final class ReviewFailed extends ReviewResult {
  const ReviewFailed(this.failure);
  final Failure failure;
}

/// Đã đổi tài khoản: kết quả bỏ đi, không báo gì (§6 luật 7).
final class ReviewDropped extends ReviewResult {
  const ReviewDropped();
}

/// Lệnh gửi, xoá, Hoàn tác. Không tự huỷ và không nghe gì, nên chạy tới cùng kể cả khi đã rời RD-06 (§6 luật 5, 11).
final placeReviewActionsProvider = Provider<PlaceReviewActions>(PlaceReviewActions._);

class PlaceReviewActions {
  PlaceReviewActions._(this._ref);

  final Ref _ref;

  /// Trang đang mở theo `placeId`, để kết quả vào đúng khối.
  final _open = <String, PlaceReviewController>{};

  /// Lệnh cuối của từng nơi. Chạm Hoàn tác lúc lệnh khác còn chạy thì lệnh sau chờ, để máy chủ giữ bản gửi sau.
  final _tail = <String, Future<void>>{};

  Future<ReviewResult> submit(String placeId, {required int stars, String? content}) =>
      _submit(placeId, _session, stars: stars, content: content);

  /// Xoá [current], đánh giá đang hiện; Hoàn tác gửi lại đúng số sao và lời của nó.
  Future<ReviewResult> remove(String placeId, PlaceReview current) {
    final session = _session;
    return _run(
      placeId,
      session,
      (repo) => repo.remove(placeId),
      review: (_) => null,
      undo: (found) =>
          found ? () => _submit(placeId, session, stars: current.stars, content: current.content) : null,
    );
  }

  Future<ReviewResult> _submit(String placeId, Object session, {required int stars, required String? content}) => _run(
    placeId,
    session,
    (repo) => repo.submit(placeId, stars: stars, content: content),
    review: (sent) => sent,
  );

  Future<ReviewResult> _run<T>(
    String placeId,
    Object session,
    Future<Result<T>> Function(PlaceReviewRepository repo) send, {
    required PlaceReview? Function(T value) review,
    Future<ReviewResult> Function()? Function(T value)? undo,
  }) async {
    final previous = _tail[placeId];
    final done = Completer<void>();
    _tail[placeId] = done.future;
    _open[placeId]?._syncSending();
    try {
      await previous;
      if (!_isCurrent(session)) return const ReviewDropped();
      final result = await send(_ref.read(placeReviewRepositoryProvider));
      if (!_isCurrent(session)) return const ReviewDropped();
      switch (result) {
        case Ok(:final value):
          _open[placeId]?._applyMine(review(value));
          _ref.read(placeReviewRevisionProvider(placeId).notifier).bump();
          return ReviewDone(undo: undo?.call(value));
        case Err(:final failure):
          return ReviewFailed(failure);
      }
    } finally {
      if (identical(_tail[placeId], done.future)) _tail.remove(placeId);
      done.complete();
      _open[placeId]?._syncSending();
    }
  }

  Object get _session => _ref.read(communitySessionProvider);

  bool _isCurrent(Object session) => _ref.mounted && identical(session, _session);
}
