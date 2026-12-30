import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';

/// Gửi yêu cầu xoá tài khoản (`DELETE /api/app/v1/account/me`, account-api §2.9) và đăng xuất danh tính.
/// `Ok` (kể cả `Ok(null)` khi gọi lại mà máy chủ trả `401`) nghĩa là tài khoản đã xoá; `Err` là chưa xoá, giữ phiên để thử lại.
typedef DeleteAccount = Future<Result<DateTime?>> Function();

/// Màn RD-74 gọi xoá qua đây để feature `profile` không import feature `auth`.
/// `lib/core/di/data_overrides.dart` gắn `AuthRepository.deleteAccount`; test gắn bản giả.
final accountDeletionProvider = Provider<DeleteAccount>(
  (ref) => throw UnimplementedError('accountDeletionProvider chưa được override'),
);
