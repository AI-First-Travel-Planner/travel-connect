import '../../../network/api_client.dart';
import '../../../result/result.dart';

/// Phần của `PlaceDetail` mà RD-10 dùng: tên và loại để vẽ dòng hoạt động (TASK-113 §5).
typedef PlaceBrief = ({String name, String type, String? category});

/// Client HTTP typed cho `place-api.md` v0.2 §2.2, chỉ đọc `place.name`, `place.type`, `place.category`.
/// Staging chưa trả kèm `place` ở lịch chia sẻ (TASK-113 §11 A1) nên RD-10 phải tra từng nơi.
class PlaceNameApi {
  const PlaceNameApi(this._client);

  final ApiClient _client;

  static String _path(String placeId) => '/api/app/v1/place/places/${Uri.encodeComponent(placeId)}';

  /// Sai hình dạng contract thì `ApiClient` trả `ServerFailure`, không đưa nội dung vào lỗi (NFR-02).
  Future<Result<PlaceBrief>> brief(String placeId) => _client.get(
        _path(placeId),
        parse: (data) {
          final place = (data as Map<String, dynamic>)['place'] as Map<String, dynamic>;
          return (
            name: place['name'] as String,
            type: place['type'] as String,
            category: place['category'] as String?,
          );
        },
      );
}
