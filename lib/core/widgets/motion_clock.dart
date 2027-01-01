import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Đồng hồ cho chuyển động trang trí: gọi lại [builder] mỗi khung hình với số giây đã chạy,
/// `null` khi đứng yên (chưa chạy, đã xong, hoặc máy bật giảm chuyển động).
///
/// Màn bị che thì tự dừng nhờ [TickerMode]; app xuống nền thì không còn khung hình.
class MotionClock extends StatefulWidget {
  const MotionClock({super.key, this.length, required this.builder, this.child});

  /// Chạy một lượt dài chừng này rồi dừng; `null` thì lặp mãi. Đổi `key` để chạy lại.
  final Duration? length;
  final ValueWidgetBuilder<double?> builder;
  final Widget? child;

  /// Test tắt phần lặp để `pumpAndSettle` dừng được, như `EditableText.debugDeterministicCursor`.
  @visibleForTesting
  static bool debugLoops = true;

  @override
  State<MotionClock> createState() => _MotionClockState();
}

class _MotionClockState extends State<MotionClock> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  final _seconds = ValueNotifier<double?>(null);
  bool _done = false;

  void _onTick(Duration elapsed) {
    final length = widget.length;
    if (length != null && elapsed >= length) {
      _done = true;
      _rest();
    } else {
      _seconds.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    }
  }

  void _rest() {
    _ticker.stop();
    _seconds.value = null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final loopOff = widget.length == null && !MotionClock.debugLoops;
    if (MediaQuery.disableAnimationsOf(context) || loopOff) {
      _rest();
    } else if (!_done && !_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ValueListenableBuilder<double?>(valueListenable: _seconds, builder: widget.builder, child: widget.child),
  );
}
