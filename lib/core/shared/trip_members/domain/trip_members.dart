import '../../community/domain/community_models.dart';
import '../../trip_list/domain/trip_manage.dart';

// Mô hình của `collab-api.md` v0.1 §3. Lớp có tên người, mã tham gia không khai `toString`.

class TripMember {
  const TripMember({required this.id, required this.role, required this.name, this.isMe = false, this.profile});

  final String id;
  final TripRole role;
  final String name;
  final bool isMe;

  /// `null` với người chưa có tài khoản.
  final AuthorRef? profile;
}

enum InvitationStatus { pending, declined, expired, unknown }

/// Lời mời Trưởng nhóm đã gửi.
class TripInvitation {
  const TripInvitation({required this.id, required this.invitee, required this.role, required this.status});

  final String id;
  final AuthorRef invitee;
  final TripRole role;
  final InvitationStatus status;
}

/// Người xin vào chuyến bằng mã, chờ Trưởng nhóm duyệt.
class TripJoinRequest {
  const TripJoinRequest({required this.id, required this.applicant});

  final String id;
  final AuthorRef applicant;
}

class TripMembers {
  const TripMembers({
    required this.myRole,
    required this.members,
    required this.invitations,
    required this.joinRequests,
  });

  final TripRole myRole;
  final List<TripMember> members;

  /// Rỗng khi người xem không phải Trưởng nhóm.
  final List<TripInvitation> invitations;
  final List<TripJoinRequest> joinRequests;

  TripMembers copyWith({
    List<TripMember>? members,
    List<TripInvitation>? invitations,
    List<TripJoinRequest>? joinRequests,
  }) =>
      TripMembers(
        myRole: myRole,
        members: members ?? this.members,
        invitations: invitations ?? this.invitations,
        joinRequests: joinRequests ?? this.joinRequests,
      );
}

class TripJoinCode {
  const TripJoinCode({required this.code, required this.joinUrl, required this.expiresAt});

  final String code;
  final String joinUrl;
  final DateTime expiresAt;
}

/// Lời mời gửi tới tôi. Chưa nhận thì chưa có mã chuyến.
class MyTripInvitation {
  const MyTripInvitation({
    required this.id,
    required this.tripTitle,
    required this.startDate,
    required this.endDate,
    required this.inviter,
    required this.role,
  });

  final String id;
  final String tripTitle;
  final String startDate;
  final String endDate;
  final AuthorRef inviter;
  final TripRole role;
}

/// Yêu cầu vào chuyến của tôi, đang chờ. Chưa được đồng ý thì chỉ biết tên Trưởng nhóm.
class MyJoinRequest {
  const MyJoinRequest({required this.id, required this.ownerName});

  final String id;
  final String ownerName;
}

/// Phần của `Trip` mà RD-13 cần: số người đang tính chi phí, phiên bản để sửa, tên chuyến.
class TripParty {
  const TripParty({required this.version, this.travelerCount, required this.planning, this.title});

  final int version;

  /// `null` là chưa xác định.
  final int? travelerCount;

  /// Đang tạo hoặc còn phương án chưa chọn: đổi số người thì phải tính lại.
  final bool planning;
  final String? title;
}
