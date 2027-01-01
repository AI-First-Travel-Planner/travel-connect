import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../domain/chat_models.dart';
import 'chat_list_controller.dart';

class ChatSearchState {
  const ChatSearchState({this.query, this.result = const AsyncLoading()});

  /// Chữ của kết quả đang hiện; `null` là chưa gõ đủ [chatSearchMin] ký tự.
  final String? query;
  final AsyncValue<ChatSearchResult> result;
}

final chatSearchControllerProvider =
    NotifierProvider.autoDispose<ChatSearchController, ChatSearchState>(ChatSearchController.new, retry: (_, _) => null);

/// Tìm trong trò chuyện (RD-03m).
class ChatSearchController extends Notifier<ChatSearchState> {
  static const _typingPause = Duration(milliseconds: 300);

  Timer? _debounce;

  /// Tăng mỗi lần tìm mới, xoá chữ hoặc hết phiên, để kết quả cũ về muộn bị bỏ.
  int _search = 0;

  @override
  ChatSearchState build() {
    ref.watch(communitySessionProvider);
    ref.watch(chatRepositoryProvider);
    ref.onDispose(() => _debounce?.cancel());
    ref.listen(communityInteractionsProvider.select((s) => s.hideRevision), (_, _) => retry());
    _search++;
    return const ChatSearchState();
  }

  /// Chữ trong ô tìm vừa đổi: ngừng gõ 300 ms mới tìm.
  void setText(String text) {
    _debounce?.cancel();
    final q = text.trim();
    if (q.length < chatSearchMin) {
      _search++;
      state = const ChatSearchState();
    } else if (q != state.query) {
      _debounce = Timer(_typingPause, () => _run(q));
    }
  }

  /// Tìm lại chữ của kết quả đang hiện.
  void retry() {
    if (state.query case final q?) unawaited(_run(q));
  }

  /// Lấy lại kết quả đang hiện mà không nháy; hỏng thì giữ kết quả cũ.
  void refresh() {
    if (state.query case final q?) unawaited(_run(q, keep: true));
  }

  Future<void> _run(String q, {bool keep = false}) async {
    final search = ++_search;
    if (!keep) state = ChatSearchState(query: q);
    final result = await ref.read(chatRepositoryProvider)!.search(q);
    if (!ref.mounted || search != _search) return;
    if (keep && result is Err && state.result.hasValue) return;
    state = ChatSearchState(
      query: q,
      result: switch (result) {
        Ok(:final value) => AsyncData(value),
        Err(:final failure) => AsyncError(failure, StackTrace.current),
      },
    );
  }
}
