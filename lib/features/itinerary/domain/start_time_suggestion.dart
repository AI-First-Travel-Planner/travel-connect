import 'itinerary.dart';

/// Giờ trống gợi ý phải kết thúc trước 23:45, như `free57` của prototype.
const _latestEnd = 23 * 60 + 45;

bool overlapsActivity(int start, int end, ItineraryActivity other) => start < other.endTime && other.startTime < end;

bool withinOpening(int start, int end, List<OpeningPeriod> periods) =>
    periods.any((p) => p.open <= start && end <= p.close);

/// Giờ bắt đầu gần nhất không trùng nơi khác, trong giờ mở cửa (nếu biết), kết thúc trước 23:45.
/// Thử lệch +15, −15, +30, −30… phút như `free57` của prototype; không có thì `null`.
int? suggestStartTime(ItineraryActivity activity, List<ItineraryActivity> day) {
  final length = activity.length;
  final periods = activity.place.openingHours.periodsOn(activity.date);
  bool fits(int start) =>
      start >= 0 &&
      start + length <= _latestEnd &&
      !day.any((x) => x.id != activity.id && overlapsActivity(start, start + length, x)) &&
      (periods == null || withinOpening(start, start + length, periods));
  for (var k = 15; k < 24 * 60; k += 15) {
    if (fits(activity.startTime + k)) return activity.startTime + k;
    if (fits(activity.startTime - k)) return activity.startTime - k;
  }
  return null;
}
