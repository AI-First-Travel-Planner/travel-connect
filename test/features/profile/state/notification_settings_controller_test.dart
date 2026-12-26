// TASK-102 · TC-03, TC-06 → TC-09, TC-12: đọc và lưu loại thông báo, mỗi lúc một lần lưu.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/profile/domain/notification_settings.dart';
import 'package:travel_connect/features/profile/state/notification_settings_controller.dart';

import '../../../support/fake_notification_settings_repository.dart';

final _provider = notificationSettingsControllerProvider;

ProviderContainer _container(FakeNotificationSettingsRepository repo) {
  final container = ProviderContainer(
    overrides: [notificationSettingsRepositoryProvider.overrideWithValue(repo)],
    retry: (_, _) => null,
  );
  addTearDown(container.dispose);
  return container;
}

Future<(ProviderContainer, ProviderSubscription<Object?>)> _open(FakeNotificationSettingsRepository repo) async {
  final container = _container(repo);
  final sub = container.listen(_provider, (_, _) {}, onError: (_, _) {});
  await pumpEventQueue();
  return (container, sub);
}

NotificationSettingsState _state(ProviderContainer c) => c.read(_provider).requireValue;

void main() {
  test('đọc giá trị máy chủ', () async {
    final (c, _) = await _open(FakeNotificationSettingsRepository());

    expect(_state(c).settings, const NotificationSettings(tripChanges: true, community: false));
    expect(_state(c).saving, isFalse);
  });

  test('TC-03 · phản hồi không có công tắc nào là lỗi, Thử lại đọc lại', () async {
    final repo = FakeNotificationSettingsRepository(const NotificationSettings());
    final (c, _) = await _open(repo);
    expect(c.read(_provider).error, isA<ServerFailure>());

    repo.settings = const NotificationSettings(community: true);
    c.read(_provider.notifier).retry();
    expect(c.read(_provider), isA<AsyncLoading<NotificationSettingsState>>());
    await pumpEventQueue();
    expect(_state(c).settings, const NotificationSettings(community: true));
    expect(repo.fetches, 2);
  });

  test('TC-06 · đổi ngay, khoá khi đang gửi, lần gọi sau bị bỏ qua', () async {
    final repo = FakeNotificationSettingsRepository()..updateGate = Completer();
    final (c, _) = await _open(repo);
    final controller = c.read(_provider.notifier);

    final first = controller.setKind(NotificationKind.community, on: true);
    expect(_state(c).settings.community, isTrue);
    expect(_state(c).saving, isTrue);
    expect(await controller.setKind(NotificationKind.community, on: false), isNull);
    expect(await controller.setKind(NotificationKind.tripChanges, on: false), isNull);

    repo.updateGate!.complete();
    expect(await first, isNull);
    expect(repo.updates, [(NotificationKind.community, true)]);
    expect(_state(c).saving, isFalse);
    expect(_state(c).settings, const NotificationSettings(tripChanges: true, community: true));
  });

  test('TC-07 · lưu lỗi thì về như cũ và trả lỗi', () async {
    final repo = FakeNotificationSettingsRepository()..updateFailure = const ServerFailure();
    final (c, _) = await _open(repo);

    final failure = await c.read(_provider.notifier).setKind(NotificationKind.tripChanges, on: false);

    expect(failure, isA<ServerFailure>());
    expect(_state(c).settings, const NotificationSettings(tripChanges: true, community: false));
    expect(_state(c).saving, isFalse);
  });

  test('lưu xong mà phản hồi không có công tắc nào: về như cũ và báo lỗi', () async {
    final repo = FakeNotificationSettingsRepository()..updateReply = const NotificationSettings();
    final (c, _) = await _open(repo);

    expect(await c.read(_provider.notifier).setKind(NotificationKind.community, on: true), isA<ServerFailure>());
    expect(_state(c).settings, const NotificationSettings(tripChanges: true, community: false));
  });

  test('TC-09 · theo giá trị máy chủ trả', () async {
    final repo = FakeNotificationSettingsRepository()
      ..updateReply = const NotificationSettings(tripChanges: false, community: false);
    final (c, _) = await _open(repo);

    expect(await c.read(_provider.notifier).setKind(NotificationKind.community, on: true), isNull);
    expect(_state(c).settings, const NotificationSettings(tripChanges: false, community: false));
  });

  test('rời màn khi đang lưu rồi mở lại: vẫn thấy lựa chọn đang lưu, không đọc giá trị cũ', () async {
    final repo = FakeNotificationSettingsRepository()..updateGate = Completer();
    final (c, sub) = await _open(repo);
    final saving = c.read(_provider.notifier).setKind(NotificationKind.community, on: true);
    sub.close();
    await pumpEventQueue();

    final again = c.listen(_provider, (_, _) {});
    await pumpEventQueue();
    expect(_state(c).settings.community, isTrue);
    expect(_state(c).saving, isTrue);
    expect(repo.fetches, 1);

    repo.updateGate!.complete();
    await saving;
    expect(_state(c).saving, isFalse);

    // Lưu xong và không còn màn nào mở: lần sau đọc lại từ máy chủ.
    again.close();
    await pumpEventQueue();
    c.listen(_provider, (_, _) {});
    await pumpEventQueue();
    expect(repo.fetches, 2);
  });

  test('hết phiên khi đang lưu: tài khoản sau đọc lại, kết quả cũ bị bỏ', () async {
    final repo = FakeNotificationSettingsRepository()..updateGate = Completer();
    final (c, sub) = await _open(repo);
    final saving = c.read(_provider.notifier).setKind(NotificationKind.community, on: true);
    sub.close();
    c.invalidate(communitySessionProvider);

    repo.settings = const NotificationSettings(tripChanges: false, community: false);
    c.listen(_provider, (_, _) {});
    await pumpEventQueue();
    expect(repo.fetches, 2);
    expect(_state(c).settings, const NotificationSettings(tripChanges: false, community: false));

    repo.updateReply = const NotificationSettings(tripChanges: true, community: true);
    repo.updateGate!.complete();
    await saving;
    await pumpEventQueue();
    expect(_state(c).settings, const NotificationSettings(tripChanges: false, community: false));
    expect(_state(c).saving, isFalse);
  });
}
