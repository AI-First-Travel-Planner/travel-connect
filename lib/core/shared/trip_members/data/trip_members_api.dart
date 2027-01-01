import '../../../network/api_client.dart';
import '../../../result/result.dart';
import 'dto/trip_members_dto.dart';

/// Đường dẫn của collab-api và hai đường trip-api mà RD-13 dùng.
abstract final class TripMembersPaths {
  static const _base = '/api/app/v1/trip';
  static const invitations = '$_base/invitations';
  static const joinRequests = '$_base/join-requests';
  static String trip(String tripId) => '$_base/trips/${Uri.encodeComponent(tripId)}';
  static String members(String tripId) => '${trip(tripId)}/members';
  static String member(String tripId, String memberId) => '${members(tripId)}/${Uri.encodeComponent(memberId)}';
  static String tripInvitations(String tripId) => '${trip(tripId)}/invitations';
  static String tripInvitation(String tripId, String id) => '${tripInvitations(tripId)}/${Uri.encodeComponent(id)}';
  static String joinCode(String tripId) => '${trip(tripId)}/join-code';
  static String leave(String tripId) => '${trip(tripId)}/leave';
  static String transfer(String tripId) => '${trip(tripId)}/ownership-transfer';
  static String tripJoinRequest(String tripId, String id, String action) =>
      '${trip(tripId)}/join-requests/${Uri.encodeComponent(id)}/$action';
  static String invitation(String id, String action) => '$invitations/${Uri.encodeComponent(id)}/$action';
  static String joinRequest(String id) => '$joinRequests/${Uri.encodeComponent(id)}';
}

/// Client HTTP typed cho `collab-api.md` v0.1 §2, `trip-api.md` v0.6 §2.4, §2.5 (số người).
/// Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class TripMembersApi {
  const TripMembersApi(this._client);

  final ApiClient _client;

  /// Mức tối đa của máy chủ cho hai danh sách "của tôi".
  static const _limitMax = 50;

  Future<Result<TripMembersDto>> members(String tripId) =>
      _client.get(TripMembersPaths.members(tripId), parse: _parse(TripMembersDto.fromJson));

  Future<Result<TripInvitationDto>> invite(
    String tripId, {
    required String accountId,
    required String role,
    required String idempotencyKey,
  }) =>
      _client.post(
        TripMembersPaths.tripInvitations(tripId),
        body: {'accountId': accountId, 'role': role},
        idempotencyKey: idempotencyKey,
        parse: _parse(TripInvitationDto.fromJson),
      );

  Future<Result<void>> revokeInvitation(String tripId, String id) =>
      _client.delete(TripMembersPaths.tripInvitation(tripId, id), parse: (_) {});

  Future<Result<TripJoinCodeDto>> joinCode(String tripId, {required bool renew}) => _client.postWithoutIdempotency(
        TripMembersPaths.joinCode(tripId),
        body: {'renew': renew},
        parse: _parse(TripJoinCodeDto.fromJson),
      );

  Future<Result<TripMemberDto>> addNamed(String tripId, String name, {required String idempotencyKey}) => _client.post(
        TripMembersPaths.members(tripId),
        body: {'name': name},
        idempotencyKey: idempotencyKey,
        parse: _parse(TripMemberDto.fromJson),
      );

  Future<Result<TripMemberDto>> setRole(String tripId, String memberId, String role) => _client.patch(
        TripMembersPaths.member(tripId, memberId),
        body: {'role': role},
        parse: _parse(TripMemberDto.fromJson),
      );

  Future<Result<void>> removeMember(String tripId, String memberId) =>
      _client.delete(TripMembersPaths.member(tripId, memberId), parse: (_) {});

  Future<Result<void>> leave(String tripId) =>
      _client.postWithoutIdempotency(TripMembersPaths.leave(tripId), parse: (_) {});

  Future<Result<TripMembersDto>> transferOwnership(String tripId, String memberId) => _client.postWithoutIdempotency(
        TripMembersPaths.transfer(tripId),
        body: {'memberId': memberId},
        parse: _parse(TripMembersDto.fromJson),
      );

  Future<Result<TripMemberDto>> approve(String tripId, String requestId) => _client.postWithoutIdempotency(
        TripMembersPaths.tripJoinRequest(tripId, requestId, 'approve'),
        parse: _parse(TripMemberDto.fromJson),
      );

  Future<Result<void>> reject(String tripId, String requestId) =>
      _client.postWithoutIdempotency(TripMembersPaths.tripJoinRequest(tripId, requestId, 'reject'), parse: (_) {});

  Future<Result<TripPartyDto>> party(String tripId) =>
      _client.get(TripMembersPaths.trip(tripId), parse: _parse(TripPartyDto.fromJson));

  Future<Result<TripPartyDto>> setTravelerCount(String tripId, {required int version, required int? travelerCount}) =>
      _client.patch(
        TripMembersPaths.trip(tripId),
        body: {'version': version, 'travelerCount': travelerCount},
        contentType: 'application/merge-patch+json',
        parse: _parse(TripPartyDto.fromJson),
      );

  Future<Result<List<MyTripInvitationDto>>> myInvitations() =>
      _rows(TripMembersPaths.invitations, MyTripInvitationDto.fromJson);

  Future<Result<String>> accept(String invitationId) => _client.postWithoutIdempotency(
        TripMembersPaths.invitation(invitationId, 'accept'),
        parse: _parse((json) => json['tripId'] as String),
      );

  Future<Result<void>> decline(String invitationId) =>
      _client.postWithoutIdempotency(TripMembersPaths.invitation(invitationId, 'decline'), parse: (_) {});

  Future<Result<MyJoinRequestDto>> requestJoin(String code, {required String idempotencyKey}) => _client.post(
        TripMembersPaths.joinRequests,
        body: {'code': code},
        idempotencyKey: idempotencyKey,
        parse: _parse(MyJoinRequestDto.fromJson),
      );

  Future<Result<List<MyJoinRequestDto>>> myJoinRequests() =>
      _rows(TripMembersPaths.joinRequests, MyJoinRequestDto.fromJson);

  Future<Result<void>> withdraw(String requestId) =>
      _client.delete(TripMembersPaths.joinRequest(requestId), parse: (_) {});

  static T Function(Object? data) _parse<T>(T Function(Map<String, dynamic> json) fromJson) =>
      (data) => fromJson(data as Map<String, dynamic>);

  Future<Result<List<T>>> _rows<T>(String path, T Function(Map<String, dynamic> json) fromJson) => _client.get(
        path,
        query: const {'limit': _limitMax, 'offset': 0},
        parse: (data) => [for (final row in data as List) fromJson(row as Map<String, dynamic>)],
      );
}
