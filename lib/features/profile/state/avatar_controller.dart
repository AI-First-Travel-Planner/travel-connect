import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/media/image_source_client.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/media/domain/media_object.dart';
import '../../../core/shared/media/state/media_upload_controller.dart';
import 'my_profile_controller.dart';

/// Thông báo đổi ảnh và nút Hoàn tác còn hiện bao lâu (TASK-169 §6 mục 5).
const avatarNoticeDuration = Duration(seconds: 5);

/// Lý do đổi ảnh không được; màn đổi sang câu ở §7.
enum AvatarProblem { rejected, tooBig, unsupported, unusable, pickerFailed, cameraDenied, offline, generic }

/// Nút đi với câu lỗi.
enum AvatarFix { retry, pickOther, openSettings }

sealed class AvatarState {
  const AvatarState();
}

final class AvatarIdle extends AvatarState {
  const AvatarIdle();
}

/// Đang tải ảnh lên ([isUploading]), hoặc đang bỏ ảnh, hoàn tác.
final class AvatarWorking extends AvatarState {
  const AvatarWorking({required this.isUploading, this.preview, this.canStop = false});

  final bool isUploading;

  /// Ảnh vừa chọn; `null` thì màn hiện mờ ảnh đang dùng.
  final Uint8List? preview;
  final bool canStop;
}

/// Máy chủ đã nhận; còn hoàn tác được tới khi về [AvatarIdle].
final class AvatarChanged extends AvatarState {
  const AvatarChanged({required this.removed});

  final bool removed;
}

final class AvatarFailed extends AvatarState {
  const AvatarFailed(this.problem, this.fix, {this.message});

  final AvatarProblem problem;
  final AvatarFix fix;

  /// Câu của máy chủ; `null` thì màn dùng câu theo [problem].
  final String? message;
}

/// `autoDispose`: Trang cá nhân theo dõi, đóng trang là bỏ việc chưa gửi máy chủ.
final avatarControllerProvider = NotifierProvider.autoDispose<AvatarController, AvatarState>(AvatarController.new);

/// Đổi, bỏ, hoàn tác ảnh đại diện của mình (TASK-169). Tải ảnh do lõi TASK-151 lo, gắn vào hồ sơ do
/// [MyProfileController] lo; ở đây chỉ xếp thứ tự và giữ trạng thái cho màn.
class AvatarController extends Notifier<AvatarState> {
  /// Tăng mỗi việc mới, mỗi lần dừng: lời gọi của lượt cũ về muộn thì bỏ (§6 mục 6).
  int _turn = 0;
  bool _busy = false;

  /// Tài khoản lúc bắt đầu; đổi tài khoản giữa chừng thì không gắn ảnh vào tài khoản sau.
  String? _accountId;

  /// Lõi bỏ byte ảnh khi `ready`, nên giữ ở đây tới khi gắn xong.
  Uint8List? _preview;
  String? _previousId;
  Timer? _noticeTimer;
  Future<void> Function()? _retry;

  /// Đang chọn, tải, gắn, bỏ hoặc hoàn tác.
  bool get isBusy => _busy;

  MediaUploadController get _upload => ref.read(mediaUploadControllerProvider.notifier);

  @override
  AvatarState build() {
    ref.onDispose(() => _noticeTimer?.cancel());
    ref.listen(mediaUploadControllerProvider, (_, next) => _showUpload(next));
    return const AvatarIdle();
  }

  /// Chọn hoặc chụp ảnh, tải lên rồi đặt làm ảnh đại diện.
  Future<void> pick(ImageOrigin origin) => _run((turn) async {
    // Đọc kết quả sau `await`, không dựa vào `listen`: màn bị che thì Riverpod tạm dừng `listen`.
    await _upload.pickAndUpload(kind: MediaKind.avatar, origin: origin);
    await _attachUploaded(turn);
  });

  /// Tải ảnh đã chọn ở lưới ảnh rồi đặt làm ảnh đại diện. `false` khi đang bận hoặc trang đã đóng: chưa đụng tới [path],
  /// nơi gọi tự dọn (TASK-178).
  Future<bool> upload(String path) => _run((turn) async {
    await _upload.uploadFile(kind: MediaKind.avatar, path: path);
    await _attachUploaded(turn);
  });

