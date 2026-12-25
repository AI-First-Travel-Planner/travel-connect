// TASK-026 · TC-02 → TC-04: merge patch của `PATCH /trip/trips/{id}` chỉ gồm `version` và field đã đổi.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/features/trip_create/domain/trip_detail.dart';
import 'package:travel_connect/features/trip_create/domain/trip_patch_builder.dart';

const _daNang = '01900000-0000-7000-8000-000000000002';
const _hoiAn = '01900000-0000-7000-8000-000000000003';

TripDetail _loaded({
  List<TripStop>? destinations,
  int? travelerCount = 3,
  List<String> interests = const ['food', 'culture_history'],
  String? preferredTransport = 'motorbike',
  String? intercityTransport = 'train',
  bool hasItinerary = false,
  int? goTime,
  int? backTime,
}) => TripDetail(
  id: 'trip-1',
  version: 4,
  destinations:
      destinations ??
      const [
        TripStop(destinationId: _daNang, name: 'Đà Nẵng', order: 1),
        TripStop(destinationId: _hoiAn, name: 'Hội An', order: 2),
      ],
  startDate: DateTime(2026, 12, 1),
  endDate: DateTime(2026, 12, 4),
  budgetVnd: 10000000,
  travelerCount: travelerCount,
  interests: interests,
  preferredTransport: preferredTransport,
  intercityTransport: intercityTransport,
  goTime: goTime,
  backTime: backTime,
  hasItinerary: hasItinerary,
  itineraryMismatch: false,
);

void main() {
  test('nháp từ chuyến đã tải: điểm đến có id, ngày, ngân sách, số người, sở thích, phương tiện', () {
    final draft = draftFromTrip(_loaded());

    expect(draft.destinations.map((d) => d.id), [_daNang, _hoiAn]);
    expect(draft.destinations.map((d) => d.name), ['Đà Nẵng', 'Hội An']);
    expect(draft.start, DateTime(2026, 12, 1));
    expect(draft.end, DateTime(2026, 12, 4));
    expect(draft.budget, 10000000);
    expect(draft.people, 3);
    expect(draft.likes, {0, 3});
    expect(draft.near, {1});
    expect(draft.far, {1});
  });

  test('TC-02 · không đổi gì thì không có patch', () {
    final loaded = _loaded();
    expect(tripPatchFrom(loaded, draftFromTrip(loaded)), isNull);
  });

  test('TC-02 · giá trị máy chủ mà màn không hiện được (phương tiện liên tỉnh ở ô nội thành) không bị xoá', () {
    final loaded = _loaded(preferredTransport: 'plane');
    expect(tripPatchFrom(loaded, draftFromTrip(loaded)), isNull);

    final patch = tripPatchFrom(loaded, draftFromTrip(loaded)..budget = 12000000);
    expect(patch?.toJson(), {'version': 4, 'budgetVnd': 12000000});
  });

  test('TC-03 · chỉ đổi số người 3 → 4', () {
    final loaded = _loaded();
    final patch = tripPatchFrom(loaded, draftFromTrip(loaded)..people = 4);

    expect(patch?.toJson(), {'version': 4, 'travelerCount': 4});
    expect(patch!.changesSchedule, isFalse);
    expect(patch.changesPlanInputs, isTrue);
  });

  test('TC-04 · đảo thứ tự 2 điểm đến: destinationIds là cả mảng theo thứ tự mới', () {
    final loaded = _loaded();
    final draft = draftFromTrip(loaded);
    final reversed = draft.destinations.reversed.toList();
    draft.destinations
      ..clear()
      ..addAll(reversed);

    final patch = tripPatchFrom(loaded, draft);

    expect(patch?.toJson(), {
      'version': 4,
      'destinationIds': [_hoiAn, _daNang],
    });
    expect(patch!.changesSchedule, isTrue);
    expect(patch.changesPlanInputs, isTrue);
  });

  test('TC-04 · bỏ hết sở thích gửi interests null; đổi rồi đổi lại ngân sách thì không gửi', () {
    final loaded = _loaded();
    final draft = draftFromTrip(loaded)..likes.clear();
    draft.budget = 12000000;
    draft.budget = 10000000;

    final patch = tripPatchFrom(loaded, draft);

    expect(patch?.toJson(), {'version': 4, 'interests': null});
    expect(patch!.changesSchedule, isFalse);
    expect(patch.changesPlanInputs, isFalse);
  });

  test('TC-04 · bỏ chọn phương tiện gửi null; đổi ngày gửi đúng ngày đã đổi', () {
    final loaded = _loaded();
    final draft = draftFromTrip(loaded)
      ..near.clear()
      ..end = DateTime(2026, 12, 5)
      ..goTime = 450
      ..backTime = 1080;

    final patch = tripPatchFrom(loaded, draft);

    expect(patch?.toJson(), {
      'version': 4,
      'endDate': '2026-12-05',
      'departureTime': '07:30',
      'returnTime': '18:00',
      'preferredTransport': null,
    });
    expect(patch!.changesSchedule, isTrue);
  });

  group('TASK-099 TC-13 · giờ đi, giờ về', () {
    final loaded = _loaded(goTime: 450, backTime: 1080);

    test('nháp lấy hai giờ của bản đã tải; không đổi hoặc đổi rồi đổi lại thì không có patch', () {
      final draft = draftFromTrip(loaded);
      expect((draft.goTime, draft.backTime), (450, 1080));
      expect(tripPatchFrom(loaded, draft), isNull);
      draft.goTime = 540;
      draft.goTime = 450;
      expect(tripPatchFrom(loaded, draft), isNull);
    });

    test('đổi giờ đi: chỉ gửi departureTime, không tính là đổi lịch hay đầu vào của AI', () {
      final patch = tripPatchFrom(loaded, draftFromTrip(loaded)..goTime = 540);
      expect(patch?.toJson(), {'version': 4, 'departureTime': '09:00'});
      expect(patch!.changesSchedule, isFalse);
      expect(patch.changesPlanInputs, isFalse);
    });

    test('xoá giờ về: gửi returnTime null', () {
      final patch = tripPatchFrom(loaded, draftFromTrip(loaded)..backTime = null);
      expect(patch?.toJson(), {'version': 4, 'returnTime': null});
    });
  });

  test('còn một điểm đến thì intercityTransport gửi null', () {
    final loaded = _loaded();
    final draft = draftFromTrip(loaded);
    draft.destinations.removeLast();

    expect(tripPatchFrom(loaded, draft)?.toJson(), {
      'version': 4,
      'destinationIds': [_daNang],
      'intercityTransport': null,
    });
  });

  test('nơi không có id của danh mục thì không dựng patch', () {
    final loaded = _loaded();
    final draft = draftFromTrip(loaded)..destinations.add(const Destination(name: 'Huế', province: 'Huế'));

    expect(() => tripPatchFrom(loaded, draft), throwsStateError);
  });
}
