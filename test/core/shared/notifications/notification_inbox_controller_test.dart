// TASK-149 · TC-T149-7, 16b: tải thêm, bỏ trùng, dừng khi trang rỗng; đọc một, đọc hết trên controller.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/notifications/domain/notification_models.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';

import '../../../support/fake_notification_repository.dart';

(ProviderContainer, FakeNotificationRepository) _container(FakeNotificationRepository repo) {
  final container = ProviderContainer(overrides: [notificationRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(container.dispose);
  // autoDispose: giữ provider sống suốt ca.
  container.listen(notificationInboxControllerProvider, (_, _) {});
  return (container, repo);
}

NotificationInboxController _controller(ProviderContainer c) => c.read(notificationInboxControllerProvider.notifier);

Future<NotificationInboxState> _state(ProviderContainer c) => c.read(notificationInboxControllerProvider.future);

void main() {
  test('TC-T149-7: trang 2 gọi offset=2, bỏ dòng trùng, không gọi trang 3', () async {
    final repo = FakeNotificationRepository();
    repo.onFetch = (offset, _) async => switch (offset) {
      0 => Ok(NotificationPage(items: [sampleNotification('n3'), sampleNotification('n2')], total: 3)),
      _ => Ok(NotificationPage(items: [sampleNotification('n2'), sampleNotification('n1')], total: 3)),
    };
    final (c, _) = _container(repo);
    await _state(c);

    await _controller(c).loadMore();
    await _controller(c).loadMore();

    expect(repo.fetchOffsets, [0, 2]);
    final state = c.read(notificationInboxControllerProvider).requireValue;
    expect(state.items.map((n) => n.id), ['n3', 'n2', 'n1']);
    expect(state.hasMore, isFalse);
  });

  test('TC-T149-16b: trang 2 trả rỗng thì dừng, không có dòng Thử lại, giữ 20 dòng', () async {
    final first = [for (var i = 0; i < 20; i++) sampleNotification('n$i')];
    final repo = FakeNotificationRepository();
    repo.onFetch = (offset, _) async =>
        Ok(NotificationPage(items: offset == 0 ? first : const [], total: 25));
    final (c, _) = _container(repo);
    await _state(c);

    await _controller(c).loadMore();
    await _controller(c).loadMore();

    expect(repo.fetchOffsets, [0, 20]);
    final state = c.read(notificationInboxControllerProvider).requireValue;
    expect(state.items, hasLength(20));
    expect(state.moreFailure, isNull);
    expect(state.hasMore, isFalse);
  });

  test('tải thêm lỗi thì giữ dòng cũ, ghi lỗi; Thử lại gọi lại đúng offset', () async {
    final first = [for (var i = 0; i < 20; i++) sampleNotification('n$i')];
    var failNext = true;
    final repo = FakeNotificationRepository();
    repo.onFetch = (offset, _) async {
      if (offset == 0) return Ok(NotificationPage(items: first, total: 25));
      if (failNext) return const Err(OfflineFailure());
      return Ok(NotificationPage(items: [sampleNotification('n20')], total: 25));
    };
    final (c, _) = _container(repo);
    await _state(c);

    await _controller(c).loadMore();
    var state = c.read(notificationInboxControllerProvider).requireValue;
    expect(state.items, hasLength(20));
    expect(state.moreFailure, isA<OfflineFailure>());

    failNext = false;
    await _controller(c).loadMore();
    state = c.read(notificationInboxControllerProvider).requireValue;
    expect(repo.fetchOffsets, [0, 20, 20]);
    expect(state.items, hasLength(21));
    expect(state.moreFailure, isNull);
  });

  test('lần đầu lỗi không tự thử lại (retry tắt)', () async {
    final repo = FakeNotificationRepository()..onFetch = (_, _) async => const Err(ServerFailure());
    final (c, _) = _container(repo);

    await expectLater(_state(c), throwsA(isA<ServerFailure>()));
    await Future<void>.delayed(const Duration(milliseconds: 300));

    expect(repo.fetchOffsets, [0]);
  });

  test('markRead Ok thay dòng bằng dòng đã đọc của máy chủ', () async {
    final repo = FakeNotificationRepository(items: [sampleNotification('n1'), sampleNotification('n2')]);
    final (c, _) = _container(repo);
    await _state(c);

    final result = await _controller(c).markRead('n1');

    expect((result as Ok<AppNotification>).value.isUnread, isFalse);
    final items = c.read(notificationInboxControllerProvider).requireValue.items;
    expect(items.map((n) => (n.id, n.isUnread)), [('n1', false), ('n2', true)]);
  });

  test('markRead lỗi giữ dòng chưa đọc', () async {
    final repo = FakeNotificationRepository(items: [sampleNotification('n1')])
      ..onMarkRead = (_) async => const Err(OfflineFailure());
    final (c, _) = _container(repo);
    await _state(c);

    final result = await _controller(c).markRead('n1');

    expect((result as Err).failure, isA<OfflineFailure>());
    expect(c.read(notificationInboxControllerProvider).requireValue.items.single.isUnread, isTrue);
  });

  test('readAll Ok đổi mọi dòng đang hiện thành đã đọc; lỗi thì không đổi dòng nào', () async {
    final repo = FakeNotificationRepository(items: [sampleNotification('n1'), sampleNotification('n2')])
      ..onReadAll = () async => const Err(OfflineFailure());
    final (c, _) = _container(repo);
    await _state(c);

    expect(await _controller(c).readAll(), isA<Err>());
    expect(c.read(notificationInboxControllerProvider).requireValue.items.every((n) => n.isUnread), isTrue);

    repo.onReadAll = () async => const Ok((markedCount: 2, unreadCount: 0));
    expect(await _controller(c).readAll(), isA<Ok>());
    expect(c.read(notificationInboxControllerProvider).requireValue.items.any((n) => n.isUnread), isFalse);
  });

  test('reload đọc lại từ offset=0', () async {
    final repo = FakeNotificationRepository(items: [sampleNotification('n1')]);
    final (c, _) = _container(repo);
    await _state(c);

    _controller(c).reload();
    await _state(c);

    expect(repo.fetchOffsets, [0, 0]);
  });

  // Review TASK-149 mục 1: đóng màn khi đang chờ thì controller đã bị huỷ, không được đọc `state`.
  test('đóng màn khi markRead, readAll đang chờ thì trả kết quả, không ném', () async {
    final read = Completer<Result<({AppNotification notification, int unreadCount})>>();
    final all = Completer<Result<({int markedCount, int unreadCount})>>();
    final repo = FakeNotificationRepository(items: [sampleNotification('n1')])
      ..onMarkRead = ((_) => read.future)
      ..onReadAll = (() => all.future);
    final container = ProviderContainer(overrides: [notificationRepositoryProvider.overrideWithValue(repo)]);
    final sub = container.listen(notificationInboxControllerProvider, (_, _) {});
    await container.read(notificationInboxControllerProvider.future);
    final controller = container.read(notificationInboxControllerProvider.notifier);

    final pendingRead = controller.markRead('n1');
    final pendingAll = controller.readAll();
    sub.close();
    container.dispose();
    read.complete(Ok((notification: repo.items.single.read(DateTime.utc(2027)), unreadCount: 0)));
    all.complete(const Ok((markedCount: 1, unreadCount: 0)));

    expect(await pendingRead, isA<Ok<AppNotification>>());
    expect(await pendingAll, isA<Ok<void>>());
  });

  // Review TASK-149 mục 3: tải thêm trong lúc đang đọc lại thì bỏ qua, không gộp trang cũ vào hộp mới.
  test('loadMore khi đang đọc lại thì không gọi trang tiếp', () async {
    final first = [for (var i = 0; i < 20; i++) sampleNotification('n$i')];
    final reloading = Completer<Result<NotificationPage>>();
    var calls = 0;
    final repo = FakeNotificationRepository()
      ..onFetch = (offset, _) {
        calls++;
        if (calls == 2) return reloading.future;
        return Future.value(Ok(NotificationPage(items: first, total: 25)));
      };
    final (c, _) = _container(repo);
    await _state(c);

    _controller(c).reload();
    await Future<void>.delayed(Duration.zero);
    await _controller(c).loadMore();
    reloading.complete(Ok(NotificationPage(items: first, total: 25)));
    await _state(c);

    expect(repo.fetchOffsets, [0, 0]);
    expect(c.read(notificationInboxControllerProvider).requireValue.received, 20);
  });
}
