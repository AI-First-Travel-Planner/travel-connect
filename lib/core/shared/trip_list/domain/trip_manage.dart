import '../../../result/result.dart';
import '../../trip_members/domain/trip_access.dart';

enum TripPhase { ongoing, upcoming, past, unknown }

enum ScheduleStatus { none, planning, optionsReady, failed, saved, mismatch, unknown }

/// [namedOnly]: người chỉ có tên trong chuyến, không có tài khoản.
enum TripRole { owner, editor, viewer, namedOnly, unknown }

enum MembershipStatus { active, pendingApproval, unknown }

class TripDestinationRef {
  const TripDestinationRef({required this.destinationId, required this.name, required this.order});
  final String destinationId;
  final String name;
  final int order;
}

class TripMembership {
  const TripMembership({required this.status, this.ownerDisplayName});
  final MembershipStatus status;
  final String? ownerDisplayName;
}

class TripNextActivity {
  const TripNextActivity({this.activityId, this.date, this.startTime, this.placeName});
  final String? activityId;
  final String? date;
  final String? startTime;
  final String? placeName;
}

class TripSummary {
  const TripSummary({
    required this.id,
    this.title,
    this.destinations,
    this.startDate,
    this.endDate,
    this.calendarDays,
    this.phase,
    this.scheduleStatus,
    this.itineraryMismatch,
    this.coverImageUrl,
    this.memberCount,
    this.myRole,
    required this.membership,
    this.nextActivity,
    this.nextActivityKnown = true,
    this.updatedAt,
    this.hasItinerary,
  });
  final String id;
  final String? title;
  final List<TripDestinationRef>? destinations;
  final String? startDate;
  final String? endDate;
  final int? calendarDays;
  final TripPhase? phase;
  final ScheduleStatus? scheduleStatus;
  final bool? itineraryMismatch;
  final String? coverImageUrl;
  final int? memberCount;
  final TripRole? myRole;
  final TripMembership membership;
  final TripNextActivity? nextActivity;

  /// `false` khi nguồn dữ liệu không có việc kế tiếp (staging chưa có): `nextActivity == null` lúc đó
  /// là "chưa biết", không phải "hôm nay hết việc", nên thẻ ẩn dòng thay vì báo hết việc.
  final bool nextActivityKnown;
  final String? updatedAt;

  /// Đã có lịch đã lưu, kể cả khi lượt AI mới đang chạy hoặc chờ chọn; `null` khi nguồn không báo.
  final bool? hasItinerary;
  bool get isPending => membership.status == MembershipStatus.pendingApproval;
  bool get canDelete => membership.status == MembershipStatus.active && myRole.canManageTrip;
}

class TripWillDelete {
  const TripWillDelete({
    required this.itinerary,
    required this.activityCount,
    required this.expenseCount,
    required this.memoryCount,
    required this.noteCount,
    required this.pollCount,
  });
  final bool itinerary;
  final int activityCount;
  final int expenseCount;
  final int memoryCount;
  final int noteCount;
  final int pollCount;
}

class TripDeletionPreview {
  const TripDeletionPreview({
    required this.tripId,
    required this.willDelete,
    required this.otherMemberCount,
    required this.planningInProgress,
  });
  final String tripId;
  final TripWillDelete willDelete;
  final int otherMemberCount;
  final bool planningInProgress;
}

class DeletedTrip {
  const DeletedTrip({required this.id, required this.deletedAt});
  final String id;
  final String deletedAt;
}

class TripListResult {
  const TripListResult({required this.items, required this.pagination, required this.counts});
  final List<TripSummary> items;
  final ({int limit, int offset, int total}) pagination;
  final ({int ongoing, int upcoming, int past}) counts;
}

abstract interface class TripManageRepository {
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0});

  /// Một chuyến theo mã, đọc mới từ máy chủ (RD-11d).
  Future<Result<TripSummary>> fetchTrip(String tripId);
  Future<Result<TripDeletionPreview>> fetchDeletionPreview(String tripId);
  Future<Result<DeletedTrip>> deleteTrip(String tripId);
}

abstract interface class LocalTripSource {
  List<TripSummary> snapshot();
  TripDeletionPreview? preview(String id);
  bool remove(String id);
  void addListener(void Function() listener);
  void removeListener(void Function() listener);
}

/// Thứ tự hiển thị của RD-11: nhóm Đang đi, Sắp đi, Đã đi; Sắp đi theo ngày đi tăng (chưa có ngày thì cuối),
/// Đã đi theo ngày về giảm. Bằng nhau thì giữ thứ tự gốc vì `List.sort` không ổn định.
List<TripSummary> sortTripsForList(Iterable<TripSummary> trips) {
  final rows = trips.toList();
  final order = {for (final (index, t) in rows.indexed) t.id: index};
  rows.sort((a, b) {
    final group = (a.phase ?? TripPhase.unknown).index.compareTo((b.phase ?? TripPhase.unknown).index);
    if (group != 0) return group;
    final byDate = switch (a.phase) {
      TripPhase.upcoming => (a.startDate ?? 'z').compareTo(b.startDate ?? 'z'),
      TripPhase.past => (b.endDate ?? '').compareTo(a.endDate ?? ''),
      _ => 0,
    };
    return byDate != 0 ? byDate : order[a.id]!.compareTo(order[b.id]!);
  });
  return rows;
}

DateTime vietnamTime() => DateTime.now().toUtc().add(const Duration(hours: 7));
