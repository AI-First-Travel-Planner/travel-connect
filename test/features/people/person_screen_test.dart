import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/post_card.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/visited_map/presentation/big_map_screen.dart';
import 'package:travel_connect/core/shared/visited_map/presentation/visited_map.dart';
import 'package:travel_connect/features/people/presentation/person_screen.dart';
import 'package:travel_connect/features/people/presentation/widgets/person_city_sheet.dart';
import 'package:travel_connect/features/people/presentation/widgets/shared_trip_tile.dart';
import 'package:travel_connect/features/people/state/person_controller.dart';

import '../../support/fake_community_navigator.dart';

const _follow = Key('person-follow');

class _PrivateRepo extends MockCommunityRepository {
  _PrivateRepo() : super(latency: Duration.zero);

  @override
  Future<Result<PersonProfile>> fetchProfile(String accountId) async =>
      const Ok(PersonProfile(accountId: 'u-minh-anh', displayName: 'Minh Anh', isPrivate: true));
}

/// Chỉ các phần phụ lỗi, hồ sơ vẫn tải được.
class _PartialRepo extends MockCommunityRepository {
  _PartialRepo() : super(latency: Duration.zero);

  var postsFail = true;
  Failure postsFailure = const ServerFailure();

  @override
  Future<Result<List<TogetherTrip>>> fetchTripsTogether(String accountId) async => const Err(ServerFailure());

  @override
  Future<Result<List<FeedPost>>> fetchPosts(String accountId) async =>
      postsFail ? Err(postsFailure) : super.fetchPosts(accountId);
}

/// Hồ sơ riêng tư như staging trả: số đếm `null`, danh sách chuyến bị từ chối (TASK-111 AC-T111-2).
class _PrivateStagingRepo extends MockCommunityRepository {
  _PrivateStagingRepo() : super(latency: Duration.zero);

  @override
  Future<Result<PersonProfile>> fetchProfile(String accountId) async =>
      const Ok(PersonProfile(accountId: 'a1', displayName: 'Minh Anh', isPrivate: true));

  @override
  Future<Result<List<FeedPost>>> fetchPosts(String accountId) async =>
      const Err(ApiFailure(code: 'COMMUNITY_PROFILE_PRIVATE', messageVi: 'Tài khoản này đang riêng tư.'));
}

class _CountingRepo extends MockCommunityRepository {
  _CountingRepo() : super(latency: Duration.zero);

  var postCalls = 0;

  @override
  Future<Result<List<FeedPost>>> fetchPosts(String accountId) {
    postCalls++;
    return super.fetchPosts(accountId);
  }
}

/// Hai chuyến ghi cùng một nơi bằng hai tên.
class _TwoNamesRepo extends MockCommunityRepository {
  _TwoNamesRepo() : super(latency: Duration.zero);

  @override
  Future<Result<List<FeedPost>>> fetchPosts(String accountId) async => Ok([
        for (final (id, place) in [('h1', 'TP.HCM'), ('h2', 'Hồ Chí Minh')])
          SharedTripPost(SharedTripSummary(
            id: id,
            author: const AuthorRef(accountId: 'u-minh-anh', displayName: 'Minh Anh'),
            destinationNames: [place],
            dayCount: 1,
            activityCount: 1,
            publishedAt: DateTime(2026, 12, 12),
          )),
      ]);
}

Finder _onMap(Finder finder) => find.descendant(of: find.byType(VisitedMap), matching: finder);

Finder _inSheet(Finder finder) => find.descendant(of: find.byType(PersonCitySheet), matching: finder);

Finder _pin(String label) => find.bySemanticsLabel(RegExp(label));

Finder get _openBig => find.bySemanticsLabel('Mở bản đồ lớn');

Future<FakeCommunityNavigator> _open(
  WidgetTester tester,
  String accountId, {
  MockCommunityRepository? repo,
  Size size = const Size(390, 2400),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final navigator = FakeCommunityNavigator();
  await tester.pumpWidget(ProviderScope(
    overrides: communityOverrides(repo ?? MockCommunityRepository(latency: Duration.zero), navigator),
    child: MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: PersonScreen(accountId: accountId),
    ),
  ));
  await tester.pumpAndSettle();
  return navigator;
}

ProviderContainer _container(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(PersonScreen)));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  // Cuộn xong phải dựng lại thì toạ độ chạm mới đúng.
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _inFollow(String text) => find.descendant(of: find.byKey(_follow), matching: find.text(text));

