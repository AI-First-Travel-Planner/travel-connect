import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../../community/data/community_mapper.dart';
import '../../trip_list/data/trip_summary_mapper.dart';
import '../../trip_list/domain/trip_manage.dart';
import '../domain/trip_access.dart';
import '../domain/trip_members.dart';
import '../domain/trip_members_repository.dart';
import 'dto/trip_members_dto.dart';
import 'trip_members_api.dart';

/// Thành viên chuyến qua `travel-backend` (`collab-api.md` v0.1).
class RemoteTripMembersRepository implements TripMembersRepository {
  const RemoteTripMembersRepository(this._api);

  final TripMembersApi _api;

  @override
  Future<Result<TripMembers>> fetchMembers(String tripId) async => _map(await _api.members(tripId), _toMembers);

  @override
  Future<Result<TripInvitation>> invite(
    String tripId, {
    required String accountId,
    required TripRole role,
    required String idempotencyKey,
  }) async =>
      _map(
        await _api.invite(tripId, accountId: accountId, role: role.name, idempotencyKey: idempotencyKey),
        _toInvitation,
      );

  @override
  Future<Result<void>> revokeInvitation(String tripId, String invitationId) =>
      _api.revokeInvitation(tripId, invitationId);

  @override
  Future<Result<TripJoinCode>> joinCode(String tripId, {bool renew = false}) async => _map(
        await _api.joinCode(tripId, renew: renew),
        (dto) => TripJoinCode(code: dto.code, joinUrl: dto.joinUrl, expiresAt: dto.expiresAt),
      );

  @override
  Future<Result<TripMember>> addNamed(String tripId, String name, {required String idempotencyKey}) async =>
      _map(await _api.addNamed(tripId, name, idempotencyKey: idempotencyKey), _toMember);

  @override
  Future<Result<TripMember>> setRole(String tripId, String memberId, TripRole role) async =>
      _map(await _api.setRole(tripId, memberId, role.name), _toMember);

  @override
  Future<Result<void>> removeMember(String tripId, String memberId) => _api.removeMember(tripId, memberId);

  @override
  Future<Result<void>> leave(String tripId) async => switch (await _api.leave(tripId)) {
        // §2.8: gọi lại sau khi đã rời.
        Err(failure: ApiFailure(code: 'TRIP_NOT_FOUND')) => const Ok(null),
        final result => result,
      };

  @override
  Future<Result<TripMembers>> transferOwnership(String tripId, String memberId) async =>
      _map(await _api.transferOwnership(tripId, memberId), _toMembers);

  @override
  Future<Result<TripMember>> approve(String tripId, String requestId) async =>
      _map(await _api.approve(tripId, requestId), _toMember);

  @override
  Future<Result<void>> reject(String tripId, String requestId) => _api.reject(tripId, requestId);

  @override
  Future<Result<TripParty>> fetchParty(String tripId) async => _map(await _api.party(tripId), _toParty);

  @override
  Future<Result<TripParty>> setTravelerCount(
    String tripId, {
    required int version,
    required int? travelerCount,
  }) async =>
      _map(await _api.setTravelerCount(tripId, version: version, travelerCount: travelerCount), _toParty);

  @override
  Future<Result<List<MyTripInvitation>>> myInvitations() async => _map(
        await _api.myInvitations(),
        (rows) => [
          for (final row in rows)
            MyTripInvitation(
              id: row.id,
              tripTitle: row.tripTitle,
              startDate: row.startDate,
              endDate: row.endDate,
              inviter: toAuthor(row.inviter),
              role: tripRoleOf(row.role),
            ),
        ],
      );

  @override
  Future<Result<String>> acceptInvitation(String invitationId) => _api.accept(invitationId);

  @override
  Future<Result<void>> declineInvitation(String invitationId) => _api.decline(invitationId);

  @override
  Future<Result<MyJoinRequest>> requestJoin(String code, {required String idempotencyKey}) async =>
      _map(await _api.requestJoin(code, idempotencyKey: idempotencyKey), _toMyRequest);

  @override
  Future<Result<List<MyJoinRequest>>> myJoinRequests() async =>
      _map(await _api.myJoinRequests(), (rows) => [for (final row in rows) _toMyRequest(row)]);

  @override
  Future<Result<void>> withdrawJoinRequest(String requestId) => _api.withdraw(requestId);
}

Result<T> _map<D, T>(Result<D> result, T Function(D dto) convert) => switch (result) {
      Ok(:final value) => Ok(convert(value)),
      Err(:final failure) => Err(failure),
    };

TripMembers _toMembers(TripMembersDto dto) => TripMembers(
      myRole: tripRoleOf(dto.myRole),
      members: [for (final m in dto.members) _toMember(m)],
      invitations: [for (final i in dto.invitations) _toInvitation(i)],
      joinRequests: [for (final r in dto.joinRequests) TripJoinRequest(id: r.id, applicant: toAuthor(r.applicant))],
    );

TripMember _toMember(TripMemberDto dto) => TripMember(
      id: dto.id,
      role: tripRoleOf(dto.role),
      name: dto.name,
      isMe: dto.isMe,
      profile: switch (dto.profile) { final profile? => toAuthor(profile), null => null },
    );

TripInvitation _toInvitation(TripInvitationDto dto) => TripInvitation(
      id: dto.id,
      invitee: toAuthor(dto.invitee),
      role: tripRoleOf(dto.role),
      status: switch (dto.status) {
        'pending' => InvitationStatus.pending,
        'declined' => InvitationStatus.declined,
        'expired' => InvitationStatus.expired,
        _ => InvitationStatus.unknown,
      },
    );

MyJoinRequest _toMyRequest(MyJoinRequestDto dto) => MyJoinRequest(id: dto.id, ownerName: dto.ownerName);

TripParty _toParty(TripPartyDto dto) {
  final stops = [...dto.destinations]..sort((a, b) => a.order.compareTo(b.order));
  final planning = dto.planning;
  return TripParty(
    version: dto.version,
    travelerCount: dto.travelerCount,
    planning: planning != null &&
        (planning.optionsPending || planning.jobStatus == 'queued' || planning.jobStatus == 'running'),
    title: tripTitleOf([for (final stop in stops) stop.name]),
  );
}
