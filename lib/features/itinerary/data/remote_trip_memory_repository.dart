import '../../../core/network/api_client.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/data/community_mapper.dart';
import '../domain/trip_memory.dart';
import 'dto/trip_memory_dto.dart';

/// Kỷ niệm của chuyến qua `GET /trip/trips/{tripId}/memories` (`community-api.md` v0.6 §2.13).
class RemoteTripMemoryRepository implements TripMemoryRepository {
  const RemoteTripMemoryRepository(this._client);

  final ApiClient _client;

  static String path(String tripId) => '/api/app/v1/trip/trips/${Uri.encodeComponent(tripId)}/memories';

  @override
  Future<Result<TripMemoryPage>> fetchMemories(String tripId, {required int limit, required int offset}) async {
    final result = await _client.getEnvelope(path(tripId), query: {'limit': limit, 'offset': offset});
    return switch (result) {
      Ok(:final value) => _parse(value),
      Err(:final failure) => Err(failure),
    };
  }

  static Result<TripMemoryPage> _parse(Map<String, dynamic> body) {
    try {
      final rows = body['data'] as List<dynamic>;
      return Ok(
        TripMemoryPage(
          items: [
            for (final row in rows.cast<Map<String, dynamic>>())
              // Bản sau của contract thêm nguồn khác, dòng đó có thể thiếu field: bỏ qua trước khi đọc.
              if (row['source'] == 'checkin') _toMemory(TripMemoryDto.fromJson(row)),
          ],
          rowCount: rows.length,
          total: (body['pagination'] as Map<String, dynamic>)['total'] as int,
        ),
      );
    } catch (_) {
      return const Err(ServerFailure());
    }
  }

  static TripMemory _toMemory(TripMemoryDto dto) => TripMemory(
    id: dto.id,
    visitedOn: dto.visitedOn,
    author: toAuthor(dto.createdBy),
    thumb: toPhoto(dto.photo),
    photo: toPhoto(dto.photo, large: true),
    checkInId: dto.checkInId,
    placeName: dto.placeName,
  );
}