void main() {
  testWidgets('TC-T092-1: đầu trang, chuyến chung và thành phố của Minh Anh', (tester) async {
    await _open(tester, 'u-minh-anh');

    expect(find.text('Minh Anh'), findsWidgets);
    expect(find.text('@minhanh'), findsOneWidget);
    expect(find.text('Ăn là chính, đi là phụ. Đà Nẵng và quanh đó.'), findsOneWidget);
    expect(find.text('128 người theo dõi'), findsOneWidget);
    expect(find.textContaining('lượt thích'), findsOneWidget);
    expect(find.text('Đang theo dõi bạn'), findsOneWidget);
    expect(find.text('Đi cùng bạn'), findsOneWidget);
    expect(find.text('Chuyến Đà Nẵng'), findsOneWidget);
    expect(find.text('Đã tới 2 thành phố'), findsOneWidget);
    expect(find.byType(VisitedMap), findsOneWidget);
    expect(_onMap(find.bySemanticsLabel(RegExp('Đà Nẵng, Hội An'))), findsOneWidget);
  });

  testWidgets('FR-T092-3, FR-T111-6: thẻ Tất cả dùng PostCard cho check-in, thẻ Chuyến đi dùng thẻ ba số', (tester) async {
    await _open(tester, 'u-minh-anh');

    expect(find.byType(PostCard), findsNWidgets(2));
    expect(find.byType(SharedTripTile), findsOneWidget);
    expect(find.text('Chia sẻ chuyến đi · 12/12/2026'), findsOneWidget);
    expect(find.text('Đà Nẵng, Hội An'), findsOneWidget);
    expect(find.text('Điểm dừng'), findsOneWidget);

    expect(find.text('Check-in 2'), findsNothing);

    await _tap(tester, find.text('Chuyến đi 1'));
    expect(find.byType(PostCard), findsNothing);
    expect(find.byType(SharedTripTile), findsOneWidget);
  });

  testWidgets('thẻ rỗng ghi rõ người này chưa chia sẻ loại đó', (tester) async {
    await _open(tester, 'u-nam-phong');

    await _tap(tester, find.text('Chuyến đi'));

    expect(find.text('Nam Phong chưa chia sẻ chuyến đi nào.'), findsOneWidget);
  });

  testWidgets('bài đã ẩn riêng lẻ không hiện; ẩn cả người thì trang vẫn hiện bài', (tester) async {
    await _open(tester, 'u-minh-anh');
    final interactions = _container(tester).read(communityInteractionsProvider.notifier);

    await interactions.setPostHidden('p2', true);
    await tester.pumpAndSettle();
    expect(find.byType(PostCard), findsOneWidget);
    expect(find.textContaining('Check-in'), findsNothing);

    await interactions.setAuthorHidden('u-minh-anh', true);
    await tester.pumpAndSettle();
    expect(find.byType(PostCard), findsOneWidget);
  });

  testWidgets('TC-T111-13, AC-T111-2: hồ sơ riêng tư báo ở đầu trang và vùng chuyến, không hiện số 0', (tester) async {
    await _open(tester, 'a1', repo: _PrivateStagingRepo());

    expect(find.text('Tài khoản riêng tư'), findsOneWidget);
    expect(find.text('Tài khoản này đang riêng tư.'), findsOneWidget);
    expect(find.textContaining('người theo dõi'), findsNothing);
    expect(find.textContaining('lượt thích'), findsNothing);
  });

  testWidgets('TC-T111-14, AC-T111-6: hai thẻ Tất cả và Chuyến đi, không có thẻ Check-in', (tester) async {
    await _open(tester, 'u-minh-anh');

    expect(find.text('Tất cả'), findsOneWidget);
    expect(find.text('Chuyến đi 1'), findsOneWidget);
    expect(find.textContaining('Check-in'), findsNothing);
  });

  testWidgets('TC-T092-2: theo dõi thì số người theo dõi tăng, bấm lại về như cũ', (tester) async {
    await _open(tester, 'u-minh-anh');

    await _tap(tester, find.byKey(_follow));
    expect(find.text('129 người theo dõi'), findsOneWidget);
    expect(_inFollow('Đang theo dõi'), findsOneWidget);

    await _tap(tester, find.byKey(_follow));
    expect(find.text('128 người theo dõi'), findsOneWidget);
    expect(_inFollow('Theo dõi'), findsOneWidget);
  });

  testWidgets('tải lại hồ sơ không cộng hai lần số người theo dõi', (tester) async {
    await _open(tester, 'u-minh-anh');
    await _tap(tester, find.byKey(_follow));

    _container(tester).invalidate(personProfileProvider('u-minh-anh'));
    await tester.pumpAndSettle();

    expect(find.text('129 người theo dõi'), findsOneWidget);
  });

  testWidgets('theo dõi lỗi thì trả lại như cũ và báo', (tester) async {
    final repo = MockCommunityRepository(latency: Duration.zero);
    await _open(tester, 'u-minh-anh', repo: repo);
    repo.failWith = const OfflineFailure();

    await _tap(tester, find.byKey(_follow));

    expect(find.text('128 người theo dõi'), findsOneWidget);
    expect(_inFollow('Theo dõi'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('AC-T111-4: theo dõi gặp COMMUNITY_BLOCKED thì nút về Theo dõi và báo đúng câu', (tester) async {
    final repo = MockCommunityRepository(latency: Duration.zero);
    await _open(tester, 'u-minh-anh', repo: repo);
    repo.failWith = const ApiFailure(code: 'COMMUNITY_BLOCKED', messageVi: 'Bạn đã chặn người này. Bỏ chặn để tiếp tục.');

    await _tap(tester, find.byKey(_follow));

    expect(_inFollow('Theo dõi'), findsOneWidget);
    expect(find.text('Bạn đã chặn người này. Bỏ chặn để tiếp tục.'), findsOneWidget);
  });

  testWidgets('TC-T092-4: Lan Chi chưa có bài công khai, câu đổi theo việc theo dõi', (tester) async {
    await _open(tester, 'u-lan-chi');

    expect(find.text('Chưa có bài công khai'), findsOneWidget);
    expect(find.text('Theo dõi để thấy bài mới của Lan Chi.'), findsOneWidget);
    expect(find.textContaining('Đã tới'), findsNothing);
    expect(find.textContaining('cùng bạn'), findsNothing);
    expect(find.text('Tất cả'), findsNothing);

    await _tap(tester, find.byKey(_follow));
    expect(find.text('Khi Lan Chi đăng bài, bạn sẽ thấy ở tab Bạn bè.'), findsOneWidget);
  });

  testWidgets('TC-T092-7: mất mạng rồi Thử lại, vẫn có nút quay lại', (tester) async {
    final repo = MockCommunityRepository(latency: Duration.zero)..failWith = const OfflineFailure();
    await _open(tester, 'u-minh-anh', repo: repo);
    expect(find.byKey(const Key('person-back')), findsOneWidget);
    expect(find.byKey(_follow), findsNothing);

    repo.failWith = null;
    await _tap(tester, find.text('Thử lại'));

    expect(find.text('128 người theo dõi'), findsOneWidget);
  });

  testWidgets('người không còn thì báo không tìm thấy', (tester) async {
    await _open(tester, 'u-khong-co');

    expect(find.text('Không tìm thấy người dùng.'), findsOneWidget);
    expect(find.byKey(const Key('person-back')), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);
  });

  testWidgets('tài khoản riêng tư ẩn số đếm và giới thiệu', (tester) async {
    await _open(tester, 'u-minh-anh', repo: _PrivateRepo());

    expect(find.text('Tài khoản riêng tư'), findsOneWidget);
    expect(find.textContaining('người theo dõi'), findsNothing);
    expect(find.textContaining('lượt thích'), findsNothing);
    expect(find.textContaining('Ăn là chính'), findsNothing);
  });

  testWidgets('phần phụ lỗi thì ẩn mục đó; bài lỗi có Thử lại riêng', (tester) async {
    final repo = _PartialRepo();
    await _open(tester, 'u-minh-anh', repo: repo);

    expect(find.text('128 người theo dõi'), findsOneWidget);
    expect(find.textContaining('Đã tới'), findsNothing);
    expect(find.textContaining('cùng bạn'), findsNothing);
    expect(find.text('Chưa có bài công khai'), findsNothing);

    repo.postsFail = false;
    await _tap(tester, find.text('Thử lại'));
    expect(find.byType(PostCard), findsNWidgets(2));
  });

  testWidgets('TC-T092-9: hồ sơ riêng tư thì ghi câu của máy chủ ở chỗ danh sách bài, không có Thử lại', (tester) async {
    final repo = _PartialRepo()
      ..postsFailure = const ApiFailure(code: 'COMMUNITY_PROFILE_PRIVATE', messageVi: 'Tài khoản này đang riêng tư.');
    await _open(tester, 'u-minh-anh', repo: repo);

    expect(find.text('128 người theo dõi'), findsOneWidget);
    expect(find.text('Tài khoản này đang riêng tư.'), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);
  });

  testWidgets('Nhắn tin, thẻ đi cùng và thẻ chuyến mở đúng màn', (tester) async {
    final navigator = await _open(tester, 'u-minh-anh');

    await _tap(tester, find.text('Nhắn tin'));
    await _tap(tester, find.text('Đi cùng bạn'));
    await _tap(tester, find.text('Đà Nẵng, Hội An'));

    expect(navigator.calls, ['chat:u-minh-anh', 'my-trip:my-da-nang', 'trip:t1']);
  });

  testWidgets('TC-T092-8: cỡ chữ 130%, rộng 360 không tràn', (tester) async {
    await _open(tester, 'u-minh-anh', size: const Size(360, 700), textScale: 1.3);

    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await tester.pumpAndSettle();
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('TC-T168-5, AC-T168-1: bản đồ có một ghim, không gọi thêm route', (tester) async {
    final repo = _CountingRepo();
    await _open(tester, 'u-minh-anh', repo: repo);

    expect(find.text('Đã tới 2 thành phố'), findsOneWidget);
    expect(find.byType(VisitedMap), findsOneWidget);
    expect(_onMap(_pin('Đà Nẵng|Hội An')), findsOneWidget);
    expect(repo.postCalls, 1);
  });

  testWidgets('TC-T168-6, AC-T168-3: hồ sơ riêng tư thì không có bản đồ', (tester) async {
    await _open(tester, 'a1', repo: _PrivateStagingRepo());

    expect(find.byType(VisitedMap), findsNothing);
    expect(find.textContaining('Đã tới'), findsNothing);
  });

  testWidgets('TC-T168-6, AC-T168-3: chuyến lỗi mạng thì không có bản đồ, Thử lại được thì có', (tester) async {
    final repo = _PartialRepo()..postsFailure = const OfflineFailure();
    await _open(tester, 'u-minh-anh', repo: repo);
    expect(find.byType(VisitedMap), findsNothing);
    expect(find.textContaining('Đã tới'), findsNothing);

    repo.postsFail = false;
    await _tap(tester, find.text('Thử lại'));

    expect(find.byType(VisitedMap), findsOneWidget);
  });

  testWidgets('TC-T168-7, AC-T168-4: bản đồ lớn ghi tên người', (tester) async {
    await _open(tester, 'u-minh-anh');

    await _tap(tester, _openBig);

    expect(find.descendant(of: find.byType(BigMapScreen), matching: find.text('Minh Anh · 2 thành phố')), findsOneWidget);
  });

  for (final big in [false, true]) {
    testWidgets('TC-T168-8, AC-T168-5: chạm ghim ở bản đồ ${big ? 'lớn' : 'nhỏ'} rồi chạm chuyến', (tester) async {
      final navigator = await _open(tester, 'u-minh-anh', size: big ? const Size(360, 800) : const Size(390, 2400));
      if (big) await _tap(tester, _openBig);

      await _tap(tester, _onMap(_pin('Đà Nẵng, Hội An')));

      expect(_inSheet(find.text('Đà Nẵng, Hội An')), findsWidgets);
      expect(_inSheet(find.text('1 chuyến đi')), findsOneWidget);
      expect(_inSheet(find.byKey(const Key('person-city-trip-t1'))), findsOneWidget);

      await _tap(tester, _inSheet(find.byKey(const Key('person-city-trip-t1'))));

      expect(navigator.calls, ['trip:t1']);
      expect(find.byType(PersonCitySheet), findsNothing);
    });
  }

  testWidgets('TC-T168-9: ẩn bài chuyến duy nhất thì bản đồ mất', (tester) async {
    await _open(tester, 'u-minh-anh');

    await _container(tester).read(communityInteractionsProvider.notifier).setPostHidden('t1', true);
    await tester.pumpAndSettle();

    expect(find.byType(VisitedMap), findsNothing);
    expect(find.textContaining('Đã tới'), findsNothing);
  });

  testWidgets('TC-T168-11: cỡ chữ 130%, rộng 360 không tràn ở bản đồ lớn và tấm thành phố', (tester) async {
    await _open(tester, 'u-minh-anh', size: const Size(360, 800), textScale: 1.3);

    await _tap(tester, _openBig);
    await _tap(tester, _onMap(_pin('Đà Nẵng, Hội An')));

    expect(find.byType(PersonCitySheet), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TC-T168-13: hai tên của một nơi gộp thành một ghim, hai chuyến', (tester) async {
    await _open(tester, 'u-minh-anh', repo: _TwoNamesRepo());
    expect(find.text('Đã tới 1 thành phố'), findsOneWidget);

    await _tap(tester, _onMap(_pin('TP.HCM')));

    expect(_inSheet(find.text('2 chuyến đi')), findsOneWidget);
    expect(_inSheet(find.byKey(const Key('person-city-trip-h1'))), findsOneWidget);
    expect(_inSheet(find.byKey(const Key('person-city-trip-h2'))), findsOneWidget);
  });

  testWidgets('AC-T168-3: ẩn bài khi bản đồ lớn đang mở thì ghim và số thành phố đổi theo', (tester) async {
    await _open(tester, 'u-minh-anh');
    final interactions = _container(tester).read(communityInteractionsProvider.notifier);
    await _tap(tester, _openBig);

    await interactions.setPostHidden('t1', true);
    await tester.pumpAndSettle();

    expect(find.text('Minh Anh · 0 thành phố'), findsOneWidget);
    expect(_onMap(_pin('Đà Nẵng')), findsNothing);
  });
}
