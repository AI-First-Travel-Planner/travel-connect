import 'dart:async';

import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';

/// Thông báo cục bộ giả (TASK-152): ghi lại mọi lần tạo kênh và hiện.
class FakeLocalBanner implements LocalBannerClient {
  FakeLocalBanner({this.launchOpen});

  /// Lần bấm thông báo cục bộ đã mở app từ trạng thái tắt.
  final PushOpen? launchOpen;

  final shown = <({String title, String? notificationId})>[];
  var prepareCalls = 0;
  var prepareFails = false;
  var showFails = false;
  var launchFails = false;

  final _opened = StreamController<PushOpen>.broadcast(sync: true);

  /// Người dùng bấm một thông báo cục bộ khi app còn chạy.
  void tap([String? notificationId]) => _opened.add(PushOpen(notificationId: notificationId));

  @override
  Stream<PushOpen> get opened => _opened.stream;

  @override
  Future<PushOpen?> initialOpen() async {
    if (launchFails) throw StateError('không đọc được lần mở app');
    return launchOpen;
  }

  @override
  Future<void> prepare() async {
    prepareCalls++;
    if (prepareFails) throw StateError('không tạo được kênh');
  }

  @override
  Future<void> show({required String title, String? notificationId}) async {
    if (showFails) throw StateError('không hiện được');
    shown.add((title: title, notificationId: notificationId));
  }
}
