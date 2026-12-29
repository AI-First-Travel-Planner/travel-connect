import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/day_destination_provider.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';

/// Nơi mà tab đầu của Khám phá đang hiện bài khi chưa có bảng tin theo vị trí.
sealed class NearbyTarget {
  const NearbyTarget();

  const factory NearbyTarget.city(String destinationId, String name) = NearbyCity;

  /// Không có chuyến đang đi nào có điểm đến.
  static const NearbyTarget none = NearbyNone();
}

class NearbyCity extends NearbyTarget {
  const NearbyCity(this.destinationId, this.name);

  final String destinationId;
  final String name;
}

class NearbyNone extends NearbyTarget {
  const NearbyNone();
}

/// Thành phố của chuyến đang đi (ADR-AP-04 mục 6): chuyến bắt đầu sớm nhất, điểm đến của hôm nay theo lịch,
/// không biết thì điểm đến đầu tiên. Danh sách chuyến lỗi thì ném `Failure` để màn hiện lỗi kèm nút Thử lại.
final nearbyTargetProvider = FutureProvider.autoDispose.family<NearbyTarget, LocalTripSource>(
  (ref, source) async {
    final lookup = ref.watch(dayDestinationLookupProvider);
    final trips = await ref.watch(tripListControllerProvider(source).future);
    final ongoing = [
      for (final t in trips.items)
        if (t.phase == TripPhase.ongoing && !t.isPending && (t.destinations?.isNotEmpty ?? false)) t,
    ]..sort((a, b) {
        final byStart = (a.startDate ?? '').compareTo(b.startDate ?? '');
        return byStart != 0 ? byStart : a.id.compareTo(b.id);
      });
    if (ongoing.isEmpty) return NearbyTarget.none;

    final trip = ongoing.first;
    // Lịch chưa có, lỗi hay lệch dữ liệu đều không làm hỏng tab.
    final today = switch (await lookup.destinationOn(trip.id, vietnamTime())) {
      Ok(:final value) => value,
      Err() => null,
    };
    final stops = [...trip.destinations!]..sort((a, b) => a.order.compareTo(b.order));
    final stop = stops.where((d) => d.destinationId == today).firstOrNull ?? stops.first;
    return NearbyTarget.city(stop.destinationId, stop.name);
  },
  retry: (_, _) => null,
);
