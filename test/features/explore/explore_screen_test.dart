// TASK-090 · RD-60 Khám phá: ba tab, ẩn và hoàn tác, trạng thái rỗng, lỗi, tải trang tiếp (§9, §10).
// TASK-161 · tab đầu theo thành phố của chuyến đang đi, nút "Bật vị trí" (TC-T161-4 đến 9).
// TASK-179 · bài của mình đổi thì bảng tin đọc lại (TC-T179-11).
// BUG-052 · kéo tải lại thì gọi lại danh mục ảnh điểm đến từng lỗi.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/location/location_consent.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/models/models.dart' show Destination;
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/post_card.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/feed_controller.dart';
import 'package:travel_connect/core/shared/community/state/shared_post_revision.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_photos_provider.dart';
import 'package:travel_connect/core/shared/trip_list/domain/day_destination_lookup.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/day_destination_provider.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/explore/presentation/explore_screen.dart';

import '../../support/fake_community_navigator.dart';
import '../../support/fake_location_service.dart';

/// Dữ liệu mẫu có đếm số lời gọi, cắt trang nhỏ và làm hỏng được trang tiếp.
class _Repo extends MockCommunityRepository {
  _Repo({this.pageSize}) : super(latency: Duration.zero);

  final int? pageSize;
  Failure? failNextPage;
  final reports = <String>[];

  /// Tham số của mỗi lời gọi bảng tin.
  final feeds = <({FeedTab tab, String? destinationId, int offset})>[];
  bool cityEmpty = false;
  Failure? cityFailure;

  /// Bật thì mỗi lời gọi bảng tin chờ test trả lời qua [held].
  bool holdFeeds = false;
  final held = <Completer<Result<CommunityPage<FeedPost>>>>[];

  /// Bảng tin của một thành phố khác hẳn "Dành cho bạn": trả các bài gần của dữ liệu mẫu.
  @override
  Future<Result<CommunityPage<FeedPost>>> fetchFeed(
    FeedTab tab, {
    String? destinationId,
    int limit = 20,
    int offset = 0,
  }) async {
    feeds.add((tab: tab, destinationId: destinationId, offset: offset));
    if (holdFeeds) {
      held.add(Completer());
      return held.last.future;
    }
    final failure = failNextPage;
    if (offset > 0 && failure != null) return Err(failure);
    if (cityFailure case final failure? when destinationId != null) return Err(failure);
    if (destinationId != null && cityEmpty) return const Ok(CommunityPage(items: [], total: 0));
    return super.fetchFeed(destinationId == null ? tab : FeedTab.nearby, limit: pageSize ?? limit, offset: offset);
  }

  @override
  Future<Result<void>> report({
    required ReportTarget target,
    required String targetId,
    required ReportReason reason,
    required String idempotencyKey,
  }) {
    reports.add('${target.name}:$targetId:${reason.name}');
    return super.report(target: target, targetId: targetId, reason: reason, idempotencyKey: idempotencyKey);
  }
}

SharedTripPost _sharedTrip(String id) => SharedTripPost(SharedTripSummary(
      id: id,
      author: const AuthorRef(accountId: 'u', displayName: 'An Nhiên'),
      destinationIds: const ['d-dn'],
      destinationNames: const ['Đà Nẵng'],
      dayCount: 2,
      activityCount: 4,
      publishedAt: DateTime(2026, 12, 1, 8),
    ));

CheckinPost _checkinPost(String id) => CheckinPost(
      id: id,
      author: const AuthorRef(accountId: 'u', displayName: 'An Nhiên'),
      place: const PostPlace(placeId: 'pl', name: 'Bến đò'),
      publishedAt: DateTime(2026, 12, 1, 8),
    );

/// Bảng tin một trang; chuyến chia sẻ không có ảnh riêng như staging (BUG-052).
class _FixedFeedRepo extends MockCommunityRepository {
  _FixedFeedRepo(this.items) : super(latency: Duration.zero);

  final List<FeedPost> items;

  @override
  Future<Result<CommunityPage<FeedPost>>> fetchFeed(
    FeedTab tab, {
    String? destinationId,
    int limit = 20,
    int offset = 0,
  }) async => Ok(CommunityPage(items: items, total: items.length));
}

/// Danh mục ảnh điểm đến luôn lỗi, đếm số lời gọi.
class _FailingPhotos implements DestinationCatalogRepository {
  int calls = 0;

  @override
  Future<Result<List<Destination>>> fetchAll() async {
    calls++;
    return const Err(OfflineFailure());
  }
}

