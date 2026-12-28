import '../../../core/result/result.dart';
import '../domain/trip_share.dart';
import 'dto/trip_share_dto.dart';
import 'trip_share_api.dart';

/// Chia sẻ chuyến qua `travel-backend` (community-api v0.1.3 §2.5, TASK-049).
class RemoteTripShareRepository implements TripShareRepository {
  RemoteTripShareRepository({required this._api});

  final TripShareApi _api;

  @override
  Future<Result<TripShare>> fetch(String tripId) async => _map(await _api.get(tripId));

  @override
  Future<Result<TripShare>> update(
    String tripId, {
    required ShareLevel level,
    required bool showDates,
    required bool showCost,
    CaptionEdit caption = const CaptionKeep(),
  }) async {
    final body = <String, Object?>{
      'level': level.name,
      'showDates': showDates,
      'showCost': showCost,
      ...switch (caption) {
        CaptionKeep() => const <String, Object?>{},
        CaptionClear() => const <String, Object?>{'caption': null},
        CaptionSet(:final text) => <String, Object?>{'caption': text},
      },
    };
    return _map(await _api.put(tripId, body));
  }

  @override
  Future<Result<TripShare>> rotateLink(String tripId, {required String idempotencyKey}) async =>
      _map(await _api.rotateLink(tripId, idempotencyKey: idempotencyKey));

  static Result<TripShare> _map(Result<TripShareDto> result) => switch (result) {
    Ok(:final value) => Ok(value.toDomain()),
    Err(:final failure) => Err(failure),
  };
}

extension on TripShareDto {
  TripShare toDomain() {
    final known = ShareLevel.values.where((l) => l.name == level).firstOrNull;
    return TripShare(
      tripId: tripId,
      sharedTripId: sharedTripId,
      level: known ?? ShareLevel.private,
      levelKnown: known != null,
      linkUrl: linkUrl,
      showDates: showDates,
      showCost: showCost,
      caption: caption,
      publishedAt: publishedAt,
      updatedAt: updatedAt,
    );
  }
}
