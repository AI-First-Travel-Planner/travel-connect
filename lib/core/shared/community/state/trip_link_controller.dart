import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../links/incoming_link_source.dart';

/// Link chia sẻ chuyến mở app: giữ tới khi vào màn chính rồi mới mở (TASK-195 FR-T195-3).
final tripLinkControllerProvider = Provider<TripLinkController>((ref) {
  final controller = TripLinkController(ref.watch(incomingLinkSourceProvider).tripTokens);
  ref.onDispose(controller.dispose);
  return controller;
});

class TripLinkController {
  TripLinkController(Stream<String> tokens) {
    _tokens = tokens.listen(open);
  }

  late final StreamSubscription<String> _tokens;
  void Function(String linkToken)? _open;
  bool _home = false;

  /// Link gần nhất chưa mở. Chỉ nằm trong bộ nhớ, không ghi nhật ký (NFR-02).
  String? _held;

  /// [open] do khung app cấp: đẩy màn mở chuyến.
  void bind(void Function(String linkToken) open) => _open = open;

  /// Mở ngay khi ở màn chính, chưa vào được thì giữ. Dùng chung cho link mở app và link dán trong app (TASK-235).
  void open(String linkToken) {
    if (_home) {
      _open?.call(linkToken);
    } else {
      _held = linkToken;
    }
  }

  void enterHome() {
    _home = true;
    final held = _held;
    _held = null;
    if (held != null) _open?.call(held);
  }

  /// Chưa đăng nhập hoặc phiên bắt đầu đóng: link tới từ lúc này thì giữ.
  void leaveHome() => _home = false;

  /// Phiên hết hạn khi [linkToken] chưa ra được chuyến: mở lại sau lần đăng nhập tới, trừ khi đã có link mới hơn.
  void giveBack(String linkToken) => _held ??= linkToken;

  void dispose() => unawaited(_tokens.cancel());
}