  /// Về hình mặc định.
  Future<void> remove() => _run((turn) => _apply(turn, null));

  /// Trả lại ảnh trước lần đổi vừa rồi. Hết thông báo thì không làm gì.
  Future<void> undo() async {
    if (!ref.mounted || state is! AvatarChanged) return;
    final previousId = _previousId;
    await _run((turn) => _apply(turn, previousId, isUndo: true));
  }

  /// Làm lại đúng bước hỏng.
  Future<void> retry() async {
    if (!ref.mounted) return;
    final action = _retry;
    if (state is AvatarFailed && action != null) await action();
  }

  /// Dừng tải ảnh. Đã gửi yêu cầu gắn thì không rút lại được.
  void stop() {
    if (state case AvatarWorking(canStop: true)) {
      _end();
      _upload.cancel();
      state = const AvatarIdle();
    }
  }

  /// Bỏ câu lỗi hoặc thông báo đang hiện.
  void clear() {
    if (_busy) return;
    _noticeTimer?.cancel();
    state = const AvatarIdle();
  }

  /// Bỏ câu "Chưa có quyền dùng máy ảnh." nếu người dùng đã cho quyền trong Cài đặt (TASK-177). Không mở máy ảnh.
  Future<void> recheckCamera() async {
    if (state case AvatarFailed(problem: AvatarProblem.cameraDenied)) {
      final turn = _turn;
      final granted = await ref.read(imageSourceClientProvider).hasCameraPermission();
      if (granted && ref.mounted && turn == _turn) clear();
    }
  }

  /// `false` khi không nhận việc.
  Future<bool> _run(Future<void> Function(int turn) body) async {
    if (!ref.mounted || _busy) return false;
    _noticeTimer?.cancel();
    _busy = true;
    _preview = null;
    _retry = null;
    _accountId = ref.read(myProfileControllerProvider).value?.accountId;
    state = const AvatarIdle();
    await body(++_turn);
    return true;
  }

  Future<void> _attachUploaded(int turn) async {
    if (_isDropped(turn)) return;
    switch (ref.read(mediaUploadControllerProvider)) {
      case MediaUploadReady(:final media):
        await _apply(turn, media.mediaId, isUploading: true);
      case MediaUploadRejected(:final reason):
        _fail(switch (reason) {
          RejectionReason.moderationFailed => const AvatarFailed(AvatarProblem.rejected, AvatarFix.pickOther),
          RejectionReason.tooLarge => const AvatarFailed(AvatarProblem.tooBig, AvatarFix.pickOther),
          RejectionReason.unsupportedType => const AvatarFailed(AvatarProblem.unsupported, AvatarFix.pickOther),
          RejectionReason.unreadableImage || null => const AvatarFailed(AvatarProblem.unusable, AvatarFix.pickOther),
        }, _retryUpload);
      case MediaUploadFailed(:final reason):
        _fail(switch (reason) {
          FailureReason.moderationTimeout => const AvatarFailed(AvatarProblem.generic, AvatarFix.retry),
          FailureReason.gpsStripFailed || null => const AvatarFailed(AvatarProblem.unusable, AvatarFix.pickOther),
        }, _retryUpload);
      case MediaUploadStopped(:final error):
        _fail(switch (error) {
          MediaIssue(:final issue) => _failedIssue(issue),
          MediaRequestFailed(:final failure) => _failedRequest(failure),
        }, _retryUpload);
      // Huỷ chọn ảnh; các bước giữa không gặp ở đây vì lõi đã chạy xong.
      case MediaUploadIdle() || MediaPicking() || MediaPreparing() || MediaUploading() || MediaChecking():
        _end();
        state = const AvatarIdle();
    }
  }

  Future<void> _retryUpload() => _run((turn) async {
    await _upload.retry();
    await _attachUploaded(turn);
  });

