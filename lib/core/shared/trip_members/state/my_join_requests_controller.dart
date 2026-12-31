import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../../community/state/community_providers.dart';
import '../../community/state/request_keys.dart';
import '../domain/trip_members.dart';
import 'trip_members_providers.dart';

/// Yêu cầu vào chuyến của tôi, đang chờ Trưởng nhóm (RD-05h, RD-11, RD-13).
final myJoinRequestsProvider = AsyncNotifierProvider.autoDispose<MyJoinRequestsController, List<MyJoinRequest>>(
  MyJoinRequestsController.new,
  retry: (_, _) => null,
);

/// Kết quả gửi mã. [alreadyWaiting]: đã xin vào chuyến này từ trước, máy chủ trả lại yêu cầu cũ.
class JoinSubmission {
  const JoinSubmission({required this.ownerName, required this.alreadyWaiting});

  final String ownerName;
  final bool alreadyWaiting;
}

class MyJoinRequestsController extends AsyncNotifier<List<MyJoinRequest>> {
  final _keys = RequestKeys();
  final _busy = <String>{};

  @override
  Future<List<MyJoinRequest>> build() async {
    ref.watch(communitySessionProvider);
    return switch (await ref.watch(tripMembersRepositoryProvider).myJoinRequests()) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  /// Xin vào bằng mã; `null` khi lần gửi trước chưa xong.
  Future<Result<JoinSubmission>?> submit(String code) => _once('submit', () async {
        final session = ref.read(communitySessionProvider);
        final before = state.value;
        final result = await ref.read(tripMembersRepositoryProvider).requestJoin(code, idempotencyKey: _keys.of(code));
        if (isFinalAnswer(result)) _keys.done(code);
        switch (result) {
          case Err(:final failure):
            return Err(failure);
          case Ok(value: final request):
            final waiting = before?.any((row) => row.id == request.id) ?? false;
            // Đổi tài khoản lúc đang gửi thì danh sách đã là của người khác.
            if (ref.mounted && identical(session, ref.read(communitySessionProvider))) {
              // Danh sách đọc lỗi hoặc chưa về thì đọc lại, không dựng danh sách thiếu.
              if (state.value case final rows? when !state.hasError) {
                state = AsyncData([request, for (final row in rows) if (row.id != request.id) row]);
              } else {
                ref.invalidateSelf();
              }
            }
            return Ok(JoinSubmission(ownerName: request.ownerName, alreadyWaiting: waiting));
        }
      });

  /// Thu hồi; `null` khi đang gửi. Yêu cầu không còn thì đọc lại danh sách.
  Future<Result<void>?> withdraw(String id) => _once(id, () async {
        final result = await ref.read(tripMembersRepositoryProvider).withdrawJoinRequest(id);
        if (!ref.mounted) return result;
        switch (result) {
          case Ok():
            state = AsyncData([for (final row in state.value ?? const <MyJoinRequest>[]) if (row.id != id) row]);
          case Err(failure: ApiFailure(code: 'TRIP_JOIN_REQUEST_NOT_FOUND')):
            ref.invalidateSelf();
          case Err():
            break;
        }
        return result;
      });

  Future<Result<T>?> _once<T>(String key, Future<Result<T>> Function() run) async {
    if (!_busy.add(key)) return null;
    final link = ref.keepAlive();
    try {
      return await run();
    } finally {
      _busy.remove(key);
      link.close();
    }
  }
}
