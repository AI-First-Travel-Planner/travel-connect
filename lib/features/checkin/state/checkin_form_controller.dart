import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/location_consent.dart';
import '../../../core/location/location_service.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart' show PostVisibility;
import '../../../core/shared/community/state/request_keys.dart';
import '../../../core/shared/community/state/shared_post_revision.dart';
import '../domain/checkin_photo.dart';
import '../domain/checkin_repository.dart';
import 'checkin_photos_controller.dart';
import 'checkin_places_controller.dart';

/// Ngày ở Việt Nam lúc [now], dạng nửa đêm UTC để cộng trừ ngày không lệch theo múi giờ của máy.
DateTime vietnamToday(DateTime now) {
  final local = now.toUtc().add(const Duration(hours: 7));
  return DateTime.utc(local.year, local.month, local.day);
}

enum CheckinPostPhase { idle, waitingPhotos, posting }

/// Vì sao chưa đăng được (TASK-192 §7).
enum CheckinPostIssue {
  /// App đã biết có ảnh hỏng nên không gửi.
  photosUnusable,

  /// Máy chủ không nhận ảnh.
  photoRefused,

  /// Ảnh trên máy chủ đã mất, đang tải lại.
  photosReloading,
  photoInOtherPost,

  /// Lần gửi trước không có trả lời mà ảnh đã thuộc một bài: nhiều khả năng bài đã lên.
  maybePosted,
  placeGone,
  offline,
  other,
}

sealed class CheckinPostResult {
  const CheckinPostResult();
}

final class CheckinPosted extends CheckinPostResult {
  const CheckinPosted(this.postId, this.visibility);

  final String postId;
  final PostVisibility visibility;
}

final class CheckinNotPosted extends CheckinPostResult {
  const CheckinNotPosted(this.issue, [this.message]);

  final CheckinPostIssue issue;

  /// Câu của máy chủ; `null` thì màn dùng câu theo [issue].
  final String? message;
}

class CheckinFormState {
  const CheckinFormState({
    required this.visitedOn,
    this.place,
    this.location,
    this.story = '',
    this.ratings = const {},
    this.costVnd,
    this.visibility = PostVisibility.followers,
    this.phase = CheckinPostPhase.idle,
  });

  /// Ngày theo giờ Việt Nam ([vietnamToday]).
  final DateTime visitedOn;
  final CheckinPlace? place;

  /// Toạ độ đọc ở bước chọn nơi, chỉ ở bộ nhớ.
  final GeoPoint? location;
  final String story;
  final Map<CheckinAspect, int> ratings;
  final int? costVnd;
  final PostVisibility visibility;
  final CheckinPostPhase phase;

  bool get isSending => phase != CheckinPostPhase.idle;

  CheckinFormState _with({
    DateTime? visitedOn,
    String? story,
    Map<CheckinAspect, int>? ratings,
    int? Function()? costVnd,
    PostVisibility? visibility,
    CheckinPostPhase? phase,
  }) => CheckinFormState(
    visitedOn: visitedOn ?? this.visitedOn,
    place: place,
    location: location,
    story: story ?? this.story,
    ratings: ratings ?? this.ratings,
    costVnd: costVnd == null ? this.costVnd : costVnd(),
    visibility: visibility ?? this.visibility,
    phase: phase ?? this.phase,
  );

  CheckinFormState _withoutLocation() => CheckinFormState(
    visitedOn: visitedOn,
    place: place,
    story: story,
    ratings: ratings,
    costVnd: costVnd,
    visibility: visibility,
    phase: phase,
  );
}

/// Theo từng lần mở luồng, cùng khoá với ảnh; đóng luồng thì bỏ hết.
final checkinFormControllerProvider = NotifierProvider.autoDispose
    .family<CheckinFormController, CheckinFormState, CheckinPhotoSession>(CheckinFormController.new);

/// Nội dung bài check-in đang viết và lúc đăng (RD-50 bước 3, TASK-192). Lời kể, số tiền, toạ độ không log.
class CheckinFormController extends Notifier<CheckinFormState> {
  CheckinFormController(this._session);

  static const _resendDelay = Duration(seconds: 2);

  final CheckinPhotoSession _session;
  late CheckinRepository _repository;
  late RequestKeys _keys;

  /// Ảnh của những lần gửi không nhận được trả lời: có thể đã nằm trong bài.
  late Set<String> _unanswered;

  /// Lần gửi đang chạy; tăng khi hết phiên để bỏ kết quả của phiên trước.
  int _run = 0;

  /// Đang chờ ảnh, hoặc chờ tới lúc gửi lại.
  Completer<void>? _waiting;
  Timer? _resend;

  @override
  CheckinFormState build() {
    _repository = ref.watch(checkinRepositoryProvider);
    _run++;
    _keys = RequestKeys();
    _unanswered = {};
    ref
      ..listen(checkinPhotosControllerProvider(_session), (_, photos) {
        if (state.phase == CheckinPostPhase.waitingPhotos && !_isBusy(photos)) _wake();
      })
      // "Ngừng dùng vị trí" ở Quyền riêng tư có hiệu lực ngay: bỏ hẳn toạ độ đang giữ.
      ..listen(locationConsentProvider, (_, isOn) {
        if (!isOn) state = state._withoutLocation();
      })
      ..onDispose(() {
        _resend?.cancel();
        _wake();
      });
    return CheckinFormState(visitedOn: vietnamToday(ref.read(checkinClockProvider)()));
  }

  /// [location]: toạ độ vừa đọc lúc chọn nơi.
  void setPlace(CheckinPlace place, GeoPoint? location) {
    final hasFood = place.type == CheckinPlaceType.dining;
    state = CheckinFormState(
      visitedOn: state.visitedOn,
      place: place,
      location: location,
      story: state.story,
      ratings: hasFood ? state.ratings : ({...state.ratings}..remove(CheckinAspect.food)),
      costVnd: state.costVnd,
      visibility: state.visibility,
    );
  }

