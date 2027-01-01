import '../../trip_list/domain/trip_manage.dart';

/// Vai trò trong chuyến ở mọi contract trả `myRole`. Vắng (máy chủ cũ) là Trưởng nhóm; giá trị lạ là không rõ.
TripRole tripRoleOf(String? raw) => switch (raw) {
      null || 'owner' => TripRole.owner,
      'editor' => TripRole.editor,
      'viewer' => TripRole.viewer,
      'named_only' => TripRole.namedOnly,
      _ => TripRole.unknown,
    };

/// Quyền theo vai trò, `collab-api.md` v0.1 §1.2. Mọi màn hỏi ở đây, không so vai trò tại chỗ.
/// `null` là chuyến chưa có vai trò (chuyến trên máy, máy chủ cũ): người gọi là chủ chuyến.
/// Vai trò bản này chưa biết chỉ được xem; máy chủ vẫn là nơi chặn thật.
extension TripAccess on TripRole? {
  /// Sửa thông tin chuyến, tạo và chọn phương án, chia sẻ, xoá, quản lý thành viên.
  bool get canManageTrip => this == null || this == TripRole.owner;

  /// Sửa lịch đã lưu.
  bool get canEditItinerary => canManageTrip || this == TripRole.editor;

  /// Trưởng nhóm phải chuyển quyền trước khi rời.
  bool get canLeaveTrip => !canManageTrip;
}
