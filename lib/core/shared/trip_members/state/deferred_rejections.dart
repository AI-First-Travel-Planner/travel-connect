import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../../community/state/community_providers.dart';

/// Mã yêu cầu, lời mời vừa bấm từ chối. Danh sách ẩn ngay; máy chủ xoá hẳn nên chỉ gửi khi hết giờ hoàn tác
/// (`collab-api.md` §2.14). Nằm ngoài màn để rời màn giữa chừng vẫn gửi.
final deferredRejectionsProvider =
    NotifierProvider<DeferredRejections, Set<String>>(DeferredRejections.new);

/// Một lần bấm từ chối, kèm phiên đăng nhập lúc bấm. Hoàn tác rồi từ chối lại là lần khác.
class HeldRejection {
  HeldRejection._(this.id, this._session);

  final String id;
  final Object _session;
}

class DeferredRejections extends Notifier<Set<String>> {
  /// Đã bấm, chưa gửi.
  final _held = <String, HeldRejection>{};

  /// Máy chủ trả 410 cho cả từ chối một lời mời đã hết hạn (`collab-api.md` §2.11).
  static const _alreadyGone = {
    'TRIP_JOIN_REQUEST_NOT_FOUND',
    'TRIP_INVITATION_NOT_FOUND',
    'TRIP_INVITATION_EXPIRED',
  };

  @override
  Set<String> build() {
    // Hết phiên thì bỏ việc đang chờ, không gửi bằng tài khoản khác.
    ref.watch(communitySessionProvider);
    _held.clear();
    return const {};
  }

  bool _isCurrent(Object session) => identical(session, ref.read(communitySessionProvider));

  HeldRejection hold(String id) {
    final held = _held[id] = HeldRejection._(id, ref.read(communitySessionProvider));
    state = {...state, id};
    return held;
  }

  void restore(String id) {
    _held.remove(id);
    state = {...state}..remove(id);
  }

  /// Hết giờ hoàn tác của [held]. `null` là xong hoặc không còn gì để gửi; lỗi thì dòng hiện lại.
  Future<Failure?> commit(HeldRejection held, Future<Result<void>> Function() send) async {
    final HeldRejection(:id, _session: session) = held;
    if (!identical(_held[id], held)) return null;
    _held.remove(id);
    if (!_isCurrent(session)) return null;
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
