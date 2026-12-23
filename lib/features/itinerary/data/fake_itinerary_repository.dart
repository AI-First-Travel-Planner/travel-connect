import 'package:flutter/foundation.dart';

import '../../../core/mock/fixture_loader.dart';
import '../../../core/mock/mock_scenario.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_repository.dart';
import 'dto/itinerary_dto.dart';
import 'itinerary_mapper.dart';

/// Chuyến mẫu của `itinerary.md` §5: lịch `version = 7`, 3 ngày, ngày 2 trống.
const fixtureItineraryTripId = '01900000-0000-7000-8000-0000000b0001';
const _fixturePath = 'itinerary/itinerary_trip_b0001';
const _placesPath = 'itinerary/places_trip_b0001';

/// `limit` app gửi khi tìm nơi dự phòng (§2.2, mặc định contract).
const _searchLimit = 20;
const _noteMax = 500;

/// Máy chủ giữ mã hoàn tác 30 giây (§2.19); app chỉ hiện nút 5 giây.
const _undoWindow = Duration(seconds: 30);

/// Giờ trống gợi ý phải kết thúc trước 23:45, như `free57` của prototype.
const _latestEnd = 23 * 60 + 45;

/// Thời lượng hợp lệ theo `ITINERARY_DURATION_OUT_OF_RANGE`: 5 phút đến 24 giờ.
const _minDuration = 5;
const _maxDuration = 24 * 60;

const _versionConflict = ApiFailure(
  code: 'ITINERARY_ACTIVITY_VERSION_CONFLICT',
  messageVi: 'Hoạt động này vừa được người khác sửa.',
  messageEn: 'This activity was just changed by someone else.',
);
// messageVi của hai mã dưới nằm ở contract GĐ1, docs/rd-spec chưa có: để trống, màn tự hiện câu của mình.
const _activityNotFound = ApiFailure(code: 'ITINERARY_ACTIVITY_NOT_FOUND');
const _itineraryNotFound = ApiFailure(code: 'ITINERARY_NOT_FOUND');
const _noBackup = ApiFailure(
  code: 'ITINERARY_NO_BACKUP',
  messageVi: 'Hoạt động này chưa có nơi dự phòng.',
  messageEn: 'This activity has no backup place.',
);
const _undoConflict = ApiFailure(
  code: 'ITINERARY_UNDO_CONFLICT',
  messageVi: 'Không hoàn tác được vì lịch đã đổi tiếp.',
  messageEn: 'Cannot undo because the itinerary changed since.',
);
const _undoExpired = ApiFailure(
  code: 'ITINERARY_UNDO_EXPIRED',
  messageVi: 'Đã quá thời gian hoàn tác.',
  messageEn: 'The undo window has passed.',
);
const _undoNotFound = ApiFailure(
  code: 'ITINERARY_UNDO_NOT_FOUND',
  messageVi: 'Không có thao tác nào để hoàn tác.',
  messageEn: 'Nothing to undo.',
);

ApiFailure _invalid(String field, String code, {String? messageVi, String? messageEn}) => ApiFailure(
      code: 'ITINERARY_VALIDATION_FAILED',
      messageVi: messageVi,
      messageEn: messageEn,
      fieldErrors: [FieldError(field: field, code: code, messageVi: messageVi ?? '')],
    );

/// Bản giả của lịch trình đã lưu: chuyến mẫu đọc fixture, chuyến khác đọc [local] và ghi ngược mỗi lần sửa.
/// Tự tính lại cảnh báo, chặng và giữ mã hoàn tác như máy chủ (`itinerary.md` §1.2, §2.2, §2.4 → §2.6, §2.8, §2.19).
class FakeItineraryRepository implements ItineraryRepository {
  FakeItineraryRepository({this.loader, this.local, MockScenario Function()? scenario, DateTime Function()? now})
      : _scenario = scenario ?? (() => MockScenario.normal),
        _now = now ?? DateTime.now;

  final FixtureLoader? loader;
  final LocalItinerarySource? local;
  final MockScenario Function() _scenario;
  final DateTime Function() _now;

  Itinerary? _fixture;
  List<PlaceCandidate>? _places;
  final _undo = <String, _UndoEntry>{};
  var _undoSeq = 0;

