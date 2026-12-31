import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/post_card.dart';
import 'package:travel_connect/core/shared/community/presentation/profile_header.dart';
import 'package:travel_connect/core/shared/community/presentation/shared_trip_ticket.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/shared_post_revision.dart';
import 'package:travel_connect/core/shared/visited_map/presentation/big_map_screen.dart';
import 'package:travel_connect/core/shared/visited_map/presentation/visited_map.dart';
import 'package:travel_connect/features/people/presentation/person_screen.dart';
import 'package:travel_connect/features/people/presentation/widgets/person_city_sheet.dart';
import 'package:travel_connect/features/people/presentation/widgets/shared_trip_tile.dart';
import 'package:travel_connect/features/people/state/person_controller.dart';

import '../../support/fake_community_navigator.dart';
import '../../support/profile_count.dart';

const _follow = Key('person-follow');

/// Người này chưa có check-in, cho ca chỉ kiểm phần chuyến.
mixin _NoCheckins on MockCommunityRepository {
  @override
  Future<Result<CommunityPage<CheckinPost>>> fetchCheckins(String accountId) async =>
      const Ok(CommunityPage(items: [], total: 0));
}

class _TripsOnlyRepo extends MockCommunityRepository with _NoCheckins {
  _TripsOnlyRepo() : super(latency: Duration.zero);
}

const _private = ApiFailure(code: 'COMMUNITY_PROFILE_PRIVATE', messageVi: 'Tài khoản này đang riêng tư.');

const _minhAnh = AuthorRef(accountId: 'u-minh-anh', displayName: 'Minh Anh');

CheckinPost _checkin(String id, {String city = 'Huế', int day = 10, PostVisibility? visibility}) => CheckinPost(
      id: id,
      author: _minhAnh,
      place: PostPlace(placeId: 'p-$id', name: 'Nơi $id', destinationName: city),
      publishedAt: DateTime(2026, 12, day),
      visibility: visibility,
      likeCount: 3,
    );

SharedTripPost _trip(String id, {List<String> places = const ['Hội An'], int day = 12}) =>
    SharedTripPost(SharedTripSummary(
      id: id,
      author: _minhAnh,
      destinationNames: places,
      dayCount: 1,
      activityCount: 1,
      publishedAt: DateTime(2026, 12, day),
    ));

/// Hai phần bài của Minh Anh do từng ca đặt, đếm lần đọc.
class _PostsRepo extends MockCommunityRepository {
  _PostsRepo({this.checkins = const [], this.trips = const [], this.total}) : super(latency: Duration.zero);

  List<CheckinPost> checkins;
  List<FeedPost> trips;

  /// `null` là đúng số bài trong [checkins].
  int? total;
  Failure? checkinsFailure;
  Failure? tripsFailure;
  Completer<void>? checkinsGate;
  var checkinReads = 0;
  var tripReads = 0;

  @override
  Future<Result<CommunityPage<CheckinPost>>> fetchCheckins(String accountId) async {
    checkinReads++;
    await checkinsGate?.future;
    if (checkinsFailure case final failure?) return Err(failure);
    return Ok(CommunityPage(items: checkins, total: total ?? checkins.length));
  }

  @override
  Future<Result<List<FeedPost>>> fetchPosts(String accountId) async {
    tripReads++;
    if (tripsFailure case final failure?) return Err(failure);
    return Ok(trips);
  }
}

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
  var hasCheckins = true;

  @override
  Future<Result<CommunityPage<CheckinPost>>> fetchCheckins(String accountId) async =>
      hasCheckins ? super.fetchCheckins(accountId) : const Ok(CommunityPage(items: [], total: 0));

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
  Future<Result<List<FeedPost>>> fetchPosts(String accountId) async => const Err(_private);

  @override
  Future<Result<CommunityPage<CheckinPost>>> fetchCheckins(String accountId) async => const Err(_private);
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
class _TwoNamesRepo extends MockCommunityRepository with _NoCheckins {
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
    expect(findProfileCount('128 người theo dõi'), findsOneWidget);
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

    // Sang cho đổi 31/12/2026 (TASK-189 §11 A1): trước đó chưa có thẻ này.
    expect(find.text('Check-in 2'), findsOneWidget);

