import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../network/uuid_v7.dart';
import '../../../platform/app_version.dart';
import '../../../result/result.dart';
import '../../../security/secure_key_value_store.dart';
import '../domain/push_device.dart';

const _deviceIdKey = 'push.deviceId';

/// App đã từng mở hộp xin quyền; [PushPermissionController] cũng đọc cờ này (TASK-155).
const pushPermissionAskedKey = 'push.permissionAsked';

/// Đăng xuất chờ việc gỡ máy tối đa chừng này (TASK-153 NFR).
const _leaveLimit = Duration(seconds: 5);

// Bản thật gắn ở `core/di/data_overrides.dart`. Mặc định "không có": test và nơi chưa gắn thì không gọi gì.
final pushClientProvider = Provider<PushClient>((ref) => const UnavailablePushClient());
final secureKeyValueStoreProvider = Provider<SecureKeyValueStore>((ref) => const UnavailableSecureKeyValueStore());
final appVersionProvider = Provider<Future<String?> Function()>((ref) => readAppVersion);
final pushDeviceRepositoryProvider = Provider<PushDeviceRepository>(
  (ref) => throw UnimplementedError('pushDeviceRepositoryProvider chưa được override'),
);

/// Giá trị là quyền thông báo thật của máy (`null` khi chưa đọc). Kèm việc đăng ký máy nhận đẩy (TASK-153).
final pushRegistrationControllerProvider = NotifierProvider<PushRegistrationController, bool?>(
  PushRegistrationController.new,
);

class PushRegistrationController extends Notifier<bool?> {
  /// Đang có phiên đăng nhập: chỉ khi đó mới đăng ký máy.
  var _signedIn = false;

  /// Tăng mỗi lần phiên kết thúc, để việc đang chạy của phiên cũ không gửi thêm.
  var _session = 0;

  Future<void>? _sending;
  var _again = false;
  var _asking = false;

  /// Quyền của lần `PUT` thành công gần nhất; lần gửi sau lỗi thì xoá để trở lại app còn gửi lại.
  PushPermission? _sent;

  Future<void> _dropping = Future.value();
  Future<void> _deleting = Future.value();

  PushClient get _client => ref.read(pushClientProvider);
  SecureKeyValueStore get _store => ref.read(secureKeyValueStoreProvider);

  @override
  bool? build() {
    final refresh = ref.watch(pushClientProvider).tokenRefresh.listen((_) => _register());
    ref.onDispose(refresh.cancel);
    return null;
  }

  /// Đăng nhập xong, hoặc đăng xuất lỗi và người dùng ở lại.
  Future<void> activate() {
    // Phiên mới: việc gỡ máy còn dang dở của phiên trước phải thôi, không thì nó gỡ máy vừa đăng ký.
    if (!_signedIn) _session++;
    _signedIn = true;
    return _register();
  }

  Future<bool> readPermission() async {
    final allowed = isPushAllowed(await _client.authorization());
    if (ref.mounted) state = allowed;
    return allowed;
  }

  /// Chỉ gọi khi người dùng bấm bật thông báo, hoặc bật một công tắc lúc chưa từng xin (AC-KP-77.1, AC-TK-12.2).
  Future<bool> requestPermission() async {
    _asking = true;
    try {
      try {
        await _store.write(pushPermissionAskedKey, 'true');
      } catch (_) {
        // Không ghi được cờ thì lần sau gửi `unknown` thay cho `denied`; vẫn hỏi quyền.
      }
      final allowed = isPushAllowed(await _client.requestPermission());
      if (ref.mounted) state = allowed;
      unawaited(_register());
      return allowed;
    } finally {
      _asking = false;
    }
  }

  /// Trở lại app: quyền khác lần gửi thành công trước (kể cả chưa gửi được lần nào) thì gửi lại.
  Future<void> onResume() async {
    // Hộp xin quyền vừa đóng cũng làm app "trở lại": lần đó do [requestPermission] gửi.
    if (!_signedIn || _asking) return;
    final current = await _permission();
    if (current == null || !ref.mounted) return;
    state = current == PushPermission.granted;
    if (current != _sent) await _register();
  }

