import 'dart:math';

import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/trip_manage.dart';
import 'dto/staging_trip_dto.dart';
import 'trip_manage_api.dart';
import 'trip_summary_mapper.dart';

/// Danh sách và xoá chuyến qua `travel-backend` staging (TASK-019). Không biết chuyến cục bộ chưa lên máy chủ:
/// chuyến tạo ở app hiện lên RD-11 sau TASK-020 (A2).
class RemoteTripManageRepository implements TripManageRepository {
  RemoteTripManageRepository({required this._api, DateTime Function()? clock}) : _clock = clock ?? vietnamTime;

  final TripManageApi _api;
  final DateTime Function() _clock;

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async {
    // Staging không lọc theo phase và app không gọi cách này: báo lỗi thay vì lọc sai trên một trang.
    if (phase != null) return const Err(ServerFailure());
    final size = limit.clamp(1, 50);
    final result = await _api.listTrips(limit: size, offset: offset);
    if (result case Err(:final failure)) return Err(failure);
    final page = (result as Ok<StagingTripPage>).value;
    final now = _clock();
    final items = [for (final dto in page.items) dto.toDomain(now: now)];
    int count(TripPhase group) => items.where((t) => t.phase == group).length;
    return Ok(
      TripListResult(
        items: items,
        // Chỉ đếm trang này; `loadTrips` tính lại trên toàn bộ các trang.
        counts: (
          ongoing: count(TripPhase.ongoing),
          upcoming: count(TripPhase.upcoming),
          past: count(TripPhase.past),
        ),
        pagination: (limit: page.pagination.limit, offset: page.pagination.offset, total: page.pagination.total),
      ),
    );
  }

  @override
  Future<Result<TripSummary>> fetchTrip(String tripId) async {
    final result = await _api.getTripSummary(tripId);
    return switch (result) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => Ok(value.toDomain(now: _clock())),
    };
  }

  /// Staging chưa có `deletion-preview`: dựng từ `GET /trips/{id}` (còn lập lịch không, đã có lịch trình chưa).
  /// Không có số hoạt động, chi tiêu nên các số đó là 0 và hộp xoá bỏ dòng đếm.
  @override
  Future<Result<TripDeletionPreview>> fetchDeletionPreview(String tripId) async {
    final result = await _api.getTrip(tripId);
    if (result case Err(:final failure)) return Err(failure);
    final trip = (result as Ok<StagingTripStateDto>).value;
    final status = trip.planning?.jobStatus;
    return Ok(
      TripDeletionPreview(
        tripId: trip.id,
        planningInProgress: status == 'queued' || status == 'running',
        otherMemberCount: max((trip.memberCount ?? 1) - 1, 0),
        willDelete: TripWillDelete(
          itinerary: trip.hasItinerary,
          activityCount: 0,
          expenseCount: 0,
          memoryCount: 0,
          noteCount: 0,
          pollCount: 0,
        ),
      ),
    );
  }

  @override
  Future<Result<DeletedTrip>> deleteTrip(String tripId) async {
    final result = await _api.deleteTrip(tripId);
    return switch (result) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => Ok(DeletedTrip(id: value.id, deletedAt: value.deletedAt)),
    };
  }
}
