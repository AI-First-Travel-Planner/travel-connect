import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/domain/community_repository.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';

const _shown = 10;
const _pageSize = 50;
const _maxPages = 3;

/// RD-01 "Lịch trình mọi người đã đi": chuyến công khai mới nhất của người khác.
/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final homeSharedTripsProvider = FutureProvider.autoDispose<List<SharedTripPost>>(
  (ref) {
    // `read`, không `watch`: hết phiên lúc đang ở Trang chủ thì không gọi thêm lần nữa (BUG-041).
    final repository = ref.read(feedRepositoryProvider);
    // Máy chủ không trả bài đã ẩn nên hoàn tác phải đọc lại. Hết phiên đưa số này về 0, lúc đó không đọc.
    ref.listen(communityInteractionsProvider.select((s) => s.hideRevision), (previous, next) {
      if (next > (previous ?? 0)) ref.invalidateSelf();
    });
    return loadHomeSharedTrips(repository);
  },
  retry: (_, _) => null,
);

/// Bảng tin `GET /community/feed?tab=for_you` trộn bài check-in và cả chuyến của mình, nên đọc tiếp trang sau tới khi đủ
/// thẻ. Trang sau lỗi mà đã có thẻ thì hiện phần đã có.
Future<List<SharedTripPost>> loadHomeSharedTrips(FeedRepository repository) async {
  final trips = <SharedTripPost>[];
  for (var page = 0; page < _maxPages && trips.length < _shown; page++) {
    final offset = page * _pageSize;
    switch (await repository.fetchFeed(FeedTab.forYou, limit: _pageSize, offset: offset)) {
      case Ok(:final value):
        trips.addAll(value.items.whereType<SharedTripPost>().where((post) => !post.isMine));
        if (offset + _pageSize >= value.total) return trips.take(_shown).toList();
      case Err(:final failure):
        if (trips.isEmpty) throw failure;
        return trips;
    }
  }
  return trips.take(_shown).toList();
}
