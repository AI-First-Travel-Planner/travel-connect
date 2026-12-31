import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/utils/format.dart';
import 'recap_film.dart';

/// Tên chuyến trên bìa và thẻ kết: tên đã đặt, không có thì tên các điểm đến theo thứ tự (TASK-224 §6 luật 1).
String? filmTripTitle(TripSummary trip) {
  final title = trip.title?.trim();
  if (title != null && title.isNotEmpty) return title;
  final places = [...?trip.destinations]..sort((a, b) => a.order.compareTo(b.order));
  final names = places.map((d) => d.name).where((n) => n.trim().isNotEmpty).join(', ');
  return names.isEmpty ? null : names;
}

/// "2 thg 1 – 3 thg 1, 2027 · 2 ngày"; khác năm thì ghi năm ở cả hai ngày. Thiếu một đầu thì chỉ có số ngày.
String filmDateLine(String? startDate, String? endDate, int days, String Function(int days) daysText) {
  final start = DateTime.tryParse(startDate ?? '');
  final end = DateTime.tryParse(endDate ?? '');
  if (start == null || end == null) return daysText(days);
  String full(DateTime d) => '${dayMonth(d)}, ${d.year}';
  final range = start == end
      ? full(start)
      : '${start.year == end.year ? dayMonth(start) : full(start)} – ${full(end)}';
  return '$range · ${daysText(days)}';
}

/// Ba số ở thẻ kết, theo phạm vi đang xem (TASK-224 §6 luật 3).
class FilmTotals {
  const FilmTotals({required this.days, required this.places, required this.meters});

  final int days;
  final int places;

  /// `null` khi ít nhất một chặng thiếu quãng đường: không hiện tổng thiếu.
  final int? meters;

  /// Số km một chữ số thập phân; `null` là "chưa xác định".
  String? get kilometers => meters == null ? null : (meters! / 1000).toStringAsFixed(1);
}

FilmTotals filmTotals(RecapFilm film, {int? dayNumber, int? calendarDays}) {
  final days = [
    for (final day in film.days)
      if (dayNumber == null || day.dayNumber == dayNumber) day,
  ];
  int? meters = 0;
  for (final move in days.expand((d) => d.moves)) {
    meters = meters == null || move.meters == null ? null : meters + move.meters!;
  }
  return FilmTotals(
    days: dayNumber != null ? 1 : calendarDays ?? film.days.length,
    places: {for (final stop in days.expand((d) => d.stops)) (stop.name, stop.position)}.length,
    meters: meters,
  );
}

/// "@{tên người dùng}", không có thì tên hiển thị. Không dùng email, số điện thoại.
String? filmViewerName({String? username, String? displayName}) =>
    username != null ? '@$username' : displayName;
