// TASK-021 · TC-01 → TC-04: bộ hỏi dùng chung `JobPoller` với bộ hẹn giờ giả (đẩy giờ bằng tay, không chờ thật).

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/jobs/job_poller.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';

/// Đồng hồ và bộ hẹn giờ giả: `advance` chạy các hẹn đến hạn theo thứ tự, mỗi lần chờ vi tác vụ xong.
class _Clock {
  Duration _elapsed = Duration.zero;
  final _timers = <_FakeTimer>[];
  final _epoch = DateTime(2026, 12, 22);

  DateTime now() => _epoch.add(_elapsed);

  Timer create(Duration d, void Function() cb) {
    final t = _FakeTimer(_elapsed + d, cb);
    _timers.add(t);
    return t;
  }

  int get pending => _timers.where((t) => t.isActive).length;

  Future<void> advance(Duration d) async {
    final target = _elapsed + d;
    while (true) {
      final due = _timers.where((t) => t.isActive && t.at <= target).toList()..sort((a, b) => a.at.compareTo(b.at));
      if (due.isEmpty) break;
      final next = due.first;
      _elapsed = next.at;
      next.fire();
      await pumpEventQueue();
    }
    _elapsed = target;
    await pumpEventQueue();
  }
}

class _FakeTimer implements Timer {
  _FakeTimer(this.at, this._cb);

  final Duration at;
  final void Function() _cb;
  bool _active = true;

