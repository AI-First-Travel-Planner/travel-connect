import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/state/community_providers.dart';
import 'chat_list_controller.dart';

/// Người để nhắn ở tấm "Nhắn cho ai?". Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final chatContactsProvider = AsyncNotifierProvider.autoDispose<ChatContactsController, ChatList<AuthorRef>>(
  ChatContactsController.new,
  retry: (_, _) => null,
);

class ChatContactsController extends AsyncNotifier<ChatList<AuthorRef>> {
  /// Đổi mỗi lần đọc lại từ đầu, để trang gọi trước đó về muộn bị bỏ.
  Object _epoch = Object();

  @override
  Future<ChatList<AuthorRef>> build() async {
    ref.watch(communitySessionProvider);
    ref.watch(chatRepositoryProvider);
    _epoch = Object();
    return switch (await _next(const ChatList())) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  /// Đọc lại từ đầu, giữ danh sách đang hiện. Trang tiếp đang tải dở bị bỏ, nên thôi cả vòng quay của nó: đọc lại mà
  /// hỏng thì cuối danh sách vẫn tải tiếp được.
  void reload() {
    _epoch = Object();
    if (state.value case final list?) state = AsyncData(list.more(failure: list.moreFailure));
    ref.invalidateSelf();
  }

  Future<void> loadMore() async {
    final list = state.value;
    if (state.isLoading || list == null || list.loadingMore || !list.hasMore) return;
    final epoch = _epoch;
    state = AsyncData(list.more(loading: true));
    final result = await _next(list);
    if (!ref.mounted || !identical(epoch, _epoch)) return;
    state = AsyncData(switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => list.more(failure: failure),
    });
  }

  Future<Result<ChatList<AuthorRef>>> _next(ChatList<AuthorRef> list) async =>
      switch (await ref.read(chatRepositoryProvider)!.contacts(offset: list.fetched)) {
        Ok(:final value) => Ok(list.append(
            value.items,
            received: value.items.length,
            total: value.total,
            idOf: (p) => p.accountId,
          )),
        Err(:final failure) => Err(failure),
      };
}
