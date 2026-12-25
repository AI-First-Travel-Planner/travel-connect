import 'package:flutter/foundation.dart';

/// Một người đã chặn, theo `ProfileSummary` của `community-api.md` v0.1.3 §3.2. Contract chưa có ảnh đại diện.
@immutable
class BlockedPerson {
  const BlockedPerson({required this.accountId, this.displayName, this.username});

  final String accountId;

  /// `null` = tài khoản chưa đặt tên; màn hiện "Người dùng".
  final String? displayName;

  /// Không có `@`; `null` = chưa đặt.
  final String? username;
}
