import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/uuid_v7.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/shared_post_revision.dart';
import '../domain/trip_share.dart';

/// Cờ mở mức "Chỉ link", "Công khai" (`community-api.md` §1.3). Mặc định tắt; `config/staging.json` bật cho bản dev
/// và staging. Bản prod không truyền nên tắt tới khi đủ điều kiện §1.3. Đọc đúng chỗ này (TASK-049 §5).
final shareLevelsEnabledProvider = Provider<bool>((ref) => const bool.fromEnvironment('SHARE_LEVELS_ENABLED'));

/// Nguồn chia sẻ chuyến; `lib/core/di/data_overrides.dart` gắn bản nối backend, test gắn bản giả.
final tripShareRepositoryProvider = Provider<TripShareRepository>(
  (ref) => throw UnimplementedError('tripShareRepositoryProvider chưa được override'),
);

class TripShareState {
  const TripShareState({
    required this.share,
    required this.showDates,
    required this.showCost,
    this.writing = false,
    this.sendingLevel,
    this.notShareable = false,
  });

  /// Trạng thái máy chủ đã xác nhận.
  final TripShare share;

  /// Vị trí hai công tắc; khác [share] khi đang chờ máy chủ ghi.
  final bool showDates;
  final bool showCost;

  /// Đang có một PUT/POST chạy: khoá đổi mức, đổi link.
  final bool writing;

  /// Mức đang gửi, để nút đó có vòng chờ.
  final ShareLevel? sendingLevel;

  /// Máy chủ trả `409 COMMUNITY_TRIP_NOT_SHAREABLE`: chuyến chưa có lịch trình (RD-14g).
  final bool notShareable;

  TripShareState copyWith({
    TripShare? share,
    bool? showDates,
    bool? showCost,
    bool? writing,
    ShareLevel? Function()? sendingLevel,
    bool? notShareable,
  }) => TripShareState(
    share: share ?? this.share,
    showDates: showDates ?? this.showDates,
    showCost: showCost ?? this.showCost,
    writing: writing ?? this.writing,
    sendingLevel: sendingLevel == null ? this.sendingLevel : sendingLevel(),
    notShareable: notShareable ?? this.notShareable,
  );
}

/// Chia sẻ của một chuyến. `autoDispose` theo `tripId`: chỉ sống khi tấm còn mở, nên đóng tấm (kể cả do đăng xuất)
/// là bỏ state; mở lại đọc máy chủ mới (§6 "Đổi phiên"). Lỗi hiện kèm Thử lại nên không để Riverpod tự thử lại.
final tripShareControllerProvider = AsyncNotifierProvider.autoDispose
    .family<TripShareController, TripShareState, String>(TripShareController.new, retry: (_, _) => null);

class TripShareController extends AsyncNotifier<TripShareState> {
  TripShareController(this.tripId);

  final String tripId;

  /// Key của lần bấm "Đổi link khác" chưa xong; giữ để thử lại sau lỗi mạng (NFR-13).
  String? _rotationKey;
  bool _draining = false;

  /// Các lần gạt công tắc trong lúc đổi mức hoặc đổi link: chờ lượt ghi đó xong rồi gửi vị trí cuối, nhận lỗi nếu có.
  Completer<Failure?>? _queued;

  TripShareRepository get _repo => ref.read(tripShareRepositoryProvider);

  @override
  Future<TripShareState> build() async {
    _rotationKey = null;
    return switch (await ref.watch(tripShareRepositoryProvider).fetch(tripId)) {
      Ok(:final value) => TripShareState(share: value, showDates: value.showDates, showCost: value.showCost),
      Err(:final failure) => throw failure,
    };
  }

  TripShareState? get _current => state.value;

  /// Đổi mức, giữ hai công tắc đang có, không gửi `caption`. `null` khi đang có thao tác ghi khác.
  Future<Result<TripShare>?> setLevel(ShareLevel level) {
    final s = _current;
    if (s == null) return Future.value();
    return _writeLevel(level, s.showDates, s.showCost);
  }

