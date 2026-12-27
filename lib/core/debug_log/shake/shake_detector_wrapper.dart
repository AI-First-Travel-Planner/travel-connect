import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:travel_connect/core/debug_log/shake/debug_tools_channel.dart';
import 'package:travel_connect/core/debug_log/shake/shake_detector.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_overlay.dart';

/// Nghe cú lắc và mở màn debug log trên [navigatorKey].
///
/// Cảm biến chỉ chạy khi app ở tiền cảnh: `resumed` ⇒ nghe, mọi trạng thái
/// khác ⇒ huỷ subscription (native gỡ `SensorEventListener` theo `onCancel`)
/// — không hao pin ở nền.
///
/// Giữ lâu góc trên bên phải cũng mở được, cho máy ảo không lắc được.
///
/// Nằm trong `MaterialApp.builder`, phía trên Navigator, nên mở màn bằng key.
class ShakeDetectorWrapper extends StatefulWidget {
  /// Tạo wrapper.
  const ShakeDetectorWrapper({
    required this.navigatorKey,
    required this.child,
    this.detector,
    this.channel = const DebugToolsChannel(),
    super.key,
  });

  /// Root navigator của app.
  final GlobalKey<NavigatorState> navigatorKey;

  /// Cây app.
  final Widget child;

  /// Detector tuỳ chỉnh ngưỡng; `null` ⇒ mặc định (2.7g · 2 đỉnh/500ms · 1s).
  final ShakeDetector? detector;

  /// Nguồn tín hiệu (test tiêm được).
  final DebugToolsChannel channel;

  @override
  State<ShakeDetectorWrapper> createState() => _ShakeDetectorWrapperState();
}

class _ShakeDetectorWrapperState extends State<ShakeDetectorWrapper>
    with WidgetsBindingObserver {
  late final ShakeDetector _detector = widget.detector ?? ShakeDetector();
  StreamSubscription<AccelSample>? _subscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) _start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _start();
    } else {
      _stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    super.dispose();
  }

  void _start() {
    _subscription ??= widget.channel.samples().listen((sample) {
      if (_detector.add(sample)) {
        unawaited(DebugLogOverlay.openOn(widget.navigatorKey.currentState));
      }
    });
  }

  void _stop() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _detector.reset();
  }

  /// Cạnh vùng chạm ẩn ở góc trên-phải.
  static const double _cornerHitSize = 72;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      Positioned(
        top: 0,
        right: 0,
        width: _cornerHitSize,
        height: _cornerHitSize,
        child: GestureDetector(
          // Chạm thường vẫn xuống nút bên dưới, chỉ giữ lâu mới mở log. Ẩn với trình đọc màn hình.
          excludeFromSemantics: true,
          behavior: HitTestBehavior.translucent,
          onLongPress: () => unawaited(
            DebugLogOverlay.openOn(widget.navigatorKey.currentState),
          ),
        ),
      ),
    ],
  );
}
