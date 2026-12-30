import '../../../core/result/result.dart';
import '../domain/trip_assistant.dart';
import 'dto/trip_assistant_dto.dart';
import 'trip_assistant_api.dart';

/// Các cuộc La Cà theo chuyến qua `travel-backend` (assistant-api v0.6 §2.4, TASK-209).
class RemoteTripAssistantRepository implements TripAssistantRepository {
  const RemoteTripAssistantRepository(this._api);

  final TripAssistantApi _api;

  @override
  Future<Result<TripAssistantPage>> listTrips({int limit = tripAssistantPageSize, int offset = 0}) async =>
      switch (await _api.trips(limit: limit, offset: offset)) {
        Ok(:final value) => Ok(TripAssistantPage(
            items: [for (final row in value.items) _toDomain(row)],
            total: value.total,
            received: value.received,
          )),
        Err(:final failure) => Err(failure),
      };

  static TripAssistant _toDomain(TripAssistantDto dto) => TripAssistant(
        tripId: dto.tripId,
        destinationNames: dto.destinationNames,
        startDate: dto.startDate,
        photoUrl: dto.photoUrl,
        last: TripAssistantMessage(
          isMine: dto.lastMessage.role == 'user',
          state: switch (dto.lastMessage.status) {
            'pending' => TripAssistantReply.pending,
            'failed' => TripAssistantReply.failed,
            _ => TripAssistantReply.answered,
          },
          text: dto.lastMessage.text,
        ),
        lastAt: dto.lastMessageAt,
      );
}
