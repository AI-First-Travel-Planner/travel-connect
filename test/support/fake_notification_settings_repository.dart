import 'dart:async';

import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/profile/domain/notification_settings.dart';
import 'package:travel_connect/features/profile/domain/notification_settings_repository.dart';

/// Cài đặt thông báo trong bộ nhớ của test, cư xử như máy chủ: chỉ đổi công tắc được gửi, trả về đủ các công tắc.
class FakeNotificationSettingsRepository implements NotificationSettingsRepository {
  FakeNotificationSettingsRepository([
    this.settings = const NotificationSettings(tripChanges: true, community: false),
  ]);

  NotificationSettings settings;

  Failure? fetchFailure;
  Failure? updateFailure;

  /// Có giá trị thì máy chủ trả giá trị này thay cho lựa chọn vừa gửi.
  NotificationSettings? updateReply;

  /// Có giá trị thì lời gọi tương ứng đợi tới khi completer xong.
  Completer<void>? fetchGate;
  Completer<void>? updateGate;

  var fetches = 0;
  final updates = <(NotificationKind, bool)>[];

  @override
  Future<Result<NotificationSettings>> fetch() async {
    fetches++;
    await fetchGate?.future;
    if (fetchFailure case final failure?) return Err(failure);
    return Ok(settings);
  }

  @override
  Future<Result<NotificationSettings>> update(NotificationKind kind, {required bool on}) async {
    updates.add((kind, on));
    await updateGate?.future;
    if (updateFailure case final failure?) return Err(failure);
    return Ok(settings = updateReply ?? settings.withKind(kind, on: on));
  }
}
