import 'dart:math';

import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';

/// Sinh lịch trình mẫu cho 3 phương án, thay cho lời gọi AI của backend.
/// Thứ tự điểm dừng, quán ăn và chi phí khác nhau theo từng phong cách, đủ để
/// dựng và thử màn so sánh (RD-62) và lịch từng ngày (RD-63).
class MockPlanner {
  MockPlanner._();

  static const styles = ['Thong thả', 'Đi được nhiều nơi', 'Ăn là chính'];
  static const againStyles = ['Sáng đi, chiều nghỉ', 'Ít di chuyển', 'Theo người địa phương'];

  static const wishes = ['Thong thả hơn', 'Ít di chuyển', 'Tiết kiệm hơn', 'Nhiều món ngon', 'Nhiều nơi ngoài trời'];

  /// Ba phương án cho nháp chuyến. [round] là số lần đã lên lịch lại.
  static List<PlanOption> plan(TripDraft draft, {int round = 0, List<String> wish = const []}) {
    final names = (round.isEven ? styles : againStyles);
    final days = draft.dayCount.clamp(1, 14);
    final people = draft.people ?? 1;
    final start = draft.start ?? _defaultStart();

    final out = List.generate(3, (i) {
      final style = (i + (round.isOdd ? 1 : 0)) % 3;
      final planDays = _buildDays(draft, start, days, style, wish);
      final cost = _estimate(planDays, people, style, draft);
      return PlanOption(
        name: names[i],
        summary: _summary(style),
        estimatedCost: cost,
        who: people > 1 ? 'cho $people người' : (draft.people == null ? 'mỗi người' : ''),
        days: planDays,
        overBudget: draft.budget != null && cost > draft.budget!,
        missing: _missing(draft, style),
        issues: _issues(planDays, cost, draft),
      );
    });
    for (final o in out) {
      if (!o.hasIssues) continue;
      final others = out.where((x) => x != o).toList()
        ..sort((a, b) {
          final byIssues = a.issues.length.compareTo(b.issues.length);
          return byIssues != 0 ? byIssues : a.estimatedCost.compareTo(b.estimatedCost);
        });
      if (others.isNotEmpty) o.alternative = others.first.name;
    }
    return out;
  }

  static List<PlanIssue> _issues(List<PlanDay> days, int cost, TripDraft draft) {
    final out = <PlanIssue>[];
    final budget = draft.budget;
    if (budget != null && cost > budget) {
      out.add(PlanIssue(PlanIssueKind.overBudget, amount: cost - budget));
    }
    if (draft.people == null) out.add(const PlanIssue(PlanIssueKind.missingInfo));
    for (final day in days) {
      final stops = day.stops;
      for (var i = 0; i < stops.length; i++) {
        final s = stops[i];
        for (var k = i + 1; k < stops.length; k++) {
          final x = stops[k];
          if (s.time < x.time + x.length && x.time < s.time + s.length) {
            out.add(PlanIssue(PlanIssueKind.clash, place: s.name));
            break;
          }
        }
        if (s.time + s.length > 21 * 60) {
          out.add(PlanIssue(PlanIssueKind.outsideHours, place: s.name));
        }
      }
    }
    return out;
  }

