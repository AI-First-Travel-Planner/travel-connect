// TASK-019 · TC-01, TC-02, TC-03: ánh xạ TripSummary staging sang entity của app.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/trip_list/data/dto/staging_trip_dto.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_summary_mapper.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';

Map<String, dynamic> _stop(String name, int order) => {
  'destinationId': '01900000-0000-7000-8000-00000000000$order',
  'name': name,
  'order': order,
};

Map<String, dynamic> _row({
  List<Map<String, dynamic>>? destinations,
  Object? startDate = '2026-12-20',
  Object? endDate = '2026-12-22',
  bool hasItinerary = false,
  bool itineraryMismatch = false,
  Map<String, dynamic>? planning,
}) => {
  'id': '01900000-0000-7000-8000-0000000b0001',
  'destinations': destinations ?? [_stop('Đà Nẵng', 1)],
  'startDate': startDate,
  'endDate': endDate,
  'calendarDays': 3,
  'budgetVnd': 10000000,
  'hasItinerary': hasItinerary,
  'itineraryMismatch': itineraryMismatch,
  'planning': planning,
  'updatedAt': '2026-12-19T08:00:00Z',
};

TripSummary _map(Map<String, dynamic> json, {DateTime? now}) =>
    StagingTripSummaryDto.fromJson(json).toDomain(now: now ?? DateTime.utc(2026, 12, 21, 10));

Map<String, dynamic> _job(String status, {bool optionsPending = false}) => {
  'jobId': '01900000-0000-7000-8000-0000000c0001',
  'jobStatus': status,
  'optionsPending': optionsPending,
};

void main() {
  group('TC-01 · tên chuyến từ điểm đến', () {
    test('1, 2, 3 và 5 điểm đến', () {
      expect(_map(_row()).title, 'Đà Nẵng');
      expect(
        _map(_row(destinations: [_stop('Đà Nẵng', 1), _stop('Hội An', 2)])).title,
        'Đà Nẵng, Hội An',
      );
      expect(
        _map(_row(destinations: [_stop('Đà Nẵng', 1), _stop('Hội An', 2), _stop('Huế', 3)])).title,
        'Đà Nẵng, Hội An và 1 nơi',
      );
      expect(
        _map(
          _row(
            destinations: [
              for (final (i, n) in ['A', 'B', 'C', 'D', 'E'].indexed) _stop(n, i + 1),
            ],
          ),
        ).title,
        'A, B và 3 nơi',
      );
    });

    test('order đảo trong JSON vẫn theo order', () {
      final trip = _map(_row(destinations: [_stop('Hội An', 2), _stop('Đà Nẵng', 1)]));
      expect(trip.title, 'Đà Nẵng, Hội An');
      expect(trip.destinations!.map((d) => d.name), ['Đà Nẵng', 'Hội An']);
    });

    test('không có điểm đến thì title null, không bịa', () {
      expect(_map(_row(destinations: const [])).title, isNull);
    });
  });

  group('TC-02 · phase theo giờ Việt Nam', () {
    test('trước ngày đi là upcoming', () {
      expect(_map(_row(startDate: '2026-12-22', endDate: '2026-12-24')).phase, TripPhase.upcoming);
    });

    test('đúng ngày đi là ongoing, 00:00', () {
      expect(
        _map(_row(startDate: '2026-12-21'), now: DateTime.utc(2026, 12, 21)).phase,
        TripPhase.ongoing,
      );
    });

    test('đúng ngày về lúc 23:59 vẫn ongoing, sang ngày kế là past', () {
      final row = _row(startDate: '2026-12-19', endDate: '2026-12-21');
      expect(_map(row, now: DateTime.utc(2026, 12, 21, 23, 59)).phase, TripPhase.ongoing);
      expect(_map(row, now: DateTime.utc(2026, 12, 22)).phase, TripPhase.past);
    });

    test('ngày thiếu hoặc sai định dạng là unknown', () {
      expect(_map(_row(startDate: null)).phase, TripPhase.unknown);
      expect(_map(_row(endDate: null)).phase, TripPhase.unknown);
      expect(_map(_row(startDate: 'hôm qua')).phase, TripPhase.unknown);
    });
  });

  group('TC-03 · scheduleStatus', () {
    ScheduleStatus? status(Map<String, dynamic> row) => _map(row).scheduleStatus;

    test('lượt đang chạy hoặc xếp hàng là planning, kể cả khi đã có lịch', () {
      expect(status(_row(planning: _job('running'))), ScheduleStatus.planning);
      expect(status(_row(planning: _job('queued'))), ScheduleStatus.planning);
      expect(status(_row(hasItinerary: true, planning: _job('running'))), ScheduleStatus.planning);
    });

    test('xong và còn phương án chờ chọn là optionsReady', () {
      expect(status(_row(planning: _job('succeeded', optionsPending: true))), ScheduleStatus.optionsReady);
    });

    test('xong không còn phương án chờ, theo hasItinerary', () {
      expect(status(_row(hasItinerary: true, planning: _job('succeeded'))), ScheduleStatus.saved);
      expect(status(_row(planning: _job('succeeded'))), ScheduleStatus.none);
    });

    test('đã có lịch: lệch là mismatch, không lệch là saved', () {
      expect(status(_row(hasItinerary: true, itineraryMismatch: true)), ScheduleStatus.mismatch);
      expect(status(_row(hasItinerary: true)), ScheduleStatus.saved);
    });

    test('không có gì là none, jobStatus lạ là unknown (không đoán)', () {
      expect(status(_row()), ScheduleStatus.none);
      expect(status(_row(planning: _job('paused'))), ScheduleStatus.unknown);
    });
  });

  test('TASK-037 · vai trò và số người theo trip-api v0.6; vai trò lạ thì chỉ cho xem', () {
    TripSummary of(String role) => _map(_row()..addAll({'myRole': role, 'memberCount': 3}));

    expect(of('owner').myRole, TripRole.owner);
    expect(of('editor').myRole, TripRole.editor);
    expect(of('viewer').myRole, TripRole.viewer);
    expect(of('viewer').memberCount, 3);
    expect(of('viewer').canDelete, isFalse);
    expect(of('co_owner').myRole, TripRole.unknown);
    expect(of('co_owner').canDelete, isFalse);
  });

  group('field app tự điền khi staging không có', () {
    test('máy chủ cũ không có myRole: chủ chuyến, thành viên active; ảnh bìa, số người, việc kế tiếp để trống và chưa biết', () {
      final trip = _map(_row(hasItinerary: true));
      expect(trip.myRole, TripRole.owner);
      expect(trip.membership.status, MembershipStatus.active);
      expect(trip.canDelete, isTrue);
      expect(trip.coverImageUrl, isNull);
      expect(trip.memberCount, isNull);
      expect(trip.nextActivity, isNull);
      expect(trip.nextActivityKnown, isFalse);
      expect(trip.calendarDays, 3);
      expect(trip.itineraryMismatch, isFalse);
      expect(trip.updatedAt, '2026-12-19T08:00:00Z');
    });
  });
}
