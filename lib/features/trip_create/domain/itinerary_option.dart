import 'sample_itinerary.dart';
import 'trip_request.dart';

class ItineraryOption {
  const ItineraryOption({
    required this.name,
    required this.detail,
    required this.estimate,
  });

  final String name;
  final String detail;
  final int estimate;
}

const _optionNames = ['Phương án 1', 'Phương án 2', 'Phương án 3'];
const _optionEstimates = [7350000, 7950000, 10500000];

String optionDetailFor(TripRequest trip, String optionName) {
  final total = trip.dayCount ?? 1;
  final counts = <int>[
    for (var day = 1; day <= total; day++)
      sampleOptionPlan(
        trip: trip,
        optionName: optionName,
        dayNumber: day,
      ).days.first.activities.length,
  ];
  if (counts.isEmpty || counts.every((count) => count == 0)) {
    return 'Chưa xác định hoạt động';
  }
  final min = counts.reduce((a, b) => a < b ? a : b);
  final max = counts.reduce((a, b) => a > b ? a : b);
  return min == max ? 'Mỗi ngày $min điểm' : 'Mỗi ngày $min–$max điểm';
}

List<ItineraryOption> sampleItineraryOptionsFor(TripRequest trip) {
  return [
    for (var i = 0; i < _optionNames.length; i++)
      ItineraryOption(
        name: _optionNames[i],
        detail: optionDetailFor(trip, _optionNames[i]),
        estimate: _optionEstimates[i],
      ),
  ];
}
