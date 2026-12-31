// Widget test Cài đặt (RD-39): khung chính a, dòng "Sắp có", giao diện
// tối d, loại thông báo e, dùng khi mất mạng f/g/h/i/k, chưa xác minh email l,
// đăng xuất o/p, cùng lối vào Hồ sơ du lịch và các
// màn Quyền riêng tư, Người đã chặn; Xoá tài khoản đi qua Quyền riêng tư.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/account_scope.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_persistence.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/app/offline_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart' show TripRole;
import 'package:travel_connect/core/shared/trip_members/domain/trip_members.dart';
import 'package:travel_connect/core/shared/trip_members/state/trip_members_providers.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/notifications/presentation/notifications_screen.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/data/fake_travel_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';
import 'package:travel_connect/features/profile/domain/notification_settings.dart';
import 'package:travel_connect/features/profile/presentation/account_delete_screen.dart';
import 'package:travel_connect/features/profile/presentation/blocked_people_screen.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';
import 'package:travel_connect/features/profile/presentation/offline_screen.dart';
import 'package:travel_connect/features/profile/presentation/profile_screen.dart';
import 'package:travel_connect/features/profile/presentation/privacy_screen.dart';
import 'package:travel_connect/features/profile/presentation/settings_screen.dart';
import 'package:travel_connect/features/profile/state/blocked_people_controller.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/state/notification_settings_controller.dart';
import 'package:travel_connect/features/profile/state/travel_profile_controller.dart';

import 'support/auth_mocks.dart';
import 'support/fake_blocked_people_repository.dart';
import 'support/fake_community_navigator.dart';
import 'support/fake_location_service.dart';
import 'support/fake_notification_repository.dart';
import 'support/fake_notification_settings_repository.dart';
import 'support/fake_trip_members_repository.dart';
import 'support/profile_scope.dart' show legacyTripOverride;

class _Host extends StatefulWidget {
  const _Host({required this.store, required this.state, required this.home});

  final LaunchStore store;
  final AppState state;
  final Widget home;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      child: LaunchScope(
        store: widget.store,
        onChanged: () => setState(() {}),
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: widget.store.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: widget.home,
        ),
      ),
    );
  }
}

void _test(
  String description,
  Future<void> Function(WidgetTester, AppState, LaunchStore) body, {
  LaunchStore? launch,
  FakeNotificationSettingsRepository? push,
}) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    final store = launch ?? LaunchStore(email: 'hoaian@example.com', verified: true);
    await tester.pumpWidget(_withProfile(_Host(store: store, state: state, home: const SettingsScreen()), push: push));
    await tester.pumpAndSettle();
    await body(tester, state, store);
  });
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

/// Dòng "Dùng khi mất mạng" ở Cài đặt đang ghi "Sắp có" nên không mở được: test màn con tự mở màn.
Future<void> _openOffline(WidgetTester tester) async {
  tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .push(MaterialPageRoute<void>(builder: (_) => const OfflineScreen()));
  await tester.pumpAndSettle();
}

Trip _trip(AppState state, String city) {
  final soon = DateTime.now().add(const Duration(days: 7));
  final start = DateTime(soon.year, soon.month, soon.day);
  return state.addTrip(TripDraft(
    destinations: [Destination(name: city, province: city)],
    start: start,
    end: start.add(const Duration(days: 2)),
  ));
}

const _invite = MyTripInvitation(
  id: 'i1',
  tripTitle: 'Đà Nẵng · Hội An',
  startDate: '2027-02-01',
  endDate: '2027-02-03',
  inviter: minhRef,
  role: TripRole.viewer,
);

/// Trang cá nhân (TASK-016) và Hồ sơ du lịch (TASK-014) đọc qua Riverpod: app trong test cần `ProviderScope`
/// với repository giả.
Widget _withProfile(Widget app, {FakeNotificationSettingsRepository? push}) => ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        blockedPeopleRepositoryProvider.overrideWithValue(FakeBlockedPeopleRepository()),
        notificationSettingsRepositoryProvider.overrideWithValue(push ?? FakeNotificationSettingsRepository()),
        travelProfileRepositoryProvider.overrideWithValue(FakeTravelProfileRepository()),
        locationServiceProvider.overrideWith(FakeLocationService.new),
        legacyTripOverride,
        notificationRepositoryProvider.overrideWithValue(FakeNotificationRepository()),
        communityNavigatorProvider.overrideWithValue(FakeCommunityNavigator()),
        tripMembersRepositoryProvider.overrideWithValue(FakeTripMembersRepository(invitations: const [_invite])),
      ],
      retry: (_, _) => null,
      child: app,
    );

