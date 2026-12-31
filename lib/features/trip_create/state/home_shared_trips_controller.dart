import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/state/community_providers.dart';

/// RD-01 "Lịch trình mọi người đã đi": chuyến công khai mới nhất, `GET /community/feed?tab=for_you`.
/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final homeSharedTripsProvider = FutureProvider.autoDispose<List<SharedTripPost>>(
  (ref) async => switch (await ref.watch(feedRepositoryProvider).fetchFeed(FeedTab.forYou, limit: 10)) {
    Ok(:final value) => value.items.whereType<SharedTripPost>().toList(),
    Err(:final failure) => throw failure,
  },
  retry: (_, _) => null,
);
