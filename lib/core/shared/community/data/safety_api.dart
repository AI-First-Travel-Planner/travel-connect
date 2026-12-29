import '../../../network/api_client.dart';
import '../../../result/result.dart';

/// Đường dẫn ẩn, chặn, báo cáo của community-api, gom một chỗ.
abstract final class SafetyPaths {
  static const _base = '/api/app/v1/community';
  static const reports = '$_base/reports';
  static String hiddenPost(String postId) => '$_base/hidden-posts/${Uri.encodeComponent(postId)}';
  static String hiddenAuthor(String accountId) => '$_base/hidden-authors/${Uri.encodeComponent(accountId)}';
  static String block(String accountId) => '$_base/blocks/${Uri.encodeComponent(accountId)}';
}

/// Client HTTP typed cho `community-api.md` v0.1.3 §2.3 (chặn, ẩn) và §2.4 (báo cáo). Không đọc `data`: app không
/// dùng `isHidden`, `isBlocked`, `reportId`. Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class SafetyApi {
  const SafetyApi(this._client);

  final ApiClient _client;

  // PUT, DELETE tự idempotent nên không gửi `Idempotency-Key`.
  Future<Result<void>> set(String path, bool on) =>
      on ? _client.put<void>(path, parse: (_) {}) : _client.delete<void>(path, parse: (_) {});

  Future<Result<void>> report({
    required String targetType,
    required String targetId,
    required String reason,
    required String idempotencyKey,
  }) =>
      _client.post<void>(
        SafetyPaths.reports,
        body: {'targetType': targetType, 'targetId': targetId, 'reason': reason},
        idempotencyKey: idempotencyKey,
        parse: (_) {},
      );
}
