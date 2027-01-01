import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../domain/chat_models.dart';
import '../domain/chat_repository.dart';

/// `null` là bản này chưa có trò chuyện: `openChats` mở màn chờ (bản prod tới khi nối backend, AC-T135-7).
final chatRepositoryProvider = Provider<ChatRepository?>((ref) => null);

/// Đồng hồ để ghi "Hôm qua" hay ngày; test thay bằng giờ cố định.
final chatClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

enum ChatTab {
  all(null),

  /// Lọc trên danh sách của [all], không gửi `unread` lên máy chủ, để đọc xong thì hai thẻ khớp nhau (TASK-196 §11 A4).
  unread(null),
  group(ConversationKind.tripGroup);

  const ChatTab(this.kind);

  final ConversationKind? kind;
}

/// Danh sách đã tải tới đâu; dùng cho cuộc trò chuyện và người để nhắn.
class ChatList<T> {
  const ChatList({
    this.items = const [],
    this.fetched = 0,
    this.total = 0,
    this.loadingMore = false,
    this.moreFailure,
  });

  final List<T> items;

  /// Số dòng máy chủ đã trả, tính cả dòng đã bỏ; là vị trí của trang tiếp.
  final int fetched;
  final int total;
  final bool loadingMore;

  /// Trang tiếp tải hỏng: giữ dòng đã có, chờ bấm Thử lại.
  final Failure? moreFailure;

  bool get hasMore => fetched < total;

  ChatList<T> more({bool loading = false, Failure? failure}) =>
      ChatList(items: items, fetched: fetched, total: total, loadingMore: loading, moreFailure: failure);

  /// Nối trang tiếp, bỏ dòng trùng [idOf]. [received] là số dòng máy chủ trả; 0 thì coi như hết, tránh hỏi mãi.
  ChatList<T> append(
    Iterable<T> page, {
    required int received,
    required int total,
    required String Function(T item) idOf,
  }) {
    final seen = {for (final item in items) idOf(item)};
    return ChatList(
      items: [...items, ...page.where((item) => seen.add(idOf(item)))],
      fetched: fetched + received,
      total: received == 0 ? fetched : total,
    );
  }
}

class ChatListState {
  const ChatListState({this.tab = ChatTab.all, this.lists = const {}});

  final ChatTab tab;
  final Map<ConversationKind?, AsyncValue<ChatList<Conversation>>> lists;

  /// Danh sách đứng sau thẻ đang chọn; `null` là chưa tải.
  AsyncValue<ChatList<Conversation>>? get list => lists[tab.kind];

  /// Các dòng hiện ở thẻ đang chọn.
  List<Conversation> get visible {
    final items = list?.value?.items ?? const <Conversation>[];
    return tab == ChatTab.unread ? [...items.where((c) => c.unreadCount > 0)] : items;
  }
}

/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final chatListControllerProvider =
    NotifierProvider.autoDispose<ChatListController, ChatListState>(ChatListController.new, retry: (_, _) => null);

/// Mức tối đa mỗi lời gọi của máy chủ (§2.1).
const _limitMax = 50;

class ChatListController extends Notifier<ChatListState> {
  /// Lần tải mới nhất của từng loại; kết quả của lần cũ hơn bị bỏ.
  final _loads = <ConversationKind?, Object>{};

  /// Lượt lấy lại đang chạy, trùng với một lần tải ở [_loads]; lần tải đó bị thay thì lượt này cũng hết hiệu lực.
  Object? _refreshing;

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

  /// Lấy lại đúng số dòng đã tải rồi thay toàn bộ, giữ danh sách đang hiện tới khi có bản mới; lỗi thì trả [Failure]
  /// cho màn (TASK-196 §6 quy tắc 3).
  Future<Failure?> refresh() async {
    final kind = state.tab.kind;
    final before = state.lists[kind];
    final list = before?.value;
    // Trang tiếp đang tải dở không còn khớp, thôi vòng quay của nó.
    final kept = list?.more(failure: list.moreFailure);
    final load = _refreshing = _loads[kind] = Object();
    // Danh sách của thẻ khác cũng cũ rồi: bỏ, chọn lại thì tải lại.
    _loads.removeWhere((other, _) => other != kind);
    state = ChatListState(tab: state.tab, lists: {
      kind: kept == null ? before ?? const AsyncLoading() : AsyncData(kept),
    });
    final result = await _fetch(kind, load, rows: list?.fetched ?? 0);
    if (result == null) return null;
    _refreshing = null;
    switch (result) {
      case Ok(:final value):
        _set(kind, AsyncData(value));
        return null;
      case Err(:final failure):
        // Hỏng cũng phát trạng thái mới, để cuối danh sách được dựng lại mà tải trang tiếp. Chưa có gì để giữ (lần tải
        // đầu đã bị lượt này thay) thì hiện lỗi.
        _set(kind, kept == null ? AsyncError(failure, StackTrace.current) : AsyncData(kept));
        return failure;
    }
  }

  Future<void> loadMore() async {
    final kind = state.tab.kind;
    final list = state.list?.value;
    if (list == null || list.loadingMore || !list.hasMore) return;
    if (_refreshing != null && identical(_refreshing, _loads[kind])) return;
    final loading = list.more(loading: true);
    _set(kind, AsyncData(loading));
    final result = await _repository.listConversations(kind: kind, offset: list.fetched);
    // Trong lúc chờ mà danh sách đã được thay (tải lại, chặn, hết phiên) thì trang này không còn khớp.
    if (!ref.mounted || !identical(state.lists[kind]?.value, loading)) return;
    _set(
      kind,
      AsyncData(switch (result) {
        Ok(:final value) => _append(list, value),
        Err(:final failure) => list.more(failure: failure),
      }),
    );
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
    final result = await _fetch(kind, load);
    if (result == null) return;
    _set(kind, switch (result) {
      Ok(:final value) => AsyncData(value),
      Err(:final failure) => AsyncError(failure, StackTrace.current),
    });
  }

  /// Tải trang đầu, rồi tải tiếp tới đủ [rows] dòng hoặc hết. `null` là lần tải này đã bị lần khác thay.
  Future<Result<ChatList<Conversation>>?> _fetch(ConversationKind? kind, Object load, {int rows = 0}) async {
    var list = const ChatList<Conversation>();
    do {
      final rest = rows - list.fetched;
      final result = await _repository.listConversations(
        kind: kind,
        limit: list.fetched == 0 ? rest.clamp(chatPageSize, _limitMax) : min(rest, _limitMax),
        offset: list.fetched,
      );
      if (!_isCurrent(kind, load)) return null;
      switch (result) {
        case Ok(:final value):
          list = _append(list, value);
        case Err(:final failure):
          return Err(failure);
      }
    } while (list.hasMore && list.fetched < rows);
    return Ok(list);
  }

  bool _isCurrent(ConversationKind? kind, Object load) => ref.mounted && identical(_loads[kind], load);

  void _set(ConversationKind? kind, AsyncValue<ChatList<Conversation>> list) =>
      state = ChatListState(tab: state.tab, lists: {...state.lists, kind: list});

  /// Cuộc vừa mở, chưa có tin thì không hiện (TASK-135 §6 quy tắc 3).
  static ChatList<Conversation> _append(ChatList<Conversation> list, ConversationPage page) => list.append(
        page.items.where((c) => c.lastMessage != null),
        received: page.received,
        total: page.total,
        idOf: (c) => c.id,
      );
}
