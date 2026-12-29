// TASK-154 · TC-T154-7: bấm thông báo đẩy mở RD-05 từ khung app, không mở chồng.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show displayNameOverride;
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';
import 'package:travel_connect/features/notifications/presentation/notifications_screen.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import '../support/auth_mocks.dart';
import '../support/fake_notification_repository.dart';
import '../support/fake_push_client.dart';
import '../support/profile_scope.dart' show legacyTripOverride;

final _inboxScreens = find.byType(NotificationsScreen, skipOffstage: false);

Future<void> _open(
  WidgetTester tester, {
  required FakePushClient push,
  required FakeNotificationRepository inbox,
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
}
