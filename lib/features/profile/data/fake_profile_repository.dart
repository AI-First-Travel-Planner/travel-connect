import 'dart:async';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/my_profile.dart';
import '../domain/profile_repository.dart';

/// Repository giả cho test: hồ sơ trong bộ nhớ, tên đã có người dùng theo [taken]. Không gắn vào app
/// (`lib/core/di/data_overrides.dart` chỉ dùng bản nối backend).
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({MyProfile? profile, Set<String>? taken})
      : profile = profile ?? demo,
        taken = taken ?? const {'minhanh', 'quochuy', 'thuha', 'namphong', 'lanchi'};

  static const demoAccountId = '01900000-0000-7000-8000-0000000a0001';

  /// Hồ sơ mẫu của prototype `man-36.js`: Hoài An, @hoaian, 2 người theo dõi, 2 đang theo dõi.
  static const demo = MyProfile(
    accountId: demoAccountId,
    displayName: 'Hoài An',
    username: 'hoaian',
    followerCount: 2,
    followingCount: 2,
  );

  /// Hồ sơ máy chủ đang giữ; đổi được giữa chừng để giả lập tài khoản khác.
  MyProfile profile;
  final Set<String> taken;

  Failure? fetchFailure;
  Failure? saveFailure;
  Failure? availabilityFailure;
  Failure? avatarFailure;

  /// Giữ lời gọi chờ tới khi test `complete()` để xem trạng thái đang tải.
  Completer<void>? fetchGate;
  Completer<void>? saveGate;
  Completer<void>? availabilityGate;
  Completer<void>? avatarGate;

  int fetchCount = 0;
  final saved = <ProfileEdit>[];
  final checked = <String>[];

  /// Mã ảnh của từng lần đặt; `null` là lần bỏ ảnh.
  final avatarCalls = <String?>[];

  static ProfileAvatar avatarFor(String mediaId) =>
      ProfileAvatar(mediaId: mediaId, url: 'https://i.test/$mediaId', thumbUrl: 'https://i.test/$mediaId?t');

  @override
  Future<Result<MyProfile>> fetchMine() async {
    fetchCount++;
    await fetchGate?.future;
    final failure = fetchFailure;
    return failure == null ? Ok(profile) : Err(failure);
  }

  @override
  Future<Result<MyProfile>> saveMine(ProfileEdit edit) async {
    saved.add(edit);
    await saveGate?.future;
    final failure = saveFailure;
    if (failure != null) return Err(failure);
    if (edit.username != profile.username && taken.contains(edit.username)) {
      return const Err(ApiFailure(
        code: 'COMMUNITY_USERNAME_TAKEN',
        messageVi: 'Tên này đã có người dùng.',
        messageEn: 'This username is taken.',
      ));
    }
    profile = MyProfile(
      accountId: profile.accountId,
      displayName: edit.displayName,
      username: edit.username,
      bio: edit.bio,
      visibility: edit.visibility ?? profile.visibility,
      followerCount: profile.followerCount,
      followingCount: profile.followingCount,
      avatar: profile.avatar,
    );
    return Ok(profile);
  }

  @override
  Future<Result<MyProfile>> setAvatar(String mediaId) => _changeAvatar(mediaId);

  @override
  Future<Result<MyProfile>> removeAvatar() => _changeAvatar(null);

  Future<Result<MyProfile>> _changeAvatar(String? mediaId) async {
    avatarCalls.add(mediaId);
    await avatarGate?.future;
    final failure = avatarFailure;
    if (failure != null) return Err(failure);
    profile = profile.withAvatar(mediaId == null ? null : avatarFor(mediaId));
    return Ok(profile);
  }

  @override
  Future<Result<bool>> isUsernameAvailable(String username) async {
    checked.add(username);
    await availabilityGate?.future;
    final failure = availabilityFailure;
    if (failure != null) return Err(failure);
    return Ok(username == profile.username || !taken.contains(username));
  }
}
