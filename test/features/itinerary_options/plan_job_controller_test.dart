// TASK-021 · TC-08 → TC-11, TC-23: `PlanJobController` với repository giả và đồng hồ giả (đẩy giờ bằng tay).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _jobId = '01900000-0000-7000-8000-0000000c0001';

PlanJob _job({
  String id = _jobId,
  PlanJobStatus status = PlanJobStatus.running,
  int? optionCount,
  PlanJobFailure? failure,
  PlanCancelReason? cancelReason,
}) => PlanJob(
  id: id,
  tripId: _tripId,
  kind: PlanJobKind.initial,
  status: status,
  optionCount: optionCount,
  failure: failure,
  cancelReason: cancelReason,
);

class _FakeRepo implements PlannerRepository {
  final startReplies = <Result<PlanJob> Function()>[];
  final getReplies = <Result<PlanJob> Function()>[];
  final startKeys = <String>[];
  final getIds = <String>[];

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async {
    startKeys.add(idempotencyKey);
    return startReplies.removeAt(0)();
  }

  @override
  Future<Result<PlanJob>> get(String jobId) async {
    getIds.add(jobId);
    return getReplies.isEmpty ? Ok(_job()) : getReplies.removeAt(0)();
  }
}

class _PendingStart implements PlannerRepository {
  _PendingStart(this.reply);

  final Future<Result<PlanJob>> reply;

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) => reply;

  @override
  Future<Result<PlanJob>> get(String jobId) async => Ok(_job());
}

class _Clock {
  Duration elapsed = Duration.zero;
  final _timers = <_FakeTimer>[];

  DateTime now() => DateTime(2026, 12, 22).add(elapsed);

  Timer create(Duration d, void Function() cb) {
    final t = _FakeTimer(elapsed + d, cb);
    _timers.add(t);
    return t;
  }

  Future<void> advance(Duration d) async {
    final target = elapsed + d;
    while (true) {
      final due = _timers.where((t) => t.isActive && t.at <= target).toList()..sort((a, b) => a.at.compareTo(b.at));
      if (due.isEmpty) break;
      elapsed = due.first.at;
      due.first.fire();
      await pumpEventQueue();
    }
    elapsed = target;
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

class _Harness {
  _Harness() {
    container = ProviderContainer(
      overrides: [
        plannerRepositoryProvider.overrideWithValue(repo),
        planPollConfigProvider.overrideWithValue(
          PlanPollConfig(createTimer: clock.create, now: clock.now, deadline: const Duration(seconds: 90)),
        ),
      ],
    );
    controller.bind(app: app, notify: toasts.add);
  }

  final repo = _FakeRepo();
  final clock = _Clock();
  final app = AppState();
  final toasts = <String>[];
  late final ProviderContainer container;

  PlanJobController get controller => container.read(planJobControllerProvider.notifier);
  PlanJobState get state => container.read(planJobControllerProvider);

  PlanningJob appJob({String? serverTripId = _tripId, String? jobId}) {
    final draft = TripDraft(
      destinations: const [Destination(id: 'd1', name: 'Đà Nẵng', province: '')],
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 3),
      budget: 10000000,
    );
    return PlanningJob(draft: draft, trip: app.previewTrip(draft), serverTripId: serverTripId, jobId: jobId);
  }

  Future<void> tick([int seconds = 2]) => clock.advance(Duration(seconds: seconds));
  void dispose() => container.dispose();
}

void main() {
  late _Harness h;

  setUp(() => h = _Harness());
  tearDown(() => h.dispose());

  test('TC-08 · start lỗi mạng → retry → 500 → retry → 409 IN_PROGRESS → retry → 202 → succeeded: 4 POST cùng một key', () async {
    h.repo.startReplies.addAll([
      () => const Err(OfflineFailure()),
      () => const Err(ServerFailure()),
      () => const Err(ApiFailure(code: 'COMMON_IDEMPOTENCY_IN_PROGRESS')),
      () => Ok(_job(status: PlanJobStatus.queued)),
    ]);
    h.repo.getReplies.addAll([() => Ok(_job()), () => Ok(_job(status: PlanJobStatus.succeeded, optionCount: 2))]);
    final job = h.appJob();

    await h.controller.start(tripId: _tripId, appJob: job);
    expect(h.state, isA<PlanStartFailed>());
    expect(h.app.isPlanning, isFalse, reason: 'chưa có lượt nào: không chặn');
    await h.controller.retryStart();
    expect(h.state, isA<PlanStartFailed>());
    await h.controller.retryStart();
    expect(h.state, isA<PlanStartFailed>());
    await h.controller.retryStart();

    expect(h.repo.startKeys, hasLength(4));
    expect(h.repo.startKeys.toSet(), hasLength(1), reason: 'thử lại giữ nguyên key');
    expect(h.state, isA<PlanRunning>());
    expect(h.app.running, same(job));
    expect(h.app.isPlanning, isTrue);
    expect(job.jobId, _jobId);

    await h.tick();
    expect(h.state, isA<PlanRunning>());
    await h.tick();

    expect(h.state, isA<PlanSucceeded>());
    expect(h.app.running, isNull);
    expect(h.app.results, same(job));
    expect(job.jobId, _jobId);
    expect(job.optionCount, 2);
    expect(job.done, isTrue);
    // Type B (Sang chốt 22/12, TASK-022 FR-T022-1): lượt máy chủ không còn phương án giả; RD-62 tự tải phương án thật.
    expect(job.options, isEmpty);
    expect(h.repo.getIds, [_jobId, _jobId]);
  });

  test('start khi đang chạy cùng chuyến: không gửi POST thứ hai', () async {
    h.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)));
    final job = h.appJob();