void main() {
  setUp(AppColors.reset);

  _test('a: đủ nhóm và hàng, tài khoản đã xác minh', (tester, _, _) async {
    expect(find.text(L10n.settingsTitle), findsOneWidget);
    expect(find.text('Hoài An'), findsOneWidget);
    expect(find.text('hoaian@example.com'), findsOneWidget);
    expect(find.text(L10n.settingsVerified), findsOneWidget);
    for (final text in [
      L10n.settingsTravelProfile,
      L10n.settingsDark,
      L10n.settingsNotifications,
      L10n.settingsReplayGuide,
      L10n.settingsPrivacy,
      L10n.settingsBlockedPeople,
      L10n.settingsSignOut,
      L10n.settingsPrivacyPolicy,
      L10n.settingsTerms,
      L10n.settingsVersion,
    ]) {
      await tester.scrollUntilVisible(find.text(text), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text(L10n.settingsVerifyBanner), findsNothing);
  });

  // TASK-018 TC-03 (2), Type B Sang chốt 21/12: dải nhắc đọc GET /me, nút gọi resendVerificationEmail thật.
  testWidgets('l: chưa xác minh email hiện dải nhắc và nút gửi lại', (tester) async {
    final repo = MockAuthRepository();
    when(() => repo.fetchAccount(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => Ok(testAccount(email: 'moi@example.com')));
    when(() => repo.resendVerificationEmail(idempotencyKey: any(named: 'idempotencyKey')))
        .thenAnswer((_) async => Ok(DateTime.utc(2026, 12, 21, 3)));
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_withProfile(TravelConnectApp(
      authRepository: repo,
      launch: LaunchStore(onboarded: true, signedIn: true, email: 'moi@example.com'),
    )));
    await tester.pumpAndSettle();
    await tester.tap(find.text(L10n.navMe));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text(L10n.settingsVerifyBanner), findsOneWidget);
    await _tap(tester, find.widgetWithText(AppButton, L10n.settingsResendEmail));
    verify(() => repo.resendVerificationEmail(idempotencyKey: any(named: 'idempotencyKey'))).called(1);
    expect(find.text('Đã gửi lại email xác minh tới moi@example.com.'), findsOneWidget);
    expect(find.text(L10n.settingsVerifyBanner), findsOneWidget);
  });

  group('TASK-018 TC-03 (1): dải nhắc và thẻ tài khoản đọc AccountScope', () {
    Future<void> pumpScoped(
      WidgetTester tester, {
      required AuthAccount? account,
      bool busy = false,
      void Function(BuildContext)? resend,
      LaunchStore? launch,
    }) async {
      tester.view.physicalSize = const Size(1200, 4000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final state = AppState();
      addTearDown(state.dispose);
      await tester.pumpWidget(_withProfile(_Host(
        store: launch ?? LaunchStore(email: 'hoaian@example.com'),
        state: state,
        home: AccountScope(account: account, busy: busy, resend: resend ?? (_) {}, child: const SettingsScreen()),
      )));
      // Nút busy có vòng xoay chạy mãi, pumpAndSettle không dừng được.
      if (busy) {
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      } else {
        await tester.pumpAndSettle();
      }
    }

    testWidgets('unverified có dải nhắc, bấm nút gọi resend của scope đúng 1 lần', (tester) async {
      var calls = 0;
      await pumpScoped(tester, account: testAccount(), resend: (_) => calls++);

      expect(find.text(L10n.settingsVerifyBanner), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, L10n.settingsResendEmail));
      expect(calls, 1);
      expect(find.textContaining(L10n.authEmailSent), findsNothing);
    });

    final hidden = <String, AuthAccount?>{
      'verified': testAccount(verification: EmailVerificationStatus.verified),
      'not_required': testAccount(verification: EmailVerificationStatus.notRequired),
      'unknown': testAccount(verification: EmailVerificationStatus.unknown),
      'chỉ Google': testAccount(methods: const [SignInMethod.google]),
      'chưa có account': null,
    };
    for (final entry in hidden.entries) {
      testWidgets('không có dải nhắc khi ${entry.key}', (tester) async {
        await pumpScoped(tester, account: entry.value);
        expect(find.text(L10n.settingsVerifyBanner), findsNothing);
      });
    }

    testWidgets('busy thì nút gửi lại tắt', (tester) async {
      var calls = 0;
      await pumpScoped(tester, account: testAccount(), busy: true, resend: (_) => calls++);

      final button = find.widgetWithText(AppButton, L10n.settingsResendEmail);
      expect(tester.widget<AppButton>(button).busy, isTrue);
      await tester.ensureVisible(button);
      await tester.tap(button, warnIfMissed: false);
      await tester.pump();
      expect(calls, 0);
    });

    testWidgets('LaunchStore chưa xác minh mà chưa có account thì không có dải nhắc', (tester) async {
      await pumpScoped(tester, account: null, launch: LaunchStore(email: 'moi@example.com'));
      expect(find.text(L10n.settingsVerifyBanner), findsNothing);
    });

    testWidgets('thẻ tài khoản: account verified thắng LaunchStore(verified: false)', (tester) async {
      await pumpScoped(
        tester,
        account: testAccount(verification: EmailVerificationStatus.verified),
        launch: LaunchStore(email: 'hoaian@example.com', verified: false),
      );
      expect(find.text(L10n.settingsVerified), findsOneWidget);
    });

    testWidgets('thẻ tài khoản: account not_required cũng là đã xác minh', (tester) async {
      await pumpScoped(
        tester,
        account: testAccount(verification: EmailVerificationStatus.notRequired),
        launch: LaunchStore(email: 'hoaian@example.com', verified: false),
      );
      expect(find.text(L10n.settingsVerified), findsOneWidget);
    });

    testWidgets('thẻ tài khoản: account có google thắng LaunchStore(google: false)', (tester) async {
      await pumpScoped(
        tester,
        account: testAccount(methods: const [SignInMethod.google], verification: EmailVerificationStatus.notRequired),
        launch: LaunchStore(email: 'hoaian@example.com', google: false),
      );
      expect(find.text(L10n.settingsLoginGoogle), findsOneWidget);
    });
  });

  _test('thẻ tài khoản không có AccountScope thì đọc LaunchStore như cũ', (tester, _, _) async {
    expect(find.text(L10n.settingsLoginGoogle), findsOneWidget);
    expect(find.text(L10n.settingsVerified), findsOneWidget);
    expect(find.text(L10n.settingsVerifyBanner), findsNothing);
  }, launch: LaunchStore(email: 'hoaian@example.com', google: true, verified: true));

  Finder rowOf(String title) => find.ancestor(of: find.text(title), matching: find.byType(InkWell)).first;

  // Sang chốt 31/12: dòng chưa có thì hiện "Sắp có" thay vì ẩn hay bấm được mà không có tác dụng.
  const soonRows = [
    'Tiền tệ',
    'Tự động dịch bài viết',
    'Dùng khi mất mạng',
    'Đóng góp địa điểm',
    'Góp ý và báo lỗi',
  ];

  _test('dòng chưa có hiện mờ kèm "Sắp có", chạm không mở gì', (tester, _, store) async {
    expect(find.text('Sắp có'), findsNWidgets(soonRows.length));
    for (final title in soonRows) {
      final row = rowOf(title);
      expect(find.descendant(of: row, matching: find.text('Sắp có')), findsOneWidget, reason: title);
      expect(find.descendant(of: row, matching: find.byIcon(Icons.chevron_right)), findsNothing, reason: title);
      expect(find.descendant(of: row, matching: find.byType(Switch)), findsNothing, reason: title);
      expect(tester.widget<Text>(find.text(title)).style?.color, AppColors.textMuted, reason: title);
      await _tap(tester, row);
      expect(find.byType(SettingsScreen), findsOneWidget, reason: title);
      expect(find.byType(SnackBar), findsNothing, reason: title);
    }
    expect(store.currency, 'VND');
    expect(store.autoTranslate, isFalse);
    expect(store.offline.on, isFalse);
  });

  _test('trình đọc màn hình đọc dòng chưa có là nút đang tắt', (tester, _, _) async {
    final semantics = tester.ensureSemantics();
    for (final title in soonRows) {
      expect(
        tester.getSemantics(find.bySemanticsLabel('$title, Sắp có')),
        isSemantics(label: '$title, Sắp có', isButton: true, hasEnabledState: true, isEnabled: false, hasTapAction: false),
        reason: title,
      );
    }
    semantics.dispose();
  });

  _test('dòng dùng được đứng trước mọi dòng "Sắp có"', (tester, _, _) async {
    double y(String text) => tester.getTopLeft(find.text(text)).dy;
    final firstSoon = soonRows.map(y).reduce((a, b) => a < b ? a : b);
    for (final title in [
      'Hồ sơ du lịch',
      'Thông báo',
      'Lời mời và yêu cầu',
      'Giao diện tối',
      'Quyền riêng tư',
      'Người đã chặn',
      'Xem lại hướng dẫn',
    ]) {
      expect(y(title), lessThan(firstSoon), reason: title);
    }
  });

  // TASK-037: thẻ Lời mời, Yêu cầu của RD-05 đã nối staging.
  _test('"Lời mời và yêu cầu" mở thẳng thẻ Lời mời, quay lại về Cài đặt', (tester, _, _) async {
    await _tap(tester, find.text('Lời mời và yêu cầu'));
    expect(tester.widget<NotificationsScreen>(find.byType(NotificationsScreen)).initialTab, NotificationsTab.invites);
    expect(find.text('Minh Anh mời bạn đi cùng'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  // AC-TK-11.3 (Sang chốt 15/12): giao diện chỉ có tiếng Việt.
  _test('không có mục Ngôn ngữ', (tester, _, _) async {
    expect(find.text('Ngôn ngữ'), findsNothing);
    expect(find.text('Tiếng Việt'), findsNothing);
  });

  // Sang chốt 31/12: "gọn lại", "giống Zalo".
  _test('danh sách phẳng kiểu Zalo: hàng tràn hai mép, cao 48dp, icon màu chính', (tester, _, _) async {
    final width = tester.getSize(find.byType(SettingsScreen)).width;
    for (final title in ['Hồ sơ du lịch', 'Thông báo', 'Giao diện tối', 'Quyền riêng tư', ...soonRows]) {
      expect(tester.getSize(rowOf(title)).width, width, reason: title);
    }
    // Tên ngắn: phông của test rộng hơn phông thật nên tên dài xuống dòng.
    for (final title in ['Thông báo', 'Giao diện tối', 'Tiền tệ']) {
      expect(tester.getSize(rowOf(title)).height, 48, reason: title);
    }
    for (final icon in [Icons.dark_mode_outlined, Icons.notifications_none, Icons.lock_outline]) {
      expect(tester.widget<Icon>(find.byIcon(icon)).color, AppColors.primary, reason: '$icon');
    }
  });

  _test('thanh trên: sáng thì nền xanh, tối thì nền thẻ', (tester, _, _) async {
    Color? header() => tester
        .widget<ColoredBox>(find.ancestor(of: find.text('Cài đặt'), matching: find.byType(ColoredBox)).first)
        .color;
    expect(header(), AppColorPalette.light.primary);
    await _tap(tester, find.text('Giao diện tối'));
    expect(header(), isNot(AppColorPalette.dark.primary));
  });

  _test('vùng bấm: bấm nhãn hàng công tắc là đổi trạng thái', (tester, _, store) async {
    await _tap(tester, find.text(L10n.settingsDark));
    expect(store.darkMode, isTrue);
  });

  // TASK-102, Type B Sang duyệt 25/12: loại thông báo lưu trên máy chủ, không còn ở `LaunchStore`.
  final pushByLabel = FakeNotificationSettingsRepository();
  _test('vùng bấm: màn Loại thông báo bấm nhãn hàng là tắt', (tester, _, _) async {
    await _tap(tester, find.text(L10n.settingsNotifications));
    await _tap(tester, find.text(L10n.settingsPushTrip));
    expect(pushByLabel.updates, [(NotificationKind.tripChanges, false)]);
  }, push: pushByLabel);

  _test('đổi giao diện tối thì theme của app đổi thật', (tester, _, _) async {
    expect(Theme.of(tester.element(find.text(L10n.settingsTitle))).brightness, Brightness.light);
    await _tap(tester, find.text(L10n.settingsDark));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.text(L10n.settingsTitle))).brightness, Brightness.dark);
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('giao diện tối giữ sau khi khởi động lại', (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final persistence = await LaunchPersistence.memory();
    await persistence.save(LaunchStore(onboarded: true, signedIn: true, email: 'hoaian@example.com', verified: true));
    // Mở app đã đăng nhập thì app hỏi GET /account/me để xác nhận phiên (BUG-009).
    final authRepo = MockAuthRepository();
    when(() => authRepo.fetchAccount()).thenAnswer((_) async => Ok(testAccount()));
    await tester.pumpWidget(_withProfile(TravelConnectApp(authRepository: authRepo, persistence: persistence)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(L10n.navMe));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(L10n.settingsDark), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text(L10n.settingsDark));
    await tester.pumpAndSettle();
    expect((await persistence.load()).darkMode, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    // Mở app đã đăng nhập thì app hỏi GET /account/me để xác nhận phiên (BUG-009).
    final repo = MockAuthRepository();
    when(() => repo.fetchAccount()).thenAnswer((_) async => Ok(testAccount()));
    await tester.pumpWidget(_withProfile(TravelConnectApp(authRepository: repo, persistence: persistence)));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.byType(Scaffold).first)).brightness, Brightness.dark);
  });

  _test('d: bật giao diện tối lưu vào store', (tester, _, store) async {
    expect(store.darkMode, isFalse);
    await _tap(tester, find.descendant(of: find.byKey(const ValueKey('setting-dark')), matching: find.byType(Switch)));
    expect(store.darkMode, isTrue);
  });

  final pushBySwitch = FakeNotificationSettingsRepository();
  _test('e: tắt một loại thông báo', (tester, _, _) async {
    await _tap(tester, find.text(L10n.settingsNotifications));
    expect(find.text(L10n.settingsPushTrip), findsOneWidget);
    await _tap(tester, find.byType(Switch).first);
    expect(pushBySwitch.updates, [(NotificationKind.tripChanges, false)]);
  }, push: pushBySwitch);

  _test('Quyền riêng tư, Người đã chặn mở đúng màn', (tester, _, _) async {
    for (final (label, type) in [
      (L10n.settingsPrivacy, PrivacyScreen),
      (L10n.settingsBlockedPeople, BlockedPeopleScreen),
    ]) {
      await tester.scrollUntilVisible(find.text(label), 200, scrollable: find.byType(Scrollable).first);
      await _tap(tester, find.text(label));
      expect(find.byType(type), findsOneWidget, reason: label);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
    }
  });

  // Sang chốt 31/12: Xoá tài khoản chỉ còn ở Quyền riêng tư. Vẫn mở RD-74 đã nối `DELETE /account/me` (BUG-008).
  _test('Xoá tài khoản không nằm ở Cài đặt, vào Quyền riêng tư thì mở RD-74', (tester, _, _) async {
    expect(find.text(L10n.settingsDeleteAccount), findsNothing);
    await _tap(tester, find.text(L10n.settingsPrivacy));
    await _tap(tester, find.text(L10n.settingsDeleteAccount));
    expect(find.byType(AccountDeleteScreen), findsOneWidget);
    expect(find.text(L10n.meNotBuilt), findsNothing);
  });

  _test('lối vào Hồ sơ du lịch mở RD-73', (tester, _, _) async {
    await _tap(tester, find.text(L10n.settingsTravelProfile));
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  _test('Xem lại hướng dẫn mở lại intro', (tester, _, _) async {
    await _tap(tester, find.text(L10n.settingsReplayGuide));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(L10n.introSkip), findsOneWidget);
  });

  _test('f: Dùng khi mất mạng, bật tắt mạng', (tester, _, store) async {
    await _openOffline(tester);
    expect(find.text(L10n.offlineToggle), findsOneWidget);
    expect(store.offline.on, isFalse);
    await _tap(tester, find.byType(Switch).first);
    expect(store.offline.on, isTrue);
  });

  _test('i: danh sách chuyến, tải chuyến khi mất mạng', (tester, state, store) async {
    _trip(state, 'Đà Lạt');
    await _openOffline(tester);
    await _tap(tester, find.byType(Switch).first);
    expect(find.text(L10n.offlineNotDownloaded), findsOneWidget);
    final download = find.widgetWithText(AppButton, L10n.offlineDownload);
    await tester.ensureVisible(download);
    await tester.tap(download);
    await tester.pump();
    expect(store.offline.loading, isNotNull);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(store.offline.downloaded, isNotEmpty);
    expect(store.offline.loading, isNull);
    expect(find.text(L10n.offlineDownloadedToast('Đà Lạt')), findsWidgets);
  });

  _test('g: sửa khi mất mạng vào danh sách chờ gửi', (tester, state, store) async {
    final trip = _trip(state, 'Hội An');
    store.offline.goOffline();
    store.offline.downloaded[trip.id] = DateTime(2026, 12, 19, 8, 40);
    await _openOffline(tester);
    await _tap(tester, find.byIcon(Icons.edit_outlined));
    expect(store.offline.pending, contains(trip.id));
    expect(find.text(L10n.offlinePending), findsOneWidget);
    expect(find.text(L10n.offlinePendingSub), findsOneWidget);
  });

  _test('h: có mạng lại, hai người cùng sửa thì chọn bản', (tester, state, store) async {
    final a = _trip(state, 'Huế');
    final b = _trip(state, 'Đà Nẵng');
    store.offline.goOffline();
    store.offline.markEdited(a.id);
    store.offline.markEdited(b.id);
    await _openOffline(tester);
    await _tap(tester, find.byType(Switch).first);
    expect(store.offline.on, isFalse);
    expect(find.text(L10n.offlineChanges), findsOneWidget);
    expect(find.text(L10n.offlineConflict(store.offline.clashWho, 'Huế')), findsOneWidget);
    await _tap(tester, find.widgetWithText(AppButton, L10n.offlinePickVersion));
    expect(store.offline.queue.first.status, SyncStatus.done);
  });

  _test('k: phần cần có mạng khi tắt mạng', (tester, _, store) async {    store.offline.goOffline();
    await _openOffline(tester);
    await _tap(tester, find.text(L10n.navExplore));
    expect(find.byType(OfflineNeedsNetworkScreen), findsOneWidget);
    expect(find.text(L10n.offlineNeedNetwork), findsOneWidget);
    await _tap(tester, find.widgetWithText(AppButton, L10n.offlineUseNetwork));
    expect(store.offline.on, isFalse);
  });

  _test('i: mở chuyến chưa tải khi mất mạng hỏi có mạng', (tester, state, store) async {
    _trip(state, 'Nha Trang');
    store.offline.goOffline();
    await _openOffline(tester);
    await _tap(tester, find.text('Nha Trang'));
    expect(find.text(L10n.offlineNotDownloadedTitle), findsOneWidget);
    expect(find.text(L10n.offlineNotDownloadedBody('Nha Trang')), findsOneWidget);
    await _tap(tester, find.widgetWithText(AppButton, L10n.offlineUseNetwork));
    expect(store.offline.on, isFalse);
  });

  _test('o: hộp thoại đăng xuất, huỷ thì ở lại', (tester, _, _) async {
    await tester.scrollUntilVisible(find.text(L10n.settingsSignOut), 200, scrollable: find.byType(Scrollable).first);
    await _tap(tester, find.text(L10n.settingsSignOut));
    expect(find.text(L10n.settingsSignOutBody), findsOneWidget);
    await _tap(tester, find.widgetWithText(AppButton, L10n.settingsSignOutCancel));
    expect(find.text(L10n.settingsSignOutBody), findsNothing);
  });

  testWidgets('o, p: đăng xuất thật về màn chào và xoá phiên', (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final launch = LaunchStore(onboarded: true, signedIn: true, email: 'hoaian@example.com', verified: true);
    await tester.pumpWidget(_withProfile(TravelConnectApp(authRepository: MockAuthRepository(), launch: launch)));
    await tester.pump();

    await tester.tap(find.text(L10n.navMe));
    await tester.pumpAndSettle();
    expect(find.byType(MeScreen), findsOneWidget);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    await tester.scrollUntilVisible(find.text(L10n.settingsSignOut), 200, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(L10n.settingsSignOut));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, L10n.settingsSignOut).last);
    await tester.pumpAndSettle();

    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    expect(launch.signedIn, isFalse);
    expect(launch.email, isNull);
  });

  testWidgets('đăng xuất bỏ bản đang sửa hồ sơ: đăng nhập lại cùng tài khoản không thấy bản cũ (FR-T016-3)',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final launch = LaunchStore(onboarded: true, signedIn: true, email: 'hoaian@example.com', verified: true);
    await tester.pumpWidget(_withProfile(TravelConnectApp(authRepository: MockAuthRepository(), launch: launch)));
    await tester.pump();
    final container = ProviderScope.containerOf(tester.element(find.byType(TravelConnectApp)));
    container.read(profileDraftProvider.notifier).keep(const ProfileDraft(
          accountId: FakeProfileRepository.demoAccountId,
          displayName: 'Bản nháp',
          username: 'ban_nhap',
          bio: '',
        ));

    await tester.tap(find.text(L10n.navMe));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(L10n.settingsSignOut), 200, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(L10n.settingsSignOut));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, L10n.settingsSignOut).last);
    await tester.pumpAndSettle();

    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    expect(container.read(profileDraftProvider), isNull);
  });

  testWidgets('chữ 130% ở 360×800, 393×852, 400×650, 430×932 không tràn', (tester) async {
    tester.view.devicePixelRatio = 3;
    for (final size in [const Size(360, 800), const Size(393, 852), const Size(400, 650), const Size(430, 932)]) {
      tester.view.physicalSize = size * 3;
      final state = AppState();
      final store = LaunchStore(email: 'hoaian@example.com');
      await tester.pumpWidget(_withProfile(AppScope(
        state: state,
        child: LaunchScope(
          store: store,
          child: MaterialApp(
            theme: AppTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: const SettingsScreen(),
          ),
        ),
      )));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Cài đặt ở $size');
      state.dispose();
    }
  });

  testWidgets('màn offline ở 360×800, 393×852, 400×650, 430×932, chữ 130%: không tràn', (tester) async {
    tester.view.devicePixelRatio = 3;
    for (final size in [const Size(360, 800), const Size(393, 852), const Size(400, 650), const Size(430, 932)]) {
      tester.view.physicalSize = size * 3;
      final state = AppState();
      _trip(state, 'Đà Lạt');
      final store = LaunchStore()..offline.goOffline();
      await tester.pumpWidget(AppScope(
        state: state,
        child: LaunchScope(
          store: store,
          child: MaterialApp(
            theme: AppTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: const OfflineScreen(),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Dùng khi mất mạng ở $size');
      state.dispose();
    }
  });

  testWidgets('Cài đặt và màn offline ở giao diện tối, 4 cỡ màn, chữ 130%: không tràn', (tester) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    for (final size in [const Size(360, 800), const Size(393, 852), const Size(400, 650), const Size(430, 932)]) {
      tester.view.physicalSize = size * 3;
      for (final home in const [SettingsScreen(), OfflineScreen()]) {
        final state = AppState();
        _trip(state, 'Đà Lạt');
        final store = LaunchStore(email: 'hoaian@example.com')..darkMode = true;
        await tester.pumpWidget(_withProfile(AppScope(
          state: state,
          child: LaunchScope(
            store: store,
            child: MaterialApp(
              theme: AppTheme.dark(),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child!,
              ),
              home: home,
            ),
          ),
        )));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '${home.runtimeType} tối ở $size');
        state.dispose();
      }
    }
  });
}