TripSummary _trip(String city) => TripSummary(
      id: 't-$city',
      destinations: [TripDestinationRef(destinationId: 'd-$city', name: city, order: 1)],
      startDate: '2026-12-28',
      endDate: '2027-01-02',
      phase: TripPhase.ongoing,
      membership: const TripMembership(status: MembershipStatus.active),
    );

/// Danh sách chuyến trả đúng một trang, làm hỏng hoặc giữ lại được.
class _Trips extends Fake implements TripManageRepository {
  _Trips([this.items = const []]);

  final List<TripSummary> items;
  Failure? failure;
  Completer<void>? gate;

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async {
    await gate?.future;
    if (failure case final failure?) return Err(failure);
    return Ok(TripListResult(
      items: items,
      pagination: (limit: limit, offset: 0, total: items.length),
      counts: (ongoing: items.length, upcoming: 0, past: 0),
    ));
  }
}

class _NoSchedule implements DayDestinationLookup {
  const _NoSchedule();

  @override
  Future<Result<String?>> destinationOn(String tripId, DateTime day) async => const Ok(null);
}

late FakeCommunityNavigator _navigator;
late FakeLocationService _location;

/// [height] lớn để mọi bài được dựng cùng lúc.
Future<ProviderContainer> _pump(
  WidgetTester tester,
  MockCommunityRepository repo, {
  double width = 390,
  double height = 844,
  double textScale = 1,
  _Trips? trips,
  bool consent = false,
  DestinationCatalogRepository? photos,
  LocationAccess access = LocationAccess.granted,
  LocationAccess requestAccess = LocationAccess.granted,
}) async {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  _navigator = FakeCommunityNavigator();
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...communityOverrides(repo, _navigator),
        ..._nearbyOverrides(trips ?? _Trips([_trip('Hội An')])),
        if (photos != null) destinationPhotosRepositoryProvider.overrideWithValue(photos),
      ],
      retry: (_, _) => null,
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const ExploreScreen(),
        ),
      ),
    ),
  );
  final container = ProviderScope.containerOf(tester.element(find.byType(ExploreScreen)));
  container.read(locationConsentProvider.notifier).set(consent);
  _location = container.read(locationServiceProvider) as FakeLocationService
    ..access = access
    ..requestAccess = requestAccess;
  await tester.pumpAndSettle();
  return container;
}

/// Chuyến đang đi, lịch và quyền vị trí giả cho tab đầu (TASK-161 §6).
List<Override> _nearbyOverrides(_Trips trips) => [
      tripManageRepositoryProvider.overrideWith((ref, _) => trips),
      dayDestinationLookupProvider.overrideWithValue(const _NoSchedule()),
      locationServiceProvider.overrideWith(FakeLocationService.new),
    ];

List<String> _ids(WidgetTester tester) => [for (final c in tester.widgetList<PostCard>(find.byType(PostCard))) c.post.id];

Set<String> _authors(WidgetTester tester) =>
    {for (final c in tester.widgetList<PostCard>(find.byType(PostCard))) c.post.author.displayName};

Finder _button(String label) => find.byWidgetPredicate((w) => w is AppIconButton && w.label == label);

int _tabIndex(WidgetTester tester) => tester.widget<TabBar>(find.byType(TabBar)).controller!.index;

