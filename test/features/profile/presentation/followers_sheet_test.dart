// TASK-183 · TC-T183-4 đến 7, 11 đến 15, 17, 18, 21 đến 23: tấm người theo dõi, đang theo dõi mở từ RD-36.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show avatarOverride;
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/domain/community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_follow_repository.dart';
import '../../../support/profile_scope.dart' show legacyTripOverride;
import '../../../support/profile_count.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _blockedText = 'Bạn đã chặn người này. Bỏ chặn để tiếp tục.';
const _blocked = ApiFailure(code: 'COMMUNITY_BLOCKED', messageVi: _blockedText);

/// Mở một màn trống thay cho RD-08, để Trang cá nhân nằm dưới.
class _PushingNavigator extends FakeCommunityNavigator {
  @override
  Future<void> openPerson(BuildContext context, String accountId, {bool isMe = false}) async {
    await super.openPerson(context, accountId, isMe: isMe);
    if (!context.mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('RD-08'))));
  }
}

MyProfile _binh(int followers, int following) => MyProfile(
      accountId: 'binh',
      displayName: 'Bình',
      username: 'binh_ng',
      bio: 'Mê biển',
      followerCount: followers,
      followingCount: following,
    );

Finder _inSheet(Finder matching) => find.descendant(of: find.byType(BottomSheet), matching: matching);
Finder _button(String label) => _inSheet(find.widgetWithText(AppButton, label));

/// Nút của một người: cùng hàng với tên.
Finder _buttonOf(String name) => find.descendant(
      of: find.ancestor(of: _inSheet(find.text(name)), matching: find.byType(Row)).last,
      matching: find.byType(AppButton),
    );
String _labelOf(WidgetTester tester, String name) => tester.widget<AppButton>(_buttonOf(name)).label;

