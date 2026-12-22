import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/travel_profile_dto.dart';

/// Client HTTP typed cho `account-api.md` v1.2 §2.7, §2.8. Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class TravelProfileApi {
  const TravelProfileApi(this._client);

  static const path = '/api/app/v1/account/me/travel-profile';

  final ApiClient _client;

  Future<Result<TravelProfileDto>> get() => _client.get(path, parse: _profile);

  /// PUT thay toàn bộ hồ sơ, tự idempotent nên không gửi `Idempotency-Key`. Đủ 5 khoá, mục trống là `null`.
  Future<Result<TravelProfileDto>> put(TravelProfileDto body) => _client.put(path, body: body.toJson(), parse: _profile);

  static TravelProfileDto _profile(Object? data) => TravelProfileDto.fromJson(data! as Map<String, dynamic>);
}
