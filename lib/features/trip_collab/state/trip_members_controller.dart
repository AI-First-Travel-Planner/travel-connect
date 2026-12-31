import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/request_keys.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_members/domain/trip_members.dart';
import '../../../core/shared/trip_members/domain/trip_members_repository.dart';
import '../../../core/shared/trip_members/state/trip_members_providers.dart';

/// Thành viên, lời mời, người xin vào của một chuyến (RD-13).
final tripMembersControllerProvider =
    AsyncNotifierProvider.autoDispose.family<TripMembersController, TripMembers, String>(
  TripMembersController.new,
  retry: (_, _) => null,
);

/// Lỗi cho biết danh sách đang hiện đã cũ: đọc lại.
const _staleCodes = {
  'TRIP_NOT_FOUND',
  'TRIP_NOT_OWNER',
  'TRIP_INVITATION_NOT_FOUND',
  'TRIP_JOIN_REQUEST_NOT_FOUND',
  'TRIP_MEMBER_NOT_FOUND',
  'TRIP_MEMBER_ROLE_FIXED',
  'TRIP_MEMBER_ALREADY_EXISTS',
  'TRIP_MEMBER_LIMIT_REACHED',
};

bool isStaleMembersFailure(Failure failure) => failure is ApiFailure && _staleCodes.contains(failure.code);

class TripMembersController extends AsyncNotifier<TripMembers> {
  TripMembersController(this.tripId);

  final String tripId;
  final _keys = RequestKeys();

  @override
  Future<TripMembers> build() async {
    ref.watch(communitySessionProvider);
    return switch (await ref.watch(tripMembersRepositoryProvider).fetchMembers(tripId)) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  /// Mời, nhắc lại, mời lại. Gửi lại sau lỗi mạng giữ khoá.
  Future<Result<TripInvitation>> invite(AuthorRef person, TripRole role) {
    final payload = ('invite', person.accountId, role);
    return _run(
      (repo) => repo.invite(tripId, accountId: person.accountId, role: role, idempotencyKey: _keys.of(payload)),
      (members, invitation) => members.copyWith(
        invitations: [
          invitation,
          for (final i in members.invitations)
            if (i.id != invitation.id && i.invitee.accountId != person.accountId) i,
        ],
      ),
      payload: payload,
    );
  }

  Future<Result<void>> revoke(String invitationId) => _run(
        (repo) => repo.revokeInvitation(tripId, invitationId),
        (members, _) => members.copyWith(
          invitations: [for (final i in members.invitations) if (i.id != invitationId) i],
        ),
      );

  Future<Result<TripMember>> addNamed(String name) {
    final payload = ('named', name);
    return _run(
      (repo) => repo.addNamed(tripId, name, idempotencyKey: _keys.of(payload)),
      _joined,
      payload: payload,
    );
  }

  Future<Result<TripMember>> setRole(String memberId, TripRole role) =>
      _run((repo) => repo.setRole(tripId, memberId, role), _joined);

  Future<Result<void>> remove(String memberId) => _run(
        (repo) => repo.removeMember(tripId, memberId),
        (members, _) => members.copyWith(members: [for (final m in members.members) if (m.id != memberId) m]),
      );

  Future<Result<TripMembers>> transferOwnership(String memberId) =>
      _run((repo) => repo.transferOwnership(tripId, memberId), (_, members) => members);

  Future<Result<TripMember>> approve(TripJoinRequest request) => _run(
        (repo) => repo.approve(tripId, request.id),
        (members, member) => _joined(members, member).copyWith(
          joinRequests: [for (final r in members.joinRequests) if (r.id != request.id) r],
          // Vào chuyến bằng mã thì lời mời đang chờ của người đó kết thúc (§2.2).
          invitations: [
            for (final i in members.invitations)
              if (i.invitee.accountId != request.applicant.accountId) i,
          ],
        ),
      );

  /// Thay người trùng mã, chưa có thì thêm cuối.
  static TripMembers _joined(TripMembers members, TripMember member) => members.copyWith(
        members: members.members.any((m) => m.id == member.id)
            ? [for (final m in members.members) m.id == member.id ? member : m]
            : [...members.members, member],
      );

  Future<Result<T>> _run<T>(
    Future<Result<T>> Function(TripMembersRepository repo) call,
    TripMembers Function(TripMembers members, T value) apply, {
    Object? payload,
  }) async {
    final link = ref.keepAlive();
    try {
      final result = await call(ref.read(tripMembersRepositoryProvider));
      if (payload != null && isFinalAnswer(result)) _keys.done(payload);
      if (!ref.mounted) return result;
      switch (result) {
        case Ok(:final value):
          final current = state.value;
          if (current == null) {
            ref.invalidateSelf();
          } else {
            state = AsyncData(apply(current, value));
          }
        case Err(:final failure) when isStaleMembersFailure(failure):
          ref.invalidateSelf();
        case Err():
          break;
      }
      return result;
    } finally {
      link.close();
    }
  }
}

/// Số người đang tính chi phí và tên chuyến, đọc riêng: lỗi ở đây không ảnh hưởng danh sách thành viên.
final tripPartyControllerProvider = AsyncNotifierProvider.autoDispose.family<TripPartyController, TripParty, String>(
  TripPartyController.new,
  retry: (_, _) => null,
);

class TripPartyController extends AsyncNotifier<TripParty> {
  TripPartyController(this.tripId);

  final String tripId;

  @override
  Future<TripParty> build() async {
    ref.watch(communitySessionProvider);
    return switch (await ref.watch(tripMembersRepositoryProvider).fetchParty(tripId)) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  /// Chuyến vừa đổi ở máy khác thì đọc lại, không ghi đè.
  Future<Result<TripParty>> setTravelerCount(int? count) async {
    final link = ref.keepAlive();
    try {
      final repository = ref.read(tripMembersRepositoryProvider);
      final TripParty party;
      try {
        // Hoàn tác bấm sau khi rời màn: bản đọc cũ đã bỏ, đọc lại để có `version`.
        party = state.value ?? await future;
      } on Failure catch (failure) {
        return Err(failure);
      }
      final result = await repository.setTravelerCount(tripId, version: party.version, travelerCount: count);
      if (!ref.mounted) return result;
      switch (result) {
        case Ok(:final value):
          state = AsyncData(value);
        case Err(failure: ApiFailure()):
          ref.invalidateSelf();
        case Err():
          break;
      }
      return result;
    } finally {
      link.close();
    }
  }
}