  /// Hoàn tác đổi mức, gỡ bài: gửi lại mức và hai cờ trước khi đổi, giữ lời kể.
  Future<Result<TripShare>?> restore(TripShare previous) =>
      _writeLevel(previous.level, previous.showDates, previous.showCost);

  /// Đăng lên Khám phá, hoặc lưu bài đang đăng: cùng là đặt mức Công khai kèm lời kể (TASK-050 §5).
  Future<Result<TripShare>?> publish({required String caption, required bool showDates, required bool showCost}) =>
      _writeLevel(ShareLevel.public, showDates, showCost, caption: _captionEdit(caption));

  /// Hoàn tác đăng, sửa bài: như [restore], thêm lời kể trước đó.
  Future<Result<TripShare>?> restorePost(TripShare previous) =>
      _writeLevel(previous.level, previous.showDates, previous.showCost, caption: _captionEdit(previous.caption));

  static CaptionEdit _captionEdit(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? const CaptionClear() : CaptionSet(trimmed);
  }

  Future<Result<TripShare>?> _writeLevel(
    ShareLevel level,
    bool showDates,
    bool showCost, {
    CaptionEdit caption = const CaptionKeep(),
  }) async {
    final s = _current;
    if (s == null || s.writing) return null;
    // Cờ tắt: không đường nào gửi `link`/`public` (§5), kể cả đăng bài (TASK-050).
    if (level != ShareLevel.private && !ref.read(shareLevelsEnabledProvider)) return null;
    state = AsyncData(s.copyWith(writing: true, sendingLevel: () => level, showDates: showDates, showCost: showCost));
    final posts = ref.read(sharedPostRevisionProvider.notifier);
    final result = await _repo.update(
      tripId,
      level: level,
      showDates: showDates,
      showCost: showCost,
      caption: caption,
    );
    _notePost(posts, result, wasPublic: s.share.level == ShareLevel.public || level == ShareLevel.public);
    if (!ref.mounted) return result;
    final now = _current!;
    state = AsyncData(switch (result) {
      Ok(:final value) => now.copyWith(share: value, writing: false, sendingLevel: () => null),
      Err(failure: ApiFailure(code: 'COMMUNITY_TRIP_NOT_SHAREABLE')) => _reverted(now, notShareable: true),
      Err() => _reverted(now),
    });
    switch (result) {
      case Ok():
        // Mức đổi thì link đổi: key đổi link cũ không còn đúng ý định.
        _rotationKey = null;
        await _afterWrite();
      case Err(:final failure):
        _dropQueued(failure);
    }
    return result;
  }

  /// Báo bảng tin khi lượt ghi làm bài Công khai đổi (TASK-179 §6 luật 7). Gọi trước khi xét `ref.mounted`: tấm đã đóng
  /// thì bảng tin vẫn phải đọc lại. Chuyến không còn thì chỉ báo khi tấm đã đóng; tấm còn mở thì nơi mở tấm tự báo.
  void _notePost(SharedPostRevision posts, Result<TripShare> result, {required bool wasPublic}) {
    if (!wasPublic) return;
    final changed = switch (result) {
      Ok() => true,
      Err(failure: ApiFailure(code: 'TRIP_NOT_FOUND')) => !ref.mounted,
      Err() => false,
    };
    if (changed) posts.bump();
  }

  /// Lượt ghi xong và công tắc còn khác máy chủ: gửi vị trí cuối, báo kết quả cho các lần gạt đã xếp hàng.
  Future<void> _afterWrite() async {
    final queued = _queued;
    _queued = null;
    final failure = await _drainVisibility();
    queued?.complete(failure);
  }

  /// Lượt ghi lỗi, công tắc đã về vị trí máy chủ: các lần gạt đã xếp hàng nhận lỗi đó.
  void _dropQueued(Failure failure) {
    _queued?.complete(failure);
    _queued = null;
  }

  /// Công tắc về vị trí máy chủ đã xác nhận.
  TripShareState _reverted(TripShareState s, {bool? notShareable}) => s.copyWith(
    showDates: s.share.showDates,
    showCost: s.share.showCost,
    writing: false,
    sendingLevel: () => null,
    notShareable: notShareable,
  );

