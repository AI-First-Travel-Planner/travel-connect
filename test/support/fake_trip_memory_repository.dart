import 'dart:async';

import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary/domain/trip_memory.dart';

/// Trả lần lượt [replies], hết thì trả trang rỗng. Ghi `offset` của mỗi lần đọc.
class FakeTripMemoryRepository implements TripMemoryRepository {
  FakeTripMemoryRepository([List<Result<TripMemoryPage>>? replies]) : replies = replies ?? [];

  final List<Result<TripMemoryPage>> replies;
  final offsets = <int>[];

  /// Có thì chờ cổng này rồi mới trả lời.
  Completer<void>? gate;

  @override
  Future<Result<TripMemoryPage>> fetchMemories(String tripId, {required int limit, required int offset}) async {
    offsets.add(offset);
    await gate?.future;
    return replies.isEmpty ? const Ok(TripMemoryPage(items: [], rowCount: 0, total: 0)) : replies.removeAt(0);
  }
}
