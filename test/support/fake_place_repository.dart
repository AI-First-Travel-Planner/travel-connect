import 'dart:async';

import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/place/domain/place_detail.dart';
import 'package:travel_connect/features/place/domain/place_repository.dart';

/// Một nơi đủ dữ liệu, giống mẫu `…e0101` của `place-api.md` §5; truyền tham số để tạo ca thiếu.
PlaceInfo placeInfo({
  String id = 'p1',
  PlaceKind kind = PlaceKind.attraction,
  String name = 'Chùa Cầu',
  String? address = 'Nguyễn Thị Minh Khai, Hội An',
  PlaceCategory? category = PlaceCategory.landmark,
  DiningCategory? diningCategory,
  PlaceCoordinates? coordinates = const PlaceCoordinates(lat: 15.877, lng: 108.326),
  List<String>? dishes,
  PlaceOpeningHours? openingHours,
  PlaceVisitDuration visitDuration = const PlaceVisitDuration(minutes: 45, isKnown: true, source: 'nhập tay'),
  PlacePrice? price,
  double? rating = 4.6,
  int? ratingCount = 12850,
  DateTime? updatedAt,
}) => PlaceInfo(
  id: id,
  kind: kind,
  name: name,
  address: address,
  category: category,
  diningCategory: diningCategory,
  coordinates: coordinates,
  dishes: dishes,
  openingHours: openingHours ?? everyDay(const [PlacePeriod('08:00', '17:00')]),
  visitDuration: visitDuration,
  price:
      price ??
      PlacePrice(
        amountVnd: 120000,
        isKnown: true,
        unit: kind == PlaceKind.lodging ? PriceUnit.perRoomNight : PriceUnit.perPerson,
      ),
  rating: rating,
  ratingCount: ratingCount,
  updatedAt: updatedAt,
);

/// Bảy ngày cùng một giờ mở cửa.
PlaceOpeningHours everyDay(List<PlacePeriod> periods) => PlaceOpeningHours(
  isKnown: true,
  weekly: [for (var d = 1; d <= 7; d++) PlaceDayHours(dayOfWeek: d, isClosed: false, periods: periods)],
);

NearbyPlace nearby(
  String id,
  int distanceMeters, {
  String? name,
  PlaceKind kind = PlaceKind.attraction,
  DiningCategory? diningCategory,
}) => NearbyPlace(
  place: placeInfo(id: id, name: name ?? 'Nơi $id', kind: kind, diningCategory: diningCategory),
  distanceMeters: distanceMeters,
);

/// Kho địa điểm trong bộ nhớ của test. Ghi lại mọi lời gọi để test đếm.
class FakePlaceRepository implements PlaceRepository {
  FakePlaceRepository({Map<String, PlaceDetail>? details, Map<PlaceKind, List<NearbyPlace>>? nearbyByKind})
    : details = details ?? {'p1': PlaceDetail(place: placeInfo())},
      nearbyByKind = nearbyByKind ?? {};

  final Map<String, PlaceDetail> details;
  final Map<PlaceKind, List<NearbyPlace>> nearbyByKind;

  /// Có giá trị thì chi tiết trả lỗi này.
  Failure? detailFailure;

  /// Lỗi riêng từng loại nơi gần.
  final nearbyFailures = <PlaceKind, Failure>{};

  /// Có giá trị thì `fetchDetail` đợi tới khi completer xong.
  Completer<void>? detailGate;

  final detailCalls = <String>[];
  final nearbyCalls = <(String, PlaceKind)>[];

  @override
  Future<Result<PlaceDetail>> fetchDetail(String placeId) async {
    detailCalls.add(placeId);
    await detailGate?.future;
    if (detailFailure case final failure?) return Err(failure);
    final detail = details[placeId];
    if (detail == null) {
      return const Err(ApiFailure(code: 'PLACE_NOT_FOUND', messageVi: 'Không tìm thấy địa điểm.'));
    }
    return Ok(detail);
  }

  @override
  Future<Result<List<NearbyPlace>>> fetchNearby(String placeId, PlaceKind type) async {
    nearbyCalls.add((placeId, type));
    if (nearbyFailures[type] case final failure?) return Err(failure);
    return Ok(nearbyByKind[type] ?? const []);
  }
}
