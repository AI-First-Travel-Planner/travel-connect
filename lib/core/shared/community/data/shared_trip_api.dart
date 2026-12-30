import '../../../network/api_client.dart';
import '../../../result/result.dart';
import 'dto/community_dto.dart';

/// Đường dẫn chuyến chia sẻ của community-api, gom một chỗ.
abstract final class SharedTripPaths {
  static const _base = '/api/app/v1/community/shared-trips';
  static String trip(String sharedTripId) => '$_base/${Uri.encodeComponent(sharedTripId)}';
  static String byLink(String linkToken) => '$_base/by-link/${Uri.encodeComponent(linkToken)}';
  static String copies(String sharedTripId) => '${trip(sharedTripId)}/copies';
}

/// Client HTTP typed cho `community-api.md` v0.1.3 §2.6, §2.9. Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
/// TASK-109 (mở một bài) và TASK-113 (RD-10) dùng chung.
class SharedTripApi {
  const SharedTripApi(this._client);

  final ApiClient _client;

  /// Sai hình dạng contract thì `ApiClient` trả `ServerFailure`, không đưa nội dung vào lỗi (NFR-02).
  Future<Result<SharedTripDto>> getSharedTrip(String sharedTripId) => _client.get(
        SharedTripPaths.trip(sharedTripId),
        parse: (data) => SharedTripDto.fromJson(data as Map<String, dynamic>),
      );

  /// §3.12, TASK-195: chỉ dùng `id`, RD-10 đọc lại chuyến theo mã đó.
  Future<Result<String>> getIdByLink(String linkToken) => _client.get(
        SharedTripPaths.byLink(linkToken),
        parse: (data) => (data as Map<String, dynamic>)['id'] as String,
      );

  /// `201` hoặc `200` đều là xong: `tripId` và `isNew` đọc từ `data`, không suy từ mã HTTP (TASK-113 FR-T113-4).
  /// [travelerCount] `null` thì không gửi khoá đó.
  Future<Result<({String tripId, bool isNew})>> copyTrip(
    String sharedTripId, {
    required String startDate,
    required int budgetVnd,
    int? travelerCount,
    required String idempotencyKey,
  }) =>
      _client.post(
        SharedTripPaths.copies(sharedTripId),
        body: {'startDate': startDate, 'budgetVnd': budgetVnd, 'travelerCount': ?travelerCount},
        idempotencyKey: idempotencyKey,
        parse: (data) {
          final json = data as Map<String, dynamic>;
          return (tripId: json['tripId'] as String, isNew: json['isNew'] as bool);
        },
      );
}
