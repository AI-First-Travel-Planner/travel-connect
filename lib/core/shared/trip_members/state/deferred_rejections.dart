import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../../community/state/community_providers.dart';

/// Mã yêu cầu, lời mời vừa bấm từ chối. Danh sách ẩn ngay; máy chủ xoá hẳn nên chỉ gửi khi hết giờ hoàn tác
/// (`collab-api.md` §2.14). Nằm ngoài màn để rời màn giữa chừng vẫn gửi.
final deferredRejectionsProvider =
    NotifierProvider<DeferredRejections, Set<String>>(DeferredRejections.new);

class DeferredRejections extends Notifier<Set<String>> {
  /// Đã bấm, chưa gửi; kèm phiên đăng nhập lúc bấm.
  final _held = <String, Object>{};

  static const _alreadyGone = {'TRIP_JOIN_REQUEST_NOT_FOUND', 'TRIP_INVITATION_NOT_FOUND'};

  @override
  Set<String> build() {
    // Hết phiên thì bỏ việc đang chờ, không gửi bằng tài khoản khác.
    ref.watch(communitySessionProvider);
    _held.clear();
    return const {};
  }

  bool _isCurrent(Object session) => identical(session, ref.read(communitySessionProvider));

  void hold(String id) {
    _held[id] = ref.read(communitySessionProvider);
    state = {...state, id};
  }

  void restore(String id) {
    _held.remove(id);
    state = {...state}..remove(id);
  }

  /// Hết giờ hoàn tác. `null` là xong hoặc không còn gì để gửi; lỗi thì dòng hiện lại.
  Future<Failure?> commit(String id, Future<Result<void>> Function() send) async {
    final session = _held.remove(id);
    if (session == null || !_isCurrent(session)) return null;
    final result = await send();
    if (!ref.mounted || !_isCurrent(session)) return null;
    switch (result) {
      case Ok():
        return null;
      case Err(failure: ApiFailure(:final code)) when _alreadyGone.contains(code):
        return null;
      case Err(:final failure):
        restore(id);
        return failure;
    }
  }
}