  void fire() {
    _active = false;
    _cb();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;
}

const _s = Duration(seconds: 1);

JobPoller<String> _poller(
  _Clock clock, {
  required Future<Result<String>> Function() poll,
  required List<Result<String>> out,
  bool Function(Failure)? stopOn,
  Duration? deadline,
  void Function()? onTimeout,
}) => JobPoller<String>(
  poll: poll,
  isTerminal: (v) => v == 'succeeded',
  onResult: out.add,
  stopOn: stopOn,
  deadline: deadline,
  onTimeout: onTimeout,
  createTimer: clock.create,
  now: clock.now,
);

void main() {
  test('TC-01 · running, running, succeeded: ba lần gọi ở giây 2, 4, 6 rồi dừng', () async {
    final clock = _Clock();
    final calls = <Duration>[];
    final replies = ['running', 'running', 'succeeded'];
    final out = <Result<String>>[];
    final poller = _poller(
      clock,
      out: out,
      poll: () async {
        calls.add(clock._elapsed);
        return Ok(replies[calls.length - 1]);
      },
    )..start();

    await clock.advance(const Duration(milliseconds: 1900));
    expect(calls, isEmpty);
    await clock.advance(const Duration(seconds: 10));

    expect(calls, [_s * 2, _s * 4, _s * 6]);
    expect(out, hasLength(3));
    expect(poller.isRunning, isFalse);
    expect(clock.pending, 0);
  });

  test('TC-02 · lần đầu chậm 5 giây: không gửi chồng, lần hai ở 2 giây sau khi lần đầu xong', () async {
    final clock = _Clock();
    final calls = <Duration>[];
    final firstDone = Completer<Result<String>>();
    final poller = _poller(
      clock,
      out: [],
      poll: () {
        calls.add(clock._elapsed);
        return calls.length == 1 ? firstDone.future : Future.value(const Ok('succeeded'));
      },
    )..start();

    await clock.advance(_s * 2);
    expect(calls, [_s * 2]);
    await clock.advance(_s * 5);
    expect(calls, hasLength(1), reason: 'lần đầu chưa xong thì không hẹn lần hai');

    firstDone.complete(const Ok('running'));
    await pumpEventQueue();
    await clock.advance(const Duration(milliseconds: 1900));
    expect(calls, hasLength(1));
    await clock.advance(const Duration(milliseconds: 200));
    expect(calls, [_s * 2, _s * 9]);
    expect(poller.isRunning, isFalse);
  });

  group('TC-03', () {
    test('mất mạng rồi succeeded: hỏi tiếp sau lỗi mạng, dừng ở succeeded', () async {
      final clock = _Clock();
      final replies = <Result<String>>[const Err(OfflineFailure()), const Err(ServerFailure()), const Ok('succeeded')];
      var n = 0;
      final out = <Result<String>>[];
      _poller(clock, out: out, poll: () async => replies[n++]).start();

      await clock.advance(const Duration(seconds: 20));

      expect(n, 3);
      expect(out.map((r) => r is Ok), [false, false, true]);
    });

    test('Err thuộc nhóm dừng: phát rồi dừng ngay', () async {
      final clock = _Clock();
      var n = 0;
      final out = <Result<String>>[];
      final poller = _poller(
        clock,
        out: out,
        stopOn: (f) => f is UnauthenticatedFailure,
        poll: () async {
          n++;
          return const Err(UnauthenticatedFailure(code: 'AUTH_TOKEN_EXPIRED'));
        },
      )..start();

      await clock.advance(const Duration(seconds: 20));

      expect(n, 1);
      expect(out, hasLength(1));
      expect(poller.isRunning, isFalse);
    });

    test('stop() giữa chừng: không gọi thêm, kể cả khi lần đang bay trả về sau đó', () async {
      final clock = _Clock();
      var n = 0;
      final pending = Completer<Result<String>>();
      final out = <Result<String>>[];
      final poller = _poller(
        clock,
        out: out,
        poll: () {
          n++;
          return pending.future;
        },
      )..start();

      await clock.advance(_s * 2);
      poller.stop();
      pending.complete(const Ok('running'));
      await clock.advance(const Duration(seconds: 20));

      expect(n, 1);
      expect(out, isEmpty, reason: 'kết quả của lần hỏi bị bỏ sau stop()');
      expect(clock.pending, 0);
    });

    test('quá deadline mà chưa terminal: gọi onTimeout một lần rồi dừng', () async {
      final clock = _Clock();
      var n = 0;
      var timeouts = 0;
      final poller = _poller(
        clock,
        deadline: const Duration(seconds: 10),
        onTimeout: () => timeouts++,
        out: [],
        poll: () async {
          n++;
          return const Ok('running');
        },
      )..start();

      await clock.advance(const Duration(seconds: 60));

      expect(timeouts, 1);
      expect(n, lessThanOrEqualTo(5));
      expect(poller.isRunning, isFalse);
      expect(poller.timedOut, isTrue);
    });

    test('start() lại sau hết giờ: tính deadline mới, hỏi tiếp', () async {
      final clock = _Clock();
      var n = 0;
      var timeouts = 0;
      final replies = ['running', 'running', 'running', 'running', 'running', 'succeeded'];
      final poller = _poller(
        clock,
        deadline: const Duration(seconds: 6),
        onTimeout: () => timeouts++,
        out: [],
        poll: () async => Ok(replies[n++]),
      )..start();
      await clock.advance(const Duration(seconds: 30));
      expect(timeouts, 1);

      poller.start();
      await clock.advance(const Duration(seconds: 30));

      expect(n, 6);
      expect(poller.timedOut, isFalse);
    });
  });

  test('TC-04 · pollNow() khi đang chờ hẹn: gọi ngay, hẹn cũ bị bỏ, nhịp sau tính từ lần này', () async {
    final clock = _Clock();
    final calls = <Duration>[];
    final poller = _poller(
      clock,
      out: [],
      poll: () async {
        calls.add(clock._elapsed);
        return const Ok('running');
      },
    )..start();

    await clock.advance(const Duration(milliseconds: 500));
    poller.pollNow();
    await pumpEventQueue();
    expect(calls, [const Duration(milliseconds: 500)]);

    await clock.advance(const Duration(milliseconds: 1900));
    expect(calls, hasLength(1), reason: 'hẹn cũ ở giây 2 đã bị bỏ');
    await clock.advance(const Duration(milliseconds: 200));
    expect(calls, [const Duration(milliseconds: 500), const Duration(milliseconds: 2500)]);
    poller.stop();
  });
}
