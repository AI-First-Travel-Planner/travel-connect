import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/place_image.dart';

class LockReminder {
  const LockReminder({
    required this.hasStop,
    required this.stopName,
    required this.address,
    required this.time,
    required this.way,
    required this.photo,
  });

  final bool hasStop;
  final String stopName;
  final String address;
  final int time;
  final String way;
  final String photo;

  factory LockReminder.from(Trip? trip, {DateTime? now}) {
    final at = now ?? DateTime.now();
    final photo = trip == null || trip.destinations.isEmpty ? PlaceImage.keyFor('') : PlaceImage.keyFor(trip.destinations.first.name);
    if (trip == null || !trip.hasPlan) {
      return LockReminder(hasStop: false, stopName: '', address: '', time: 0, way: '', photo: photo);
    }
    final today = DateTime(at.year, at.month, at.day);
    final minutes = at.hour * 60 + at.minute;
    for (final day in trip.days) {
      if (day.date.year != today.year || day.date.month != today.month || day.date.day != today.day) continue;
      for (var i = 0; i < day.stops.length; i++) {
        final stop = day.stops[i];
        if (stop.time <= minutes) continue;
        final previous = i == 0 ? null : day.stops[i - 1];
        final leg = previous != null && previous.time + previous.length <= stop.time
            ? L10n.noticeLockFromPlace(previous.name, long(stop.time - previous.time - previous.length))
            : L10n.noticeLockWay;
        return LockReminder(
          hasStop: true,
          stopName: stop.name,
          address: stop.address.isEmpty ? L10n.noticeLockAddress : stop.address,
          time: stop.time,
          way: leg,
          photo: photo,
        );
      }
    }
    return LockReminder(hasStop: false, stopName: '', address: '', time: 0, way: '', photo: photo);
  }
}
