import 'package:flutter/foundation.dart';

/// Loại thông báo đẩy tắt bật được trên máy chủ (`notification-api.md` v0.1 §3.4).
enum NotificationKind { tripChanges, community }

/// Công tắc thông báo đẩy của tài khoản. `null`: máy chủ chưa có công tắc này nên app ẩn đi, không coi là tắt.
@immutable
class NotificationSettings {
  const NotificationSettings({this.tripChanges, this.community});

  final bool? tripChanges;
  final bool? community;

  bool? operator [](NotificationKind kind) => switch (kind) {
        NotificationKind.tripChanges => tripChanges,
        NotificationKind.community => community,
      };

  bool get isEmpty => tripChanges == null && community == null;

  bool get anyOn => (tripChanges ?? false) || (community ?? false);

  NotificationSettings withKind(NotificationKind kind, {required bool on}) => NotificationSettings(
        tripChanges: kind == NotificationKind.tripChanges ? on : tripChanges,
        community: kind == NotificationKind.community ? on : community,
      );

  @override
  bool operator ==(Object other) =>
      other is NotificationSettings && other.tripChanges == tripChanges && other.community == community;

  @override
  int get hashCode => Object.hash(tripChanges, community);
}
