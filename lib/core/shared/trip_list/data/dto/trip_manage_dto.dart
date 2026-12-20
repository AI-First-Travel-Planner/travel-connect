import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/trip_manage.dart';
part 'trip_manage_dto.freezed.dart';
part 'trip_manage_dto.g.dart';

@freezed
abstract class TripDestinationDto with _$TripDestinationDto {
  const factory TripDestinationDto({
    required String destinationId,
    required String name,
    required int order,
  }) = _TripDestinationDto;
  factory TripDestinationDto.fromJson(Map<String, dynamic> json) => _$TripDestinationDtoFromJson(json);
}

@freezed
abstract class TripMembershipDto with _$TripMembershipDto {
  const factory TripMembershipDto({required String status, String? ownerDisplayName}) = _TripMembershipDto;
  factory TripMembershipDto.fromJson(Map<String, dynamic> json) => _$TripMembershipDtoFromJson(json);
}

@freezed
abstract class TripNextActivityDto with _$TripNextActivityDto {
  const factory TripNextActivityDto({
    String? activityId,
    String? date,
    String? startTime,
    String? placeName,
  }) = _TripNextActivityDto;
  factory TripNextActivityDto.fromJson(Map<String, dynamic> json) => _$TripNextActivityDtoFromJson(json);
}

@freezed
abstract class TripSummaryDto with _$TripSummaryDto {
  const factory TripSummaryDto({
    required String id,
    String? title,
    List<TripDestinationDto>? destinations,
    String? startDate,
    String? endDate,
    int? calendarDays,
    String? phase,
    String? scheduleStatus,
    bool? itineraryMismatch,
    String? coverImageUrl,
    int? memberCount,
    String? myRole,
    required TripMembershipDto membership,
    TripNextActivityDto? nextActivity,
    String? updatedAt,
  }) = _TripSummaryDto;
  factory TripSummaryDto.fromJson(Map<String, dynamic> json) => _$TripSummaryDtoFromJson(json);
}

@freezed
abstract class TripWillDeleteDto with _$TripWillDeleteDto {
  const factory TripWillDeleteDto({
    required bool itinerary,
    required int activityCount,
    required int expenseCount,
    required int memoryCount,
    required int noteCount,
    required int pollCount,
  }) = _TripWillDeleteDto;
  factory TripWillDeleteDto.fromJson(Map<String, dynamic> json) => _$TripWillDeleteDtoFromJson(json);
}

@freezed
abstract class TripDeletionPreviewDto with _$TripDeletionPreviewDto {
  const factory TripDeletionPreviewDto({
    required String tripId,
    required TripWillDeleteDto willDelete,
    required int otherMemberCount,
    required bool planningInProgress,
  }) = _TripDeletionPreviewDto;
  factory TripDeletionPreviewDto.fromJson(Map<String, dynamic> json) =>
      _$TripDeletionPreviewDtoFromJson(json);
}

@freezed
abstract class TripDeletedDto with _$TripDeletedDto {
  const factory TripDeletedDto({required String id, required String deletedAt}) = _TripDeletedDto;
  factory TripDeletedDto.fromJson(Map<String, dynamic> json) => _$TripDeletedDtoFromJson(json);
}

@freezed
abstract class TripPaginationDto with _$TripPaginationDto {
  const factory TripPaginationDto({required int limit, required int offset, required int total}) =
      _TripPaginationDto;
  factory TripPaginationDto.fromJson(Map<String, dynamic> json) => _$TripPaginationDtoFromJson(json);
}

@freezed
abstract class TripCountsDto with _$TripCountsDto {
  const factory TripCountsDto({required int ongoing, required int upcoming, required int past}) =
      _TripCountsDto;
  factory TripCountsDto.fromJson(Map<String, dynamic> json) => _$TripCountsDtoFromJson(json);
}

@freezed
abstract class TripListEnvelopeDto with _$TripListEnvelopeDto {
  const factory TripListEnvelopeDto({
    required bool success,
    required List<TripSummaryDto> data,
    required TripPaginationDto pagination,
    required TripCountsDto counts,
  }) = _TripListEnvelopeDto;
  factory TripListEnvelopeDto.fromJson(Map<String, dynamic> json) => _$TripListEnvelopeDtoFromJson(json);
}

extension SummaryMapping on TripSummaryDto {
  TripSummary toDomain() {
    final pending = membership.status == 'pending_approval';
    if (!pending && (updatedAt == null || DateTime.tryParse(updatedAt!)?.isUtc != true)) {
      throw const FormatException('updatedAt');
    }
    return TripSummary(
      id: id,
      title: title,
      startDate: startDate,
      endDate: endDate,
      calendarDays: calendarDays,
      updatedAt: updatedAt,
      destinations: destinations
          ?.map((d) => TripDestinationRef(destinationId: d.destinationId, name: d.name, order: d.order))
          .toList(),
      phase: phase == null ? null : TripPhase.values.asNameMap()[phase] ?? TripPhase.unknown,
      scheduleStatus: switch (scheduleStatus) {
        null => null,
        'options_ready' => ScheduleStatus.optionsReady,
        'optionsReady' => ScheduleStatus.unknown,
        _ => ScheduleStatus.values.asNameMap()[scheduleStatus] ?? ScheduleStatus.unknown,
      },
      itineraryMismatch: itineraryMismatch,
      coverImageUrl: coverImageUrl,
      memberCount: memberCount,
      myRole: myRole == null ? null : TripRole.values.asNameMap()[myRole] ?? TripRole.unknown,
      membership: TripMembership(
        status: switch (membership.status) {
          'active' => MembershipStatus.active,
          'pending_approval' => MembershipStatus.pendingApproval,
          _ => MembershipStatus.unknown,
        },
        ownerDisplayName: pending ? membership.ownerDisplayName : null,
      ),
      nextActivity: nextActivity?.toDomain(),
    );
  }
}

extension ActivityMapping on TripNextActivityDto {
  TripNextActivity toDomain() =>
      TripNextActivity(activityId: activityId, date: date, startTime: startTime, placeName: placeName);
}

extension PageMapping on TripListEnvelopeDto {
  TripListResult toDomain() {
    if (!success) throw const FormatException('success');
    return TripListResult(
      items: data.map((row) => row.toDomain()).toList(),
      pagination: (limit: pagination.limit, offset: pagination.offset, total: pagination.total),
      counts: (ongoing: counts.ongoing, upcoming: counts.upcoming, past: counts.past),
    );
  }
}

extension PreviewMapping on TripDeletionPreviewDto {
  TripDeletionPreview toDomain() => TripDeletionPreview(
    tripId: tripId,
    otherMemberCount: otherMemberCount,
    planningInProgress: planningInProgress,
    willDelete: TripWillDelete(
      itinerary: willDelete.itinerary,
      activityCount: willDelete.activityCount,
      expenseCount: willDelete.expenseCount,
      memoryCount: willDelete.memoryCount,
      noteCount: willDelete.noteCount,
      pollCount: willDelete.pollCount,
    ),
  );
}

extension DeletedMapping on TripDeletedDto {
  DeletedTrip toDomain() => DeletedTrip(id: id, deletedAt: deletedAt);
}
