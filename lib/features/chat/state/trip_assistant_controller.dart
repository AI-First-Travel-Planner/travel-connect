import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../domain/trip_assistant.dart';
import 'chat_list_controller.dart' show ChatList;

/// `null` là bản này chưa có trò chuyện (prod): không gọi máy chủ, không có khối các chuyến.
final tripAssistantRepositoryProvider = Provider<TripAssistantRepository?>((ref) => null);

class TripAssistantState {
  const TripAssistantState({this.list, this.expanded = false});

  /// `null` là không có cổng.
  final AsyncValue<ChatList<TripAssistant>>? list;

  /// Đã bấm "Xem thêm chuyến".
  final bool expanded;

  List<TripAssistant> get _items => list?.value?.items ?? const [];

  List<TripAssistant> get visible => expanded ? _items : [..._items.take(tripAssistantPreview)];

  bool get _hidesLoaded => !expanded && _items.length > tripAssistantPreview;

  bool get canShowMore => _hidesLoaded || (list?.value?.hasMore ?? false);
}

/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final tripAssistantControllerProvider =
    NotifierProvider.autoDispose<TripAssistantController, TripAssistantState>(
      TripAssistantController.new,
      retry: (_, _) => null,
    );

/// Mức tối đa mỗi lời gọi của máy chủ (§2.4).
const _limitMax = 50;

/// Các dòng La Cà theo chuyến ở RD-03. Làm mới theo đúng cách của danh sách người (`ChatListController`) nhưng tải
/// riêng: phần này hỏng không đụng phần kia (TASK-209 §6 quy tắc 3, 4).
class TripAssistantController extends Notifier<TripAssistantState> {
  /// Lần tải mới nhất; kết quả của lần cũ hơn bị bỏ.
  Object? _load;
  bool _refreshing = false;

  /// Bấm tải thêm lúc đang làm mới: làm mới xong thì tải.
  bool _moreAfterRefresh = false;

  @override
  TripAssistantState build() {
    ref.watch(communitySessionProvider);
    _load = null;
    _refreshing = _moreAfterRefresh = false;
    if (ref.watch(tripAssistantRepositoryProvider) == null) return const TripAssistantState();
    unawaited(_loadFirst());
    return const TripAssistantState(list: AsyncLoading());
  }

  void retry() {
    _set(const AsyncLoading());
    unawaited(_loadFirst());
  }

  /// Lấy lại đúng số dòng đã tải rồi thay toàn bộ, giữ các dòng đang hiện tới khi có bản mới; lỗi thì trả [Failure].
  Future<Failure?> refresh() async {
    final before = state.list;
    if (before == null) return null;
    final list = before.value;
    final load = _load = Object();
    _refreshing = true;
    // Trang tiếp đang tải dở không còn khớp, thôi vòng quay của nó.
    _moreAfterRefresh = false;
    final kept = list?.more(failure: list.moreFailure);
    if (kept != null) _set(AsyncData(kept));
    final result = await _fetch(load, rows: list?.fetched ?? 0);
    if (result == null) return null;
    _refreshing = false;
    final failure = switch (result) {
      Ok() => null,
      Err(:final failure) => failure,
    };
    _set(switch (result) {
      Ok(:final value) => AsyncData(value),
      Err(:final failure) => kept == null ? AsyncError(failure, StackTrace.current) : AsyncData(kept),
    });
    if (_moreAfterRefresh) {
      _moreAfterRefresh = false;
      unawaited(_loadMore());
    }
    return failure;
  }

  /// "Xem thêm chuyến": hiện hết phần đã tải trước, còn trang sau thì lần bấm kế mới tải (§6 quy tắc 2).
  Future<void> showMore() async {
    final revealed = state._hidesLoaded;
    if (!state.expanded) state = TripAssistantState(list: state.list, expanded: true);
    if (!revealed) await _loadMore();
  }

  Future<void> _loadMore() async {
    final list = state.list?.value;
    if (list == null || list.loadingMore || !list.hasMore) return;
    final loading = list.more(loading: true);
    _set(AsyncData(loading));
    if (_refreshing) {
      _moreAfterRefresh = true;
      return;
    }
    final result = await ref.read(tripAssistantRepositoryProvider)!.listTrips(offset: list.fetched);
    // Trong lúc chờ mà danh sách đã được thay (làm mới, hết phiên) thì trang này không còn khớp.
    if (!ref.mounted || !identical(state.list?.value, loading)) return;
    _set(AsyncData(switch (result) {
      Ok(:final value) => _append(list, value),
      Err(:final failure) => list.more(failure: failure),
    }));
  }

  Future<void> _loadFirst() async {
    final load = _load = Object();
    _refreshing = false;
    switch (await _fetch(load)) {
      case null:
        return;
      case Ok(:final value):
        _set(AsyncData(value));
      case Err(:final failure):
        _set(AsyncError(failure, StackTrace.current));
    }
  }

  /// Tải trang đầu, rồi tải tiếp tới đủ [rows] dòng hoặc hết. `null` là lần tải này đã bị lần khác thay.
  Future<Result<ChatList<TripAssistant>>?> _fetch(Object load, {int rows = 0}) async {
    final repository = ref.read(tripAssistantRepositoryProvider)!;
    var list = const ChatList<TripAssistant>();
    do {
      final rest = rows - list.fetched;
      final result = await repository.listTrips(
        limit: list.fetched == 0 ? rest.clamp(tripAssistantPageSize, _limitMax) : min(rest, _limitMax),
        offset: list.fetched,
      );
      if (!ref.mounted || !identical(_load, load)) return null;
      switch (result) {
        case Ok(:final value):
          list = _append(list, value);
        case Err(:final failure):
          return Err(failure);
      }
    } while (list.hasMore && list.fetched < rows);
    return Ok(list);
  }

  void _set(AsyncValue<ChatList<TripAssistant>> list) =>
      state = TripAssistantState(list: list, expanded: state.expanded);

  static ChatList<TripAssistant> _append(ChatList<TripAssistant> list, TripAssistantPage page) =>
      list.append(page.items, received: page.received, total: page.total, idOf: (t) => t.tripId);
}
