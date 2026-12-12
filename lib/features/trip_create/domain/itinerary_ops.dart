import 'sample_itinerary.dart';

String formatClock(int minutesOfDay) {
  final normalized = minutesOfDay % (24 * 60);
  final h = normalized ~/ 60;
  final m = normalized % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

int? parseClock(String? value) {
  if (value == null) return null;
  final parts = value.split(':');
  if (parts.length != 2) return null;
  final h = int.tryParse(parts[0].trim());
  final m = int.tryParse(parts[1].trim());
  if (h == null || m == null) return null;
  if (h < 0 || h > 23 || m < 0 || m > 59) return null;
  return h * 60 + m;
}

const ItineraryTravel unknownTravel =
    ItineraryTravel(label: 'Chưa xác định thời gian di chuyển');

int? _dayStart(List<ItineraryActivity> activities) {
  int? earliest;
  for (final activity in activities) {
    final start = parseClock(activity.start);
    if (start == null) continue;
    if (earliest == null || start < earliest) earliest = start;
  }
  return earliest;
}

List<ItineraryActivity> _reschedule(
  List<ItineraryActivity> activities, {
  required bool honorDeclaredStarts,
}) {
  final anchor = _dayStart(activities);
  if (anchor == null) return List.of(activities);

  var cursor = anchor;
  final result = <ItineraryActivity>[];
  for (final activity in activities) {
    if (!activity.hasSchedule) {
      result.add(activity);
      continue;
    }
    final declared = parseClock(activity.start) ?? cursor;
    final start = honorDeclaredStarts && declared > cursor ? declared : cursor;
    result.add(activity.copyWith(start: formatClock(start)));
    cursor = start + activity.durationMinutes!;
    cursor += activity.travelToNext?.minutes ?? 0;
  }
  return result;
}

List<ItineraryActivity> rescheduleDay(List<ItineraryActivity> activities) =>
    _reschedule(activities, honorDeclaredStarts: false);

List<ItineraryActivity> rescheduleDayHonoringStarts(
  List<ItineraryActivity> activities,
) => _reschedule(activities, honorDeclaredStarts: true);

List<ItineraryActivity> _reflowTravel(
  List<ItineraryActivity> previous,
  List<ItineraryActivity> reordered,
) {
  final legs = <String, ItineraryTravel>{};
  for (var i = 0; i < previous.length - 1; i++) {
    final leg = previous[i].travelToNext;
    if (leg != null) legs['${previous[i].id}>${previous[i + 1].id}'] = leg;
  }
  return [
    for (var i = 0; i < reordered.length; i++)
      if (i == reordered.length - 1)
        reordered[i].copyWith(clearTravel: true)
      else
        reordered[i].copyWith(
          travelToNext: legs['${reordered[i].id}>${reordered[i + 1].id}'] ??
              unknownTravel,
        ),
  ];
}

List<ItineraryActivity> applyReorder(
  List<ItineraryActivity> activities,
  int oldIndex,
  int newIndex,
) {
  if (oldIndex < 0 || oldIndex >= activities.length) return List.of(activities);
  if (newIndex < 0 || newIndex >= activities.length) return List.of(activities);
  if (oldIndex == newIndex) return List.of(activities);
  final list = List.of(activities);
  list.insert(newIndex, list.removeAt(oldIndex));
  return rescheduleDay(_reflowTravel(activities, list));
}

List<ItineraryActivity> addActivity(
  List<ItineraryActivity> activities,
  ItineraryActivity activity,
) {
  final list = List.of(activities);
  if (list.isNotEmpty) {
    final last = list.removeLast();
    list.add(last.copyWith(travelToNext: unknownTravel));
  }
  list.add(activity);
  return list;
}

List<ItineraryActivity> replaceActivity(
  List<ItineraryActivity> activities,
  ItineraryActivity updated,
) {
  final list = [
    for (final a in activities) a.id == updated.id ? updated : a,
  ];
  return _reschedule(list, honorDeclaredStarts: true);
}

List<ItineraryActivity> deleteActivity(
  List<ItineraryActivity> activities,
  String id,
) {
  final index = activities.indexWhere((a) => a.id == id);
  if (index < 0) return List.of(activities);
  final list = List.of(activities)..removeAt(index);
  if (index > 0) {
    final isLast = index > list.length - 1;
    list[index - 1] = list[index - 1].copyWith(
      travelToNext: isLast ? null : unknownTravel,
      clearTravel: isLast,
    );
  }
  return _reschedule(list, honorDeclaredStarts: true);
}

class ItineraryDraftStore {
  ItineraryDraftStore._();

  static final ItineraryDraftStore instance = ItineraryDraftStore._();

  final Map<String, Map<int, List<ItineraryActivity>>> _drafts = {};
  int _nextId = 0;

  int get nextId => _nextId++;

  void clear() {
    _drafts.clear();
    _nextId = 0;
  }

  List<ItineraryActivity>? read({
    required String key,
    required int dayIndex,
  }) {
    final day = _drafts[key]?[dayIndex];
    return day == null ? null : List.of(day);
  }

  void write({
    required String key,
    required int dayIndex,
    required List<ItineraryActivity> activities,
  }) {
    _drafts.putIfAbsent(key, () => {})[dayIndex] = List.of(activities);
  }
}
