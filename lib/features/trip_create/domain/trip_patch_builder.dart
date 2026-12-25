import '../../../core/models/models.dart';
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