  static DateTime _defaultStart() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day).add(const Duration(days: 7));
  }

  static String _summary(int style) => switch (style) {
        0 => 'Mỗi ngày hai điểm, nghỉ trưa dài, tối về sớm.',
        1 => 'Mỗi ngày ba điểm, đi nhiều nơi trong thời gian ngắn.',
        _ => 'Chợ sáng, quán lâu năm, lớp nấu ăn và món đặc sản.',
      };

  static List<PlanDay> _buildDays(TripDraft draft, DateTime start, int days, int style, List<String> wish) {
    final cities = draft.destinations.isEmpty
        ? [_fallbackCity]
        : draft.destinations.map((d) => d.name).toList();
    final slow = style == 0 || wish.contains('Thong thả hơn');
    final lazy = wish.contains('Ít di chuyển');
    final foodie = style == 2 || wish.contains('Nhiều món ngon');

    final out = <PlanDay>[];
    var id = 0;
    for (var d = 0; d < days; d++) {
      final city = cities[min(cities.length - 1, d * cities.length ~/ days)];
      final spots = _spots[city] ?? _genericSpots;
      final eats = _eats[city] ?? _genericEats;
      final daySpots = spots[(d + style) % spots.length];
      final stops = <Stop>[];
      final times = <int>[465, 690, 840, 990, 1170];
      final count = slow || lazy ? 3 : (foodie ? 4 : 4);
      for (var k = 0; k < count; k++) {
        final isEat = k == 1 || k == count - 1 || (foodie && k == 2);
        if (isEat) {
          final e = eats[(d + k + style) % eats.length];
          stops.add(Stop(
            id: ++id,
            name: e.$1,
            time: times[min(k, times.length - 1)],
            length: 60,
            kind: StopKind.eat,
            address: e.$2,
            openHours: (390, 1260),
          ));
        } else {
          final s = daySpots[min(k ~/ 2, daySpots.length - 1)];
          stops.add(Stop(
            id: ++id,
            name: s.$1,
            time: times[min(k, times.length - 1)],
            length: slow ? 150 : 120,
            kind: StopKind.spot,
            address: s.$2,
            openHours: (420, 1050),
            entryFee: s.$3,
          ));
        }
      }
      out.add(PlanDay(date: start.add(Duration(days: d)), stops: stops));
    }
    return out;
  }

  static int _estimate(List<PlanDay> days, int people, int style, TripDraft draft) {
    var total = 0;
    for (final day in days) {
      for (final s in day.stops) {
        total += s.kind == StopKind.eat ? (style == 2 ? 120000 : 80000) : (s.entryFee ?? 30000);
      }
    }
    // Chỗ ở và di chuyển: ước tính thô, ghi rõ là ước tính.
    final nights = max(0, days.length - 1);
    total += nights * 500000;
    final legs = max(0, draft.destinations.length - 1);
    total += legs * 350000 * 2;
    total *= people;
    return total;
  }

  static List<String> _missing(TripDraft draft, int style) => [
        if (draft.destinations.length > 1) 'vé máy bay',
        'giá chỗ ở đúng ngày',
        if (style == 1) 'phí vào cửa một số điểm',
      ];

  static const _fallbackCity = 'Đà Lạt';

  static const Map<String, List<List<(String, String, int?)>>> _spots = {
    'Đà Lạt': [
      [('Hồ Xuân Hương', 'Trần Quốc Toản, Phường 1, Đà Lạt', 0), ('Dinh Bảo Đại', '1 Trần Quang Diệu, Phường 10, Đà Lạt', 40000)],
      [('Thác Datanla', 'Quốc lộ 20, Phường 3, Đà Lạt', 50000), ('Chợ đêm Đà Lạt', 'Nguyễn Thị Minh Khai, Phường 1, Đà Lạt', 0)],
      [('Đồi chè Cầu Đất', 'Xuân Trường, Đà Lạt', 30000), ('Nhà thờ Con Gà', '1 Trần Phú, Phường 3, Đà Lạt', 0)],
    ],
    'Hội An': [
      [('Phố cổ', 'Trần Phú, Minh An, Hội An', 80000), ('Chùa Cầu', '186 Trần Phú, Minh An, Hội An', 0)],
      [('Làng rau Trà Quế', 'Thôn Trà Quế, Cẩm Hà, Hội An', 30000), ('Biển An Bàng', 'Nguyễn Phan Vinh, Cẩm An, Hội An', 0)],
      [('Làng gốm Thanh Hà', 'Phạm Phán, Thanh Hà, Hội An', 35000), ('Rừng dừa Bảy Mẫu', 'Cẩm Thanh, Hội An', 60000)],
    ],
    'Đà Nẵng': [
      [('Biển Mỹ Khê', 'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng', 0), ('Cầu Rồng', 'Nguyễn Văn Linh, Hải Châu, Đà Nẵng', 0)],
      [('Ngũ Hành Sơn', 'Huyền Trân Công Chúa, Ngũ Hành Sơn, Đà Nẵng', 40000), ('Bảo tàng Chăm', '02 Đường 2 Tháng 9, Hải Châu, Đà Nẵng', 60000)],
      [('Bán đảo Sơn Trà', 'Thọ Quang, Sơn Trà, Đà Nẵng', 0), ('Chợ Hàn', 'Trần Phú, Hải Châu, Đà Nẵng', 0)],
    ],
    'Huế': [
      [('Đại Nội', '23 Tháng 8, Phú Hậu, Huế', 200000), ('Chợ Đông Ba', 'Trần Hưng Đạo, Phú Hoà, Huế', 0)],
      [('Chùa Thiên Mụ', 'Hương Long, Huế', 0), ('Lăng Tự Đức', 'Trần Hưng Đạo, Thuỷ Xuân, Huế', 150000)],
      [('Sông Hương chiều', 'Lê Lợi, Phú Hội, Huế', 0), ('Phố đêm Hoàng Thành', 'Phan Đình Phùng, Huế', 0)],
    ],
    'Vũng Tàu': [
      [('Bãi Sau', 'Thuỳ Vân, Thắng Tam, Vũng Tàu', 0), ('Tượng Chúa Kitô', 'Hạ Long, Phường 2, Vũng Tàu', 0)],
      [('Hải đăng', 'Hải Đăng, Phường 2, Vũng Tàu', 10000), ('Bạch Dinh', 'Trần Phú, Phường 1, Vũng Tàu', 30000)],
      [('Hồ Mây', 'Phường 9, Vũng Tàu', 80000), ('Bãi Trước', 'Quang Trung, Phường 1, Vũng Tàu', 0)],
    ],
    'Hà Nội': [
      [('Hồ Hoàn Kiếm', 'Hàng Trống, Hoàn Kiếm, Hà Nội', 0), ('Văn Miếu', '58 Quốc Tử Giám, Đống Đa, Hà Nội', 30000)],
      [('Phố cổ', 'Hàng Bạc, Hoàn Kiếm, Hà Nội', 0), ('Lăng Chủ tịch', '19 Ngọc Hà, Ba Đình, Hà Nội', 0)],
      [('Hồ Tây', 'Trúc Bạch, Ba Đình, Hà Nội', 0), ('Chợ Đồng Xuân', 'Đồng Xuân, Hoàn Kiếm, Hà Nội', 0)],
    ],
    'Hồ Chí Minh': [
      [('Dinh Độc Lập', '135 Nam Kỳ Khởi Nghĩa, Quận 1, TP. Hồ Chí Minh', 65000), ('Chợ Bến Thành', 'Lê Lợi, Quận 1, TP. Hồ Chí Minh', 0)],
      [('Nhà thờ Đức Bà', '01 Công xã Paris, Quận 1, TP. Hồ Chí Minh', 0), ('Bưu điện Trung tâm', '02 Công xã Paris, Quận 1, TP. Hồ Chí Minh', 0)],
      [('Chợ Lớn', 'Hồng Bàng, Quận 5, TP. Hồ Chí Minh', 0), ('Bảo tàng Chứng tích Chiến tranh', '28 Võ Văn Tần, Quận 3, TP. Hồ Chí Minh', 40000)],
    ],
    'Nha Trang': [
      [('Tháp Bà Ponagar', 'Xóm Bóng, Nha Trang', 30000), ('Bãi biển Nha Trang', 'Trần Phú, Nha Trang', 0)],
      [('Vinpearl Hòn Tre', 'Vĩnh Nguyên, Nha Trang', 880000), ('Chợ Đầm', 'Trần Hưng Đạo, Nha Trang', 0)],
      [('Hòn Chồng', 'Nguyễn Đình Chiểu, Nha Trang', 20000), ('Làng chài Ninh Vân', 'Ninh Vân, Nha Trang', 0)],
    ],
  };

  static const List<List<(String, String, int?)>> _genericSpots = [
    [('Trung tâm thị trấn', 'Trung tâm, Việt Nam', 0), ('Chợ sáng', 'Trung tâm, Việt Nam', 0)],
    [('Điểm ngắm cảnh', 'Ngoài trung tâm, Việt Nam', 20000), ('Công viên ven sông', 'Ven sông, Việt Nam', 0)],
    [('Bảo tàng địa phương', 'Trung tâm, Việt Nam', 30000), ('Phố đi bộ', 'Trung tâm, Việt Nam', 0)],
  ];

  static const Map<String, List<(String, String)>> _eats = {
    'Đà Lạt': [('Bánh căn Nhà Chung', '18 Nhà Chung, Phường 3, Đà Lạt'), ('Lẩu gà lá é', '2 Trần Quý Cáp, Đà Lạt'), ('Cà phê Tùng', 'làng hoa Thái Phiên, Đà Lạt')],
    'Hội An': [('Cao lầu Cô Sáu', '26 Thái Phiên, Minh An, Hội An'), ('Cơm gà Bà Lành', '22 Phan Châu Trinh, Minh An, Hội An'), ('Mì Quảng Chú Năm', '115 Trần Cao Vân, Cẩm Phô, Hội An')],
    'Đà Nẵng': [('Mì Quảng Cô Bảy', '42 Hải Phòng, Hải Châu, Đà Nẵng'), ('Bún chả cá Ông Tư', '109 Nguyễn Chí Thanh, Hải Châu, Đà Nẵng'), ('Bánh xèo Dì Lan', '23 Hoàng Diệu, Hải Châu, Đà Nẵng')],
    'Huế': [('Bún bò Mệ Tôn', '14 Nguyễn Du, Huế'), ('Bánh canh Nam Phổ', 'Thủy Dương, Huế'), ('Chè Hẻm', '24 Nguyễn Trãi, Huế')],
    'Vũng Tàu': [('Bánh khọt Dì Tư', '14 Hoàng Hoa Thám, Phường 2, Vũng Tàu'), ('Lẩu cá đuối Hai Lúa', '40 Trương Công Định, Phường 3, Vũng Tàu'), ('Bún riêu Cô Út', '18 Lê Lợi, Phường 4, Vũng Tàu')],
    'Hà Nội': [('Bún chả Hàng Mành', '1 Hàng Mành, Hoàn Kiếm, Hà Nội'), ('Phở Thìn', '13 Lò Đúc, Hà Nội'), ('Cà phê Giảng', '39 Nguyễn Hữu Huân, Hà Nội')],
    'Hồ Chí Minh': [('Bánh mì Huỳnh Hoa', '26 Lê Thị Riêng, Quận 1, TP. Hồ Chí Minh'), ('Cơm tấm Ba Ghiền', '84 Đặng Văn Ngữ, Phú Nhuận, TP. Hồ Chí Minh'), ('Bánh xèo 46A', '46A Đinh Công Tráng, Quận 1, TP. Hồ Chí Minh')],
    'Nha Trang': [('Bánh canh chả cá', '46 Nguyễn Thiện Thuật, Nha Trang'), ('Nem nướng Ninh Hoà', '3 Lê Lợi, Nha Trang'), ('Hải sản Bình Minh', 'Bến Cầu Đá, Nha Trang')],
  };

  static const List<(String, String)> _genericEats = [
    ('Quán cơm Mẹ Nấu', 'Trung tâm, Việt Nam'),
    ('Bếp Nhà Quê', 'Trung tâm, Việt Nam'),
    ('Bún Cô Hạnh', 'Trung tâm, Việt Nam'),
  ];

  /// Ước tính thời gian đi đường giữa hai nơi (prototype `ride31`: đường bộ, làm tròn 15 phút).
  static int? ride(Destination a, Destination b) {
    if (!a.hasCoords || !b.hasCoords) return null;
    const r = pi / 180;
    final dLat = (b.lat! - a.lat!) * r / 2;
    final dLng = (b.lng! - a.lng!) * r / 2;
    final h = sin(dLat) * sin(dLat) + cos(a.lat! * r) * cos(b.lat! * r) * sin(dLng) * sin(dLng);
    final km = 12742 * asin(sqrt(h));
    return max(15, (km * 1.3 / 45 * 4).round() * 15);
  }

  /// Tổng thời gian di chuyển theo thứ tự đang có; null khi có chặng chưa xác định.
  static int? totalRide(List<Destination> order) {
    if (order.length < 2) return 0;
    var total = 0;
    for (var i = 1; i < order.length; i++) {
      final m = ride(order[i - 1], order[i]);
      if (m == null) return null;
      total += m;
    }
    return total;
  }

  /// Đề xuất thứ tự ngắn nhất, giữ thứ tự hiện tại khi không chắc (prototype `best31`).
  static List<Destination> bestOrder(List<Destination> order) {
    if (order.length < 3 || totalRide(order) == null) return order;
    var best = order;
    var bestTime = totalRide(order)!;
    for (final candidate in _permutations(order)) {
      final t = totalRide(candidate);
      if (t != null && t < bestTime) {
        best = candidate;
        bestTime = t;
      }
    }
    return best;
  }

  static Iterable<List<Destination>> _permutations(List<Destination> list) sync* {
    if (list.length <= 1) {
      yield list;
      return;
    }
    for (var i = 0; i < list.length; i++) {
      final rest = [...list.sublist(0, i), ...list.sublist(i + 1)];
      for (final p in _permutations(rest)) {
        yield [list[i], ...p];
      }
    }
  }

  /// Thời gian di chuyển dạng chữ, "chưa xác định" khi thiếu toạ độ.
  static String rideText(int? minutes) => minutes == null ? 'chưa xác định' : long(minutes);
}
