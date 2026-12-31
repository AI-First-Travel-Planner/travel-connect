import 'package:flutter/foundation.dart';

import '../../../core/map/map_types.dart';
import '../../../core/shared/community/domain/community_models.dart';

/// Hai lớp chưa có API: Sự kiện, Tour & vé (TASK-164). [city] là tên thành phố trong danh mục; không có dữ liệu thì rỗng.
abstract interface class ExploreSampleLayers {
  List<ExploreEvent> events(String city);

  List<ExploreTour> tours(String city);
}

/// Ngày lịch của [time], bỏ giờ. Mọi ngày trong tệp này đi qua đây nên so sánh được với nhau.
DateTime dayOf(DateTime time) => DateTime.utc(time.year, time.month, time.day);

/// Một sự kiện. Field `null` là chưa biết, không phải 0 (BR-01).
@immutable
class ExploreEvent {
  const ExploreEvent({
    required this.id,
    required this.name,
    required this.kind,
    required this.venue,
    this.photo,
    this.position,
    this.run,
    this.days = const [],
    this.startMinutes,
    this.endMinutes,
    this.isAllDay = false,
    this.priceVnd,
  });

  final String id;
  final String name;

  /// Loại, vd "Lễ hội".
  final String kind;

  /// Nơi tổ chức; [position] là toạ độ của nơi đó, `null` thì không có ghim.
  final String venue;
  final MapLatLng? position;
  final CommunityPhoto? photo;

  /// Diễn ra liên tục từ ngày này tới ngày kia. Sự kiện từng buổi thì `null`, xem [days].
  final ({DateTime from, DateTime to})? run;

  /// Các ngày có buổi, không cần theo thứ tự.
  final List<DateTime> days;

  /// Phút sau nửa đêm.
  final int? startMinutes;
  final int? endMinutes;
  final bool isAllDay;

  /// 0 là miễn phí.
  final int? priceVnd;

  bool get hasDate => run != null || days.isNotEmpty;

  /// Ngày diễn ra gần nhất chưa qua, tính từ [now] (giờ Việt Nam); buổi hôm nay đã xong thì tính buổi sau. `null` là
  /// chưa rõ ngày, hoặc đã diễn ra hết khi [hasDate].
  DateTime? nextDay(DateTime now) => _dayFrom(_firstDay(now));

  /// Còn diễn ra trong ngày [day] không.
  bool isOn(DateTime day, DateTime now) => !day.isBefore(_firstDay(now)) && _dayFrom(day) == day;

  DateTime _firstDay(DateTime now) {
    final today = dayOf(now);
    final isOver = switch (endMinutes) {
      final end? => now.hour * 60 + now.minute >= end,
      null => false,
    };
    return isOver ? today.add(const Duration(days: 1)) : today;
  }

  DateTime? _dayFrom(DateTime day) {
    if (run case (:final from, :final to)?) {
      if (day.isBefore(dayOf(from))) return dayOf(from);
      return day.isAfter(dayOf(to)) ? null : day;
    }
    DateTime? first;
    for (final d in days.map(dayOf)) {
      if (!d.isBefore(day) && (first == null || d.isBefore(first))) first = d;
    }
    return first;
  }
}

/// Một tour. Field `null` là chưa biết (BR-01).
@immutable
class ExploreTour {
  const ExploreTour({
    required this.id,
    required this.name,
    this.photo,
    this.position,
    this.priceVnd,
    this.rating,
    this.ratingCount,
  });

  final String id;
  final String name;
  final CommunityPhoto? photo;

  /// Điểm tham quan chính của tour; `null` thì không có ghim.
  final MapLatLng? position;
  final int? priceVnd;
  final double? rating;
  final int? ratingCount;
}

/// Chip lọc của lớp Sự kiện.
enum ExploreEventFilter { all, today, weekend, month }

/// Nhóm của danh sách theo thời gian (RD-25), theo thứ tự hiện.
enum ExploreEventGroup { ongoing, upcoming, undated }

ExploreEventGroup eventGroup(ExploreEvent event, DateTime now) {
  if (!event.hasDate) return ExploreEventGroup.undated;
  final from = event.run?.from;
  return from != null && !dayOf(from).isAfter(dayOf(now)) ? ExploreEventGroup.ongoing : ExploreEventGroup.upcoming;
}

/// Sự kiện chưa qua hết, khớp [filter], gần nhất trước và chưa rõ ngày ở cuối (TASK-164 §6.6). Cuối tuần là thứ bảy, chủ
/// nhật của tuần này, không tính ngày đã qua.
List<ExploreEvent> filterEvents(Iterable<ExploreEvent> events, ExploreEventFilter filter, DateTime now) {
  final today = dayOf(now);
  final saturday = today.add(Duration(days: DateTime.saturday - today.weekday));
  final monthEnd = DateTime.utc(today.year, today.month + 1, 0);
  bool matches(ExploreEvent event) {
    final next = event.nextDay(now);
    if (next == null) return filter == ExploreEventFilter.all && !event.hasDate;
    return switch (filter) {
      ExploreEventFilter.all => true,
      ExploreEventFilter.today => next == today,
      ExploreEventFilter.weekend =>
        event.isOn(saturday, now) || event.isOn(saturday.add(const Duration(days: 1)), now),
      ExploreEventFilter.month => !next.isAfter(monthEnd),
    };
  }

  // `List.sort` không ổn định: bằng nhau thì giữ thứ tự nguồn.
  final rows = events.where(matches).indexed.toList()
    ..sort((a, b) {
      final (dayA, dayB) = (a.$2.nextDay(now), b.$2.nextDay(now));
      if (dayA == null || dayB == null) {
        return dayA == dayB ? a.$1.compareTo(b.$1) : (dayA == null ? 1 : -1);
      }
      final byDay = dayA.compareTo(dayB);
      if (byDay != 0) return byDay;
      final byTime = (a.$2.startMinutes ?? 0).compareTo(b.$2.startMinutes ?? 0);
      return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
    });
  return [for (final (_, event) in rows) event];
}
