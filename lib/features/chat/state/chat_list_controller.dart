import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../domain/chat_models.dart';
import '../domain/chat_repository.dart';

/// `null` là bản này chưa có trò chuyện: `openChats` mở màn chờ (bản prod tới khi nối backend, AC-T135-7).
final chatRepositoryProvider = Provider<ChatRepository?>((ref) => null);

/// Đồng hồ để ghi "Hôm qua" hay ngày; test thay bằng giờ cố định.
final chatClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Người để nhắn ở tấm "Nhắn cho ai?"; ném [Failure] khi lỗi.
final chatContactsProvider = FutureProvider.autoDispose<List<AuthorRef>>((ref) async {
  ref.watch(communitySessionProvider);
  return switch (await ref.watch(chatRepositoryProvider)!.contacts()) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };
}, retry: (_, _) => null);

enum ChatTab {
  all(null),

  /// Contract chưa lọc được "chưa đọc" nên lọc trên danh sách của [all] (TASK-135 §11 A3).
  unread(null),
  group(ConversationKind.tripGroup),
  direct(ConversationKind.direct);

  const ChatTab(this.kind);

  final ConversationKind? kind;
}

/// Danh sách của một loại đã tải tới đâu.
class ChatList {
  const ChatList({
    required this.items,
    required this.fetched,
    required this.total,
    this.loadingMore = false,
    this.moreFailure,
  });

  final List<Conversation> items;

  /// Số dòng máy chủ đã trả, tính cả dòng đã bỏ; là vị trí của trang tiếp.
  final int fetched;
  final int total;
  final bool loadingMore;

  /// Trang tiếp tải hỏng: giữ dòng đã có, chờ bấm Thử lại.
  final Failure? moreFailure;

  bool get hasMore => fetched < total;

  ChatList _more({bool loading = false, Failure? failure}) =>
      ChatList(items: items, fetched: fetched, total: total, loadingMore: loading, moreFailure: failure);
}

class ChatListState {
  const ChatListState({this.tab = ChatTab.all, this.lists = const {}});

  final ChatTab tab;
  final Map<ConversationKind?, AsyncValue<ChatList>> lists;

  /// Danh sách đứng sau thẻ đang chọn; `null` là chưa tải.
  AsyncValue<ChatList>? get list => lists[tab.kind];

  /// Các dòng hiện ở thẻ đang chọn.
  List<Conversation> get visible {
    final items = list?.value?.items ?? const <Conversation>[];
    return tab == ChatTab.unread ? [...items.where((c) => c.unreadCount > 0)] : items;
  }
}

/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final chatListControllerProvider =
    NotifierProvider.autoDispose<ChatListController, ChatListState>(ChatListController.new, retry: (_, _) => null);

class ChatListController extends Notifier<ChatListState> {
  /// Lần tải mới nhất của từng loại; kết quả của lần cũ hơn bị bỏ.
  final _loads = <ConversationKind?, Object>{};

  /// Lần mở nhắn riêng đang chờ.
  Object? _opening;

  ChatRepository get _repository => ref.read(chatRepositoryProvider)!;

  @override
  ChatListState build() {
    ref.watch(communitySessionProvider);
    ref.watch(chatRepositoryProvider);
    // Vừa chặn, bỏ chặn: cuộc và tin cuối đổi theo nên bỏ hết đã tải, lấy lại thẻ đang chọn.
    ref.listen(communityInteractionsProvider.select((s) => s.hideRevision), (_, _) {
      _loads.clear();
      state = ChatListState(tab: state.tab);
      retry();
    });
    _loads.clear();
    unawaited(_load(null));
    return const ChatListState(lists: {null: AsyncLoading()});
  }

  void select(ChatTab tab) {
    state = ChatListState(tab: tab, lists: state.lists);
    if (state.list == null) retry();
  }

  /// Tải thẻ đang chọn từ trang đầu.
  void retry() {
    _set(state.tab.kind, const AsyncLoading());
    unawaited(_load(state.tab.kind));
  }

  /// Kéo xuống tải lại: giữ danh sách đang hiện tới khi có bản mới; lỗi thì trả [Failure] cho màn báo.
  Future<Failure?> refresh() async {
    final kind = state.tab.kind;
    final load = _loads[kind] = Object();
    final result = await _repository.listConversations(kind: kind);
    if (!_isCurrent(kind, load)) return null;
    switch (result) {
      case Ok(:final value):
        _set(kind, AsyncData(_first(value)));
        return null;
      case Err(:final failure):
        // Lần tải đầu đang chờ đã bị lượt này thay, nên không có gì để giữ thì hiện lỗi.
        if (state.lists[kind]?.value == null) _set(kind, AsyncError(failure, StackTrace.current));
        return failure;
    }
  }

  Future<void> loadMore() async {
    final kind = state.tab.kind;
    final list = state.list?.value;
    if (list == null || list.loadingMore || !list.hasMore) return;
    final loading = list._more(loading: true);
    _set(kind, AsyncData(loading));
    final result = await _repository.listConversations(kind: kind, offset: list.fetched);
    // Trong lúc chờ mà danh sách đã được thay (tải lại, chặn, hết phiên) thì trang này không còn khớp.
    if (!ref.mounted || !identical(state.lists[kind]?.value, loading)) return;
    switch (result) {
      case Ok(:final value):
        final seen = {for (final c in list.items) c.id};
        final fetched = list.fetched + value.items.length;
        _set(
          kind,
          AsyncData(ChatList(
            items: [...list.items, ..._withMessage(value.items).where((c) => seen.add(c.id))],
            fetched: fetched,
            // Trang rỗng thì coi như hết, tránh hỏi mãi.
            total: value.items.isEmpty ? fetched : value.total,
          )),
        );
      case Err(:final failure):
        _set(kind, AsyncData(list._more(failure: failure)));
    }
  }

  /// `null` là đang mở một cuộc khác, bỏ qua lần chạm này.
  Future<Result<Conversation>?> openDirect(String accountId) async {
    if (_opening != null) return null;
    final opening = _opening = Object();
    try {
      return await _repository.openDirect(accountId);
    } finally {
      if (identical(_opening, opening)) _opening = null;
    }
  }

  /// Tấm chọn người đã đóng: thôi chờ, lần mở tấm sau chọn được ngay.
  void stopOpening() => _opening = null;

  Future<void> _load(ConversationKind? kind) async {
    final load = _loads[kind] = Object();
    final result = await _repository.listConversations(kind: kind);
    if (!_isCurrent(kind, load)) return;
    _set(kind, switch (result) {
      Ok(:final value) => AsyncData(_first(value)),
      Err(:final failure) => AsyncError(failure, StackTrace.current),
    });
  }

  bool _isCurrent(ConversationKind? kind, Object load) => ref.mounted && identical(_loads[kind], load);

  void _set(ConversationKind? kind, AsyncValue<ChatList> list) =>
      state = ChatListState(tab: state.tab, lists: {...state.lists, kind: list});

  static ChatList _first(ConversationPage page) =>
      ChatList(items: [..._withMessage(page.items)], fetched: page.items.length, total: page.total);

  /// Cuộc vừa mở, chưa có tin thì không hiện (TASK-135 §6 quy tắc 3).
  static Iterable<Conversation> _withMessage(List<Conversation> items) => items.where((c) => c.lastMessage != null);
}
