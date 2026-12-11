/// Định dạng tiền VND số nguyên — MASTER §8: dấu chấm phân nghìn, hậu tố " đ".
/// Không làm tròn. Dữ liệu thiếu (null) không đi qua hàm này: component hiện nhãn MASTER §7.
String formatVnd(int amount) {
  if (amount < 0) {
    throw ArgumentError.value(amount, 'amount', 'không được âm');
  }
  final digits = amount.toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
    buf.write(digits[i]);
  }
  return '${buf.toString()} đ';
}
