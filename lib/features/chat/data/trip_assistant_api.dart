import '../../../core/network/api_client.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import 'dto/trip_assistant_dto.dart';

/// Client HTTP typed cho `assistant-api.md` v0.6 §2.4. Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class TripAssistantApi {
  const TripAssistantApi(this._client);

  final ApiClient _client;

  static const path = '/api/app/v1/assistant/trips';

  /// [received] đếm cả dòng hỏng đã bỏ. `pagination.total` nằm ngoài `data` nên đọc cả envelope.
  Future<Result<({List<TripAssistantDto> items, int received, int total})>> trips({
    required int limit,
    required int offset,
  }) async {
    switch (await _client.getEnvelope(path, query: {'limit': limit, 'offset': offset})) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          final rows = body['data'] as List;
          return Ok((
            items: [for (final row in rows) ?_row(row)],
            received: rows.length,
            total: (body['pagination'] as Map<String, dynamic>)['total'] as int,
          ));
        } catch (_) {
          // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
          return const Err(ServerFailure());
        }
    }
  }

  /// Dòng thiếu field bắt buộc thì bỏ riêng dòng đó (TASK-209 §6 quy tắc 6).
  static TripAssistantDto? _row(Object? json) {
    try {
      return TripAssistantDto.fromJson(json as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