  /// Đăng xuất: `DELETE` khi còn phiên rồi xoá token trên máy. Quá [_leaveLimit] thì vẫn xoá token và đi tiếp.
  Future<void> unregister() {
    _end();
    final session = _session;
    Future<void>? dropped;
    Future<void> drop() => dropped ??= _dropToken();
    Future<void> leave() async {
      await _remove(session);
      await drop();
    }

    return leave().timeout(_leaveLimit, onTimeout: () => unawaited(drop()));
  }

  /// Phiên đã đóng ở máy chủ (hết hạn, xoá tài khoản): không `DELETE` được nữa, chỉ xoá token trên máy.
  Future<void> clearToken() {
    _end();
    return _dropToken();
  }

  void _end() {
    _signedIn = false;
    _session++;
    _sent = null;
    _again = false;
  }

  Future<void> _dropToken() => _dropping = _client.deleteToken();

  Future<void> _remove(int session) async {
    try {
      // `PUT` đang chạy phải xong trước, không thì nó ghi lại máy sau `DELETE`.
      await _sending;
      final deviceId = await _store.read(_deviceIdKey);
      // Đã sang phiên khác thì không gỡ máy của phiên đó.
      if (deviceId == null || session != _session || !ref.mounted) return;
      final deleting = ref.read(pushDeviceRepositoryProvider).unregister(deviceId);
      _deleting = deleting.then<void>((_) {}, onError: (_) {});
      await deleting;
    } catch (_) {
      // Không chặn đăng xuất; token bị xoá ngay sau đó nên máy chủ sẽ tự gỡ máy khi đẩy hỏng.
    }
  }

  /// Một lúc chỉ một lời gọi; kích hoạt tới khi đang gọi thì gọi lại một lần sau đó với giá trị mới nhất.
  Future<void> _register() {
    if (!_signedIn) return Future.value();
    final sending = _sending;
    if (sending != null) {
      _again = true;
      return sending;
    }
    return _sending = _sendUntilSettled();
  }

  Future<void> _sendUntilSettled() async {
    try {
      do {
        _again = false;
        await _send();
      } while (_again && _signedIn);
    } finally {
      _sending = null;
    }
  }

  Future<void> _send() async {
    final session = _session;
    try {
      // `DELETE` đã gửi và token cũ phải xong trước, rồi mới đăng ký cho phiên mới.
      await _deleting;
      await _dropping;
      final token = await _client.token();
      if (token == null) return;
      final permission = await _permission();
      if (permission == null || !ref.mounted) return;
      final version = await ref.read(appVersionProvider)();
      if (version == null || !ref.mounted) return;
      final deviceId = await _deviceId();
      if (session != _session || !ref.mounted) return;
      final result = await ref
          .read(pushDeviceRepositoryProvider)
          .register(deviceId, fcmToken: token, permission: permission, appVersion: version);
      if (session == _session) _sent = result is Ok ? permission : null;
    } catch (_) {
      // Kho bảo mật lỗi: không đăng ký lần này, không báo người dùng (FR-T153-1).
      _sent = null;
    }
  }

  Future<PushPermission?> _permission() async {
    final authorization = await _client.authorization();
    if (authorization == null) return null;
    var asked = false;
    try {
      asked = await _store.read(pushPermissionAskedKey) == 'true';
    } catch (_) {
      // Đọc lỗi thì coi như chưa từng xin.
    }
    return pushPermissionFor(authorization, asked: asked);
  }

  Future<String> _deviceId() async {
    final stored = await _store.read(_deviceIdKey);
    if (stored != null && stored.isNotEmpty) return stored;
    final id = generateUuidV7();
    await _store.write(_deviceIdKey, id);
    return id;
  }
}
