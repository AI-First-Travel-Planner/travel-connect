import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../result/failure.dart';
import '../result/result.dart';
import '../shared/community/state/community_providers.dart';
import 'realtime_socket.dart';

/// Xin vé rồi trả địa chỉ nối đã gắn vé; gắn ở `core/di`.
typedef RealtimeTicketSource = Future<Result<Uri>> Function();

/// `null` là bản này không có kết nối tức thì (bản prod, test): nơi dùng giữ cách hỏi định kỳ.
final realtimeTicketSourceProvider = Provider<RealtimeTicketSource?>((ref) => null);

final realtimeConnectorProvider = Provider<RealtimeConnector>((ref) => connectRealtimeSocket);

/// Bộ hẹn giờ của kết nối; test thay bằng bản bấm tay.
final realtimeTimerProvider = Provider<Timer Function(Duration delay, void Function() callback)>((ref) => Timer.new);

/// Khung dữ liệu của máy chủ (`realtime-api.md` §3).
class RealtimeFrame {
  const RealtimeFrame(this.type, [this.data = const {}]);

  /// Có thể đã lỡ dữ liệu: nơi nghe phải lấy bù qua REST.
  static const resync = RealtimeFrame('resync');

  final String type;
  final Map<String, dynamic> data;
}

/// Mọi khung trừ `hello`, `pong`.
final realtimeFramesProvider = Provider.autoDispose<StreamController<RealtimeFrame>>((ref) {
  final frames = StreamController<RealtimeFrame>.broadcast(sync: true);
  ref.onDispose(frames.close);
  return frames;
});

const _heartbeat = Duration(seconds: 25);

/// Chờ `hello` sau khi nối, chờ `pong` sau mỗi `ping`.
const _replyLimit = Duration(seconds: 10);
const _maxBackoffSeconds = 30;
const _restartDelay = Duration(seconds: 5);

/// Máy chủ tắt để khởi động lại.
const _closedRestarting = 1001;

/// Tài khoản không còn được phép; kết nối bị thay bởi chính máy này. Không tự nối lại.
const _closedForGood = {4403, 4409};

/// Giá trị là kết nối đang dùng được: đã nhận `hello` và chưa rớt. Mọi màn dùng chung một kết nối; màn cuối cùng thôi
/// nghe thì đóng (TASK-199, ADR-AP-06).
final realtimeSessionProvider =
    NotifierProvider.autoDispose<RealtimeSessionController, bool>(RealtimeSessionController.new);

class RealtimeSessionController extends Notifier<bool> {
  final _random = Random();

  /// Đổi mỗi lần nối, ngắt: kết quả của lần nối trước bị bỏ.
  Object _attempt = Object();
  RealtimeConnection? _connection;
  StreamSubscription<String>? _subscription;

  /// Lần nối lại, `ping`, hoặc hạn chờ trả lời: mỗi lúc chỉ cần một.
  Timer? _timer;
  int _failures = 0;
  bool _foreground = true;

  @override
  bool build() {
    // Hết phiên, đổi tài khoản thì đóng kết nối của người trước.
    ref.watch(communitySessionProvider);
    ref.watch(realtimeFramesProvider);
    final enabled = ref.watch(realtimeTicketSourceProvider) != null;
    ref.onDispose(_disconnect);
    _failures = 0;
    if (enabled && _foreground) unawaited(Future.microtask(_connect));
    return false;
  }

  /// Ra nền thì đóng và huỷ hẹn giờ; trở lại thì nối ngay.
  void setForeground(bool foreground) {
    if (foreground == _foreground) return;
    _foreground = foreground;
    _failures = 0;
    if (foreground) {
      unawaited(_connect());
    } else {
      _disconnect();
      state = false;
    }
  }

  bool _isCurrent(Object attempt) => ref.mounted && identical(attempt, _attempt);

  void _disconnect() {
    _attempt = Object();
    _timer?.cancel();
    unawaited(_subscription?.cancel());
    _subscription = null;
    _connection?.close();
    _connection = null;
  }

  Future<void> _connect() async {
    if (!ref.mounted || !_foreground) return;
    final source = ref.read(realtimeTicketSourceProvider);
    if (source == null) return;
    _disconnect();
    final attempt = _attempt;
    final connect = ref.read(realtimeConnectorProvider);
    final Uri url;
    switch (await source()) {
      case _ when !_isCurrent(attempt):
        return;
      case Ok(:final value):
        url = value;
      case Err(:final failure):
        // Hết phiên hoặc tài khoản bị khoá: đường REST đang chạy sẽ gặp và xử lý, ở đây chỉ thôi nối.
        if (!_isSignedOut(failure)) _retryLater(atLeast: failure is ApiFailure ? failure.retryAfter : null);
        return;
    }
    final connection = await connect(url);
    if (!_isCurrent(attempt)) {
      connection?.close();
      return;
    }
    if (connection == null) return _retryLater();
    _connection = connection;
    _subscription = connection.frames.listen(_onFrame, onDone: () => _onClosed(connection.closeCode));
    _schedule(_replyLimit, _drop);
  }

  static bool _isSignedOut(Failure failure) =>
      failure is UnauthenticatedFailure ||
      failure is ApiFailure && (failure.code.startsWith('AUTH_') || failure.code.startsWith('ACCOUNT_'));

  void _onFrame(String raw) {
    final frame = _decode(raw);
    switch (frame.type) {
      case 'hello':
        _schedule(_heartbeat, _ping);
        state = true;
      case 'pong':
        // Chỉ coi là ổn sau một nhịp: nối được rồi bị đóng ngay thì khoảng lùi vẫn phải tăng.
        _failures = 0;
        _schedule(_heartbeat, _ping);
      default:
        ref.read(realtimeFramesProvider).add(frame);
    }
  }

  /// Khung không đọc được thì coi như đã lỡ dữ liệu.
  static RealtimeFrame _decode(String raw) {
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return RealtimeFrame(json['type'] as String, json['data'] as Map<String, dynamic>? ?? const {});
    } catch (_) {
      return RealtimeFrame.resync;
    }
  }

  void _ping() {
    _connection?.send(jsonEncode(const {'type': 'ping'}));
    _schedule(_replyLimit, _drop);
  }

  /// Máy chủ không trả lời.
  void _drop() => _onClosed(null);

  void _onClosed(int? code) {
    _disconnect();
    if (!_closedForGood.contains(code)) _retryLater(atLeast: code == _closedRestarting ? _restartDelay : null);
    state = false;
  }

  /// 1, 2, 4, 8, 16 rồi 30 giây, lệch ngẫu nhiên 20% để các máy không cùng nối lại một lúc.
  void _retryLater({Duration? atLeast}) {
    final seconds = min(1 << min(_failures++, 5), _maxBackoffSeconds);
    final delay = Duration(milliseconds: (seconds * 1000 * (0.8 + _random.nextDouble() * 0.4)).round());
    _schedule(atLeast != null && atLeast > delay ? atLeast : delay, () => unawaited(_connect()));
  }

  void _schedule(Duration delay, void Function() callback) {
    _timer?.cancel();
    _timer = ref.read(realtimeTimerProvider)(delay, callback);
  }
}
