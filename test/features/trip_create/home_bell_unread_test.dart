// TASK-150 · TC-T150-6 đến 10: huy hiệu chuông ở Trang chủ theo số chưa đọc của máy chủ cộng dòng tính trên máy.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show displayNameOverride;
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/notice.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/core/shared/notifications/state/unread_count_controller.dart';
import 'package:travel_connect/features/notifications/presentation/notifications_screen.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import '../../support/fake_community_navigator.dart';
import '../../support/fake_notification_repository.dart';
import '../../support/profile_scope.dart' show legacyTripOverride;

Future<void> _pumpHome(WidgetTester tester, FakeNotificationRepository repo, {AppState? state}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final appState = state ?? AppState();
  addTearDown(appState.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        displayNameOverride,
        legacyTripOverride,
        notificationRepositoryProvider.overrideWithValue(repo),
        communityNavigatorProvider.overrideWithValue(FakeCommunityNavigator()),
      ],
      retry: (_, _) => null,
      child: AppScope(
        state: appState,
        child: LaunchScope(
          store: LaunchStore(notificationsOn: true),
          child: MaterialApp(theme: AppTheme.light(), home: const HomeScreen()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Badge _bell(WidgetTester tester) =>
    tester.widget<Badge>(find.descendant(of: find.byTooltip(L10n.noticeTitle), matching: find.byType(Badge)));

/// Nhãn huy hiệu; `null` khi huy hiệu ẩn.
String? _label(WidgetTester tester) {
  final badge = _bell(tester);
  return badge.isLabelVisible ? (badge.label as Text?)?.data : null;
}

void main() {
  testWidgets('TC-T150-6: máy chủ có 3, không có dòng trên máy thì chuông "3"', (tester) async {
    final repo = FakeNotificationRepository()..unreadCount = 3;
    await _pumpHome(tester, repo);

    expect(repo.unreadCountCalls, 1);
    expect(_label(tester), '3');
  });

  testWidgets('TC-T150-7: máy chủ có 120 thì chuông "99+"', (tester) async {
    await _pumpHome(tester, FakeNotificationRepository()..unreadCount = 120);

    expect(_label(tester), '99+');
  });

  testWidgets('tổng đúng 99 thì vẫn "99"; bằng 0 thì ẩn huy hiệu', (tester) async {
    final repo = FakeNotificationRepository()..unreadCount = 99;
    await _pumpHome(tester, repo);
    expect(_label(tester), '99');

    repo.unreadCount = 0;
    await tester.tap(find.byTooltip(L10n.noticeTitle));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(_label(tester), isNull);
  });

  testWidgets('TC-T150-8: máy chủ lỗi, có 1 dòng trên máy chưa đọc thì chuông "1", không có snackbar', (tester) async {
    final repo = FakeNotificationRepository()..onUnreadCount = () async => const Err(ServerFailure());
    final state = AppState()
      ..notices.add(
        Notice(id: 'local-1', kind: NoticeKind.plan, who: '', title: 'Nhắc lịch', at: DateTime.now(), unread: true),
      );
    await _pumpHome(tester, repo, state: state);

    expect(_label(tester), '1');
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final (server, label) in [(3, '4'), (99, '99+')]) {
    testWidgets('AC-T150-1: máy chủ có $server, trên máy có 1 thì chuông "$label"', (tester) async {
      final state = AppState()
        ..notices.add(
          Notice(id: 'local-1', kind: NoticeKind.plan, who: '', title: 'Nhắc lịch', at: DateTime.now(), unread: true),
        );
      await _pumpHome(tester, FakeNotificationRepository()..unreadCount = server, state: state);

      expect(_label(tester), label);
    });
  }

  testWidgets('TC-T150-9: đọc một dòng ở RD-05 thì chuông theo unreadCount ngay, không chờ gọi lại', (tester) async {
    final repo = FakeNotificationRepository(items: [sampleNotification('n1', accountId: 'a2')])..unreadCount = 2;
    repo.onMarkRead = (id) async => Ok((notification: repo.items.single.read(DateTime.utc(2027)), unreadCount: 1));
    await _pumpHome(tester, repo);
    expect(_label(tester), '2');

    await tester.tap(find.byTooltip(L10n.noticeTitle));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    await tester.tap(find.text('Hà'));
    await tester.pumpAndSettle();
    final again = Completer<Result<int>>();
    repo.onUnreadCount = () => again.future;
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    expect(repo.unreadCountCalls, 2);
    expect(_label(tester), '1');
    again.complete(const Ok(1));
    await tester.pumpAndSettle();
    expect(_label(tester), '1');
  });

  testWidgets('TC-T150-10: app trở lại màn hình thì gọi lại số chưa đọc đúng một lần', (tester) async {
    final repo = FakeNotificationRepository()..unreadCount = 1;
    await _pumpHome(tester, repo);
    expect(repo.unreadCountCalls, 1);

    // Đang `resumed` mà gửi `resumed` nữa thì AppLifecycleListener bỏ qua: phải qua `inactive` trước.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    repo.unreadCount = 4;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(repo.unreadCountCalls, 2);
    expect(_label(tester), '4');
  });

  // Review TASK-150 mục 1 (AC-T150-7): dọn khi đổi phiên rồi dựng lại thì riverpod giữ giá trị cũ lúc đang tải;
  // chuông không được hiện số của tài khoản trước trong lúc chờ §2.4.
  testWidgets('đọc lại sau khi dọn: đang chờ máy chủ thì không hiện số cũ', (tester) async {
    final repo = FakeNotificationRepository()..unreadCount = 4;
    await _pumpHome(tester, repo);
    expect(_label(tester), '4');

    final pending = Completer<Result<int>>();
    repo.onUnreadCount = () => pending.future;
    ProviderScope.containerOf(tester.element(find.byType(HomeScreen))).invalidate(unreadCountControllerProvider);
    await tester.pump();
    await tester.pump();

    expect(repo.unreadCountCalls, 2);
    expect(_label(tester), isNull);
    pending.complete(const Ok(1));
    await tester.pumpAndSettle();
    expect(_label(tester), '1');
  });
}
