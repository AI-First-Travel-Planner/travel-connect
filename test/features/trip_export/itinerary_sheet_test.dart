// TASK-041 · TC-01 đến TC-04, TC-13, TC-14, TC-20 (số người): dữ liệu bảng lịch trình.

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/export/pdf_document_builder.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/shared/trip_cost/domain/cost_estimate.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_sheet_mapper.dart';
import 'package:travel_connect/features/trip_export/presentation/itinerary_table_screen.dart';

final _labels = itinerarySheetLabels(lookupAppLocalizations(const Locale('vi')));

CostEstimate _cost({
  int total = 700000,
  int people = 2,
  bool assumed = false,
  bool incomplete = false,
  bool noIntercity = false,
  int? contingency,
}) => CostEstimate(
  totalVnd: total,
  budgetVnd: 1000000,
  isOverBudget: false,
  overBudgetVnd: 0,
  isIncomplete: incomplete,
  excludesIntercityTransport: noIntercity,
  travelerCountUsed: people,
  isTravelerCountAssumed: assumed,
  groups: [
    CostGroup(
      category: CostCategory.contingency,
      amountVnd: contingency,
      status: contingency == null ? CostStatus.unknown : CostStatus.known,
    ),
  ],
);

ItineraryActivity _act(String name, ActivityKind type, int? amount, {DataStatus? status}) => ItineraryActivity(
  id: name,
  version: 1,
  position: 1,
  kind: type,
  date: DateTime(2026, 12, 12),
  startTime: 480,
  endTime: 540,
  durationMinutes: 60,
  place: ActivityPlace(
    id: name,
    origin: PlaceOrigin.catalog,
    type: type,
    name: name,
    destinationId: 'd',
    openingHours: const OpeningHours(status: DataStatus.unknown),
    price: PlacePrice(status: status ?? (amount == null ? DataStatus.unknown : DataStatus.known), amountVnd: amount),
  ),
  isPinned: false,
  warnings: const [],
);

Itinerary _itinerary(List<ItineraryActivity> activities, {CostEstimate? cost}) => Itinerary(
  tripId: 't',
  version: 1,
  costEstimate: cost,
  days: [
    ItineraryDay(
      date: DateTime(2026, 12, 12),
      dayIndex: 1,
      destinationId: 'd',
      activities: activities,
      legs: const [],
    ),
    ItineraryDay(date: DateTime(2026, 12, 13), dayIndex: 2, destinationId: 'd', activities: const [], legs: const []),
  ],
);

PdfPageSpec _spec(Itinerary itinerary, {bool includeCost = true, String? title, String? city = 'Đà Nẵng'}) =>
    itinerarySheetFrom(itinerary, title: title, city: city).toPdfSpec(includeCost: includeCost, labels: _labels);

List<String> _costs(PdfPageSpec spec) => [for (final r in spec.rows.whereType<PdfCellRow>()) r.cells.last.text];
List<String> _footer(PdfPageSpec spec) => [for (final l in spec.footer) l.text];
List<String> _header(PdfPageSpec spec) => [for (final l in spec.header) l.text];

