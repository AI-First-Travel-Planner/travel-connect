// TASK-168 · TC-T168-1 đến 4, 12: thành phố đã tới suy ra từ chuyến công khai.
// TASK-189 · TC-T189-5: tính cả nơi check-in.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/people/state/person_controller.dart';

SharedTripPost _trip(String id, List<String> places) => SharedTripPost(SharedTripSummary(
      id: id,
      author: const AuthorRef(accountId: 'a1', displayName: 'Minh Anh'),
      destinationNames: places,
      dayCount: 3,
      activityCount: 9,
      publishedAt: DateTime(2026, 12, 12),
    ));

CheckinPost _checkin(String id, String? city) => CheckinPost(
      id: id,
      author: const AuthorRef(accountId: 'a1', displayName: 'Minh Anh'),
      place: PostPlace(placeId: 'p-$id', name: 'Nơi $id', destinationName: city),
      publishedAt: DateTime(2026, 12, 10),
    );

void main() {
  test('TC-T168-1, AC-T168-2: gộp trùng, giữ thứ tự bài', () {
    final cities = personVisitedCities([
      _trip('1', ['Đà Nẵng', 'Hội An']),
      _trip('2', ['Đà Nẵng']),
    ]);

    expect([for (final c in cities) c.name], ['Đà Nẵng', 'Hội An']);
  });

  test('TC-T168-2: tên máy chủ và tên danh mục là một thành phố', () {
    final city = personVisitedCities([
      _trip('1', ['TP.HCM']),
      _trip('2', ['Hồ Chí Minh']),
    ]).single;

    expect(city.name, 'TP.HCM');
    expect(city.photo, 'hcm');
    expect((city.lat, city.lng), (10.78, 106.7));
  });

  test('TC-T168-3: nơi chưa có toạ độ hoặc ngoài danh mục thì bỏ qua', () {
    expect(
        personVisitedCities([
          _trip('1', ['Phú Quốc', 'Nơi lạ'])
        ]),
        isEmpty);
  });

  // Sang cho đổi 31/12/2026 (TASK-189 §11 A1): trước đó bài check-in không tính.
  test('TC-T168-4: bài check-in cũng tính', () async {
    final page = await MockCommunityRepository(latency: Duration.zero).fetchCheckins('u-minh-anh')
        as Ok<CommunityPage<CheckinPost>>;

    expect(page.value.items, hasLength(2));
    expect([for (final c in personVisitedCities(page.value.items)) c.name], ['Đà Nẵng']);
  });

  test('TC-T189-5, AC-T189-3: chuyến và check-in cùng tính; nơi ngoài danh mục, chưa rõ thành phố thì bỏ', () {
    final cities = personVisitedCities([
      _trip('1', ['Hội An']),
      _checkin('2', 'Đà Nẵng'),
      _checkin('3', 'Nơi lạ'),
      _checkin('4', null),
    ]);

    expect([for (final c in cities) c.name], ['Hội An', 'Đà Nẵng']);
  });

  test('§6.4: "TP.HCM" của check-in và "Hồ Chí Minh" của chuyến là một', () {
    final cities = personVisitedCities([
      _checkin('1', 'TP.HCM'),
      _trip('2', ['Hồ Chí Minh']),
    ]);

    expect([for (final c in cities) c.name], ['TP.HCM']);
  });

  test('TC-T168-12: features/people không import features/profile', () {
    final offenders = Directory('lib/features/people')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => RegExp(r'''import\s+['"][^'"]*profile/''').hasMatch(f.readAsStringSync()))
        .map((f) => f.path);

    expect(offenders, isEmpty);
  });
}
