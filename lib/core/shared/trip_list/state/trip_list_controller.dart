import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../mock/mock_scenario.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/trip_manage.dart';

final tripManageRepositoryProvider = Provider.family<TripManageRepository, LocalTripSource>(
  (ref, source) => throw UnimplementedError(),
);
final tripListControllerProvider = AsyncNotifierProvider.autoDispose
    .family<TripListController, TripListResult, LocalTripSource>(TripListController.new);

class TripListController extends AsyncNotifier<TripListResult> {
  TripListController(this.source);
  final LocalTripSource source;
  @override
  Future<TripListResult> build() {
    ref.watch(mockScenarioProvider);
    void changed() => ref.invalidateSelf();
    source.addListener(changed);
    ref.onDispose(() => source.removeListener(changed));
    return loadTrips(ref.watch(tripManageRepositoryProvider(source)));
  }
}

Future<TripListResult> loadTrips(TripManageRepository repository, {int limit = 50}) async {
  final items = <TripSummary>[];
  final ids = <String>{};
  TripListResult? first;
  while (true) {
    final result = await repository.fetchTrips(limit: limit, offset: items.length);
    if (result case Err(:final failure)) throw failure;
    final page = (result as Ok<TripListResult>).value;
    first ??= page;
    final total = first.pagination.total;
    if (page.pagination.offset != items.length ||
        page.pagination.total != total ||
        page.items.any((t) => !ids.add(t.id)) ||
        items.length + page.items.length > total) {
      throw const ServerFailure();
    }
    items.addAll(page.items);
    if (items.length == total) {
      // Máy chủ không trả counts (staging) và sắp theo updatedAt: tính và sắp lại trên toàn bộ các trang.
      int count(TripPhase group) => items.where((t) => !t.isPending && t.phase == group).length;
      return TripListResult(
        items: sortTripsForList(items),
        counts: (
          ongoing: count(TripPhase.ongoing),
          upcoming: count(TripPhase.upcoming),
          past: count(TripPhase.past),
        ),
        pagination: first.pagination,
      );
    }
    if (page.items.isEmpty) throw const ServerFailure();
  }
}
