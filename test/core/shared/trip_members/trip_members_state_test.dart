// TASK-037 · AC 8, 9, 10: lời mời, yêu cầu của tôi và việc từ chối chờ hết giờ hoàn tác.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_members/domain/trip_members.dart';
import 'package:travel_connect/core/shared/trip_members/state/deferred_rejections.dart';
import 'package:travel_connect/core/shared/trip_members/state/my_invitations_controller.dart';
import 'package:travel_connect/core/shared/trip_members/state/my_join_requests_controller.dart';
import 'package:travel_connect/core/shared/trip_members/state/trip_members_providers.dart';

import '../../../support/fake_trip_members_repository.dart';

const _invite = MyTripInvitation(
  id: 'i9',
  tripTitle: 'Đà Nẵng',
  startDate: '2027-02-01',
  endDate: '2027-02-03',
  inviter: minhRef,
  role: TripRole.viewer,
);

ProviderContainer _container(FakeTripMembersRepository repo) {
  final container = ProviderContainer(overrides: [tripMembersRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('Lời mời của tôi', () {
    test('nhận lời: trả mã chuyến, thẻ biến mất; bấm hai lần chỉ gửi một', () async {
      final repo = FakeTripMembersRepository(invitations: const [_invite]);
      final container = _container(repo);
      container.listen(myInvitationsProvider, (_, _) {});
      await container.read(myInvitationsProvider.future);
      final controller = container.read(myInvitationsProvider.notifier);
      repo.gates['accept'] = Completer();

      final first = controller.accept('i9');
      expect(await controller.accept('i9'), isNull);
      repo.gates['accept']!.complete();

      expect((await first as Ok<String>).value, 'trip-of-i9');
      expect(container.read(myInvitationsProvider).value, isEmpty);
      expect(repo.calls.where((c) => c.startsWith('accept')), hasLength(1));
    });

    test('BUG-063 · nhận lời thì đọc lại yêu cầu của tôi: yêu cầu chờ của cùng chuyến đã kết thúc', () async {
      final repo = FakeTripMembersRepository(
        invitations: const [_invite],
        requests: const [MyJoinRequest(id: 'r1', ownerName: 'Minh Anh')],
      );
      final container = _container(repo);
      container
        ..listen(myInvitationsProvider, (_, _) {})
        ..listen(myJoinRequestsProvider, (_, _) {});
      await container.read(myInvitationsProvider.future);
      expect(await container.read(myJoinRequestsProvider.future), hasLength(1));

      repo.requests = const [];
      await container.read(myInvitationsProvider.notifier).accept('i9');

      expect(await container.read(myJoinRequestsProvider.future), isEmpty);
    });

    test('lời mời không còn hoặc hết hạn thì đọc lại danh sách; mất mạng thì giữ nguyên', () async {
      final repo = FakeTripMembersRepository(invitations: const [_invite]);
      final container = _container(repo);
      container.listen(myInvitationsProvider, (_, _) {});
      await container.read(myInvitationsProvider.future);
      final controller = container.read(myInvitationsProvider.notifier);

      repo.failures['accept'] = failOffline;
      expect((await controller.accept('i9') as Err).failure, isA<OfflineFailure>());
      expect(container.read(myInvitationsProvider).value, [_invite]);

      repo
        ..failures['accept'] = apiFailure('TRIP_INVITATION_EXPIRED', 'Lời mời đã hết hạn.')
        ..invitations = const [];
      await controller.accept('i9');
      expect(await container.read(myInvitationsProvider.future), isEmpty);
    });
  });

  group('Yêu cầu vào chuyến của tôi', () {
    test('xin vào thêm một dòng chờ; gửi lại sau lỗi mạng giữ nguyên khoá', () async {
      final repo = FakeTripMembersRepository();
      final container = _container(repo);
      container.listen(myJoinRequestsProvider, (_, _) {});
      await container.read(myJoinRequestsProvider.future);
      final controller = container.read(myJoinRequestsProvider.notifier);

      repo.failures['join'] = failOffline;
      expect(await controller.submit('K7M29Q'), isA<Err<JoinSubmission>>());
      final sent = (await controller.submit('K7M29Q') as Ok<JoinSubmission>).value;

      expect((sent.ownerName, sent.alreadyWaiting), ('Minh Anh', false));
      expect(repo.keys.toSet(), hasLength(1));
      expect(container.read(myJoinRequestsProvider).value!.single.id, 'r-new');
    });

    test('máy chủ đã trả lời dứt khoát thì lần sau dùng khoá mới', () async {
      final repo = FakeTripMembersRepository();
      final container = _container(repo);
      container.listen(myJoinRequestsProvider, (_, _) {});
      final controller = container.read(myJoinRequestsProvider.notifier);

      repo.failures['join'] = apiFailure('TRIP_MEMBER_LIMIT_REACHED', 'Chuyến này đã đủ người.');
      await controller.submit('K7M29Q');
      await controller.submit('K7M29Q');

      expect(repo.keys.toSet(), hasLength(2));
    });

    test('mã của chuyến đang chờ: báo đang chờ, không thêm dòng trùng', () async {
      const waiting = MyJoinRequest(id: 'r1', ownerName: 'Minh Anh');
      final repo = FakeTripMembersRepository(requests: const [waiting])..nextRequest = waiting;
      final container = _container(repo);
      container.listen(myJoinRequestsProvider, (_, _) {});
      await container.read(myJoinRequestsProvider.future);

      final sent = await container.read(myJoinRequestsProvider.notifier).submit('K7M29Q');

      expect((sent as Ok<JoinSubmission>).value.alreadyWaiting, isTrue);
      expect(container.read(myJoinRequestsProvider).value, hasLength(1));
    });

    test('đổi tài khoản lúc đang gửi: yêu cầu của người trước không vào danh sách của người sau', () async {
      final repo = FakeTripMembersRepository();
      final container = _container(repo);
      container.listen(myJoinRequestsProvider, (_, _) {});
      await container.read(myJoinRequestsProvider.future);
      repo.gates['join'] = Completer();

      final sending = container.read(myJoinRequestsProvider.notifier).submit('K7M29Q');
      container.invalidate(communitySessionProvider);
      expect(await container.read(myJoinRequestsProvider.future), isEmpty);
      repo.gates['join']!.complete();
      await sending;

      expect(container.read(myJoinRequestsProvider).value, isEmpty);
    });

    test('thu hồi bỏ dòng; yêu cầu không còn thì đọc lại', () async {
      const waiting = MyJoinRequest(id: 'r1', ownerName: 'Minh Anh');
      final repo = FakeTripMembersRepository(requests: const [waiting]);
      final container = _container(repo);
      container.listen(myJoinRequestsProvider, (_, _) {});
      await container.read(myJoinRequestsProvider.future);
      final controller = container.read(myJoinRequestsProvider.notifier);

      repo.failures['withdraw'] = apiFailure('TRIP_JOIN_REQUEST_NOT_FOUND', 'Yêu cầu này không còn.');
      expect(await controller.withdraw('r1'), isA<Err<void>>());
      expect(await container.read(myJoinRequestsProvider.future), hasLength(1));
      expect(repo.calls.where((c) => c == 'requests'), hasLength(2));

      expect(await controller.withdraw('r1'), isA<Ok<void>>());
      expect(container.read(myJoinRequestsProvider).value, isEmpty);
    });
  });

  group('Từ chối có hoàn tác', () {
    late ProviderContainer container;
    late DeferredRejections rejections;
    late int sent;
    Future<Result<void>> send() async {
      sent++;
      return const Ok(null);
    }

    setUp(() {
      sent = 0;
      container = _container(FakeTripMembersRepository());
      rejections = container.read(deferredRejectionsProvider.notifier);
    });

    test('ẩn ngay, chỉ gửi khi chốt', () async {
      final held = rejections.hold('r1');
      expect(container.read(deferredRejectionsProvider), {'r1'});
      expect(sent, 0);

      expect(await rejections.commit(held, send), isNull);
      expect(sent, 1);
      expect(container.read(deferredRejectionsProvider), {'r1'});
    });

    test('hoàn tác thì hiện lại và không gửi', () async {
      final held = rejections.hold('r1');
      rejections.restore('r1');

      expect(await rejections.commit(held, send), isNull);
      expect(sent, 0);
      expect(container.read(deferredRejectionsProvider), isEmpty);
    });

    test('gửi lỗi thì hiện lại và trả lỗi; người kia đã rút thì coi là xong', () async {
      final offline = rejections.hold('r1');
      expect(await rejections.commit(offline, () async => const Err(OfflineFailure())), isA<OfflineFailure>());
      expect(container.read(deferredRejectionsProvider), isEmpty);

      // BUG-063: lời mời hết hạn trong lúc chờ hoàn tác cũng là xong, thẻ không hiện lại.
      for (final code in ['TRIP_JOIN_REQUEST_NOT_FOUND', 'TRIP_INVITATION_NOT_FOUND', 'TRIP_INVITATION_EXPIRED']) {
        final held = rejections.hold(code);
        expect(await rejections.commit(held, () async => Err(ApiFailure(code: code))), isNull);
        expect(container.read(deferredRejectionsProvider), {code});
        rejections.restore(code);
      }
    });

    test('hết phiên đăng nhập thì bỏ, không gửi bằng tài khoản khác', () async {
      final held = rejections.hold('r1');
      container.invalidate(communitySessionProvider);
      container.read(deferredRejectionsProvider);

      expect(await rejections.commit(held, send), isNull);
      expect(sent, 0);
    });
  });
}
