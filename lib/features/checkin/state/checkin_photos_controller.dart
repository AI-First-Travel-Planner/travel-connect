import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/media/image_sanitizer.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/media/domain/media_object.dart';
import '../../../core/shared/media/state/media_upload_controller.dart';
import '../domain/checkin_photo.dart';

/// Số ảnh tải cùng lúc (TASK-190 §6.1).
const _maxParallel = 2;

/// Một lần mở luồng check-in: mọi bước dùng chung một đối tượng để thấy cùng danh sách ảnh.
class CheckinPhotoSession {
  CheckinPhotoSession({this.existing = const []});

  /// Ảnh đã có của bài đang sửa.
  final List<CheckinPhoto> existing;
}

/// [overLimit]: có ảnh bị bỏ vì quá [maxCheckinPhotos]. [issues]: lý do của từng ảnh không làm sạch được.
typedef CheckinAddResult = ({bool overLimit, List<CheckinPhotoIssue> issues});

typedef _Slot = NotifierProvider<MediaUploadController, MediaUploadState>;

/// `autoDispose`: đóng hết các màn của luồng thì ngừng tải và bỏ ảnh khỏi bộ nhớ.
final checkinPhotosControllerProvider = NotifierProvider.autoDispose
    .family<CheckinPhotosController, List<CheckinPhoto>, CheckinPhotoSession>(CheckinPhotosController.new);

/// Ảnh của bài check-in theo thứ tự đăng, và lượt tải của từng ảnh (TASK-190). Mỗi ảnh đi qua một [MediaUploadController]
/// riêng. Ảnh đã tải mà bị bỏ thì không gọi `DELETE`: kho tự xoá sau 24 giờ (`media-api.md` §1.3).
class CheckinPhotosController extends Notifier<List<CheckinPhoto>> {
  CheckinPhotosController(this._session);

  final CheckinPhotoSession _session;
  int _lastId = 0;

  /// Lượt tải của từng ảnh. Giữ lại khi lỗi, để thử lại gửi đúng `Idempotency-Key` cũ.
  final _slots = <String, ({_Slot provider, ProviderSubscription<MediaUploadState> subscription})>{};
  final _waiting = <String>[];
  final _running = <String>{};
  ({CheckinPhoto photo, int index})? _removed;

  @override
  List<CheckinPhoto> build() => _session.existing;

  /// Danh sách khác lúc mở màn.
  bool get isChanged => !listEquals([for (final p in state) p.id], [for (final p in _session.existing) p.id]);

  /// Nối ảnh vào cuối rồi bỏ vị trí, thu nhỏ từng ảnh. [paths] là tệp gốc còn EXIF, nơi gọi dọn sau khi hàm xong.
  Future<CheckinAddResult> add(List<String> paths) async {
    if (!ref.mounted) return (overLimit: false, issues: const <CheckinPhotoIssue>[]);
    final accepted = [
      for (final path in paths.take(maxCheckinPhotos - state.length)) (id: 'moi-${++_lastId}', path: path),
    ];
    state = [...state, for (final entry in accepted) CheckinPhoto.picked(entry.id)];
    final sanitizer = ref.read(imageSanitizerProvider);
    final issues = <CheckinPhotoIssue>[];
    for (final (:id, :path) in accepted) {
      final cleaned = await sanitizer.sanitize(path);
      if (!ref.mounted) break;
      switch (cleaned) {
        case SanitizedImage(:final bytes):
          _update(id, (photo) => photo.prepared(bytes));
        case ImageNotSanitized(:final error):
          if (_indexOf(id) >= 0) issues.add(_issueOfSanitizer(error));
          if (_removed?.photo.id == id) _removed = null;
          state = [...state.where((photo) => photo.id != id)];
      }
    }
    return (overLimit: accepted.length < paths.length, issues: issues);
  }

  /// Bỏ ảnh, còn [undoRemove] được tới lần bỏ sau. Đang tải thì dừng.
  void remove(String id) {
    final index = _indexOf(id);
    if (index < 0) return;
    if (_removed case (:final photo, index: _)) _closeSlot(photo.id);
    var photo = state[index];
    if (_running.contains(id)) _closeSlot(id);
    _waiting.remove(id);
    if (photo.isBusy && photo.bytes != null) photo = photo.at(CheckinPhotoStatus.idle);
    _removed = (photo: photo, index: index);
    state = [...state]..removeAt(index);
    _startWaiting();
  }

  /// Trả ảnh vừa bỏ về chỗ cũ. `false` khi đã đủ ảnh.
  bool undoRemove() {
    final removed = _removed;
    if (removed == null) return true;
    if (state.length >= maxCheckinPhotos) return false;
    _removed = null;
    state = [...state]..insert(removed.index.clamp(0, state.length), removed.photo);
    return true;
  }

  /// Tải mọi ảnh chưa tải, gồm ảnh lỗi còn thử lại được.
  void uploadAll() => _upload(state.where((p) => p.status == CheckinPhotoStatus.idle || p.canRetry));

  /// Thử lại riêng một ảnh lỗi.
  void retry(String id) => _upload(state.where((p) => p.id == id && p.canRetry));

  /// Tải lại mọi ảnh từ byte đã giữ, xin chữ ký mới. Ảnh đã có trên máy chủ và ảnh chỉ xoá được thì giữ nguyên (§6.14).
  void uploadAgain() {
    final photos = [
      for (final photo in state)
        if (photo.bytes != null && (photo.issue == null || photo.canRetry)) photo,
    ];
    for (final photo in photos) {
      _closeSlot(photo.id);
      _waiting.remove(photo.id);
    }
    _upload(photos);
  }

