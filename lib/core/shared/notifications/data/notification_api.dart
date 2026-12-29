import '../../../network/api_client.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import 'dto/notification_dto.dart';

/// Đường dẫn hộp thông báo của notification-api, gom một chỗ.
abstract final class NotificationPaths {
  static const _base = '/api/app/v1/notification/notifications';
  static const list = _base;
  static String read(String notificationId) => '$_base/${Uri.encodeComponent(notificationId)}/read';
  static const readAll = '$_base/read-all';
  static const unreadCount = '/api/app/v1/notification/unread-count';
}

/// Client HTTP typed cho `notification-api.md` v0.1 §2.1–2.3 (TASK-149), §2.4 (TASK-150). Chỉ tầng `data` gọi lớp này (rule 03 luật 2).
/// Không endpoint nào cần `Idempotency-Key` (contract §2): gọi lại cho cùng kết quả.
class NotificationApi {
  const NotificationApi(this._client);

  final ApiClient _client;

  /// `pagination.total` nằm ngoài `data` nên đọc cả envelope. Không gửi `unreadOnly` (mặc định `false`).
  Future<Result<({List<NotificationDto> items, int total})>> list({required int limit, required int offset}) async {
    final result = await _client.getEnvelope(NotificationPaths.list, query: {'limit': limit, 'offset': offset});
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          return Ok((
            items: [
              for (final row in (body['data'] as List).cast<Map<String, dynamic>>()) NotificationDto.fromJson(row),
            ],
            total: (body['pagination'] as Map<String, dynamic>)['total'] as int,
          ));
        } catch (_) {
          // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
          return const Err(ServerFailure());
        }
    }
  }

  Future<Result<({NotificationDto notification, int unreadCount})>> read(String notificationId) =>
      _client.postWithoutIdempotency(
        NotificationPaths.read(notificationId),
        parse: (data) {
          final json = data as Map<String, dynamic>;
          return (
            notification: NotificationDto.fromJson(json['notification'] as Map<String, dynamic>),
            unreadCount: json['unreadCount'] as int,
          );
        },
      );

  Future<Result<({int markedCount, int unreadCount})>> readAll() => _client.postWithoutIdempotency(
    NotificationPaths.readAll,
    parse: (data) {
      final json = data as Map<String, dynamic>;
      return (markedCount: json['markedCount'] as int, unreadCount: json['unreadCount'] as int);
    },
  );

  /// Số chưa đọc cho chuông (§2.4). Gọi khi mở Trang chủ, khi app trở lại màn hình, khi quay về từ RD-05;
  /// không hỏi định kỳ.
  Future<Result<int>> unreadCount() =>
      _client.get(NotificationPaths.unreadCount, parse: (data) => (data as Map<String, dynamic>)['unreadCount'] as int);
}
