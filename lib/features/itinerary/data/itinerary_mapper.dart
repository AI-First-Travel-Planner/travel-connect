import '../../../core/shared/stay_choices/data/stay_choices_mapper.dart';
import '../../../core/shared/trip_cost/data/cost_estimate_mapper.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_optimization.dart';
import '../domain/itinerary_repository.dart';
import '../domain/itinerary_save.dart';
import 'dto/itinerary_dto.dart';

/// `HH:mm` → số phút sau nửa đêm.
int parseClock(String value) {
  final parts = value.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

/// Số phút sau nửa đêm → `HH:mm`.
String formatClock(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

/// `YYYY-MM-DD` → ngày địa phương lúc 0 giờ.
DateTime parseDate(String value) {
  final parts = value.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

/// Ngày → `YYYY-MM-DD`.
String formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

T _enum<T>(Map<String, T> values, String? raw, T unknown) => values[raw] ?? unknown;

const _kinds = {
  'attraction': ActivityKind.attraction,
  'dining': ActivityKind.dining,
  'lodging': ActivityKind.lodging,
  'tour': ActivityKind.tour,
};
const _origins = {
  'catalog': PlaceOrigin.catalog,
  'user_manual': PlaceOrigin.userManual,
  'user_pinned': PlaceOrigin.userPinned,
};
const _statuses = {'known': DataStatus.known, 'unknown': DataStatus.unknown};
const _modes = {
  'walking': TransportMode.walking,
  'motorbike': TransportMode.motorbike,
  'private_car': TransportMode.privateCar,
  'coach': TransportMode.coach,
  'train': TransportMode.train,
  'ferry': TransportMode.ferry,
  'plane': TransportMode.plane,
  'taxi_ride_hailing': TransportMode.taxiRideHailing,
};
const _scopes = {'intracity': LegScope.intracity, 'intercity': LegScope.intercity};
const _warnings = {
  'time_overlap': WarningType.timeOverlap,
  'outside_opening_hours': WarningType.outsideOpeningHours,
  'opening_hours_unknown': WarningType.openingHoursUnknown,
};

String _key<T>(Map<String, T> values, T value) =>
    values.entries.where((e) => e.value == value).map((e) => e.key).firstOrNull ?? 'unknown';

extension ItineraryDtoMapper on ItineraryDto {
  Itinerary toDomain() => Itinerary(
        tripId: tripId,
        version: version,
        days: [for (final d in days) d.toDomain(itineraryVersion: version)],
        lodgingOptions: lodgingByDestination(lodgingOptions),
        costEstimate: costEstimate?.toDomain(),
        timezone: timezone,
        isMismatched: mismatch?.isMismatched ?? false,
        unscheduledSuggestions: _suggestions(unscheduledSuggestions),
      );
}

/// Mỗi nơi một dòng: máy chủ gỡ mọi gợi ý của nơi đó khi nơi vào lịch, nên dòng lặp (cùng `place.id`) chỉ giữ dòng đầu.
List<UnscheduledSuggestion> _suggestions(List<Object?> raw) {
  final seen = <String>{};
  return [
    for (final item in raw)
      if (_suggestion(item) case final s? when seen.add(s.place.id)) s,
  ];
}

/// Một dòng của `unscheduledSuggestions` (§3.5). Dòng thiếu `place`, `place.id` hoặc `place.name`, hoặc `place` không
/// đọc được, thì bỏ riêng dòng đó, không làm hỏng cả lịch (TASK-088 FR-T088-1). `reason` không đọc.
UnscheduledSuggestion? _suggestion(Object? raw) {
  if (raw is! Map<String, dynamic>) return null;
  final place = raw['place'];
  if (place is! Map<String, dynamic>) return null;
  final id = place['id'];
  final name = place['name'];
  if (id is! String || id.isEmpty || name is! String || name.trim().isEmpty) return null;
  try {
    return UnscheduledSuggestion(
      id: switch (raw['id']) {
        final String id when id.isNotEmpty => id,
        _ => null,
      },
      place: PlaceDto.fromJson(place).toDomain(),
      date: _optionalDate(raw['date']),
    );
  } on TypeError {
    // Field của `place` sai kiểu: phép ép kiểu trong mã sinh ném TypeError.
    return null;
  } on FormatException {
    // Giờ mở cửa hoặc ngày đóng cửa sai định dạng.
    return null;
  } on RangeError {
    // Thiếu phần phút của giờ, hoặc thiếu tháng, ngày: `parseClock`, `parseDate` truy cập ngoài mảng.
    return null;
  }
}

/// `YYYY-MM-DD`; vắng hoặc sai định dạng là chưa có ngày, không đoán.
DateTime? _optionalDate(Object? value) {
  if (value is! String) return null;
  try {
    return parseDate(value);
  } on FormatException {
    return null;
  } on RangeError {
    return null;
  }
}

extension ItineraryDayDtoMapper on ItineraryDayDto {
  /// [itineraryVersion] thay `version` của hoạt động khi máy chủ chưa gửi (v0.11).
  ItineraryDay toDomain({required int itineraryVersion}) => ItineraryDay(
        date: parseDate(date),
        dayIndex: dayIndex,
        destinationId: destinationId,
        activities: [
          for (var i = 0; i < activities.length; i++)
            activities[i].toDomain(fallbackPosition: i + 1, fallbackVersion: itineraryVersion),
        ]..sort((a, b) => a.position.compareTo(b.position)),
        legs: [for (final l in legs) l.toDomain()],
        diningOptions: stayChoices(diningOptions),
      );
}

extension ActivityDtoMapper on ActivityDto {
  /// Field RD vắng (shape v0.11): `position` theo thứ tự mảng, `version` của lịch, `kind` theo `place.type`,
  /// thời lượng là giờ kết thúc trừ giờ bắt đầu (TASK-051 FR-T051-1). Bản RD luôn có `kind`, nên `kind` vắng là
  /// dấu hiệu shape v0.11; khi đó `durationMinutes` vắng không có nghĩa "chưa biết thời lượng".
  ItineraryActivity toDomain({int? fallbackPosition, int? fallbackVersion}) => ItineraryActivity(
        id: id,
        version: version ?? fallbackVersion ?? (throw const FormatException('Activity thiếu version')),
        position: position ?? fallbackPosition ?? (throw const FormatException('Activity thiếu position')),
        kind: _enum(_kinds, kind ?? place.type, ActivityKind.unknown),
        date: parseDate(date),
        startTime: parseClock(startTime),
        endTime: parseClock(endTime),
        durationMinutes: durationMinutes ?? (kind == null ? _span(startTime, endTime) : null),
        place: place.toDomain(),
        isPinned: isPinned,
        isManuallyEdited: isManuallyEdited,
        warnings: [
          for (final w in warnings)
            ActivityWarning(
              type: _enum(_warnings, w.type, WarningType.unknown),
              relatedActivityId: w.relatedActivityId,
              suggestedStartTime: w.suggestedStartTime == null ? null : parseClock(w.suggestedStartTime!),
            ),
        ],
        backup: backup?.place.toDomain(),
        note: note,
        budgetVnd: budgetVnd,
      );
}

/// Giờ kết thúc trừ giờ bắt đầu; kết thúc trước bắt đầu thì chưa biết (`null`), không trả số âm.
int? _span(String start, String end) {
  final minutes = parseClock(end) - parseClock(start);
  return minutes < 0 ? null : minutes;
}

extension PlaceDtoMapper on PlaceDto {
  ActivityPlace toDomain() {
    final hours = openingHours;
    final cost = price;
    return ActivityPlace(
      id: id,
      origin: _enum(_origins, origin, PlaceOrigin.unknown),
      type: _enum(_kinds, type, ActivityKind.unknown),
      name: name,
      destinationId: destinationId ?? '',
      rating: rating,
      ratingCount: ratingCount,
      address: placeAddress(address),
      position: placePosition(coordinates),
      openingHours: hours == null
          ? const OpeningHours(status: DataStatus.unknown)
          : OpeningHours(
              status: _enum(_statuses, hours.status, DataStatus.unknown),
              weekly: hours.weekly == null
                  ? null
                  : [
                      for (final d in hours.weekly!)
                        OpeningDay(
                          dayOfWeek: d.dayOfWeek,
                          isClosed: d.isClosed,
                          periods: [
                            for (final p in d.periods) OpeningPeriod(open: parseClock(p.open), close: parseClock(p.close)),
                          ],
                        ),
                    ],
              closedDates: [for (final d in hours.closedDates) parseDate(d)],
            ),
      price: cost == null
          ? const PlacePrice(status: DataStatus.unknown)
          : PlacePrice(amountVnd: cost.amountVnd, status: _enum(_statuses, cost.status, DataStatus.unknown)),
      providerUrl: providerUrl,
      visitMinutes: visitDuration?.status == 'known' ? visitDuration?.minutes : null,
      coverPhotoUrl: _coverPhotoUrl(coverPhoto),
    );
  }
}

/// Cùng luật ảnh với RD-06 (TASK-142 §6.1): `https` có tên máy chủ, có tác giả để ghi công, có kích thước. Trượt một
/// luật thì không có ảnh.
Uri? _coverPhotoUrl(CoverPhotoDto? photo) {
  if (photo == null || photo.author.trim().isEmpty || photo.width <= 0 || photo.height <= 0) return null;
  final url = Uri.tryParse(photo.url);
  return url != null && url.scheme == 'https' && url.host.isNotEmpty ? url : null;
}

extension PlaceSearchResultDtoMapper on PlaceSearchResultDto {
  /// `null` với dòng tour hoặc dòng không có nơi: dự phòng chỉ là nơi.
  PlaceCandidate? toDomain() {
    final kindValue = _enum(_kinds, kind, ActivityKind.unknown);
    final row = place;
    if (row == null || kindValue == ActivityKind.tour) return null;
    return PlaceCandidate(kind: kindValue, place: row.toDomain());
  }
}

extension LegDtoMapper on LegDto {
  ItineraryLeg toDomain() => ItineraryLeg(
        id: id,
        fromActivityId: fromActivityId,
        toActivityId: toActivityId,
        transportMode: transportMode == null ? null : _enum(_modes, transportMode, TransportMode.unknown),
        scope: _enum(_scopes, scope, LegScope.intercity),
        durationMinutes: duration?.status == 'known' ? duration?.minutes : null,
        distanceMeters: distance?.status == 'known' ? distance?.meters : null,
        costVnd: cost?.status == 'known' ? cost?.amountVnd : null,
        isEstimate: source?.isEstimate ?? false,
      );
}

/// Chiều ngược: entity → DTO, để bản giả ghi lịch về nguồn cục bộ cùng hình dạng contract.
ItineraryDto itineraryToDto(Itinerary it) => ItineraryDto(
      tripId: it.tripId,
      version: it.version,
      timezone: it.timezone,
      days: [
        for (final d in it.days)
          ItineraryDayDto(
            date: formatDate(d.date),
            dayIndex: d.dayIndex,
            destinationId: d.destinationId,
            activities: [for (final a in d.activities) _activityToDto(a)],
            legs: [
              for (final l in d.legs)
                LegDto(
                  id: l.id,
                  fromActivityId: l.fromActivityId,
                  toActivityId: l.toActivityId,
                  transportMode: l.transportMode == null ? null : _key(_modes, l.transportMode),
                  scope: _key(_scopes, l.scope),
                  duration: LegDurationDto(
                    minutes: l.durationMinutes,
                    status: l.durationMinutes == null ? 'unknown' : 'known',
                  ),
                  cost: LegCostDto(amountVnd: l.costVnd, status: l.costVnd == null ? 'unknown' : 'known'),
                  source: LegSourceDto(isEstimate: l.isEstimate),
                  distance: LegDistanceDto(
                    meters: l.distanceMeters,
                    status: l.distanceMeters == null ? 'unknown' : 'known',
                  ),
                ),
            ],
          ),
      ],
    );

ActivityDto _activityToDto(ItineraryActivity a) => ActivityDto(
      id: a.id,
      version: a.version,
      position: a.position,
      kind: _key(_kinds, a.kind),
      date: formatDate(a.date),
      startTime: formatClock(a.startTime),
      endTime: formatClock(a.endTime),
      durationMinutes: a.durationMinutes,
      place: _placeToDto(a.place),
      isPinned: a.isPinned,
      isManuallyEdited: a.isManuallyEdited,
      warnings: [
        for (final w in a.warnings)
          ActivityWarningDto(
            type: _key(_warnings, w.type),
            relatedActivityId: w.relatedActivityId,
            suggestedStartTime: w.suggestedStartTime == null ? null : formatClock(w.suggestedStartTime!),
          ),
      ],
      backup: a.backup == null ? null : ActivityBackupDto(place: _placeToDto(a.backup!)),
      note: a.note,
      budgetVnd: a.budgetVnd,
    );

PlaceDto _placeToDto(ActivityPlace p) => PlaceDto(
      id: p.id,
      origin: _key(_origins, p.origin),
      type: _key(_kinds, p.type),
      name: p.name,
      destinationId: p.destinationId,
      rating: p.rating,
      ratingCount: p.ratingCount,
      openingHours: OpeningHoursDto(
        status: _key(_statuses, p.openingHours.status),
        weekly: p.openingHours.weekly == null
            ? null
            : [
                for (final d in p.openingHours.weekly!)
                  OpeningDayDto(
                    dayOfWeek: d.dayOfWeek,
                    isClosed: d.isClosed,
                    periods: [
                      for (final x in d.periods) OpeningPeriodDto(open: formatClock(x.open), close: formatClock(x.close)),
                    ],
                  ),
              ],
        closedDates: [for (final d in p.openingHours.closedDates) formatDate(d)],
      ),
      price: PriceDto(amountVnd: p.price.amountVnd, status: _key(_statuses, p.price.status)),
      providerUrl: p.providerUrl,
      visitDuration: VisitDurationDto(
        minutes: p.visitMinutes,
        status: p.visitMinutes == null ? 'unknown' : 'known',
      ),
    );

/// Giá trị `type` của query tìm nơi (`place-api.md` §2.1).
String placeTypeParam(ActivityKind type) => _key(_kinds, type);

extension ActivityPatchMapper on ActivityPatch {
  /// Field của `PATCH` (§2.9), chưa có `version`: vắng là giữ, `null` là xoá.
  Map<String, Object?> toJson() => {
    'isPinned': ?isPinned,
    if (note case final note?) 'note': note.value,
    if (budgetVnd case final budget?) 'budgetVnd': budget.value,
    if (backupPlaceId case final backup?) 'backupPlaceId': backup.value,
  };
}

extension ItinerarySaveDraftMapper on ItinerarySaveDraft {
  /// Thân `PUT` (§2.8). Sửa thường không có `isPinned` (vắng là giữ giá trị cũ), `meals`, `lodgingOptions`,
  /// `validUntil`; áp đề xuất của La Cà thì có, lấy nguyên văn từ đề xuất (TASK-122). Đổi chỗ ở và Hoàn tác của nó
  /// cũng gửi `lodgingOptions`, chỉ của điểm đến được đổi (TASK-166). `isManuallyEdited` chỉ có ở
  /// thân Hoàn tác đề xuất, với dòng có `id` (TASK-124 FR-T124-3), và thân Hoàn tác sau tối ưu (TASK-123 FR-T123-6).
  /// Ghi chú, ngân sách, dự phòng chỉ gửi với `id = null`: máy chủ bỏ qua ở dòng có `id` (v0.21).
  Map<String, Object?> toJson() => {
    'version': version,
    if (validUntil case final until?) 'validUntil': until.toUtc().toIso8601String(),
    'days': [
      for (final d in days)
        {
          'date': formatDate(d.date),
          'activities': [
            for (final a in d.activities)
              {
                'id': a.id,
                'placeId': a.placeId,
                'startTime': formatClock(a.startTime),
                'endTime': formatClock(a.endTime),
                'isPinned': ?a.isPinned,
                'isManuallyEdited': ?a.isManuallyEdited,
                if (a.id == null) ...{
                  'note': ?a.note,
                  'budgetVnd': ?a.budgetVnd,
                  'backupPlaceId': ?a.backupPlaceId,
                },
              },
          ],
          if (d.meals case final meals?)
            'meals': [
              for (final m in meals)
                {'meal': m.meal.name, 'selectedPlaceIds': m.selectedPlaceIds, 'alternativePlaceIds': m.alternativePlaceIds},
            ],
        },
    ],
    if (lodgingOptions case final lodging?)
      'lodgingOptions': [
        for (final l in lodging) {'destinationId': l.destinationId, 'placeIds': l.placeIds},
      ],
  };
}

extension CustomActivityRequestMapper on CustomActivityRequest {
  /// Thân `POST` (`itinerary.md` §2.3): nơi tự nhập chưa ghim, nên `source = manual` và `coordinates = null`. Cố ý
  /// không có `placeId` và `custom.address`.
  Map<String, Object?> toJson() => {
    'itineraryVersion': itineraryVersion,
    'source': 'manual',
    'custom': {'name': name, 'kind': _customKind(kind), 'coordinates': null},
    'date': formatDate(date),
    'startTime': formatClock(startTime),
    'durationMinutes': durationMinutes,
  };
}

/// Contract chỉ nhận ba loại cho nơi tự nhập; tour tính là nơi tham quan (TASK-033 §11 A1).
String _customKind(ActivityKind kind) => switch (kind) {
  ActivityKind.dining => 'dining',
  ActivityKind.lodging => 'lodging',
  _ => 'attraction',
};

const _outcomes = {
  'improved': OptimizationOutcome.improved,
  'no_improvement': OptimizationOutcome.noImprovement,
  'insufficient_data': OptimizationOutcome.insufficientData,
  'no_days_left': OptimizationOutcome.noDaysLeft,
};
const _dayStatuses = {
  'changed': OptimizedDayStatus.changed,
  'unchanged': OptimizedDayStatus.unchanged,
  'skipped': OptimizedDayStatus.skipped,
};
const _skipReasons = {
  'not_upcoming': OptimizationSkipReason.notUpcoming,
  'intercity_travel_day': OptimizationSkipReason.intercityTravelDay,
  'route_data_missing': OptimizationSkipReason.routeDataMissing,
};

/// Giá trị enum của §3.12 phải nằm trong contract: lạ thì là body lạ, `ApiClient` đổi thành `ServerFailure`.
T _known<T>(Map<String, T> values, Object? raw, String field) =>
    values[raw] ?? (throw FormatException('$field lạ: $raw'));

TravelMinutes? _travel(Object? raw) {
  if (raw == null) return null;
  final m = raw as Map<String, dynamic>;
  return TravelMinutes(before: m['before'] as int, after: m['after'] as int);
}

/// `ItineraryOptimization` (§3.12). Không đọc `goal` và `travelMinutes` gốc: khối so sánh tự cộng từ các ngày
/// (TASK-123 FR-T123-2). Field lạ bỏ qua.
ItineraryOptimization optimizationFromJson(Map<String, dynamic> json) => ItineraryOptimization(
  baseVersion: json['baseVersion'] as int,
  outcome: _known(_outcomes, json['outcome'], 'outcome'),
  days: [
    for (final raw in json['days'] as List<dynamic>)
      () {
        final day = raw as Map<String, dynamic>;
        final reason = day['skipReason'];
        return OptimizedDay(
          date: parseDate(day['date'] as String),
          dayIndex: day['dayIndex'] as int,
          status: _known(_dayStatuses, day['status'], 'days[].status'),
          skipReason: reason == null ? null : _known(_skipReasons, reason, 'days[].skipReason'),
          travelMinutes: _travel(day['travelMinutes']),
          activities: [
            for (final a in (day['activities'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>())
              OptimizedActivity(
                activityId: a['activityId'] as String,
                startTime: parseClock(a['startTime'] as String),
                endTime: parseClock(a['endTime'] as String),
                previousStartTime: parseClock(a['previousStartTime'] as String),
                isHeld: a['isHeld'] as bool,
              ),
          ],
        );
      }(),
  ],
);
