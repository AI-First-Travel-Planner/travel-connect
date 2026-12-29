// TASK-150 · TC-T150-3 đến 5d: một nguồn số chưa đọc theo phiên; FR-T150-3 đồng bộ từ RD-05.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/core/shared/notifications/state/unread_count_controller.dart';

import '../../../support/fake_notification_repository.dart';

ProviderContainer _container(FakeNotificationRepository? repo) {
  final container = ProviderContainer(
    overrides: [if (repo != null) notificationRepositoryProvider.overrideWithValue(repo)],
  );
  addTearDown(container.dispose);
  container.listen(unreadCountControllerProvider, (_, _) {});
  return container;
}

UnreadCountController _controller(ProviderContainer c) => c.read(unreadCountControllerProvider.notifier);

int? _value(ProviderContainer c) => c.read(unreadCountControllerProvider).value;

void main() {
  test('TC-T150-3: đọc 5 từ máy chủ, set(2) đổi thành 2 mà không gọi mạng thêm', () async {
    final repo = FakeNotificationRepository()..unreadCount = 5;
    final c = _container(repo);

    expect(await c.read(unreadCountControllerProvider.future), 5);
    _controller(c).set(2);

    expect(_value(c), 2);
    expect(repo.unreadCountCalls, 1);
  });

  test('TC-T150-4: refresh() hai lần liền khi lượt đầu chưa xong thì chỉ gọi một lần', () async {
    final repo = FakeNotificationRepository();
    final c = _container(repo);
    await c.read(unreadCountControllerProvider.future);
    final pending = Completer<Result<int>>();
    repo.onUnreadCount = () => pending.future;

    final first = _controller(c).refresh();
    final second = _controller(c).refresh();
    pending.complete(const Ok(4));
    await first;
    await second;

    expect(repo.unreadCountCalls, 2);
    expect(_value(c), 4);
  });

  test('TC-T150-5: chưa gắn repository thì AsyncData(null), không ném, không treo timer thử lại', () async {
    final c = _container(null);

    expect(await c.read(unreadCountControllerProvider.future), isNull);
    final state = c.read(unreadCountControllerProvider);
    expect(state.hasError, isFalse);
    expect(state.value, isNull);
    await _controller(c).refresh();
    expect(c.read(unreadCountControllerProvider).hasError, isFalse);
  });

  test('máy chủ lỗi lần đầu thì AsyncData(null), không ném', () async {
    final repo = FakeNotificationRepository()..onUnreadCount = () async => const Err(OfflineFailure());
    final c = _container(repo);

    expect(await c.read(unreadCountControllerProvider.future), isNull);
    expect(c.read(unreadCountControllerProvider).hasError, isFalse);
  });

  test('TC-T150-5b: set(2) tới trong lúc refresh() đang chờ thì bỏ kết quả 7 của lượt đó', () async {
    final repo = FakeNotificationRepository();
    final c = _container(repo);
    await c.read(unreadCountControllerProvider.future);
    final pending = Completer<Result<int>>();
    repo.onUnreadCount = () => pending.future;

    final refreshing = _controller(c).refresh();
    _controller(c).set(2);
    pending.complete(const Ok(7));
    await refreshing;

    expect(_value(c), 2);
  });

  test('TC-T150-5c: invalidate trong lúc refresh() chờ thì lượt cũ về 4 không đè số 0 của build mới', () async {
    final repo = FakeNotificationRepository();
    final c = _container(repo);
    await c.read(unreadCountControllerProvider.future);
    final pending = Completer<Result<int>>();
    repo.onUnreadCount = () => pending.future;

    final refreshing = _controller(c).refresh();
    repo.onUnreadCount = () async => const Ok(0);
    c.invalidate(unreadCountControllerProvider);
    expect(await c.read(unreadCountControllerProvider.future), 0);
    pending.complete(const Ok(4));
    await refreshing;

    expect(_value(c), 0);
  });

  test('TC-T150-5d: trong lúc refresh() chờ vẫn giữ 3; về Err thì null', () async {
    final repo = FakeNotificationRepository()..unreadCount = 3;
    final c = _container(repo);
    await c.read(unreadCountControllerProvider.future);
    final pending = Completer<Result<int>>();
    repo.onUnreadCount = () => pending.future;

    final refreshing = _controller(c).refresh();
    expect(_value(c), 3);
    expect(c.read(unreadCountControllerProvider).isLoading, isFalse);
    pending.complete(const Err(ServerFailure()));
    await refreshing;

    expect(_value(c), isNull);
    expect(c.read(unreadCountControllerProvider).hasError, isFalse);
  });

  test('set() khi build() còn chờ thì build về không đè số đã đặt', () async {
    final pending = Completer<Result<int>>();
    final repo = FakeNotificationRepository()..onUnreadCount = () => pending.future;
    final c = _container(repo);

    _controller(c).set(2);
    pending.complete(const Ok(9));
    await Future<void>.delayed(Duration.zero);

    expect(_value(c), 2);
  });

  test('§6.5: refresh() khi build() còn chờ thì không gọi chồng, lượt sau vẫn gọi được', () async {
    final pending = Completer<Result<int>>();
    final repo = FakeNotificationRepository()..onUnreadCount = () => pending.future;
    final c = _container(repo);

    final refreshing = _controller(c).refresh();
    expect(repo.unreadCountCalls, 1);
    pending.complete(const Ok(3));
    await refreshing;
    expect(await c.read(unreadCountControllerProvider.future), 3);

    repo.onUnreadCount = () async => const Ok(5);
    await _controller(c).refresh();
    expect(repo.unreadCountCalls, 2);
    expect(_value(c), 5);
  });

  test('FR-T150-3: RD-05 đọc một dòng, đọc hết thì đặt số theo unreadCount của phản hồi', () async {
    final repo = FakeNotificationRepository(items: [sampleNotification('n1'), sampleNotification('n2')])
      ..unreadCount = 2;
    final c = _container(repo);
    c.listen(notificationInboxControllerProvider, (_, _) {});
    await c.read(notificationInboxControllerProvider.future);
    expect(await c.read(unreadCountControllerProvider.future), 2);
    repo.onMarkRead = (id) async => Ok((notification: repo.items.first.read(DateTime.utc(2027)), unreadCount: 5));
    repo.onReadAll = () async => const Ok((markedCount: 5, unreadCount: 1));

    await c.read(notificationInboxControllerProvider.notifier).markRead('n1');
    expect(_value(c), 5);

    await c.read(notificationInboxControllerProvider.notifier).readAll();
    expect(_value(c), 1);
    expect(repo.unreadCountCalls, 1);
  });
}
