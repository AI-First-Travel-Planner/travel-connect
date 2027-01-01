import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/location_consent.dart';
import '../../../core/location/location_service.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/request_keys.dart';
import '../../../core/shared/community/state/shared_post_revision.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../domain/checkin_photo.dart';
import '../domain/checkin_repository.dart';
import '../domain/photo_look.dart';
import 'checkin_photos_controller.dart';
import 'checkin_places_controller.dart';
import 'checkin_trips.dart';

/// Ngày ở Việt Nam lúc [now], dạng nửa đêm UTC để cộng trừ ngày không lệch theo múi giờ của máy.
DateTime vietnamToday(DateTime now) {
  final local = now.toUtc().add(const Duration(hours: 7));
  return DateTime.utc(local.year, local.month, local.day);
}

/// Một lần mở màn sửa [post] (TASK-193).
class CheckinEditSession extends CheckinPhotoSession {
  CheckinEditSession({required this.post, required this.story})
    : super(
        existing: [
          for (final photo in post.photos)
            if (photo case CommunityPhoto(:final mediaId?, :final url?))
              CheckinPhoto.onServer(mediaId: mediaId, url: url),
        ],
        caption: (place: post.place.name, day: _visitedOn(post)),
      );

  final CheckinPost post;

  /// Lời kể của bài, như ô chữ đọc ra ngay sau khi nạp. Mốc để biết người dùng đã đổi chưa.
  final String story;
}

DateTime _visitedOn(CheckinPost post) => switch (post.visitedOn) {
  final day? => DateTime.utc(day.year, day.month, day.day),
  null => vietnamToday(post.publishedAt),
};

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

  /// Chuyến đang chọn không gắn được nữa.
  tripRefused,

  /// Bài đang sửa đã đổi ở nơi khác.
  changedElsewhere,

  /// Bài đang sửa không còn.
  gone,
  offline,
  other,
}

sealed class CheckinPostResult {
  const CheckinPostResult();
}

/// Đã đăng, hoặc đã lưu bài đang sửa.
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
    this.trip,
    this.isTripChosen = false,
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

  /// Chuyến sẽ gắn bài mới vào. Sửa bài thì luôn `null`: gắn, gỡ nằm ở menu của bài.
  final TripSummary? trip;

  /// Người dùng đã tự chọn hoặc bỏ chuyến: app không gắn sẵn nữa.
  final bool isTripChosen;
  final CheckinPostPhase phase;

  bool get isSending => phase != CheckinPostPhase.idle;

  CheckinFormState _with({
    DateTime? visitedOn,
    String? story,
    Map<CheckinAspect, int>? ratings,
    int? Function()? costVnd,
    PostVisibility? visibility,
    TripSummary? Function()? trip,
    bool? isTripChosen,
    CheckinPostPhase? phase,
  }) => CheckinFormState(
    visitedOn: visitedOn ?? this.visitedOn,
    place: place,
    location: location,
    story: story ?? this.story,
    ratings: ratings ?? this.ratings,
    costVnd: costVnd == null ? this.costVnd : costVnd(),
    visibility: visibility ?? this.visibility,
    trip: trip == null ? this.trip : trip(),
    isTripChosen: isTripChosen ?? this.isTripChosen,
    phase: phase ?? this.phase,
  );

  CheckinFormState _withoutLocation() => CheckinFormState(
    visitedOn: visitedOn,
    place: place,
    story: story,
    ratings: ratings,
    costVnd: costVnd,
    visibility: visibility,
    trip: trip,
    isTripChosen: isTripChosen,
    phase: phase,
  );
}

/// Theo từng lần mở luồng, cùng khoá với ảnh; đóng luồng thì bỏ hết.
final checkinFormControllerProvider = NotifierProvider.autoDispose
    .family<CheckinFormController, CheckinFormState, CheckinPhotoSession>(CheckinFormController.new);

/// Nội dung bài check-in đang viết hoặc đang sửa, và lúc gửi (RD-50 bước 3, TASK-192, TASK-193). Lời kể, số tiền, toạ độ không log.
class CheckinFormController extends Notifier<CheckinFormState> {
  CheckinFormController(this._session);