    await h.controller.start(tripId: _tripId, appJob: job);
    await h.controller.start(tripId: _tripId, appJob: job);

    expect(h.repo.startKeys, hasLength(1));
  });

  test('TC-09 · failed → retryAfterFailure: POST thứ hai khác key; isPlanning false khi failed, true lại khi lượt mới chạy', () async {
    h.repo.startReplies.addAll([
      () => Ok(_job(status: PlanJobStatus.queued)),
      () => Ok(_job(id: 'job-2', status: PlanJobStatus.queued)),
    ]);
    h.repo.getReplies.add(
      () => Ok(
        _job(
          status: PlanJobStatus.failed,
          failure: const PlanJobFailure(code: 'PLANNER_NO_OPTION', messageVi: 'Chưa tạo được phương án nào.'),
        ),
      ),
    );
    final job = h.appJob();
    await h.controller.start(tripId: _tripId, appJob: job);

    await h.tick();

    final failed = h.state as PlanFailed;
    expect(failed.message, 'Chưa tạo được phương án nào.');
    expect(h.app.isPlanning, isFalse);
    expect(h.app.running, same(job), reason: 'giữ ở running để dòng Trang chủ báo lỗi');
    expect(job.failed, isTrue);
    expect(job.failureMessage, 'Chưa tạo được phương án nào.');
    expect(h.app.results, isNull);

    await h.controller.retryAfterFailure();

    expect(h.repo.startKeys, hasLength(2));
    expect(h.repo.startKeys[1], isNot(h.repo.startKeys[0]));
    expect(h.state, isA<PlanRunning>());
    expect(h.app.isPlanning, isTrue);
    expect(job.failed, isFalse);
    expect(job.jobId, 'job-2');
    h.controller.reset();
  });

  test('TC-10 · đang hỏi thì mất mạng 2 nhịp rồi có mạng: cờ offline bật rồi tắt, không POST thứ hai, jobId không đổi', () async {
    h.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)));
    h.repo.getReplies.addAll([
      () => const Err(OfflineFailure()),
      () => const Err(NetworkFailure()),
      () => Ok(_job()),
      () => Ok(_job(status: PlanJobStatus.succeeded, optionCount: 3)),
    ]);
    await h.controller.start(tripId: _tripId, appJob: h.appJob());

    await h.tick();
    expect((h.state as PlanRunning).offline, isTrue);
    await h.tick();
    expect((h.state as PlanRunning).offline, isTrue);
    await h.tick();
    expect((h.state as PlanRunning).offline, isFalse);
    await h.tick();

    expect(h.state, isA<PlanSucceeded>());
    expect(h.repo.startKeys, hasLength(1));
    expect(h.repo.getIds.toSet(), {_jobId});
  });

  test('5xx khi hỏi: vẫn hỏi tiếp, dải lỗi chung (không phải mất mạng)', () async {
    h.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)));
    h.repo.getReplies.addAll([() => const Err(ServerFailure()), () => Ok(_job(status: PlanJobStatus.succeeded, optionCount: 1))]);
    await h.controller.start(tripId: _tripId, appJob: h.appJob());

    await h.tick();
    final running = h.state as PlanRunning;
    expect(running.pollError, isA<ServerFailure>());
    expect(running.offline, isFalse);
    await h.tick();

    expect(h.state, isA<PlanSucceeded>());
  });

  group('TC-11 · kết thúc khác', () {
    test('cancelled: dừng hỏi, running null, không có results, không báo', () async {
      h.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)));
      h.repo.getReplies.add(() => Ok(_job(status: PlanJobStatus.cancelled, cancelReason: PlanCancelReason.tripChanged)));
      final job = h.appJob();
      await h.controller.start(tripId: _tripId, appJob: job);
      h.controller.detach();

      await h.tick();
      await h.tick(20);

      expect(h.state, isA<PlanCancelled>());
      expect(h.app.running, isNull);
      expect(h.app.results, isNull);
      expect(h.repo.getIds, hasLength(1));
      expect(h.toasts, isEmpty);
    });

    test('404 PLANNER_JOB_NOT_FOUND khi hỏi: dừng, running null, state lost', () async {
      h.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)));
      h.repo.getReplies.add(() => const Err(ApiFailure(code: 'PLANNER_JOB_NOT_FOUND')));
      await h.controller.start(tripId: _tripId, appJob: h.appJob());

      await h.tick();
      await h.tick(20);

      expect(h.state, isA<PlanLost>());
      expect(h.app.running, isNull);
      expect(h.app.results, isNull);
      expect(h.repo.getIds, hasLength(1));
    });

    test('401 khi hỏi (đăng xuất giữa chừng): dừng, về rảnh, running null, không báo', () async {
      h.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)));
      h.repo.getReplies.add(() => const Err(UnauthenticatedFailure(code: 'AUTH_TOKEN_EXPIRED')));
      await h.controller.start(tripId: _tripId, appJob: h.appJob());
      h.controller.detach();

      await h.tick();
      await h.tick(20);

      expect(h.state, isA<PlanIdle>());
      expect(h.app.running, isNull);
      expect(h.app.results, isNull);
      expect(h.repo.getIds, hasLength(1));
      expect(h.toasts, isEmpty);
    });
  });

  group('TC-17 · báo khi màn chờ đã đóng', () {
    test('succeeded khi không còn xem: không tự chuyển, báo "{tên chuyến}: đã có N phương án"', () async {
      h.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)));
      h.repo.getReplies.add(() => Ok(_job(status: PlanJobStatus.succeeded, optionCount: 3)));
      await h.controller.start(tripId: _tripId, appJob: h.appJob());
      h.controller.detach();

      await h.tick();

      expect(h.toasts, ['Đà Nẵng: đã có 3 phương án']);
      expect(h.app.results, isNotNull);
    });

    test('failed khi không còn xem: báo "{tên chuyến}: Chưa lên được lịch trình"', () async {
      h.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)));
      h.repo.getReplies.add(() => Ok(_job(status: PlanJobStatus.failed, failure: const PlanJobFailure(code: 'X'))));
      await h.controller.start(tripId: _tripId, appJob: h.appJob());
      h.controller.detach();

      await h.tick();

      expect(h.toasts, ['Đà Nẵng: Chưa lên được lịch trình']);
      expect(h.app.isPlanning, isFalse);
    });

    test('gửi POST lỗi khi đã thu nhỏ: báo "{tên chuyến}: Chưa lên được lịch trình", không chặn lượt khác', () async {
      h.repo.startReplies.add(() => const Err(OfflineFailure()));
      final pending = h.controller.start(tripId: _tripId, appJob: h.appJob());
      h.controller.detach();
      await pending;

      expect(h.toasts, ['Đà Nẵng: Chưa lên được lịch trình']);
      expect(h.app.isPlanning, isFalse);
    });

    test('còn xem thì không báo', () async {
      h.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)));
      h.repo.getReplies.add(() => Ok(_job(status: PlanJobStatus.succeeded, optionCount: 3)));
      await h.controller.start(tripId: _tripId, appJob: h.appJob());

      await h.tick();

      expect(h.toasts, isEmpty);
    });
  });

  group('TC-22 · hết giờ phía app', () {
    test('hỏi mãi running quá 90 giây: timedOut; pollNow hỏi tiếp cùng jobId, không POST', () async {
      h.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)));
      final job = h.appJob();
      await h.controller.start(tripId: _tripId, appJob: job);

      await h.tick(100);

      expect((h.state as PlanRunning).timedOut, isTrue);
      final calls = h.repo.getIds.length;
      await h.tick(30);
      expect(h.repo.getIds, hasLength(calls), reason: 'quá giờ thì ngừng gọi GET');

      h.repo.getReplies.add(() => Ok(_job(status: PlanJobStatus.succeeded, optionCount: 1)));
      h.controller.pollNow();
      await pumpEventQueue();

      expect(h.state, isA<PlanSucceeded>());
      expect(h.repo.startKeys, hasLength(1));
      expect(h.repo.getIds.toSet(), {_jobId});
    });
  });

  group('TC-23 · attach', () {
    test('(a) lượt thật đang chạy, controller chưa giữ jobId: chỉ GET, không POST, trạng thái running', () async {
      h.repo.getReplies.add(() => Ok(_job()));
      final job = h.appJob(jobId: _jobId);

      h.controller.attach(job);
      expect(h.state, isA<PlanRunning>());
      expect(h.app.running, same(job));

      await h.tick();

      expect(h.repo.startKeys, isEmpty);
      expect(h.repo.getIds, [_jobId]);
      expect(h.state, isA<PlanRunning>());
      h.controller.reset();
    });

    test('(b) controller đang giữ đúng jobId đó: không làm gì thêm', () async {
      h.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)));
      final job = h.appJob();
      await h.controller.start(tripId: _tripId, appJob: job);
      final before = h.state;

      h.controller.attach(job);
      await pumpEventQueue();

      expect(h.state, same(before));
      expect(h.repo.startKeys, hasLength(1));
      expect(h.repo.getIds, isEmpty);
      h.controller.reset();
    });

    test('lượt đã xong bị RD-62 đặt lại để "Lên lịch lại" (done = false): POST lượt mới với key mới', () async {
      h.repo.startReplies.addAll([
        () => Ok(_job(status: PlanJobStatus.queued)),
        () => Ok(_job(id: 'job-2', status: PlanJobStatus.queued)),
      ]);
      h.repo.getReplies.add(() => Ok(_job(status: PlanJobStatus.succeeded, optionCount: 2)));
      final job = h.appJob();
      await h.controller.start(tripId: _tripId, appJob: job);
      await h.tick();
      expect(h.state, isA<PlanSucceeded>());

      job.done = false;
      h.controller.attach(job);
      await pumpEventQueue();

      expect(h.repo.startKeys, hasLength(2));
      expect(h.repo.startKeys[1], isNot(h.repo.startKeys[0]));
      expect(job.jobId, 'job-2');
      expect(h.state, isA<PlanRunning>());
      h.controller.reset();
    });

    test('lượt đã failed (từ Trang chủ): sang failed, không POST, không GET', () async {
      final job = h.appJob(jobId: _jobId)
        ..failed = true
        ..failureMessage = 'Lỗi của máy chủ';
      h.app.running = job;

      h.controller.attach(job);
      await h.tick(10);

      final failed = h.state as PlanFailed;
      expect(failed.message, 'Lỗi của máy chủ');
      expect(h.repo.startKeys, isEmpty);
      expect(h.repo.getIds, isEmpty);
    });
  });

  group('TASK-085 TC-10 · 202 bỏ kết quả chờ của đúng chuyến đó', () {
    for (final (name, otherTrip) in [('results của A: rỗng', false), ('results của B: giữ', true)]) {
      test(name, () async {
        final reply = Completer<Result<PlanJob>>();
        final repo = _PendingStart(reply.future);
        final container = ProviderContainer(overrides: [plannerRepositoryProvider.overrideWithValue(repo)]);
        addTearDown(container.dispose);
        final app = AppState();
        final controller = container.read(planJobControllerProvider.notifier)..bind(app: app, notify: (_) {});
        final ready = h.appJob(serverTripId: otherTrip ? 'trip-b' : _tripId, jobId: 'job-old')..done = true;
        app.results = ready;

        final pending = controller.start(tripId: _tripId, appJob: h.appJob());
        expect(app.results, same(ready), reason: 'chưa có 202 thì chưa bỏ gì');
        reply.complete(Ok(_job(status: PlanJobStatus.queued)));
        await pending;

        expect(app.results, otherTrip ? same(ready) : isNull);
        controller.reset();
      });
    }

    test('202 đã succeeded ngay: kết quả chờ là lượt mới, không bị bỏ theo lượt cũ', () async {
      h.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.succeeded, optionCount: 3)));
      h.app.results = h.appJob(jobId: 'job-old')..done = true;
      final job = h.appJob();

      await h.controller.start(tripId: _tripId, appJob: job);

      expect(h.app.results, same(job));
    });

    test('POST lỗi: giữ kết quả chờ', () async {
      h.repo.startReplies.add(() => const Err(OfflineFailure()));
      final ready = h.appJob(jobId: 'job-old')..done = true;
      h.app.results = ready;

      await h.controller.start(tripId: _tripId, appJob: h.appJob());

      expect(h.app.results, same(ready));
    });
  });
}
