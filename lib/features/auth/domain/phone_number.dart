/// Nội dung ô "Email hoặc số điện thoại" sau khi nhận ra loại (TASK-173 FR-T173-1).
sealed class AccountInput {
  const AccountInput();
}

final class EmptyAccountInput extends AccountInput {
  const EmptyAccountInput();
}

/// Không phải số điện thoại. Chưa kiểm định dạng email.
final class EmailInput extends AccountInput {
  const EmailInput(this.email);

  final String email;
}

/// Số Việt Nam đã đưa về `+84` và 9 chữ số.
final class PhoneInput extends AccountInput {
  const PhoneInput(this.phoneNumber);

  final String phoneNumber;
}

final class InvalidPhoneInput extends AccountInput {
  const InvalidPhoneInput();
}

/// Có mã quốc gia khác `+84`.
final class ForeignPhoneInput extends AccountInput {
  const ForeignPhoneInput();
}

final _phoneCharacters = RegExp(r'^[\d+.\-()\s]*\d[\d+.\-()\s]*$');
final _separators = RegExp(r'[.\-()\s]');
final _vietnamese = RegExp(r'^(?:0|\+?84)(\d{9})$');

AccountInput readAccountInput(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return const EmptyAccountInput();
  if (!_phoneCharacters.hasMatch(text)) return EmailInput(text);
  final compact = text.replaceAll(_separators, '');
  if (compact.startsWith('+') && !compact.startsWith('+84')) return const ForeignPhoneInput();
  final match = _vietnamese.firstMatch(compact);
  return match == null ? const InvalidPhoneInput() : PhoneInput('+84${match[1]}');
}

/// `+84901234567` thành `090 123 4567` để hiện cho người dùng.
String formatPhone(String phoneNumber) {
  final digits = '0${phoneNumber.substring(3)}';
  return '${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6)}';
}

final _international = RegExp(r'^\+84\d{9}$');

/// Dạng che để hiện ngoài luồng đăng nhập: `+84901234567` thành `090•••4567` (`account-api.md` §3.1).
String maskPhone(String phoneNumber) {
  final head = _international.hasMatch(phoneNumber) ? '0${phoneNumber.substring(3, 5)}' : '';
  return '$head•••${phoneNumber.substring(phoneNumber.length - 4)}';
}
