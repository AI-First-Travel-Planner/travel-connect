import 'package:firebase_messaging/firebase_messaging.dart';

import '../shared/push_device/domain/push_device.dart';

/// Seam duy nhất import `firebase_messaging` (rule 03 luật 4, ADR-E12).
///
/// Firebase chưa khởi tạo được thì `FirebaseMessaging.instance` ném lỗi: mọi hàm trả "không có" và không ném.
/// Không log token (NFR-02).
class FirebasePushClient implements PushClient {
  FirebaseMessaging? get _messaging {
    try {
      return FirebaseMessaging.instance;
    } catch (_) {
      return null;
    }
  }

  Future<T?> _run<T>(Future<T?> Function(FirebaseMessaging messaging) action) async {
    final messaging = _messaging;
    if (messaging == null) return null;
    try {
      return await action(messaging);
    } catch (_) {
      // Máy không có Google Play services, mất mạng, hộp xin quyền đang mở: lần kích hoạt sau thử lại.
      return null;
    }
  }

  // Ba API token bị đánh dấu deprecated để chuyển sang `register()`, nhưng API mới trả Firebase Installation ID,
  // còn contract `PUT /notification/devices` nhận `fcmToken`. Đổi sang ID là đổi contract với Backend.
  @override
  // ignore: deprecated_member_use
  Future<String?> token() => _run((messaging) => messaging.getToken());

  @override
  // ignore: deprecated_member_use
  Future<void> deleteToken() => _run<void>((messaging) => messaging.deleteToken());

  @override
  // ignore: deprecated_member_use
  Stream<String> get tokenRefresh => _messaging?.onTokenRefresh ?? const Stream.empty();

  @override
  Future<PushAuthorization?> authorization() =>
      _run((messaging) async => _authorization((await messaging.getNotificationSettings()).authorizationStatus));

  @override
  Future<PushAuthorization?> requestPermission() =>
      _run((messaging) async => _authorization((await messaging.requestPermission()).authorizationStatus));

  @override
  Stream<PushArrival> get arrived =>
      _messaging == null ? const Stream.empty() : FirebaseMessaging.onMessage.map(arrivalFrom);

  @override
  Stream<PushOpen> get opened => _messaging == null
      ? const Stream.empty()
      : FirebaseMessaging.onMessageOpenedApp.map((message) => openFrom(message.data));

  @override
  Future<PushOpen?> initialOpen() => _run((messaging) async {
    final message = await messaging.getInitialMessage();
    return message == null ? null : openFrom(message.data);
  });

  /// Phần `data` của đẩy (notification-api §3.6): app chỉ lấy `notificationId`.
  static PushOpen openFrom(Map<String, dynamic> data) => PushOpen(notificationId: _text(data['notificationId']));

  /// Đẩy lúc app đang mở: thêm câu cố định và loại. Contract không có `body` nên không đọc.
  static PushArrival arrivalFrom(RemoteMessage message) => PushArrival(
    title: _text(message.notification?.title),
    type: _text(message.data['type']),
    notificationId: _text(message.data['notificationId']),
  );

  static String? _text(Object? value) => value is String && value.isNotEmpty ? value : null;

  static PushAuthorization _authorization(AuthorizationStatus status) => switch (status) {
    AuthorizationStatus.authorized => PushAuthorization.authorized,
    AuthorizationStatus.provisional => PushAuthorization.provisional,
    AuthorizationStatus.notDetermined => PushAuthorization.notDetermined,
    _ => PushAuthorization.denied,
  };
}
