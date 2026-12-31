import '../../../result/result.dart';
import '../../trip_list/domain/trip_manage.dart';
import 'trip_members.dart';

/// Thành viên, lời mời, mã tham gia của một chuyến và việc của tôi với chuyến người khác (`collab-api.md` v0.1).
abstract interface class TripMembersRepository {
  Future<Result<TripMembers>> fetchMembers(String tripId);

  /// Mời lại người đang được mời thì gia hạn lời mời đó và đổi vai trò.
  Future<Result<TripInvitation>> invite(
    String tripId, {
    required String accountId,
    required TripRole role,
    required String idempotencyKey,
  });

  Future<Result<void>> revokeInvitation(String tripId, String invitationId);

  /// Mã đang dùng, hoặc mã mới khi [renew]: mã cũ hết tác dụng.
  Future<Result<TripJoinCode>> joinCode(String tripId, {bool renew = false});

  /// Thêm người chưa có tài khoản.
  Future<Result<TripMember>> addNamed(String tripId, String name, {required String idempotencyKey});

  Future<Result<TripMember>> setRole(String tripId, String memberId, TripRole role);
  Future<Result<void>> removeMember(String tripId, String memberId);

  /// Đã rời từ trước cũng là xong.
  Future<Result<void>> leave(String tripId);

  /// Trả danh sách như người gọi thấy sau khi chuyển.
  Future<Result<TripMembers>> transferOwnership(String tripId, String memberId);

  Future<Result<TripMember>> approve(String tripId, String requestId);
  Future<Result<void>> reject(String tripId, String requestId);

  /// `trip-api.md` §2.4, §2.5.
  Future<Result<TripParty>> fetchParty(String tripId);
  Future<Result<TripParty>> setTravelerCount(String tripId, {required int version, required int? travelerCount});

  Future<Result<List<MyTripInvitation>>> myInvitations();

  /// Trả mã chuyến vừa vào.
  Future<Result<String>> acceptInvitation(String invitationId);
  Future<Result<void>> declineInvitation(String invitationId);

  Future<Result<MyJoinRequest>> requestJoin(String code, {required String idempotencyKey});
  Future<Result<List<MyJoinRequest>>> myJoinRequests();
  Future<Result<void>> withdrawJoinRequest(String requestId);
}
