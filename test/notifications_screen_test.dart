import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/models/notice.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';
import 'package:travel_connect/core/shared/push_device/state/push_registration_controller.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/notifications/data/lock_reminder.dart';
import 'package:travel_connect/features/notifications/presentation/notifications_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import 'support/fake_notification_repository.dart';
import 'support/fake_push_client.dart';
import 'support/profile_scope.dart';

/// Hộp thông báo máy chủ rỗng cho các ca có từ trước TASK-149; quyền thông báo và đăng ký máy giả (TASK-153).
Widget _emptyInbox(Widget child, _Push push) => ProviderScope(
  overrides: [
    notificationRepositoryProvider.overrideWithValue(FakeNotificationRepository()),
    ...pushOverrides(client: push.client, store: push.store, repository: push.repository),
  ],
  child: child,
);

/// Ba bản giả của đăng ký máy, giữ nguyên qua các lần dựng lại `_Host`.
class _Push {
  _Push([FakePushClient? client]) : client = client ?? FakePushClient();

  final FakePushClient client;
  final store = MemorySecureStore();
  final repository = FakePushDeviceRepository();
}

/// Quyền chưa hỏi trên Android: hệ điều hành báo không được phép, hộp xin quyền trả [answer].
_Push _unasked({PushAuthorization answer = PushAuthorization.authorized}) =>
    _Push(FakePushClient(status: PushAuthorization.denied, requestResult: answer));

class _Host extends StatefulWidget {
  const _Host({required this.store, required this.state, required this.push, this.home});

  final _Push push;
  final LaunchStore store;
  final AppState state;
  final Widget? home;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  @override
  Widget build(BuildContext context) {
    // TASK-149: RD-05 đọc hộp thông báo qua repository; test cũ dùng hộp máy chủ rỗng.
    return _emptyInbox(AppScope(
      state: widget.state,
      child: LaunchScope(
        store: widget.store,
        onChanged: () => setState(() {}),
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: widget.store.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: widget.home ?? const NotificationsScreen(),
        ),
      ),
    ), widget.push);
  }
}

void _test(
  String description,
  Future<void> Function(WidgetTester, AppState, LaunchStore) body, {
  AppState? state,
  LaunchStore? store,
  Widget? home,
  bool dark = false,
  _Push? push,
}) {
  final fakes = push ?? _Push();
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final appState = state ?? AppState(seedNotices: true);
    addTearDown(appState.dispose);
    final launch = store ?? LaunchStore(notificationsOn: true);
    launch.darkMode = dark;
    AppColors.apply(dark ? Brightness.dark : Brightness.light);
    await tester.pumpWidget(_Host(store: launch, state: appState, push: fakes, home: home));
    await tester.pumpAndSettle();
    await body(tester, appState, launch);
  });
}

