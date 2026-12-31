import '../../../core/models/models.dart';
import '../../../core/shared/activity_extras/domain/activity_extras_lookup.dart';

/// Tên các nơi trong [current] sẽ mất ghi chú, ngân sách, dự phòng khi chọn [option] (itinerary-api v0.21 §2.6). Mỗi
/// lần có mặt trong phương án giữ được một hoạt động cũ. Nơi tự thêm không có `placeId` ở phương án thì đối chiếu tên.
List<String> lostExtras(PlanOption option, List<ActivityWithExtras> current) {
  final left = [for (final day in option.days) ...day.stops];
  final lost = <String>{};
  for (final (:placeId, :placeName) in current) {
    final at = left.indexWhere((s) => s.placeId == null ? s.name == placeName : s.placeId == placeId);
    if (at < 0) {
      lost.add(placeName);
    } else {
      left.removeAt(at);
    }
  }
  return lost.toList();
}
