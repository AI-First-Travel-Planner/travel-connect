import 'dart:async';

import '../result/failure.dart';
import '../result/result.dart';

/// Hẹn giờ có thể thay trong test (mặc định `Timer` của Dart).
typedef PollTimerFactory = Timer Function(Duration duration, void Function() callback);

/// Bộ hỏi trạng thái dùng chung cho thao tác chạy lâu (`202` + `jobId`, ADR-E03 Decision 5).
///
/// Không biết gì về planner: bên gọi đưa hàm hỏi và cách nhận ra trạng thái cuối.
/// Mỗi lần hỏi xong mới hẹn lần sau, nên không bao giờ có hai request chồng nhau.
class JobPoller<T> {
  JobPoller({
    required this._poll,
    required this._isTerminal,
    required this._onResult,
    this.interval = const Duration(seconds: 2),
    this.deadline,
    this._stopOn,
    this._onTimeout,
    this._createTimer = Timer.new,
    this._now = DateTime.now,
  });

  final Future<Result<T>> Function() _poll;
  final bool Function(T value) _isTerminal;
  final void Function(Result<T> result) _onResult;
  final bool Function(Failure failure)? _stopOn;
  final void Function()? _onTimeout;
  final PollTimerFactory _createTimer;
  final DateTime Function() _now;

  final Duration interval;

  /// Quá mốc này kể từ lúc `start()` mà chưa có giá trị cuối thì dừng và gọi `onTimeout`. `null` là không giới hạn.
  final Duration? deadline;

  Timer? _timer;
  DateTime? _startedAt;
  bool _running = false;
  bool _inFlight = false;
  bool _timedOut = false;

  /// Tăng mỗi lần `start()` hoặc `stop()`: kết quả của lần hỏi cũ đến muộn thì bị bỏ.
  int _generation = 0;

  bool get isRunning => _running;
  bool get timedOut => _timedOut;

  /// Bắt đầu hỏi, lần đầu sau [interval]. Gọi lại sau khi dừng (kể cả hết giờ) thì tính mốc hết giờ mới.
  void start() {
    stop();
    _running = true;
    _timedOut = false;
    _startedAt = _now();
    _schedule();
  }

  /// Dừng hẳn. Kết quả của lần hỏi đang bay (nếu có) bị bỏ.
  void stop() {
    _generation++;
    _running = false;
    _inFlight = false;
    _timer?.cancel();
    _timer = null;
  }

  /// Hỏi ngay, bỏ hẹn cũ; nhịp sau tính từ lần này. Đang có request bay thì không gửi chồng.
  void pollNow() {
    if (!_running || _inFlight) return;
    _timer?.cancel();
    _timer = null;
    _run();
  }

  void _schedule() {
    _timer = _createTimer(interval, _run);
  }

  Future<void> _run() async {
    if (!_running || _inFlight) return;
    _timer = null;
    _inFlight = true;
    final generation = _generation;
    final Result<T> result;
    try {
      result = await _poll();
    } catch (_) {
      // Hàm hỏi lỗi bất ngờ: coi như lỗi máy chủ, vẫn hỏi tiếp (rule 04: không throw xuyên lớp).
      if (generation == _generation) {
        _inFlight = false;
        _after(const Err(ServerFailure()), generation);
      }
      return;
    }
    if (generation != _generation) return;
    _inFlight = false;
    _after(result, generation);
  }

  void _after(Result<T> result, int generation) {
    _onResult(result);
    // `onResult` có thể đã gọi `stop()` hoặc `start()` lại.
    if (generation != _generation) return;

    final done = switch (result) {
      Ok(:final value) => _isTerminal(value),
      Err(:final failure) => _stopOn?.call(failure) ?? false,
    };
    if (done) {
      stop();
      return;
    }
    final limit = deadline;
    if (limit != null && _now().difference(_startedAt!) >= limit) {
      stop();
      _timedOut = true;
      _onTimeout?.call();
      return;
    }
    _schedule();
  }
}
