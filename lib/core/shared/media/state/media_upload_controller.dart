import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../jobs/job_poller.dart';
import '../../../media/image_sanitizer.dart';
import '../../../media/image_source_client.dart';
import '../../../media/photo_library.dart';
import '../../../network/uuid_v7.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/media_object.dart';
import '../domain/media_repository.dart';

final mediaRepositoryProvider = Provider<MediaRepository>(
  (ref) => throw UnimplementedError('mediaRepositoryProvider chưa được override'),
);

/// Nhịp và mốc giờ của luồng tải. Test thay bằng đồng hồ giả.
class MediaUploadTiming {
  const MediaUploadTiming({
    this.pollInterval = const Duration(seconds: 2),
    this.checkDeadline = const Duration(seconds: 60),
    this.completeRetryDelay = const Duration(seconds: 2),
    this.createTimer = Timer.new,
    this.now = DateTime.now,
  });

  final Duration pollInterval;

  /// Tính từ lúc `complete` trả về, trùng hạn kiểm nội dung của Backend (`media-api.md` §2.2).
  final Duration checkDeadline;
  final Duration completeRetryDelay;
  final PollTimerFactory createTimer;
  final DateTime Function() now;
}

final mediaUploadTimingProvider = Provider<MediaUploadTiming>((ref) => const MediaUploadTiming());

sealed class MediaUploadState {
  const MediaUploadState();
}

final class MediaUploadIdle extends MediaUploadState {
  const MediaUploadIdle();
}

/// Đang mở thư viện hoặc máy ảnh.
final class MediaPicking extends MediaUploadState {
  const MediaPicking();
}

/// Đang bỏ EXIF, thu nhỏ trên máy.
final class MediaPreparing extends MediaUploadState {
  const MediaPreparing();
}

/// Đang xin chữ ký và tải lên kho.
final class MediaUploading extends MediaUploadState {
  const MediaUploading();
}

/// Đang báo xong và chờ kiểm nội dung.
final class MediaChecking extends MediaUploadState {
  const MediaChecking();
}

/// Dùng được: gửi `media.mediaId` cho endpoint gắn ảnh.
final class MediaUploadReady extends MediaUploadState {
  const MediaUploadReady(this.media);

  final MediaObject media;
}

/// Ảnh bị từ chối, phải chọn ảnh khác. [reason] `null` là lý do app chưa biết.
final class MediaUploadRejected extends MediaUploadState {
  const MediaUploadRejected(this.reason);

  final RejectionReason? reason;
}

/// Kho hoặc bước kiểm không xử lý được. [reason] `null` là lý do app chưa biết.
final class MediaUploadFailed extends MediaUploadState {
  const MediaUploadFailed(this.reason);

  final FailureReason? reason;
}

/// Dừng vì lỗi ở máy, ở kho hoặc khi gọi Backend.
final class MediaUploadStopped extends MediaUploadState {
  const MediaUploadStopped(this.error);

  final MediaUploadError error;
}

/// `autoDispose`: màn gọi phải `watch` hoặc `listen`; màn đóng thì ngừng hỏi (ảnh dở tự dọn sau 24 giờ, §1.3).
final mediaUploadControllerProvider = NotifierProvider.autoDispose<MediaUploadController, MediaUploadState>(
  MediaUploadController.new,
);

/// Lượt tải riêng cho từng ảnh khi một màn tải nhiều ảnh (TASK-190). Khoá là một `Object()` mới cho mỗi lượt.
final mediaUploadSlotProvider = NotifierProvider.autoDispose.family<MediaUploadController, MediaUploadState, Object>(
  (_) => MediaUploadController(),
);

/// Một ảnh từ lúc chọn tới khi có `mediaId` dùng được (TASK-151, FR-T151-1 → 5).
class MediaUploadController extends Notifier<MediaUploadState> {
  /// Tăng khi huỷ hoặc màn đóng: việc của lượt cũ về muộn thì bị bỏ.
  int _generation = 0;
  Future<void> _tail = Future.value();

  /// Kết thúc ngay bước đang chờ giờ (hẹn gọi lại, hỏi trạng thái).
  void Function()? _abortWait;

  /// Ảnh đã làm sạch, giữ trong bộ nhớ để [retry] không phải chọn lại.
  ({MediaKind kind, SanitizedImage image})? _pending;

  /// Key của lần xin chữ ký chưa có trả lời: thử lại phải gửi đúng key đó (rule 04).
  String? _signKey;

  /// Byte JPEG của ảnh đang tải, cho màn gọi xem trước. `null` khi chưa làm sạch xong, đã `ready` hoặc bị từ chối.
  Uint8List? get previewBytes => _pending?.image.bytes;

