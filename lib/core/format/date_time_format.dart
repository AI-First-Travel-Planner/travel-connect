/// Định dạng ngày giờ — MASTER §8. Đầu vào đúng dạng contract (`_conventions.md` §2):
/// ngày `YYYY-MM-DD`, giờ `HH:mm` (giờ địa phương tại điểm đến, BRULE-ATP-04).
/// Không quy đổi múi giờ: hiển thị đúng giá trị máy chủ trả.
library;

final RegExp _datePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
final RegExp _timePattern = RegExp(r'^(\d{2}):(\d{2})$');

/// Viết tắt thứ theo [DateTime.weekday] (1 = thứ Hai … 7 = Chủ nhật).
const List<String> _weekdayShort = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

({int year, int month, int day, int weekday}) _parseDate(String value) {
  final m = _datePattern.firstMatch(value);
  if (m == null) {
    throw FormatException('Ngày phải có dạng YYYY-MM-DD', value);
  }
  final year = int.parse(m.group(1)!);
  final month = int.parse(m.group(2)!);
  final day = int.parse(m.group(3)!);
  // Ngày lịch thuần, dựng theo UTC chỉ để kiểm hợp lệ và lấy thứ — không phụ thuộc múi giờ máy.
  final d = DateTime.utc(year, month, day);
  if (d.year != year || d.month != month || d.day != day) {
    throw FormatException('Ngày không hợp lệ', value);
  }
  return (year: year, month: month, day: day, weekday: d.weekday);
}

String _two(int n) => n.toString().padLeft(2, '0');

/// `2026-12-01` → `01/12/2026`.
String formatCalendarDate(String isoDate) {
  final d = _parseDate(isoDate);
  return '${_two(d.day)}/${_two(d.month)}/${d.year.toString().padLeft(4, '0')}';
}

/// `2026-12-01` → `T3, 01/12/2026`.
String formatCalendarDateWithWeekday(String isoDate) {
  final d = _parseDate(isoDate);
  return '${_weekdayShort[d.weekday - 1]}, ${formatCalendarDate(isoDate)}';
}

/// `08:00` → `08:00` (24 giờ). Sai dạng hoặc ngoài 00:00–23:59 ⇒ [FormatException].
String formatLocalTime(String hhmm) {
  final m = _timePattern.firstMatch(hhmm);
  if (m == null) {
    throw FormatException('Giờ phải có dạng HH:mm', hhmm);
  }
  final hour = int.parse(m.group(1)!);
  final minute = int.parse(m.group(2)!);
  if (hour > 23 || minute > 59) {
    throw FormatException('Giờ không hợp lệ', hhmm);
  }
  return '${_two(hour)}:${_two(minute)}';
}

/// Số ngày máy chủ đã tính (cả ngày đi và ngày về, BRULE-ATP-03) → `{N} ngày`.
String formatDayCount(int days) {
  if (days < 1) {
    throw ArgumentError.value(days, 'days', 'phải ≥ 1');
  }
  return '$days ngày';
}
