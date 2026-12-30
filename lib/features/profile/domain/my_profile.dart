/// Hồ sơ của mình trên Trang cá nhân (RD-36), theo `Profile` của `community-api.md` v0.1.3 §3.1.
///
/// Field nullable giữ `null` tới tầng hiển thị: `null` là "chưa có" hoặc "không biết", không đổi thành chuỗi rỗng hay 0
/// (rule 04). Instagram, Facebook chưa có trong contract nên không nằm ở đây.
library;

import 'package:flutter/foundation.dart';

enum ProfileVisibility { private, public }

/// Ảnh đại diện đang dùng (`MediaRef` của `media-api.md` §3.1). [url], [thumbUrl] là URL ký: không lưu, không log.
@immutable
class ProfileAvatar {
  const ProfileAvatar({required this.mediaId, required this.url, required this.thumbUrl});

  /// Gửi lại khi hoàn tác.
  final String mediaId;
  final String url;

  /// Cho chỗ hiện nhỏ (≤ 56dp).
  final String thumbUrl;
}

@immutable
class MyProfile {
  const MyProfile({
    required this.accountId,
    this.displayName,
    this.username,
    this.bio,
    this.visibility = ProfileVisibility.private,
    this.followerCount,
    this.followingCount,
    this.avatar,
  });

  final String accountId;

  /// `null` = tài khoản chưa đặt tên; màn hiện "Người dùng".
  final String? displayName;

  /// Không có `@`; `null` = chưa đặt.
  final String? username;
  final String? bio;
  final ProfileVisibility visibility;
  final int? followerCount;
  final int? followingCount;

  /// `null` = chưa có ảnh; màn hiện hình mặc định.
  final ProfileAvatar? avatar;

  MyProfile withAvatar(ProfileAvatar? avatar) => MyProfile(
    accountId: accountId,
    displayName: displayName,
    username: username,
    bio: bio,
    visibility: visibility,
    followerCount: followerCount,
    followingCount: followingCount,
    avatar: avatar,
  );

  /// Chỉ thay hai số theo dõi bằng số của [latest].
  MyProfile withCounts(MyProfile latest) => MyProfile(
    accountId: accountId,
    displayName: displayName,
    username: username,
    bio: bio,
    visibility: visibility,
    followerCount: latest.followerCount,
    followingCount: latest.followingCount,
    avatar: avatar,
  );
}

/// Nội dung gửi khi lưu (`PUT /community/me/profile`). [visibility] `null` thì không gửi `profileVisibility`:
/// vắng thì máy chủ giữ giá trị cũ.
@immutable
class ProfileEdit {
  const ProfileEdit({required this.displayName, required this.username, this.bio, this.visibility});

  /// Chuẩn hoá chữ người dùng gõ: cắt khoảng trắng tên, tên người dùng chữ thường, giới thiệu trống thành `null` (xoá).
  factory ProfileEdit.fromInput({
    required String displayName,
    required String username,
    required String bio,
    ProfileVisibility? visibility,
  }) {
    final about = bio.trim();
    return ProfileEdit(
      displayName: displayName.trim(),
      username: UsernameRule.normalize(username),
      bio: about.isEmpty ? null : about,
      visibility: visibility,
    );
  }

  final String displayName;
  final String username;
  final String? bio;
  final ProfileVisibility? visibility;
}

enum UsernameProblem { chars, tooShort }

/// Quy tắc tên người dùng (R-12.4, `community-api.md` §2.1): 3–30 ký tự `a-z`, `0-9`, `_`.
/// Kiểm trên máy chỉ để báo sớm; máy chủ quyết định trùng tên.
abstract final class UsernameRule {
  static const minLength = 3;
  static const maxLength = 30;
  static final _allowed = RegExp(r'^[a-z0-9_]*$');

  /// Máy chủ đổi chữ hoa thành thường; app làm trước để kết quả kiểm khớp tên sẽ lưu.
  static String normalize(String value) => value.trim().toLowerCase();

  /// Thứ tự báo như RD-36g: ký tự sai trước, rồi mới tới độ dài. Nhận chuỗi đã [normalize].
  static UsernameProblem? check(String normalized) {
    if (!_allowed.hasMatch(normalized)) return UsernameProblem.chars;
    if (normalized.length < minLength) return UsernameProblem.tooShort;
    return null;
  }
}

/// Bản đang sửa của tấm Sửa hồ sơ, giữ trong phiên chạy (không ghi xuống máy). Gắn với tài khoản đã mở tấm.
@immutable
class ProfileDraft {
  const ProfileDraft({
    required this.accountId,
    required this.displayName,
    required this.username,
    required this.bio,
    this.visibility,
  });

  final String accountId;
  final String displayName;
  final String username;
  final String bio;

  /// `null` = chưa chạm công tắc; tấm lấy theo hồ sơ đang có (TASK-167 FR-T167-4).
  final ProfileVisibility? visibility;

  bool belongsTo(String id) => accountId == id;

  @override
  bool operator ==(Object other) =>
      other is ProfileDraft &&
      other.accountId == accountId &&
      other.displayName == displayName &&
      other.username == username &&
      other.bio == bio &&
      other.visibility == visibility;

  @override
  int get hashCode => Object.hash(accountId, displayName, username, bio, visibility);
}