  Future<Result<T>> _run<T>(Future<Result<T>> Function() body) async {
    final failure = scenarioFailure(_scenario());
    if (failure != null) return Err(failure);
    return body();
  }

  Future<Itinerary?> _read(String tripId) async {
    final loader = this.loader;
    if (tripId == fixtureItineraryTripId && loader != null) {
      if (_fixture == null) {
        final raw = await loader.load(_fixturePath) as Map<String, dynamic>;
        _fixture = ItineraryDto.fromJson(raw['data'] as Map<String, dynamic>).toDomain();
      }
      return _fixture;
    }
    final json = local?.read(tripId);
    if (json == null) return null;
    // Nguồn cục bộ không có máy chủ tính cảnh báo: bản giả tự tính cho mọi ngày.
    final it = ItineraryDto.fromJson(json).toDomain();
    return it.copyWith(days: [for (final d in it.days) _normalize(d)]);
  }

  void _store(String tripId, Itinerary it) {
    if (tripId == fixtureItineraryTripId && loader != null) {
      _fixture = it;
    } else {
      local?.write(tripId, itineraryToDto(it).toJson());
    }
  }

  @override
  Future<Result<Itinerary>> load(String tripId) => _run(() async {
        final it = await _read(tripId);
        return it == null ? const Err(_itineraryNotFound) : Ok(it);
      });

  @override
  Future<Result<ItineraryEdit>> updateActivity(String tripId, String activityId, ActivityPatch patch) => _run(() async {
        final it = await _read(tripId);
        if (it == null) return const Err(_itineraryNotFound);
        final hit = it.find(activityId);
        if (hit == null) return const Err(_activityNotFound);
        final current = hit.activity;
        if (patch.version != current.version) return const Err(_versionConflict);

        final date = patch.date ?? current.date;
        if (!it.days.any((d) => _sameDay(d.date, date))) {
          return Err(_invalid('date', 'ITINERARY_DAYS_MISMATCH'));
        }
        final length = patch.durationMinutes ?? current.length;
        if (length < _minDuration || length > _maxDuration) {
          return Err(_invalid(
            'durationMinutes',
            'ITINERARY_DURATION_OUT_OF_RANGE',
            messageVi: 'Thời lượng từ 5 phút đến 24 giờ.',
            messageEn: 'Duration must be 5 minutes to 24 hours.',
          ));
        }
        final start = patch.startTime ?? current.startTime;
        if (start < 0 || start + length >= _maxDuration) {
          return Err(_invalid('startTime', 'ITINERARY_ACTIVITY_TIME_INVALID'));
        }

        final note = patch.note?.value;
        if (note != null && note.length > _noteMax) {
          return Err(_invalid('note', 'ITINERARY_NOTE_TOO_LONG', messageVi: 'Ghi chú quá dài.', messageEn: 'Note is too long.'));
        }
        final budget = patch.budgetVnd?.value;
        if (budget != null && budget <= 0) {
          return Err(_invalid(
            'budgetVnd',
            'ITINERARY_BUDGET_NOT_POSITIVE',
            messageVi: 'Ngân sách hoạt động phải lớn hơn 0.',
            messageEn: 'Activity budget must be greater than 0.',
          ));
        }
        ({ActivityPlace? value})? backup;
        if (patch.backupPlaceId case final wanted?) {
          final placeId = wanted.value;
          if (placeId == null) {
            backup = (value: null);
          } else {
            // Cùng loại, cùng điểm đến của ngày, không phải chính nơi đang đi (§2.4 quy tắc 4).
            final match = (await _candidates(tripId))
                .where((c) =>
                    c.place.id == placeId &&
                    c.kind == current.kind &&
                    c.place.destinationId == hit.day.destinationId &&
                    c.place.id != current.place.id)
                .firstOrNull;
            if (match == null) {
              return Err(_invalid(
                'backupPlaceId',
                'ITINERARY_BACKUP_NOT_ALLOWED',
                messageVi: 'Nơi dự phòng không hợp lệ.',
                messageEn: 'Invalid backup place.',
              ));
            }
            backup = (value: match.place);
          }
        }

        final updated = current.copyWith(
          version: current.version + 1,
          date: date,
          startTime: start,
          endTime: start + length,
          durationMinutes: patch.durationMinutes,
          isPinned: patch.isPinned,
          note: patch.note,
          budgetVnd: patch.budgetVnd,
          backup: backup,
        );
        final moved = !_sameDay(date, current.date);
        final days = [
          for (final d in it.days)
            if (_sameDay(d.date, current.date) && moved)
              _normalize(d.copyWith(activities: [...d.activities.where((a) => a.id != activityId)]))
            else if (_sameDay(d.date, date) && moved)
              _normalize(d.copyWith(activities: _insertByTime(d.activities, updated)))
            else if (_sameDay(d.date, date))
              _normalize(d.copyWith(activities: [for (final a in d.activities) a.id == activityId ? updated : a]))
            else
              d,
        ];
        return Ok(_commit(tripId, it, days, {activityId: updated.version}, {current.date, date}));
      });

