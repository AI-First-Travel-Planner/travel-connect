import 'dart:async';

import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_members/domain/trip_members.dart';
import 'package:travel_connect/core/shared/trip_members/domain/trip_members_repository.dart';

const meRef = AuthorRef(accountId: 'a-me', displayName: 'Lan', username: 'lan');
const minhRef = AuthorRef(accountId: 'a-minh', displayName: 'Minh Anh', username: 'minhanh');
const haRef = AuthorRef(accountId: 'a-ha', displayName: 'Hà Trần', username: 'ha_tran');
const namRef = AuthorRef(accountId: 'a-nam', displayName: 'Nam', username: 'nam_ng');

const ownerMe = TripMember(id: 'm-me', role: TripRole.owner, name: 'Lan', isMe: true, profile: meRef);
const viewerMinh = TripMember(id: 'm-minh', role: TripRole.viewer, name: 'Minh Anh', profile: minhRef);
const editorHa = TripMember(id: 'm-ha', role: TripRole.editor, name: 'Hà Trần', profile: haRef);
const namedGrandma = TripMember(id: 'm-ba', role: TripRole.namedOnly, name: 'Bà ngoại');

/// Chuyến Lan làm trưởng nhóm.
TripMembers ownedTrip({
  List<TripMember> others = const [viewerMinh, namedGrandma],
  List<TripInvitation> invitations = const [],
  List<TripJoinRequest> joinRequests = const [],
}) =>
    TripMembers(
      myRole: TripRole.owner,
      members: [ownerMe, ...others],
      invitations: invitations,
      joinRequests: joinRequests,
    );

/// Chuyến Minh Anh làm trưởng nhóm, Lan là [role].
TripMembers joinedTrip([TripRole role = TripRole.viewer]) => TripMembers(
      myRole: role,
      members: [
        const TripMember(id: 'm-minh', role: TripRole.owner, name: 'Minh Anh', profile: minhRef),
        TripMember(id: 'm-me', role: role, name: 'Lan', isMe: true, profile: meRef),
      ],
      invitations: const [],
      joinRequests: const [],
    );

const failOffline = OfflineFailure();
ApiFailure apiFailure(String code, String messageVi) => ApiFailure(code: code, messageVi: messageVi);

/// Kho thành viên trong bộ nhớ: ghi mọi lời gọi vào [calls], trả lỗi trong [failures] theo tên việc, treo ở [gates].
class FakeTripMembersRepository implements TripMembersRepository {
  FakeTripMembersRepository({
    TripMembers? members,
    this.party = const TripParty(version: 4, travelerCount: 1, planning: false, title: 'Đà Nẵng, Hội An'),
    this.invitations = const [],
    this.requests = const [],
  }) : members = members ?? ownedTrip();

  TripMembers members;
  TripParty party;
  List<MyTripInvitation> invitations;
  List<MyJoinRequest> requests;

  /// Yêu cầu trả về cho lần xin vào kế tiếp.
  MyJoinRequest nextRequest = const MyJoinRequest(id: 'r-new', ownerName: 'Minh Anh');

  final calls = <String>[];

  /// `Idempotency-Key` theo thứ tự gửi.
  final keys = <String>[];

  /// Lỗi cho lần gọi kế tiếp của một việc, vd `invite`. Dùng xong thì bỏ.
  final failures = <String, Failure>{};

  /// Việc có trong này chờ tới khi hoàn tất completer.
  final gates = <String, Completer<void>>{};

  var _codes = 0;

  Future<Result<T>> _answer<T>(String action, String call, T Function() value) async {
    calls.add(call);
    await gates[action]?.future;
    final failure = failures.remove(action);
    return failure == null ? Ok(value()) : Err(failure);
  }

  @override
  Future<Result<TripMembers>> fetchMembers(String tripId) => _answer('members', 'members:$tripId', () => members);

