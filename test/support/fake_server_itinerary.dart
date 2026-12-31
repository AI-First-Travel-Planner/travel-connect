import 'dart:async';

import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';

const versionConflictMessage = 'Lịch vừa được sửa ở máy khác (câu của máy chủ).';
const versionConflict = ApiFailure(code: 'ITINERARY_VERSION_CONFLICT', messageVi: versionConflictMessage);

/// Máy chủ lịch trình giả cho test (TASK-120): kiểm `version`, thay cả danh sách theo `PUT`, tính `time_overlap`
/// và không gửi giờ gợi ý, như `itinerary-api.md` v0.13 §2.8, §2.9, §3.4. Ghi chú, ngân sách, dự phòng theo v0.21:
/// `PUT` chỉ đọc ba giá trị đó ở dòng `id = null` (TASK-029).
class FakeServerItinerary implements ItineraryRepository, ItinerarySaveRepository {
  FakeServerItinerary(this.current);

  Itinerary current;
  var loads = 0;

  /// Mọi thân `PUT`, `PATCH` đã nhận, kể cả lần bị từ chối.
  final puts = <ItinerarySaveDraft>[];
  final pins = <({String activityId, bool isPinned, int version})>[];

  /// Mọi `PATCH` ghi chú, ngân sách, dự phòng và mọi lần `backup-swap`.
  final patches = <({String activityId, ActivityPatch patch})>[];
  final swaps = <({String activityId, int version})>[];

  /// Danh sách nơi của điểm đến, để chọn dự phòng.
  var candidates = <ActivityPlace>[];
  final searches = <({ActivityKind? kind, String? destinationId})>[];

  /// Câu trả lời xếp sẵn cho `load` và cho lần ghi kế tiếp. [lateFailures]: ghi vào lịch rồi mới báo lỗi, như mất
  /// mạng sau khi máy chủ đã nhận.
  final loadReplies = <FutureOr<Result<Itinerary>> Function()>[];
  final failures = <Failure>[];
  final lateFailures = <Failure>[];

  /// Có thì lần ghi kế tiếp chờ tới khi hoàn tất.
  Completer<void>? gate;

  var _seq = 0;
  final _places = <String, ItineraryActivity>{};
  final _backups = <String, ActivityPlace>{};