  @override
  Future<Result<ItineraryEdit>> reorderDay(
    String tripId,
    DateTime date,
    List<({String activityId, int version})> items,
  ) =>
      _run(() async {
        final it = await _read(tripId);
        if (it == null) return const Err(_itineraryNotFound);
        final day = it.days.where((d) => _sameDay(d.date, date)).firstOrNull;
        if (day == null) return Err(_invalid('date', 'ITINERARY_DAYS_MISMATCH'));
        final byId = {for (final a in day.activities) a.id: a};
        final ids = items.map((i) => i.activityId).toSet();
        if (ids.length != items.length || ids.length != byId.length || !ids.every(byId.containsKey)) {
          return Err(_invalid(
            'items',
            'ITINERARY_ORDER_MISMATCH',
            messageVi: 'Danh sách thứ tự không khớp các hoạt động trong ngày.',
            messageEn: "The order list does not match the day's activities.",
          ));
        }
        if (items.any((i) => byId[i.activityId]!.version != i.version)) return const Err(_versionConflict);

        final changed = <String, int?>{};
        final ordered = <ItineraryActivity>[];
        for (final (index, item) in items.indexed) {
          final a = byId[item.activityId]!;
          if (a.position == index + 1) {
            ordered.add(a);
          } else {
            final next = a.copyWith(position: index + 1, version: a.version + 1);
            changed[a.id] = next.version;
            ordered.add(next);
          }
        }
        final days = [for (final d in it.days) _sameDay(d.date, date) ? _normalize(d.copyWith(activities: ordered)) : d];
        return Ok(_commit(tripId, it, days, changed, {date}));
      });

  @override
  Future<Result<ItineraryEdit>> deleteActivity(String tripId, String activityId, int version) => _run(() async {
        final it = await _read(tripId);
        if (it == null) return const Err(_itineraryNotFound);
        final hit = it.find(activityId);
        if (hit == null) return const Err(_activityNotFound);
        if (hit.activity.version != version) return const Err(_versionConflict);
        final days = [
          for (final d in it.days)
            identical(d, hit.day) ? _normalize(d.copyWith(activities: [...d.activities.where((a) => a.id != activityId)])) : d,
        ];
        return Ok(_commit(tripId, it, days, {activityId: null}, {hit.day.date}));
      });

  @override
  Future<Result<ItineraryEdit>> undo(String tripId, String undoToken) => _run(() async {
        final entry = _undo.remove(undoToken);
        if (entry == null || entry.tripId != tripId) return const Err(_undoNotFound);
        if (_now().difference(entry.at) > _undoWindow) return const Err(_undoExpired);
        final it = await _read(tripId);
        if (it == null) return const Err(_itineraryNotFound);
        for (final MapEntry(key: id, value: version) in entry.after.entries) {
          final current = it.find(id)?.activity;
          final unchanged = version == null ? current == null : current?.version == version;
          if (!unchanged) return const Err(_undoConflict);
        }
        final everywhere = {for (final d in it.days) for (final a in d.activities) a.id: a};
        final days = [
          for (final d in it.days)
            if (entry.dates.any((x) => _sameDay(x, d.date)))
              _restoreDay(d, entry.before.days.firstWhere((b) => _sameDay(b.date, d.date)), entry.after.keys.toSet(), everywhere)
            else
              d,
        ];
        final next = it.copyWith(version: it.version + 1, days: days);
        _store(tripId, next);
        return Ok(ItineraryEdit(itinerary: next, changedActivityIds: entry.after.keys.toList()));
      });

