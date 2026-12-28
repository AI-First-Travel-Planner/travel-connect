import '../../../network/api_client.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import 'dto/saved_dto.dart';

/// Đường dẫn Đã lưu của community-api, gom một chỗ.
abstract final class SavedPaths {
  static const _base = '/api/app/v1/community/me/saved';
  static const list = _base;
  static String place(String placeId) => '$_base/places/${Uri.encodeComponent(placeId)}';
}

/// Client HTTP typed cho `community-api.md` v0.1.3 §2.10 phần nơi và danh sách. Lưu, bỏ lưu chuyến ở `FeedApi`
/// (TASK-109). Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class SavedApi {
  const SavedApi(this._client);

  final ApiClient _client;

  static const _kinds = {'place', 'shared_trip'};

  /// `pagination.total` nằm ngoài `data` nên đọc cả envelope. Mục kind lạ bị bỏ (rule 04).
  Future<Result<({List<SavedItemDto> items, int total})>> list({
    required String kind,
    required int limit,
    required int offset,
  }) async {
    final result = await _client.getEnvelope(SavedPaths.list, query: {'kind': kind, 'limit': limit, 'offset': offset});
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          return Ok((
            items: [
              for (final row in (body['data'] as List).cast<Map<String, dynamic>>())
                if (_kinds.contains(row['kind'])) SavedItemDto.fromJson(row),
            ],
            total: (body['pagination'] as Map<String, dynamic>)['total'] as int,
          ));
        } catch (_) {
          // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
          return const Err(ServerFailure());
        }
    }
  }

  // PUT, DELETE tự idempotent nên không gửi `Idempotency-Key`.
  /// [note] `null` thì body không có `note`, máy chủ bỏ ghi chú cũ.
  Future<Result<SavedItemDto>> putPlace(String placeId, String? note) => _client.put(
        SavedPaths.place(placeId),
        body: {'note': ?note},
        parse: (data) => SavedItemDto.fromJson(data as Map<String, dynamic>),
      );

  /// Backend trả `{ isSaved: false }`; app không đọc body (TASK-148 §11 A3).
  Future<Result<void>> deletePlace(String placeId) => _client.delete(SavedPaths.place(placeId), parse: (_) {});
}
