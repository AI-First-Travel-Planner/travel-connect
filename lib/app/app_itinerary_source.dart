import '../core/models/models.dart';
import '../core/utils/format.dart' show clock;
import '../features/itinerary/data/itinerary_mapper.dart' show formatDate, parseClock;
import '../features/itinerary/domain/itinerary_repository.dart';
import 'app_state.dart';

/// Lịch của chuyến trong [AppState] ở hình dạng `Itinerary` (`itinerary.md` §3.2), để RD-57 sửa qua repository
/// và RD-63 thấy ngay thay đổi. `tripId` là `trip.id`, `id` hoạt động là `stop.id` (quy ước chung với TASK-030).
/// Phần `Stop` không có (`version`, phương tiện từng chặng, dự phòng, ngân sách) giữ trong bộ nhớ của nguồn này.
/// Bỏ khi RD-63 đọc lịch từ máy chủ (TASK-028 §11 Q5).
class AppItinerarySource implements LocalItinerarySource {
  AppItinerarySource(this.state);

  final AppState state;

  static final _sessions = Expando<AppItinerarySource>();

  /// Một nguồn cho mỗi [AppState], như `AppTripSource.of`.
  static AppItinerarySource of(AppState state) => _sessions[state] ??= AppItinerarySource(state);

  final _versions = <String, int>{};
  final _tripVersions = <String, int>{};
  final _modes = <String, String?>{};
  final _extras = <String, ({Object? backup, Object? budgetVnd})>{};

  /// `Stop` đã xoá, giữ để hoàn tác đưa lại đúng đối tượng cũ.
  final _removed = <String, Stop>{};

  Trip? _trip(String tripId) => state.trips.where((t) => t.id.toString() == tripId).firstOrNull;

  static String _kind(StopKind kind) => switch (kind) {
        StopKind.eat => 'dining',
        StopKind.bed => 'lodging',
        StopKind.spot || StopKind.move => 'attraction',
      };

  @override
  Map<String, Object?>? read(String tripId) {
    final trip = _trip(tripId);
    if (trip == null) return null;
    final destinationId = trip.destinations.isEmpty ? 'local' : trip.destinations.first.name;
    return {
      'tripId': tripId,
      'version': _tripVersions[tripId] ?? 1,
      'days': [
        for (final (index, day) in trip.days.indexed)
          _day(trip.start.add(Duration(days: index)), index + 1, destinationId, day.stops),
      ],
    };
  }

  Map<String, Object?> _day(DateTime date, int dayIndex, String destinationId, List<Stop> stops) {
    final day = formatDate(date);
    return {
      'date': day,
      'dayIndex': dayIndex,
      'destinationId': destinationId,
      'activities': [
        for (final (index, stop) in stops.indexed) _activity(stop, index + 1, day, destinationId),
      ],
      'legs': [
        for (var i = 0; i + 1 < stops.length; i++)
          {
            'id': 'leg-${stops[i].id}-${stops[i + 1].id}',
            'origin': 'computed',
            'fromActivityId': '${stops[i].id}',
            'toActivityId': '${stops[i + 1].id}',
            'transportMode': _modes['${stops[i].id}>${stops[i + 1].id}'],
          },
      ],
    };
  }

  Map<String, Object?> _activity(Stop stop, int position, String date, String destinationId) {
    final id = '${stop.id}';
    final kind = _kind(stop.kind);
    final extras = _extras[id];
    return {
      'id': id,
      'version': _versions[id] ?? 1,
      'position': position,
      'kind': kind,
      'date': date,
      'startTime': clock(stop.time),
      'endTime': clock((stop.time + stop.length).clamp(0, 23 * 60 + 59)),
      'durationMinutes': stop.length,
      'place': {
        'id': 'local-$id',
        'origin': stop.mine ? 'user_manual' : 'catalog',
        'type': kind,
        'name': stop.name,
        'destinationId': destinationId,
        // Chuyến cục bộ chưa có dữ liệu nơi: để thiếu, màn ghi "chưa xác định" (BR-01).
        'rating': null,
        'ratingCount': null,
        'openingHours': {'status': 'unknown', 'weekly': null, 'closedDates': <Object?>[]},
        'price': {'amountVnd': stop.entryFee, 'status': stop.entryFee == null ? 'unknown' : 'known'},
        'providerUrl': null,
      },
      'isPinned': stop.pinned,
      'warnings': <Object?>[],
      'backup': extras?.backup,
      'note': stop.note,
      'budgetVnd': extras?.budgetVnd,
    };
  }

  @override
  void write(String tripId, Map<String, Object?> itinerary) {
    final trip = _trip(tripId);
    if (trip == null) return;
    final stops = <String, Stop>{
      ..._removed,
      for (final day in trip.days)
        for (final stop in day.stops) '${stop.id}': stop,
    };
    final placed = <String>{};
    final days = (itinerary['days'] as List?) ?? const [];
    for (final rawDay in days) {
      final day = (rawDay as Map).cast<String, Object?>();
      final index = (day['dayIndex'] as int) - 1;
      if (index < 0 || index >= trip.days.length) continue;
      final activities = [for (final a in (day['activities'] as List? ?? const [])) (a as Map).cast<String, Object?>()]
        ..sort((a, b) => ((a['position'] as int?) ?? 0).compareTo((b['position'] as int?) ?? 0));
      final next = <Stop>[];
      for (final a in activities) {
        final id = a['id'] as String;
        final stop = stops[id];
        if (stop == null) continue;
        final start = parseClock(a['startTime'] as String);
        final length = (a['durationMinutes'] as int?) ?? parseClock(a['endTime'] as String) - start;
        final wasHere = trip.days[index].stops.contains(stop);
        if (stop.time != start || stop.length != length || !wasHere) stop.mine = true;
        stop
          ..time = start
          ..length = length
          ..pinned = (a['isPinned'] as bool?) ?? stop.pinned;
        if (a.containsKey('note')) stop.note = a['note'] as String?;
        _versions[id] = (a['version'] as int?) ?? _versions[id] ?? 1;
        if (a.containsKey('backup') || a.containsKey('budgetVnd')) {
          _extras[id] = (backup: a['backup'], budgetVnd: a['budgetVnd']);
        }
        next.add(stop);
        placed.add(id);
      }
      for (final rawLeg in (day['legs'] as List? ?? const [])) {
        final leg = (rawLeg as Map).cast<String, Object?>();
        _modes['${leg['fromActivityId']}>${leg['toActivityId']}'] = leg['transportMode'] as String?;
      }
      trip.days[index].stops
        ..clear()
        ..addAll(next);
    }
    for (final MapEntry(key: id, value: stop) in stops.entries) {
      if (placed.contains(id)) {
        _removed.remove(id);
      } else {
        _removed[id] = stop;
      }
    }
    _tripVersions[tripId] = (itinerary['version'] as int?) ?? _tripVersions[tripId] ?? 1;
  }
}