void main() {
  late FakeFollowRepository repo;
  late FakeProfileRepository profiles;
  late FakeCommunityNavigator navigator;

  /// RD-36 với hai số khớp [fake]; máy chủ nhận lệnh nào thì hai số của hồ sơ đổi theo.
  Future<void> pump(
    WidgetTester tester,
    FakeFollowRepository fake, {
    FakeCommunityNavigator? nav,
    Size size = const Size(400, 1200),
  }) async {
    repo = fake;
    navigator = nav ?? FakeCommunityNavigator();
    MyProfile now() => _binh(repo.followers.length, repo.following.length);
    profiles = FakeProfileRepository(profile: now());
    repo.onWrite = () => profiles.profile = now();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(profiles),
        avatarOverride,
        legacyTripOverride,
        ...communityOverrides(repo, navigator),
      ],
      retry: (_, _) => null,
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MeScreen(),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Finder followersCount(int n) => findProfileCount('$n ${L10n.meFollowersUnit}');
  Finder followingCount(int n) => findProfileCount('$n ${L10n.meFollowingUnit}');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) => tap(
        tester,
        _inSheet(find.byWidgetPredicate((w) => w is AppIconButton && w.label == _vi.communityClose)),
      );

  testWidgets('TC-T183-4, AC-T183-1: chạm từng số mở đúng tấm, đúng người và thứ tự', (tester) async {
    await pump(
      tester,
      FakeFollowRepository(followers: fakePeople(3), following: fakePeople(8, following: true).skip(3).toList()),
    );

    await tap(tester, followersCount(3));
    expect(_inSheet(find.text(L10n.meFollowersTitle)), findsOneWidget);
    expect(_inSheet(find.text('@nguoi_1')), findsOneWidget);
    final tops = [for (var i = 1; i <= 3; i++) tester.getTopLeft(_inSheet(find.text('Người $i'))).dy];
    expect(tops, [...tops]..sort());
    expect(repo.reads.single, (accountId: 'binh', kind: FollowListKind.followers, offset: 0));
    await close(tester);
    expect(find.byType(BottomSheet), findsNothing);

    await tap(tester, followingCount(5));
    expect(_inSheet(find.text(L10n.meFollowingTitle)), findsWidgets);
    expect(_inSheet(find.text('Người 4')), findsOneWidget);
    expect(_inSheet(find.text('Người 1')), findsNothing);
    expect(repo.reads.last.kind, FollowListKind.following);
    expect(find.text('Minh Anh'), findsNothing);
    expect(find.text('Quốc Huy'), findsNothing);
  });

  testWidgets('TC-T183-5, AC-T183-2: bỏ theo dõi thì dòng giữ chỗ, chạm lại là theo dõi lại', (tester) async {
    await pump(tester, FakeFollowRepository(following: fakePeople(3, following: true)));
    await tap(tester, followingCount(3));
    final top = tester.getTopLeft(_inSheet(find.text('Người 1')));

    await tap(tester, _buttonOf('Người 1'));
    expect(_labelOf(tester, 'Người 1'), L10n.meFollow);
    expect(tester.getTopLeft(_inSheet(find.text('Người 1'))), top);

    await tap(tester, _buttonOf('Người 1'));
    expect(_labelOf(tester, 'Người 1'), L10n.meFollowingLabel);
    expect(tester.getTopLeft(_inSheet(find.text('Người 1'))), top);
    expect(repo.writes, [('u1', false), ('u1', true)]);
  });

  testWidgets('TC-T183-6: người theo dõi mình mà mình chưa theo dõi thì có nút Theo dõi lại', (tester) async {
    await pump(tester, FakeFollowRepository(followers: fakePeople(2), following: [fakePeople(2).first]));
    await tap(tester, followersCount(2));
    expect(_labelOf(tester, 'Người 1'), L10n.meFollowingLabel);
    expect(_labelOf(tester, 'Người 2'), L10n.meFollowAgain);

    await tap(tester, _buttonOf('Người 2'));
    expect(_button(L10n.meFollowingLabel), findsNWidgets(2));
    expect(repo.writes, [('u2', true)]);

    await tap(tester, _buttonOf('Người 1'));
    expect(_labelOf(tester, 'Người 1'), L10n.meFollowAgain);
  });

  testWidgets('TC-T183-7, AC-T183-3: máy chủ từ chối hoặc mất mạng thì nút về như cũ, câu lỗi trên tấm', (tester) async {
    await pump(tester, FakeFollowRepository(followers: fakePeople(1)));
    await tap(tester, followersCount(1));

    repo.writeFailure = _blocked;
    await tap(tester, _button(L10n.meFollowAgain));
    expect(_button(L10n.meFollowAgain), findsOneWidget);
    expect(_inSheet(find.text(_blockedText)), findsOneWidget);

    // Câu báo che dòng cuối tấm cho tới khi tự tắt.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    repo.writeFailure = const OfflineFailure();
    await tap(tester, _button(L10n.meFollowAgain));
    expect(_button(L10n.meFollowAgain), findsOneWidget);
    expect(_inSheet(find.text(_vi.stateOfflineMessage)), findsOneWidget);
  });

  testWidgets('TC-T183-11: trang sau lỗi thì giữ người đã có, Thử lại tải tiếp', (tester) async {
    await pump(tester, FakeFollowRepository(followers: fakePeople(25)), size: const Size(400, 800));
    await tap(tester, followersCount(25));
    repo.listFailure = const OfflineFailure();
    final list = _inSheet(find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(_inSheet(find.text(_vi.stateRetry)), 200, scrollable: list);
    await tester.pumpAndSettle();
    expect(_inSheet(find.text(_vi.stateOfflineMessage)), findsOneWidget);
    expect(_inSheet(find.text('Người 20')), findsOneWidget);

    repo.listFailure = null;
    await tap(tester, _inSheet(find.text(_vi.stateRetry)));
    await tester.scrollUntilVisible(_inSheet(find.text('Người 25')), 200, scrollable: list);
    expect(_inSheet(find.text(_vi.stateRetry)), findsNothing);
    expect(_inSheet(find.byType(CircularProgressIndicator)), findsNothing);
  });

  group('TC-T183-12, AC-T183-7 · trạng thái của tấm', () {
    testWidgets('đang tải', (tester) async {
      await pump(tester, FakeFollowRepository(followers: fakePeople(1)));
      final gate = repo.listGate = Completer<void>();
      await tester.tap(followersCount(1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(_inSheet(find.text(L10n.meFollowersTitle)), findsOneWidget);
      expect(_inSheet(find.byType(StateView)), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(_inSheet(find.byType(StateView)), findsNothing);
      expect(_inSheet(find.text('Người 1')), findsOneWidget);
    });

    testWidgets('lỗi máy chủ, mất mạng, rồi Thử lại', (tester) async {
      await pump(tester, FakeFollowRepository(followers: fakePeople(1)));
      repo.listFailure = const ServerFailure();
      await tap(tester, followersCount(1));
      expect(_inSheet(find.byType(StateView)), findsOneWidget);
      expect(_inSheet(find.text(_vi.stateOfflineMessage)), findsNothing);

      repo.listFailure = const OfflineFailure();
      await tap(tester, _inSheet(find.text(_vi.stateRetry)));
      expect(_inSheet(find.text(_vi.stateOfflineMessage)), findsOneWidget);
      expect(_inSheet(find.text(L10n.meNoFollowers)), findsNothing);

      repo.listFailure = null;
      await tap(tester, _inSheet(find.text(_vi.stateRetry)));
      expect(_inSheet(find.text('Người 1')), findsOneWidget);
    });
  });

  testWidgets('TC-T183-13, AC-T183-5: chạm tên thì đóng tấm rồi mở trang người đó', (tester) async {
    await pump(tester, FakeFollowRepository(followers: fakePeople(2)));
    await tap(tester, followersCount(2));
    await tap(tester, _inSheet(find.text('Người 2')));
    expect(find.byType(BottomSheet), findsNothing);
    expect(navigator.calls, ['person:u2']);
  });

  testWidgets('TC-T183-14, AC-T183-6: bỏ theo dõi thì số trên trang đổi, không hiện lại đang tải', (tester) async {
    await pump(tester, FakeFollowRepository(following: fakePeople(5, following: true)));
    await tap(tester, followingCount(5));
    final gate = profiles.fetchGate = Completer<void>();
    await tap(tester, _buttonOf('Người 1'));
    await close(tester);

    expect(followingCount(5), findsOneWidget);
    expect(find.byType(StateView), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(followingCount(4), findsOneWidget);
    expect(find.text('Bình'), findsOneWidget);
    expect(find.text('Mê biển'), findsOneWidget);
  });

  testWidgets('TC-T183-15: đóng tấm trước khi máy chủ trả lời thì số vẫn đổi; đọc lại lỗi thì giữ số', (tester) async {
    await pump(tester, FakeFollowRepository(following: fakePeople(5, following: true)));
    await tap(tester, followingCount(5));
    final gate = repo.writeGate = Completer<void>();
    await tap(tester, _buttonOf('Người 1'));
    await close(tester);
    expect(profiles.fetchCount, 1, reason: 'máy chủ chưa nhận thì chưa đọc lại');
    expect(followingCount(5), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(followingCount(4), findsOneWidget);

    profiles.fetchFailure = const OfflineFailure();
    await tap(tester, followingCount(4));
    await tap(tester, _buttonOf('Người 2'));
    await close(tester);
    expect(profiles.fetchCount, 3);
    expect(followingCount(4), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(StateView), findsNothing);
  });

  testWidgets('FR-T183-2: mở lại tấm là đọc lại, người vừa bỏ theo dõi không còn', (tester) async {
    await pump(tester, FakeFollowRepository(following: fakePeople(3, following: true)));
    await tap(tester, followingCount(3));
    await tap(tester, _buttonOf('Người 1'));
    await close(tester);

    await tap(tester, followingCount(2));
    expect(_inSheet(find.text('Người 1')), findsNothing);
    expect(_inSheet(find.text('Người 2')), findsOneWidget);
    expect(repo.reads, hasLength(2));
  });

  testWidgets('§6 mục 9: hết phiên khi Trang cá nhân còn mở thì không đọc lại hồ sơ vì hai số', (tester) async {
    await pump(tester, FakeFollowRepository(following: fakePeople(3, following: true)));
    await tap(tester, followingCount(3));
    await tap(tester, _buttonOf('Người 1'));
    await close(tester);
    expect(profiles.fetchCount, 2);

    ProviderScope.containerOf(tester.element(find.byType(MeScreen))).invalidate(communitySessionProvider);
    await tester.pumpAndSettle();
    expect(profiles.fetchCount, 2);
  });

  testWidgets('TC-T183-17: cỡ chữ 130%, khung 360 × 800, tên dài không tràn', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const long = AuthorRef(
      accountId: 'u1',
      displayName: 'Nguyễn Hoàng Phương Thảo Vy Khánh An',
      username: 'nguyen_hoang_phuong_thao_vy_30',
    );
    await pump(tester, FakeFollowRepository(followers: [long]), size: const Size(360, 800));
    await tap(tester, followersCount(1));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(_button(L10n.meFollowAgain)).height, greaterThanOrEqualTo(48));
    await tap(tester, _button(L10n.meFollowAgain));
    expect(_button(L10n.meFollowingLabel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TC-T183-18: trình đọc màn hình đọc hai số là nút, nút trong dòng kèm tên', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, FakeFollowRepository(followers: fakePeople(2), following: [fakePeople(2).first]));
    for (final label in ['2 ${L10n.meFollowersUnit}', '1 ${L10n.meFollowingUnit}']) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(label: label, isButton: true, hasTapAction: true),
      );
    }

    await tap(tester, followersCount(2));
    for (final label in ['${L10n.meFollowingLabel} Người 1', '${L10n.meFollowAgain} Người 2']) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(label: label, isButton: true, hasTapAction: true),
      );
    }
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Người 1'))),
      isSemantics(isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('TC-T183-21: đóng tấm rồi lệnh mới hỏng thì báo ở Trang cá nhân, hai số giữ nguyên', (tester) async {
    await pump(tester, FakeFollowRepository(following: fakePeople(5, following: true)));
    await tap(tester, followingCount(5));
    final gate = repo.writeGate = Completer<void>();
    repo.writeFailure = _blocked;
    await tap(tester, _buttonOf('Người 1'));
    await close(tester);
    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text(_blockedText), findsOneWidget);
    expect(followingCount(5), findsOneWidget);
    expect(profiles.fetchCount, 1);
  });

  testWidgets('TC-T183-22: chặn ở trang của họ rồi quay lại thì hai số theo hồ sơ mới', (tester) async {
    await pump(
      tester,
      FakeFollowRepository(followers: fakePeople(3), following: fakePeople(2, following: true)),
      nav: _PushingNavigator(),
    );
    await tap(tester, followersCount(3));
    await tap(tester, _inSheet(find.text('Người 1')));
    expect(find.text('RD-08'), findsOneWidget);

    final container = ProviderScope.containerOf(tester.element(find.text('RD-08')));
    await container.read(communityInteractionsProvider.notifier).setBlocked('u1', true);
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    expect(followersCount(2), findsOneWidget);
    expect(followingCount(1), findsOneWidget);
  });

  testWidgets('TC-T183-23: số 0 vẫn mở được, có câu hướng dẫn; hai nút cao ít nhất 48', (tester) async {
    await pump(tester, FakeFollowRepository());
    for (final (count, text) in [(followersCount(0), L10n.meNoFollowers), (followingCount(0), L10n.meNoFollowing)]) {
      final target = find.descendant(of: count, matching: find.byType(InkWell));
      expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
      await tap(tester, count);
      expect(_inSheet(find.text(text)), findsOneWidget);
      expect(_inSheet(find.byType(StateView)), findsNothing);
      await close(tester);
    }
  });
}
