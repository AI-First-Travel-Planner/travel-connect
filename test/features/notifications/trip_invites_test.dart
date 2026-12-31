// TASK-037 · AC 8, 9, 10: thẻ Lời mời, Yêu cầu của RD-05 đọc từ máy chủ, và đích của ba loại thông báo `trip.*`.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/notifications/domain/notification_models.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart' show TripRole;
import 'package:travel_connect/core/shared/trip_members/domain/trip_members.dart';
import 'package:travel_connect/core/shared/trip_members/state/trip_members_providers.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/notifications/presentation/notifications_screen.dart';

import '../../support/fake_community_navigator.dart';
import '../../support/fake_notification_repository.dart';
import '../../support/fake_trip_members_repository.dart';

const _invite = MyTripInvitation(
  id: 'i1',
  tripTitle: 'Đà Nẵng · Hội An',
  startDate: '2027-02-01',
  endDate: '2027-02-03',
  inviter: minhRef,
  role: TripRole.viewer,
);

const _sent = MyJoinRequest(id: 'r1', ownerName: 'Minh Anh');

class _Rig {
  _Rig({List<MyTripInvitation> invitations = const [_invite], List<MyJoinRequest> requests = const [_sent]})
    : repo = FakeTripMembersRepository(invitations: invitations, requests: requests);

  final FakeTripMembersRepository repo;
  final inbox = FakeNotificationRepository();
  final navigator = FakeCommunityNavigator();

