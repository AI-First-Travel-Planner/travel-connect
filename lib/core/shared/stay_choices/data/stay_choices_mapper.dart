import '../../../map/map_types.dart';
import '../domain/stay_choices.dart';
import 'dto/stay_choices_dto.dart';

const _known = 'known';
const _units = {'per_person': StayPriceUnit.perPerson, 'per_room_night': StayPriceUnit.perRoomNight};
final _meals = {for (final m in DiningMeal.values) m.name: m};

/// Xếp theo `rank`. Từ v0.13 `rank` đếm lại theo từng bữa: trùng thì giữ thứ tự máy chủ gửi. Thiếu `rank` xếp cuối.
List<StayChoice> stayChoices(List<StayChoiceDto>? rows) {
  final indexed = (rows ?? const <StayChoiceDto>[]).indexed.toList()
    ..sort((a, b) {
      final (ra, rb) = (a.$2.rank, b.$2.rank);
      if (ra == rb) return a.$1.compareTo(b.$1);
      if (ra == null) return 1;
      if (rb == null) return -1;
      return ra.compareTo(rb);
    });
  return [for (final (_, row) in indexed) ?_choice(row)];
}

/// Chỗ ở theo `destinationId`; điểm đến có mặt mà không có lựa chọn thì danh sách rỗng.
Map<String, List<StayChoice>> lodgingByDestination(List<LodgingOptionsDto>? rows) => {
  for (final row in rows ?? const <LodgingOptionsDto>[]) ?row.destinationId: stayChoices(row.choices),
};

StayChoice? _choice(StayChoiceDto row) {
  final place = row.place;
  final id = place?.id;
  final name = place?.name;
  if (place == null || id == null || name == null) return null;
  final price = place.price;
  final distance = row.distance;
  return StayChoice(
    id: id,
    name: name,
    meal: _meals[row.meal],
    isSelected: row.isSelected ?? false,
    isUsedForCost: row.isUsedForCost ?? false,
    priceVnd: price?.status == _known ? price?.amountVnd : null,
    priceUnit: _units[price?.unit] ?? StayPriceUnit.unknown,
    rating: place.rating,
    ratingCount: place.ratingCount,
    distanceMeters: distance?.status == _known ? distance?.meters : null,
    address: placeAddress(place.address),
    position: placePosition(place.coordinates),
  );
}

/// Địa chỉ đã cắt khoảng trắng; vắng hoặc rỗng là `null`.
String? placeAddress(String? raw) => switch (raw?.trim()) {
  null || '' => null,
  final text => text,
};

/// Thiếu một trong hai số là chưa định vị được.
MapLatLng? placePosition(PlaceCoordinatesDto? raw) => switch (raw) {
  PlaceCoordinatesDto(:final lat?, :final lng?) => MapLatLng(lat, lng),
  _ => null,
};
