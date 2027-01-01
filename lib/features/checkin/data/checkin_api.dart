import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/checkin_place_dto.dart';

typedef CheckinRatings = ({int? food, int? price, int? space, int? service});

/// Client HTTP typed cho phần check-in của `community-api.md` v0.6. Chỉ tầng `data` gọi lớp này (rule 03 luật 2).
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
    CheckinRatings? ratings,
    int? costVnd,
    required String visibility,
    required String visitedOn,
    ({double lat, double lng})? location,
    String? tripId,
    required String idempotencyKey,
  }) => _client.post(
    _posts,
    idempotencyKey: idempotencyKey,
    body: {
      'placeId': placeId,
      'mediaIds': mediaIds,
      'story': ?story,
      if (ratings != null) 'ratings': _ratings(ratings),
      'costVnd': ?costVnd,
      'visibility': visibility,
      'visitedOn': visitedOn,
      if (location != null) 'location': {'lat': location.lat, 'lng': location.lng},
      'tripId': ?tripId,
    },
    parse: (data) => (data as Map<String, dynamic>)['id'] as String,
  );

  /// §2.12. Field `null` thì không gửi; bản ghi có giá trị `null` bên trong là gửi `null` để xoá. Không đọc phản hồi:
  /// bài đã lưu rồi thì một field lạ không được thành lỗi lưu.
  Future<Result<void>> updatePost(
    String postId, {
    required int version,
    ({String? value})? story,
    ({CheckinRatings? value})? ratings,
    ({int? value})? costVnd,
    String? visibility,
    List<String>? mediaIds,
  }) => _client.patch(
    '$_posts/$postId',
    body: {
      'version': version,
      if (story != null) 'story': story.value,
      if (ratings != null) 'ratings': switch (ratings.value) {
        null => null,
        final value => _ratings(value),
      },
      if (costVnd != null) 'costVnd': costVnd.value,
      'visibility': ?visibility,
      'mediaIds': ?mediaIds,
    },
    parse: (_) {},
  );

  /// §2.12.
  Future<Result<void>> deletePost(String postId) => _client.delete('$_posts/$postId', parse: (_) {});

  /// §2.12. Gọi lại an toàn nên không có `Idempotency-Key`. Không đọc phản hồi, như [updatePost].
  Future<Result<void>> attachTrip(String postId, String tripId) =>
      _client.put('$_posts/$postId/trip', body: {'tripId': tripId}, parse: (_) {});

  /// §2.12. Chưa gắn chuyến nào thì máy chủ cũng trả là xong.
  Future<Result<void>> detachTrip(String postId) => _client.delete('$_posts/$postId/trip', parse: (_) {});

  static Map<String, int?> _ratings(CheckinRatings ratings) => {
    'food': ratings.food,
    'price': ratings.price,
    'space': ratings.space,
    'service': ratings.service,
  };
}
