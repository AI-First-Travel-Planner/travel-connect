// TASK-155 · TC-T155-1 → 3: quyền thông báo dùng chung cho RD-39 và màn con Thông báo.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';
import 'package:travel_connect/core/shared/push_device/state/push_permission_controller.dart';
import 'package:travel_connect/core/shared/push_device/state/push_registration_controller.dart';

import '../../../support/fake_push_client.dart';

class _ThrowingClient extends FakePushClient {
  @override
  Future<PushAuthorization?> authorization() async => throw StateError('seam lỗi');
}

/// Hộp xin quyền chỉ trả lời khi [gate] xong.
class _SlowAskClient extends FakePushClient {
  _SlowAskClient() : super(status: PushAuthorization.denied, requestResult: PushAuthorization.authorized);

  final gate = Completer<void>();

  @override
  Future<PushAuthorization?> requestPermission() async {
    final answer = await super.requestPermission();
    await gate.future;
    return answer;
  }
}

late MemorySecureStore _store;
late FakePushDeviceRepository _repo;
late ProviderContainer _container;

PushPermissionController get _permission => _container.read(pushPermissionControllerProvider.notifier);
bool? get _granted => _container.read(pushPermissionControllerProvider);

Future<void> _open(FakePushClient client, {Map<String, String>? stored}) async {
  _store = MemorySecureStore(stored);
  _repo = FakePushDeviceRepository();
  _container = ProviderContainer(overrides: pushOverrides(client: client, store: _store, repository: _repo));
  addTearDown(_container.dispose);
  // Màn đang mở giữ provider sống.
  _container.listen(pushPermissionControllerProvider, (_, _) {});
  await pumpEventQueue();
}

void _backToApp() {
  final binding = TestWidgetsFlutterBinding.instance;
  binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final (name, client, granted) in [
    ('được phép', FakePushClient(), true),
    ('được phép tạm', FakePushClient(status: PushAuthorization.provisional), true),
    ('bị từ chối', FakePushClient(status: PushAuthorization.denied), false),
    ('Firebase chưa sẵn', FakePushClient(status: null), false),
    ('seam ném lỗi', _ThrowingClient(), false),
  ]) {
    test('TC-T155-1: $name', () async {
      await _open(client);
      expect(_granted, granted);
      expect(client.requestCalls, 0);
    });
  }

  test('TC-T155-2: trở lại app thì đọc lại quyền', () async {
    final client = FakePushClient(status: PushAuthorization.denied);
    await _open(client);
    expect(_granted, isFalse);

    client.status = PushAuthorization.authorized;
    _backToApp();
    await pumpEventQueue();
    expect(_granted, isTrue);

    _backToApp();
    await pumpEventQueue();
    expect(_granted, isTrue);
  });

  for (final (answer, granted, sent) in [
    (PushAuthorization.authorized, true, PushPermission.granted),
    (PushAuthorization.denied, false, PushPermission.denied),
  ]) {
    test('TC-T155-3: xin quyền, trả lời ${answer.name}: ghi cờ, một PUT, đổi trạng thái', () async {
      final client = FakePushClient(status: PushAuthorization.denied, requestResult: answer);
      await _open(client);
      await _container.read(pushRegistrationControllerProvider.notifier).activate();
      _repo.puts.clear();
      expect(await _permission.shouldAskOnEnable(), isTrue);

      expect(await _permission.request(), granted);
      await pumpEventQueue();

      expect(client.requestCalls, 1);
      expect(_store.values['push.permissionAsked'], 'true');
      expect(_repo.puts.map((p) => p.permission), [sent]);
      expect(_granted, granted);
      expect(await _permission.shouldAskOnEnable(), isFalse);
    });
  }

  test('TC-T155-3: đọc cờ lỗi thì coi là đã từng xin', () async {
    await _open(FakePushClient(status: PushAuthorization.denied));
    _store.failing = true;
    expect(await _permission.shouldAskOnEnable(), isFalse);
  });

  test('đọc cờ lỗi thoáng qua: lần sau đọc được thì theo cờ thật', () async {
    await _open(FakePushClient(status: PushAuthorization.denied));
    _store.failing = true;
    expect(await _permission.shouldAskOnEnable(), isFalse);
    _store.failing = false;
    expect(await _permission.shouldAskOnEnable(), isTrue);
  });

  test('Firebase chưa sẵn: xin quyền ra không cho phép, không lỗi', () async {
    await _open(FakePushClient(status: null));
    expect(await _permission.request(), isFalse);
    expect(_granted, isFalse);
  });

  test('không ghi được cờ: trong phiên này vẫn không tự hỏi lần hai', () async {
    final client = FakePushClient(status: PushAuthorization.denied);
    await _open(client);
    _store.failing = true;
    await _permission.request();
    _store.failing = false;
    expect(client.requestCalls, 1);
    expect(await _permission.shouldAskOnEnable(), isFalse);
  });

  test('hộp xin quyền đang mở: lần gọi thứ hai bỏ qua', () async {
    final client = _SlowAskClient();
    await _open(client);
    final first = _permission.request();
    expect(await _permission.request(), isNull);
    client.gate.complete();
    expect(await first, isTrue);
    expect(client.requestCalls, 1);
  });

  test('nơi khác đổi quyền (RD-05) thì trạng thái theo', () async {
    final client = FakePushClient(status: PushAuthorization.denied, requestResult: PushAuthorization.authorized);
    await _open(client);
    await _container.read(pushRegistrationControllerProvider.notifier).requestPermission();
    await pumpEventQueue();
    expect(_granted, isTrue);
  });
}
