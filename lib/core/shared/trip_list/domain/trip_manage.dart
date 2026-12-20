import '../../../result/result.dart';

enum TripPhase { ongoing, upcoming, past, unknown }

enum ScheduleStatus { none, planning, optionsReady, failed, saved, mismatch, unknown }

enum TripRole { owner, editor, viewer, unknown }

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
    this.updatedAt,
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
  final String? updatedAt;
  bool get isPending => membership.status == MembershipStatus.pendingApproval;
  bool get canDelete => membership.status == MembershipStatus.active && myRole == TripRole.owner;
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

DateTime vietnamTime() => DateTime.now().toUtc().add(const Duration(hours: 7));
