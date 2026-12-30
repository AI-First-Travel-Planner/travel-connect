import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../notifications/state/notification_inbox_controller.dart';
import '../domain/push_device.dart';
import 'push_registration_controller.dart';

/// Chờ đánh dấu đã đọc tối đa chừng này rồi vẫn mở hộp (TASK-154 NFR).
const _markLimit = Duration(seconds: 1);

/// Bấm thông báo đẩy: đánh dấu đã đọc ở máy chủ rồi mở hộp thông báo (TASK-154).
final pushOpenControllerProvider = Provider<PushOpenController>((ref) {
  final controller = PushOpenController(ref, ref.watch(pushClientProvider));
  ref.onDispose(controller.dispose);
  return controller;
});

class PushOpenController {
  PushOpenController(this._ref, PushClient client) {
    _opened = client.opened.listen(receive);
    client.initialOpen().then((open) {
      if (open != null) receive(open);
    });
  }

  final Ref _ref;
  late final StreamSubscription<PushOpen> _opened;
  void Function()? _openInbox;

  /// `null`: app đang khởi động, chưa biết có phiên hay không. `true`: ở màn chính. `false`: không mở gì.
  bool? _home;

  /// Tăng mỗi lần rời màn chính, để lần bấm đang chờ của phiên cũ không mở hộp.
  var _left = 0;

  /// Lần bấm nhận lúc đang khởi động.
  PushOpen? _pending;

  /// [openInbox] do khung app cấp: mở hộp thông báo, không chồng lên hộp nó vừa mở.
  void bind(void Function() openInbox) => _openInbox = openInbox;

  /// Đã đăng nhập, ở màn chính hoặc màn mở từ đó, và không đang đóng phiên.
  bool get atHome => _home == true;

  void enterHome() {
    _home = true;
    final pending = _pending;
    _pending = null;
    if (pending != null) unawaited(_handle(pending));
  }

  /// Chưa đăng nhập, đang ở luồng đăng nhập hoặc đang đóng phiên: bỏ lần bấm.
  void close() {
    _home = false;
    _left++;
    _pending = null;
  }

  void dispose() => unawaited(_opened.cancel());

  /// Lần bấm từ FCM, hoặc từ thông báo app tự hiện (TASK-152).
  void receive(PushOpen open) {
    switch (_home) {
      case null:
        _pending = open;
      case true:
        unawaited(_handle(open));
      case false:
        break;
    }
  }

  Future<void> _handle(PushOpen open) async {
    final left = _left;
    final id = open.notificationId;
    if (id != null) await _markRead(id);
    if (left != _left) return;
    _openInbox?.call();
  }

  Future<void> _markRead(String id) async {
    try {
      // Quá giờ thì thôi chờ; lời gọi vẫn chạy tiếp ở nền, kết quả bỏ qua.
      await _ref.read(notificationRepositoryProvider).markRead(id).timeout(_markLimit);
    } catch (_) {
      // Lỗi bất kỳ vẫn mở hộp, không báo (notification-api §2.2).
    }
  }
}
