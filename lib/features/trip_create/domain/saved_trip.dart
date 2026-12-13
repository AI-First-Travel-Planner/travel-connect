import '../../../core/formatting/money_input_formatter.dart';
import 'sample_itinerary.dart';
import 'trip_request.dart';

class SavedTripDay {
  const SavedTripDay({required this.index, required this.activities});

  final int index;
  final List<ItineraryActivity> activities;
}

String itineraryKey({
  required List<String> destinations,
  required String departDate,
  required String returnDate,
  required String optionName,
}) =>
    '${destinations.join('|')}|$departDate|$returnDate|$optionName';

class SavedTrip {
  const SavedTrip({
    required this.name,
    required this.destinations,
    required this.departDate,
    required this.returnDate,
    required this.budget,
    required this.optionName,
    required this.days,
    this.estimate,
    this.travelers,
    this.savedAt,
  });

  final String name;
  final List<String> destinations;
  final String departDate;
  final String returnDate;
  final int budget;
  final String optionName;
  final int? estimate;
  final List<SavedTripDay> days;
  final int? travelers;
  final DateTime? savedAt;

  String get key => itineraryKey(
        destinations: destinations,
        departDate: departDate,
        returnDate: returnDate,
        optionName: optionName,
      );

  TripRequest get trip => TripRequest(
        destinations: destinations,
        departDate: departDate,
        returnDate: returnDate,
        budget: budget,
      );

  String get status => 'Đã lưu';

  SavedTrip copyWith({
    int? estimate,
    int? travelers,
    DateTime? savedAt,
    List<SavedTripDay>? days,
  }) => SavedTrip(
    name: name,
    destinations: destinations,
    departDate: departDate,
    returnDate: returnDate,
    budget: budget,
    optionName: optionName,
    estimate: estimate ?? this.estimate,
    days: days ?? this.days,
    travelers: travelers ?? this.travelers,
    savedAt: savedAt ?? this.savedAt,
  );

  int? get dayCount => trip.dayCount;

  String get dateRangeLabel => tripDateRange(trip);

  String get dateLabel {
    final range = tripDateRange(trip);
    final count = dayCount;
    return count == null ? range : '$range · $count ngày';
  }

  String get metaLabel {
    final count = dayCount;
    return count == null ? optionName : '$count ngày · $optionName';
  }

  String get travelersLabel =>
      travelers == null ? 'Số người: chưa nhập' : 'Số người: $travelers';

  String get optionLabel => 'Phương án đã chọn: $optionName';

  String get budgetLabel =>
      'Ngân sách tham khảo: ${formatThousands(budget)} ₫';

  String get estimateLabel => estimate == null
      ? 'Chi phí dự kiến: chưa xác định'
      : 'Chi phí dự kiến: ≈ ${formatThousands(estimate!)} ₫';

  String get costLabel =>
      estimate == null ? 'Chưa xác định' : '≈ ${formatThousands(estimate!)} ₫';
}