  void _upload(Iterable<CheckinPhoto> photos) {
    for (final photo in photos.toList()) {
      _waiting.add(photo.id);
      _update(photo.id, (photo) => photo.at(CheckinPhotoStatus.uploading));
    }
    _startWaiting();
  }

  void _startWaiting() {
    while (_running.length < _maxParallel && _waiting.isNotEmpty) {
      unawaited(_run(_waiting.removeAt(0)));
    }
  }

  Future<void> _run(String id) async {
    _running.add(id);
    final failedBefore = _slots[id];
    final slot = failedBefore?.provider ?? _openSlot(id);
    final upload = ref.read(slot.notifier);
    if (failedBefore == null) {
      final image = SanitizedImage(state[_indexOf(id)].bytes!);
      await upload.uploadPrepared(kind: MediaKind.checkin, image: image);
    } else {
      await upload.retry();
    }
    // Đọc kết quả sau `await`, không dựa vào `listen`: màn bị che thì Riverpod tạm dừng `listen`.
    if (!ref.mounted || !identical(_slots[id]?.provider, slot)) return;
    _running.remove(id);
    final photo = _finished(state[_indexOf(id)], ref.read(slot));
    _update(id, (_) => photo);
    if (!photo.canRetry) _closeSlot(id);
    _startWaiting();
  }

  _Slot _openSlot(String id) {
    final slot = mediaUploadSlotProvider(Object());
    final subscription = ref.listen(slot, (_, next) {
      if (next is MediaChecking && identical(_slots[id]?.provider, slot)) {
        _update(id, (photo) => photo.at(CheckinPhotoStatus.checking));
      }
    });
    _slots[id] = (provider: slot, subscription: subscription);
    return slot;
  }

  /// Bỏ lượt tải của ảnh: việc đang chạy dừng, kết quả về muộn không tính.
  void _closeSlot(String id) {
    _running.remove(id);
    final slot = _slots.remove(id);
    if (slot == null) return;
    ref.read(slot.provider.notifier).cancel();
    slot.subscription.close();
  }

  int _indexOf(String id) => state.indexWhere((photo) => photo.id == id);

  /// Đổi ảnh [id], kể cả khi ảnh vừa bị bỏ và còn hoàn tác được.
  void _update(String id, CheckinPhoto Function(CheckinPhoto photo) change) {
    if (_removed case (:final photo, :final index) when photo.id == id) {
      _removed = (photo: change(photo), index: index);
      return;
    }
    state = [for (final photo in state) photo.id == id ? change(photo) : photo];
  }

  static CheckinPhoto _finished(CheckinPhoto photo, MediaUploadState end) => switch (end) {
    MediaUploadReady(:final media) => photo.uploaded(media.mediaId),
    MediaUploadRejected(:final reason) => photo.failed(switch (reason) {
      RejectionReason.moderationFailed => CheckinPhotoIssue.rejected,
      RejectionReason.tooLarge => CheckinPhotoIssue.tooBig,
      RejectionReason.unsupportedType => CheckinPhotoIssue.unsupported,
      RejectionReason.unreadableImage || null => CheckinPhotoIssue.unusable,
    }),
    MediaUploadFailed(:final reason) => photo.failed(switch (reason) {
      FailureReason.moderationTimeout => CheckinPhotoIssue.checkTimeout,
      FailureReason.gpsStripFailed || null => CheckinPhotoIssue.unusable,
    }),
    MediaUploadStopped(error: MediaIssue(:final issue)) => photo.failed(switch (issue) {
      MediaUploadIssue.checkTimeout => CheckinPhotoIssue.checkTimeout,
      MediaUploadIssue.tooLarge => CheckinPhotoIssue.tooBig,
      MediaUploadIssue.unsupported => CheckinPhotoIssue.unsupported,
      MediaUploadIssue.metadataNotRemoved => CheckinPhotoIssue.unusable,
      MediaUploadIssue.storeRejected ||
      MediaUploadIssue.pickerFailed ||
      MediaUploadIssue.cameraDenied => CheckinPhotoIssue.uploadFailed,
    }),
    MediaUploadStopped(error: MediaRequestFailed(:final failure)) => switch (failure) {
      OfflineFailure() => photo.failed(CheckinPhotoIssue.offline),
      ApiFailure(:final code, :final displayMessage) => switch (code) {
        'MEDIA_TOO_LARGE' => photo.failed(CheckinPhotoIssue.tooBig),
        'MEDIA_TYPE_UNSUPPORTED' => photo.failed(CheckinPhotoIssue.unsupported),
        'MEDIA_UPLOAD_MISSING' => photo.failed(CheckinPhotoIssue.notReceived),
        'MEDIA_NOT_FOUND' ||
        'COMMON_VALIDATION_FAILED' ||
        'COMMON_RATE_LIMITED' => photo.failed(CheckinPhotoIssue.uploadFailed, displayMessage),
        _ => photo.failed(CheckinPhotoIssue.uploadFailed),
      },
      NetworkFailure() || ServerFailure() || UnauthenticatedFailure() => photo.failed(CheckinPhotoIssue.uploadFailed),
    },
    // Lõi đã chạy xong nên không dừng ở các bước giữa.
    MediaUploadIdle() ||
    MediaPicking() ||
    MediaPreparing() ||
    MediaUploading() ||
    MediaChecking() => photo.failed(CheckinPhotoIssue.uploadFailed),
  };

  static CheckinPhotoIssue _issueOfSanitizer(ImageSanitizeError error) => switch (error) {
    ImageSanitizeError.tooLarge => CheckinPhotoIssue.tooBig,
    ImageSanitizeError.unsupported => CheckinPhotoIssue.unsupported,
    ImageSanitizeError.metadataNotRemoved => CheckinPhotoIssue.unusable,
  };
}
