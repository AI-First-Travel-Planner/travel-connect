import '../../../core/result/result.dart';
import 'blocked_person.dart';

/// Một trang danh sách; [total] là tổng số người đang chặn trên máy chủ.
typedef BlockedPeoplePage = ({List<BlockedPerson> items, int total});

/// Người đã chặn của tài khoản đang đăng nhập (`community-api.md` v0.1.3 §2.3).
abstract interface class BlockedPeopleRepository {
  /// `GET /community/me/blocks`, người chặn gần nhất trước.
  Future<Result<BlockedPeoplePage>> fetch({int limit = 20, int offset = 0});

  /// `DELETE /community/blocks/{accountId}`; không tự theo dõi lại.
  Future<Result<void>> unblock(String accountId);

  /// `PUT /community/blocks/{accountId}`.
  Future<Result<void>> block(String accountId);
}