void main() {
  test('TC-01 · giá nhân số người, "Miễn phí", "chưa gồm"; tổng theo máy chủ', () {
    final spec = _spec(
      _itinerary([
        _act('Bảo tàng Chăm', ActivityKind.attraction, 50000),
        _act('Cầu Rồng', ActivityKind.attraction, 0),
        _act('Mì Quảng', ActivityKind.dining, null),
      ], cost: _cost(incomplete: true)),
    );
    expect(_costs(spec), ['100.000 đ', 'Miễn phí', 'chưa gồm']);
    expect(spec.rows.whereType<PdfCellRow>().last.cells.last.italic, isTrue);
    expect(_footer(spec), ['Tổng ước tính 700.000 đ', 'Ước tính chưa đủ', 'Một số điểm dừng chưa có giá chi tiết.']);
  });

  test('TASK-029 · có ngân sách riêng: ghi đúng số đó, không nhân số người; thay cả giá chưa biết (§3.8 v0.21)', () {
    final spec = _spec(
      _itinerary([
        _act('Bảo tàng Chăm', ActivityKind.attraction, 50000).copyWith(budgetVnd: (value: 450000)),
        _act('Mì Quảng', ActivityKind.dining, null).copyWith(budgetVnd: (value: 90000)),
      ], cost: _cost()),
    );
    expect(_costs(spec), ['450.000 đ', '90.000 đ']);
  });

  test('có số tiền nhưng status không phải known: "chưa gồm"', () {
    final spec = _spec(
      _itinerary([_act('A', ActivityKind.attraction, 50000, status: DataStatus.unknown)], cost: _cost()),
    );
    expect(_costs(spec), ['chưa gồm']);
  });

  test('TC-02 · số người tạm tính: tính theo 1 người và ghi rõ', () {
    final spec = _spec(
      _itinerary([_act('A', ActivityKind.attraction, 50000)], cost: _cost(people: 1, assumed: true)),
    );
    expect(_costs(spec), ['50.000 đ']);
    expect(_header(spec).last, '12/12 – 13/12/2026 · 1 người');
    expect(_footer(spec), ['Tổng ước tính 700.000 đ', 'Tạm tính 1 người']);
  });

  test('TC-20 · tắt chi phí khi số người là tạm tính: đầu trang không ghi số người', () {
    final assumed = _itinerary(const [], cost: _cost(people: 1, assumed: true));
    expect(_header(_spec(assumed, includeCost: false)).last, '12/12 – 13/12/2026');
    final real = _itinerary(const [], cost: _cost());
    expect(_header(_spec(real, includeCost: false)).last, '12/12 – 13/12/2026 · 2 người');
  });

  test('TC-03 · tên tệp bỏ dấu, giữ hoa thường', () {
    String name(String? city) => itinerarySheetFrom(_itinerary(const []), city: city).fileName;
    expect(name('Đà Nẵng'), 'Lich-trinh-Da-Nang.pdf');
    expect(name('Hồ Chí Minh'), 'Lich-trinh-Ho-Chi-Minh.pdf');
    expect(name(null), 'Lich-trinh.pdf');
    expect(name(' ... '), 'Lich-trinh.pdf');
    expect(name('Huế / Đà Nẵng (2)'), 'Lich-trinh-Hue-Da-Nang-2.pdf');
    // Dấu ở dạng tổ hợp (NFD).
    expect(name('Hue\u0302\u0301'), 'Lich-trinh-Hue.pdf');
  });

  test('đầu trang: tên chuyến, thiếu thì nơi đến, thiếu cả hai thì "chưa xác định"', () {
    final it = _itinerary(const []);
    expect(_header(_spec(it, title: 'Đà Nẵng 3 ngày')).first, 'Lịch trình Đà Nẵng 3 ngày');
    expect(_header(_spec(it)).first, 'Lịch trình Đà Nẵng');
    expect(_header(_spec(it, city: null)).first, 'Lịch trình chưa xác định');
  });

  test('TC-04 · bật: ba cột và phần cuối; tắt: hai cột, không phần cuối', () {
    final it = _itinerary([_act('Cầu Rồng', ActivityKind.attraction, 0)], cost: _cost(incomplete: true));
    final on = _spec(it);
    expect([for (final c in on.columns) c.label], ['Giờ', 'Điểm dừng', 'Chi phí ước tính']);
    expect(_footer(on), ['Tổng ước tính 700.000 đ', 'Ước tính chưa đủ']);

    final off = _spec(it, includeCost: false);
    expect([for (final c in off.columns) c.label], ['Giờ', 'Điểm dừng']);
    expect([for (final c in off.rows.whereType<PdfCellRow>().single.cells) c.text], ['08:00', 'Cầu Rồng']);
    expect(off.footer, isEmpty);
    // Ngày không có hoạt động vẫn có dòng tiêu đề.
    expect([for (final r in off.rows.whereType<PdfGroupRow>()) r.label], ['Ngày 1 · 12/12', 'Ngày 2 · 13/12']);
  });

  test('TC-13 · không có chi phí: bỏ số người, "chưa xác định"', () {
    final spec = _spec(_itinerary([_act('A', ActivityKind.attraction, 50000)]));
    expect(_header(spec).last, '12/12 – 13/12/2026');
    expect(_costs(spec), ['chưa xác định']);
    expect(spec.rows.whereType<PdfCellRow>().single.cells.last.italic, isTrue);
    expect(_footer(spec), ['Chi phí ước tính: chưa xác định']);
  });

  test('TC-13 · chỗ ở có giá: "chưa xác định", không có câu giá chi tiết', () {
    final spec = _spec(_itinerary([_act('KS', ActivityKind.lodging, 900000)], cost: _cost()));
    expect(_costs(spec), ['chưa xác định']);
    expect(_footer(spec), ['Tổng ước tính 700.000 đ']);
  });

  test('TC-13 · máy chủ báo chưa đủ mà mọi ô có giá: chỉ có "Ước tính chưa đủ"', () {
    final spec = _spec(
      _itinerary([_act('A', ActivityKind.attraction, 50000)], cost: _cost(incomplete: true)),
    );
    expect(_footer(spec), ['Tổng ước tính 700.000 đ', 'Ước tính chưa đủ']);
  });

  test('TC-14 · dự phòng và liên tỉnh', () {
    final it = _itinerary(const [], cost: _cost(contingency: 63000, noIntercity: true));
    expect(_footer(_spec(it)), [
      'Tổng ước tính 700.000 đ',
      'Đã cộng 63.000 đ dự phòng.',
      'Chưa gồm chi phí di chuyển liên tỉnh',
    ]);
    expect(_footer(_spec(_itinerary(const [], cost: _cost()))), ['Tổng ước tính 700.000 đ']);
    expect(_footer(_spec(_itinerary(const [], cost: _cost(contingency: 0)))), ['Tổng ước tính 700.000 đ']);
  });
}
