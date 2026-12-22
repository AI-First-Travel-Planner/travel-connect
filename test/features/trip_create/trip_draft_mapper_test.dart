// TASK-025 · TC-01 → TC-04: đổi nháp RD-31 thành `TripInput` (trip-api v0.2 §3.2).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/features/trip_create/domain/trip_draft_mapper.dart';
import 'package:travel_connect/features/trip_create/domain/trip_input.dart';

const _haNoi = '01900000-0000-7000-8000-000000000001';
const _daNang = '01900000-0000-7000-8000-000000000002';
const _hoiAn = '01900000-0000-7000-8000-000000000003';

/// Sáu điểm đến đúng ví dụ ở contract §2.1 (máy chủ không có tỉnh thành).
const _catalog = [
  Destination(id: _haNoi, code: 'ha_noi', name: 'Hà Nội', province: ''),
  Destination(id: _daNang, code: 'da_nang', name: 'Đà Nẵng', province: ''),
  Destination(id: _hoiAn, code: 'hoi_an', name: 'Hội An', province: ''),
  Destination(id: '01900000-0000-7000-8000-000000000004', code: 'da_lat', name: 'Đà Lạt', province: ''),
  Destination(id: '01900000-0000-7000-8000-000000000005', code: 'tp_hcm', name: 'TP.HCM', province: ''),
  Destination(id: '01900000-0000-7000-8000-000000000006', code: 'vung_tau', name: 'Vũng Tàu', province: ''),
];

TripDraft _draft(List<Destination> destinations, {Set<int>? likes, Set<int>? near, Set<int>? far}) => TripDraft(
  destinations: destinations,
  start: DateTime(2026, 12, 1),
  end: DateTime(2026, 12, 3),
  budget: 10000000,
  likes: likes,
  near: near,
  far: far,
);

TripInput _ready(TripInputResult result) => (result as TripInputReady).input;

void main() {
  test('TC-01 · 2 nơi có id, không tuỳ chọn: đúng thứ tự, ngày, ngân sách; tuỳ chọn đều null', () {
    final input = _ready(tripInputFromDraft(_draft([_catalog[2], _catalog[1]]), const []));

    expect(input.destinationIds, [_hoiAn, _daNang]);
    expect(input.startDate, '2026-12-01');
    expect(input.endDate, '2026-12-03');
    expect(input.budgetVnd, 10000000);
    expect(input.travelerCount, isNull);
    expect(input.interests, isNull);
    expect(input.preferredTransport, isNull);
    expect(input.intercityTransport, isNull);
    expect(input.departureTime, isNull);
    expect(input.returnTime, isNull);
  });

  test('TC-01 · có số người thì gửi số người', () {
    final draft = _draft([_catalog[1]])..people = 3;
    expect(_ready(tripInputFromDraft(draft, const [])).travelerCount, 3);
  });

  test('TC-02 · "Đà Nẵng" không id (từ câu kể) lấy id theo danh mục §2.1', () {
    const fromPrompt = Destination(name: 'Đà Nẵng', province: 'Đà Nẵng');
    final input = _ready(tripInputFromDraft(_draft([fromPrompt, _catalog[2]]), _catalog));

    expect(input.destinationIds, [_daNang, _hoiAn]);
  });

  test('TC-02 · khớp theo tên đã bỏ dấu, không theo chuỗi con', () {
    // "Hà" là chuỗi con của "Hà Nội" nhưng không phải tên nơi nào: không được gán nhầm.
    const partial = Destination(name: 'Hà', province: '');
    expect(tripInputFromDraft(_draft([partial]), _catalog), isA<TripInputUnsupported>());

    const noMarks = Destination(name: 'Ha Noi', province: '');
    expect(_ready(tripInputFromDraft(_draft([noMarks]), _catalog)).destinationIds, [_haNoi]);
  });

  test('TC-03 · "Huế" không id, danh mục 6 nơi: trả ["Huế"], không có TripInput', () {
    const hue = Destination(name: 'Huế', province: 'Huế');
    final result = tripInputFromDraft(_draft([_catalog[1], hue]), _catalog);

    expect(result, isA<TripInputUnsupported>());
    expect((result as TripInputUnsupported).names, ['Huế']);
  });

  test('TC-04 · sở thích, phương tiện: đổi đúng mã; giữa các thành phố chỉ khi từ 2 nơi', () {
    final one = _ready(tripInputFromDraft(_draft([_catalog[1]], likes: {3, 0}, near: {1}, far: {0}), const []));
    expect(one.interests, ['food', 'culture_history']);
    expect(one.preferredTransport, 'motorbike');
    expect(one.intercityTransport, isNull);

    final two = _ready(
      tripInputFromDraft(_draft([_catalog[1], _catalog[2]], likes: {3, 0}, near: {1}, far: {0}), const []),
    );
    expect(two.intercityTransport, 'plane');
  });

  test('TC-04 · đủ bảng mã theo thứ tự TravelOptions', () {
    expect(interestCodes, [
      'food',
      'nature',
      'beach',
      'culture_history',
      'shopping',
      'entertainment',
      'photography',
      'relaxation',
    ]);
    expect(nearTransportCodes, ['walking', 'motorbike', 'taxi_ride_hailing', 'private_car']);
    expect(farTransportCodes, ['plane', 'train', 'coach', 'private_car']);
  });

  test('cùng nháp cho hai TripInput bằng nhau; đổi ngân sách thì khác', () {
    final a = _ready(tripInputFromDraft(_draft([_catalog[1]], likes: {0}), const []));
    final b = _ready(tripInputFromDraft(_draft([_catalog[1]], likes: {0}), const []));
    final c = _ready(tripInputFromDraft(_draft([_catalog[1]], likes: {0})..budget = 2, const []));

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == c, isFalse);
  });
}
