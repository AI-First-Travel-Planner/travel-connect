String? passwordRuleError(String password) {
  if (password.isEmpty) return 'Vui lòng nhập mật khẩu.';
  if (password.length < 8) return 'Mật khẩu tối thiểu 8 ký tự.';
  if (!RegExp(r'[A-Z]').hasMatch(password)) {
    return 'Mật khẩu phải có ít nhất 1 chữ hoa.';
  }
  if (!RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
    return 'Mật khẩu phải có ít nhất 1 ký tự đặc biệt.';
  }
  return null;
}
