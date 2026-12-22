/// Phần hồ sơ của mình trên Trang cá nhân (RD-36) chưa có backend: ảnh đại diện,
/// liên kết mạng xã hội, danh sách người theo dõi. Nằm trong bộ nhớ của phiên chạy.
///
/// Tên hiển thị, tên người dùng, giới thiệu, số theo dõi của màn đọc từ máy chủ
/// (`features/profile/domain/my_profile.dart`, TASK-016); các field cùng tên ở đây
/// chỉ còn cho phần chưa nối. Prototype: `man-36.js` (`STATE.me36`, `STATE.f36`).
library;

class MeProfile {
  MeProfile({
    this.name = 'Hoài An',
    this.username = 'hoaian',
    this.bio = '',
    this.instagram = '',
    this.facebook = '',
    this.photo,
    List<String>? followers,
    Set<String>? following,
  })  : followers = List.of(followers ?? const ['Minh Anh', 'Quốc Huy']),
        following = Set.of(following ?? const {'Minh Anh', 'Thu Hà'});

  String name;
  String username;
  String bio;
  String instagram;
  String facebook;

  /// Khoá ảnh trong `assets/photos`; `null` là hình mặc định.
  String? photo;

  final List<String> followers;
  final Set<String> following;

  /// Chép nội dung hồ sơ khác vào hồ sơ này (giữ nguyên danh sách người theo dõi).
  void setFrom(MeProfile other) {
    name = other.name;
    username = other.username;
    bio = other.bio;
    instagram = other.instagram;
    facebook = other.facebook;
    photo = other.photo;
  }

  MeProfile copy() => MeProfile(
        name: name,
        username: username,
        bio: bio,
        instagram: instagram,
        facebook: facebook,
        photo: photo,
        followers: followers,
        following: following,
      );

  /// Bỏ phần đường dẫn của link mạng xã hội, chỉ giữ tên tài khoản
  /// (`nick36` của prototype): `https://instagram.com/hoaian?x=1` → `hoaian`.
  static String nick(String value) {
    var v = value.trim();
    v = v.replaceAll(RegExp(r'[?#].*$'), '');
    v = v.replaceAll(RegExp(r'/+$'), '');
    final parts = v.split('/');
    final last = parts.isEmpty ? '' : parts.last;
    return last.startsWith('@') ? last.substring(1) : last;
  }

  /// Tên người dùng hợp lệ: chỉ chữ không dấu, số và gạch dưới, ít nhất 3 ký tự.
  static bool validUsername(String username) =>
      RegExp(r'^\w*$').hasMatch(username) && username.length >= 3;

  /// Tên người dùng đã có người dùng trong bộ minh hoạ của prototype. Tấm Sửa hồ sơ không dùng nữa
  /// (kiểm qua máy chủ, TASK-016); còn cho tấm trong Cài đặt.
  static const usedUsernames = {'minhanh', 'quochuy', 'thuha', 'namphong', 'lanchi'};
}
