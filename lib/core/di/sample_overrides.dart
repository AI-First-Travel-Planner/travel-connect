import 'package:flutter_riverpod/misc.dart' show Override;

import '../../features/chat/data/chat_api.dart';
import '../../features/chat/data/remote_chat_thread_repository.dart';
import '../../features/chat/data/sample_chat_repository.dart';
import '../../features/chat/state/chat_list_controller.dart';
import '../../features/chat/state/chat_thread_controller.dart';
import '../../features/search/data/sample_search_repository.dart';
import '../../features/search/state/search_controller.dart';
import '../shared/community/data/community_mock_data.dart';
import '../shared/community/state/community_interactions.dart';
import '../shared/community/state/community_providers.dart';
import 'data_overrides.dart' show apiClientProvider;

/// Dữ liệu mẫu của màn chưa có API (Sang chốt 27/12/2026, kế hoạch 6 màn). Chỉ `main_dev.dart` và `main_staging.dart`
/// import tệp này; bản prod không gắn nên các màn đó vẫn là màn chờ. Nối backend xong màn nào thì xoá dòng của màn đó.
final List<Override> sampleOverrides = [
  searchRepositoryProvider.overrideWith((ref) {
    // Hết phiên thì ra bản mới, bỏ Tìm gần đây của người trước.
    ref.watch(communitySessionProvider);
    return SampleSearchRepository(
      // Lời gọi còn dở lúc hết phiên thì coi như chặn hết; kết quả đó màn cũng bỏ.
      isBlocked: (id) => !ref.mounted || ref.read(communityInteractionsProvider).isBlocked(id),
    );
  }),
  searchMyAccountIdProvider.overrideWithValue(mockMeId),
  chatRepositoryProvider.overrideWith((ref) {
    // Hết phiên thì ra bản mới, bỏ cuộc vừa mở của người trước.
    ref.watch(communitySessionProvider);
    return SampleChatRepository(
      isBlocked: (id) => !ref.mounted || ref.read(communityInteractionsProvider).isBlocked(id),
      isFollowing: (id) => ref.mounted && ref.read(communityInteractionsProvider).isFollowing(id, fallback: false),
    );
  }),
  // Đã nối máy chủ. Đặt ở đây vì bản prod chờ chính sách quyền riêng tư có mục tin nhắn (chat-api §3.5, TASK-136).
  chatThreadRepositoryProvider.overrideWith((ref) => RemoteChatThreadRepository(ChatApi(ref.watch(apiClientProvider)))),
];
