import '../../../core/map/map_types.dart';
import '../../../core/models/models.dart';
import '../domain/trip_map.dart';
import 'dto/trip_map_dto.dart';

const _polyline5 = 'polyline5';
const _available = 'available';

const _types = {
  'attraction': TripMapPlaceType.attraction,
  'dining': TripMapPlaceType.dining,
  'lodging': TripMapPlaceType.lodging,
};

const _modes = {
  'walking': StopTravel.walking,
  'motorbike': StopTravel.motorbike,
  'private_car': StopTravel.car,
  'coach': StopTravel.coach,
  'train': StopTravel.train,
  'ferry': StopTravel.ferry,
  'plane': StopTravel.plane,
  'taxi_ride_hailing': StopTravel.taxi,
};

/// Ghép bản đồ với lịch theo `activityId` và `legId`. Ném [FormatException] khi ngày sai dạng; repository bắt lại.
/// Giá trị lạ (`type`, `transportMode`), đoạn vắng, polyline hỏng đều thành `null`, không làm hỏng cả bản đồ.
TripMap tripMapFromDtos(ItineraryMapDto map, MapItineraryDto itinerary) {
  final itineraryDays = {for (final d in itinerary.days) d.date: d};
  final activities = {for (final d in itinerary.days) for (final a in d.activities) a.id: a};
  final legs = [for (final d in itinerary.days) ...d.legs];
  final legsById = {for (final l in legs) l.id: l};
  final decodePolylines = map.polylineEncoding == _polyline5;

  final days = <TripMapDay>[];
  for (var i = 0; i < map.days.length; i++) {
    final day = map.days[i];
    final stops = _stops(day, activities);
    final segments = <TripMapSegment>[];
    for (var s = 0; s + 1 < stops.length; s++) {
      final from = stops[s].activityId;
      final to = stops[s + 1].activityId;
      final segment = day.segments.where((e) => e.fromActivityId == from && e.toActivityId == to).firstOrNull;
      // Hai lời gọi có thể rơi vào hai lần tính chặng khác nhau: `legId` không khớp thì ghép theo cặp nơi.
      final leg =
          legsById[segment?.legId] ?? legs.where((e) => e.fromActivityId == from && e.toActivityId == to).firstOrNull;
      segments.add(
        TripMapSegment(
          fromActivityId: from,
          toActivityId: to,
          hasLeg: leg != null,
          routePoints: decodePolylines ? _route(segment) : null,
          mode: _modes[leg?.transportMode],
          minutes: leg?.duration?.minutes,
          meters: leg?.distance?.meters,
          sourceName: leg?.source?.name,
          isEstimate: leg?.source?.isEstimate ?? false,
        ),
      );
    }
    days.add(
      TripMapDay(
        date: DateTime.parse(day.date),
        dayNumber: itineraryDays[day.date]?.dayIndex ?? i + 1,
        stops: stops,
        segments: segments,
      ),
    );
  }
  return TripMap(days: days, mapVersionMatches: map.itineraryVersion == itinerary.version);
}

/// `points` và `unlocatable` dùng chung một dãy `order`: gộp lại theo `order`, giữ thứ tự đến của máy chủ khi trùng.
List<TripMapStop> _stops(MapDayDto day, Map<String, MapActivityDto> activities) {
  final stops = <TripMapStop>[
    for (final p in day.points)
      _stop(p.order, p.activityId, p.placeId, p.name, p.type, activities, p.coordinates == null ? null : MapLatLng(p.coordinates!.lat, p.coordinates!.lng)),
    for (final u in day.unlocatable) _stop(u.order, u.activityId, u.placeId, u.name, u.type, activities, null),
  ];
  final indexed = [for (var i = 0; i < stops.length; i++) (i, stops[i])]
    ..sort((a, b) {
      final byOrder = a.$2.order.compareTo(b.$2.order);
      return byOrder != 0 ? byOrder : a.$1.compareTo(b.$1);
    });
  return [for (final e in indexed) e.$2];
}

TripMapStop _stop(
  int order,
  String activityId,
  String? placeId,
  String name,
  String? type,
  Map<String, MapActivityDto> activities,
  MapLatLng? position,
) {
  final activity = activities[activityId];
  return TripMapStop(
    activityId: activityId,
    order: order,
    name: name,
    placeId: _trimmed(placeId),
    type: _types[type],
    position: position,
    startTime: activity?.startTime,
    rating: activity?.place?.rating,
    ratingCount: activity?.place?.ratingCount,
    address: _trimmed(activity?.place?.address),
  );
}

/// Cắt khoảng trắng hai đầu; rỗng thì `null`. Không cắt độ dài (địa chỉ theo contract: ≤ 255 ký tự, giao diện tự cắt bằng "…").
String? _trimmed(String? raw) {
  final trimmed = raw?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

/// Chỉ vẽ đoạn `available` có polyline giải mã được; còn lại `null`, không nối đường thẳng thay.
List<MapLatLng>? _route(MapSegmentDto? segment) {
  final encoded = segment?.encodedPolyline;
  if (segment == null || segment.status != _available || encoded == null || encoded.isEmpty) return null;
  try {
    final points = decodePolyline5(encoded);
    return points.isEmpty ? null : points;
  } on FormatException {
    return null;
  }
}
