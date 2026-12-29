// TASK-153 · TC-T153-1, 3 đến 6, 10, 15: đăng ký máy nhận đẩy, xin quyền, gỡ token.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/firebase/firebase_push_client.dart';
import 'package:travel_connect/core/platform/app_version.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';
import 'package:travel_connect/core/shared/push_device/state/push_registration_controller.dart';

import '../../../support/fake_push_client.dart';

final _uuidV7 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

late FakePushClient _client;
late MemorySecureStore _store;
late FakePushDeviceRepository _repo;
late ProviderContainer _container;

PushRegistrationController get _push => _container.read(pushRegistrationControllerProvider.notifier);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    _client = FakePushClient();
    _store = MemorySecureStore();
    _repo = FakePushDeviceRepository();
    _container = ProviderContainer(overrides: pushOverrides(client: _client, store: _store, repository: _repo));
    addTearDown(_container.dispose);
  });

  test('TC-T153-1: mã máy sinh một lần, lưu ở kho bảo mật, lần sau đọc lại', () async {
    await _push.activate();
    final id = _store.values['push.deviceId']!;
    await _push.activate();

    expect(id, matches(_uuidV7));
    expect(_repo.puts.map((p) => p.deviceId), [id, id]);
    expect(_store.values['push.deviceId'], id);
  });

  test('kho bảo mật lỗi: không đăng ký, không ném lỗi; lần sau thử lại', () async {
    _store.failing = true;
    await _push.activate();
    expect(_repo.puts, isEmpty);

    _store.failing = false;
    await _push.activate();
    expect(_repo.puts, hasLength(1));
  });

  test('TC-T153-3: đăng nhập xong có token thì một PUT, không mở hộp xin quyền', () async {
    await _push.activate();

    final put = _repo.puts.single;
    expect(put.fcmToken, 'fcm-1');
    expect(put.permission, PushPermission.granted);
    expect(put.appVersion, '1.0.0');
    expect(_client.requestCalls, 0);
  });

  test('chưa đăng nhập: FCM cấp token mới cũng không gọi', () async {
    await _push.readPermission();
    _client.rotate('fcm-9');
    await pumpEventQueue();

    expect(_repo.puts, isEmpty);
  });

  test('TC-T153-4: FCM cấp token mới thì PUT token mới', () async {
    await _push.activate();
    _client.rotate('fcm-2');
    await pumpEventQueue();

    expect(_repo.puts.map((p) => p.fcmToken), ['fcm-1', 'fcm-2']);
  });

  test('TC-T153-4: kích hoạt tới khi đang gọi thì chờ, gọi thêm một lần với giá trị mới nhất', () async {
    final first = Completer<Result<void>>();
    _repo.onRegister = () => first.future;
    final running = _push.activate();
    await pumpEventQueue();
    _client.rotate('fcm-2');
    _client.rotate('fcm-3');
    await pumpEventQueue();
    expect(_repo.puts, hasLength(1));

    _repo.onRegister = null;
    first.complete(const Ok(null));
    await running;
    await pumpEventQueue();

    expect(_repo.puts.map((p) => p.fcmToken), ['fcm-1', 'fcm-3']);
  });

  test('TC-T153-5: trở lại app, quyền đổi thì một PUT, không đổi thì không gọi', () async {
    _store.values['push.permissionAsked'] = 'true';
    await _push.activate();
    await _push.onResume();
    expect(_repo.puts, hasLength(1));

    _client.status = PushAuthorization.denied;
    await _push.onResume();
    await _push.onResume();

    expect(_repo.puts.map((p) => p.permission), [PushPermission.granted, PushPermission.denied]);
    expect(_container.read(pushRegistrationControllerProvider), isFalse);
  });

  test('PUT lỗi: không thử lại ngay, lần trở lại app sau gọi lại dù quyền không đổi', () async {
    _repo.onRegister = () async => const Err(OfflineFailure());
    await _push.activate();
    await pumpEventQueue();
    expect(_repo.puts, hasLength(1));

    _repo.onRegister = null;
    await _push.onResume();
    expect(_repo.puts, hasLength(2));
  });

  test('TC-T153-6: không có token (Firebase chưa sẵn) thì không PUT, không lỗi', () async {
    _client
      ..currentToken = null
      ..status = null;
    await _push.activate();
    await _push.onResume();
    await _push.unregister();

    expect(_repo.puts, isEmpty);
    expect(_repo.deletes, isEmpty);
  });

  test('AC-T153-7: seam thật khi Firebase chưa khởi tạo trả "không có", không ném lỗi', () async {
    final client = FirebasePushClient();

    expect(await client.token(), isNull);
    expect(await client.authorization(), isNull);
    expect(await client.requestPermission(), isNull);
    await expectLater(client.deleteToken(), completes);
    await expectLater(client.tokenRefresh, emitsDone);
  });

  test('TC-T153-10: phiên hết hạn, xoá tài khoản chỉ xoá token trên máy, giữ mã máy', () async {
    await _push.activate();
    final id = _store.values['push.deviceId'];
    await _push.clearToken();
    _client.rotate('fcm-9');
    await pumpEventQueue();

    expect(_client.deleteCalls, 1);
    expect(_repo.deletes, isEmpty);
    expect(_repo.puts, hasLength(1));
    expect(_store.values['push.deviceId'], id);
  });

  test('đăng xuất: chờ PUT đang chạy rồi mới DELETE, sau đó xoá token', () async {
    final first = Completer<Result<void>>();
    _repo.onRegister = () => first.future;
    final running = _push.activate();
    await pumpEventQueue();
    final leaving = _push.unregister();
    await pumpEventQueue();
    expect(_repo.deletes, isEmpty);

    first.complete(const Ok(null));
    await leaving;
    await running;

    expect(_repo.deletes, [_store.values['push.deviceId']]);
    expect(_client.deleteCalls, 1);
  });

  testWidgets('đăng xuất khi PUT treo quá 5 giây rồi đăng nhập lại: không DELETE máy của phiên mới', (tester) async {
    final first = Completer<Result<void>>();
    _repo.onRegister = () => first.future;
    unawaited(_push.activate());
    await tester.pump();
    unawaited(_push.unregister());
    await tester.pump(const Duration(seconds: 6));
    unawaited(_push.activate());
    await tester.pump();

    _repo.onRegister = null;
    first.complete(const Ok(null));
    await tester.pump();
    await tester.pump();

    expect(_repo.deletes, isEmpty);
    expect(_repo.puts.map((p) => p.fcmToken), ['fcm-1', 'fcm-2']);
  });

  testWidgets('DELETE của phiên cũ còn đang chạy thì PUT của phiên mới đợi nó xong', (tester) async {
    unawaited(_push.activate());
    await tester.pump();
    final slow = Completer<Result<void>>();
    _repo.onUnregister = () => slow.future;
    unawaited(_push.unregister());
    await tester.pump(const Duration(seconds: 6));
    expect(_repo.deletes, hasLength(1));

    unawaited(_push.activate());
    await tester.pump();
    expect(_repo.puts, hasLength(1));

    slow.complete(const Ok(null));
    await tester.pump();
    await tester.pump();
    expect(_repo.puts.map((p) => p.fcmToken), ['fcm-1', 'fcm-2']);
  });

  test('TC-T153-15: chưa từng xin thì gửi unknown; xin rồi bị từ chối thì gửi denied', () async {
    _client.status = PushAuthorization.denied;
    await _push.activate();
    expect(_repo.puts.single.permission, PushPermission.unknown);
    expect(_store.values['push.permissionAsked'], isNull);

    final granted = await _push.requestPermission();
    await pumpEventQueue();

    expect(granted, isFalse);
    expect(_client.requestCalls, 1);
    expect(_repo.puts.last.permission, PushPermission.denied);
    expect(_store.values['push.permissionAsked'], 'true');
  });

  test('phiên bản gửi lên là versionName bỏ phần +build; không đọc được thì không có', () async {
    const channel = MethodChannel('vn.travelconnect.app/app_info');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    messenger.setMockMethodCallHandler(channel, (call) async => call.method == 'versionName' ? '1.2.3+45' : null);
    expect(await readAppVersion(), '1.2.3');
    messenger.setMockMethodCallHandler(channel, (call) async => throw PlatformException(code: 'x'));
    expect(await readAppVersion(), isNull);
  });
}
