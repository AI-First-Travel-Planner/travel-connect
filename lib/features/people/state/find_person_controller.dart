import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';

/// Những người tìm thấy, gộp các trang đã tải.
class FoundPeople {
  const FoundPeople({
    this.people = const [],
    this.received = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.moreFailure,
  });

  /// Theo thứ tự máy chủ, mỗi người một lần.
  final List<AuthorRef> people;

  /// Số dòng đã nhận, kể cả dòng trùng: vị trí của trang sau.
  final int received;
  final bool hasMore;
  final bool loadingMore;
  final Failure? moreFailure;

  FoundPeople append(CommunityPage<AuthorRef> page) {
    final known = {for (final p in people) p.accountId};
    final received = this.received + page.items.length;
    return FoundPeople(
      people: [...people, for (final p in page.items) if (known.add(p.accountId)) p],
      received: received,
      hasMore: page.items.isNotEmpty && received < page.total,
    );
  }

  FoundPeople loading() => FoundPeople(people: people, received: received, hasMore: hasMore, loadingMore: true);

  FoundPeople failed(Failure failure) =>
      FoundPeople(people: people, received: received, hasMore: hasMore, moreFailure: failure);
}

class FindPersonState {
  const FindPersonState({this.query = '', this.isTooShort = false, this.result});

  /// Chữ gửi đi, đã chuẩn hoá.
  final String query;

  /// Đã bấm Tìm mà chưa đủ chữ: báo dưới ô.
  final bool isTooShort;

  /// `null` là chưa tìm; đang tải gồm cả lúc chờ dừng gõ.
  final AsyncValue<FoundPeople>? result;
}

/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final findPersonControllerProvider =
    NotifierProvider.autoDispose<FindPersonController, FindPersonState>(FindPersonController.new, retry: (_, _) => null);

/// Tìm bạn bè theo một phần tên hiển thị hoặc tên người dùng (RD-03o).
class FindPersonController extends Notifier<FindPersonState> {
  static const _typingPause = Duration(milliseconds: 400);

  /// Độ dài `q`, đếm theo ký tự Unicode (community-api v0.5 §2.1).
  static const _minQuery = 2;
  static const maxQuery = 50;

  Timer? _debounce;

  /// Tăng mỗi lần đổi chữ, tìm mới hoặc hết phiên, để kết quả cũ về muộn bị bỏ.
  int _search = 0;

  bool get _waiting => _debounce?.isActive ?? false;

  @override
  FindPersonState build() {
    ref.watch(communitySessionProvider);
    ref.watch(peopleRepositoryProvider);
    ref.onDispose(() => _debounce?.cancel());
    // Chặn bỏ theo dõi cả hai chiều (AC-KP-69.2), bỏ chặn thì máy chủ trả lại người đó: danh sách đang hiện không còn
    // đúng. Ẩn bài, ẩn người thì không đổi gì ở đây: giữ chỗ đang xem.
    ref.listen(communityInteractionsProvider.select((s) => s.blockRevision), (_, _) {
      if (!_waiting && state.result != null && state.result is! AsyncError) retry();
    });
    _search++;
    return const FindPersonState();
  }

  /// Chữ trong ô vừa đổi: dừng gõ 400 ms mới tìm.
  void setText(String text) {
    final query = _normalize(text);
    if (query == state.query) return;
    _debounce?.cancel();
    _search++;
    if (_isShort(query)) {
      state = FindPersonState(query: query);
      return;
    }
    state = FindPersonState(query: query, result: const AsyncLoading());
    _debounce = Timer(_typingPause, retry);
  }

  /// Phím Tìm trên bàn phím. Đang tìm hoặc đã thấy người thì không hỏi lại.
  void submit() {
    final query = state.query;
    if (query.isEmpty) return;
    if (_isShort(query)) {
      state = FindPersonState(query: query, isTooShort: true);
      return;
    }
    final result = state.result;
    if (!_waiting && (result is AsyncLoading || (result?.value?.people.isNotEmpty ?? false))) return;
    retry();
  }

  /// Tìm lại từ đầu chữ đang có trong ô.
  void retry() => unawaited(_run(state.query));

  /// Trang tiếp theo, và Thử lại khi trang đó lỗi.
  Future<void> loadMore() async {
    final found = state.result?.value;
    if (found == null || !found.hasMore || found.loadingMore) return;
    final query = state.query;
    final search = _search;
    void show(FoundPeople next) => state = FindPersonState(query: query, result: AsyncData(next));
    show(found.loading());
    final result = await ref.read(peopleRepositoryProvider).searchPeople(query, offset: found.received);
    if (!ref.mounted || search != _search) return;
    show(switch (result) {
      Ok(:final value) => found.append(value),
      Err(:final failure) => found.failed(failure),
    });
  }

  Future<void> _run(String query) async {
    _debounce?.cancel();
    final search = ++_search;
    state = FindPersonState(query: query, result: const AsyncLoading());
    final result = await ref.read(peopleRepositoryProvider).searchPeople(query);
    if (!ref.mounted || search != _search) return;
    state = FindPersonState(
      query: query,
      result: switch (result) {
        Ok(:final value) => AsyncData(const FoundPeople().append(value)),
        Err(:final failure) => AsyncError(failure, StackTrace.current),
      },
    );
  }

  /// Như máy chủ: bỏ khoảng trắng hai đầu và một "@" ở đầu. Chữ thường để đổi hoa thường không phải hỏi lại.
  static String _normalize(String text) {
    var query = text.trim();
    if (query.startsWith('@')) query = query.substring(1).trimLeft();
    return String.fromCharCodes(query.toLowerCase().runes.take(maxQuery)).trimRight();
  }

  static bool _isShort(String query) => query.runes.length < _minQuery;
}
