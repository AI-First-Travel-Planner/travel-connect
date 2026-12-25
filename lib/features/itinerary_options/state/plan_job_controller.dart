import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
import '../../../core/jobs/job_poller.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/network/uuid_v7.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/plan_job.dart';
import '../domain/planner_repository.dart';

/// Provider nền: mặc định ném lỗi để quên override là biết ngay. Gắn ở `data_overrides.dart`.
final plannerRepositoryProvider = Provider<PlannerRepository>(
  (ref) => throw UnimplementedError('plannerRepositoryProvider chưa được override'),
);

/// Nhịp hỏi và mốc hết giờ phía app. Test thay bằng hẹn giờ giả.
class PlanPollConfig {
  const PlanPollConfig({
    this.interval = const Duration(seconds: 2),
    // 90 giây tính từ `202`: máy chủ dừng lượt ở 55 giây (OQ-22), cộng dư cho mạng chậm. Suy luận, chưa đo (A2).
    this.deadline = const Duration(seconds: 90),
    this.createTimer = Timer.new,
    this.now = DateTime.now,
  });

  final Duration interval;
  final Duration deadline;
  final PollTimerFactory createTimer;
  final DateTime Function() now;
}

final planPollConfigProvider = Provider<PlanPollConfig>((ref) => const PlanPollConfig());

/// Trạng thái lượt lên lịch ở RD-61 (TASK-021 FR-T021-3).
sealed class PlanJobState {
  const PlanJobState();
}

final class PlanIdle extends PlanJobState {
  const PlanIdle();
}

/// Đang gửi `POST`, chưa có lượt.
final class PlanStarting extends PlanJobState {
  const PlanStarting();
}

/// Gửi `POST` không được. [retryable]: "Thử lại" gửi lại cùng key; ngược lại là lỗi nghiệp vụ, chỉ về Trang chủ.
final class PlanStartFailed extends PlanJobState {
  const PlanStartFailed(this.failure);

  final Failure failure;

  bool get isOffline => failure is OfflineFailure || failure is NetworkFailure;

  bool get retryable => switch (failure) {
    OfflineFailure() || NetworkFailure() || ServerFailure() || UnauthenticatedFailure() => true,
    ApiFailure(:final code) => code == 'COMMON_IDEMPOTENCY_IN_PROGRESS' || code == 'COMMON_IDEMPOTENCY_KEY_REQUIRED',
  };

  /// Lỗi nghiệp vụ có câu của máy chủ thì hiện câu đó; còn lại màn dùng câu chung.
  String? get serverMessage => retryable ? null : failure.displayMessage;
}

/// Lượt đang chạy (`queued`, `running` hoặc giá trị lạ). [pollError]: lần hỏi gần nhất lỗi nhưng vẫn hỏi tiếp.
final class PlanRunning extends PlanJobState {
  const PlanRunning(this.jobId, {this.job, this.pollError, this.timedOut = false});

  final String jobId;
  final PlanJob? job;
  final Failure? pollError;

  /// Quá mốc hết giờ phía app mà lượt chưa xong; đã dừng hỏi, chờ "Thử lại".
  final bool timedOut;

  bool get offline => pollError is OfflineFailure || pollError is NetworkFailure;
}

final class PlanSucceeded extends PlanJobState {
  const PlanSucceeded(this.jobId, {this.optionCount});

  final String jobId;
  final int? optionCount;
}

final class PlanFailed extends PlanJobState {
  const PlanFailed(this.jobId, {this.message});

  final String jobId;

  /// `failure.messageVi` của máy chủ; `null` thì màn hiện câu chung.
  final String? message;
}

final class PlanCancelled extends PlanJobState {
  const PlanCancelled(this.jobId);

  final String jobId;
}

/// Máy chủ không còn lượt này (`404 PLANNER_JOB_NOT_FOUND`).
final class PlanLost extends PlanJobState {
  const PlanLost(this.failure);

  final Failure failure;
}

/// Không `autoDispose`: lượt phải sống tiếp khi màn chờ đã đóng (§11 Q9).
final planJobControllerProvider = NotifierProvider<PlanJobController, PlanJobState>(PlanJobController.new);

/// Điều khiển một lượt lên lịch: gửi `POST plan-jobs`, hỏi `GET plan-jobs/{id}`, ghi kết quả vào [AppState] cho dòng
/// chuyến ở Trang chủ và báo khi màn chờ đã đóng.
class PlanJobController extends Notifier<PlanJobState> {
  AppState? _app;
  void Function(String message)? _notify;
  bool _viewing = false;

