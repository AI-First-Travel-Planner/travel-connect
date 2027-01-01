// TASK-016 · TC-06, TC-07, TC-08, TC-12: phần hồ sơ của RD-36 đọc từ repository (community-api v0.1.3).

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
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/post_card.dart';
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

const _binh = MyProfile(
  accountId: '01900000-0000-7000-8000-0000000a0002',
  displayName: 'Bình',
  username: 'binh_ng',
  bio: 'Mê biển',
  followerCount: 3,
  followingCount: 5,
);

/// Một bài check-in của Bình, ảnh đại diện do máy chủ trả kèm bài.
class _OwnCheckin extends MockCommunityRepository {
  _OwnCheckin(this.avatar) : super(latency: Duration.zero);

  final CommunityPhoto? avatar;

  @override
  Future<Result<CommunityPage<CheckinPost>>> fetchCheckins(String accountId) async => Ok(CommunityPage(
        items: [
          CheckinPost(
            id: 'c1',
            author: AuthorRef(accountId: accountId, displayName: 'Bình', avatar: avatar),
            isMine: true,
            place: const PostPlace(placeId: 'p1', name: 'Cà phê Muối'),
            publishedAt: DateTime(2026, 12, 1),
          ),
        ],
        total: 1,
      ));
}

/// Dựng RD-36 trong `ProviderScope` dùng [repo]. [visible] tắt thì gỡ màn (như rời tab hoặc đăng xuất).
Future<void> _pump(
  WidgetTester tester,
  FakeProfileRepository repo, {
  ValueNotifier<bool>? visible,
  MockCommunityRepository? community,
}) async {
  tester.view.physicalSize = const Size(1200, 3600);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  final show = visible ?? ValueNotifier(true);
  await tester.pumpWidget(ProviderScope(
    key: ObjectKey(repo),
    overrides: [
      profileRepositoryProvider.overrideWithValue(repo),
      avatarOverride,
      legacyTripOverride,
      ...communityOverrides(community ?? FakeFollowRepository(followers: fakePeople(3)), FakeCommunityNavigator()),
    ],
    retry: (_, _) => null,
    child: AppScope(
      state: state,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: ValueListenableBuilder<bool>(
          valueListenable: show,
          builder: (_, on, _) => on ? const MeScreen() : const SizedBox.shrink(),
        ),
      ),
    ),
  ));
}

Finder _atLine() => find.byWidgetPredicate((w) => w is Text && (w.data ?? '').startsWith('@'));