  @override
  MediaUploadState build() {
    ref.onDispose(_stop);
    return const MediaUploadIdle();
  }

  /// Mở [origin], rồi làm sạch và tải ảnh đã chọn. Đang có lượt khác thì chờ lượt đó xong.
  Future<void> pickAndUpload({required MediaKind kind, required ImageOrigin origin}) => _enqueue((run) async {
    _forget();
    state = const MediaPicking();
    final picked = await ref.read(imageSourceClientProvider).pick(origin);
    if (run != _generation) return;
    switch (picked) {
      case ImagePickCancelled():
        state = const MediaUploadIdle();
        return;
      case ImagePickDenied():
        state = const MediaUploadStopped(MediaIssue(MediaUploadIssue.cameraDenied));
        return;
      case ImagePickFailed():
        state = const MediaUploadStopped(MediaIssue(MediaUploadIssue.pickerFailed));
        return;
      case ImagePicked(:final path):
        await _cleanAndUpload(run, kind, () => ref.read(imageSanitizerProvider).sanitize(path));
    }
  });

  /// Làm sạch và tải ảnh đã chọn ở lưới ảnh, [path] từ `PhotoLibrary.originPath` (TASK-178). Nhận luôn phần giữ
  /// [PhotoCache] của nơi gọi: làm sạch xong, hoặc lượt này bị huỷ, thì thả và dọn.
  Future<void> uploadFile({required MediaKind kind, required String path}) async {
    final cache = ref.read(photoCacheProvider);
    void done() => cache
      ..clear()
      ..release();
    var started = false;
    await _enqueue((run) {
      started = true;
      _forget();
      final sanitizer = ref.read(imageSanitizerProvider);
      return _cleanAndUpload(run, kind, () => sanitizer.sanitize(path).whenComplete(done));
    });
    if (!started) done();
  }

  /// Tải ảnh nơi gọi đã làm sạch (TASK-190).
  Future<void> uploadPrepared({required MediaKind kind, required SanitizedImage image}) => _enqueue((run) async {
    _forget();
    _pending = (kind: kind, image: image);
    await _upload(run);
  });

  Future<void> _cleanAndUpload(int run, MediaKind kind, Future<ImageSanitizeOutcome> Function() clean) async {
    state = const MediaPreparing();
    final cleaned = await clean();
    if (run != _generation) return;
    switch (cleaned) {
      case ImageNotSanitized(:final error):
        state = MediaUploadStopped(MediaIssue(_issueOf(error)));
      case SanitizedImage():
        _pending = (kind: kind, image: cleaned);
        await _upload(run);
    }
  }

  /// Tải lại ảnh vừa chọn từ bước xin chữ ký. Không còn ảnh (chưa chọn, đã xong, bị từ chối) thì không làm gì.
  Future<void> retry() => _enqueue((run) async {
    if (_pending != null) await _upload(run);
  });

  /// Bỏ lượt đang chạy và các lượt đang chờ. Không gọi `DELETE`: ảnh dở tự dọn.
  void cancel() {
    _stop();
    state = const MediaUploadIdle();
  }

  Future<void> _enqueue(Future<void> Function(int run) body) async {
    final run = _generation;
    final previous = _tail;
    final done = Completer<void>();
    _tail = done.future;
    await previous;
    try {
      if (run == _generation) await body(run);
    } finally {
      done.complete();
    }
  }

  Future<void> _upload(int run) async {
    final (:kind, :image) = _pending!;
    final repository = ref.read(mediaRepositoryProvider);
    final timing = ref.read(mediaUploadTimingProvider);
    state = const MediaUploading();

    var signed = await _sign(repository, kind, image);
    if (run != _generation) return;
    // Chữ ký cũ (key gửi lại sau lâu) thì xin lại đúng một lần; đồng hồ máy chạy sai cũng không lặp mãi.
    if (signed case Ok(:final value) when !timing.now().isBefore(value.ticket.expiresAt)) {
      signed = await _sign(repository, kind, image);
      if (run != _generation) return;
    }
    if (signed case Err(:final failure)) {
      state = MediaUploadStopped(MediaRequestFailed(failure));
      return;
    }
    final (:media, :ticket) = (signed as Ok<({MediaObject media, MediaUploadTicket ticket})>).value;

    final sendError = await repository.sendBytes(ticket, image.bytes);
    if (run != _generation) return;
    if (sendError != null) {
      state = MediaUploadStopped(sendError);
      return;
    }

    state = const MediaChecking();
    final result = await _confirm(run, repository, timing, media.mediaId);
    if (run != _generation || result == null) return;
    if (result is MediaUploadReady || result is MediaUploadRejected) _forget();
    state = result;
  }

