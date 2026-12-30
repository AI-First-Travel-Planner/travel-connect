import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../notifications/state/unread_count_controller.dart';
import '../domain/push_device.dart';
import 'push_open_controller.dart';
import 'push_registration_controller.dart';

/// Loại thông báo mà màn chờ AI đã tự báo (notification-api §3.6).
const _planJobCompleted = 'plan.job.completed';

// Bản thật gắn ở `core/di/data_overrides.dart`. Mặc định không hiện gì, như [pushClientProvider].
final localBannerClientProvider = Provider<LocalBannerClient>((ref) => const UnavailableLocalBannerClient());

/// Màn chờ AI nào đang mở. Đối tượng thường, không phải provider có trạng thái: Riverpod ném lỗi khi ghi provider
/// trong `initState` và `dispose`.
final planningPresenceProvider = Provider<PlanningPresence>((ref) => PlanningPresence());

class PlanningPresence {
  final _screens = <Object, bool Function()>{};

  /// [announces]: màn chờ đang ở trên cùng và còn tự báo được. Hỏi lại mỗi lần có đẩy tới.
  Object enter(bool Function() announces) {
    final token = Object();
    _screens[token] = announces;
    return token;
  }

  void leave(Object token) => _screens.remove(token);

  bool get showing => _screens.values.any((announces) => announces());
}

/// Đẩy tới lúc app đang mở: hiện thông báo của hệ điều hành và hỏi lại số chưa đọc (TASK-152, CR-017).
final pushBannerControllerProvider = Provider<PushBannerController>((ref) {
  final controller = PushBannerController(
    ref,
    client: ref.watch(pushClientProvider),
    banner: ref.watch(localBannerClientProvider),
    open: ref.watch(pushOpenControllerProvider),
  );
  ref.onDispose(controller.dispose);
  return controller;
});

class PushBannerController {
  PushBannerController(
    this._ref, {
    required PushClient client,
    required LocalBannerClient banner,
    required PushOpenController open,
  }) : _client = client,
       _banner = banner,
       _open = open {
    _arrived = client.arrived.listen((arrival) => unawaited(_receive(arrival)));
    _tapped = banner.opened.listen(open.receive);
    unawaited(_start());
  }

  final Ref _ref;
  final PushClient _client;
  final LocalBannerClient _banner;
  final PushOpenController _open;
  late final StreamSubscription<PushArrival> _arrived;
  late final StreamSubscription<PushOpen> _tapped;

  /// Kênh đã tạo xong. Lỗi thì xoá để lần đẩy sau tạo lại.
  Future<void>? _prepared;

  void dispose() {
    unawaited(_arrived.cancel());
    unawaited(_tapped.cancel());
  }

  Future<void> _start() async {
    try {
      // `null`: Firebase chưa sẵn, không có đẩy nào để hiện.
      if (await _client.authorization() == null) return;
      unawaited(_openFromLaunch());
      // Tạo sớm, không đợi có đẩy: FCM cũng dùng kênh này khi app ở nền.
      await _prepare();
    } catch (_) {
      // Không có thông báo cục bộ thì app vẫn chạy như thường.
    }
  }

  Future<void> _openFromLaunch() async {
    try {
      final launch = await _banner.initialOpen();
      if (launch != null) _open.receive(launch);
    } catch (_) {
      // Không đọc được thì app mở như thường.
    }
  }

  Future<void> _prepare() async {
    final running = _prepared ??= _banner.prepare();
    try {
      await running;
    } catch (_) {
      if (identical(_prepared, running)) _prepared = null;
      rethrow;
    }
  }

  Future<void> _receive(PushArrival arrival) async {
    if (!_open.atHome) return;
    unawaited(_ref.read(unreadCountControllerProvider.notifier).refresh());
    final title = arrival.title;
    if (title == null || _shownByPlanning(arrival)) return;
    try {
      if (!isPushAllowed(await _client.authorization())) return;
      await _prepare();
      // Phiên có thể đã đóng trong lúc chờ.
      if (!_open.atHome) return;
      await _banner.show(title: title, notificationId: arrival.notificationId);
    } catch (_) {
      // Hiện lỗi thì thôi: thông báo vẫn nằm trong hộp (notification-api §3.6).
    }
  }

  /// Đẩy không mang mã lượt tạo nên bỏ mọi [_planJobCompleted] khi màn chờ ở trên cùng (TASK-152 §11 Q3).
  bool _shownByPlanning(PushArrival arrival) =>
      arrival.type == _planJobCompleted && _ref.read(planningPresenceProvider).showing;
}
