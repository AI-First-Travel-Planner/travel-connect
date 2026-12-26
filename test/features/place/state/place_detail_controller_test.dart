// TASK-114 · FR-T114-1, 2, §6.1, §6.6: provider chi tiết, nơi gần và luật giờ mở cửa hôm nay.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/features/place/domain/place_detail.dart';
import 'package:travel_connect/features/place/state/place_detail_controller.dart';

import '../../../support/fake_place_repository.dart';

ProviderContainer _container(FakePlaceRepository repo) {
  final container = ProviderContainer(
    overrides: [placeRepositoryProvider.overrideWithValue(repo)],
    retry: (_, _) => null,
  );
  addTearDown(container.dispose);
  return container;
}

PlaceOpeningHours _week({
  Map<int, bool> closed = const {},
  Map<int, List<PlacePeriod>> periods = const {},
  List<String> closedDates = const [],
}) => PlaceOpeningHours(
  isKnown: true,
  weekly: [
    for (var d = 1; d <= 7; d++)
      PlaceDayHours(
        dayOfWeek: d,
        isClosed: closed[d] ?? false,
        periods: periods[d] ?? const [PlacePeriod('08:00', '17:00')],
      ),
  ],
  closedDates: closedDates,
);

void main() {
  group('chi tiết và nơi gần', () {
    test('chi tiết đọc từ repository theo placeId', () async {
      final repo = FakePlaceRepository();
      final container = _container(repo);

      final detail = await container.read(placeDetailProvider('p1').future);

      expect(detail.place.name, 'Chùa Cầu');
      expect(repo.detailCalls, ['p1']);
    });

    test('chi tiết lỗi: provider báo lỗi đúng Failure', () async {
      final repo = FakePlaceRepository()..detailFailure = const OfflineFailure();
      final container = _container(repo);
      final sub = container.listen(placeDetailProvider('p1'), (_, _) {});
      addTearDown(sub.close);

      await expectLater(container.read(placeDetailProvider('p1').future), throwsA(isA<OfflineFailure>()));
    });

    test('§6.6 · nơi gần lỗi: thành danh sách rỗng, không báo lỗi', () async {
      final repo = FakePlaceRepository(
        nearbyByKind: {
          PlaceKind.dining: [nearby('q1', 300, kind: PlaceKind.dining)],
        },
      )..nearbyFailures[PlaceKind.attraction] = const ServerFailure();
      final container = _container(repo);

      final attractions = await container.read(placeNearbyProvider((placeId: 'p1', type: PlaceKind.attraction)).future);
      final dining = await container.read(placeNearbyProvider((placeId: 'p1', type: PlaceKind.dining)).future);

      expect(attractions, isEmpty);
      expect(dining.map((n) => n.place.id), ['q1']);
      expect(repo.nearbyCalls, [('p1', PlaceKind.attraction), ('p1', PlaceKind.dining)]);
    });

    test('đồng hồ mặc định trả giờ UTC', () {
      final container = _container(FakePlaceRepository());
      expect(container.read(placeUtcNowProvider)().isUtc, isTrue);
    });
  });

  group('§6.1 · giờ mở cửa hôm nay theo giờ Việt Nam', () {
    test('TC-T114-11 · 23:00 UTC Chủ nhật là thứ Hai giờ Việt Nam: lấy giờ thứ Hai', () {
      final hours = _week(closed: {1: true});

      expect(hours.today(DateTime.utc(2027, 1, 3, 23)), isA<TodayHoursClosed>());
    });

    test('cùng mốc đó, thứ Hai mở thì ra ca của thứ Hai, không phải Chủ nhật', () {
      final hours = _week(
        periods: {
          1: const [PlacePeriod('06:30', '10:00')],
          7: const [PlacePeriod('08:00', '17:00')],
        },
      );

      final today = hours.today(DateTime.utc(2027, 1, 3, 23));

      expect(today, isA<TodayHoursOpen>());
      expect((today as TodayHoursOpen).periods.single.open, '06:30');
    });

    test('TC-T114-11b · hôm nay nằm trong closedDates: đóng cửa dù thứ đó mở', () {
      final hours = _week(closedDates: const ['2027-01-04']);

      expect(hours.today(DateTime.utc(2027, 1, 4, 3)), isA<TodayHoursClosed>());
    });

    test('closedDates so theo ngày Việt Nam: 20:00 UTC ngày 3 là ngày 4 giờ Việt Nam', () {
      final hours = _week(closedDates: const ['2027-01-04']);

      expect(hours.today(DateTime.utc(2027, 1, 3, 20)), isA<TodayHoursClosed>());
      expect(hours.today(DateTime.utc(2027, 1, 3, 16)), isA<TodayHoursOpen>());
    });

    test('status unknown hoặc weekly null: chưa biết giờ', () {
      const unknown = PlaceOpeningHours(isKnown: false);
      const knownWithoutWeek = PlaceOpeningHours(isKnown: true);

      expect(unknown.today(DateTime.utc(2027, 1, 4, 3)), isA<TodayHoursUnknown>());
      expect(knownWithoutWeek.today(DateTime.utc(2027, 1, 4, 3)), isA<TodayHoursUnknown>());
    });

    test('không có mục cho hôm nay: chưa biết giờ, không đoán', () {
      const hours = PlaceOpeningHours(
        isKnown: true,
        weekly: [
          PlaceDayHours(dayOfWeek: 2, isClosed: false, periods: [PlacePeriod('08:00', '17:00')]),
        ],
      );

      expect(hours.today(DateTime.utc(2027, 1, 4, 3)), isA<TodayHoursUnknown>());
    });

    test('TC-T114-12 · nhiều ca giữ đúng thứ tự', () {
      final hours = _week(
        periods: {
          1: const [PlacePeriod('07:00', '11:00'), PlacePeriod('13:30', '17:00')],
        },
      );

      final today = hours.today(DateTime.utc(2027, 1, 4, 3)) as TodayHoursOpen;

      expect(today.periods.map((p) => '${p.open}-${p.close}'), ['07:00-11:00', '13:30-17:00']);
    });
  });
}