  Future<Result<({MediaObject media, MediaUploadTicket ticket})>> _sign(
    MediaRepository repository,
    MediaKind kind,
    SanitizedImage image,
  ) async {
    final key = _signKey ??= generateUuidV7();
    final result = await repository.requestUpload(
      kind: kind,
      contentType: image.contentType,
      sizeBytes: image.sizeBytes,
      idempotencyKey: key,
    );
    final unanswered = result is Err<({MediaObject media, MediaUploadTicket ticket})> && _isTransient(result.failure);
    if (!unanswered && _signKey == key) _signKey = null;
    return result;
  }

  /// Báo đã tải xong rồi chờ kết quả kiểm. `null` khi bị huỷ giữa chừng.
  Future<MediaUploadState?> _confirm(
    int run,
    MediaRepository repository,
    MediaUploadTiming timing,
    String mediaId,
  ) async {
    final key = generateUuidV7();
    var completed = await repository.complete(mediaId, idempotencyKey: key);
    if (run != _generation) return null;
    if (completed case Err(:final failure) when _canCompleteAgain(failure)) {
      await _wait(timing);
      if (run != _generation) return null;
      completed = await repository.complete(mediaId, idempotencyKey: key);
      if (run != _generation) return null;
    }
    return switch (completed) {
      Err(:final failure) => MediaUploadStopped(MediaRequestFailed(failure)),
      Ok(:final value) => _finalState(value) ?? await _poll(repository, timing, mediaId),
    };
  }

  Future<void> _wait(MediaUploadTiming timing) {
    final done = Completer<void>();
    final timer = timing.createTimer(timing.completeRetryDelay, done.complete);
    _abortWait = () {
      timer.cancel();
      if (!done.isCompleted) done.complete();
    };
    return done.future;
  }

  Future<MediaUploadState?> _poll(MediaRepository repository, MediaUploadTiming timing, String mediaId) {
    final done = Completer<MediaUploadState?>();
    final poller = JobPoller<MediaObject>(
      poll: () => repository.fetch(mediaId),
      isTerminal: (media) => media.status.isFinal,
      stopOn: _stopsPolling,
      onResult: (result) {
        final end = switch (result) {
          Ok(:final value) => _finalState(value),
          Err(:final failure) => _stopsPolling(failure) ? MediaUploadStopped(MediaRequestFailed(failure)) : null,
        };
        if (end != null && !done.isCompleted) done.complete(end);
      },
      onTimeout: () => done.complete(const MediaUploadStopped(MediaIssue(MediaUploadIssue.checkTimeout))),
      interval: timing.pollInterval,
      deadline: timing.checkDeadline,
      createTimer: timing.createTimer,
      now: timing.now,
    )..start();
    _abortWait = () {
      poller.stop();
      if (!done.isCompleted) done.complete(null);
    };
    return done.future;
  }

  void _stop() {
    _generation++;
    _tail = Future.value();
    _forget();
    _abortWait?.call();
    _abortWait = null;
  }

  void _forget() {
    _pending = null;
    _signKey = null;
  }

  static MediaUploadState? _finalState(MediaObject media) => switch (media.status) {
    MediaStatus.ready => MediaUploadReady(media),
    MediaStatus.rejected => MediaUploadRejected(media.rejectionReason),
    MediaStatus.failed => MediaUploadFailed(media.failureReason),
    MediaStatus.awaitingUpload || MediaStatus.processing => null,
  };

  static bool _stopsPolling(Failure failure) => failure is ApiFailure || failure is UnauthenticatedFailure;

  static bool _isTransient(Failure failure) =>
      failure is OfflineFailure || failure is NetworkFailure || failure is ServerFailure;

  /// `503` và mất mạng: gọi lại `complete` cùng key là an toàn (§2.2).
  static bool _canCompleteAgain(Failure failure) => switch (failure) {
    OfflineFailure() || NetworkFailure() => true,
    ServerFailure(:final code) => code == 'COMMON_SERVICE_UNAVAILABLE',
    ApiFailure() || UnauthenticatedFailure() => false,
  };

  static MediaUploadIssue _issueOf(ImageSanitizeError error) => switch (error) {
    ImageSanitizeError.tooLarge => MediaUploadIssue.tooLarge,
    ImageSanitizeError.unsupported => MediaUploadIssue.unsupported,
    ImageSanitizeError.metadataNotRemoved => MediaUploadIssue.metadataNotRemoved,
  };
}