    await _tap(tester, find.text('Chuyến đi 1'));
    expect(find.byType(PostCard), findsNothing);
    expect(find.byType(SharedTripTile), findsOneWidget);
  });

  testWidgets('xem lưới: check-in là ô ảnh, chuyến là vé, cao bằng nhau; chạm thì mở', (tester) async {
    final navigator = await _open(tester, 'u-minh-anh');

    await _tap(tester, find.bySemanticsLabel('Xem lưới'));
    expect(find.byType(PostCard), findsNothing);
    expect(find.byType(CheckinPhotoTile), findsNWidgets(2));
    expect(find.byType(SharedTripTicketTile), findsOneWidget);
    expect(
      {for (final type in [CheckinPhotoTile, SharedTripTicketTile]) tester.getSize(find.byType(type).first)},
      hasLength(1),
    );
    await _tap(tester, find.byType(CheckinPhotoTile).first);
    await _tap(tester, find.text('Đà Nẵng, Hội An'));
    expect(navigator.calls, [startsWith('post:'), 'trip:t1']);

    await _tap(tester, find.bySemanticsLabel('Xem khung'));
    expect(find.byType(PostCard), findsNWidgets(2));
    expect(find.byType(SharedTripTile), findsOneWidget);
  });

  testWidgets('đang cuộn sâu mà đổi cách xem thì về đầu danh sách', (tester) async {
    await _open(
      tester,
      'u-minh-anh',
      repo: _PostsRepo(checkins: [for (var i = 1; i <= 12; i++) _checkin('$i', day: i)]),
      size: const Size(390, 844),
    );
    final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('12')), findsNothing);

    await tester.tap(find.bySemanticsLabel('Xem lưới'));
    await tester.pumpAndSettle();
    // Mới nhất đứng đầu, nằm ngay dưới hàng thẻ đang ghim.
    expect(tester.getTopLeft(find.byKey(const ValueKey('12'))).dy, lessThan(200));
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
    // Sang cho đổi 31/12/2026 (TASK-189 §11 A1): trước đó chưa có thẻ này.
    expect(find.text('Check-in 1'), findsOneWidget);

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

  // Sang cho đổi 31/12/2026 (TASK-189 §11 A1): trước đó hai thẻ, không có Check-in.
  testWidgets('TC-T111-14, AC-T111-6: ba thẻ Tất cả, Check-in, Chuyến đi', (tester) async {
    await _open(tester, 'u-minh-anh');

    expect(find.text('Tất cả'), findsOneWidget);
    expect(find.text('Check-in 2'), findsOneWidget);
    expect(find.text('Chuyến đi 1'), findsOneWidget);
  });

  testWidgets('TC-T092-2: theo dõi thì số người theo dõi tăng, bấm lại về như cũ', (tester) async {
    await _open(tester, 'u-minh-anh');

    await _tap(tester, find.byKey(_follow));
    expect(findProfileCount('129 người theo dõi'), findsOneWidget);
    expect(_inFollow('Đang theo dõi'), findsOneWidget);

    await _tap(tester, find.byKey(_follow));
    expect(findProfileCount('128 người theo dõi'), findsOneWidget);
    expect(_inFollow('Theo dõi'), findsOneWidget);
  });

  testWidgets('tải lại hồ sơ không cộng hai lần số người theo dõi', (tester) async {
    await _open(tester, 'u-minh-anh');
    await _tap(tester, find.byKey(_follow));

    _container(tester).invalidate(personProfileProvider('u-minh-anh'));
    await tester.pumpAndSettle();

    expect(findProfileCount('129 người theo dõi'), findsOneWidget);
  });

  testWidgets('theo dõi lỗi thì trả lại như cũ và báo', (tester) async {
    final repo = MockCommunityRepository(latency: Duration.zero);
    await _open(tester, 'u-minh-anh', repo: repo);
    repo.failWith = const OfflineFailure();

    await _tap(tester, find.byKey(_follow));

    expect(findProfileCount('128 người theo dõi'), findsOneWidget);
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

    expect(findProfileCount('128 người theo dõi'), findsOneWidget);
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

    expect(findProfileCount('128 người theo dõi'), findsOneWidget);
    // Sang cho đổi 31/12/2026 (TASK-189 §11 A1): thành phố này lấy từ bài check-in.
    expect(find.text('Đã tới 1 thành phố'), findsOneWidget);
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

    expect(findProfileCount('128 người theo dõi'), findsOneWidget);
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
    final repo = _PartialRepo()
      ..postsFailure = const OfflineFailure()
      ..hasCheckins = false;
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
      final navigator = await _open(tester, 'u-minh-anh',
          repo: _TripsOnlyRepo(), size: big ? const Size(360, 800) : const Size(390, 2400));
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
    await _open(tester, 'u-minh-anh', repo: _TripsOnlyRepo());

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

  testWidgets('§6.2: ẩn bài khi bản đồ lớn đang mở thì ghim và số thành phố đổi theo', (tester) async {
    await _open(tester, 'u-minh-anh', repo: _TripsOnlyRepo());
    final interactions = _container(tester).read(communityInteractionsProvider.notifier);
    await _tap(tester, _openBig);

    await interactions.setPostHidden('t1', true);
    await tester.pumpAndSettle();

    expect(find.text('Minh Anh · 0 thành phố'), findsOneWidget);
    expect(_onMap(_pin('Đà Nẵng')), findsNothing);
  });

  group('TASK-189 · thẻ Check-in', () {
    testWidgets('TC-T189-6, 7, AC-T189-1: thẻ Tất cả xếp hai loại mới trước, thẻ Check-in chỉ có PostCard', (tester) async {
      final navigator = await _open(
        tester,
        'u-minh-anh',
        repo: _PostsRepo(checkins: [_checkin('moi', day: 14), _checkin('cu', day: 8)], trips: [_trip('giua')]),
      );

      expect(find.text('Tất cả'), findsOneWidget);
      expect(find.text('Check-in 2'), findsOneWidget);
      expect(find.text('Chuyến đi 1'), findsOneWidget);
      double top(String id) => tester.getTopLeft(find.byKey(ValueKey(id))).dy;
      expect(top('moi'), lessThan(top('giua')));
      expect(top('giua'), lessThan(top('cu')));

      await _tap(tester, find.text('Check-in 2'));
      expect(find.byType(PostCard), findsNWidgets(2));
      expect(find.byType(SharedTripTile), findsNothing);

      await _tap(tester, find.bySemanticsLabel('Mở ảnh 1 của Nơi moi'));
      expect(navigator.calls, ['post:moi']);
    });

    testWidgets('TASK-193: chạm tên người này trên thẻ bài không mở chồng trang của họ', (tester) async {
      final navigator = await _open(tester, 'u-minh-anh', repo: _PostsRepo(checkins: [_checkin('c1')]));
      final name = find.descendant(of: find.byType(PostCard), matching: find.text('Minh Anh'));
      await tester.ensureVisible(name);
      await tester.pumpAndSettle();
      await tester.tap(name, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(navigator.calls, isEmpty);
    });

    testWidgets('A3: số trên thẻ là tổng của máy chủ, trừ bài đã ẩn trong phiên', (tester) async {
      await _open(tester, 'u-minh-anh', repo: _PostsRepo(checkins: [_checkin('1'), _checkin('2')], total: 73));
      expect(find.text('Check-in 73'), findsOneWidget);

      await _container(tester).read(communityInteractionsProvider.notifier).setPostHidden('1', true);
      await tester.pumpAndSettle();

      expect(find.text('Check-in 72'), findsOneWidget);
    });

    testWidgets('TC-T189-8, AC-T189-6: chưa có check-in thì ghi rõ', (tester) async {
      await _open(tester, 'u-minh-anh', repo: _PostsRepo(trips: [_trip('1')]));

      await _tap(tester, find.text('Check-in'));

      expect(find.text('Minh Anh chưa chia sẻ check-in nào.'), findsOneWidget);
      expect(find.byType(PostCard), findsNothing);
      expect(find.byType(SharedTripTile), findsNothing);
    });

    testWidgets('TC-T189-9, AC-T189-4: check-in lỗi thì chuyến vẫn hiện, Thử lại chỉ đọc lại check-in', (tester) async {
      final repo = _PostsRepo(checkins: [_checkin('1')], trips: [_trip('t')])..checkinsFailure = const ServerFailure();
      await _open(tester, 'u-minh-anh', repo: repo);

      expect(find.byType(SharedTripTile), findsOneWidget);
      expect(find.text('Check-in'), findsOneWidget);
      await _tap(tester, find.text('Chuyến đi 1'));
      expect(find.text('Thử lại'), findsNothing);
      await _tap(tester, find.text('Check-in'));
      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.text('Minh Anh chưa chia sẻ check-in nào.'), findsNothing);
      await _tap(tester, find.text('Tất cả'));

      // Đang đọc lại: chuyến vẫn ở đó, câu lỗi cũ đã bỏ.
      repo
        ..checkinsFailure = null
        ..checkinsGate = Completer<void>();
      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      await tester.pump();
      expect(find.byType(SharedTripTile), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);

      repo.checkinsGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(PostCard), findsOneWidget);
      expect((repo.checkinReads, repo.tripReads), (2, 1));
    });

    testWidgets('AC-T189-4: chuyến lỗi thì check-in vẫn hiện, Thử lại chỉ đọc lại chuyến', (tester) async {
      final repo = _PostsRepo(checkins: [_checkin('1')], trips: [_trip('t')])..tripsFailure = const OfflineFailure();
      await _open(tester, 'u-minh-anh', repo: repo);
      expect(find.byType(PostCard), findsOneWidget);
      expect(find.text('Chuyến đi'), findsOneWidget);

      repo.tripsFailure = null;
      await _tap(tester, find.text('Thử lại'));

      expect(find.byType(SharedTripTile), findsOneWidget);
      expect((repo.checkinReads, repo.tripReads), (1, 2));
    });

    testWidgets('§4: một phần còn đang tải thì chưa hiện thẻ, chưa báo rỗng', (tester) async {
      final repo = _PostsRepo(checkins: [_checkin('1')])..checkinsGate = Completer<void>();
      await _open(tester, 'u-minh-anh', repo: repo);

      expect(find.text('Tất cả'), findsNothing);
      expect(find.text('Chưa có bài công khai'), findsNothing);

      repo.checkinsGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Check-in 1'), findsOneWidget);
    });

    for (final (name, checkins, trips) in [
      ('cả hai phần', _private, _private),
      ('chỉ phần check-in', _private, null),
      ('phần chuyến riêng tư, check-in lỗi mạng', const OfflineFailure(), _private),
    ]) {
      testWidgets('TC-T189-10, AC-T189-5: $name báo riêng tư thì một câu, không Thử lại, không bản đồ', (tester) async {
        final repo = _PostsRepo(checkins: [_checkin('1')], trips: [_trip('t')])
          ..checkinsFailure = checkins
          ..tripsFailure = trips;
        await _open(tester, 'u-minh-anh', repo: repo);

        expect(find.text('Tài khoản này đang riêng tư.'), findsOneWidget);
        expect(find.text('Thử lại'), findsNothing);
        expect(find.text('Tất cả'), findsNothing);
        expect(find.byType(VisitedMap), findsNothing);
      });
    }

    testWidgets('TC-T189-17: thành phố chỉ có check-in, chạm check-in trong tấm thì mở bài', (tester) async {
      final navigator = await _open(tester, 'u-minh-anh',
          repo: _PostsRepo(checkins: [_checkin('h1')], trips: [_trip('t', places: ['Hà Nội'])]));

      expect(find.text('Đã tới 2 thành phố'), findsOneWidget);
      await _tap(tester, _onMap(_pin('Huế')));
      expect(_inSheet(find.text('Nơi h1')), findsOneWidget);
      expect(_inSheet(find.text('1 check-in')), findsOneWidget);
      expect(_inSheet(find.textContaining('chuyến đi')), findsNothing);

      await _tap(tester, _inSheet(find.text('Nơi h1')));
      expect(navigator.calls, ['post:h1']);
      expect(find.byType(PersonCitySheet), findsNothing);
    });

    testWidgets('FR-T189-4: tấm thành phố có cả hai loại, bỏ bài đã ẩn', (tester) async {
      await _open(tester, 'u-minh-anh',
          repo: _PostsRepo(checkins: [_checkin('h1'), _checkin('h2')], trips: [_trip('t', places: ['Huế'])]));

      await _tap(tester, _onMap(_pin('Huế')));
      expect(_inSheet(find.text('1 chuyến đi · 2 check-in')), findsOneWidget);
      await _tap(tester, _inSheet(find.byIcon(Icons.close)));

      await _container(tester).read(communityInteractionsProvider.notifier).setPostHidden('h1', true);
      await tester.pumpAndSettle();
      await _tap(tester, _onMap(_pin('Huế')));
      expect(_inSheet(find.text('1 chuyến đi · 1 check-in')), findsOneWidget);
      expect(_inSheet(find.text('Nơi h1')), findsNothing);
    });

    testWidgets('§6.5: thích một bài check-in thì tổng lượt thích tăng theo', (tester) async {
      await _open(tester, 'u-minh-anh');
      int likes() => tester
          .widgetList<ProfileCount>(find.byType(ProfileCount))
          .singleWhere((count) => count.unit == 'lượt thích')
          .value;
      final before = likes();
      final post = tester.widgetList<PostCard>(find.byType(PostCard)).first.post;

      await _container(tester).read(communityInteractionsProvider.notifier).toggleLike(post);
      await tester.pumpAndSettle();

      expect(likes(), before + 1);
    });

    // `Profile.likeCount` chỉ tính bài công khai (community-api §3.1).
    test('§6.5: thích bài check-in mức Bạn bè không đổi tổng lượt thích của trang', () {
      const profile = PersonProfile(accountId: 'u-minh-anh', displayName: 'Minh Anh', likeCount: 10);
      int? after(PostVisibility visibility) => likeCountNow(
            profile,
            [_checkin('1', visibility: visibility)],
            const CommunityInteractions(likes: {'1': (isLiked: true, likeCount: 4)}),
          );
      expect(after(PostVisibility.public), 11);
      expect(after(PostVisibility.followers), 10);
    });

    testWidgets('§6.6: bỏ chặn xong thì đọc lại cả check-in', (tester) async {
      final repo = _PostsRepo(checkins: [_checkin('1')]);
      await _open(tester, 'u-minh-anh', repo: repo);
      await _container(tester).read(communityInteractionsProvider.notifier).setBlocked('u-minh-anh', true);
      await tester.pumpAndSettle();
      final reads = repo.checkinReads;

      await _tap(tester, find.text('Bỏ chặn'));

      expect(repo.checkinReads, reads + 1);
      expect(find.byType(PostCard), findsOneWidget);
    });

    testWidgets('TC-T189-4, FR-T189-1: bài của mình đổi ở nơi khác thì đọc lại đúng một lần, giữ bài đang hiện', (tester) async {
      final repo = _PostsRepo(checkins: [_checkin('1')]);
      await _open(tester, 'u-minh-anh', repo: repo);
      expect(repo.checkinReads, 1);

      repo
        ..checkins = [_checkin('2', day: 15), _checkin('1')]
        ..checkinsGate = Completer<void>();
      _container(tester).read(sharedPostRevisionProvider.notifier).bump();
      await tester.pump();
      await tester.pump();
      expect(find.byType(PostCard), findsOneWidget);

      repo.checkinsGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(PostCard), findsNWidgets(2));
      expect(repo.checkinReads, 2);
    });

    testWidgets('TC-T189-15: 360×640, cỡ chữ 130% không tràn ở ba thẻ và tấm thành phố', (tester) async {
      await _open(tester, 'u-minh-anh',
          repo: _PostsRepo(checkins: [_checkin('h1')], trips: [_trip('t', places: ['Huế'])], total: 1234),
          size: const Size(360, 640),
          textScale: 1.3);

      await _tap(tester, _onMap(_pin('Huế')));
      expect(tester.takeException(), isNull);
      await _tap(tester, _inSheet(find.byIcon(Icons.close)));
      await _tap(tester, find.text('Check-in 1234'));
      await _tap(tester, find.text('Chuyến đi 1'));

      expect(tester.takeException(), isNull);
    });
  });
}
