// Widget test Trang cá nhân (RD-36): đầu màn, hồ sơ, sửa hồ sơ, chọn ảnh đại
// diện, người theo dõi, bản đồ thành phố đã tới, ba tab, trạng thái rỗng, Đã lưu
// và lối vào từ tab Tài khoản của thanh điều hướng dưới.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/profile_scope.dart' show legacyTripOverride;
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/shell/app_bottom_nav.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/me_content.dart';
import 'package:travel_connect/core/models/me_profile.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/saved/state/saved_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';
import 'package:travel_connect/features/profile/presentation/saved_screen.dart';
import 'package:travel_connect/features/profile/presentation/sheets/followers_sheet.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/presentation/widgets/me_avatar.dart';
import 'package:travel_connect/features/profile/presentation/widgets/visited_map.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import 'support/fake_community_navigator.dart';
import 'support/fake_saved_repository.dart';

void _test(String description, Future<void> Function(WidgetTester, AppState) body) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(1200, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(_scope(AppScope(
      state: state,
      child: MaterialApp(theme: AppTheme.light(), home: const MeScreen()),
    )));
    await tester.pumpAndSettle();
    await body(tester, state);
  });
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

/// Hồ sơ đọc qua repository (TASK-016); bản giả trả hồ sơ mẫu Hoài An, @hoaian, 2 người theo dõi, 2 đang theo dõi.
/// Đã lưu đọc qua repository (TASK-148); bỏ trống [saved] thì danh sách rỗng.
Widget _scope(Widget child, {FakeSavedRepository? saved}) => ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        savedRepositoryProvider.overrideWithValue(saved ?? FakeSavedRepository()),
        ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
        legacyTripOverride,
      ],
      retry: (_, _) => null,
      child: child,
    );

