import '../../../core/map/map_types.dart';
import '../../../core/models/models.dart';
import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import '../domain/recap_film.dart';
import 'dto/recap_dto.dart';

/// Phim nhìn lại dựng từ hai GET mà RD-56 cũng đọc, ghép theo `activityId` (TASK-043 FR-T043-1).
class RemoteRecapRepository implements RecapRepository {
  const RemoteRecapRepository(this._client);

  final ApiClient _client;

  @override
  Future<Result<RecapFilm>> load(String tripId) async {
    final first = await _fetch(tripId);
    if (first case Ok(value: (:final film, versionsMatch: false))) {
      // Lịch vừa đổi giữa hai lời gọi: tải lại đúng một lần; vẫn lệch hay lỗi thì dùng dữ liệu đang có (như RD-56).
      return switch (await _fetch(tripId)) {
        Ok(:final value) => Ok(value.film),
        Err() => Ok(film),
      };
    }
    return switch (first) {
      Ok(:final value) => Ok(value.film),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<({RecapFilm film, bool versionsMatch})>> _fetch(String tripId) async {
    final (map, itinerary) = await (
      _client.get(
        '/api/app/v1/routing/trips/$tripId/itinerary/map',
        parse: (data) => RecapMapDto.fromJson(data! as Map<String, dynamic>),
      ),
      _client.get(
        '/api/app/v1/itinerary/trips/$tripId/itinerary',
        parse: (data) => RecapItineraryDto.fromJson(data! as Map<String, dynamic>),
      ),
    ).wait;
    return switch ((map, itinerary)) {
      (Err(:final failure), _) || (_, Err(:final failure)) => Err(failure),
      (Ok(value: final m), Ok(value: final i)) => Ok((
        film: _filmFrom(m, i),
        versionsMatch: m.itineraryVersion == i.version,
      )),
    };
  }
}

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

/// Nơi không có toạ độ và ngày không còn nơi nào bị bỏ. Giá trị lạ thành `null`, không làm hỏng cả phim.
RecapFilm _filmFrom(RecapMapDto map, RecapItineraryDto itinerary) {
  final itineraryDays = {for (final d in itinerary.days) d.date: d};
  final activities = {for (final d in itinerary.days) for (final a in d.activities) a.id: a};
  final legs = {for (final d in itinerary.days) for (final l in d.legs) (l.fromActivityId, l.toActivityId): l};
  final decodes = map.polylineEncoding == 'polyline5';

  final days = <RecapDay>[];
  for (final (index, day) in map.days.indexed) {
    final stops = [
      for (final p in [...day.points]..sort((a, b) => a.order.compareTo(b.order)))
        if (p.coordinates case final at?)
          RecapStop(
            activityId: p.activityId,
            order: p.order,
            name: p.name,
            position: MapLatLng(at.lat, at.lng),
            address: _trimmed(activities[p.activityId]?.place?.address),
            startTime: activities[p.activityId]?.startTime,
            endTime: activities[p.activityId]?.endTime,
          ),
    ];
    if (stops.isEmpty) continue;
    final segments = {for (final s in day.segments) (s.fromActivityId, s.toActivityId): s};
    final source = itineraryDays[day.date];
    days.add(
      RecapDay(
        dayNumber: source?.dayIndex ?? index + 1,
        destinationId: source?.destinationId,
        stops: stops,
        moves: [
          for (var i = 0; i + 1 < stops.length; i++)
            _move(
              stops[i].activityId,
              stops[i + 1].activityId,
              decodes ? segments[(stops[i].activityId, stops[i + 1].activityId)] : null,
              legs[(stops[i].activityId, stops[i + 1].activityId)],
            ),
        ],
      ),
    );
  }
  return RecapFilm(days: days);
}

RecapMove _move(String from, String to, RecapSegmentDto? segment, RecapLegDto? leg) => RecapMove(
  fromActivityId: from,
  toActivityId: to,
  path: _path(segment),
  mode: _modes[leg?.transportMode],
  meters: leg?.distance?.meters,
  minutes: leg?.duration?.minutes,
  sourceName: _trimmed(leg?.source?.name),
);

/// Chỉ nhận đoạn `available` giải mã được; còn lại `null`, không nối đường thẳng thay (AC-F32.2).
List<MapLatLng>? _path(RecapSegmentDto? segment) {
  final encoded = segment?.encodedPolyline;
  if (segment == null || segment.status != 'available' || encoded == null || encoded.isEmpty) return null;
  try {
    return decodePolyline5(encoded);
  } on FormatException {
    return null;
  }
}

String? _trimmed(String? raw) {
  final text = raw?.trim();
  return text == null || text.isEmpty ? null : text;
}
