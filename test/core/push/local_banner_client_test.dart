// TASK-152 · TC-T152-17: lời gọi thật tới flutter_local_notifications, chặn ở method channel.

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/push/local_banner_client.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';

const _channel = MethodChannel('dexterous.com/flutter/local_notifications');
const _n1 = '01900000-0000-7000-8000-0000000c0001';
const _n2 = '01900000-0000-7000-8000-0000000c0002';

void main() {
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  final calls = <MethodCall>[];
  Map<String, Object?>? launch;
  var cancelFails = false;

  setUp(() {
    calls.clear();
    launch = null;
    cancelFails = false;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(_channel, (call) async {
      calls.add(call);
      if (cancelFails && call.method == 'cancel') throw PlatformException(code: 'error');
      return switch (call.method) {
        'initialize' => true,
        'getNotificationAppLaunchDetails' => launch,
        _ => null,
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  });

  List<Map<Object?, Object?>> argsOf(String method) => [
    for (final call in calls)
      if (call.method == method) call.arguments as Map<Object?, Object?>,
  ];
  Object? tagOf(Map<Object?, Object?> show) => (show['platformSpecifics']! as Map<Object?, Object?>)['tag'];

  test('hai thông báo khác nhau có mã riêng, để bấm dòng nào ra đúng dòng đó', () async {
    final client = AndroidLocalBannerClient();
    await client.show(title: 'Một', notificationId: _n1);
    await client.show(title: 'Hai', notificationId: _n2);

    final shows = argsOf('show');
    expect(shows.map((e) => e['title']), ['Một', 'Hai']);
    expect(shows.map((e) => e['body']), [null, null]);
    expect(shows.map((e) => e['payload']), [_n1, _n2]);
    expect(shows.map(tagOf), [_n1, _n2]);
    expect(shows.first['id'], isNot(shows.last['id']));
  });

  test('hiện lại cùng thông báo thì cùng mã, và gỡ dòng FCM đã hiện lúc app ở nền', () async {
    final client = AndroidLocalBannerClient();
    await client.show(title: 'Một', notificationId: _n1);
    await client.show(title: 'Một', notificationId: _n1);

    final shows = argsOf('show');
    expect(shows.first['id'], shows.last['id']);
    expect(argsOf('cancel'), [
      {'id': 0, 'tag': _n1},
      {'id': 0, 'tag': _n1},
    ]);
  });

  test('gỡ dòng FCM lỗi thì vẫn hiện', () async {
    cancelFails = true;
    await AndroidLocalBannerClient().show(title: 'Một', notificationId: _n1);

    expect(argsOf('show').single['title'], 'Một');
  });

  test('thiếu mã thông báo: không tag, không gỡ gì', () async {
    await AndroidLocalBannerClient().show(title: 'Một');

    expect(tagOf(argsOf('show').single), isNull);
    expect(argsOf('show').single['payload'], '');
    expect(argsOf('cancel'), isEmpty);
  });

  test('kênh chung ở mức cao, dùng biểu tượng một màu; bấm thì trả đúng mã', () async {
    final client = AndroidLocalBannerClient();
    final opened = <String?>[];
    client.opened.listen((open) => opened.add(open.notificationId));
    await client.prepare();

    expect(argsOf('initialize').single['defaultIcon'], '@drawable/ic_stat_notification');
    final channel = argsOf('createNotificationChannel').single;
    expect(channel['id'], 'general');
    expect(channel['name'], 'Thông báo chung');
    expect(channel['importance'], Importance.high.value);

    for (final payload in [_n1, '']) {
      await messenger.handlePlatformMessage(
        _channel.name,
        _channel.codec.encodeMethodCall(MethodCall('didReceiveNotificationResponse', {
          'notificationId': 1,
          'notificationResponseType': NotificationResponseType.selectedNotification.index,
          'payload': payload,
        })),
        (_) {},
      );
    }
    await Future<void>.delayed(Duration.zero);
    expect(opened, [_n1, null]);
  });

  test('lần bấm đã mở app; mở bằng biểu tượng thì không có', () async {
    final client = AndroidLocalBannerClient();
    launch = {'notificationLaunchedApp': false};
    expect(await client.initialOpen(), isNull);

    launch = {
      'notificationLaunchedApp': true,
      'notificationResponse': {
        'notificationId': 1,
        'notificationResponseType': NotificationResponseType.selectedNotification.index,
        'payload': _n1,
      },
    };
    expect(await client.initialOpen(), isA<PushOpen>().having((e) => e.notificationId, 'notificationId', _n1));
  });
}