/// Tấm người theo dõi chưa mở từ hai nút số (TASK-016 Q2): dựng thẳng tấm trên Trang cá nhân.
Future<void> _openFollowers(WidgetTester tester, AppState state, {required bool following}) async {
  showAppSheet<void>(
    context: tester.element(find.byType(MeScreen)),
    child: AnimatedBuilder(
      animation: state,
      builder: (_, _) => FollowersSheet(following: following, profile: state.me, onToggle: state.toggleFollow),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _inSheet(Finder matching) => find.descendant(of: find.byType(BottomSheet), matching: matching);

/// Chờ snackbar tự tắt để không che phần tử bên dưới.
Future<void> _waitSnack(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  _test('đầu màn: tên, tên người dùng, số người theo dõi, lối Đã lưu và Cài đặt', (tester, _) async {
    expect(find.text('Hoài An'), findsOneWidget);
    expect(find.text('@hoaian'), findsOneWidget);
    expect(find.text(L10n.meAddBio), findsOneWidget);
    expect(find.text('2 ${L10n.meFollowersUnit}'), findsOneWidget);
    expect(find.text('2 ${L10n.meFollowingUnit}'), findsOneWidget);
    expect(find.text(L10n.meEdit), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
  });

  _test('ba tab và trạng thái rỗng, tab chuyến đi có nút lên lịch', (tester, _) async {
    expect(find.text(L10n.meTabAll), findsOneWidget);
    expect(find.text(L10n.meEmptyAllTitle), findsOneWidget);
    expect(find.text(L10n.meEmptyAllBody), findsOneWidget);

    await _tap(tester, find.text(L10n.meTabCheckin).first);
    expect(find.text(L10n.meEmptyCheckinTitle), findsOneWidget);
    expect(find.widgetWithText(AppButton, L10n.meCheckin), findsOneWidget);

    await _tap(tester, find.text(L10n.meTabTrips).first);
    expect(find.text(L10n.meEmptyTripsTitle), findsOneWidget);
    expect(find.text(L10n.homePlan), findsOneWidget);
  });

  _test('sửa hồ sơ trên máy nhỏ: không tràn bố cục khi mở tấm', (tester, _) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    await tester.pumpAndSettle();
    await _tap(tester, find.text(L10n.meEdit));
    expect(tester.takeException(), isNull);
    expect(_inSheet(find.text(L10n.meEditTitle)), findsOneWidget);
    await tester.drag(_inSheet(find.byType(SingleChildScrollView)).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_inSheet(find.widgetWithText(AppButton, L10n.save)), findsOneWidget);
  });

  _test('sửa hồ sơ: lưu tắt khi tên trống, báo tên người dùng sai, lưu thì cập nhật', (tester, state) async {
    await _tap(tester, find.text(L10n.meEdit));
    expect(_inSheet(find.text(L10n.meEditTitle)), findsOneWidget);

    AppButton save() => tester.widget<AppButton>(_inSheet(find.widgetWithText(AppButton, L10n.save)));
    expect(save().onPressed, isNotNull);

    await tester.enterText(_inSheet(find.byType(TextField)).first, '  ');
    await tester.pumpAndSettle();
    expect(save().onPressed, isNull);

    await tester.enterText(_inSheet(find.byType(TextField)).first, 'An');
    final username = _inSheet(find.byType(TextField)).at(1);
    await tester.enterText(username, 'a');
    await tester.pumpAndSettle();
    expect(find.text(L10n.meUsernameShort), findsOneWidget);
    expect(save().onPressed, isNull);

    await tester.enterText(username, 'minh anh');
    await tester.pumpAndSettle();
    expect(find.text(L10n.meUsernameChars), findsOneWidget);

    await tester.enterText(username, 'minhanh');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text(L10n.meUsernameTaken), findsOneWidget);

    await tester.enterText(username, 'hoaibao');
    await tester.pumpAndSettle();
    expect(find.text(L10n.meUsernameTip), findsOneWidget);

    await tester.enterText(_inSheet(find.byType(TextField)).at(2), 'Thích biển và cà phê');
    await tester.pumpAndSettle();

    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.save)));
    expect(find.text(L10n.meProfileSaved), findsOneWidget);
    expect(find.text('An'), findsOneWidget);
    expect(find.text('@hoaibao'), findsOneWidget);
    expect(find.text('Thích biển và cà phê'), findsOneWidget);
    await _waitSnack(tester);
  });

  _test('chọn ảnh đại diện: đổi ảnh rồi hoàn tác được', (tester, state) async {
    Finder choice(String label) =>
        _inSheet(find.byWidgetPredicate((w) => w is PhotoChoice && w.label == label));
    await _tap(tester, find.descendant(of: find.byType(MeAvatar), matching: find.byIcon(Icons.photo_camera_outlined)).first);
    expect(_inSheet(find.text(L10n.mePhotoTitle)), findsOneWidget);
    expect(choice(L10n.mePhotoDefault), findsOneWidget);

    await _tap(tester, choice(L10n.mePhotoN(1)));
    expect(state.me.photo, 'danang');
    expect(find.text(L10n.mePhotoChanged), findsOneWidget);

    await _tap(tester, find.text(L10n.meUndo));
    expect(state.me.photo, isNull);
    await _waitSnack(tester);

    await _tap(tester, find.descendant(of: find.byType(MeAvatar), matching: find.byIcon(Icons.photo_camera_outlined)).first);
    await _tap(tester, choice(L10n.mePhotoDefault));
    expect(state.me.photo, isNull);
  });

  _test('người theo dõi: theo dõi lại và bỏ theo dõi', (tester, state) async {
    await _openFollowers(tester, state, following: false);
    expect(_inSheet(find.text(L10n.meFollowersTitle)), findsOneWidget);
    await _tap(tester, find.widgetWithText(AppButton, L10n.meFollowAgain).first);
    expect(state.me.following, contains('Minh Anh'));

    await _tap(tester, find.widgetWithText(AppButton, L10n.meFollowingLabel).first);
    expect(state.me.following, isNot(contains('Minh Anh')));

    await _tap(tester, find.byIcon(Icons.close));
    await _openFollowers(tester, state, following: true);
    expect(_inSheet(find.text(L10n.meFollowingTitle)), findsWidgets);
    expect(_inSheet(find.text('Minh Anh')), findsNothing);
    await _tap(tester, find.byIcon(Icons.close));
  });

  _test('người theo dõi: nút trong tấm đổi nhãn ngay sau khi theo dõi', (tester, state) async {
    await _openFollowers(tester, state, following: false);
    expect(_inSheet(find.widgetWithText(AppButton, L10n.meFollowAgain)), findsOneWidget);
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.meFollowAgain)));
    expect(state.me.following, contains('Quốc Huy'));
    expect(_inSheet(find.widgetWithText(AppButton, L10n.meFollowingLabel)), findsNWidgets(2));
    await _tap(tester, find.byIcon(Icons.close));
  });

  _test('danh sách trống: bấm check-in đóng màn về Trang chủ', (tester, _) async {
    await _tap(tester, find.widgetWithText(AppButton, L10n.meCheckin));
    // MeScreen đứng một mình nên pop không còn màn nào; không được ném lỗi.
    expect(tester.takeException(), isNull);
  });

  _test('có chuyến: tab chuyến đi liệt kê chuyến, mở xem nhanh', (tester, state) async {
    state.addTrip(TripDraft(
      destinations: const [Destination(name: 'Hội An', province: 'Đà Nẵng')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 22),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Đã tới 1 thành phố'), findsOneWidget);
    expect(find.byType(VisitedMap), findsOneWidget);

    await _tap(tester, find.text('${L10n.meTabTrips} 1'));
    expect(find.text('Hội An'), findsOneWidget);
    await _tap(tester, find.text('Hội An'));
    expect(find.byType(AppBar), findsOneWidget);
  });

  _test('chạm ghim thành phố mở tấm thành phố', (tester, state) async {
    state.addTrip(TripDraft(
      destinations: const [Destination(name: 'Huế', province: 'Huế')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 22),
    ));
    await tester.pumpAndSettle();
    await _tap(tester, find.byType(VisitedMap));
    await _tap(tester, find.bySemanticsLabel('Huế'));
    expect(_inSheet(find.text('Huế')), findsOneWidget);
    expect(_inSheet(find.text(L10n.meTripsInCity(1))), findsOneWidget);
    expect(_inSheet(find.text(L10n.meTripCity('Huế'))), findsOneWidget);
    await _tap(tester, find.byIcon(Icons.close));
  });

  _test('tấm thành phố: chạm chuyến trong thành phố mở chi tiết lịch trình', (tester, state) async {
    state.addTrip(TripDraft(
      destinations: const [Destination(name: 'Huế', province: 'Huế')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 22),
    ));
    await tester.pumpAndSettle();
    await _tap(tester, find.byType(VisitedMap));
    await _tap(tester, find.bySemanticsLabel('Huế'));
    await _tap(tester, _inSheet(find.text(L10n.meTripCity('Huế'))));
    expect(find.byType(AppBar), findsOneWidget);
  });

  _test('tấm riêng tư: đổi chuyến sang chỉ link rồi công khai', (tester, state) async {
    state.addTrip(TripDraft(
      destinations: const [Destination(name: 'Huế', province: 'Huế')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 22),
    ));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('${L10n.meTabTrips} 1'));
    await _tap(tester, find.byIcon(Icons.lock_outline));
    expect(_inSheet(find.text(L10n.mePrivate)), findsOneWidget);
    await _tap(tester, _inSheet(find.text(L10n.meLinkOnly)));
    expect(state.trips.last.see, TripPrivacy.link);
    await _tap(tester, find.byIcon(Icons.link));
    await _tap(tester, _inSheet(find.text(L10n.mePublic)));
    expect(state.trips.last.see, TripPrivacy.all);
  });

  _test('có check-in: thẻ bài hiện ở tab Check-in và Tất cả, thích và lưu được', (tester, state) async {
    state.checkins.add(Checkin(
      id: 'c1',
      place: 'Cà phê Muối',
      at: DateTime(2026, 12, 1),
      city: 'Huế',
      text: 'Ngon',
      rating: 4.5,
      km: 3,
    ));
    // Danh sách là List thường: phát một thay đổi để màn dựng lại.
    state.toggleFollow('Người thử');
    await tester.pumpAndSettle();
    expect(find.text('${L10n.meTabCheckin} 1'), findsOneWidget);
    expect(find.text('Cà phê Muối'), findsOneWidget);

    await _tap(tester, find.text('${L10n.meTabCheckin} 1'));
    expect(find.text('Cà phê Muối'), findsOneWidget);

    await _tap(tester, find.byIcon(Icons.favorite_border).first);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    await _tap(tester, find.byIcon(Icons.bookmark_border).first);
    expect(find.byIcon(Icons.bookmark), findsOneWidget);
  });

  testWidgets('TASK-148 · nút Đã lưu ở đầu màn mở màn Đã lưu đọc máy chủ', (tester) async {
    tester.view.physicalSize = const Size(1200, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    final repo = FakeSavedRepository(places: [savedPlace('p1', note: 'Ngắm bình minh')]);
    await tester.pumpWidget(_scope(
      AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MeScreen(),
        ),
      ),
      saved: repo,
    ));
    await tester.pumpAndSettle();

    await _tap(tester, find.byIcon(Icons.bookmark_border));
    expect(find.byType(SavedScreen), findsOneWidget);
    expect(find.text('${L10n.savedPlaces} 1'), findsOneWidget);
    expect(find.text('Bãi biển Mỹ Khê'), findsOneWidget);
    expect(find.text('Ngắm bình minh'), findsOneWidget);
    expect(repo.calls, contains('places:0'));
  });

  _test('bản đồ lớn: phóng to, thu nhỏ, quay lại', (tester, state) async {
    state.addTrip(TripDraft(
      destinations: const [Destination(name: 'Huế', province: 'Huế')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 22),
    ));
    await tester.pumpAndSettle();
    await _tap(tester, find.byIcon(Icons.open_in_full));
    expect(find.text('Đã tới 1 thành phố'), findsOneWidget);

    await _tap(tester, find.byIcon(Icons.add));
    await _tap(tester, find.byIcon(Icons.remove));
    await _tap(tester, find.byIcon(Icons.arrow_back));
    expect(find.byType(MeScreen), findsOneWidget);
  });

  _test('Đã lưu: bốn tab, trạng thái rỗng, nút Mở Khám phá gọi mở Khám phá', (tester, _) async {
    await _tap(tester, find.byIcon(Icons.bookmark_border));
    expect(find.text(L10n.savedTitle), findsOneWidget);
    expect(find.text(L10n.savedEmptyPlace), findsOneWidget);

    await _tap(tester, find.text(L10n.savedPosts));
    expect(find.text(L10n.savedEmptyPost), findsOneWidget);
    await _tap(tester, find.text(L10n.savedPlans));
    expect(find.text(L10n.savedEmptyPlan), findsOneWidget);
    await _tap(tester, find.text(L10n.savedEvents));
    expect(find.text(L10n.savedEmptyEvent), findsOneWidget);
    await _tap(tester, find.text(L10n.savedOpenExplore));
    final navigator = ProviderScope.containerOf(tester.element(find.byType(SavedScreen))).read(communityNavigatorProvider);
    expect((navigator as FakeCommunityNavigator).calls, ['explore']);
  });

  _test('Ví báo màn chưa xây, Cài đặt mở màn Cài đặt', (tester, _) async {
    await _tap(tester, find.byIcon(Icons.account_balance_wallet_outlined));
    expect(find.text(L10n.meNotBuilt), findsOneWidget);
    await _waitSnack(tester);
    await _tap(tester, find.byIcon(Icons.settings_outlined));
    expect(find.text(L10n.settingsTitle), findsOneWidget);
  });

  _test('tab Tài khoản ở thanh dưới mở Trang cá nhân', (tester, _) async {
    tester.view.physicalSize = const Size(1200, 2400);
    await tester.pumpWidget(_scope(AppScope(
      state: AppState(),
      child: MaterialApp(theme: AppTheme.light(), home: const HomeScreen()),
    )));
    await tester.pumpAndSettle();
    await _tap(tester, find.text(L10n.navMe));
    expect(find.byType(MeScreen), findsOneWidget);
    expect(find.text('Hoài An'), findsOneWidget);
  });

  testWidgets('cỡ máy nhỏ và chữ 130%: không tràn bố cục', (tester) async {
    tester.view.devicePixelRatio = 3;
    for (final size in [const Size(360, 800), const Size(393, 852), const Size(400, 650), const Size(430, 932)]) {
      tester.view.physicalSize = size * 3;
      final state = AppState();
      state.checkins.add(Checkin(id: 'c1', place: 'Cà phê Muối', at: DateTime(2026, 12, 1), city: 'Huế'));
      await tester.pumpWidget(_scope(AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: const MeScreen(),
        ),
      )));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Trang cá nhân ở $size');
      state.dispose();
    }
  });

  test('tên người dùng: chỉ nhận chữ không dấu, số, gạch dưới; đủ 3 ký tự', () {
    expect(MeProfile.validUsername('hoaian'), isTrue);
    expect(MeProfile.validUsername('an_2'), isTrue);
    expect(MeProfile.validUsername('an'), isFalse);
    expect(MeProfile.validUsername('hoài an'), isFalse);
  });

  test('nick: bỏ link, giữ tên tài khoản', () {
    expect(MeProfile.nick('https://instagram.com/hoaian?x=1'), 'hoaian');
    expect(MeProfile.nick('  @hoaian/  '), 'hoaian');
    expect(MeProfile.nick('facebook.com/hoaian#top'), 'hoaian');
  });
  _test('BUG-023: bàn phím mở thì thanh điều hướng vẫn ở đáy màn, không trồi lên', (tester, _) async {
    final screenBottom = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(tester.getRect(find.byType(AppBottomNav)).bottom, screenBottom);

    // Bàn phím cao 300dp.
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byType(AppBottomNav)).bottom, screenBottom);
  });
}
