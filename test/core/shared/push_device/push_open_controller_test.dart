// TASK-154 · bấm thông báo đẩy: đánh dấu đã đọc rồi mở RD-05 (TC-T154-1 → 6).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/firebase/firebase_push_client.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/notifications/domain/notification_models.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';
import 'package:travel_connect/core/shared/push_device/state/push_open_controller.dart';
import 'package:travel_connect/core/shared/push_device/state/push_registration_controller.dart';

import '../../../support/fake_notification_repository.dart';
import '../../../support/fake_push_client.dart';

typedef _ReadResult = Result<({AppNotification notification, int unreadCount})>;

/// Controller với FCM giả và hộp thông báo giả; [log] ghi thứ tự đọc và mở.
class _Rig {
  _Rig({PushOpen? launchOpen}) : client = FakePushClient(launchOpen: launchOpen) {
    inbox.onMarkRead = (id) {
      log.add('read $id');
      return answer();
    };
    final container = ProviderContainer(overrides: [
      pushClientProvider.overrideWithValue(client),
      notificationRepositoryProvider.overrideWithValue(inbox),
    ]);
    addTearDown(container.dispose);
    controller = container.read(pushOpenControllerProvider)..bind(() => log.add('open'));
  }

  final FakePushClient client;
  final inbox = FakeNotificationRepository();
  final log = <String>[];
  late final PushOpenController controller;

  Future<_ReadResult> Function() answer = () async => const Err(OfflineFailure());

  int get opens => log.where((e) => e == 'open').length;
}

void main() {
  testWidgets('TC-T154-1, 2: đang ở màn chính, bấm thì đọc đúng một lần rồi mở hộp', (tester) async {
    final rig = _Rig()..controller.enterHome();
    rig.client.tap('n1');
    await tester.pump();

    expect(rig.inbox.markReadIds, ['n1']);
    expect(rig.log, ['read n1', 'open']);
    expect(rig.inbox.fetchOffsets, isEmpty);
    expect(rig.inbox.readAllCalls, 0);
  });

  testWidgets('TC-T154-3: lần bấm lúc app đã tắt chờ tới màn chính; mất mạng vẫn mở', (tester) async {
    final rig = _Rig(launchOpen: const PushOpen(notificationId: 'n1'));
    await tester.pump(const Duration(seconds: 2));
    expect(rig.log, isEmpty);

    rig.controller.enterHome();
    await tester.pump();
    expect(rig.log, ['read n1', 'open']);

    // Vào màn chính lần nữa không xử lý lại.
    rig.controller.enterHome();
    await tester.pump();
    expect(rig.opens, 1);
    expect(rig.client.initialCalls, 1);
  });

  testWidgets('TC-T154-3: app vào luồng đăng nhập thì bỏ lần bấm lúc khởi động', (tester) async {
    final rig = _Rig(launchOpen: const PushOpen(notificationId: 'n1'));
    await tester.pump();
    rig.controller.close();
    rig.controller.enterHome();
    await tester.pump();

    expect(rig.log, isEmpty);
  });

  testWidgets('TC-T154-4: 404 hoặc lỗi mạng thì mở ngay', (tester) async {
    for (final failure in <Failure>[
      const ApiFailure(code: 'NOTIFICATION_NOT_FOUND', messageVi: 'Thông báo này không còn.'),
      const OfflineFailure(),
    ]) {
      final rig = _Rig()..answer = () async => Err(failure);
      rig.controller.enterHome();
      rig.client.tap('n1');
      await tester.pump();

      expect(rig.log, ['read n1', 'open']);
    }
  });

  testWidgets('TC-T154-4: lời gọi treo thì mở sau 1 giây, phản hồi về muộn không mở thêm', (tester) async {
    final pending = Completer<_ReadResult>();
    final rig = _Rig()..answer = () => pending.future;
    rig.controller.enterHome();
    rig.client.tap('n1');
    await tester.pump(const Duration(milliseconds: 999));
    expect(rig.opens, 0);

    await tester.pump(const Duration(milliseconds: 1));
    expect(rig.opens, 1);

    pending.complete(const Err(OfflineFailure()));
    await tester.pump(const Duration(seconds: 1));
    expect(rig.opens, 1);
  });

  testWidgets('TC-T154-5: thiếu notificationId thì mở hộp, không gọi API', (tester) async {
    final rig = _Rig()..controller.enterHome();
    rig.client.tap();
    await tester.pump();

    expect(rig.inbox.markReadIds, isEmpty);
    expect(rig.log, ['open']);
  });

  testWidgets('TC-T154-6: chưa đăng nhập hoặc đang đóng phiên thì không gọi, không mở', (tester) async {
    final rig = _Rig()..controller.close();
    rig.client.tap('n1');
    rig.client.tap();
    await tester.pump(const Duration(seconds: 2));
    expect(rig.log, isEmpty);

    // Đăng nhập sau đó không xử lý lại lần bấm đã bỏ.
    rig.controller.enterHome();
    await tester.pump();
    expect(rig.log, isEmpty);
  });

  testWidgets('TC-T154-6: phiên đóng khi đang chờ đọc thì không mở', (tester) async {
    final pending = Completer<_ReadResult>();
    final rig = _Rig()..answer = () => pending.future;
    rig.controller.enterHome();
    rig.client.tap('n1');
    await tester.pump();
    rig.controller.close();
    pending.complete(const Err(OfflineFailure()));
    await tester.pump(const Duration(seconds: 2));
    rig.controller.enterHome();
    await tester.pump();

    expect(rig.log, ['read n1']);
  });

  test('FR-T154-1: chỉ lấy data.notificationId', () {
    expect(FirebasePushClient.openFrom({'notificationId': 'n1', 'title': 'x'}).notificationId, 'n1');
    expect(FirebasePushClient.openFrom(const {}).notificationId, isNull);
    expect(FirebasePushClient.openFrom(const {'notificationId': ''}).notificationId, isNull);
    expect(FirebasePushClient.openFrom(const {'notificationId': 7}).notificationId, isNull);
  });

  test('FR-T154-1: Firebase chưa khởi tạo thì không có lần bấm nào, không lỗi', () async {
    final client = FirebasePushClient();

    expect(await client.initialOpen(), isNull);
    expect(await client.opened.isEmpty, isTrue);
  });
}
