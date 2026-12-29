import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../data/itinerary_repository_provider.dart';
import '../domain/itinerary.dart';
import '../domain/place_suggestions.dart';

/// [anchorId] là nơi làm mốc; `null` khi ngày chưa có nơi nào làm mốc được.
typedef PlaceSuggestionQuery = ({String destinationId, String? anchorId, ActivityKind type});

/// [nearAnchor] sai là danh sách của cả điểm đến, không có khoảng cách.
typedef PlaceSuggestions = ({List<SuggestedPlace> places, bool nearAnchor});

/// Nơi cho một dải gợi ý của RD-63. Lỗi thì thành rỗng: dải ẩn, lịch vẫn mở (AC-6).
final placeSuggestionsProvider = FutureProvider.autoDispose.family<PlaceSuggestions, PlaceSuggestionQuery>((
  ref,
  query,
) async {
  final repository = ref.watch(placeSuggestionRepositoryProvider);
  if (query.anchorId case final anchor?) {
    if (await repository.nearPlace(anchor, query.type) case Ok(:final value) when value.isNotEmpty) {
      return (places: value, nearAnchor: true);
    }
  }
  return switch (await repository.inDestination(query.destinationId, query.type)) {
    Ok(:final value) => (places: value, nearAnchor: false),
    Err() => (places: const <SuggestedPlace>[], nearAnchor: false),
  };
}, retry: (_, _) => null);

/// Chuyến công khai của người khác tới một điểm đến. Lỗi thì thành rỗng, như trên.
final destinationTripsProvider = FutureProvider.autoDispose.family<List<SharedTripPost>, String>(
  (ref, destinationId) async => switch (await ref.watch(feedRepositoryProvider).fetchTripsTo(destinationId)) {
    Ok(:final value) => [
      for (final post in value)
        if (!post.isMine) post,
    ],
    Err() => const [],
  },
  retry: (_, _) => null,
);
