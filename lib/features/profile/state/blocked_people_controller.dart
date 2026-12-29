import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../domain/blocked_people_repository.dart';
import '../domain/blocked_person.dart';

/// Nguồn danh sách chặn; `lib/core/di/data_overrides.dart` gắn bản nối backend, test gắn bản giả.
final blockedPeopleRepositoryProvider = Provider<BlockedPeopleRepository>(
  (ref) => throw UnimplementedError('blockedPeopleRepositoryProvider chưa được override'),
);

@immutable
class BlockedPeopleState {
  const BlockedPeopleState({
    required this.people,
    required this.total,
    this.loadingMore = false,
    this.moreFailure,
    this.busyId,
  });

  final List<BlockedPerson> people;

  /// Tổng số người đang chặn trên máy chủ, đã trừ người vừa bỏ chặn ở màn này.
  final int total;
  final bool loadingMore;

  /// Trang sau đọc lỗi: phần đã có vẫn hiện, cuối danh sách có Thử lại.
  final Failure? moreFailure;

  /// Tài khoản đang bỏ chặn hoặc chặn lại; khác `null` thì mọi nút Bỏ chặn tắt.
  final String? busyId;

  bool get hasMore => people.length < total;

  BlockedPeopleState copyWith({
    List<BlockedPerson>? people,
    int? total,
    bool loadingMore = false,
    Failure? moreFailure,
    String? busyId,
  }) =>
      BlockedPeopleState(
        people: people ?? this.people,
        total: total ?? this.total,
        loadingMore: loadingMore,
        moreFailure: moreFailure,
        busyId: busyId,
      );
}

/// Người đã chặn trên RD-47e. `autoDispose`: rời màn là bỏ, mở lại đọc từ máy chủ (TASK-101 §5b).
final blockedPeopleControllerProvider =
    AsyncNotifierProvider.autoDispose<BlockedPeopleController, BlockedPeopleState>(BlockedPeopleController.new);

class BlockedPeopleController extends AsyncNotifier<BlockedPeopleState> {
  static const _notFound = 'COMMUNITY_PROFILE_NOT_FOUND';

  // Giữ riêng: câu báo có Hoàn tác còn hiện sau khi rời màn, lúc đó không đọc `ref` được nữa.
  late BlockedPeopleRepository _repo;
  late ProviderContainer _container;
  Future<void> _running = Future.value();

  @override
  Future<BlockedPeopleState> build() async {
    final repo = _repo = ref.watch(blockedPeopleRepositoryProvider);
    _container = ref.container;
    return switch (await repo.fetch()) {
      Ok(:final value) => BlockedPeopleState(people: _unique(value.items), total: value.total),
      Err(:final failure) => throw failure,
    };
  }

  /// Nút Thử lại của cả màn; `asReload` để màn hiện lại đang tải.
  void retry() => ref.invalidateSelf(asReload: true);

  /// Đọc lại danh sách, kể cả khi màn đã đóng rồi mở lại với controller khác.
  void _reload() => _container.invalidate(blockedPeopleControllerProvider);

  /// Phiên cộng đồng theo việc vừa ghi xong, để Khám phá và RD-08 không giữ trạng thái chặn cũ. Chưa màn nào dùng
  /// trạng thái đó thì không có gì để sửa; [session] khác thì đã sang tài khoản khác.
  void _syncSession(Object session, String accountId, {required bool blocked}) {
    if (!_container.read(communityInteractionsProvider.exists)) return;
    if (!identical(session, _container.read(communitySessionProvider))) return;
    _container.read(communityInteractionsProvider.notifier).acceptBlocked(accountId, blocked);
  }

  /// Tải trang sau. `offset` là số người đang hiện, vì bỏ chặn làm danh sách trên máy chủ ngắn lại.
  Future<void> loadMore() async {
    final now = state.value;
    if (now == null || !now.hasMore || now.loadingMore || now.busyId != null) return;
    // `ref` của lần dựng này: danh sách đã đọc lại thì bỏ kết quả cũ.
    final ref = this.ref;
    state = AsyncData(now.copyWith(loadingMore: true));
    final work = _repo.fetch(offset: now.people.length);
    _running = work;
    final result = await work;
    if (!ref.mounted) return;
    switch (result) {
      case Ok(:final value):
        final people = _unique([...now.people, ...value.items]);
        // Không có ai mới thì coi là hết, tránh gọi mãi khi tổng số lệch.
        state = AsyncData(now.copyWith(people: people, total: people.length == now.people.length ? people.length : value.total));
      case Err(:final failure):
        state = AsyncData(now.copyWith(moreFailure: failure));
    }
  }

  /// Bỏ chặn. `null`: đang bận nên bỏ qua, hoặc hỏng khi đã hết phiên nên không báo. `Ok(true)`: đã bỏ chặn, hoàn tác được.
  /// `Ok(false)`: tài khoản không còn, chỉ bỏ dòng.
  Future<Result<bool>?> unblock(BlockedPerson person) async {
    final now = state.value;
    if (now == null || now.loadingMore || now.busyId != null) return null;
    final ref = this.ref;
    state = AsyncData(now.copyWith(busyId: person.accountId, moreFailure: now.moreFailure));
    final session = _container.read(communitySessionProvider);
    final work = _repo.unblock(person.accountId);
    _running = work;
    final result = await work;
    final gone = result is Err<void> && _isNotFound(result.failure);
    if (result case Err(:final failure) when !gone) {
      if (ref.mounted) state = AsyncData(now);
      return identical(session, _container.read(communitySessionProvider)) ? Err(failure) : null;
    }
    _syncSession(session, person.accountId, blocked: false);
    if (!ref.mounted) {
      _reload();
    } else {
      final next = now.copyWith(
        people: [for (final p in now.people) if (p.accountId != person.accountId) p],
        total: now.total - 1,
        moreFailure: now.moreFailure,
      );
      state = AsyncData(next);
      if (next.people.isEmpty && next.hasMore) unawaited(loadMore());
    }
    return Ok(!gone);
  }

  /// Chặn lại người vừa bỏ chặn rồi đọc lại danh sách. Trả lỗi nếu chưa chặn lại được.
  Future<Failure?> undo(String accountId) async {
    // Đợi việc đang chạy xong để danh sách đọc lại không bị kết quả cũ ghi đè.
    for (Future<void>? done; !identical(done, _running);) {
      done = _running;
      await done;
    }
    final ref = this.ref;
    if (ref.mounted) {
      if (state.value case final now?) state = AsyncData(now.copyWith(busyId: accountId));
    }
    final session = _container.read(communitySessionProvider);
    final work = _repo.block(accountId);
    _running = work;
    final result = await work;
    if (result case Err(:final failure)) {
      if (ref.mounted) {
        if (state.value case final now?) state = AsyncData(now.copyWith());
      }
      return failure;
    }
    _syncSession(session, accountId, blocked: true);
    _reload();
    return null;
  }

  /// Mỗi người chỉ hiện một lần (phiếu §6).
  static List<BlockedPerson> _unique(List<BlockedPerson> people) {
    final seen = <String>{};
    return [for (final p in people) if (seen.add(p.accountId)) p];
  }

  static bool _isNotFound(Failure failure) => failure is ApiFailure && failure.code == _notFound;
}