  void setStory(String story) {
    if (story != state.story) state = state._with(story: story);
  }

  /// [value] từ 1 đến 5; `null` là bỏ chấm.
  void rate(CheckinAspect aspect, int? value) {
    final ratings = {...state.ratings}..remove(aspect);
    state = state._with(ratings: {...ratings, aspect: ?value});
  }

  void setVisitedOn(DateTime day) => state = state._with(visitedOn: day);
  void setCost(int? costVnd) => state = state._with(costVnd: () => costVnd);
  void setVisibility(PostVisibility visibility) => state = state._with(visibility: visibility);

  /// Chờ ảnh rồi đăng. `null` khi đang gửi sẵn, chưa đủ ảnh và nơi, hoặc luồng đã đóng.
  Future<CheckinPostResult?> submit() async {
    if (state.isSending || state.place == null || _photos.isEmpty) return null;
    final run = ++_run;
    final result = await _submit(run);
    if (!_isCurrent(run)) return null;
    state = state._with(phase: CheckinPostPhase.idle);
    return result;
  }

  Future<CheckinPostResult?> _submit(int run) async {
    state = state._with(phase: CheckinPostPhase.waitingPhotos);
    _photosController.uploadAll();
    if (_isBusy(_photos)) {
      await _wait();
      if (!_isCurrent(run)) return null;
    }
    final failed = [for (final photo in _photos) ?photo.issue];
    if (failed.isNotEmpty) {
      final isOffline = failed.every((issue) => issue == CheckinPhotoIssue.offline);
      return CheckinNotPosted(isOffline ? CheckinPostIssue.offline : CheckinPostIssue.photosUnusable);
    }

    state = state._with(phase: CheckinPostPhase.posting);
    final draft = _draft();
    // Giữ sẵn: người dùng đóng luồng mà bài vẫn lên thì danh sách đang mở vẫn cần đọc lại.
    final posts = ref.read(sharedPostRevisionProvider.notifier);
    var sent = await _send(draft, posts);
    if (!_isCurrent(run)) return null;
    if (sent case Err(failure: ApiFailure(code: 'MEDIA_NOT_READY' || 'COMMON_IDEMPOTENCY_IN_PROGRESS'))) {
      _resend = Timer(_resendDelay, _wake);
      await _wait();
      if (!_isCurrent(run)) return null;
      sent = await _send(draft, posts);
      if (!_isCurrent(run)) return null;
    }
    return switch (sent) {
      Ok(:final value) => CheckinPosted(value, draft.visibility),
      Err(:final failure) => _notPosted(failure, draft),
    };
  }

  Future<Result<String>> _send(CheckinDraft draft, SharedPostRevision posts) async {
    final result = await _repository.createPost(draft, idempotencyKey: _keys.of(draft));
    if (result is Ok<String>) posts.bump();
    return result;
  }

  CheckinNotPosted _notPosted(Failure failure, CheckinDraft draft) {
    final message = failure.displayMessage;
    switch (failure) {
      case OfflineFailure() || NetworkFailure() || ServerFailure():
        _unanswered.addAll(draft.mediaIds);
        return CheckinNotPosted(
          failure is OfflineFailure ? CheckinPostIssue.offline : CheckinPostIssue.other,
          message,
        );
      case ApiFailure(code: 'COMMON_IDEMPOTENCY_KEY_MISMATCH'):
        _keys.done(draft);
      case ApiFailure(code: 'MEDIA_NOT_FOUND'):
        _photosController.uploadAgain();
        return const CheckinNotPosted(CheckinPostIssue.photosReloading);
      case ApiFailure(code: 'MEDIA_IN_USE'):
        return CheckinNotPosted(
          draft.mediaIds.any(_unanswered.contains) ? CheckinPostIssue.maybePosted : CheckinPostIssue.photoInOtherPost,
        );
      case ApiFailure(code: 'MEDIA_KIND_MISMATCH' || 'MEDIA_REJECTED'):
        return CheckinNotPosted(CheckinPostIssue.photoRefused, message);
      case ApiFailure(code: 'COMMUNITY_PLACE_NOT_FOUND'):
        return CheckinNotPosted(CheckinPostIssue.placeGone, message);
      case ApiFailure() || UnauthenticatedFailure():
        break;
    }
    return CheckinNotPosted(CheckinPostIssue.other, message);
  }

  /// Ngày hiện tại đọc lại ở đây: mở luồng trước nửa đêm, đăng sau nửa đêm thì không gửi vị trí nữa (§6.5).
  CheckinDraft _draft() {
    final story = state.story.trim();
    final isToday = state.visitedOn == vietnamToday(ref.read(checkinClockProvider)());
    return CheckinDraft(
      placeId: state.place!.id,
      mediaIds: [for (final photo in _photos) photo.mediaId!],
      story: story.isEmpty ? null : story,
      ratings: state.ratings,
      costVnd: state.costVnd,
      visibility: state.visibility,
      visitedOn: state.visitedOn,
      location: isToday ? state.location : null,
    );
  }

  List<CheckinPhoto> get _photos => ref.read(checkinPhotosControllerProvider(_session));
  CheckinPhotosController get _photosController => ref.read(checkinPhotosControllerProvider(_session).notifier);

  bool _isCurrent(int run) => ref.mounted && run == _run;

  Future<void> _wait() => (_waiting = Completer<void>()).future;

  void _wake() {
    _waiting?.complete();
    _waiting = null;
  }

  static bool _isBusy(List<CheckinPhoto> photos) => photos.any((photo) => photo.isBusy);
}
