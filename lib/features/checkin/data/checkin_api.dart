import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/checkin_place_dto.dart';

/// Client HTTP typed cho phần check-in của `community-api.md` v0.3. Chỉ tầng `data` gọi lớp này (rule 03 luật 2).
class CheckinApi {
  const CheckinApi(this._client);

  static const _placeSuggestions = '/api/app/v1/community/checkin/place-suggestions';

  final ApiClient _client;

  /// §2.12. Chỉ đọc nên không có `Idempotency-Key`.
  Future<Result<CheckinPlaceSuggestionsDto>> placeSuggestions({
    ({double lat, double lng})? location,
    String? query,
    required int limit,
  }) => _client.postWithoutIdempotency(
    _placeSuggestions,
    body: {
      if (location != null) 'location': {'lat': location.lat, 'lng': location.lng},
      'q': ?query,
      'limit': limit,
    },
    parse: (data) => CheckinPlaceSuggestionsDto.fromJson(data as Map<String, dynamic>),
  );
}
