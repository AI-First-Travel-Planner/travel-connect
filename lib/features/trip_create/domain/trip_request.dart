import '../../../core/formatting/money_input_formatter.dart';

class TripRequest {
  const TripRequest({
    required this.destinations,
    required this.departDate,
    required this.returnDate,
    required this.budget,
  });

  final List<String> destinations;
  final String departDate;
  final String returnDate;
  final int budget;

  DateTime? get depart => _parse(departDate);
  DateTime? get returns => _parse(returnDate);

  int? get dayCount {
    final from = depart;
    final to = returns;
    if (from == null || to == null) return null;
    return to.difference(from).inDays + 1;
  }

  static DateTime? _parse(String value) {
    final parts = value.split('/');
    if (parts.length != 3) return null;
    final d = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final y = int.tryParse(parts[2]);
    if (d == null || m == null || y == null) return null;
    return DateTime(y, m, d);
  }
}

String _two(int v) => v.toString().padLeft(2, '0');

String tripDateRange(TripRequest trip) {
  final from = trip.depart;
  final to = trip.returns;
  if (from == null || to == null) {
    return '${trip.departDate} – ${trip.returnDate}';
  }
  return from.year == to.year
      ? '${_two(from.day)}/${_two(from.month)} – '
            '${_two(to.day)}/${_two(to.month)}/${to.year}'
      : '${_two(from.day)}/${_two(from.month)}/${from.year} – '
            '${_two(to.day)}/${_two(to.month)}/${to.year}';
}

String tripBudgetLabel(TripRequest trip) =>
    'Ngân sách ${formatThousands(trip.budget)} ₫';