void main() {
  testWidgets('TC-06 · hiện tên, @tên người dùng, giới thiệu của tài khoản, không còn dữ liệu mẫu', (tester) async {
    await _pump(tester, FakeProfileRepository(profile: _binh));
    await tester.pumpAndSettle();

    expect(find.text('Bình'), findsOneWidget);
    expect(find.text('@binh_ng'), findsOneWidget);
    expect(find.text('Mê biển'), findsOneWidget);
    expect(findProfileCount('3 ${L10n.meFollowersUnit}'), findsOneWidget);
    expect(findProfileCount('5 ${L10n.meFollowingUnit}'), findsOneWidget);
    expect(find.text('Hoài An'), findsNothing);
  });

  testWidgets('TC-07 · hồ sơ rỗng: "Người dùng", không có dòng @, mời thêm giới thiệu, ẩn hai nút số', (tester) async {
    await _pump(tester, FakeProfileRepository(profile: const MyProfile(accountId: '01900000-0000-7000-8000-0000000a0003')));
    await tester.pumpAndSettle();

    expect(find.text(L10n.meUnnamed), findsOneWidget);
    expect(_atLine(), findsNothing);
    expect(find.text(L10n.meAddBio), findsOneWidget);
    expect(find.textContaining(L10n.meFollowersUnit), findsNothing);
    expect(find.textContaining(L10n.meFollowingUnit), findsNothing);
  });

  testWidgets('AC-03 · chỉ một số null cũng ẩn cả hai nút số', (tester) async {
    await _pump(
      tester,
      FakeProfileRepository(
        profile: const MyProfile(accountId: '01900000-0000-7000-8000-0000000a0004', displayName: 'An', followerCount: 4),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining(L10n.meFollowersUnit), findsNothing);
    expect(find.textContaining(L10n.meFollowingUnit), findsNothing);
  });

  // Sang cho đổi 30/12/2026 (TASK-183 §11 A1): trước đó chạm chưa mở gì (TASK-016 Q2).
  testWidgets('Q2 · chạm số người theo dõi mở tấm người thật, không có tên mẫu', (tester) async {
    await _pump(tester, FakeProfileRepository(profile: _binh));
    await tester.pumpAndSettle();

    await tester.tap(findProfileCount('3 ${L10n.meFollowersUnit}'));
    await tester.pumpAndSettle();

    final sheet = find.byType(BottomSheet);
    expect(find.descendant(of: sheet, matching: find.text(L10n.meFollowersTitle)), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('Người 1')), findsOneWidget);
    expect(find.text('Minh Anh'), findsNothing);
    expect(find.text('Quốc Huy'), findsNothing);
  });

  testWidgets('Q1 · không hiện nút Instagram, Facebook trên trang', (tester) async {
    await _pump(tester, FakeProfileRepository(profile: _binh));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.facebook), findsNothing);
    expect(find.byTooltip(L10n.meOpenProfileLink(L10n.meInstagram)), findsNothing);
  });

  group('TC-08 · bốn trạng thái của khung hồ sơ', () {
    testWidgets('đang tải: hiện StateView, chưa có tên; xong thì hiện hồ sơ', (tester) async {
      final repo = FakeProfileRepository(profile: _binh)..fetchGate = Completer<void>();
      await _pump(tester, repo);
      await tester.pump();

      expect(find.byType(StateView), findsOneWidget);
      expect(find.text('Bình'), findsNothing);
      // Lối Đã lưu và Cài đặt vẫn dùng được trong lúc tải.
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);

      repo.fetchGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(StateView), findsNothing);
      expect(find.text('Bình'), findsOneWidget);
    });

    testWidgets('lỗi máy chủ: câu lỗi chung kèm Thử lại; Thử lại đọc lại', (tester) async {
      final repo = FakeProfileRepository(profile: _binh)..fetchFailure = const ServerFailure();
      await _pump(tester, repo);
      await tester.pumpAndSettle();

      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      expect(find.text('Hoài An'), findsNothing);
      expect(find.text('Bình'), findsNothing);

      repo
        ..fetchFailure = null
        ..fetchGate = Completer<void>();
      await tester.tap(find.text(_vi.stateRetry));
      await tester.pump();
      // Đang đọc lại: hiện trạng thái đang tải, không để nguyên câu lỗi cũ.
      expect(find.text(_vi.stateErrorMessage), findsNothing);
      expect(find.byType(StateView), findsOneWidget);

      repo.fetchGate!.complete();
      await tester.pumpAndSettle();
      expect(repo.fetchCount, 2);
      expect(find.text('Bình'), findsOneWidget);
    });

    testWidgets('mất mạng: câu mất mạng kèm Thử lại', (tester) async {
      final repo = FakeProfileRepository(profile: _binh)..fetchFailure = const OfflineFailure();
      await _pump(tester, repo);
      await tester.pumpAndSettle();

      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text(_vi.stateRetry), findsOneWidget);
    });

    testWidgets('có dữ liệu: không còn StateView ở khung hồ sơ', (tester) async {
      await _pump(tester, FakeProfileRepository(profile: _binh));
      await tester.pumpAndSettle();

      expect(find.byType(StateView), findsNothing);
      expect(find.byKey(const Key('me-edit')), findsOneWidget);
    });
  });

  testWidgets('TC-12 · đổi tài khoản: không hiện hồ sơ và bản nháp của tài khoản trước, đọc lại cho tài khoản mới',
      (tester) async {
    final repo = FakeProfileRepository(profile: _binh);
    final visible = ValueNotifier(true);
    await _pump(tester, repo, visible: visible);
    await tester.pumpAndSettle();
    expect(find.text('Bình'), findsOneWidget);

    // Sửa dở ở tài khoản Bình rồi đóng tấm.
    await tester.tap(find.byKey(const Key('me-edit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)).first, 'Bình nháp');
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();

    // Rời màn (đăng xuất), tài khoản khác đăng nhập rồi mở lại.
    visible.value = false;
    await tester.pumpAndSettle();
    repo.profile = const MyProfile(accountId: '01900000-0000-7000-8000-0000000a0009', displayName: 'Chi', username: 'chi_tran');
    visible.value = true;
    await tester.pumpAndSettle();

    expect(find.text('Chi'), findsOneWidget);
    expect(find.text('Bình'), findsNothing);
    expect(repo.fetchCount, 2);

    await tester.tap(find.byKey(const Key('me-edit')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(BottomSheet), matching: find.text('Chi')), findsOneWidget);
    expect(find.text('Bình nháp'), findsNothing);
  });

  // Sang cho đổi 31/12/2026 (TASK-189 §11 A1): ảnh lấy từ `author` của bài, trước đó lấy từ hồ sơ.
  testWidgets('TC-T171-4: thẻ check-in của mình hiện ảnh đại diện; chưa có hoặc ảnh lỗi thì chữ tắt', (tester) async {
    final photo = find.descendant(
      of: find.byType(PostCard),
      matching: find.byWidgetPredicate(
        (w) => w is Image && w.image is NetworkImage && (w.image as NetworkImage).url == 'https://i.test/A?t',
      ),
    );
    final initials = find.descendant(of: find.byType(PostCard), matching: find.text('B'));

    await _pump(tester, FakeProfileRepository(profile: _binh), community: _OwnCheckin(null));
    await tester.pumpAndSettle();
    expect(photo, findsNothing);
    expect(initials, findsOneWidget);

    await _pump(
      tester,
      FakeProfileRepository(profile: _binh),
      community: _OwnCheckin(const CommunityPhoto.network('https://i.test/A?t')),
    );
    await tester.pumpAndSettle();
    expect(photo, findsOneWidget);
    expect(initials, findsOneWidget);
  });
}
