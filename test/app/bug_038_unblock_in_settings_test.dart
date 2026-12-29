// BUG-038: bỏ chặn ở Người đã chặn (RD-47) thì Khám phá và RD-08 trong phiên cũng thôi coi là đã chặn.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/people/presentation/person_screen.dart';
import 'package:travel_connect/features/profile/domain/blocked_person.dart';
import 'package:travel_connect/features/profile/state/blocked_people_controller.dart';

import '../support/fake_blocked_people_repository.dart';
import '../support/fake_community_navigator.dart';

const _id = 'u-minh-anh';
const _person = BlockedPerson(accountId: _id, displayName: 'Minh Anh', username: 'minhanh');

/// Có [gate] thì lệnh chặn, bỏ chặn từ RD-08 đợi rồi hỏng.
class _Repo extends MockCommunityRepository {
  _Repo() : super(latency: Duration.zero);

  Completer<void>? gate;

  @override
  Future<Result<void>> setBlocked(String accountId, bool blocked) async {
    final wait = gate;
    if (wait == null) return super.setBlocked(accountId, blocked);
    await wait.future;
    return const Err(OfflineFailure());
  }
}

void main() {
  late _Repo community;
  late FakeBlockedPeopleRepository settings;
  late ProviderContainer c;
  late ProviderSubscription<Object?> screen;

  /// Chặn ở RD-08 rồi mở RD-47.
  setUp(() async {
    community = _Repo();
    settings = FakeBlockedPeopleRepository([_person]);
    c = ProviderContainer(
      overrides: [
        ...communityOverrides(community, FakeCommunityNavigator()),
        blockedPeopleRepositoryProvider.overrideWithValue(settings),
      ],
      retry: (_, _) => null,
    );
    await c.read(communityInteractionsProvider.notifier).setBlocked(_id, true);
    screen = c.listen(blockedPeopleControllerProvider, (_, _) {});
    await c.read(blockedPeopleControllerProvider.future);
  });
  tearDown(() => c.dispose());

  CommunityInteractions session() => c.read(communityInteractionsProvider);
  BlockedPeopleController actions() => c.read(blockedPeopleControllerProvider.notifier);
  Future<FeedPost> post() async => (await community.fetchPost('p2') as Ok<FeedPost>).value;

  test('bỏ chặn xong thì bài hiện lại và bảng tin được báo để tải lại', () async {
    // Hỏi bài lúc máy chủ chưa chặn; ở đây chỉ xét trạng thái trong phiên.
    await community.setBlocked(_id, false);
    final p = await post();
    expect(p.author.accountId, _id);
    expect(session().isVisible(p), isFalse);
    final before = session().hideRevision;

    await actions().unblock(_person);

    expect(session().isBlocked(_id, fallback: true), isFalse);
    expect(session().isVisible(p), isTrue);
    expect(session().hideRevision, greaterThan(before));
  });

  test('Hoàn tác thì phiên ghi đã chặn và thôi theo dõi', () async {
    await actions().unblock(_person);
    await community.setBlocked(_id, false);
    await c.read(communityInteractionsProvider.notifier).setFollowing(_id, true);

    expect(await actions().undo(_id), isNull);

    expect(session().isBlocked(_id), isTrue);
    expect(session().isFollowing(_id, fallback: true), isFalse);
  });

  test('bỏ chặn hoặc Hoàn tác hỏng thì phiên giữ nguyên', () async {
    settings.unblockFailure = const OfflineFailure();
    await actions().unblock(_person);
    expect(session().isBlocked(_id), isTrue);

    settings
      ..unblockFailure = null
      ..blockFailure = const OfflineFailure();
    await actions().unblock(_person);
    await actions().undo(_id);
    expect(session().isBlocked(_id, fallback: true), isFalse);
  });

  test('lệnh bỏ chặn cũ từ RD-08 về muộn và hỏng thì không đưa trạng thái đã chặn trở lại', () async {
    final gate = community.gate = Completer<void>();
    final slow = c.read(communityInteractionsProvider.notifier).setBlocked(_id, false);
    await actions().unblock(_person);
    gate.complete();
    expect(await slow, isA<OfflineFailure>());
    expect(session().isBlocked(_id, fallback: true), isFalse);
  });

  test('rời RD-47 trước khi bỏ chặn xong thì phiên vẫn được cập nhật', () async {
    final gate = settings.unblockGate = Completer<void>();
    final done = actions().unblock(_person);
    screen.close();
    await Future<void>.delayed(Duration.zero);
    gate.complete();
    await done;
    expect(session().isBlocked(_id, fallback: true), isFalse);
  });

  test('hết phiên giữa chừng thì không ghi vào phiên của người sau', () async {
    final gate = settings.unblockGate = Completer<void>();
    final done = actions().unblock(_person);
    c.invalidate(communitySessionProvider);
    c.read(communityInteractionsProvider);
    gate.complete();
    await done;
    expect(session().blocked, isEmpty);
    expect(session().hideRevision, 0);
  });

  testWidgets('RD-08 mở lại là trang bình thường', (tester) async {
    await actions().unblock(_person);
    await community.setBlocked(_id, false);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(theme: AppTheme.light(), home: const PersonScreen(accountId: _id)),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Bạn đã chặn Minh Anh'), findsNothing);
    expect(find.byKey(const Key('person-follow')), findsOneWidget);
  });
}
