import 'dart:math' as math;

import '../../../l10n/strings.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/community_models.dart';
import '../domain/community_repository.dart';
import 'community_mapper.dart';
import 'dto/community_dto.dart';
import 'place_name_api.dart';
import 'shared_trip_api.dart';

/// Chuyến được chia sẻ (RD-10) và chép chuyến qua `travel-backend` (community-api v0.1.3 §2.6, §2.9, TASK-113).
/// Lịch trên staging chỉ có `placeId` (§11 A1) nên tên và loại nơi lấy bằng `GET /place/places/{id}`.
class RemoteSharedTripRepository implements SharedTripRepository {
  const RemoteSharedTripRepository({required this._trips, required this._places});

  /// Số lời gọi nơi chạy cùng lúc. Chọn để không dồn tải, chưa đo (§11 A3).
  static const _maxParallel = 4;

  final SharedTripApi _trips;
  final PlaceNameApi _places;

  @override
  Future<Result<SharedTripDetail>> fetchSharedTrip(String sharedTripId) async {
    switch (await _trips.getSharedTrip(sharedTripId)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final dto):
        final summary = toSummary(dto.summary);
        final itinerary = dto.itinerary;
        if (itinerary == null) return Ok(SharedTripDetail(summary: summary));
        final briefs = await _briefs({
          for (final day in itinerary.days)
            for (final activity in day.activities) activity.placeId,
        }.toList());
        return Ok(SharedTripDetail(
          summary: summary,
          days: [for (final (i, day) in itinerary.days.indexed) _toDay(i + 1, day, briefs)],
        ));
    }
  }

  @override
  Future<Result<String>> resolveLink(String linkToken) => _trips.getIdByLink(linkToken);

  /// Mỗi `placeId` một lần, không quá [_maxParallel] lời gọi cùng lúc. Nơi lỗi thì giá trị `null`, các nơi khác vẫn có.
  Future<Map<String, PlaceBrief?>> _briefs(List<String> placeIds) async {
    final briefs = <String, PlaceBrief?>{};
    var next = 0;
    Future<void> worker() async {
      while (next < placeIds.length) {
        final id = placeIds[next++];
        briefs[id] = switch (await _places.brief(id)) {
          Ok(:final value) => value,
          Err() => null,
        };
      }
    }

    await Future.wait([for (var i = 0; i < math.min(_maxParallel, placeIds.length); i++) worker()]);
    return briefs;
  }

  @override
  Future<Result<({String tripId, bool isNew})>> copyTrip(
    String sharedTripId, {
    required String startDate,
    required int budgetVnd,
    int? travelerCount,
    required String idempotencyKey,
  }) =>
      _trips.copyTrip(
        sharedTripId,
        startDate: startDate,
        budgetVnd: budgetVnd,
        travelerCount: travelerCount,
        idempotencyKey: idempotencyKey,
      );

  /// Staging chưa có route Nhờ AI chỉnh (TASK-113 §1): báo "bản sau", không gọi mạng.
  @override
  Future<Result<String>> requestAdjustment(
    String sharedTripId, {
    required int dayCount,
    required String companions,
    int? budgetVnd,
    List<String> wishes = const [],
    String? note,
    required String idempotencyKey,
  }) async =>
      const Err(UnsupportedFailure());
}

/// Chỗ nghỉ từng đêm chưa có trên staging nên `lodgingName` để `null`.
SharedDay _toDay(int dayIndex, SharedDayDto day, Map<String, PlaceBrief?> briefs) => SharedDay(
      dayIndex: dayIndex,
      date: day.date,
      activities: [
        for (final a in day.activities)
          SharedActivity(
            placeId: a.placeId,
            name: _nameOf(briefs[a.placeId]),
            type: _stopTypeOf(briefs[a.placeId]),
            startTime: a.startTime,
            endTime: a.endTime,
          ),
      ],
    );

/// Nơi không tra được hoặc tên trống thì "chưa xác định", không để dòng trống (rule 04).
String _nameOf(PlaceBrief? place) {
  final name = place?.name.trim();
  return name == null || name.isEmpty ? L10n.notDetermined : name;
}

/// `type` quyết định, riêng `attraction` xét thêm `category`. Cách chia là của app, contract không quy định (§11 A2).
StopType _stopTypeOf(PlaceBrief? place) => switch (place?.type) {
      'dining' => StopType.dining,
      'lodging' => StopType.lodging,
      'attraction' => switch (place?.category) {
          'beach' => StopType.beach,
          'temple_church' => StopType.spiritual,
          'park_nature' => StopType.nature,
          'market_shopping' => StopType.shopping,
          'entertainment' => StopType.entertainment,
          _ => StopType.attraction,
        },
      _ => StopType.other,
    };
