import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'push_registration_controller.dart';

/// Quyền thông báo của máy cho Cài đặt (RD-39, RD-39e): `null` khi chưa đọc xong lần đầu (TASK-155).
/// Đọc lại khi app trở lại; việc xin quyền và `PUT` máy vẫn do [PushRegistrationController] làm.
final pushPermissionControllerProvider = NotifierProvider.autoDispose<PushPermissionController, bool?>(
  PushPermissionController.new,
);

class PushPermissionController extends Notifier<bool?> {
  /// App đã từng mở hộp xin quyền trên máy này.
  var _asked = false;
  var _asking = false;

  PushRegistrationController get _registration => ref.read(pushRegistrationControllerProvider.notifier);

  @override
  bool? build() {
    final lifecycle = AppLifecycleListener(onResume: refresh);
    ref.onDispose(lifecycle.dispose);
    ref.listen(pushRegistrationControllerProvider, (_, allowed) {
      if (allowed != null) state = allowed;
    });
    unawaited(refresh());
    return ref.read(pushRegistrationControllerProvider);
  }

  Future<void> refresh() async {
    final registration = _registration;
    final store = ref.read(secureKeyValueStoreProvider);
    var asked = true;
    try {
      asked = await store.read(pushPermissionAskedKey) == 'true';
    } catch (_) {
      // Không biết đã xin chưa thì coi là rồi, để công tắc không tự mở hộp quyền.
    }
    var allowed = false;
    try {
      allowed = await registration.readPermission();
    } catch (_) {
      // Không đọc được quyền thì coi là chưa được phép.
    }
    if (!ref.mounted) return;
    _asked = _asked || asked;
    state = allowed;
  }

  /// Bật một công tắc có cần hỏi quyền không: chưa có quyền và app chưa từng xin (AC-TK-12.2).
  Future<bool> shouldAskOnEnable() async {
    await refresh();
    return ref.mounted && state == false && !_asked;
  }

  /// Mở hộp xin quyền rồi trả "được phép hay không"; `null` khi hộp của lần trước còn mở.
  Future<bool?> request() async {
    if (_asking) return null;
    _asking = true;
    _asked = true;
    try {
      final allowed = await _registration.requestPermission();
      if (ref.mounted) state = allowed;
      return allowed;
    } finally {
      _asking = false;
    }
  }
}
