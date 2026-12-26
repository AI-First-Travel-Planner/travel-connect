// Hết phiên thì trạng thái cộng đồng của người trước không còn; gửi lại cùng nội dung thì giữ khoá.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/people/state/person_controller.dart';
import 'package:travel_connect/features/post/state/post_controller.dart';

import '../../../support/auth_mocks.dart';
import '../../../support/fake_community_navigator.dart';

class _KeyRepo extends MockCommunityRepository {
  _KeyRepo() : super(latency: Duration.zero);

  final keys = <String>[];
  Failure? fail;
  Completer<void>? gate;

  Future<Result<void>> _reply(String key) async {
    keys.add(key);
    return fail == null ? const Ok(null) : Err(fail!);
  }

  @override
  Future<Result<void>> addPlaceToTrip({required String placeId, required String tripId, required String idempotencyKey}) =>
      _reply(idempotencyKey);

  @override
  Future<Result<void>> sendPost(String postId, List<String> targetIds, {required String idempotencyKey}) =>
      _reply(idempotencyKey);

  @override
  Future<Result<void>> inviteToTrip({required String accountId, required String tripId, required String idempotencyKey}) =>
      _reply(idempotencyKey);

  @override
  Future<Result<void>> report({
    required ReportTarget target,
    required String targetId,
    required ReportReason reason,
    required String idempotencyKey,
  }) =>
      _reply(idempotencyKey);

  @override
  Future<Result<void>> setAuthorHidden(String accountId, bool hidden) async {
    await gate?.future;
    return fail == null ? const Ok(null) : Err(fail!);
  }
}

/// Năm cổng cộng đồng đọc từ [container]; TASK-108 tách thêm bình luận và an toàn.
List<Object> _ports(ProviderContainer container) => [
      container.read(feedRepositoryProvider),
      container.read(peopleRepositoryProvider),
      container.read(sharedTripRepositoryProvider),
      container.read(commentRepositoryProvider),
      container.read(safetyRepositoryProvider),
    ];