  Future<void> pump(
    WidgetTester tester, {
    List<AppNotification> items = const [],
    double textScale = 1,
    Size size = const Size(400, 900),
    bool settle = true,
    NotificationsScreen home = const NotificationsScreen(),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    inbox.items = items;
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationRepositoryProvider.overrideWithValue(inbox),
          communityNavigatorProvider.overrideWithValue(navigator),
          tripMembersRepositoryProvider.overrideWithValue(repo),
        ],
        retry: (_, _) => null,
        child: AppScope(
          state: state,
          child: LaunchScope(
            store: LaunchStore(notificationsOn: true),
            child: MaterialApp(
              theme: AppTheme.light(),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
                child: child!,
              ),
              home: home,
            ),
          ),
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _waitSnackGone(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

AppNotification _notice(String type, String kind, {String? tripId}) =>
    sampleNotification('n1', type: type, title: 'Minh Anh', body: 'nội dung', kind: kind, tripId: tripId);

void main() {
  group('Lời mời', () {
    testWidgets('thẻ có người mời, nơi đến, ngày; không ghi số người vì máy chủ không trả', (tester) async {
      await _Rig().pump(tester);
      expect(find.text('1'), findsNWidgets(2), reason: 'số đang chờ cạnh hai thẻ');

      await _tap(tester, find.text(L10n.noticeTabInvites));

      expect(find.text('Minh Anh mời bạn đi cùng'), findsOneWidget);
      expect(find.text('Đà Nẵng · Hội An'), findsOneWidget);
      expect(find.textContaining('01/02'), findsOneWidget);
      expect(find.textContaining('người'), findsNothing);
    });

    for (final (name, start, end, text) in [
      ('một ngày', '2027-02-01', '2027-02-01', '01/02/2027'),
      ('qua năm mới', '2026-12-30', '2027-01-02', '30/12/2026 – 02/01/2027'),
      ('máy chủ trả ngày hỏng', '', '2027-02-03', 'chưa xác định'),
    ]) {
      testWidgets('ngày đi $name: "$text"', (tester) async {
        await _Rig(invitations: [
          MyTripInvitation(
            id: 'i1',
            tripTitle: 'Huế',
            startDate: start,
            endDate: end,
            inviter: minhRef,
            role: TripRole.viewer,
          ),
        ]).pump(tester, home: const NotificationsScreen(initialTab: NotificationsTab.invites));

        expect(tester.takeException(), isNull);
        expect(find.text(text), findsOneWidget);
      });
    }

    testWidgets('mở thẳng thẻ Lời mời hoặc Yêu cầu (dòng "Lời mời và yêu cầu" ở Cài đặt)', (tester) async {
      await _Rig().pump(tester, home: const NotificationsScreen(initialTab: NotificationsTab.invites));
      expect(find.text('Minh Anh mời bạn đi cùng'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await _Rig().pump(tester, home: const NotificationsScreen(initialTab: NotificationsTab.requests));
      expect(find.text(L10n.noticeSentTitle), findsOneWidget);
    });

    testWidgets('Tham gia: mở chuyến vừa vào và báo tên nơi, lời mời biến mất', (tester) async {
      final rig = _Rig();
      await rig.pump(tester);
      await _tap(tester, find.text(L10n.noticeTabInvites));
      await _tap(tester, find.text(L10n.noticeJoin));

      expect(rig.repo.calls, contains('accept:i1'));
      expect(rig.navigator.calls, ['my-trip:trip-of-i1']);
      expect(find.text('Bạn đã vào chuyến Đà Nẵng · Hội An'), findsOneWidget);
      expect(find.text(L10n.noticeInvitesEmpty), findsOneWidget);
    });

    testWidgets('Từ chối rồi Hoàn tác thì thẻ trở lại, không gửi; hết giờ mới gửi', (tester) async {
      final rig = _Rig();
      await rig.pump(tester);
      await _tap(tester, find.text(L10n.noticeTabInvites));

      await _tap(tester, find.text(L10n.noticeDecline));
      expect(find.text('Đã từ chối lời mời của Minh Anh'), findsOneWidget);
      expect(find.text(L10n.noticeInvitesEmpty), findsOneWidget);
      await _tap(tester, find.text(L10n.undo));
      await _waitSnackGone(tester);
      expect(find.text('Đà Nẵng · Hội An'), findsOneWidget);
      expect(rig.repo.calls, isNot(contains('decline:i1')));

      await _tap(tester, find.text(L10n.noticeDecline));
      await _waitSnackGone(tester);
      expect(rig.repo.calls, contains('decline:i1'));
      expect(find.text(L10n.noticeInvitesEmpty), findsOneWidget);
    });

    testWidgets('lời mời hết hạn: hiện câu của máy chủ và đọc lại', (tester) async {
      final rig = _Rig();
      await rig.pump(tester);
      await _tap(tester, find.text(L10n.noticeTabInvites));
      rig.repo
        ..failures['accept'] = apiFailure('TRIP_INVITATION_EXPIRED', 'Lời mời đã hết hạn.')
        ..invitations = const [];

      await _tap(tester, find.text(L10n.noticeJoin));

      expect(find.text('Lời mời đã hết hạn.'), findsOneWidget);
      expect(find.text(L10n.noticeInvitesEmpty), findsOneWidget);
      expect(rig.navigator.calls, isEmpty);
    });

    testWidgets('đang tải, mất mạng có Thử lại, rỗng', (tester) async {
      final rig = _Rig(invitations: const [])..repo.gates['invitations'] = Completer();
      await rig.pump(tester);
      await tester.tap(find.text(L10n.noticeTabInvites));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(StateView), findsOneWidget);

      rig.repo.failures['invitations'] = failOffline;
      rig.repo.gates.remove('invitations')!.complete();
      await tester.pumpAndSettle();
      expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
      await _tap(tester, find.text('Thử lại'));
      expect(find.text(L10n.noticeInvitesEmpty), findsOneWidget);
    });
  });

  group('Yêu cầu', () {
    testWidgets('yêu cầu mình đã gửi: chờ ai, thu hồi được', (tester) async {
      final rig = _Rig();
      await rig.pump(tester);
      await _tap(tester, find.text(L10n.noticeTabRequests));
      expect(find.text(L10n.noticeSentTitle), findsOneWidget);
      expect(find.text('Chuyến của Minh Anh'), findsOneWidget);
      expect(find.text('Chờ Minh Anh đồng ý'), findsOneWidget);

      await _tap(tester, find.text('Chuyến của Minh Anh'));
      expect(find.text('Được đồng ý thì chuyến đi hiện ở Chuyến đi của tôi'), findsOneWidget);
      await _tap(tester, find.text(L10n.noticeWithdraw));

      expect(rig.repo.calls, contains('withdraw:r1'));
      expect(find.text(L10n.noticeWithdrawn), findsOneWidget);
      expect(find.text(L10n.noticeRequestsEmpty), findsOneWidget);
    });

    testWidgets('không có yêu cầu: "Nhập mã chuyến đi" mở màn nhập mã', (tester) async {
      final rig = _Rig(requests: const []);
      await rig.pump(tester);
      await _tap(tester, find.text(L10n.noticeTabRequests));
      expect(find.text(L10n.noticeRequestsEmptyBody), findsOneWidget);

      await _tap(tester, find.text(L10n.noticeJoinByCode));

      expect(rig.navigator.calls, ['join-trip']);
    });
  });

  group('Đích của thông báo', () {
    testWidgets('lời mời mở thẻ Lời mời và đọc lại danh sách', (tester) async {
      final rig = _Rig();
      await rig.pump(tester, items: [_notice('trip.invitation.received', 'trip_invitations')]);
      final before = rig.repo.calls.where((c) => c == 'invitations').length;

      await _tap(tester, find.text('nội dung'));

      expect(find.text('Đà Nẵng · Hội An'), findsOneWidget);
      expect(rig.repo.calls.where((c) => c == 'invitations').length, before + 1);
      expect(rig.navigator.calls, isEmpty);
    });

    testWidgets('có người xin vào mở RD-13; được đồng ý mở chuyến', (tester) async {
      final rig = _Rig();
      await rig.pump(tester, items: [_notice('trip.join_request.received', 'trip_members', tripId: 't9')]);
      await _tap(tester, find.text('nội dung'));
      expect(rig.navigator.calls, ['members:t9']);

      final other = _Rig();
      await other.pump(tester, items: [_notice('trip.join_request.approved', 'trip', tripId: 't9')]);
      await _tap(tester, find.text('nội dung'));
      expect(other.navigator.calls, ['my-trip:t9']);
    });

    testWidgets('loại lạ, hoặc thiếu tripId: không mở gì, không lỗi', (tester) async {
      for (final item in [
        _notice('trip.poll.created', 'trip_poll', tripId: 't9'),
        _notice('trip.join_request.received', 'trip_members'),
        _notice('trip.join_request.approved', 'trip'),
      ]) {
        final rig = _Rig();
        await rig.pump(tester, items: [item]);
        await _tap(tester, find.text('nội dung'));
        expect(rig.navigator.calls, isEmpty, reason: item.type);
        expect(tester.takeException(), isNull, reason: item.type);
      }
    });
  });

  testWidgets('chữ 130%, màn 360 × 640: hai thẻ không tràn', (tester) async {
    await _Rig().pump(tester, size: const Size(360, 640), textScale: 1.3);
    for (final tab in [L10n.noticeTabInvites, L10n.noticeTabRequests]) {
      await _tap(tester, find.text(tab));
      expect(tester.takeException(), isNull, reason: tab);
    }
  });
}
