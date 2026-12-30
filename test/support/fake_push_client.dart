import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/security/secure_key_value_store.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';
import 'package:travel_connect/core/shared/push_device/state/push_registration_controller.dart';

/// FCM và quyền thông báo giả (TASK-153). Mặc định đã được phép và có token.
class FakePushClient implements PushClient {
  FakePushClient({
    this.currentToken = 'fcm-1',
    this.status = PushAuthorization.authorized,
    this.requestResult,
    this.log,
    this.launchOpen,
  });

  /// Lần bấm thông báo đã mở app từ trạng thái tắt (TASK-154).
  final PushOpen? launchOpen;
  var initialCalls = 0;
  final _opened = StreamController<PushOpen>.broadcast(sync: true);

  /// Người dùng bấm một thông báo khi app đang ở nền.
  void tap([String? notificationId]) => _opened.add(PushOpen(notificationId: notificationId));

  final _arrived = StreamController<PushArrival>.broadcast(sync: true);

  /// Đẩy tới lúc app đang mở (TASK-152). [title] `null` là đẩy không có phần `notification`.
  void arrive({String? title, String? type, String? notificationId}) =>
      _arrived.add(PushArrival(title: title, type: type, notificationId: notificationId));

  bool get hasArrivalListener => _arrived.hasListener;

  @override
  Stream<PushArrival> get arrived => _arrived.stream;

  @override
  Stream<PushOpen> get opened => _opened.stream;

  @override
  Future<PushOpen?> initialOpen() async {
    initialCalls++;
    return launchOpen;
  }

  String? currentToken;
  PushAuthorization? status;

  /// Câu trả lời của hộp xin quyền; `null` thì giữ [status].
  PushAuthorization? requestResult;

  /// Thứ tự lời gọi dùng chung với repository và đăng xuất.
  final List<String>? log;

  var requestCalls = 0;
  var deleteCalls = 0;
  var _issued = 1;
  final _refresh = StreamController<String>.broadcast(sync: true);

  /// FCM cấp token mới.
  void rotate(String token) {
    currentToken = token;
    _refresh.add(token);
  }

  @override
  Stream<String> get tokenRefresh => _refresh.stream;

  @override
  Future<String?> token() async => currentToken;

  @override
  Future<void> deleteToken() async {
    deleteCalls++;
    log?.add('deleteToken');
    // Sau khi xoá, lần lấy token kế tiếp ra token khác.
    if (currentToken != null) currentToken = 'fcm-${++_issued}';
  }

  @override
  Future<PushAuthorization?> authorization() async => status;

  @override
  Future<PushAuthorization?> requestPermission() async {
    requestCalls++;
    return status = requestResult ?? status;
  }
}

/// Kho bảo mật trong bộ nhớ.
class MemorySecureStore implements SecureKeyValueStore {
  MemorySecureStore([Map<String, String>? values]) : values = values ?? {};

  final Map<String, String> values;
  var failing = false;

  @override
  Future<String?> read(String key) async {
    if (failing) throw StateError('kho lỗi');
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    if (failing) throw StateError('kho lỗi');
    values[key] = value;
  }
}

typedef PushPut = ({String deviceId, String fcmToken, PushPermission permission, String appVersion});

/// `PUT`, `DELETE /notification/devices/{deviceId}` giả: ghi lại mọi lời gọi.
class FakePushDeviceRepository implements PushDeviceRepository {
  FakePushDeviceRepository({this.log});

  final List<String>? log;
  final puts = <PushPut>[];
  final deletes = <String>[];
  Future<Result<void>> Function()? onRegister;
  Future<Result<void>> Function()? onUnregister;

  @override
  Future<Result<void>> register(
    String deviceId, {
    required String fcmToken,
    required PushPermission permission,
    required String appVersion,
  }) async {
    puts.add((deviceId: deviceId, fcmToken: fcmToken, permission: permission, appVersion: appVersion));
    log?.add('PUT $fcmToken');
    return await onRegister?.call() ?? const Ok(null);
  }

  @override
  Future<Result<void>> unregister(String deviceId) async {
    deletes.add(deviceId);
    log?.add('DELETE');
    return await onUnregister?.call() ?? const Ok(null);
  }
}

Future<String?> _version() async => '1.0.0';

List<Override> pushOverrides({
  required FakePushClient client,
  required MemorySecureStore store,
  required FakePushDeviceRepository repository,
}) => [
  pushClientProvider.overrideWithValue(client),
  secureKeyValueStoreProvider.overrideWithValue(store),
  pushDeviceRepositoryProvider.overrideWithValue(repository),
  appVersionProvider.overrideWithValue(_version),
];
