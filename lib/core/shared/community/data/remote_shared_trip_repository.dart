import '../../../l10n/strings.dart';
import '../../../map/map_types.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/community_models.dart';
import '../domain/community_repository.dart';
import 'community_mapper.dart';
import 'dto/community_dto.dart';
import 'shared_trip_api.dart';

/// Chuyến được chia sẻ (RD-10) và chép chuyến qua `travel-backend` (community-api v0.1.3 §2.6, §2.9, TASK-113).
/// Tên và loại nơi máy chủ trả kèm trong lịch (§3.4), không gọi thêm cho từng nơi.
class RemoteSharedTripRepository implements SharedTripRepository {
  const RemoteSharedTripRepository({required this._trips});

  final SharedTripApi _trips;

  @override
  Future<Result<SharedTripDetail>> fetchSharedTrip(String sharedTripId) async {
    switch (await _trips.getSharedTrip(sharedTripId)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final dto):
        final summary = toSummary(dto.summary);
        final itinerary = dto.itinerary;
        if (itinerary == null) return Ok(SharedTripDetail(summary: summary));
        return Ok(SharedTripDetail(
          summary: summary,
          days: [for (final (i, day) in itinerary.days.indexed) _toDay(i + 1, day)],
        ));
    }
  }

  @override
  Future<Result<String>> resolveLink(String linkToken) => _trips.getIdByLink(linkToken);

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
SharedDay _toDay(int dayIndex, SharedDayDto day) => SharedDay(
      dayIndex: dayIndex,
      date: day.date,
      destinationId: _textOf(day.destinationId),
      activities: [
        for (final a in day.activities)
          SharedActivity(
            placeId: a.place.id,
            name: _nameOf(a.place),
            type: _stopTypeOf(a.place),
            startTime: a.startTime,
            endTime: a.endTime,
            position: _positionOf(a.place.coordinates),
            address: _textOf(a.place.address),
            rating: switch (a.place.rating) { final num value => value.toDouble(), _ => null },
            ratingCount: switch (a.place.ratingCount) { final int value => value, _ => null },
            photo: switch (a.place.coverPhoto) {
              final url? => CommunityPhoto.network(url.toString()),
              null => null,
            },
          ),
      ],
    );

/// Đủ `lat`, `lng` là số và nằm trong khoảng hợp lệ mới dùng; còn lại coi là không định vị được.
MapLatLng? _positionOf(Object? raw) => switch (raw) {
      {'lat': final num lat, 'lng': final num lng} when lat.abs() <= 90 && lng.abs() <= 180 =>
        MapLatLng(lat.toDouble(), lng.toDouble()),
      _ => null,
    };

/// Sai kiểu hoặc trống thì coi là thiếu.
String? _textOf(Object? raw) {
  final text = raw is String ? raw.trim() : '';
  return text.isEmpty ? null : text;
}

/// Tên thiếu hoặc trống thì "chưa xác định", không để dòng trống (rule 04).
String _nameOf(SharedPlaceDto place) {
  final name = place.name?.trim();
  return name == null || name.isEmpty ? L10n.notDetermined : name;
}

/// `type` quyết định, riêng `attraction` xét thêm `category`. Cách chia là của app, contract không quy định (§11 A2).
StopType _stopTypeOf(SharedPlaceDto place) => switch (place.type) {
      'dining' => StopType.dining,
      'lodging' => StopType.lodging,
      'attraction' => switch (place.category) {
          'beach' => StopType.beach,
          'temple_church' => StopType.spiritual,
          'park_nature' => StopType.nature,
          'market_shopping' => StopType.shopping,
          'entertainment' => StopType.entertainment,
          _ => StopType.attraction,
        },
      _ => StopType.other,
    };
