/// Hàm định dạng dùng chung, giữ đúng cách viết của prototype.
library;

const _months = ['thg 1', 'thg 2', 'thg 3', 'thg 4', 'thg 5', 'thg 6', 'thg 7', 'thg 8', 'thg 9', 'thg 10', 'thg 11', 'thg 12'];

/// 1.250.000 ₫
String money(int value) {
  final s = value.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '${value < 0 ? '-' : ''}${b.toString()} ₫';
}

/// Giờ:phút từ số phút sau nửa đêm.
String clock(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

/// 1 giờ 30 phút
String long(int minutes) =>
    [if (minutes >= 60) '${minutes ~/ 60} giờ', if (minutes % 60 != 0) '${minutes % 60} phút'].join(' ');

/// 25/12
String dm(DateTime d) => '${d.day}/${d.month}';

/// 25 thg 12
String dayMonth(DateTime d) => '${d.day} ${_months[d.month - 1]}';

/// 25 thg 12, 2026
String dayMonthYear(DateTime d) => '${dm(d)}/${d.year}';

/// 25/12 – 29/12/2026
String dateRange(DateTime start, DateTime end) =>
    '${start.day == end.day && start.month == end.month ? '' : '${dm(start)} – '}${dm(end)}/${end.year}';

/// Một nơi trong nhiều ngày: 25 – 27 thg 12
String rangeDayMonth(DateTime start, DateTime end) =>
    '${start.day == end.day && start.month == end.month ? '' : '${start.day} – '}${dayMonth(end)}';

const _weekdays = ['Th 2', 'Th 3', 'Th 4', 'Th 5', 'Th 6', 'Th 7', 'CN'];
const _weekdaysSunFirst = ['CN', 'Th 2', 'Th 3', 'Th 4', 'Th 5', 'Th 6', 'Th 7'];

String weekdayShort(DateTime d) => _weekdays[(d.weekday - 1) % 7];
String weekdayShortSunFirst(DateTime d) => _weekdaysSunFirst[d.weekday % 7];

const _weekdaysLong = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'];

String weekdayLong(DateTime d) => _weekdaysLong[(d.weekday - 1) % 7];

/// thg 12
String monthName(DateTime d) => _months[d.month - 1];

/// Viết hoa chữ đầu.
String cap(String t) => t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);

/// Địa chỉ đầy đủ theo prototype (`full()` của man-63.js): thêm tỉnh còn thiếu rồi ", Việt Nam".
String fullAddress(String address) => address
    .replaceAll(RegExp(r'Hội An$'), 'Hội An, Đà Nẵng')
    .replaceAll(RegExp(r'Vũng Tàu$'), 'Vũng Tàu, TP. Hồ Chí Minh') +
    (address.endsWith('Việt Nam') ? '' : ', Việt Nam');

/// Bỏ dấu để tìm không dấu (prototype: bare18).
String bare(String input) => formatBare(input);

String formatBare(String input) {
  const groups = {
    'a': 'àáạảãâầấậẩẫăằắặẳẵ',
    'e': 'èéẹẻẽêềếệểễ',
    'i': 'ìíịỉĩ',
    'o': 'òóọỏõôồốộổỗơờớợởỡ',
    'u': 'ùúụủũưừứựửữ',
    'y': 'ỳýỵỷỹ',
    'd': 'đ',
  };
  var out = input.toLowerCase();
  groups.forEach((plain, accented) {
    for (final ch in accented.split('')) {
      out = out.replaceAll(ch, plain);
    }
  });
  return out;
}
