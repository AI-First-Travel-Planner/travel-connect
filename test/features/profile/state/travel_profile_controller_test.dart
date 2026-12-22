// TASK-014: controller hồ sơ du lịch (đọc, thử lại, lưu) và map sang `AppState.profile` cho RD-31 (FR-T014-5).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/profile/data/fake_travel_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/travel_preferences.dart';
import 'package:travel_connect/features/profile/state/travel_profile_controller.dart';

const _saved = TravelPreferences(
  age: 29,
  interests: {TravelInterest.food, TravelInterest.beach},
  style: TravelStyle.balanced,
  budgetVnd: 8000000,
  transport: TransportMode.motorbike,
);

ProviderContainer _container(FakeTravelProfileRepository repo) {
  final c = ProviderContainer(
    overrides: [travelProfileRepositoryProvider.overrideWithValue(repo)],
    retry: (_, _) => null,
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('đọc hồ sơ từ repository', () async {
    final repo = FakeTravelProfileRepository(profile: _saved);
    final c = _container(repo);
    final sub = c.listen(travelProfileControllerProvider, (_, _) {});
    addTearDown(sub.close);

    expect(await c.read(travelProfileControllerProvider.future), _saved);
    expect(repo.fetchCount, 1);
  });

  test('đọc lỗi thì state lỗi mang Failure; Thử lại đọc lại', () async {
    final repo = FakeTravelProfileRepository(profile: _saved)..fetchFailure = const OfflineFailure();
    final c = _container(repo);
    final sub = c.listen(travelProfileControllerProvider, (_, _) {});
    addTearDown(sub.close);

    await expectLater(c.read(travelProfileControllerProvider.future), throwsA(isA<OfflineFailure>()));

    repo.fetchFailure = null;
    c.read(travelProfileControllerProvider.notifier).retry();
    expect(await c.read(travelProfileControllerProvider.future), _saved);
    expect(repo.fetchCount, 2);
  });

  test('lưu thành công: state là hồ sơ máy chủ trả về', () async {
    final repo = FakeTravelProfileRepository();
    final c = _container(repo);
    final sub = c.listen(travelProfileControllerProvider, (_, _) {});
    addTearDown(sub.close);
    await c.read(travelProfileControllerProvider.future);

    final result = await c.read(travelProfileControllerProvider.notifier).save(_saved);

    expect((result as Ok<TravelPreferences>).value, _saved);
    expect(c.read(travelProfileControllerProvider).value, _saved);
    expect(repo.saved.single, _saved);
  });

  test('lưu lỗi: state giữ hồ sơ cũ, trả Failure', () async {
    final repo = FakeTravelProfileRepository()..saveFailure = const ServerFailure();
    final c = _container(repo);
    final sub = c.listen(travelProfileControllerProvider, (_, _) {});
    addTearDown(sub.close);
    await c.read(travelProfileControllerProvider.future);

    final result = await c.read(travelProfileControllerProvider.notifier).save(_saved);

    expect((result as Err).failure, isA<ServerFailure>());
    expect(c.read(travelProfileControllerProvider).value, TravelPreferences.empty);
  });

  group('TravelPreferences', () {
    test('chọn một phương tiện: chọn khác thì thay, chọn lại thì bỏ', () {
      var p = TravelPreferences.empty.toggleTransport(TransportMode.plane);
      expect(p.transport, TransportMode.plane);
      p = p.toggleTransport(TransportMode.motorbike);
      expect(p.transport, TransportMode.motorbike);
      p = p.toggleTransport(TransportMode.motorbike);
      expect(p.transport, isNull);
    });

    test('hai nhóm phương tiện đúng thứ tự chip, Ô tô cá nhân ở cả hai', () {
      expect(TransportMode.far,
          [TransportMode.plane, TransportMode.train, TransportMode.coach, TransportMode.privateCar]);
      expect(TransportMode.near,
          [TransportMode.walking, TransportMode.motorbike, TransportMode.taxiRideHailing, TransportMode.privateCar]);
    });

    test('so sánh theo nội dung, không theo đối tượng', () {
      expect(
        const TravelPreferences(interests: {TravelInterest.food}),
        TravelPreferences(interests: {TravelInterest.food}.toSet()),
      );
      expect(const TravelPreferences(age: 20) == const TravelPreferences(age: 21), isFalse);
    });

    test('map sang AppState.profile: chỉ số sở thích, phong cách; phương tiện vào đúng nhóm', () {
      final legacy = _saved.toLegacy();
      expect(legacy.likes, {0, 2});
      expect(legacy.style, 1);
      expect(legacy.money, 8000000);
      expect(legacy.age, 29);
      expect(legacy.far, isEmpty);
      expect(legacy.near, {1});

      final car = const TravelPreferences(transport: TransportMode.privateCar).toLegacy();
      expect(car.far, {3});
      expect(car.near, isEmpty);

      final plane = const TravelPreferences(transport: TransportMode.plane).toLegacy();
      expect(plane.far, {0});
      expect(TravelPreferences.empty.toLegacy().isEmpty, isTrue);
    });
  });
}
