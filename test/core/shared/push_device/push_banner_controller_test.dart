// TASK-152 · thông báo đẩy khi app đang mở (TC-T152-1 → 7, 10, 12, 14, 15).

import 'package:firebase_messaging/firebase_messaging.dart' show RemoteMessage, RemoteNotification;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/firebase/firebase_push_client.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';
import 'package:travel_connect/core/shared/push_device/state/push_banner_controller.dart';
import 'package:travel_connect/core/shared/push_device/state/push_open_controller.dart';
import 'package:travel_connect/core/shared/push_device/state/push_registration_controller.dart';

import '../../../support/fake_local_banner.dart';
import '../../../support/fake_notification_repository.dart';
import '../../../support/fake_push_client.dart';

const _title = 'Có người vừa thích bài của bạn';
const _planDone = 'plan.job.completed';

class _Rig {
  _Rig({FakePushClient? client, FakeLocalBanner? banner, bool home = true})
    : client = client ?? FakePushClient(),
      banner = banner ?? FakeLocalBanner() {
    container = ProviderContainer(overrides: [
      pushClientProvider.overrideWithValue(this.client),
      localBannerClientProvider.overrideWithValue(this.banner),
      notificationRepositoryProvider.overrideWithValue(inbox),
    ]);
    addTearDown(container.dispose);
    container.read(pushBannerControllerProvider);
    open = container.read(pushOpenControllerProvider)..bind(() => inboxOpens++);
    if (home) open.enterHome();
  }

  final FakePushClient client;
  final FakeLocalBanner banner;
  final inbox = FakeNotificationRepository();
  late final ProviderContainer container;
  late final PushOpenController open;
  var inboxOpens = 0;

  PlanningPresence get planning => container.read(planningPresenceProvider);
}

/// Đợi các lượt bất đồng bộ của controller xong.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

/// Rig đã khởi động xong: kênh đã tạo, số chưa đọc đã hỏi lượt đầu.
Future<_Rig> _started({FakePushClient? client, FakeLocalBanner? banner, bool home = true}) async {
  final rig = _Rig(client: client, banner: banner, home: home);
  await _settle();
  return rig;
}