  static const _resendDelay = Duration(seconds: 2);

  final CheckinPhotoSession _session;
  late CheckinRepository _repository;
  late RequestKeys _keys;

  /// Ảnh của từng lần gửi không nhận được trả lời: có thể đã nằm trong bài.
  late List<Set<String>> _unanswered;

  /// Có lần lưu bài đang sửa không nhận được trả lời: máy chủ có thể đã nhận.
  late bool _maybeSaved;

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
    _unanswered = [];
    _maybeSaved = false;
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
    if (_editing == null) ref.listen(checkinTripsProvider, (_, _) => _suggestTrip());
    return switch (_editing) {
      null => CheckinFormState(visitedOn: vietnamToday(ref.read(checkinClockProvider)())),
      CheckinEditSession(:final post, :final story) => _stateOf(post, story),
    };
  }

  CheckinEditSession? get _editing => switch (_session) {
    final CheckinEditSession session => session,
    _ => null,
  };

  /// Bài đang sửa khác bản đã đọc (TASK-193 §6.3). Đăng bài mới thì luôn là `false`.
  bool get hasChanges {
    final editing = _editing;
    if (editing == null) return false;
    final CheckinEdit(:story, :ratings, :cost, :visibility, :mediaIds) = _edit(editing);
    return [story, ratings, cost, visibility, mediaIds].any((field) => field != null);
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
      trip: state.trip,
      isTripChosen: state.isTripChosen,
    );
    _tellPhotos();
    _suggestTrip();
  }

  /// Gắn sẵn chuyến máy chủ gợi ý khi nơi thuộc chuyến đó và ngày của bài nằm trong chuyến (AC-KP-62.5). Danh sách
  /// chuyến về sau, đổi nơi, đổi ngày thì xét lại.
  void _suggestTrip() {
    final place = state.place;
    if (place == null || state.isTripChosen || state.isSending) return;
    final trips = ref.read(checkinTripsProvider).value ?? const <TripSummary>[];
    final day = state.visitedOn.toIso8601String().substring(0, 10);
    final trip = trips.where((trip) {
      final (start, end) = (trip.startDate, trip.endDate);
      if (start == null || end == null || day.compareTo(start) < 0 || day.compareTo(end) > 0) return false;
      if (place.plannedTripId case final planned?) return trip.id == planned;
      return trip.id == place.suggestedTripId &&
          (trip.destinations ?? const []).any((stop) => stop.destinationId == place.destinationId);
    }).firstOrNull;
    state = state._with(trip: () => trip);
  }

  /// `null` là không gắn chuyến.
  void setTrip(TripSummary? trip) => state = state._with(trip: () => trip, isTripChosen: true);

  /// Khung ảnh in tên nơi và ngày của bài (TASK-194).
  void _tellPhotos() {
    final PhotoCaption caption = (place: state.place?.name, day: state.visitedOn);
    _photosController.setCaption(caption);
  }

  void setStory(String story) {
    if (story != state.story) state = state._with(story: story);
  }

  /// [value] từ 1 đến 5; `null` là bỏ chấm.
  void rate(CheckinAspect aspect, int? value) {
    final ratings = {...state.ratings}..remove(aspect);
    state = state._with(ratings: {...ratings, aspect: ?value});
  }

  void setVisitedOn(DateTime day) {
    state = state._with(visitedOn: day);
    _tellPhotos();
    _suggestTrip();
  }

  void setCost(int? costVnd) => state = state._with(costVnd: () => costVnd);
  void setVisibility(PostVisibility visibility) => state = state._with(visibility: visibility);

  /// Chờ ảnh rồi đăng. `null` khi đang gửi sẵn, chưa đủ ảnh và nơi, hoặc luồng đã đóng.
  /// Sửa bài thì `null` cả khi chưa đổi gì.
  Future<CheckinPostResult?> submit() async {
    if (state.isSending || state.place == null) return null;
    if (_editing != null && !hasChanges) return null;
    // Bài cũ có thể không còn ảnh nào xem được, vẫn sửa được phần khác.
    if (_photos.isEmpty && (_editing == null || _photosController.isChanged)) return null;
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
    if (_editing case final editing?) return _save(run, editing);
    final draft = _draft();
    // Đổi bộ lọc, nơi hoặc ngày làm mọi ảnh có mã mới thì máy chủ không nhận ra bài lần trước nữa: báo một lần rồi mới gửi.
    final before = _unanswered.length;
    _unanswered.removeWhere((sent) => !draft.mediaIds.any(sent.contains));
    if (_unanswered.length < before) return const CheckinNotPosted(CheckinPostIssue.maybePosted);
    final sent = await _send(run, () => _repository.createPost(draft, idempotencyKey: _keys.of(draft)));
    return switch (sent) {
      null => null,
      Ok(:final value) => CheckinPosted(value, draft.visibility),
      Err(:final failure) => _notPosted(failure, draft),
    };
  }

  Future<CheckinPostResult?> _save(int run, CheckinEditSession editing) async {
    final CheckinEditSession(:post) = editing;
    final edit = _edit(editing);
    final sent = await _send(run, () => _repository.updatePost(post.id, edit));
    switch (sent) {
      case null:
        return null;
      case Ok():
        return CheckinPosted(post.id, state.visibility);
      case Err(failure: final ApiFailure failure) when failure.code == 'COMMUNITY_POST_VERSION_CONFLICT':
        return _afterConflict(run, post, failure);
      case Err(:final failure):
        if (failure is NetworkFailure || failure is OfflineFailure || failure is ServerFailure) _maybeSaved = true;
        return _notPosted(failure);
    }
  }

  /// Bài đã lên bản khác. Nếu đó là lần lưu trước của mình mà app không nhận được trả lời thì bài đã lưu xong (§6.5).
  Future<CheckinPostResult?> _afterConflict(int run, CheckinPost post, ApiFailure conflict) async {
    if (_maybeSaved) {
      final posts = ref.read(sharedPostRevisionProvider.notifier);
      final latest = await ref.read(feedRepositoryProvider).fetchPost(post.id);
      if (!_isCurrent(run)) return null;
      switch (latest) {
        case Ok(value: final CheckinPost saved) when saved.version == post.version + 1 && _isShowing(saved):
          posts.bump();
          return CheckinPosted(post.id, state.visibility);
        case Ok():
          break;
        case Err(:final failure):
          return _notPosted(failure);
      }
    }
    return CheckinNotPosted(CheckinPostIssue.changedElsewhere, conflict.displayMessage);
  }

  /// Gửi, thử lại một lần khi máy chủ chưa sẵn sàng. `null` khi luồng đã đóng.
  Future<Result<T>?> _send<T>(int run, Future<Result<T>> Function() request) async {
    // Giữ sẵn: người dùng đóng luồng mà bài vẫn lên thì danh sách đang mở vẫn cần đọc lại.
    final posts = ref.read(sharedPostRevisionProvider.notifier);
    Future<Result<T>> send() async {
      final result = await request();
      if (result is Ok<T>) posts.bump();
      return result;
    }

    final sent = await send();
    if (!_isCurrent(run)) return null;
    if (sent case Err(failure: ApiFailure(code: 'MEDIA_NOT_READY' || 'COMMON_IDEMPOTENCY_IN_PROGRESS'))) {
      _resend = Timer(_resendDelay, _wake);
      await _wait();
      if (!_isCurrent(run)) return null;
      final again = await send();
      return _isCurrent(run) ? again : null;
    }
    return sent;
  }

  /// [draft]: bài mới vừa gửi; `null` khi sửa bài.
  CheckinNotPosted _notPosted(Failure failure, [CheckinDraft? draft]) {
    final message = failure.displayMessage;
    switch (failure) {
      case OfflineFailure() || NetworkFailure() || ServerFailure():
        if (draft != null) _unanswered.add({...draft.mediaIds});
        return CheckinNotPosted(
          failure is OfflineFailure ? CheckinPostIssue.offline : CheckinPostIssue.other,
          message,
        );
      case ApiFailure(code: 'COMMON_IDEMPOTENCY_KEY_MISMATCH'):
        if (draft != null) _keys.done(draft);
      case ApiFailure(code: 'MEDIA_NOT_FOUND'):
        // Ảnh đã nằm trong bài thì còn trên máy chủ, nên lần gửi có đủ các ảnh này chưa thành bài.
        if (draft != null) _unanswered.removeWhere((sent) => sent.containsAll(draft.mediaIds));
        _photosController.uploadAgain();
        return const CheckinNotPosted(CheckinPostIssue.photosReloading);
      case ApiFailure(code: 'MEDIA_IN_USE'):
        return CheckinNotPosted(
          _unanswered.any((sent) => (draft?.mediaIds ?? const []).any(sent.contains))
              ? CheckinPostIssue.maybePosted
              : CheckinPostIssue.photoInOtherPost,
        );
      case ApiFailure(code: 'MEDIA_KIND_MISMATCH' || 'MEDIA_REJECTED'):
        return CheckinNotPosted(CheckinPostIssue.photoRefused, message);
      case ApiFailure(code: 'COMMUNITY_PLACE_NOT_FOUND'):
        return CheckinNotPosted(CheckinPostIssue.placeGone, message);
      case ApiFailure(code: 'TRIP_NOT_FOUND' || 'TRIP_NOT_EDITOR' || 'COMMUNITY_TRIP_NOT_STARTED'):
        ref.invalidate(checkinTripsProvider);
        return CheckinNotPosted(CheckinPostIssue.tripRefused, message);
      case ApiFailure(code: 'COMMUNITY_POST_NOT_FOUND'):
        ref.read(sharedPostRevisionProvider.notifier).bump();
        return CheckinNotPosted(CheckinPostIssue.gone, message);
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
      tripId: state.trip?.id,
    );
  }

  CheckinEdit _edit(CheckinEditSession editing) {
    final post = editing.post;
    final before = _stateOf(post, editing.story);
    final story = state.story.trim();
    return CheckinEdit(
      version: post.version,
      story: story == before.story.trim() ? null : story,
      ratings: mapEquals(state.ratings, before.ratings) ? null : state.ratings,
      cost: state.costVnd == before.costVnd ? null : (vnd: state.costVnd),
      visibility: state.visibility == before.visibility ? null : state.visibility,
      mediaIds: _photosController.isChanged ? [for (final photo in _photos) ?photo.mediaId] : null,
    );
  }

  /// [post] trên máy chủ có đúng những gì đang hiện ở màn sửa. Lời kể chỉ so chữ cái, chữ số: máy chủ bỏ một số dấu.
  bool _isShowing(CheckinPost post) {
    final saved = _stateOf(post, post.caption ?? '');
    return _lettersOf(saved.story) == _lettersOf(state.story) &&
        mapEquals(saved.ratings, state.ratings) &&
        saved.costVnd == state.costVnd &&
        saved.visibility == state.visibility &&
        listEquals([for (final p in post.photos) p.mediaId], [for (final p in _photos) p.mediaId]);
  }

  static String _lettersOf(String story) => story.replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

  static CheckinFormState _stateOf(CheckinPost post, String story) {
    final place = post.place;
    final type = switch (place.type) {
      StopType.dining => CheckinPlaceType.dining,
      StopType.attraction => CheckinPlaceType.attraction,
      StopType.lodging => CheckinPlaceType.lodging,
      _ => CheckinPlaceType.other,
    };
    final ratings = post.ratings;
    return CheckinFormState(
      visitedOn: _visitedOn(post),
      place: CheckinPlace(
        id: place.placeId,
        name: place.name,
        type: type,
        destinationName: place.destinationName ?? '',
        address: place.address,
      ),
      story: story,
      ratings: {
        // Màn không hỏi điểm Đồ ăn ở nơi không bán đồ ăn.
        if (type == CheckinPlaceType.dining) CheckinAspect.food: ?ratings?.food,
        CheckinAspect.price: ?ratings?.price,
        CheckinAspect.space: ?ratings?.space,
        CheckinAspect.service: ?ratings?.service,
      },
      costVnd: post.costVnd,
      visibility: post.visibility ?? PostVisibility.private,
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
