import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/trip_share_dto.dart';

/// Đường dẫn community-api cho chia sẻ chuyến, gom một chỗ.
abstract final class TripSharePaths {
  static const _base = '/api/app/v1/community';
  static String share(String tripId) => '$_base/trips/${Uri.encodeComponent(tripId)}/share';
  static String linkRotation(String tripId) => '${share(tripId)}/link-rotation';
}

/// Client HTTP typed cho `community-api.md` v0.1.3 §2.5. Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class TripShareApi {
  const TripShareApi(this._client);

  final ApiClient _client;

  Future<Result<TripShareDto>> get(String tripId) => _client.get(TripSharePaths.share(tripId), parse: _share);

  /// PUT tự idempotent nên không gửi `Idempotency-Key`. [body] do repository dựng: vắng `caption` là giữ lời kể.
  Future<Result<TripShareDto>> put(String tripId, Map<String, Object?> body) =>
      _client.put(TripSharePaths.share(tripId), body: body, parse: _share);

  Future<Result<TripShareDto>> rotateLink(String tripId, {required String idempotencyKey}) =>
      _client.post(TripSharePaths.linkRotation(tripId), idempotencyKey: idempotencyKey, parse: _share);

  static TripShareDto _share(Object? data) => TripShareDto.fromJson(data! as Map<String, dynamic>);
}