/// Như sau khi đăng nhập: app đã đăng ký máy nên lần xin quyền gửi được `PUT`.
Future<void> _register(WidgetTester tester) async {
  await ProviderScope.containerOf(tester.element(find.byType(NotificationsScreen)))
      .read(pushRegistrationControllerProvider.notifier)
      .activate();
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(AppColors.reset);
  tearDown(AppColors.reset);

  _test('a: Tất cả có thông báo hôm nay và trước đó, có nút Đọc hết', (tester, state, _) async {
    expect(find.text(L10n.noticeTitle), findsOneWidget);
    expect(find.text(L10n.noticeTabAll), findsOneWidget);
    expect(find.text(L10n.noticeTabInvites), findsOneWidget);
    expect(find.text(L10n.noticeTabRequests), findsOneWidget);
    expect(find.text(L10n.noticeReadAll), findsOneWidget);
    expect(find.text('Có phương án mới'), findsOneWidget);
    expect(find.text('Hai người cùng sửa'), findsOneWidget);
    expect(find.text(L10n.noticeEarlier), findsOneWidget);
    expect(state.unreadNotices, 4);
  });

  _test('a: chưa đọc có chấm, bấm một dòng thì đọc và mất chấm', (tester, state, _) async {
    expect(find.bySemanticsLabel(L10n.noticeUnread), findsWidgets);
    await _tap(tester, find.text('Có phương án mới'));
    expect(state.notices.where((n) => n.unread).length, 1);
    expect(state.notices.firstWhere((n) => n.id == 'n-plan').unread, isFalse);
    expect(find.bySemanticsLabel(L10n.noticeUnread), findsNWidgets(3));
  });

  _test('a: Đọc hết xoá mọi chấm, hoàn tác trả lại', (tester, state, _) async {
    await _tap(tester, find.text(L10n.noticeReadAll));
    expect(state.unreadNotices, 0);
    expect(find.bySemanticsLabel(L10n.noticeUnread), findsNothing);
    await _tap(tester, find.text(L10n.undo));
    expect(state.unreadNotices, 4);
  });

  _test('a: không còn thông báo nào thì hiện trạng thái rỗng', (tester, _, _) async {
    expect(find.text(L10n.noticeEmpty), findsOneWidget);
    expect(find.text(L10n.noticeEmptyBody), findsOneWidget);
    expect(find.text(L10n.noticeReadAll), findsNothing);
  }, state: AppState(seedNotices: false));

  _test('a: dòng lời mời, yêu cầu trong Tất cả mở đúng thẻ và thành đã đọc', (tester, state, _) async {
    expect(find.text(L10n.noticeFeedInvite('Hội An', dateRange(state.invites.first.start, state.invites.first.end))), findsOneWidget);
    expect(find.text(L10n.noticeFeedRequest('Đà Nẵng 3 ngày')), findsOneWidget);
    await _tap(tester, find.text(L10n.noticeFeedRequest('Đà Nẵng 3 ngày')));
    expect(find.text(L10n.noticeWaitingTitle), findsOneWidget);
    await _tap(tester, find.text(L10n.noticeTabAll));
    expect(find.text(L10n.noticeFeedRequest('Đà Nẵng 3 ngày')), findsOneWidget);
    expect(find.bySemanticsLabel(L10n.noticeUnread), findsNWidgets(3));
  });

  _test('h: nhận lời lời mời thì mở chuyến bạn bè vừa vào', (tester, state, _) async {
    await _tap(tester, find.text(L10n.noticeTabInvites));
    await _tap(tester, find.text(L10n.noticeJoin));
    expect(find.byType(ItineraryScreen), findsOneWidget);
    expect(state.trips.single.title, 'Hội An');
  });

  _test('b: người đã chặn không hiện lời mời, yêu cầu', (tester, state, _) async {
    state.block('Quốc Huy');
    state.block('Nam Phong');
    await _tap(tester, find.text(L10n.noticeTabInvites));
    expect(find.text(L10n.noticeInvitesEmpty), findsOneWidget);
    await _tap(tester, find.text(L10n.noticeTabRequests));
    expect(find.text(L10n.noticeWantsToJoin('Nam Phong', 'Đà Nẵng 3 ngày')), findsNothing);
  });

  _test('b: Lời mời có thẻ chuyến, nhận lời thì vào chuyến của tôi', (tester, state, _) async {
    await _tap(tester, find.text(L10n.noticeTabInvites));
    expect(find.text('Hội An'), findsOneWidget);
    expect(find.text(L10n.noticeInvitedYou('Quốc Huy')), findsOneWidget);
    expect(find.text(L10n.noticeJoin), findsOneWidget);
    await _tap(tester, find.text(L10n.noticeJoin));
    expect(state.invites, isEmpty);
    expect(state.trips.map((t) => t.title), contains('Hội An'));
    expect(find.text('${L10n.noticeInviteJoined}Hội An'), findsOneWidget);
  });

  _test('b: từ chối lời mời rồi hoàn tác thì lời mời trở lại', (tester, state, _) async {
    await _tap(tester, find.text(L10n.noticeTabInvites));
    await _tap(tester, find.text(L10n.noticeDecline));
    expect(state.invites, isEmpty);
    expect(find.text('${L10n.noticeInviteDeclined}Quốc Huy'), findsOneWidget);
    await _tap(tester, find.text(L10n.undo));
    expect(state.invites, hasLength(1));
  });

  _test('b: không có lời mời thì hiện trạng thái rỗng', (tester, _, _) async {
    await _tap(tester, find.text(L10n.noticeTabInvites));
    expect(find.text(L10n.noticeInvitesEmpty), findsOneWidget);
    expect(find.text(L10n.noticeInvitesEmptyBody), findsOneWidget);
  }, state: AppState(uncontractedNotices: true));

  _test('c: Yêu cầu đồng ý thì xoá khỏi danh sách chờ', (tester, state, _) async {
    await _tap(tester, find.text(L10n.noticeTabRequests));
    expect(find.text(L10n.noticeWaitingTitle), findsOneWidget);
    expect(find.text(L10n.noticeWantsToJoin('Nam Phong', 'Đà Nẵng 3 ngày')), findsOneWidget);
    await _tap(tester, find.text(L10n.noticeAccept));
    expect(state.requests, isEmpty);
    expect(find.text('${L10n.noticeRequestAccepted}Nam Phong'), findsOneWidget);
  });

  _test('c: Yêu cầu từ chối rồi hoàn tác thì yêu cầu trở lại', (tester, state, _) async {
    await _tap(tester, find.text(L10n.noticeTabRequests));
    await _tap(tester, find.text(L10n.noticeDecline));
    expect(state.requests, isEmpty);
    await _tap(tester, find.text(L10n.undo));
    expect(state.requests, hasLength(1));
  });

  _test('c: Yêu cầu đã gửi hiện Chờ đồng ý và thu hồi được', (tester, state, _) async {
    await _tap(tester, find.text(L10n.noticeTabRequests));
    expect(find.text(L10n.noticeSentTitle), findsOneWidget);
    expect(find.text('Chuyến của Nam Phong'), findsOneWidget);
    await _tap(tester, find.text('Chuyến của Nam Phong'));
    await _tap(tester, find.text(L10n.noticeWithdraw));
    expect(state.sentRequests, isEmpty);
    expect(find.text(L10n.noticeWithdrawn), findsOneWidget);
  });

  _test('d: Không có yêu cầu thì hiện trạng thái rỗng và nút nhập mã', (tester, _, _) async {
    await _tap(tester, find.text(L10n.noticeTabRequests));
    expect(find.text(L10n.noticeRequestsEmpty), findsOneWidget);
    expect(find.text(L10n.noticeRequestsEmptyBody), findsOneWidget);
    expect(find.text(L10n.noticeJoinByCode), findsOneWidget);
  }, state: AppState(uncontractedNotices: true));

  _test('e: chưa bật thông báo thì hiện thẻ xin quyền', (tester, _, _) async {
    expect(find.text(L10n.noticePermissionTitle), findsOneWidget);
    expect(find.text(L10n.noticePermissionBody), findsOneWidget);
    expect(find.text(L10n.noticePermissionTurnOn), findsOneWidget);
  }, store: LaunchStore(notificationsOn: false), push: _unasked());

  _test('e: đã bật thông báo thì không còn thẻ xin quyền', (tester, _, _) async {
    expect(find.text(L10n.noticePermissionTitle), findsNothing);
  });

  _test('e: thẻ đi theo quyền thật, không theo cờ đã lưu', (tester, _, store) async {
    expect(find.text(L10n.noticePermissionTitle), findsOneWidget);
    expect(store.notificationsOn, isFalse);
  }, store: LaunchStore(notificationsOn: true), push: _unasked());

  {
    final push = _unasked();
    _test('f: xin quyền chỉ hỏi khi bấm bật, cho phép thì lưu và ẩn thẻ', (tester, _, store) async {
      await _register(tester);
      expect(push.client.requestCalls, 0);
      await _tap(tester, find.text(L10n.noticePermissionTurnOn));
      expect(find.byType(AlertDialog), findsNothing);
      expect(push.client.requestCalls, 1);
      expect(store.notificationsOn, isTrue);
      expect(find.text(L10n.noticePermissionTitle), findsNothing);
      expect(find.text(L10n.noticePermissionOnToast), findsOneWidget);
      expect(push.repository.puts.map((p) => p.permission), [PushPermission.unknown, PushPermission.granted]);
    }, store: LaunchStore(notificationsOn: false), push: push);
  }

  {
    final push = _unasked(answer: PushAuthorization.denied);
    _test('f: không cho phép thì giữ tắt và vẫn hiện thẻ', (tester, _, store) async {
      await _register(tester);
      await _tap(tester, find.text(L10n.noticePermissionTurnOn));
      expect(find.byType(AlertDialog), findsNothing);
      expect(store.notificationsOn, isFalse);
      expect(find.text(L10n.noticePermissionTitle), findsOneWidget);
      expect(find.text(L10n.noticePermissionOffToast), findsOneWidget);
      expect(push.repository.puts.last.permission, PushPermission.denied);
    }, store: LaunchStore(notificationsOn: false), push: push);
  }

  {
    final push = _unasked();
    _test('f: trở lại app sau khi đổi quyền ở Cài đặt Android thì thẻ đổi theo', (tester, _, store) async {
      expect(find.text(L10n.noticePermissionTitle), findsOneWidget);
      push.client.status = PushAuthorization.authorized;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text(L10n.noticePermissionTitle), findsNothing);
      expect(store.notificationsOn, isTrue);
      expect(push.client.requestCalls, 0);
    }, store: LaunchStore(notificationsOn: false), push: push);
  }

  _test('g: nhắc lịch màn khoá hiện hoạt động kế tiếp, 30 phút trước giờ bắt đầu', (tester, state, _) async {
    final today = DateTime.now();
    final trip = state.addTrip(TripDraft(
      destinations: const [Destination(name: 'Đà Nẵng', province: 'Đà Nẵng')],
      start: DateTime(today.year, today.month, today.day),
      end: DateTime(today.year, today.month, today.day),
    ));
    final minutes = today.hour * 60 + today.minute;
    trip.days.add(PlanDay(
      date: DateTime(today.year, today.month, today.day),
      stops: [
        Stop(id: 1, name: 'Cầu Rồng', time: minutes + 60, length: 30, kind: StopKind.spot, address: 'Bạch Đằng'),
        Stop(id: 2, name: 'Chợ Hàn', time: minutes + 120, length: 30, kind: StopKind.eat, address: 'Trần Phú'),
      ],
    ));
    await tester.pumpWidget(_Host(store: LaunchStore(notificationsOn: true), state: state, push: _Push(), home: LockReminderScreen(trip: trip)));
    await tester.pumpAndSettle();
    expect(find.text(L10n.noticeLockTitle), findsOneWidget);
    expect(find.textContaining('30 phút nữa:'), findsWidgets);
    expect(find.text(L10n.noticeLockDirections), findsOneWidget);
    expect(find.text(L10n.noticeLockToday), findsOneWidget);
    expect(find.text('Bạch Đằng'), findsOneWidget);
  });

  _test('g: chưa có chuyến thì màn khoá hiện trạng thái chờ', (tester, _, _) async {
    await tester.pumpWidget(_Host(store: LaunchStore(), state: AppState(seedNotices: true), push: _Push(), home: const LockReminderScreen()));
    await tester.pumpAndSettle();
    expect(find.text(L10n.noticeLockEmpty), findsOneWidget);
  });

  test('handleNoticeAction là lối duy nhất cho Nhận lời/Từ chối, đổi hàm là nối được RD-13', () {
    final state = AppState(seedNotices: true);
    addTearDown(state.dispose);
    final join = state.handleNoticeAction(NoticeAcceptInvite(state.invites.first.id));
    expect(join?.message, startsWith(L10n.noticeInviteJoined));
    expect(state.invites, isEmpty);
    expect(state.trips, hasLength(1));

    final decline = state.handleNoticeAction(NoticeDeclineInvite('i-quochuy'));
    expect(decline, isNull);

    final accept = state.handleNoticeAction(NoticeAcceptRequest(state.requests.first.id));
    expect(accept?.message, startsWith(L10n.noticeRequestAccepted));
    expect(state.requests, isEmpty);

    state.handleNoticeAction(const NoticeDeclineInvite('missing'));
    expect(state.invites, isEmpty);
  });

  test('nhắc lịch chọn hoạt động kế tiếp, không phụ thuộc ngày chạy', () {
    final now = DateTime(2026, 12, 20, 9, 0);
    final trip = Trip(
      id: 1,
      destinations: const [Destination(name: 'Đà Nẵng', province: 'Đà Nẵng')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 21),
    );
    trip.days.add(PlanDay(date: DateTime(2026, 12, 20), stops: [
      Stop(id: 1, name: 'Đã qua', time: 8 * 60, length: 30, kind: StopKind.spot, address: 'A'),
      Stop(id: 2, name: 'Sắp tới', time: 10 * 60, length: 30, kind: StopKind.spot, address: 'B'),
    ]));
    final reminder = LockReminder.from(trip, now: now);
    expect(reminder.hasStop, isTrue);
    expect(reminder.stopName, 'Sắp tới');
    expect(clock(reminder.time - 30), '09:30');
    expect(reminder.address, 'B');
  });

  _test('màn Thông báo ở giao diện tối: chữ dùng bảng màu tối', (tester, _, _) async {
    expect(find.text('Có phương án mới'), findsOneWidget);
    final title = tester.widget<Text>(find.text('Có phương án mới'));
    expect(title.style?.color, AppColorPalette.dark.textPrimary);
    final group = tester.widget<Text>(find.text(L10n.noticeToday));
    expect(group.style?.color, AppColorPalette.dark.textPrimary);
    const light = AppColorPalette.light;
    const dark = AppColorPalette.dark;
    final counts = tester.widgetList<Text>(find.text('1'));
    expect(counts, isNotEmpty);
    for (final count in counts) {
      expect(count.style?.color, dark.onPrimary);
    }
    // Chữ trên huy hiệu tối dùng onPrimary, trùng mã với textPrimary sáng:
    // đã kiểm riêng ở trên nên bỏ khỏi vòng dò, không bỏ màu khỏi tập dò.
    final badges = counts.toSet();
    final lightOnly = {
      for (final c in [light.background, light.surface, light.surfaceVariant, light.textPrimary, light.textSecondary, light.textMuted, light.border, light.onPrimary]) c.toARGB32(),
    }.difference({
      for (final c in [dark.background, dark.surface, dark.surfaceVariant, dark.textPrimary, dark.textSecondary, dark.textMuted, dark.border]) c.toARGB32(),
    });
    for (final e in find.byType(Text).evaluate()) {
      if (badges.contains(e.widget)) continue;
      final color = (e.widget as Text).style?.color;
      expect(lightOnly.contains(color?.toARGB32()), isFalse, reason: 'chữ "${(e.widget as Text).data}" còn màu sáng');
    }
  }, dark: true);

  _test('a/b/c ở 360×800, chữ 130%: hàng và thẻ bấm được, không tràn', (tester, _, _) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(_emptyInbox(AppScope(
      state: AppState(seedNotices: true),
      child: LaunchScope(
        store: LaunchStore(notificationsOn: false),
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: const NotificationsScreen(),
        ),
      ),
    ), _Push()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(AppButton).first).height, greaterThanOrEqualTo(48));
    final lastTab = tester.getRect(find.text(L10n.noticeTabRequests));
    expect(lastTab.right, lessThanOrEqualTo(360 - AppSize.layoutGutter + 0.5), reason: 'ba thẻ phải vừa một hàng, không phải vuốt');
    await tester.ensureVisible(find.text(L10n.noticeTabInvites));
    await tester.tap(find.text(L10n.noticeTabInvites));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.text(L10n.noticeJoin)).height, greaterThanOrEqualTo(48));
    await tester.ensureVisible(find.text(L10n.noticeTabRequests));
    await tester.tap(find.text(L10n.noticeTabRequests));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('chữ 130%, 360×800, 393×852, 400×650, 430×932: không tràn', (tester) async {
    tester.view.devicePixelRatio = 3;
    for (final size in [const Size(360, 800), const Size(393, 852), const Size(400, 650), const Size(430, 932)]) {
      tester.view.physicalSize = size * 3;
      final state = AppState(seedNotices: true);
      await tester.pumpWidget(_emptyInbox(AppScope(
        state: state,
        child: LaunchScope(
          store: LaunchStore(notificationsOn: true),
          child: MaterialApp(
            theme: AppTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: const NotificationsScreen(),
          ),
        ),
      ), _Push()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Thông báo ở $size');
      await tester.ensureVisible(find.text(L10n.noticeTabInvites));
      await tester.tap(find.text(L10n.noticeTabInvites));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Lời mời ở $size');
      await tester.ensureVisible(find.text(L10n.noticeTabRequests));
      await tester.tap(find.text(L10n.noticeTabRequests));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Yêu cầu ở $size');
      state.dispose();
    }
  });

  group('BUG-007: contract thông báo chưa có', () {
    _test('AC1: bản thật không có hàng thẻ, không có lối nhập mã, rỗng thì hiện trạng thái rỗng', (tester, _, _) async {
      expect(find.text(L10n.noticeTabAll), findsNothing);
      expect(find.text(L10n.noticeTabInvites), findsNothing);
      expect(find.text(L10n.noticeTabRequests), findsNothing);
      expect(find.text(L10n.noticeJoinByCode), findsNothing);
      expect(find.text(L10n.noticeEmpty), findsOneWidget);
    }, state: AppState());

    _test('AC2: chỉ hiện và chỉ đếm dòng có nguồn dữ liệu', (tester, state, _) async {
      expect(find.text('Có phương án mới'), findsOneWidget);
      expect(find.text('Hai người cùng sửa'), findsNothing);
      expect(find.text(L10n.noticeFeedRequest('Đà Nẵng 3 ngày')), findsNothing);
      expect(state.unreadNotices, 1);
      await tester.pumpWidget(withFakeProfile(_Host(store: LaunchStore(notificationsOn: true), state: state, home: const HomeScreen(), push: _Push())));
      await tester.pumpAndSettle();
      expect((tester.widget<Badge>(find.byType(Badge).first).label! as Text).data, '1');
    }, state: AppState(seedNotices: true, uncontractedNotices: false));

    _test('AC3: chuyến đang đi có hoạt động sắp tới thì hiện dòng nhắc lịch', (tester, state, _) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final minutes = now.hour * 60 + now.minute;
      // Hoạt động phải còn trong ngày; chạy test sát nửa đêm thì bỏ qua, có báo.
      if (minutes + 60 >= 24 * 60) {
        markTestSkipped('AC3 cần một hoạt động còn trong ngày; chạy lại trước 23:00');
        return;
      }
      final trip = state.addTrip(TripDraft(
        destinations: const [Destination(name: 'Đà Nẵng', province: 'Đà Nẵng')],
        start: today,
        end: today,
      ));
      trip.days.add(PlanDay(date: today, stops: [
        Stop(id: 1, name: 'Cầu Rồng', time: minutes + 60, length: 30, kind: StopKind.spot, address: 'Bạch Đằng'),
      ]));
      await tester.pumpWidget(_Host(store: LaunchStore(notificationsOn: true), state: state, push: _Push()));
      await tester.pumpAndSettle();
      expect(find.text('Cầu Rồng'), findsOneWidget);
      expect(find.text(L10n.noticeEmpty), findsNothing);
      expect(state.unreadNotices, 1);
    }, state: AppState());

    _test('AC4: gửi yêu cầu bằng mã thì chủ chuyến ghi "chưa xác định", không gán tên cố định', (tester, state, _) async {
      await _tap(tester, find.text(L10n.noticeTabRequests));
      await _tap(tester, find.text(L10n.noticeJoinByCode));
      await tester.enterText(find.byType(TextField), 'abc123');
      await _tap(tester, find.text(L10n.noticeSendRequest));
      expect(state.sentRequests.single.owner, L10n.notDetermined);
      expect(find.text('${L10n.noticeRequestSent}${L10n.notDetermined}'), findsOneWidget);
      await _tap(tester, find.text(L10n.tripOf(L10n.notDetermined)));
      expect(find.text(L10n.noticeWithdraw), findsOneWidget);
      expect(find.textContaining('Nam Phong'), findsNothing);
    }, state: AppState(uncontractedNotices: true));
  });

  _test('chuông Trang chủ hiện số chưa đọc, mở màn Thông báo', (tester, state, _) async {
    await tester.pumpWidget(withFakeProfile(_Host(store: LaunchStore(notificationsOn: true), state: state, home: const HomeScreen(), push: _Push())));
    await tester.pumpAndSettle();
    final badge = tester.widget<Badge>(find.byType(Badge).first);
    expect(badge.isLabelVisible, isTrue);
    expect((badge.label! as Text).data, '${state.unreadNotices}');
    await tester.tap(find.byIcon(Icons.notifications_none));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.text(L10n.noticeTitle), findsWidgets);
  });
}
