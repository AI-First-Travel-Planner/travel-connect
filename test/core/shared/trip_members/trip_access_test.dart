// TASK-037 · AC 11: quyền theo vai trò ở collab-api v0.1 §1.2, một chỗ.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_members/domain/trip_access.dart';

void main() {
  test('chuỗi của contract thành vai trò; thiếu là Trưởng nhóm, giá trị lạ là không rõ', () {
    expect(tripRoleOf('owner'), TripRole.owner);
    expect(tripRoleOf('editor'), TripRole.editor);
    expect(tripRoleOf('viewer'), TripRole.viewer);
    expect(tripRoleOf('named_only'), TripRole.namedOnly);
    expect(tripRoleOf(null), TripRole.owner);
    expect(tripRoleOf('co_owner'), TripRole.unknown);
  });

  test('bảng quyền: quản lý chuyến, sửa lịch, rời chuyến', () {
    ({bool manage, bool edit, bool leave}) of(TripRole? role) =>
        (manage: role.canManageTrip, edit: role.canEditItinerary, leave: role.canLeaveTrip);

    expect(of(TripRole.owner), (manage: true, edit: true, leave: false));
    expect(of(null), (manage: true, edit: true, leave: false));
    expect(of(TripRole.editor), (manage: false, edit: true, leave: true));
    expect(of(TripRole.viewer), (manage: false, edit: false, leave: true));
    // Vai trò bản này chưa biết: chỉ cho xem.
    expect(of(TripRole.unknown), (manage: false, edit: false, leave: true));
  });
}
