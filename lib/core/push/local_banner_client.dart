import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../l10n/strings.dart';
import '../shared/push_device/domain/push_device.dart';

/// Trùng `default_notification_channel_id` và `default_notification_icon` trong `AndroidManifest.xml`.
const _channelId = 'general';
const _icon = '@drawable/ic_stat_notification';

/// FCM tự hiện thông báo lúc app ở nền với mã này và `tag = notificationId`.
const _fcmId = 0;

/// Seam duy nhất import `flutter_local_notifications` (rule 03 luật 4, ADR-AP-02).
///
/// Không log tiêu đề, mã thông báo (NFR-02).
class AndroidLocalBannerClient implements LocalBannerClient {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _opened = StreamController<PushOpen>.broadcast();

  @override
  Stream<PushOpen> get opened => _opened.stream;

  @override
  Future<PushOpen?> initialOpen() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return _openFrom(details.notificationResponse?.payload);
  }

  @override
  Future<void> prepare() async {
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings(_icon)),
      onDidReceiveNotificationResponse: (response) => _opened.add(_openFrom(response.payload)),
    );
    // Mức cao thì Android mới cho thông báo trượt xuống đầu màn hình (CR-017). Kênh tạo rồi thì app không nâng mức được.
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(_channelId, L10n.pushChannelName, importance: Importance.high),
        );
  }

  @override
  Future<void> show({required String title, String? notificationId}) async {
    // Dòng của app mang mã khác nên không tự thay dòng FCM của cùng thông báo.
    if (notificationId != null) {
      try {
        await _plugin.cancel(id: _fcmId, tag: notificationId);
      } catch (_) {
        // Không gỡ được thì chỉ thừa một dòng, vẫn phải hiện.
      }
    }
    await _plugin.show(
      id: _idFor(notificationId),
      title: title,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          L10n.pushChannelName,
          tag: notificationId,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: notificationId ?? '',
    );
  }

  /// Package dùng mã này cho `PendingIntent`: hai dòng cùng mã thì bấm dòng cũ lại nhận payload của dòng mới.
  /// Tự tính vì `String.hashCode` không cam kết giữ nguyên giữa các lần chạy app.
  static int _idFor(String? notificationId) =>
      (notificationId ?? '').codeUnits.fold(1, (id, unit) => (id * 31 + unit) & 0x3fffffff);

  static PushOpen _openFrom(String? payload) =>
      PushOpen(notificationId: payload == null || payload.isEmpty ? null : payload);
}
