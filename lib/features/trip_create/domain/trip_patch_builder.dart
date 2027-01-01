import '../../../core/models/models.dart';
import '../../../core/shared/assistant_proposal/domain/partial_trip.dart';
import '../../../core/shared/assistant_proposal/domain/planned_trip.dart';
import 'trip_detail.dart';
import 'trip_draft_mapper.dart';
import 'trip_input.dart';

/// Nháp RD-31 của chuyến đã tải. Giá trị mà màn không có chip tương ứng thì bỏ trống trên màn.
TripDraft draftFromTrip(TripDetail trip) => TripDraft(
  destinations: [
    for (final s in trip.destinations) Destination(id: s.destinationId, name: s.name, province: ''),
  ],
  start: trip.startDate,
  end: trip.endDate,
  budget: trip.budgetVnd,
  goTime: trip.goTime,
  backTime: trip.backTime,
  people: trip.travelerCount,
  likes: _indices(trip.interests, interestCodes),
  near: _indices([?trip.preferredTransport], nearTransportCodes),
  far: _indices([?trip.intercityTransport], farTransportCodes),
);

/// Nháp RD-31 của chuyến mới từ thông tin La Cà đã gom (TASK-210). Mã lạ thì bỏ; phương tiện giữa các thành phố chỉ
/// có nghĩa khi từ 2 nơi (FR-T025-6).
TripDraft draftFromPlannedTrip(PlannedTrip plan) => TripDraft(
  destinations: [for (final d in plan.destinations) Destination(id: d.id, name: d.name, province: '')],
  start: plan.startDate,
  end: plan.endDate,
  budget: plan.budgetVnd,
  goTime: plan.departureTime,
  backTime: plan.returnTime,
  people: plan.travelerCount,
  likes: _indices(plan.interests, interestCodes),
  near: _indices([?plan.preferredTransport], nearTransportCodes),
  far: plan.destinations.length < 2 ? {} : _indices([?plan.intercityTransport], farTransportCodes),
);

/// Phần đã có ở cuộc hỏi chung thành nháp RD-31, phần thiếu để trống (TASK-211). Nơi chưa có `id` thì RD-31 tra danh
/// mục theo tên khi gửi.
TripDraft draftFromPartialTrip(PartialTrip trip) => TripDraft(
  destinations: [for (final d in trip.destinations) Destination(id: d.id, name: d.name, province: '')],
  start: trip.startDate,
  end: trip.endDate,
  budget: trip.budgetVnd,
  goTime: trip.departureTime,
  backTime: trip.returnTime,
  people: trip.travelerCount,
  likes: _indices(trip.interests, interestCodes),
  near: _indices([?trip.preferredTransport], nearTransportCodes),
  far: trip.destinations.length < 2 ? {} : _indices([?trip.intercityTransport], farTransportCodes),
);

Set<int> _indices(List<String> codes, List<String> table) => {
  for (var i = 0; i < table.length; i++)
    if (codes.contains(table[i])) i,
};

/// Merge patch của FR-T026-3; `null` khi không đổi gì.
///
/// So nháp với **nháp dựng từ bản đã tải**, không so với giá trị thô: giá trị máy chủ mà màn không hiện được
/// (vd phương tiện liên tỉnh nằm ở ô nội thành) nhờ vậy không bị gửi `null` khi người dùng không đụng tới.
TripPatch? tripPatchFrom(TripDetail loaded, TripDraft draft) {
  final before = _input(draftFromTrip(loaded));
  final after = _input(draft);
  final changes = <String, Object?>{
    if (!_same(before.destinationIds, after.destinationIds)) 'destinationIds': after.destinationIds,
    if (before.startDate != after.startDate) 'startDate': after.startDate,
    if (before.endDate != after.endDate) 'endDate': after.endDate,
    if (before.budgetVnd != after.budgetVnd) 'budgetVnd': after.budgetVnd,
    if (before.departureTime != after.departureTime) 'departureTime': after.departureTime,
    if (before.returnTime != after.returnTime) 'returnTime': after.returnTime,
    if (before.travelerCount != after.travelerCount) 'travelerCount': after.travelerCount,
    if (!_same(before.interests, after.interests)) 'interests': after.interests,
    if (before.preferredTransport != after.preferredTransport) 'preferredTransport': after.preferredTransport,
    if (before.intercityTransport != after.intercityTransport) 'intercityTransport': after.intercityTransport,
  };
  return changes.isEmpty ? null : TripPatch(version: loaded.version, changes: changes);
}

/// Dùng lại mapper của chuyến mới. Màn sửa chỉ chọn nơi từ danh mục máy chủ nên nơi nào cũng có `id`.
TripInput _input(TripDraft draft) => switch (tripInputFromDraft(draft, const [])) {
  TripInputReady(:final input) => input,
  TripInputUnsupported(:final names) => throw StateError('Nơi không có id danh mục: ${names.length}'),
};

bool _same(List<String>? a, List<String>? b) {
  if (a == null || b == null) return a == b;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
