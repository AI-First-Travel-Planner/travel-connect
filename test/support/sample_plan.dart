// Lịch mẫu cho test cần một chuyến đã có lịch: ba phương án Hội An. Giữ nguyên dữ liệu mà các kỳ vọng cũ dựa vào.

import 'dart:math';

import 'package:travel_connect/core/models/models.dart';

const _names = ['Thong thả', 'Đi được nhiều nơi', 'Ăn là chính'];

const _summaries = [
  'Mỗi ngày hai điểm, nghỉ trưa dài, tối về sớm.',
  'Mỗi ngày ba điểm, đi nhiều nơi trong thời gian ngắn.',
  'Chợ sáng, quán lâu năm, lớp nấu ăn và món đặc sản.',
];

const _spots = [
  [('Phố cổ', 'Trần Phú, Minh An, Hội An', 80000), ('Chùa Cầu', '186 Trần Phú, Minh An, Hội An', 0)],
  [('Làng rau Trà Quế', 'Thôn Trà Quế, Cẩm Hà, Hội An', 30000), ('Biển An Bàng', 'Nguyễn Phan Vinh, Cẩm An, Hội An', 0)],
  [('Làng gốm Thanh Hà', 'Phạm Phán, Thanh Hà, Hội An', 35000), ('Rừng dừa Bảy Mẫu', 'Cẩm Thanh, Hội An', 60000)],
];

const _eats = [
  ('Cao lầu Cô Sáu', '26 Thái Phiên, Minh An, Hội An'),
  ('Cơm gà Bà Lành', '22 Phan Châu Trinh, Minh An, Hội An'),
  ('Mì Quảng Chú Năm', '115 Trần Cao Vân, Cẩm Phô, Hội An'),
];

/// Ba phương án cho [draft]: một điểm đến Hội An, đã có ngày đi.
List<PlanOption> samplePlan(TripDraft draft) {
  assert(draft.destinations.length == 1 && draft.destinations.single.name == 'Hội An', 'lịch mẫu chỉ có Hội An');
  final days = draft.dayCount.clamp(1, 14);
  final people = draft.people ?? 1;

  return List.generate(3, (style) {
    final planDays = _days(draft.start!, days, style);
    var cost = 0;
    for (final day in planDays) {
      for (final stop in day.stops) {
        cost += stop.kind == StopKind.eat ? (style == 2 ? 120000 : 80000) : (stop.entryFee ?? 30000);
      }
    }
    cost = (cost + (planDays.length - 1) * 500000) * people;
    return PlanOption(
      name: _names[style],
      summary: _summaries[style],
      estimatedCost: cost,
      who: people > 1 ? 'cho $people người' : (draft.people == null ? 'mỗi người' : ''),
      days: planDays,
      overBudget: draft.budget != null && cost > draft.budget!,
      missing: ['giá chỗ ở đúng ngày', if (style == 1) 'phí vào cửa một số điểm'],
    );
  });
}

List<PlanDay> _days(DateTime start, int days, int style) {
  const times = [465, 690, 840, 990, 1170];
  final count = style == 0 ? 3 : 4;
  var id = 0;
  return [
    for (var d = 0; d < days; d++)
      PlanDay(
        date: start.add(Duration(days: d)),
        stops: [
          for (var k = 0; k < count; k++)
            if (k == 1 || k == count - 1 || (style == 2 && k == 2))
              Stop(
                id: ++id,
                name: _eats[(d + k + style) % _eats.length].$1,
                time: times[k],
                length: 60,
                kind: StopKind.eat,
                address: _eats[(d + k + style) % _eats.length].$2,
              )
            else
              _spot(++id, _spots[(d + style) % _spots.length][min(k ~/ 2, 1)], times[k], style == 0 ? 150 : 120),
        ],
      ),
  ];
}

Stop _spot(int id, (String, String, int) spot, int time, int length) =>
    Stop(id: id, name: spot.$1, time: time, length: length, kind: StopKind.spot, address: spot.$2, entryFee: spot.$3);