  /// Gạt công tắc, trả lỗi hoặc `null` khi xong (FR-T049-3). Gạt trong lúc đang gửi công tắc: trả `null` ngay, lượt
  /// đang chạy gửi vị trí cuối. Gạt trong lúc đổi mức, đổi link: xếp hàng, nhận kết quả của lượt gửi sau đó.
  Future<Failure?> setShowDates(bool value) => _toggle(showDates: value);

  Future<Failure?> setShowCost(bool value) => _toggle(showCost: value);

  Future<Failure?> _toggle({bool? showDates, bool? showCost}) {
    final s = _current;
    if (s == null) return Future.value();
    state = AsyncData(s.copyWith(showDates: showDates, showCost: showCost));
    if (_draining) return Future.value();
    if (s.writing) return (_queued ??= Completer<Failure?>()).future;
    return _drainVisibility();
  }

  Future<Failure?> _drainVisibility() async {
    if (_draining) return null;
    _draining = true;
    try {
      while (true) {
        final s = _current;
        if (s == null || (s.showDates == s.share.showDates && s.showCost == s.share.showCost)) return null;
        state = AsyncData(s.copyWith(writing: true));
        final posts = ref.read(sharedPostRevisionProvider.notifier);
        final result = await _repo.update(tripId, level: s.share.level, showDates: s.showDates, showCost: s.showCost);
        _notePost(posts, result, wasPublic: s.share.level == ShareLevel.public);
        if (!ref.mounted) return null;
        final now = _current!;
        switch (result) {
          case Ok(:final value):
            state = AsyncData(now.copyWith(share: value, writing: false));
          case Err(:final failure):
            // Chuyến mất lịch trình khi đang chia sẻ: tấm chuyển sang khoá, chỉ cho về Riêng tư (AC-16).
            final notShareable = failure is ApiFailure && failure.code == 'COMMUNITY_TRIP_NOT_SHAREABLE';
            state = AsyncData(_reverted(now, notShareable: notShareable ? true : null));
            return failure;
        }
      }
    } finally {
      _draining = false;
    }
  }

  /// Đổi link. Thử lại sau lỗi mạng, lỗi máy chủ hoặc khi lượt trước còn đang xử lý giữ nguyên `Idempotency-Key`;
  /// lần bấm sau khi đã có kết quả, hoặc sau khi đổi mức, sinh key mới.
  Future<Result<TripShare>?> rotateLink() async {
    final s = _current;
    if (s == null || s.writing) return null;
    final key = _rotationKey ??= generateUuidV7();
    state = AsyncData(s.copyWith(writing: true));
    final posts = ref.read(sharedPostRevisionProvider.notifier);
    final result = await _repo.rotateLink(tripId, idempotencyKey: key);
    // Đổi link không làm bài đổi: chỉ báo khi chuyến không còn.
    if (result is Err) _notePost(posts, result, wasPublic: s.share.level == ShareLevel.public);
    if (!ref.mounted) return result;
    final now = _current!;
    switch (result) {
      case Ok(:final value):
        _rotationKey = null;
        state = AsyncData(now.copyWith(share: value, writing: false));
      case Err(
        failure: OfflineFailure() || NetworkFailure() || ServerFailure() || ApiFailure(code: 'COMMON_IDEMPOTENCY_IN_PROGRESS'),
      ):
        state = AsyncData(now.copyWith(writing: false));
      case Err(failure: final failure && ApiFailure(code: 'COMMUNITY_SHARE_PRIVATE')):
        // Chuyến đã về riêng tư ở máy khác: đọc lại; công tắc theo bản đọc lại.
        _rotationKey = null;
        state = AsyncData(now.copyWith(writing: false));
        _dropQueued(failure);
        ref.invalidateSelf();
        return result;
      case Err():
        _rotationKey = null;
        state = AsyncData(now.copyWith(writing: false));
    }
    await _afterWrite();
    return result;
  }
}
