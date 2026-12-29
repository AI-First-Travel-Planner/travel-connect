import '../../../result/result.dart';
import '../domain/community_models.dart';
import '../domain/community_repository.dart';
import 'safety_api.dart';

/// Ẩn bài, ẩn người, chặn, báo cáo qua `travel-backend` (community-api v0.1.3, TASK-112).
class RemoteSafetyRepository implements SafetyRepository {
  const RemoteSafetyRepository(this._api);

  final SafetyApi _api;

  @override
  Future<Result<void>> setPostHidden(String postId, bool hidden) => _api.set(SafetyPaths.hiddenPost(postId), hidden);

  @override
  Future<Result<void>> setAuthorHidden(String accountId, bool hidden) =>
      _api.set(SafetyPaths.hiddenAuthor(accountId), hidden);

  @override
  Future<Result<void>> setBlocked(String accountId, bool blocked) => _api.set(SafetyPaths.block(accountId), blocked);

  @override
  Future<Result<void>> report({
    required ReportTarget target,
    required String targetId,
    required ReportReason reason,
    required String idempotencyKey,
  }) =>
      // `ReportTarget` đặt tên trùng `targetType` của contract (`account` · `post` · `comment`).
      _api.report(targetType: target.name, targetId: targetId, reason: reason.wire, idempotencyKey: idempotencyKey);
}