void main() {
  test('TC-T108-12, AC-T108-6: cổng còn dùng dữ liệu mẫu đều là cùng một bản', () {
    final container = ProviderContainer(overrides: remoteOverrides);
    addTearDown(container.dispose);

    final mocks = _ports(container).whereType<MockCommunityRepository>().toList();

    for (final mock in mocks) {
      expect(mock, same(mocks.first));
    }
  });

  test('TC-T108-13: hết phiên thì cả năm cổng ra bản mới', () {
    final container = ProviderContainer(overrides: remoteOverrides);
    addTearDown(container.dispose);
    final before = _ports(container);

    container.invalidate(communitySessionProvider);

    final after = _ports(container);
    for (var i = 0; i < before.length; i++) {
      expect(after[i], isNot(same(before[i])));
    }
  });

  test('hết phiên: cổng dữ liệu mẫu và trạng thái trong phiên làm mới', () async {
    final container = ProviderContainer(overrides: remoteOverrides);
    addTearDown(container.dispose);
    final before = container.read(feedRepositoryProvider);
    container.read(communityInteractionsProvider.notifier).setCommentCount('p1', 9);

    container.invalidate(communitySessionProvider);

    expect(container.read(feedRepositoryProvider), isNot(same(before)));
    expect(container.read(communityInteractionsProvider).commentCounts, isEmpty);
  });

  test('thao tác của phiên trước về muộn thì không ghi vào phiên mới', () async {
    final repo = _KeyRepo()
      ..gate = Completer<void>()
      ..fail = const OfflineFailure();
    final container = communityContainer(repo);
    addTearDown(container.dispose);
    final old = container.read(communityInteractionsProvider.notifier).setAuthorHidden('u-minh-anh', true);
    container.invalidate(communitySessionProvider);
    container.read(communityInteractionsProvider);
    unawaited(Future.microtask(() => repo.gate!.complete()));

    expect(await old, isNull);
    expect(container.read(communityInteractionsProvider).hiddenAuthors, isEmpty);
  });

  testWidgets('đăng xuất trong app thì bỏ lượt thích, ẩn, theo dõi của người trước', (tester) async {
    final auth = MockAuthRepository();
    when(() => auth.fetchAccount()).thenAnswer((_) async => Ok(testAccount()));
    // TASK-108 §6.6: TASK-109→113 đổi cổng sang backend, nên ca này gắn dữ liệu mẫu ở scope con. Provider không khai
    // `dependencies` vẫn đọc cổng ở scope gốc, vì vậy override cả `communityInteractionsProvider`.
    final repo = MockCommunityRepository();
    await tester.pumpWidget(ProviderScope(
      overrides: remoteOverrides,
      child: ProviderScope(
        overrides: [
          feedRepositoryProvider.overrideWithValue(repo),
          peopleRepositoryProvider.overrideWithValue(repo),
          sharedTripRepositoryProvider.overrideWithValue(repo),
          commentRepositoryProvider.overrideWithValue(repo),
          safetyRepositoryProvider.overrideWithValue(repo),
          communityInteractionsProvider.overrideWith(CommunityInteractionsController.new),
        ],
        child: TravelConnectApp(
          authRepository: auth,
          launch: LaunchStore(onboarded: true, signedIn: true, email: 'a@example.com', verified: true),
        ),
      ),
    ));
    await tester.pump();
    final container = ProviderScope.containerOf(tester.element(find.byType(TravelConnectApp)));
    // TC-T108-14: năm cổng của ca này đều là dữ liệu mẫu.
    expect(_ports(container), everyElement(isA<MockCommunityRepository>()));
    container.read(communityInteractionsProvider.notifier).setCommentCount('p1', 9);
    final interactions = container.read(communityInteractionsProvider.notifier);
    unawaited(interactions.setPostHidden('p2', true));
    unawaited(interactions.setAuthorHidden('u-thu-ha', true));
    unawaited(interactions.setFollowing('u-minh-anh', true));
    await tester.pump(const Duration(seconds: 1));
    final before = container.read(communityInteractionsProvider);
    expect(before.commentCounts, isNotEmpty);
    expect(before.hiddenPosts['p2'], isTrue);
    expect(before.hiddenAuthors['u-thu-ha'], isTrue);
    expect(before.isFollowing('u-minh-anh', fallback: false), isTrue);

    LaunchScope.maybeOf(tester.element(find.text(L10n.homeQuestion)))!.onSignOut!();
    await tester.pumpAndSettle();

    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    final after = container.read(communityInteractionsProvider);
    expect(after.commentCounts, isEmpty);
    expect(after.hiddenPosts['p2'], isNot(true));
    expect(after.hiddenAuthors['u-thu-ha'], isNot(true));
    expect(after.isFollowing('u-minh-anh', fallback: false), isFalse);
  });

  test('gửi hỏng rồi gửi lại thì giữ khoá, gửi xong thì lần sau là khoá mới', () async {
    final repo = _KeyRepo();
    final container = communityContainer(repo);
    addTearDown(container.dispose);
    final post = container.read(postActionsProvider);
    final invites = container.read(personInvitesProvider);
    final interactions = container.read(communityInteractionsProvider.notifier);
    for (final send in <Future<Failure?> Function()>[
      () => post.addPlace(placeId: 'x', tripId: 't'),
      () => post.send('p1', ['a', 'b']),
      () => invites.invite('u', 't'),
      () => interactions.report(ReportTarget.post, 'p1', ReportReason.offensive),
    ]) {
      repo.keys.clear();
      repo.fail = const NetworkFailure();
      expect(await send(), isA<NetworkFailure>());
      repo.fail = null;
      expect(await send(), isNull);
      expect(await send(), isNull);
      expect(repo.keys[1], repo.keys[0]);
      expect(repo.keys[2], isNot(repo.keys[1]));
    }
  });
}
