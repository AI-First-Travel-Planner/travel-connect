// Kiểm thử logic lõi: danh mục điểm đến, mô hình chuyến, trạng thái app,
// khoá khởi động và các hàm định dạng dùng chung.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
import 'package:travel_connect/core/data/destination_catalog.dart';
import 'package:travel_connect/core/design_system/tokens/app_theme_extension.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/utils/format.dart';

void main() {
  group('DestinationCatalog', () {
    test('tìm theo tên, có hoặc không dấu', () {
      expect(DestinationCatalog.find('Đà Lạt')?.province, 'Lâm Đồng');
      expect(DestinationCatalog.find('Không có'), isNull);
      expect(DestinationCatalog.search('da lat').map((d) => d.name), contains('Đà Lạt'));
      expect(DestinationCatalog.search('quang ninh').map((d) => d.name), contains('Hạ Long'));
    });

    test('chuỗi rỗng trả toàn bộ, không khớp trả rỗng', () {
      expect(DestinationCatalog.search(''), DestinationCatalog.all);
      expect(DestinationCatalog.search('zzz'), isEmpty);
    });

    test('ảnh bìa chỉ có ở nơi đã có ảnh', () {
      expect(DestinationCatalog.coverFor('Đà Lạt'), 'dalat');
      expect(DestinationCatalog.coverFor('Lý Sơn'), isNull);
    });
  });

  group('TripDraft', () {
    test('đọc câu người dùng, giữ thứ tự nhắc tới', () {
      final draft = TripDraft.fromPrompt(prompt: 'Đi Hội An trước rồi Đà Lạt', hintDays: 4, people: 2);
      expect(draft.destinations.map((d) => d.name).toList(), ['Hội An', 'Đà Lạt']);
      expect(draft.hintDays, 4);
      expect(draft.people, 2);
      expect(draft.dayCount, 4);
      expect(draft.hasDates, isFalse);
    });

    test('chưa có ngày thì dùng gợi ý, không có thì 2 ngày', () {
      expect(TripDraft().dayCount, 2);
      final dated = TripDraft()
        ..start = DateTime(2026, 12, 1)
        ..end = DateTime(2026, 12, 3);
      expect(dated.dayCount, 3);
      expect(dated.hasDates, isTrue);
      expect(dated.copy().dayCount, 3);
    });
  });

  group('Trip và PlanOption', () {
    test('tiêu đề chuyến theo số điểm đến', () {
      Trip trip(List<String> names) => Trip(
            id: 1,
            destinations: [for (final n in names) Destination(name: n, province: n)],
            start: DateTime(2026, 12, 1),
            end: DateTime(2026, 12, 2),
          );
      expect(trip([]).title, 'Chuyến mới');
      expect(trip(['Huế']).title, 'Huế');
      expect(trip(['Huế', 'Đà Nẵng']).title, 'Huế, Đà Nẵng');
      expect(trip(['Huế', 'Đà Nẵng', 'Hội An']).title, 'Huế, Đà Nẵng và 1 nơi');
      expect(trip(['Huế']).dayCount, 2);
    });

    test('phương án đếm hoạt động và xem trước 3 ngày', () {
      Stop stop(String name) => Stop(id: 1, name: name, time: 540, length: 60, kind: StopKind.spot, address: '');
      final option = PlanOption(
        name: 'Thong thả',
        summary: 's',
        estimatedCost: 100,
        who: '',
        days: [
          for (var d = 0; d < 4; d++) PlanDay(date: DateTime(2026, 12, 1 + d), stops: [stop('A$d'), stop('B$d')]),
        ],
        overBudget: false,
        missing: const [],
      );
      expect(option.activityCount, 8);
      expect(option.preview, ['A0, B0', 'A1, B1', 'A2, B2']);
    });
  });

  group('AppState', () {
    test('thêm chuyến không có ngày: mặc định sau 7 ngày, 2 ngày', () {
      final state = AppState();
      final trip = state.addTrip(TripDraft(destinations: const [Destination(name: 'Huế', province: 'Huế')]));
      expect(state.trips, [trip]);
      expect(trip.end.difference(trip.start).inDays, 1);
    });

    test('cập nhật ngày và điểm đến, rồi xoá', () {
      final state = AppState();
      final trip = state.addTrip(TripDraft());
      state.updateTrip(
        trip,
        TripDraft(
          destinations: const [Destination(name: 'Huế', province: 'Huế')],
          start: DateTime(2026, 12, 10),
          end: DateTime(2026, 12, 12),
        ),
      );
      final updated = state.trips.single;
      expect(updated.destinations.single.name, 'Huế');
      expect(updated.start, DateTime(2026, 12, 10));
      expect(updated.dayCount, 3);
      state.deleteTrip(updated);
      expect(state.trips, isEmpty);
    });

    test('lưu phương án: gán lịch trình, tên và xoá kết quả chờ', () {
      final state = AppState();
      final trip = state.addTrip(TripDraft());
      final option = PlanOption(
        name: 'Đi nhiều nơi',
        summary: '',
        estimatedCost: 0,
        who: '',
        days: [PlanDay(date: DateTime(2026, 12, 1), stops: [])],
        overBudget: false,
        missing: const [],
      );
      state.results = PlanningJob(draft: TripDraft(), trip: trip);
      state.savePlan(trip, option);
      expect(trip.planName, 'Đi nhiều nơi');
      expect(trip.hasPlan, isTrue);
      expect(trip.idle, isFalse);
      expect(state.results, isNull);
    });

    test('chuyến tạm không thêm vào danh sách', () {
      final state = AppState();
      state.previewTrip(TripDraft());
      expect(state.trips, isEmpty);
      expect(state.nextTripId(), 2);
    });
  });

  group('LaunchStore và PlaceholderScreen', () {
    test('đọc ghi JSON', () {
      final store = LaunchStore(onboarded: true, signedIn: true);
      final back = LaunchStore.fromJson(store.toJson());
      expect(back.onboarded, isTrue);
      expect(back.signedIn, isTrue);
      expect(LaunchStore.fromJson(const {}).onboarded, isFalse);
    });

    test('TC-T160-6: bản lưu cũ còn locationBackground vẫn đọc được, lần lưu sau bỏ khoá đó', () {
      final store = LaunchStore.fromJson(const {'locationOn': true, 'locationBackground': true});
      expect(store.locationOn, isTrue);
      expect(store.toJson(), isNot(contains('locationBackground')));
    });

    testWidgets('hiện mã màn và ghi chú', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: PlaceholderScreen(code: 'RD-60', title: 'Khám phá', note: 'Làm sau.'),
      ));
      expect(find.text('RD-60 · Khám phá'), findsOneWidget);
      expect(find.text(L10n.notBuilt), findsOneWidget);
      expect(find.text('Làm sau.'), findsOneWidget);
    });
  });

  group('AppSemanticColors', () {
    test('copyWith giữ giá trị cũ, lerp hai đầu bằng nhau', () {
      const a = AppSemanticColors.light;
      final b = a.copyWith(warning: const Color(0xFF123456));
      expect(b.warning, const Color(0xFF123456));
      expect(b.mapDay, a.mapDay);
      expect(a.lerp(null, 0.5), same(a));
      final mid = a.lerp(b, 0.5);
      expect(mid.mapDay, a.mapDay);
      expect(a.lerp(b, 1).mapDay, b.mapDay);
    });
  });

  group('Định dạng dùng chung', () {
    test('tiền, giờ, thời lượng, ngày', () {
      expect(money(1250000), '1.250.000 đ');
      expect(money(-500), '-500 đ');
      expect(clock(465), '07:45');
      expect(long(90), '1 giờ 30 phút');
      expect(long(45), '45 phút');
      expect(dateRange(DateTime(2026, 12, 1), DateTime(2026, 12, 3)), '1/12 – 3/12/2026');
      expect(dateRange(DateTime(2026, 12, 3), DateTime(2026, 12, 3)), '3/12/2026');
      expect(rangeDayMonth(DateTime(2026, 12, 25), DateTime(2026, 12, 27)), '25 – 27 thg 12');
      expect(weekdayShort(DateTime(2026, 12, 6)), 'CN');
      expect(weekdayShortSunFirst(DateTime(2026, 12, 6)), 'CN');
      expect(monthName(DateTime(2026, 12, 6)), 'thg 12');
      expect(dayMonthYear(DateTime(2026, 12, 6)), '6/12/2026');
      expect(cap(''), '');
      expect(cap('hà nội'), 'Hà nội');
      expect(bare('Đà Nẵng'), 'da nang');
    });
  });
}