  /// Máy khác sửa lịch: chỉ tăng `version`.
  void editElsewhere() => current = current.copyWith(version: current.version + 1);

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loads++;
    if (loadReplies.isNotEmpty) return loadReplies.removeAt(0)();
    return Ok(current);
  }

  Future<Result<Itinerary>> _write(int version, List<ItineraryDay> Function() next) async {
    await gate?.future;
    if (failures.isNotEmpty) return Err(failures.removeAt(0));
    if (version != current.version) return const Err(versionConflict);
    current = current.copyWith(version: current.version + 1, days: next());
    if (lateFailures.isNotEmpty) return Err(lateFailures.removeAt(0));
    return Ok(current);
  }

  @override
  Future<Result<Itinerary>> saveActivities(String tripId, ItinerarySaveDraft draft) {
    puts.add(draft);
    for (final day in current.days) {
      for (final a in day.activities) {
        _places[a.place.id] = a;
        if (a.backup case final backup?) _backups[backup.id] = backup;
      }
    }
    return _write(draft.version, () {
      return [
        for (final (index, day) in draft.days.indexed)
          current.days[index].copyWith(activities: _withWarnings([
            for (final d in day.activities) _activity(d, day.date),
          ])),
      ];
    });
  }

  ItineraryActivity _activity(DraftActivity draft, DateTime date) {
    final isNew = draft.id == null;
    final known = isNew ? _places[draft.placeId]! : current.find(draft.id!)!.activity;
    return ItineraryActivity(
      id: draft.id ?? 'moi-${++_seq}',
      version: current.version + 1,
      position: 1,
      kind: known.kind,
      date: date,
      startTime: draft.startTime,
      endTime: draft.endTime,
      durationMinutes: draft.endTime - draft.startTime,
      place: known.place,
      isPinned: known.isPinned,
      warnings: const [],
      note: isNew ? draft.note : known.note,
      budgetVnd: isNew ? draft.budgetVnd : known.budgetVnd,
      backup: isNew ? _backups[draft.backupPlaceId] : known.backup,
    );
  }

  List<ItineraryActivity> _withWarnings(List<ItineraryActivity> day) {
    day.sort((a, b) => a.startTime.compareTo(b.startTime));
    return [
      for (final (index, a) in day.indexed)
        a.copyWith(
          position: index + 1,
          warnings: [
            for (final b in day)
              if (b.id != a.id && a.startTime < b.endTime && b.startTime < a.endTime)
                ActivityWarning(type: WarningType.timeOverlap, relatedActivityId: b.id),
          ],
        ),
    ];
  }

  @override
  Future<Result<ItineraryEdit>> updateActivity(String tripId, String activityId, ActivityPatch patch) async {
    if (patch.isPinned case final isPinned?) {
      pins.add((activityId: activityId, isPinned: isPinned, version: patch.version));
    } else {
      patches.add((activityId: activityId, patch: patch));
    }
    final backupId = patch.backupPlaceId;
    return _edit(activityId, patch.version, (a) => a.copyWith(
      isPinned: patch.isPinned,
      note: patch.note,
      budgetVnd: patch.budgetVnd,
      backup: backupId == null
          ? null
          : (value: [...candidates, ..._backups.values].where((p) => p.id == backupId.value).firstOrNull),
    ));
  }

  @override
  Future<Result<ItineraryEdit>> swapBackup(String tripId, String activityId, int version) {
    swaps.add((activityId: activityId, version: version));
    return _edit(activityId, version, (a) => a.copyWith(place: a.backup, backup: (value: a.place)));
  }

  @override
  Future<Result<List<PlaceCandidate>>> searchPlaces(String tripId, {ActivityKind? kind, String? destinationId}) async {
    searches.add((kind: kind, destinationId: destinationId));
    if (failures.isNotEmpty) return Err(failures.removeAt(0));
    return Ok([for (final p in candidates) PlaceCandidate(kind: p.type, place: p)]);
  }

  Future<Result<ItineraryEdit>> _edit(
    String activityId,
    int version,
    ItineraryActivity Function(ItineraryActivity a) change,
  ) async {
    for (final a in current.days.expand((d) => d.activities)) {
      if (a.backup case final backup?) _backups[backup.id] = backup;
    }
    final result = await _write(
      version,
      () => [
        for (final d in current.days)
          d.copyWith(activities: [for (final a in d.activities) a.id == activityId ? change(a) : a]),
      ],
    );
    return switch (result) {
      Ok(:final value) => Ok(ItineraryEdit(itinerary: value, changedActivityIds: [activityId])),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Hoạt động 01/12/2026 trong lịch mẫu; nơi mở 08:00–17:00 mọi ngày.
ItineraryActivity serverActivity(
  String id,
  String name,
  int start,
  int end, {
  int day = 1,
  String destinationId = 'd-1',
  PlaceOrigin origin = PlaceOrigin.catalog,
  ActivityKind kind = ActivityKind.attraction,
  Uri? coverPhotoUrl,
}) => ItineraryActivity(
  id: id,
  version: 5,
  position: 1,
  kind: kind,
  date: DateTime(2026, 12, day),
  startTime: start,
  endTime: end,
  durationMinutes: end - start,
  place: ActivityPlace(
    id: 'p-$id',
    origin: origin,
    type: kind,
    name: name,
    destinationId: destinationId,
    openingHours: OpeningHours(
      status: DataStatus.known,
      weekly: [
        for (var d = 1; d <= 7; d++)
          OpeningDay(dayOfWeek: d, isClosed: false, periods: const [OpeningPeriod(open: 480, close: 1020)]),
      ],
    ),
    price: const PlacePrice(status: DataStatus.unknown),
    coverPhotoUrl: coverPhotoUrl,
  ),
  isPinned: false,
  warnings: const [],
);

/// Lịch v5, 3 ngày: ngày 1 có A "Bảo tàng" 09:00–11:00 và B "Chợ Hàn" 13:00–14:00; ngày 2, 3 trống.
/// [coverPhotoUrl] là ảnh bìa của B.
Itinerary serverItinerary({
  PlaceOrigin origin = PlaceOrigin.catalog,
  ActivityKind kind = ActivityKind.attraction,
  Uri? coverPhotoUrl,
}) => Itinerary(
  tripId: 'trip-1',
  version: 5,
  days: [
    for (var d = 1; d <= 3; d++)
      ItineraryDay(
        date: DateTime(2026, 12, d),
        dayIndex: d,
        destinationId: 'd-1',
        activities: d == 1
            ? [
                serverActivity('a', 'Bảo tàng', 540, 660),
                serverActivity('b', 'Chợ Hàn', 780, 840, origin: origin, kind: kind, coverPhotoUrl: coverPhotoUrl),
              ]
            : const [],
        legs: const [],
      ),
  ],
);
