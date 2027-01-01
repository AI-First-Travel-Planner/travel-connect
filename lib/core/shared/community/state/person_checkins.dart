import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../result/result.dart';
import '../domain/community_models.dart';
import 'community_providers.dart';
import 'shared_post_revision.dart';

/// Bài check-in của một người, dùng chung cho RD-08 và RD-36 (TASK-189). Bài đổi ở nơi khác trong app thì đọc lại, trong
/// lúc chờ vẫn giữ danh sách đang có. Tắt tự thử lại: màn có nút Thử lại.
final personCheckinsProvider = FutureProvider.autoDispose.family<CommunityPage<CheckinPost>, String>(
  (ref, accountId) async {
    ref.listen(sharedPostRevisionProvider, (_, _) => ref.invalidateSelf());
    // `read`: hết phiên thì repository ra bản mới lúc màn còn đang đóng, theo dõi là gọi máy chủ khi phiên đã đóng (BUG-041).
    return switch (await ref.read(peopleRepositoryProvider).fetchCheckins(accountId)) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  },
  retry: (_, _) => null,
);
