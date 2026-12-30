// TASK-154 · TC-T154-7: bấm thông báo đẩy mở RD-05 từ khung app, không mở chồng.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show displayNameOverride;
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';
import 'package:travel_connect/core/shared/push_device/state/push_banner_controller.dart';
import 'package:travel_connect/features/notifications/presentation/notifications_screen.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import '../support/auth_mocks.dart';
import '../support/fake_local_banner.dart';
import '../support/fake_notification_repository.dart';
import '../support/fake_push_client.dart';
import '../support/profile_scope.dart' show legacyTripOverride;

final _inboxScreens = find.byType(NotificationsScreen, skipOffstage: false);

Future<void> _open(
  WidgetTester tester, {
  required FakePushClient push,
  required FakeNotificationRepository inbox,
  FakeLocalBanner? banner,
  bool signedIn = true,
}) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final repo = MockAuthRepository();
  when(() => repo.fetchAccount()).thenAnswer((_) async => Ok(testAccount()));
  when(() => repo.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
  await tester.pumpWidget(ProviderScope(
    overrides: [
      legacyTripOverride,
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      displayNameOverride,
      notificationRepositoryProvider.overrideWithValue(inbox),
      if (banner != null) localBannerClientProvider.overrideWithValue(banner),
      ...pushOverrides(client: push, store: MemorySecureStore(), repository: FakePushDeviceRepository()),
    ],
    retry: (_, _) => null,
    child: TravelConnectApp(authRepository: repo, launch: LaunchStore(onboarded: true, signedIn: signedIn)),
  ));
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('đang ở Trang chủ thì mở RD-05; bấm lần hai không mở chồng, vẫn đánh dấu đã đọc', (tester) async {
    final push = FakePushClient();
    final inbox = FakeNotificationRepository(items: [sampleNotification('n1'), sampleNotification('n2')]);
    await _open(tester, push: push, inbox: inbox);
    expect(_inboxScreens, findsNothing);

    push.tap('n1');
    await tester.pumpAndSettle();
    expect(_inboxScreens, findsOneWidget);
    expect(inbox.markReadIds, ['n1']);
    final loads = inbox.fetchOffsets.length;

    push.tap('n2');
    await tester.pumpAndSettle();
    expect(_inboxScreens, findsOneWidget);
    expect(inbox.markReadIds, ['n1', 'n2']);
    // RD-05 đang mở phải tải lại, để thông báo vừa bấm hiện là đã đọc (TASK-154 §6).
    expect(inbox.fetchOffsets, hasLength(loads + 1));

    await _back(tester);
    expect(_inboxScreens, findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);

    // Đóng RD-05 rồi bấm tiếp thì mở lại.
    push.tap('n2');
    await tester.pumpAndSettle();
    expect(_inboxScreens, findsOneWidget);
  });

  // TASK-150 AC-T150-3: quay về Trang chủ từ RD-05 thì gọi lại số chưa đọc, cả khi RD-05 do lần bấm đẩy mở.
  testWidgets('bấm thông báo rồi quay lại: chuông Trang chủ bỏ thông báo vừa đọc', (tester) async {
    final push = FakePushClient();
    final inbox = FakeNotificationRepository(items: [sampleNotification('n1')]);
    inbox.onUnreadCount = () async => Ok(inbox.items.where((n) => n.isUnread).length);
    await _open(tester, push: push, inbox: inbox);
    final badge = find.descendant(of: find.byTooltip(L10n.noticeTitle), matching: find.byType(Badge));
    expect(tester.widget<Badge>(badge).isLabelVisible, isTrue);
    final calls = inbox.unreadCountCalls;

    push.tap('n1');
    await tester.pumpAndSettle();
    await _back(tester);

    expect(inbox.unreadCountCalls, calls + 1);
    expect(tester.widget<Badge>(badge).isLabelVisible, isFalse);
  });

  testWidgets('app đã tắt: qua màn chính rồi mở RD-05, quay lại về Trang chủ', (tester) async {
    final push = FakePushClient(launchOpen: const PushOpen(notificationId: 'n1'));
    final inbox = FakeNotificationRepository(items: [sampleNotification('n1')]);
    await _open(tester, push: push, inbox: inbox);

    expect(_inboxScreens, findsOneWidget);
    expect(inbox.markReadIds, ['n1']);

    await _back(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('chưa đăng nhập thì không gọi API, không mở RD-05', (tester) async {
    final push = FakePushClient(launchOpen: const PushOpen(notificationId: 'n1'));
    final inbox = FakeNotificationRepository();
    await _open(tester, push: push, inbox: inbox, signedIn: false);
    push.tap('n2');
    await tester.pumpAndSettle();

    expect(_inboxScreens, findsNothing);
    expect(inbox.markReadIds, isEmpty);
  });

  // TASK-152 TC-T152-16.
  testWidgets('ở Trang chủ mà có đẩy tới thì hiện thông báo; bấm vào thì mở RD-05', (tester) async {
    final push = FakePushClient();
    final banner = FakeLocalBanner();
    final inbox = FakeNotificationRepository(items: [sampleNotification('n1')]);
    await _open(tester, push: push, inbox: inbox, banner: banner);

    push.arrive(title: 'Có người vừa theo dõi bạn', type: 'profile.follower.new', notificationId: 'n1');
    await tester.pumpAndSettle();
    expect(banner.shown, [(title: 'Có người vừa theo dõi bạn', notificationId: 'n1')]);
    expect(_inboxScreens, findsNothing);

    banner.tap('n1');
    await tester.pumpAndSettle();
    expect(_inboxScreens, findsOneWidget);
    expect(inbox.markReadIds, ['n1']);
  });

  testWidgets('chưa đăng nhập mà có đẩy tới thì không hiện, không hỏi số chưa đọc', (tester) async {
    final push = FakePushClient();
    final banner = FakeLocalBanner();
    final inbox = FakeNotificationRepository();
    await _open(tester, push: push, inbox: inbox, banner: banner, signedIn: false);
    // Có người nghe thật: ca này không đạt chỉ vì chưa ai nối luồng đẩy.
    expect(push.hasArrivalListener, isTrue);

    push.arrive(title: 'Có người vừa theo dõi bạn', type: 'profile.follower.new', notificationId: 'n1');
    await tester.pumpAndSettle();
    expect(banner.shown, isEmpty);
    expect(inbox.unreadCountCalls, 0);
  });
}
