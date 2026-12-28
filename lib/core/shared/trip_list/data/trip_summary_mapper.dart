import '../domain/trip_manage.dart';
import 'dto/staging_trip_dto.dart';

/// Staging `TripSummary` chỉ có 10 field; phần app cần thêm được suy ra ở đây, một chỗ (TASK-019).
/// [now] là giờ Việt Nam (UTC+7), mặc định `vietnamTime()`, tiêm được để test không phụ thuộc đồng hồ máy.
extension StagingTripSummaryMapper on StagingTripSummaryDto {
  TripSummary toDomain({DateTime? now}) {
    final stops = [...destinations]..sort((a, b) => a.order.compareTo(b.order));
    return TripSummary(
      id: id,
      title: _title(stops.map((s) => s.name).toList()),
      destinations: [
        for (final s in stops) TripDestinationRef(destinationId: s.destinationId, name: s.name, order: s.order),
      ],
      startDate: startDate,
      endDate: endDate,
      calendarDays: calendarDays,
      phase: _phase(startDate, endDate, now ?? vietnamTime()),
      scheduleStatus: _status(this),
      itineraryMismatch: itineraryMismatch,
      // `trip-api` §2.3 chỉ trả chuyến của người gọi, nên người gọi là chủ chuyến.
      myRole: TripRole.owner,
      membership: const TripMembership(status: MembershipStatus.active),
      // Chưa có nguồn cho ảnh bìa, số người, việc kế tiếp: để trống, màn hiện nhãn thiếu hoặc ẩn (rule 04).
      nextActivityKnown: false,
      updatedAt: updatedAt,
      hasItinerary: hasItinerary,
    );
  }
}

/// Design RD-11: hai điểm đến đầu nối dấu phẩy, từ ba nơi thêm "và {n} nơi".
String? _title(List<String> names) => switch (names.length) {
  0 => null,
  1 || 2 => names.join(', '),
  _ => '${names[0]}, ${names[1]} và ${names.length - 2} nơi',
};

DateTime? _date(String? value) {
  final parsed = value == null ? null : DateTime.tryParse(value);
  return parsed == null ? null : DateTime.utc(parsed.year, parsed.month, parsed.day);
}

TripPhase _phase(String? startDate, String? endDate, DateTime now) {
  final start = _date(startDate);
  final end = _date(endDate);
  if (start == null || end == null) return TripPhase.unknown;
  final today = DateTime.utc(now.year, now.month, now.day);
  if (today.isBefore(start)) return TripPhase.upcoming;
  if (today.isAfter(end)) return TripPhase.past;
  return TripPhase.ongoing;
}

/// Ưu tiên: lượt đang chạy, phương án chờ chọn, lịch lệch, lịch đã lưu. Không đoán giá trị lạ.
/// `failed` không suy ra được: contract chỉ trả `planning` cho lượt chưa kết thúc vòng đời (trip-api §3.4).
ScheduleStatus _status(StagingTripSummaryDto dto) {
  final planning = dto.planning;
  if (planning != null) {
    switch (planning.jobStatus) {
      case 'queued' || 'running':
        return ScheduleStatus.planning;
      case 'succeeded':
        if (planning.optionsPending) return ScheduleStatus.optionsReady;
      default:
        return ScheduleStatus.unknown;
    }
  }
  if (dto.hasItinerary) return dto.itineraryMismatch ? ScheduleStatus.mismatch : ScheduleStatus.saved;
  return ScheduleStatus.none;
}