  /// Gắn [mediaId] vào hồ sơ, `null` là bỏ ảnh.
  Future<void> _apply(int turn, String? mediaId, {bool isUploading = false, bool isUndo = false}) async {
    final profile = ref.read(myProfileControllerProvider.notifier);
    final previousId = ref.read(myProfileControllerProvider).value?.avatar?.mediaId;
    final preview = _preview;
    state = AvatarWorking(isUploading: isUploading, preview: preview);
    final result = await profile.setAvatar(mediaId);
    if (_isDropped(turn)) return;
    switch (result) {
      case Ok():
        _end();
        if (isUndo) {
          state = const AvatarIdle();
          return;
        }
        _previousId = previousId;
        state = AvatarChanged(removed: mediaId == null);
        _noticeTimer = Timer(avatarNoticeDuration, clear);
      case Err(:final failure):
        _fail(_failedRequest(failure), () => _run((turn) {
          _preview = preview;
          return _apply(turn, mediaId, isUploading: isUploading, isUndo: isUndo);
        }));
    }
  }

  void _showUpload(MediaUploadState upload) {
    if (!_busy) return;
    if (upload is MediaUploading) _preview = _upload.previewBytes;
    if (upload is MediaPreparing || upload is MediaUploading) {
      state = AvatarWorking(isUploading: true, preview: _preview, canStop: true);
    }
  }

  /// Lượt [turn] không còn hiệu lực: màn đã đóng, đã dừng, hoặc đã sang tài khoản khác.
  bool _isDropped(int turn) {
    if (!ref.mounted || turn != _turn) return true;
    final current = ref.read(myProfileControllerProvider).value?.accountId;
    if (current == null || current == _accountId) return false;
    _end();
    state = const AvatarIdle();
    return true;
  }

  void _fail(AvatarFailed failed, Future<void> Function() retry) {
    _end();
    _retry = retry;
    state = failed;
  }

  void _end() {
    _turn++;
    _busy = false;
    _preview = null;
  }

  static AvatarFailed _failedIssue(MediaUploadIssue issue) => switch (issue) {
    MediaUploadIssue.cameraDenied => const AvatarFailed(AvatarProblem.cameraDenied, AvatarFix.openSettings),
    MediaUploadIssue.pickerFailed => const AvatarFailed(AvatarProblem.pickerFailed, AvatarFix.pickOther),
    MediaUploadIssue.tooLarge => const AvatarFailed(AvatarProblem.tooBig, AvatarFix.pickOther),
    MediaUploadIssue.unsupported => const AvatarFailed(AvatarProblem.unsupported, AvatarFix.pickOther),
    MediaUploadIssue.metadataNotRemoved => const AvatarFailed(AvatarProblem.unusable, AvatarFix.pickOther),
    MediaUploadIssue.storeRejected ||
    MediaUploadIssue.checkTimeout => const AvatarFailed(AvatarProblem.generic, AvatarFix.retry),
  };

  static AvatarFailed _failedRequest(Failure failure) => switch (failure) {
    OfflineFailure() => const AvatarFailed(AvatarProblem.offline, AvatarFix.retry),
    ApiFailure(:final code, :final displayMessage) => switch (code) {
      'MEDIA_TOO_LARGE' => const AvatarFailed(AvatarProblem.tooBig, AvatarFix.pickOther),
      'MEDIA_TYPE_UNSUPPORTED' => const AvatarFailed(AvatarProblem.unsupported, AvatarFix.pickOther),
      'MEDIA_REJECTED' => AvatarFailed(AvatarProblem.rejected, AvatarFix.pickOther, message: displayMessage),
      'MEDIA_NOT_FOUND' ||
      'MEDIA_KIND_MISMATCH' => AvatarFailed(AvatarProblem.unusable, AvatarFix.pickOther, message: displayMessage),
      'COMMON_VALIDATION_FAILED' => const AvatarFailed(AvatarProblem.unusable, AvatarFix.pickOther),
      'MEDIA_NOT_READY' ||
      'COMMON_RATE_LIMITED' => AvatarFailed(AvatarProblem.generic, AvatarFix.retry, message: displayMessage),
      _ => const AvatarFailed(AvatarProblem.generic, AvatarFix.retry),
    },
    NetworkFailure() ||
    ServerFailure() ||
    UnauthenticatedFailure() => const AvatarFailed(AvatarProblem.generic, AvatarFix.retry),
  };
}