  @override
  Future<Result<TripInvitation>> invite(
    String tripId, {
    required String accountId,
    required TripRole role,
    required String idempotencyKey,
  }) {
    keys.add(idempotencyKey);
    return _answer('invite', 'invite:$accountId:${role.name}', () {
      final person = [minhRef, haRef, namRef].firstWhere((p) => p.accountId == accountId);
      return TripInvitation(id: 'i-$accountId', invitee: person, role: role, status: InvitationStatus.pending);
    });
  }

  @override
  Future<Result<void>> revokeInvitation(String tripId, String invitationId) =>
      _answer('revoke', 'revoke:$invitationId', () {});

  @override
  Future<Result<TripJoinCode>> joinCode(String tripId, {bool renew = false}) => _answer('code', 'code:$renew', () {
        if (renew) _codes++;
        final code = _codes == 0 ? 'K7M29Q' : 'P4XW8H';
        return TripJoinCode(
          code: code,
          joinUrl: 'https://example.com/j/$code',
          expiresAt: DateTime.now().add(const Duration(days: 7)),
        );
      });

  @override
  Future<Result<TripMember>> addNamed(String tripId, String name, {required String idempotencyKey}) {
    keys.add(idempotencyKey);
    return _answer('add', 'add:$name', () => TripMember(id: 'm-$name', role: TripRole.namedOnly, name: name));
  }

  @override
  Future<Result<TripMember>> setRole(String tripId, String memberId, TripRole role) =>
      _answer('role', 'role:$memberId:${role.name}', () {
        final old = members.members.firstWhere((m) => m.id == memberId);
        return TripMember(id: old.id, role: role, name: old.name, isMe: old.isMe, profile: old.profile);
      });

  @override
  Future<Result<void>> removeMember(String tripId, String memberId) => _answer('remove', 'remove:$memberId', () {});

  @override
  Future<Result<void>> leave(String tripId) => _answer('leave', 'leave:$tripId', () {});

  @override
  Future<Result<TripMembers>> transferOwnership(String tripId, String memberId) =>
      _answer('transfer', 'transfer:$memberId', () => joinedTrip(TripRole.editor));

  @override
  Future<Result<TripMember>> approve(String tripId, String requestId) => _answer('approve', 'approve:$requestId', () {
        final person = members.joinRequests.firstWhere((r) => r.id == requestId).applicant;
        return TripMember(
          id: 'm-${person.accountId}',
          role: TripRole.viewer,
          name: person.displayName,
          profile: person,
        );
      });

  @override
  Future<Result<void>> reject(String tripId, String requestId) => _answer('reject', 'reject:$requestId', () {});

  @override
  Future<Result<TripParty>> fetchParty(String tripId) => _answer('party', 'party:$tripId', () => party);

  @override
  Future<Result<TripParty>> setTravelerCount(String tripId, {required int version, required int? travelerCount}) =>
      _answer('count', 'count:$version:$travelerCount', () {
        return party = TripParty(
          version: version + 1,
          travelerCount: travelerCount,
          planning: false,
          title: party.title,
        );
      });

  @override
  Future<Result<List<MyTripInvitation>>> myInvitations() => _answer('invitations', 'invitations', () => invitations);

  @override
  Future<Result<String>> acceptInvitation(String invitationId) =>
      _answer('accept', 'accept:$invitationId', () => 'trip-of-$invitationId');

  @override
  Future<Result<void>> declineInvitation(String invitationId) => _answer('decline', 'decline:$invitationId', () {});

  @override
  Future<Result<MyJoinRequest>> requestJoin(String code, {required String idempotencyKey}) {
    keys.add(idempotencyKey);
    return _answer('join', 'join:$code', () => nextRequest);
  }

  @override
  Future<Result<List<MyJoinRequest>>> myJoinRequests() => _answer('requests', 'requests', () => requests);

  @override
  Future<Result<void>> withdrawJoinRequest(String requestId) => _answer('withdraw', 'withdraw:$requestId', () {});
}