  PlanningJob? _appJob;
  String? _tripId;
  String? _jobId;
  String? _key;
  JobPoller<PlanJob>? _poller;

  /// Tăng khi bắt đầu hoặc bỏ lượt: kết quả của `POST` cũ đến muộn thì bị bỏ.
  int _epoch = 0;

  @override
  PlanJobState build() {
    ref.onDispose(() => _poller?.stop());
    return const PlanIdle();
  }

  /// Màn chờ đang xem: [app] nhận kết quả, [notify] báo khi lượt kết thúc mà màn đã đóng.
  void bind({required AppState app, required void Function(String message) notify}) {
    _app = app;
    _notify = notify;
    _viewing = true;
  }

  /// Màn chờ đóng: tắt cờ "đang xem", giữ hàm báo để lượt kết thúc sau đó vẫn báo được.
  void detach() => _viewing = false;

  /// Gửi lượt mới cho chuyến [tripId]. Đang chạy lượt của đúng chuyến này thì bỏ qua.
  Future<void> start({required String tripId, required PlanningJob appJob}) async {
    if (_tripId == tripId && (state is PlanStarting || state is PlanRunning)) return;
    _stopPolling();
    _epoch++;
    _appJob = appJob;
    _tripId = tripId;
    _jobId = null;
    _key = generateUuidV7();
    await _post();
  }

  /// "Thử lại" sau lỗi gửi: **cùng key**, để máy chủ nhận ra bản trùng nếu lần trước thực ra đã tới.
  Future<void> retryStart() async {
    if (state is! PlanStartFailed || _appJob == null || _key == null) return;
    await _post();
  }

  /// "Thử lại" sau lượt `failed`: lượt mới, **key mới** (AC-AI-19.9).
  Future<void> retryAfterFailure() async {
    if (_appJob == null || _tripId == null) return;
    _stopPolling();
    _epoch++;
    _jobId = null;
    _key = generateUuidV7();
    await _post();
  }

  /// "Thử lại" khi mất mạng hoặc hết giờ phía app: hỏi ngay, **cùng `jobId`**, không tạo lượt mới.
  void pollNow() {
    final current = state;
    if (current is! PlanRunning) return;
    final poller = _poller;
    if (poller == null) return;
    if (current.timedOut) {
      state = PlanRunning(current.jobId, job: current.job);
      poller.start();
    }
    poller.pollNow();
  }

  /// Gắn vào lượt thật đã có (mở lại từ Trang chủ). Không bao giờ `POST` lượt mới trừ khi người dùng làm lại lượt đã xong.
  void attach(PlanningJob job) {
    final jobId = job.jobId;
    if (jobId == null) return;
    if (_jobId == jobId && _appJob != null) {
      if (state is PlanSucceeded && !job.done && job.serverTripId != null) {
        // Lượt đã xong bị đặt lại `done = false` thì gửi lượt mới. RD-62 không dùng nhánh này (TASK-085 §6).
        unawaited(start(tripId: job.serverTripId!, appJob: job));
      }
      return;
    }
    _stopPolling();
    _epoch++;
    _appJob = job;
    _tripId = job.serverTripId;
    _jobId = jobId;
    _key = null;
    if (job.failed) {
      state = PlanFailed(jobId, message: job.failureMessage);
      return;
    }
    _app?.beginPlanning(job);
    state = PlanRunning(jobId);
    _startPolling(jobId);
  }

  /// Bỏ mọi thứ đang giữ, về rảnh. Không đụng [AppState].
  void reset() {
    _stopPolling();
    _epoch++;
    _appJob = null;
    _tripId = null;
    _jobId = null;
    _key = null;
    state = const PlanIdle();
  }

  /// Hết phiên đăng nhập: bỏ lượt đang chạy như khi hỏi gặp `401`, và buông [AppState] của phiên cũ.
  void endSession() {
    final job = _appJob;
    if (job != null) _app?.endPlanning(job);
    reset();
    _app = null;
    _notify = null;
    _viewing = false;
  }