Future<void> _openTab(WidgetTester tester, String label) async {
  // Phông của test rộng hơn phông thật nên hàng tab phải cuộn mới chạm được tab cuối.
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

ScrollController _scroll(WidgetTester tester, FeedTab tab) =>
    tester.widget<ScrollView>(find.byKey(ValueKey(tab))).controller!;

void main() {
  testWidgets('AC-T090-1 · TC-T090-1: mở màn chọn sẵn "Dành cho bạn", bài mới nhất trên cùng', (tester) async {
    await _pump(tester, _Repo());

    expect(_tabIndex(tester), 1);
    expect(find.text('Hội An'), findsOneWidget);
    expect(_ids(tester).first, 'p3');
    expect(tester.getTopLeft(find.byType(PostCard).first).dy, greaterThan(0));
  });

  testWidgets('AC-T090-2 · TC-T090-2: ẩn mọi bài của một người khỏi cả ba tab, Hoàn tác thì hiện lại', (tester) async {
    await _pump(tester, _Repo(), height: 9000);
    await _openTab(tester, 'Hội An');
    expect(_authors(tester), contains('Minh Anh'));
    await _openTab(tester, 'Dành cho bạn');

    await tester.tap(_button('Tuỳ chọn bài của Minh Anh').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ẩn bài của Minh Anh'));
    await tester.pumpAndSettle();

    expect(_authors(tester), isNot(contains('Minh Anh')));
    expect(find.text('Đã ẩn mọi bài của Minh Anh'), findsOneWidget);
    await _openTab(tester, 'Hội An');
    expect(_authors(tester), isNot(contains('Minh Anh')));

    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(_authors(tester), contains('Minh Anh'));
    await _openTab(tester, 'Dành cho bạn');
    expect(_ids(tester), contains('t1'));
  });

  testWidgets('AC-T090-2: tab mở lần đầu lúc đang ẩn vẫn có lại bài sau Hoàn tác', (tester) async {
    await _pump(tester, _Repo(), height: 9000);
    await tester.tap(_button('Tuỳ chọn bài của Minh Anh').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ẩn bài của Minh Anh'));
    await tester.pumpAndSettle();

    await _openTab(tester, 'Hội An');
    expect(_authors(tester), isNot(contains('Minh Anh')));
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();

    expect(_ids(tester), ['p5', 'p2', 'p6', 'p8', 'p1']);
  });

  testWidgets('§6.1: ẩn một bài thì chỉ bài đó biến mất, Hoàn tác được', (tester) async {
    await _pump(tester, _Repo());

    await tester.tap(_button('Tuỳ chọn bài của Nam Phong').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ẩn bài này'));
    await tester.pumpAndSettle();

    expect(_ids(tester), isNot(contains('p3')));
    expect(find.text('Đã ẩn bài này'), findsOneWidget);
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(_ids(tester).first, 'p3');
  });

  testWidgets('§6.1: ẩn hết bài thì hiện trạng thái rỗng', (tester) async {
    final container = await _pump(tester, _Repo());
    for (final id in ['u-minh-anh', 'u-quoc-huy', 'u-thu-ha', 'u-nam-phong', 'me']) {
      await container.read(communityInteractionsProvider.notifier).setAuthorHidden(id, true);
    }
    await tester.pumpAndSettle();

    expect(find.byType(PostCard), findsNothing);
    expect(find.text('Hết bài để xem'), findsOneWidget);
    expect(find.text('Check-in và chuyến đi công khai của mọi người sẽ hiện ở đây.'), findsOneWidget);
  });

  testWidgets('AC-T090-3 · TC-T090-3: chưa theo dõi ai thì tab Bạn bè rỗng', (tester) async {
    await _pump(tester, _Repo());
    await _openTab(tester, 'Bạn bè');

    expect(_tabIndex(tester), 2);
    expect(find.text('Bạn bè chưa có bài nào'), findsOneWidget);
    expect(find.byType(PostCard), findsNothing);
  });

  testWidgets('§6.3: theo dõi ai đó thì tab Bạn bè có bài của người đó', (tester) async {
    final container = await _pump(tester, _Repo());
    await _openTab(tester, 'Bạn bè');

    await container.read(communityInteractionsProvider.notifier).setFollowing('u-thu-ha', true);
    await tester.pumpAndSettle();

    expect(_authors(tester), {'Thu Hà'});
  });

  testWidgets('FR-T161-3: tab thành phố chỉ có bài của thành phố đó, giữ thứ tự máy chủ', (tester) async {
    await _pump(tester, _Repo(), height: 9000);
    await _openTab(tester, 'Hội An');

    expect(_ids(tester), ['p5', 'p2', 'p6', 'p8', 'p1']);
    expect(find.text('Bạn đã xem hết bài'), findsOneWidget);
  });

  testWidgets('FR-T090-1: vuốt ngang đổi tab', (tester) async {
    await _pump(tester, _Repo());

    await tester.fling(find.byType(TabBarView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(_tabIndex(tester), 2);

    await tester.fling(find.byType(TabBarView), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    await tester.fling(find.byType(TabBarView), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(_tabIndex(tester), 0);
  });

  testWidgets('FR-T090-1: mỗi tab giữ vị trí cuộn, chạm lại tab đang chọn thì lên đầu', (tester) async {
    await _pump(tester, _Repo());
    await tester.drag(find.byKey(const ValueKey(FeedTab.forYou)), const Offset(0, -500));
    await tester.pumpAndSettle();
    final offset = _scroll(tester, FeedTab.forYou).offset;
    expect(offset, greaterThan(0));

    await _openTab(tester, 'Hội An');
    await _openTab(tester, 'Dành cho bạn');
    expect(_scroll(tester, FeedTab.forYou).offset, offset);

    await _openTab(tester, 'Dành cho bạn');
    expect(_scroll(tester, FeedTab.forYou).offset, 0);
  });

  testWidgets('AC-T090-4, TC-T090-8: báo cáo phải chọn lý do rồi mới gửi', (tester) async {
    final repo = _Repo();
    await _pump(tester, repo);

    Future<void> openDialog() async {
      await tester.tap(_button('Tuỳ chọn bài của Nam Phong').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Báo cáo'));
      await tester.pumpAndSettle();
      expect(find.text('Báo cáo bài này?'), findsOneWidget);
    }

    await openDialog();
    await tester.tap(find.byKey(const Key('community-sheet-close')));
    await tester.pumpAndSettle();
    expect(repo.reports, isEmpty);

    await openDialog();
    await tester.tap(find.text('Quảng cáo, làm phiền'));
    await tester.pumpAndSettle();
    expect(repo.reports, ['post:p3:spam']);
    expect(find.text('Đã gửi báo cáo'), findsOneWidget);
  });

  testWidgets('§7: ẩn lỗi thì bài trở lại và báo câu lỗi', (tester) async {
    final repo = _Repo();
    await _pump(tester, repo);

    await tester.tap(_button('Tuỳ chọn bài của Nam Phong').first);
    await tester.pumpAndSettle();
    repo.failWith = const UnsupportedFailure();
    await tester.tap(find.text('Ẩn bài này'));
    await tester.pumpAndSettle();

    expect(_ids(tester).first, 'p3');
    expect(find.text('Tính năng này sẽ có ở bản sau.'), findsOneWidget);
  });

  testWidgets('TC-T090-5: mất mạng rồi Thử lại thì có bài', (tester) async {
    final repo = _Repo()..failWith = const OfflineFailure();
    await _pump(tester, repo);
    expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(_ids(tester).first, 'p3');
  });

  testWidgets('§4: đang tải hiện khung xương dạng thẻ bài', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...communityOverrides(MockCommunityRepository(latency: const Duration(seconds: 2)), FakeCommunityNavigator()),
          ..._nearbyOverrides(_Trips()),
        ],
        child: AppScope(state: state, child: const MaterialApp(home: ExploreScreen())),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const ValueKey('postCardSkeleton')), findsWidgets);
    expect(find.byType(PostCard), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });

  testWidgets('FR-T090-1: kéo để tải lại đọc lại bảng tin', (tester) async {
    final repo = _Repo();
    await _pump(tester, repo);
    // Ẩn ở máy chủ, không qua trạng thái trên máy: chỉ tải lại mới thấy.
    await repo.setPostHidden('p3', true);

    await tester.fling(find.byKey(const ValueKey(FeedTab.forYou)), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(_ids(tester).first, 't1');
  });

  testWidgets('BUG-052 · AC5: danh mục ảnh lỗi thì cuộn không gọi lại, kéo tải lại mới gọi', (tester) async {
    final photos = _FailingPhotos();
    final repo = _FixedFeedRepo([_sharedTrip('st'), for (var i = 0; i < 6; i++) _checkinPost('c$i')]);
    await _pump(tester, repo, photos: photos);
    expect(photos.calls, 1);

    final list = find.byKey(const ValueKey(FeedTab.forYou));
    await tester.drag(list, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(_ids(tester), isNot(contains('st')), reason: 'thẻ chuyến đã rời cây');
    await tester.drag(list, const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(_ids(tester), contains('st'));
    expect(photos.calls, 1);

    await tester.fling(find.byKey(const ValueKey(FeedTab.forYou)), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(photos.calls, 2);
  });

  testWidgets('§4: tải trang tiếp lỗi thì giữ bài đã có, Thử lại ở cuối', (tester) async {
    final repo = _Repo(pageSize: 3)..failNextPage = const NetworkFailure();
    await _pump(tester, repo, height: 9000);

    expect(_ids(tester), ['p3', 't1', 'p1']);
    expect(find.text('Bạn đã xem hết bài'), findsNothing);
    repo.failNextPage = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();

    expect(_ids(tester).length, 13);
    expect(_ids(tester).toSet().length, 13);
    expect(find.text('Bạn đã xem hết bài'), findsOneWidget);
  });

  testWidgets('FR-T090-1: cuộn gần cuối thì tải trang tiếp', (tester) async {
    await _pump(tester, _Repo(pageSize: 3));

    for (var i = 0; i < 20 && find.text('Bạn đã xem hết bài').evaluate().isEmpty; i++) {
      await tester.drag(find.byKey(const ValueKey(FeedTab.forYou)), const Offset(0, -700));
      await tester.pumpAndSettle();
    }

    expect(find.text('Bạn đã xem hết bài'), findsOneWidget);
  });

  testWidgets('§6.4: thanh đáy chọn Khám phá; Bản đồ và Tìm đi qua lớp điều hướng', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _Repo());

    expect(find.byIcon(AppIcons.navExploreFill), findsOneWidget);
    await tester.tap(_button('Bản đồ'));
    await tester.tap(_button('Tìm'));
    expect(_navigator.calls, ['map', 'search']);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('TC-T090-7: cỡ chữ 130%, rộng 360 không tràn', (tester) async {
    await _pump(tester, _Repo(), width: 360, height: 9000, textScale: 1.3);
    expect(tester.takeException(), isNull);
    for (final label in ['Hội An', 'Bạn bè', 'Dành cho bạn']) {
      await _openTab(tester, label);
      expect(tester.takeException(), isNull);
    }
  });

  group('TC-T179-11 · bài của mình đổi thì bảng tin đọc lại', () {
    void bump(ProviderContainer container) => container.read(sharedPostRevisionProvider.notifier).bump();

    /// Bảng tin mẫu bỏ các bài [without].
    Future<Result<CommunityPage<FeedPost>>> page({Set<String> without = const {}}) async {
      final all = (await MockCommunityRepository(latency: Duration.zero).fetchFeed(FeedTab.forYou, limit: 50)
              as Ok<CommunityPage<FeedPost>>)
          .value;
      final items = [for (final p in all.items) if (!without.contains(p.id)) p];
      return Ok(CommunityPage(items: items, total: items.length));
    }

    testWidgets('giữ bài cũ trong lúc chờ, rồi bài vừa gỡ biến mất', (tester) async {
      final repo = _Repo();
      final container = await _pump(tester, repo, height: 9000);
      final before = _ids(tester);
      expect(before, contains('t1'));
      repo.holdFeeds = true;

      bump(container);
      await tester.pumpAndSettle();
      expect(repo.held, hasLength(1));
      expect(repo.feeds.last.offset, 0);
      expect(_ids(tester), before);

      repo.held.single.complete(await page(without: {'t1'}));
      await tester.pumpAndSettle();
      expect(_ids(tester), [for (final id in before) if (id != 't1') id]);
    });

    testWidgets('đọc lại lỗi: giữ danh sách cũ, không báo', (tester) async {
      final repo = _Repo();
      final container = await _pump(tester, repo, height: 9000);
      final before = _ids(tester);
      repo.holdFeeds = true;

      bump(container);
      await tester.pumpAndSettle();
      repo.held.single.complete(const Err(OfflineFailure()));
      await tester.pumpAndSettle();

      expect(_ids(tester), before);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('hai lượt, lượt đầu trả lời sau: hiện kết quả lượt hai', (tester) async {
      final repo = _Repo();
      final container = await _pump(tester, repo, height: 9000);
      final before = _ids(tester);
      repo.holdFeeds = true;

      bump(container);
      await tester.pumpAndSettle();
      bump(container);
      await tester.pumpAndSettle();
      expect(repo.held, hasLength(2));

      repo.held[1].complete(await page(without: {'t1'}));
      await tester.pumpAndSettle();
      repo.held[0].complete(await page());
      await tester.pumpAndSettle();
      expect(_ids(tester), [for (final id in before) if (id != 't1') id]);
    });

    testWidgets('đổi lúc Khám phá bị màn khác che: quay lại thì đã đọc lại', (tester) async {
      final repo = _Repo();
      final container = await _pump(tester, repo, height: 9000);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
      unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold())));
      await tester.pumpAndSettle();
      final reads = repo.feeds.length;

      bump(container);
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();

      expect(repo.feeds.length, reads + 1);
    });

    test('đổi lúc đang tải lần đầu: tải lại từ đầu, kết quả cũ không đè lên', () async {
      final repo = _Repo()..holdFeeds = true;
      final container = communityContainer(repo);
      addTearDown(container.dispose);
      final provider = feedControllerProvider((tab: FeedTab.forYou, destinationId: null));
      container.listen(provider, (_, _) {});
      await pumpEventQueue();
      expect(repo.held, hasLength(1));

      bump(container);
      await pumpEventQueue();
      expect(repo.held, hasLength(2));
      repo.held[1].complete(await page(without: {'t1'}));
      await pumpEventQueue();
      repo.held[0].complete(await page());
      await pumpEventQueue();

      expect([for (final p in container.read(provider).requireValue.items) p.id], isNot(contains('t1')));
    });
  });

  group('TASK-161 · tab đầu', () {
    const notice = 'Đang xem bài ở Hội An theo chuyến đang đi.';
    const enable = 'Bật vị trí';
    const sheetTitle = 'Dùng vị trí để xem bài quanh bạn';
    const emptyBody =
        'Bật vị trí để xem bài quanh bạn. Khi có chuyến đang đi, tab này hiện bài ở thành phố của chuyến.';

    Future<void> tap(WidgetTester tester, String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    testWidgets('TC-T161-4: chưa cho vị trí thì mang tên và hiện bài ở thành phố của chuyến', (tester) async {
      final repo = _Repo(pageSize: 3);
      await _pump(tester, repo, height: 9000);
      await _openTab(tester, 'Hội An');

      final city = repo.feeds.where((f) => f.destinationId != null).toList();
      expect(city.first, (tab: FeedTab.forYou, destinationId: 'd-Hội An', offset: 0));
      expect(city.last, (tab: FeedTab.forYou, destinationId: 'd-Hội An', offset: 3));
      expect(repo.feeds.map((f) => f.tab), isNot(contains(FeedTab.nearby)));
      expect(find.text(notice), findsOneWidget);
      expect(find.text(enable), findsOneWidget);
      expect(find.text('Đà Nẵng'), findsNothing);
      expect(tester.getTopLeft(find.text(notice)).dy, lessThan(tester.getTopLeft(find.byType(PostCard).first).dy));
    });

    testWidgets('FR-T161-3: kéo để tải lại đọc lại bảng tin của thành phố', (tester) async {
      final repo = _Repo();
      await _pump(tester, repo);
      await _openTab(tester, 'Hội An');
      final before = repo.feeds.length;

      await tester.fling(find.byKey(const ValueKey(FeedTab.nearby)), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      expect(repo.feeds.skip(before), [(tab: FeedTab.forYou, destinationId: 'd-Hội An', offset: 0)]);
    });

    testWidgets('TC-T161-4: đã cho vị trí thì ẩn dòng và nút', (tester) async {
      await _pump(tester, _Repo(), consent: true);
      await _openTab(tester, 'Hội An');

      expect(find.byType(PostCard), findsWidgets);
      expect(find.text(notice), findsNothing);
      expect(find.text(enable), findsNothing);
    });

    testWidgets('TC-T161-5: mở màn, vuốt sang, Để sau đều không xin quyền; Tiếp tục xin một lần', (tester) async {
      final repo = _Repo();
      await _pump(tester, repo);
      await tester.fling(find.byType(TabBarView), const Offset(300, 0), 1000);
      await tester.pumpAndSettle();
      expect(_tabIndex(tester), 0);
      expect(_location.checks, greaterThan(0));
      expect(_location.requests, 0);

      await tap(tester, enable);
      expect(find.text(sheetTitle), findsOneWidget);
      expect(
        find.text('App đọc vị trí gần đúng một lần khi bạn mở tab này, không lưu lại. Bạn tắt được ở Quyền riêng tư.'),
        findsOneWidget,
      );
      await tap(tester, 'Để sau');
      expect(find.text(sheetTitle), findsNothing);
      expect(_location.requests, 0);

      await tap(tester, enable);
      final before = repo.feeds.length;
      await tap(tester, 'Tiếp tục');
      expect(_location.requests, 1);
      expect(find.text(sheetTitle), findsNothing);
      expect(find.text(notice), findsNothing);
      expect(find.text(enable), findsNothing);
      expect(repo.feeds.skip(before), [(tab: FeedTab.forYou, destinationId: 'd-Hội An', offset: 0)]);
    });

    for (final (access, text) in [
      (LocationAccess.denied, L10n.privacyLocationNotAllowed),
      (LocationAccess.serviceDisabled, L10n.privacyLocationServiceOff),
    ]) {
      testWidgets('TC-T161-5: Tiếp tục mà ${access.name} thì báo, giữ bảng tin', (tester) async {
        await _pump(tester, _Repo(), requestAccess: access);
        await _openTab(tester, 'Hội An');
        await tap(tester, enable);
        await tap(tester, 'Tiếp tục');

        expect(find.text(text), findsOneWidget);
        expect(find.text(L10n.privacyLocationOpenSettings), findsNothing);
        expect(find.text(notice), findsOneWidget);
        expect(find.byType(PostCard), findsWidgets);
        expect(_location.settingsOpened, 0);
      });
    }

    testWidgets('TC-T161-5: bấm nhiều lần lúc đang chờ chỉ mở một tấm, xin quyền một lần', (tester) async {
      await _pump(tester, _Repo());
      await _openTab(tester, 'Hội An');
      _location.checkGate = Completer();
      final checks = _location.checks;
      await tester.tap(find.text(enable));
      await tester.pump();
      await tester.tap(find.text(enable));
      await tester.pump();
      expect(_location.checks, checks + 1);
      _location.checkGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text(sheetTitle), findsOneWidget);

      _location.requestGate = Completer();
      await tester.tap(find.text('Tiếp tục'));
      await tester.pump();
      await tester.tap(find.text('Tiếp tục'), warnIfMissed: false);
      await tester.pump();
      expect(_location.requests, 1);
      _location.requestGate!.complete();
      await tester.pumpAndSettle();
      expect(_location.requests, 1);
      expect(find.byType(ExploreScreen), findsOneWidget);
      expect(find.text(sheetTitle), findsNothing);
    });

    testWidgets('FR-T161-5: hộp quyền bị huỷ không trả lời thì quay lại app vẫn bấm lại được', (tester) async {
      await _pump(tester, _Repo());
      await _openTab(tester, 'Hội An');
      await tap(tester, enable);
      _location.requestGate = Completer();
      await tester.tap(find.text('Tiếp tục'));
      await tester.pump();

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      _location.requestGate = null;
      await tap(tester, 'Tiếp tục');

      expect(_location.requests, 2);
      expect(find.text(notice), findsNothing);
    });

    testWidgets('FR-T161-5: tự đóng tấm lúc hộp quyền chưa trả lời thì không đóng nhầm màn Khám phá', (tester) async {
      await _pump(tester, _Repo());
      // Khám phá nằm trên một màn khác như khi mở từ Trang chủ, để đóng nhầm là thấy ngay.
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => const ExploreScreen())));
      await tester.pumpAndSettle();
      await _openTab(tester, 'Hội An');
      await tap(tester, enable);
      _location.requestGate = Completer();
      await tester.tap(find.text('Tiếp tục'));
      await tester.pump();
      await tester.tap(find.text('Để sau'));
      await tester.pump();
      // Quyền trả về lúc tấm còn đang trượt xuống.
      expect(find.text(sheetTitle), findsOneWidget);
      _location.requestGate!.complete();
      await tester.pumpAndSettle();

      expect(find.text(sheetTitle), findsNothing);
      expect(navigator.canPop(), isTrue);
      expect(find.text(notice), findsNothing);
    });

    testWidgets('FR-T161-5: đã sang màn khác khi đang đọc quyền thì không mở tấm đè lên màn đó', (tester) async {
      await _pump(tester, _Repo());
      await _openTab(tester, 'Hội An');
      _location.checkGate = Completer();
      await tester.tap(find.text(enable));
      await tester.pump();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('Màn khác')))));
      await tester.pumpAndSettle();
      _location.checkGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text(sheetTitle), findsNothing);

      navigator.pop();
      await tester.pumpAndSettle();
      await tap(tester, enable);
      expect(find.text(sheetTitle), findsOneWidget);
    });

    for (final access in [LocationAccess.denied, LocationAccess.deniedForever]) {
      testWidgets('TC-T161-6: check ${access.name}, từ chối hẳn thì chỉ mở Cài đặt khi bấm nút', (tester) async {
        await _pump(
          tester,
          _Repo(),
          consent: true,
          access: access,
          requestAccess: LocationAccess.deniedForever,
        );
        await _openTab(tester, 'Hội An');

        for (final opens in [true, false]) {
          _location
            ..opensAppSettings = opens
            ..settingsOpened = 0;
          await tap(tester, enable);
          expect(find.text(sheetTitle), findsOneWidget);
          await tap(tester, 'Tiếp tục');
          expect(find.text(L10n.privacyLocationNotAllowed), findsOneWidget);
          expect(_location.settingsOpened, 0);

          await tap(tester, L10n.privacyLocationOpenSettings);
          expect(_location.settingsOpened, 1);
          expect(find.text(L10n.privacyLocationOpenSettings), findsNothing);
          expect(find.text(L10n.privacyLocationNotAllowed), opens ? findsNothing : findsOneWidget);
        }
      });
    }

    testWidgets('FR-T161-4: từ Cài đặt quay lại, tắt ở Quyền riêng tư hay mở lại tab thì đọc lại quyền', (tester) async {
      final container = await _pump(tester, _Repo(), consent: true, access: LocationAccess.denied);
      await _openTab(tester, 'Hội An');
      expect(find.text(notice), findsOneWidget);

      _location.access = LocationAccess.granted;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text(notice), findsNothing);

      container.read(locationConsentProvider.notifier).set(false);
      await tester.pumpAndSettle();
      expect(find.text(notice), findsOneWidget);

      container.read(locationConsentProvider.notifier).set(true);
      await tester.pumpAndSettle();
      _location.access = LocationAccess.denied;
      await _openTab(tester, 'Dành cho bạn');
      await _openTab(tester, 'Hội An');
      expect(find.text(notice), findsOneWidget);
      expect(_location.requests, 0);
    });

    testWidgets('TC-T161-7: không có chuyến đang đi, chưa cho vị trí thì mời bật vị trí', (tester) async {
      final repo = _Repo();
      await _pump(tester, repo, trips: _Trips());
      await _openTab(tester, 'Gần bạn');

      expect(find.text(emptyBody), findsOneWidget);
      expect(find.widgetWithText(AppButton, enable), findsOneWidget);
      expect(repo.feeds.where((f) => f.destinationId != null || f.tab == FeedTab.nearby), isEmpty);

      await tap(tester, enable);
      await tap(tester, 'Tiếp tục');
      expect(find.text('Tính năng này sẽ có ở bản sau.'), findsOneWidget);
      expect(find.text(enable), findsNothing);
    });

    testWidgets('TC-T161-7: không có chuyến đang đi, đã cho vị trí thì báo có ở bản sau', (tester) async {
      await _pump(tester, _Repo(), trips: _Trips(), consent: true);
      await _openTab(tester, 'Gần bạn');

      expect(find.text('Tính năng này sẽ có ở bản sau.'), findsOneWidget);
      expect(find.text(enable), findsNothing);
    });

    testWidgets('TC-T161-8: đang tải danh sách chuyến thì khung xương, tên "Gần bạn"', (tester) async {
      final trips = _Trips([_trip('Hội An')])..gate = Completer();
      await _pump(tester, _Repo(), trips: trips);
      await tester.tap(find.text('Gần bạn'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      // Khung xương chỉ hiện sau một nhịp chờ, tính từ lúc trang được dựng.
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(const ValueKey('postCardSkeleton')), findsOneWidget);
      expect(find.text('Gần bạn'), findsOneWidget);
      trips.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Hội An'), findsOneWidget);
      expect(find.byType(PostCard), findsWidgets);
    });

    testWidgets('TC-T161-8: thành phố không còn bài thì rỗng, kéo làm mới được', (tester) async {
      final repo = _Repo()..cityEmpty = true;
      await _pump(tester, repo);
      await _openTab(tester, 'Hội An');

      expect(find.text('Hết bài để xem'), findsOneWidget);
      expect(find.text('Không còn bài nào quanh Hội An.'), findsOneWidget);
      expect(find.text(notice), findsOneWidget);

      repo.cityEmpty = false;
      await tester.fling(find.byKey(const ValueKey(FeedTab.nearby)), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
      expect(find.byType(PostCard), findsWidgets);
    });

    for (final (name, failure, text) in [
      ('lỗi 5xx', const ServerFailure(), 'Đã có lỗi xảy ra'),
      ('mất mạng', const OfflineFailure(), 'Không có kết nối mạng'),
    ]) {
      testWidgets('TC-T161-8: danh sách chuyến $name thì tên "Gần bạn", Thử lại được', (tester) async {
        final trips = _Trips([_trip('Hội An')])..failure = failure;
        await _pump(tester, _Repo(), trips: trips);
        await _openTab(tester, 'Gần bạn');
        expect(find.textContaining(text), findsOneWidget);

        trips.failure = null;
        await tap(tester, 'Thử lại');
        expect(find.text('Hội An'), findsOneWidget);
        expect(find.byType(PostCard), findsWidgets);
      });
    }

    for (final (name, failure, text) in [
      ('lỗi 5xx', const ServerFailure(), 'Đã có lỗi xảy ra'),
      ('mất mạng', const OfflineFailure(), 'Không có kết nối mạng'),
    ]) {
      testWidgets('§4: bảng tin của thành phố $name thì Thử lại được', (tester) async {
        final repo = _Repo()..cityFailure = failure;
        await _pump(tester, repo);
        await _openTab(tester, 'Hội An');
        expect(find.textContaining(text), findsOneWidget);

        repo.cityFailure = null;
        await tap(tester, 'Thử lại');
        expect(find.byType(PostCard), findsWidgets);
      });
    }

    testWidgets('TC-T161-9: tên dài, chữ 130% không tràn, trình đọc màn hình đọc đủ tên, nút đủ lớn', (tester) async {
      final semantics = tester.ensureSemantics();
      const name = 'Thành phố Hồ Chí Minh';
      await _pump(tester, _Repo(), width: 360, textScale: 1.3, trips: _Trips([_trip(name)]));
      await _openTab(tester, name);

      expect(tester.takeException(), isNull);
      expect(find.text('Đang xem bài ở $name theo chuyến đang đi.'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^$name')), findsOneWidget);
      expect(tester.getSize(find.text(name)).width, lessThan(120));
      expect(tester.getSize(find.widgetWithText(AppButton, enable)).height, greaterThanOrEqualTo(48));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('TC-T161-9: trạng thái mời bật vị trí ở chữ 130% không tràn', (tester) async {
      await _pump(tester, _Repo(), width: 360, height: 640, textScale: 1.3, trips: _Trips());
      await _openTab(tester, 'Gần bạn');
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text(enable));
      await tester.pumpAndSettle();
      await tap(tester, enable);
      expect(tester.takeException(), isNull);
      expect(find.text(sheetTitle), findsOneWidget);
    });
  });
}
