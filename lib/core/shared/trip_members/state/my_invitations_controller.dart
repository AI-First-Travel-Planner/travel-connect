import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../../community/state/community_providers.dart';
import '../domain/trip_members.dart';
import 'my_join_requests_controller.dart';
import 'trip_members_providers.dart';

/// Lời mời vào chuyến gửi tới tôi (RD-05g).
final myInvitationsProvider = AsyncNotifierProvider.autoDispose<MyInvitationsController, List<MyTripInvitation>>(
  MyInvitationsController.new,
  retry: (_, _) => null,
);

class MyInvitationsController extends AsyncNotifier<List<MyTripInvitation>> {
  final _busy = <String>{};

  static const _stale = {'TRIP_INVITATION_NOT_FOUND', 'TRIP_INVITATION_EXPIRED'};

  @override
  Future<List<MyTripInvitation>> build() async {
    ref.watch(communitySessionProvider);
    return switch (await ref.watch(tripMembersRepositoryProvider).myInvitations()) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  /// Trả mã chuyến vừa vào; `null` khi lời mời này đang gửi.
  Future<Result<String>?> accept(String id) async {
    if (!_busy.add(id)) return null;
    final link = ref.keepAlive();
    try {
      final result = await ref.read(tripMembersRepositoryProvider).acceptInvitation(id);
      if (!ref.mounted) return result;
      switch (result) {
        case Ok():
          state = AsyncData([for (final row in state.value ?? const <MyTripInvitation>[]) if (row.id != id) row]);
          // Yêu cầu đang chờ của cùng chuyến cũng kết thúc (`collab-api.md` §2.2).
          ref.invalidate(myJoinRequestsProvider);
        case Err(failure: ApiFailure(:final code)) when _stale.contains(code):
          ref.invalidateSelf();
        case Err():
          break;
      }
      return result;
    } finally {
      _busy.remove(id);
      link.close();
    }
  }
}