void main() {
  test('TC-T152-1: hiện đúng câu nhận được, kèm mã thông báo', () async {
    final rig = await _started();
    expect(rig.banner.prepareCalls, 1);

    rig.client.arrive(title: _title, type: 'post.liked', notificationId: 'n1');
    await _settle();

    expect(rig.banner.shown, [(title: _title, notificationId: 'n1')]);
  });

  test('TC-T152-2: thiếu notificationId vẫn hiện; bấm thì mở hộp, không gọi API', () async {
    final rig = await _started();
    rig.client.arrive(title: _title, type: 'post.liked');
    await _settle();
    expect(rig.banner.shown, [(title: _title, notificationId: null)]);

    rig.banner.tap();
    await _settle();
    expect(rig.inboxOpens, 1);
    expect(rig.inbox.markReadIds, isEmpty);
  });

  test('TC-T152-3: tới hai lần thì hiện lại cùng mã thông báo', () async {
    final rig = await _started();
    rig.client.arrive(title: _title, notificationId: 'n1');
    rig.client.arrive(title: _title, notificationId: 'n1');
    await _settle();

    expect(rig.banner.shown, [(title: _title, notificationId: 'n1'), (title: _title, notificationId: 'n1')]);
  });

  test('TC-T152-4: màn chờ ở trên cùng chỉ bỏ plan.job.completed', () async {
    final rig = await _started();
    var onTop = true;
    final token = rig.planning.enter(() => onTop);

    rig.client.arrive(title: 'Phương án đã sẵn sàng', type: _planDone, notificationId: 'n1');
    await _settle();
    expect(rig.banner.shown, isEmpty);

    rig.client.arrive(title: _title, type: 'post.liked', notificationId: 'n2');
    await _settle();
    expect(rig.banner.shown.map((e) => e.notificationId), ['n2']);

    // Màn khác che: màn chờ không tự báo nữa (AC-T152-8).
    onTop = false;
    rig.client.arrive(title: 'Phương án đã sẵn sàng', type: _planDone, notificationId: 'n3');
    await _settle();
    expect(rig.banner.shown.map((e) => e.notificationId), ['n2', 'n3']);

    onTop = true;
    rig.planning.leave(token);
    rig.client.arrive(title: 'Phương án đã sẵn sàng', type: _planDone, notificationId: 'n4');
    await _settle();
    expect(rig.banner.shown.map((e) => e.notificationId), ['n2', 'n3', 'n4']);
  });

  test('TC-T152-5: chưa có quyền hoặc đẩy không có phần notification thì không hiện', () async {
    final denied = await _started(client: FakePushClient(status: PushAuthorization.denied));
    denied.client.arrive(title: _title, notificationId: 'n1');
    await _settle();
    expect(denied.banner.shown, isEmpty);

    final rig = await _started();
    rig.client.arrive(type: 'post.liked', notificationId: 'n1');
    await _settle();
    expect(rig.banner.shown, isEmpty);
  });

  test('TC-T152-6: bấm lúc app đang chạy thì đọc đúng thông báo rồi mở hộp', () async {
    final rig = await _started();
    rig.banner.tap('n1');
    await _settle();

    expect(rig.inbox.markReadIds, ['n1']);
    expect(rig.inboxOpens, 1);
  });

  test('TC-T152-6: lần bấm đã mở app chờ tới màn chính rồi mới mở hộp', () async {
    final rig = await _started(
      banner: FakeLocalBanner(launchOpen: const PushOpen(notificationId: 'n1')),
      home: false,
    );
    expect(rig.inboxOpens, 0);

    rig.open.enterHome();
    await _settle();
    expect(rig.inbox.markReadIds, ['n1']);
    expect(rig.inboxOpens, 1);
  });

  test('TC-T152-7: Firebase chưa sẵn thì không tạo kênh, không lỗi', () async {
    final rig = await _started(client: FakePushClient(status: null));

    expect(rig.banner.prepareCalls, 0);
    expect(rig.banner.shown, isEmpty);
  });

  test('TC-T152-7: seam FCM không có luồng đẩy khi Firebase chưa khởi tạo', () async {
    expect(await FirebasePushClient().arrived.isEmpty, isTrue);
  });

  test('TC-T152-10: tạo kênh lỗi rồi hiện lỗi đều bị nuốt, lần đẩy sau vẫn thử', () async {
    final rig = await _started(banner: FakeLocalBanner()..prepareFails = true);
    expect(rig.banner.prepareCalls, 1);

    rig.banner.prepareFails = false;
    rig.banner.showFails = true;
    rig.client.arrive(title: _title, notificationId: 'n1');
    await _settle();
    expect(rig.banner.prepareCalls, 2);
    expect(rig.banner.shown, isEmpty);

    rig.banner.showFails = false;
    rig.client.arrive(title: _title, notificationId: 'n2');
    await _settle();
    expect(rig.banner.prepareCalls, 2);
    expect(rig.banner.shown, [(title: _title, notificationId: 'n2')]);
  });

  test('TC-T152-10: đọc lần mở app lỗi thì vẫn tạo kênh', () async {
    final rig = await _started(banner: FakeLocalBanner()..launchFails = true);

    expect(rig.banner.prepareCalls, 1);
  });

  test('TC-T152-12: mọi đẩy ở màn chính đều hỏi lại số chưa đọc đúng một lần', () async {
    final rig = await _started();
    // Lượt đầu là lúc bộ đếm được dựng; đẩy tới trong lúc đó không gọi chồng (TASK-150).
    rig.client.arrive(title: _title, notificationId: 'n0');
    await _settle();
    var calls = rig.inbox.unreadCountCalls;

    rig.client.arrive(title: _title, notificationId: 'n1');
    await _settle();
    expect(rig.inbox.unreadCountCalls, ++calls);

    rig.planning.enter(() => true);
    rig.client.arrive(title: 'Phương án đã sẵn sàng', type: _planDone, notificationId: 'n2');
    await _settle();
    expect(rig.inbox.unreadCountCalls, ++calls);

    rig.client.status = PushAuthorization.denied;
    rig.client.arrive(title: _title, notificationId: 'n3');
    await _settle();
    expect(rig.inbox.unreadCountCalls, ++calls);
    expect(rig.banner.shown.map((e) => e.notificationId), ['n0', 'n1']);
  });

  test('TC-T152-14: ngoài màn chính thì không hiện, không hỏi số chưa đọc', () async {
    final rig = await _started(home: false);
    rig.client.arrive(title: _title, notificationId: 'n1');
    await _settle();
    rig.open.close();
    rig.client.arrive(title: _title, notificationId: 'n2');
    await _settle();
    expect(rig.banner.shown, isEmpty);
    expect(rig.inbox.unreadCountCalls, 0);

    rig.open.enterHome();
    rig.client.arrive(title: _title, notificationId: 'n3');
    await _settle();
    expect(rig.banner.shown, [(title: _title, notificationId: 'n3')]);
    expect(rig.inbox.unreadCountCalls, 1);
  });

  test('TC-T152-14: phiên đóng trong lúc đang đọc quyền thì không hiện', () async {
    final rig = await _started();
    rig.client.arrive(title: _title, notificationId: 'n1');
    rig.open.close();
    await _settle();

    expect(rig.banner.shown, isEmpty);
  });

  test('TC-T152-15: màn chờ cũ đóng muộn không tắt phần của màn mới', () {
    final planning = PlanningPresence();
    final old = planning.enter(() => true);
    final current = planning.enter(() => true);
    planning.leave(old);
    expect(planning.showing, isTrue);

    planning.leave(current);
    expect(planning.showing, isFalse);
  });

  test('FR-T152-1: chỉ lấy tiêu đề, loại và mã của đẩy', () {
    final arrival = FirebasePushClient.arrivalFrom(const RemoteMessage(
      notification: RemoteNotification(title: _title, body: 'không đọc'),
      data: {'type': 'post.liked', 'notificationId': 'n1'},
    ));
    expect(arrival.title, _title);
    expect(arrival.type, 'post.liked');
    expect(arrival.notificationId, 'n1');

    final bare = FirebasePushClient.arrivalFrom(const RemoteMessage(data: {'type': 7, 'notificationId': ''}));
    expect(bare.title, isNull);
    expect(bare.type, isNull);
    expect(bare.notificationId, isNull);
  });
}
