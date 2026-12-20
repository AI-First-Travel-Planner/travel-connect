import '../../../mock/fixture_loader.dart';
import '../../../mock/mock_scenario.dart';
import '../../../network/api_interceptors.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/trip_manage.dart';
import 'dto/trip_manage_dto.dart';

const _missing = ApiFailure(
  code: 'TRIP_NOT_FOUND',
  messageVi: 'Không tìm thấy chuyến đi.',
  messageEn: 'Trip not found.',
);
const _forbidden = ApiFailure(
  code: 'TRIP_NOT_OWNER',
  messageVi: 'Chỉ chủ chuyến mới sửa được thông tin chuyến đi.',
  messageEn: 'Only the trip owner can edit trip details.',
);

class FakeTripManageRepository implements TripManageRepository {
  FakeTripManageRepository({
    this.source,
    this.loader,
    this.tokens,
    this.scenario,
    List<TripSummary>? seed,
    this.previews = const {},
  }) : _rows = seed == null ? null : List.of(seed);
  final LocalTripSource? source;
  final FixtureLoader? loader;
  final AccessTokenSource? tokens;
  final MockScenario Function()? scenario;
  final Map<String, TripDeletionPreview> previews;
  List<TripSummary>? _rows;
  Future<List<TripSummary>>? _loading;

  Future<List<TripSummary>> _load() async {
    final token = await tokens?.token();
    if (loader == null) return [];
    final path = token == 'mock:pending' ? 'trip/trips_pending' : 'trip/trips_user_a';
    final json = await loader!.load(path) as Map<String, dynamic>;
    if (token == 'mock:editor' || token == 'mock:viewer') {
      for (final row in json['data'] as List) {
        row['myRole'] = token!.split(':').last;
      }
    }
    return TripListEnvelopeDto.fromJson(json).toDomain().items;
  }

  Future<List<TripSummary>> _snapshot() async {
    if (_rows == null) {
      try {
        _rows = await (_loading ??= _load());
      } finally {
        _loading = null;
      }
    }
    return [..._rows!, ...?source?.snapshot()];
  }

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async {
    final mode = scenario?.call() ?? MockScenario.normal;
    final failure = scenarioFailure(mode);
    if (failure != null) return Err(failure);
    try {
      final all = mode == MockScenario.empty ? <TripSummary>[] : await _snapshot();
      int count(TripPhase group) => all.where((t) => !t.isPending && t.phase == group).length;
      final rows = all.where((t) => phase == null || t.phase == phase).toList();
      // Giữ thứ tự gốc khi hai chuyến trùng ngày.
      final order = rows.asMap().map((index, t) => MapEntry(t.id, index));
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
      final size = limit.clamp(1, 50);
      return Ok(
        TripListResult(
          items: rows.skip(offset).take(size).toList(),
          counts: (
            ongoing: count(TripPhase.ongoing),
            upcoming: count(TripPhase.upcoming),
            past: count(TripPhase.past),
          ),
          pagination: (limit: size, offset: offset, total: rows.length),
        ),
      );
    } catch (_) {
      return const Err(ServerFailure());
    }
  }

  Future<Result<T>> _asOwner<T>(String id, Future<Result<T>> Function(TripSummary) action) async {
    final failure = scenarioFailure(scenario?.call() ?? MockScenario.normal);
    if (failure != null) return Err(failure);
    try {
      final trip = (await _snapshot()).where((t) => t.id == id).firstOrNull;
      if (trip == null) return const Err(_missing);
      if (!trip.canDelete) return const Err(_forbidden);
      return await action(trip);
    } catch (_) {
      return const Err(ServerFailure());
    }
  }

  @override
  Future<Result<TripDeletionPreview>> fetchDeletionPreview(String tripId) => _asOwner(tripId, (trip) async {
    final preview = source?.preview(tripId) ?? previews[tripId];
    if (preview != null) return Ok(preview);
    if (loader != null && tripId == '01900000-0000-7000-8000-0000000b0001') {
      final json = await loader!.load('trip/deletion_preview') as Map<String, dynamic>;
      if (json['success'] != true) return const Err(ServerFailure());
      return Ok(TripDeletionPreviewDto.fromJson(json['data']).toDomain());
    }
    return Ok(
      TripDeletionPreview(
        tripId: tripId,
        planningInProgress: trip.scheduleStatus == ScheduleStatus.planning,
        otherMemberCount: (trip.memberCount ?? 1) - 1,
        willDelete: TripWillDelete(
          itinerary: trip.scheduleStatus == ScheduleStatus.saved,
          activityCount: 0,
          expenseCount: 0,
          memoryCount: 0,
          noteCount: 0,
          pollCount: 0,
        ),
      ),
    );
  });

  @override
  Future<Result<DeletedTrip>> deleteTrip(String tripId) => _asOwner(tripId, (trip) async {
    if (!_rows!.remove(trip) && source?.remove(tripId) != true) return const Err(_missing);
    return Ok(DeletedTrip(id: tripId, deletedAt: DateTime.now().toUtc().toIso8601String()));
  });
}
