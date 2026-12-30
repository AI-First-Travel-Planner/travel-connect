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
