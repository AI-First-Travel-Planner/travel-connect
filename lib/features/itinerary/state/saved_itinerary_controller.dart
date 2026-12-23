import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../data/itinerary_repository_provider.dart';
import '../domain/itinerary.dart';

/// Lịch đã lưu của một chuyến trên máy chủ cho RD-63 (TASK-051 FR-T051-2). Lỗi ném nguyên `Failure` để màn
/// tách trạng thái. `autoDispose`: mỗi lần mở RD-63 đọc lại, không giữ bản cũ giữa hai lần mở (§6 luật 6).
final savedItineraryProvider = FutureProvider.autoDispose.family<Itinerary, String>(
  (ref, tripId) async => switch (await ref.watch(itineraryRepositoryProvider).load(tripId)) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  },
  dependencies: [itineraryRepositoryProvider],
);
