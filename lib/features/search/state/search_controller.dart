import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../domain/search_models.dart';
import '../domain/search_repository.dart';

/// `null` là bản này chưa có tìm tổng hợp: `openSearch` mở màn chờ (bản prod tới khi nối backend, AC-T125-7).
final searchRepositoryProvider = Provider<SearchRepository?>((ref) => null);

/// Mã tài khoản của mình, để dòng của chính mình không có nút Theo dõi; `null` là chưa biết.
final searchMyAccountIdProvider = Provider<String?>((ref) => null);

/// Kết quả của một loại đã tải tới đâu.
class SearchList {
  const SearchList({
    required this.hits,
    required this.fetched,
    required this.total,
    this.loadingMore = false,
    this.moreFailure,
  });

  final List<SearchHit> hits;

  /// Số dòng máy chủ đã trả, tính cả dòng trùng đã bỏ; là vị trí của trang tiếp.
  final int fetched;
  final int total;
  final bool loadingMore;

  /// Trang tiếp tải hỏng: giữ dòng đã có, chờ bấm Thử lại.
  final Failure? moreFailure;

  bool get hasMore => fetched < total;
}

class SearchState {
  const SearchState({
    this.home = const AsyncLoading(),
    this.query,
    this.type,
    this.groups = const AsyncLoading(),
    this.lists = const {},
  });

  final AsyncValue<SearchHome> home;

  /// Chữ của kết quả đang hiện; `null` là phần chưa gõ.
  final String? query;

  /// Thẻ đang chọn; `null` là "Tất cả".
  final SearchType? type;
  final AsyncValue<List<SearchGroup>> groups;
  final Map<SearchType, AsyncValue<SearchList>> lists;

  /// Danh sách của thẻ đang chọn.
  AsyncValue<SearchList>? get list => lists[type];

  SearchState _withHome(AsyncValue<SearchHome> home) =>
      SearchState(home: home, query: query, type: type, groups: groups, lists: lists);

  SearchState _withType(SearchType? type) =>
      SearchState(home: home, query: query, type: type, groups: groups, lists: lists);

  SearchState _withList(SearchType key, AsyncValue<SearchList> list) =>
      SearchState(home: home, query: query, type: type, groups: groups, lists: {...lists, key: list});
}

/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final searchControllerProvider =
    NotifierProvider.autoDispose<SearchController, SearchState>(SearchController.new, retry: (_, _) => null);

class SearchController extends Notifier<SearchState> {
  static const _typingPause = Duration(milliseconds: 300);

  Timer? _debounce;

  /// Tăng mỗi lần dựng lại (hết phiên), để kết quả của người trước không ghi vào trạng thái mới.
  int _session = 0;

  /// Tăng mỗi lần tìm mới hoặc xoá chữ, để kết quả cũ về muộn bị bỏ.
  int _search = 0;

  SearchRepository get _repository => ref.read(searchRepositoryProvider)!;

  @override
  SearchState build() {
    ref.watch(communitySessionProvider);
    ref.watch(searchRepositoryProvider);
    ref.onDispose(() => _debounce?.cancel());
    // Vừa chặn, bỏ chặn: kết quả đổi theo nên tải lại từ trang đầu với chữ và thẻ đang chọn.
    ref.listen(communityInteractionsProvider.select((s) => s.hideRevision), (_, _) {
      final q = state.query;
      if (q != null) unawaited(_run(q, type: state.type));
    });
    _session++;
    _search++;
    unawaited(_fetchHome());
    return const SearchState();
  }

  /// Chữ trong ô tìm vừa đổi: ngừng gõ 300 ms mới tìm.
  void setText(String text) {
    _debounce?.cancel();
    final q = text.trim();
    if (q.length < searchQueryMin) {
      _search++;
      state = SearchState(home: state.home);
    } else if (q != state.query) {
      _debounce = Timer(_typingPause, () => _run(q));
    }
  }

  /// Chạm chip: tìm luôn, không chờ.
  void searchNow(String text) {
    _debounce?.cancel();
    unawaited(_run(text.trim()));
  }

  void selectType(SearchType? type) {
    state = state._withType(type);
    if (type != null && state.list == null) unawaited(_loadList(type));
  }

  /// Thử lại đúng phần đang báo lỗi.
  void retry() {
    final SearchState(:query, :type) = state;
    if (query == null) {
      state = state._withHome(const AsyncLoading());
      unawaited(_fetchHome());
    } else if (type == null || state.groups.hasError) {
      unawaited(_run(query, type: type));
    } else {
      unawaited(_loadList(type));
    }
  }

