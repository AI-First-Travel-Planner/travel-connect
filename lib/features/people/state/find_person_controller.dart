import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/domain/username_rule.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';

class FindPersonState {
  const FindPersonState({this.query = '', this.problem, this.result});

  /// Tên trong ô, đã chuẩn hoá.
  final String query;

  /// Câu báo dưới ô.
  final UsernameProblem? problem;

  /// `null` là chưa tìm; đang tải gồm cả lúc chờ dừng gõ; dữ liệu `null` là không thấy.
  final AsyncValue<PersonProfile?>? result;
}

/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final findPersonControllerProvider =
    NotifierProvider.autoDispose<FindPersonController, FindPersonState>(FindPersonController.new, retry: (_, _) => null);

/// Tìm bạn bè theo đúng tên người dùng (RD-03o).
class FindPersonController extends Notifier<FindPersonState> {
  static const _typingPause = Duration(milliseconds: 400);

  Timer? _debounce;

  /// Tăng mỗi lần đổi chữ, tìm mới hoặc hết phiên, để kết quả cũ về muộn bị bỏ.
  int _search = 0;

  bool get _waiting => _debounce?.isActive ?? false;

  @override
  FindPersonState build() {
    ref.watch(communitySessionProvider);
    ref.watch(peopleRepositoryProvider);
    ref.onDispose(() => _debounce?.cancel());
    // Chặn bỏ theo dõi cả hai chiều (AC-KP-69.2) nên quan hệ đang hiện không còn đúng.
    ref.listen(communityInteractionsProvider.select((s) => s.hideRevision), (_, _) {
      if (!_waiting && state.result != null && state.result is! AsyncError) retry();
    });
    _search++;
    return const FindPersonState();
  }

  /// Chữ trong ô vừa đổi: dừng gõ 400 ms mới tìm.
  void setText(String text) {
    final query = UsernameRule.normalize(text);
    if (query == state.query) return;
    _debounce?.cancel();
    _search++;
    state = switch (UsernameRule.check(query)) {
      UsernameProblem.chars => FindPersonState(query: query, problem: UsernameProblem.chars),
      UsernameProblem.tooShort => FindPersonState(query: query),
      null => FindPersonState(query: query, result: const AsyncLoading()),
    };
    if (state.result != null) _debounce = Timer(_typingPause, retry);
  }

  /// Phím Tìm trên bàn phím. Đang tìm hoặc đã thấy đúng người đó thì không hỏi lại.
  void submit() {
    final query = state.query;
    if (query.isEmpty) return;
    if (UsernameRule.check(query) case final problem?) {
      state = FindPersonState(query: query, problem: problem);
      return;
    }
    final result = state.result;
    if (!_waiting && (result is AsyncLoading || result?.value != null)) return;
    retry();
  }

  /// Tìm tên đang có trong ô.
  void retry() => unawaited(_run(state.query));

  Future<void> _run(String query) async {
    _debounce?.cancel();
    final search = ++_search;
    state = FindPersonState(query: query, result: const AsyncLoading());
    final result = await ref.read(peopleRepositoryProvider).findByUsername(query);
    if (!ref.mounted || search != _search) return;
    state = FindPersonState(
      query: query,
      result: switch (result) {
        Ok(:final value) => AsyncData(value),
        Err(:final failure) => AsyncError(failure, StackTrace.current),
      },
    );
  }
}
