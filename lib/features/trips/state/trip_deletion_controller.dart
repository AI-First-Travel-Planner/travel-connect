import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';

final tripDeletionControllerProvider = Provider.family<TripDeletionController, LocalTripSource>((
  ref,
  source,
) {
  return TripDeletionController(ref.watch(tripManageRepositoryProvider(source)), () {
    if (ref.mounted) ref.invalidate(tripListControllerProvider(source));
  });
});

class TripDeletionController {
  TripDeletionController(this.repository, this.refresh);
  final TripManageRepository repository;
  final void Function() refresh;
  final _busy = <String>{};

  Future<Result<DeletedTrip?>?> request(String id, Future<bool> Function(TripDeletionPreview) confirm) async {
    if (!_busy.add(id)) return null;
    try {
      final result = await repository.fetchDeletionPreview(id);
      if (result case Err(:final failure)) {
        _refreshIfStale(failure);
        return Err(failure);
      }
      final preview = (result as Ok<TripDeletionPreview>).value;
      if (preview.tripId != id) return const Err(ServerFailure());
      if (!await confirm(preview)) return null;
      final deleted = await repository.deleteTrip(id);
      if (deleted case Err(:final failure)) {
        _refreshIfStale(failure);
        if (failure is ApiFailure && failure.code == 'TRIP_NOT_FOUND') {
          // Chuyến đã bị xoá ở nơi khác, máy chủ không trả thời điểm xoá.
          return const Ok(null);
        }
      } else {
        refresh();
      }
      return deleted;
    } finally {
      _busy.remove(id);
    }
  }

  void _refreshIfStale(Failure failure) {
    if (failure is ApiFailure && (failure.code == 'TRIP_NOT_OWNER' || failure.code == 'TRIP_NOT_FOUND')) {
      refresh();
    }
  }
}
