// BUG-036: "Mở Khám phá" ở Đã lưu mở màn Khám phá thật; hai câu chữ phân biệt chuyến của mình với lịch trình đã lưu.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/saved/state/saved_controller.dart';
import 'package:travel_connect/features/explore/presentation/explore_screen.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';
import 'package:travel_connect/features/profile/presentation/saved_screen.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import '../support/fake_saved_repository.dart';
import '../support/profile_scope.dart' show legacyTripOverride;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  for (final tab in [L10n.savedPlaces, L10n.savedPosts, L10n.savedPlans, L10n.savedEvents]) {
    testWidgets('AC-1 · thẻ $tab trống: Mở Khám phá mở Khám phá, quay lại thì về Trang chủ', (tester) async {
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = const Size(400, 1600) * 3;
      addTearDown(tester.view.reset);
      final repo = MockCommunityRepository(latency: Duration.zero);
      final state = AppState();
      addTearDown(state.dispose);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          feedRepositoryProvider.overrideWithValue(repo),
          peopleRepositoryProvider.overrideWithValue(repo),
          commentRepositoryProvider.overrideWithValue(repo),
          safetyRepositoryProvider.overrideWithValue(repo),
          sharedTripRepositoryProvider.overrideWithValue(repo),
          communityNavigatorProvider.overrideWithValue(const AppCommunityNavigator()),
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
          savedRepositoryProvider.overrideWithValue(FakeSavedRepository()),
          legacyTripOverride,
        ],
        retry: (_, _) => null,
        child: AppScope(state: state, child: MaterialApp(theme: AppTheme.light(), home: const HomeScreen())),
      ));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(L10n.navMe));
      await _tap(tester, find.byIcon(Icons.bookmark_border));
      expect(find.byType(SavedScreen), findsOneWidget);
      await _tap(tester, find.text(tab));

      await _tap(tester, find.text(L10n.savedOpenExplore));
      expect(find.byType(ExploreScreen), findsOneWidget);
      expect(find.byType(SavedScreen, skipOffstage: false), findsNothing);
      expect(find.byType(MeScreen, skipOffstage: false), findsNothing);

      Navigator.of(tester.element(find.byType(ExploreScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  }

  test('AC-2, 3, 4 · chữ', () {
    expect(L10n.optionsSaved, 'Đã thêm vào Chuyến đi của tôi.');
    expect(L10n.savedEmptyPlanHint,
        'Lịch trình bạn lưu từ người khác sẽ nằm ở đây. Chuyến bạn tạo nằm ở Chuyến đi của tôi.');
    expect(L10n.homeTripSaved, 'Đã lưu lịch trình');
  });
}
