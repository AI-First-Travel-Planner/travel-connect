import '../domain/place_detail.dart';
import 'dto/place_dto.dart';

/// Đổi DTO sang domain. Enum `type`, `status`, `unit` lạ thì ném [FormatException]: sai hình dạng contract,
/// `ApiClient` đổi thành `ServerFailure`. `category`, `diningCategory` lạ thì coi như `null` (`place-api.md` §3.1).
PlaceDetail toPlaceDetail(PlaceDetailDto dto) =>
    PlaceDetail(place: toPlaceInfo(dto.place), introduction: dto.introduction?.text, phone: _phone(dto.phone));

NearbyPlace toNearbyPlace(NearbyPlaceDto dto) =>
    NearbyPlace(place: toPlaceInfo(dto.place), distanceMeters: dto.distanceMeters);

PlaceInfo toPlaceInfo(PlaceDto dto) => PlaceInfo(
  id: dto.id,
  kind: _kind(dto.type),
  name: dto.name,
  address: dto.address,
  category: _category(dto.category),
  // Sai contract (`diningCategory` ở nơi không phải `dining`) thì theo `type`, bỏ qua loại quán (TASK-119 §6.1).
  diningCategory: _kind(dto.type) == PlaceKind.dining ? _diningCategory(dto.diningCategory) : null,
  coordinates: switch (dto.coordinates) {
    final c? => PlaceCoordinates(lat: c.lat, lng: c.lng),
    null => null,
  },
  dishes: dto.dishes,
  openingHours: PlaceOpeningHours(
    isKnown: _known(dto.openingHours.status),
    weekly: dto.openingHours.weekly == null
        ? null
        : [
            for (final d in dto.openingHours.weekly!)
              PlaceDayHours(
                dayOfWeek: d.dayOfWeek,
                isClosed: d.isClosed,
                periods: [for (final p in d.periods) PlacePeriod(p.open, p.close)],
              ),
          ],
    closedDates: dto.openingHours.closedDates,
  ),
  visitDuration: PlaceVisitDuration(
    minutes: dto.visitDuration.minutes,
    isKnown: _known(dto.visitDuration.status),
    source: dto.visitDuration.source,
  ),
  price: PlacePrice(
    amountVnd: dto.price.amountVnd,
    isKnown: _known(dto.price.status),
    unit: _unit(dto.price.unit),
    updatedAt: _instant(dto.price.updatedAt),
  ),
  rating: dto.rating,
  ratingCount: dto.ratingCount,
  updatedAt: _instant(dto.updatedAt),
);

PlaceKind _kind(String value) => switch (value) {
  'attraction' => PlaceKind.attraction,
  'lodging' => PlaceKind.lodging,
  'dining' => PlaceKind.dining,
  _ => throw FormatException('type lạ', value),
};

PlaceCategory? _category(String? value) => switch (value) {
  'beach' => PlaceCategory.beach,
  'museum' => PlaceCategory.museum,
  'temple_church' => PlaceCategory.templeChurch,
  'park_nature' => PlaceCategory.parkNature,
  'market_shopping' => PlaceCategory.marketShopping,
  'bridge' => PlaceCategory.bridge,
  'entertainment' => PlaceCategory.entertainment,
  'landmark' => PlaceCategory.landmark,
  _ => null,
};

DiningCategory? _diningCategory(String? value) => switch (value) {
  'restaurant' => DiningCategory.restaurant,
  'cafe' => DiningCategory.cafe,
  'street_food' => DiningCategory.streetFood,
  'seafood' => DiningCategory.seafood,
  'dessert_drinks' => DiningCategory.dessertDrinks,
  'bar' => DiningCategory.bar,
  _ => null,
};

/// Cắt khoảng trắng hai đầu; rỗng thì coi như không có số (TASK-119 FR-T119-1).
String? _phone(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

bool _known(String status) => switch (status) {
  'known' => true,
  'unknown' => false,
  _ => throw FormatException('status lạ', status),
};

PriceUnit _unit(String value) => switch (value) {
  'per_person' => PriceUnit.perPerson,
  'per_room_night' => PriceUnit.perRoomNight,
  _ => throw FormatException('unit lạ', value),
};

/// Thời điểm ISO UTC; đọc không được thì bỏ, không làm hỏng cả bản ghi (§6.5).
DateTime? _instant(String? value) => value == null ? null : DateTime.tryParse(value)?.toUtc();