  Future<void> _post() async {
    final job = _appJob!;
    final tripId = _tripId!;
    final key = _key!;
    final epoch = _epoch;
    state = const PlanStarting();
    _app?.beginPlanning(job);

    Result<PlanJob> result;
    try {
      result = await ref.read(plannerRepositoryProvider).start(tripId, idempotencyKey: key);
    } catch (_) {
      // Lỗi bất ngờ: không để trạng thái kẹt ở "đang gửi", không ném xuyên lớp (rule 04).
      result = const Err(ServerFailure());
    }
    if (!ref.mounted || epoch != _epoch) return;

    switch (result) {
      case Ok(:final value):
        // `202`: máy chủ đã xoá phương án cũ của chuyến. Bỏ trước `_handle` để không xoá nhầm lượt vừa xong.
        _app?.dropResults(tripId);
        _jobId = value.id;
        job.jobId = value.id;
        state = PlanRunning(value.id, job: value);
        _handle(value);
        if (!value.isTerminal) _startPolling(value.id);
      case Err(:final failure):
        _app?.endPlanning(job);
        state = PlanStartFailed(failure);
        // Đã thu nhỏ trong lúc gửi: không để lượt biến mất không một lời.
        if (!_viewing) _notify?.call(L10n.planningFailedToast(job.trip.title));
    }
  }

  void _startPolling(String jobId) {
    final config = ref.read(planPollConfigProvider);
    _poller?.stop();
    _poller = JobPoller<PlanJob>(
      poll: () => ref.read(plannerRepositoryProvider).get(jobId),
      isTerminal: (job) => job.isTerminal,
      onResult: _onPoll,
      stopOn: (failure) => failure is UnauthenticatedFailure || _isJobGone(failure),
      onTimeout: _onTimeout,
      interval: config.interval,
      deadline: config.deadline,
      createTimer: config.createTimer,
      now: config.now,
    )..start();
  }

  void _stopPolling() {
    _poller?.stop();
    _poller = null;
  }

  static bool _isJobGone(Failure failure) => failure is ApiFailure && failure.code == 'PLANNER_JOB_NOT_FOUND';

  void _onPoll(Result<PlanJob> result) {
    if (!ref.mounted) return;
    switch (result) {
      case Ok(:final value):
        _handle(value);
      case Err(:final failure):
        final job = _appJob;
        if (failure is UnauthenticatedFailure) {
          // Phiên hết hạn hoặc đã đăng xuất: dừng, không báo gì (luồng TASK-015 lo phần đăng nhập lại).
          if (job != null) _app?.endPlanning(job);
          _epoch++;
          _appJob = null;
          _tripId = null;
          _jobId = null;
          state = const PlanIdle();
        } else if (_isJobGone(failure)) {
          if (job != null) _app?.endPlanning(job);
          state = PlanLost(failure);
        } else if (state case PlanRunning(:final jobId, :final job)) {
          state = PlanRunning(jobId, job: job, pollError: failure);
        }
    }
  }

  void _onTimeout() {
    if (!ref.mounted) return;
    if (state case PlanRunning(:final jobId, :final job)) {
      state = PlanRunning(jobId, job: job, timedOut: true);
    }
  }

  void _handle(PlanJob job) {
    final appJob = _appJob;
    if (appJob == null) return;
    switch (job.status) {
      case PlanJobStatus.succeeded:
        _succeed(appJob, job);
      case PlanJobStatus.failed:
        final message = job.failure?.displayMessage;
        state = PlanFailed(job.id, message: message);
        _app?.failPlanning(appJob, message: message);
        if (!_viewing) _notify?.call(L10n.planningFailedToast(appJob.trip.title));
      case PlanJobStatus.cancelled:
        // Chuyến đổi hoặc bị xoá: lượt cũ bỏ, kết quả không hiện, không báo (AC-AI-19.10, 19.11).
        state = PlanCancelled(job.id);
        _app?.endPlanning(appJob);
      case PlanJobStatus.queued || PlanJobStatus.running || PlanJobStatus.unknown:
        state = PlanRunning(job.id, job: job);
    }
  }

  void _succeed(PlanningJob appJob, PlanJob job) {
    // RD-62 tự đọc phương án theo `jobId` (TASK-022 FR-T022-1) nên bỏ phương án đang giữ.
    appJob
      ..jobId = job.id
      ..optionCount = job.optionCount
      ..options = const []
      ..done = true;
    state = PlanSucceeded(job.id, optionCount: job.optionCount);
    _app?.finishPlanning(appJob);
    if (!_viewing) _notify?.call(L10n.planningDoneToastFor(appJob.trip.title, job.optionCount));
  }
}
