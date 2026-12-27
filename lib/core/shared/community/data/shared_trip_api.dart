import '../../../network/api_client.dart';
import '../../../result/result.dart';
import 'dto/community_dto.dart';

/// Đường dẫn chuyến chia sẻ của community-api, gom một chỗ.
abstract final class SharedTripPaths {
  static const _base = '/api/app/v1/community/shared-trips';
  static String trip(String sharedTripId) => '$_base/${Uri.encodeComponent(sharedTripId)}';
}

/// Client HTTP typed cho `community-api.md` v0.1.3 §2.6. Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
/// TASK-109 (mở một bài) và TASK-113 (RD-10) dùng chung.
class SharedTripApi {
  const SharedTripApi(this._client);

  final ApiClient _client;

  /// Sai hình dạng contract thì `ApiClient` trả `ServerFailure`, không đưa nội dung vào lỗi (NFR-02).
  Future<Result<SharedTripDto>> getSharedTrip(String sharedTripId) => _client.get(
        SharedTripPaths.trip(sharedTripId),
        parse: (data) => SharedTripDto.fromJson(data as Map<String, dynamic>),
      );
}