  @override
  Future<Result<List<PlaceCandidate>>> searchPlaces(String tripId, {ActivityKind? kind, String? destinationId}) =>
      _run(() async {
        final rows = [
          for (final c in await _candidates(tripId))
            if ((kind == null || c.kind == kind) && (destinationId == null || c.place.destinationId == destinationId)) c,
        ];
        // Thứ tự như GĐ1 place-api §2.1: điểm đánh giá giảm dần, thiếu đánh giá xếp cuối.
        rows.sort((a, b) => (b.place.rating ?? -1).compareTo(a.place.rating ?? -1));
        return Ok(rows.take(_searchLimit).toList());
      });

  @override
  Future<Result<ItineraryEdit>> swapBackup(String tripId, String activityId, int version) => _run(() async {
        final it = await _read(tripId);
        if (it == null) return const Err(_itineraryNotFound);
        final hit = it.find(activityId);
        if (hit == null) return const Err(_activityNotFound);
        final current = hit.activity;
        if (current.version != version) return const Err(_versionConflict);
        final backup = current.backup;
        if (backup == null) return const Err(_noBackup);
        // `place` và `backup.place` đổi chỗ; giờ, thời lượng giữ; cảnh báo tính lại theo nơi mới.
        final swapped = current.copyWith(version: current.version + 1, place: backup, backup: (value: current.place));
        final days = [
          for (final d in it.days)
            identical(d, hit.day)
                ? _normalize(d.copyWith(activities: [for (final a in d.activities) a.id == activityId ? swapped : a]))
                : d,
        ];
        return Ok(_commit(tripId, it, days, {activityId: swapped.version}, {hit.day.date}));
      });

  /// Nơi tìm được của chuyến: chuyến mẫu đọc fixture §2.2; chuyến cục bộ chưa có điểm đến trên máy chủ nên rỗng
  /// (TASK-029 §11 Q3).
  Future<List<PlaceCandidate>> _candidates(String tripId) async {
    final loader = this.loader;
    if (tripId != fixtureItineraryTripId || loader == null) return const [];
    if (_places == null) {
      final raw = await loader.load(_placesPath) as Map<String, dynamic>;
      _places = [
        for (final row in raw['data'] as List<dynamic>)
          ?PlaceSearchResultDto.fromJson(row as Map<String, dynamic>).toDomain(),
      ];
    }
    return _places!;
  }

  /// Giả "máy khác vừa sửa" [activityId]: tăng `version` để lần sửa kế tiếp của app nhận 409.
  @visibleForTesting
  Future<void> simulateRemoteEdit(String tripId, String activityId) async {
    final it = await _read(tripId);
    final hit = it?.find(activityId);
    if (it == null || hit == null) return;
    final next = hit.activity.copyWith(version: hit.activity.version + 1);
    _store(
      tripId,
      it.copyWith(days: [
        for (final d in it.days)
          identical(d, hit.day) ? d.copyWith(activities: [for (final a in d.activities) a.id == activityId ? next : a]) : d,
      ]),
    );
  }

  ItineraryEdit _commit(
    String tripId,
    Itinerary before,
    List<ItineraryDay> days,
    Map<String, int?> after,
    Set<DateTime> dates,
  ) {
    final next = before.copyWith(version: before.version + 1, days: days);
    _store(tripId, next);
    final token = 'undo-${++_undoSeq}';
    _undo[token] = _UndoEntry(tripId: tripId, before: before, after: after, dates: dates, at: _now());
    return ItineraryEdit(itinerary: next, changedActivityIds: after.keys.toList(), undoToken: token);
  }
}

/// Phần lịch trước một thao tác: [after] là `version` của từng hoạt động bị đổi ngay sau thao tác
/// (`null` = đã xoá), để biết có ai sửa tiếp chưa (§2.19 quy tắc 1).
class _UndoEntry {
  const _UndoEntry({
    required this.tripId,
    required this.before,
    required this.after,
    required this.dates,
    required this.at,
  });

  final String tripId;
  final Itinerary before;
  final Map<String, int?> after;
  final Set<DateTime> dates;
  final DateTime at;
}

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Đặt hoạt động vào ngày đích đúng chỗ theo giờ (AC-LT-25.4).
List<ItineraryActivity> _insertByTime(List<ItineraryActivity> day, ItineraryActivity activity) {
  final at = day.indexWhere((a) => a.startTime > activity.startTime);
  return [...day]..insert(at < 0 ? day.length : at, activity);
}

