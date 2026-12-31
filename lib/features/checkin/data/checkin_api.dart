import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/checkin_place_dto.dart';

/// Client HTTP typed cho phần check-in của `community-api.md` v0.3. Chỉ tầng `data` gọi lớp này (rule 03 luật 2).
class CheckinApi {
  const CheckinApi(this._client);

  static const _placeSuggestions = '/api/app/v1/community/checkin/place-suggestions';
  static const _posts = '/api/app/v1/community/posts';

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

  /// §2.12. Field `null` thì không gửi; [ratings] gửi đủ bốn mặt. Trả mã bài, không đọc phần còn lại: bài đã lên rồi thì
  /// một field lạ trong phản hồi không được thành lỗi đăng.
  Future<Result<String>> createPost({
    required String placeId,
    required List<String> mediaIds,
    String? story,
    ({int? food, int? price, int? space, int? service})? ratings,
    int? costVnd,
    required String visibility,
    required String visitedOn,
    ({double lat, double lng})? location,
    required String idempotencyKey,
  }) => _client.post(
    _posts,
    idempotencyKey: idempotencyKey,
    body: {
      'placeId': placeId,
      'mediaIds': mediaIds,
      'story': ?story,
      if (ratings != null)
        'ratings': {
          'food': ratings.food,
          'price': ratings.price,
          'space': ratings.space,
          'service': ratings.service,
        },
      'costVnd': ?costVnd,
      'visibility': visibility,
      'visitedOn': visitedOn,
      if (location != null) 'location': {'lat': location.lat, 'lng': location.lng},
    },
    parse: (data) => (data as Map<String, dynamic>)['id'] as String,
  );
}