  Future<void> loadMore() async {
    final type = state.type;
    final list = state.list?.value;
    if (type == null || list == null || list.loadingMore || !list.hasMore) return;
    final search = _search;
    state = state._withList(
      type,
      AsyncData(SearchList(hits: list.hits, fetched: list.fetched, total: list.total, loadingMore: true)),
    );
    final result = await _repository.searchType(state.query!, type, offset: list.fetched);
    if (!_isCurrent(search)) return;
    switch (result) {
      case Ok(:final value):
        final seen = {for (final h in list.hits) h.id};
        final fetched = list.fetched + value.hits.length;
        state = state._withList(
          type,
          AsyncData(SearchList(
            hits: [...list.hits, ...value.hits.where((h) => seen.add(h.id))],
            fetched: fetched,
            // Trang rỗng thì coi như hết, tránh hỏi mãi.
            total: value.hits.isEmpty ? fetched : value.total,
          )),
        );
      case Err(:final failure):
        state = state._withList(
          type,
          AsyncData(SearchList(hits: list.hits, fetched: list.fetched, total: list.total, moreFailure: failure)),
        );
    }
  }

  /// Lưu chữ đang tìm khi người dùng mở một kết quả (AC-KP-65.3). Lưu lỗi thì bỏ qua, không báo.
  Future<void> saveRecent() async {
    final q = state.query;
    if (q == null) return;
    final session = _session;
    final result = await _repository.saveRecent(q);
    if (!ref.mounted || session != _session) return;
    if (result case Ok(:final value)) {
      final home = state.home.value;
      if (home == null) return _fetchHome();
      _setRecent(home, mergeRecent([value], home.recent));
    }
  }

  /// Xoá ngay trên màn; lỗi thì trả lại các lời cũ và trả [Failure] cho màn báo.
  Future<Failure?> clearRecent() async {
    final before = state.home.value;
    if (before == null) return null;
    final session = _session;
    _setRecent(before, const []);
    final result = await _repository.clearRecent();
    if (!ref.mounted || session != _session) return null;
    if (result case Err(:final failure)) {
      _setRecent(before, mergeRecent(state.home.value?.recent ?? const [], before.recent));
      return failure;
    }
    return null;
  }

  void _setRecent(SearchHome home, List<SearchRecent> recent) =>
      state = state._withHome(AsyncData(SearchHome(recent: recent, suggestions: home.suggestions)));

  bool _isCurrent(int search) => ref.mounted && search == _search;

  Future<void> _fetchHome() async {
    final session = _session;
    final result = await _repository.fetchHome();
    if (!ref.mounted || session != _session) return;
    state = state._withHome(switch (result) {
      Ok(:final value) => AsyncData(value),
      Err(:final failure) => AsyncError(failure, StackTrace.current),
    });
  }

  Future<void> _run(String q, {SearchType? type}) async {
    final search = ++_search;
    state = SearchState(home: state.home, query: q, type: type);
    final result = await _repository.searchAll(q);
    if (!_isCurrent(search)) return;
    switch (result) {
      case Ok(value: final groups):
        final kept = groups.any((g) => g.type == type) ? type : null;
        state = SearchState(home: state.home, query: q, type: kept, groups: AsyncData(groups));
        if (kept != null) await _loadList(kept);
      case Err(:final failure):
        state = SearchState(
          home: state.home,
          query: q,
          type: type,
          groups: AsyncError(failure, StackTrace.current),
        );
    }
  }

  Future<void> _loadList(SearchType type) async {
    final search = _search;
    state = state._withList(type, const AsyncLoading());
    final result = await _repository.searchType(state.query!, type);
    if (!_isCurrent(search)) return;
    switch (result) {
      case Ok(:final value) when value.hits.isEmpty:
        // Loại không còn dòng nào thì mất thẻ; đang đứng ở đó thì về "Tất cả".
        state = SearchState(
          home: state.home,
          query: state.query,
          type: state.type == type ? null : state.type,
          groups: AsyncData([...state.groups.requireValue.where((g) => g.type != type)]),
          lists: {...state.lists}..remove(type),
        );
      case Ok(:final value):
        state = state._withList(
          type,
          AsyncData(SearchList(hits: value.hits, fetched: value.hits.length, total: value.total)),
        );
      case Err(:final failure):
        state = state._withList(type, AsyncError(failure, StackTrace.current));
    }
  }
}