/// Khôi phục ngày [current] về thứ tự của [before] cho các hoạt động [affected]; hoạt động khác giữ bản hiện tại.
ItineraryDay _restoreDay(
  ItineraryDay current,
  ItineraryDay before,
  Set<String> affected,
  Map<String, ItineraryActivity> everywhere,
) {
  final here = {for (final a in current.activities) a.id: a};
  final restored = <ItineraryActivity>[
    for (final b in before.activities)
      if (affected.contains(b.id))
        b.copyWith(version: (everywhere[b.id]?.version ?? b.version) + 1)
      else if (here.containsKey(b.id))
        here[b.id]!,
  ];
  final kept = restored.map((a) => a.id).toSet();
  restored.addAll(current.activities.where((a) => !kept.contains(a.id) && !affected.contains(a.id)));
  return _normalize(current.copyWith(activities: restored));
}

/// Đánh lại `position` từ 1, nối lại chặng giữa các hoạt động liền kề (giữ phương tiện đã chọn),
/// tính lại cảnh báo của cả ngày.
ItineraryDay _normalize(ItineraryDay day) {
  final ordered = [
    for (final (index, a) in day.activities.indexed) a.position == index + 1 ? a : a.copyWith(position: index + 1),
  ];
  final legs = [
    for (var i = 0; i + 1 < ordered.length; i++)
      day.legs
              .where((l) => l.fromActivityId == ordered[i].id && l.toActivityId == ordered[i + 1].id)
              .firstOrNull ??
          ItineraryLeg(id: 'leg-${ordered[i].id}-${ordered[i + 1].id}', fromActivityId: ordered[i].id, toActivityId: ordered[i + 1].id),
  ];
  return day.copyWith(
    activities: [for (final a in ordered) a.copyWith(warnings: computeWarnings(a, ordered))],
    legs: legs,
  );
}

bool _overlaps(int start, int end, ItineraryActivity other) => start < other.endTime && other.startTime < end;

bool _within(int start, int end, List<OpeningPeriod> periods) =>
    periods.any((p) => p.open <= start && end <= p.close);

/// Cảnh báo của [activity] trong ngày [day] như máy chủ trả (§3.3): trùng giờ từng nơi, ngoài giờ mở cửa,
/// thiếu giờ mở cửa. Cảnh báo không chặn lưu (R-05.2).
List<ActivityWarning> computeWarnings(ItineraryActivity activity, List<ItineraryActivity> day) {
  final overlaps = [
    for (final x in day)
      if (x.id != activity.id && _overlaps(activity.startTime, activity.endTime, x)) x,
  ];
  final periods = activity.place.openingHours.periodsOn(activity.date);
  final outside = periods != null && !_within(activity.startTime, activity.endTime, periods);
  final suggestion = overlaps.isEmpty && !outside ? null : suggestStartTime(activity, day);
  return [
    for (final x in overlaps)
      ActivityWarning(type: WarningType.timeOverlap, relatedActivityId: x.id, suggestedStartTime: suggestion),
    if (outside) ActivityWarning(type: WarningType.outsideOpeningHours, suggestedStartTime: suggestion),
    if (periods == null) const ActivityWarning(type: WarningType.openingHoursUnknown),
  ];
}

/// Giờ bắt đầu gần nhất không trùng nơi khác, trong giờ mở cửa (nếu biết), kết thúc trước 23:45.
/// Thử lệch +15, −15, +30, −30… phút như `free57` của prototype; không có thì `null`.
int? suggestStartTime(ItineraryActivity activity, List<ItineraryActivity> day) {
  final length = activity.length;
  final periods = activity.place.openingHours.periodsOn(activity.date);
  bool fits(int start) =>
      start >= 0 &&
      start + length <= _latestEnd &&
      !day.any((x) => x.id != activity.id && _overlaps(start, start + length, x)) &&
      (periods == null || _within(start, start + length, periods));
  for (var k = 15; k < _maxDuration; k += 15) {
    if (fits(activity.startTime + k)) return activity.startTime + k;
    if (fits(activity.startTime - k)) return activity.startTime - k;
  }
  return null;
}
