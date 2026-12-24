// TASK-090 · RD-60 Khám phá: ba tab, ẩn và hoàn tác, trạng thái rỗng, lỗi, tải trang tiếp (§9, §10).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/post_card.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/explore/presentation/explore_screen.dart';

import '../../support/fake_community_navigator.dart';

/// Dữ liệu mẫu có đếm số lời gọi, cắt trang nhỏ và làm hỏng được trang tiếp.
class _Repo extends MockCommunityRepository {
  _Repo({this.pageSize}) : super(latency: Duration.zero);

  final int? pageSize;
  Failure? failNextPage;
  final reports = <String>[];

  @override
  Future<Result<CommunityPage<FeedPost>>> fetchFeed(FeedTab tab, {int limit = 20, int offset = 0}) async {
    final failure = failNextPage;
    if (offset > 0 && failure != null) return Err(failure);
    return super.fetchFeed(tab, limit: pageSize ?? limit, offset: offset);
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

late FakeCommunityNavigator _navigator;

/// [height] lớn để mọi bài được dựng cùng lúc.
Future<ProviderContainer> _pump(
  WidgetTester tester,
  MockCommunityRepository repo, {
  double width = 390,
  double height = 844,
  double textScale = 1,
}) async {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  _navigator = FakeCommunityNavigator();
  await tester.pumpWidget(
    ProviderScope(
      overrides: communityOverrides(repo, _navigator),
      retry: (_, _) => null,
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
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(ExploreScreen)));
}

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
    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(_ids(tester).first, 'p3');
    expect(tester.getTopLeft(find.byType(PostCard).first).dy, greaterThan(0));
  });

  testWidgets('AC-T090-2 · TC-T090-2: ẩn mọi bài của một người khỏi cả ba tab, Hoàn tác thì hiện lại', (tester) async {
    await _pump(tester, _Repo(), height: 9000);
    await _openTab(tester, 'Đà Nẵng');
    expect(_authors(tester), contains('Minh Anh'));
    await _openTab(tester, 'Dành cho bạn');

    await tester.tap(_button('Tuỳ chọn bài của Minh Anh').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ẩn bài của Minh Anh'));
    await tester.pumpAndSettle();

    expect(_authors(tester), isNot(contains('Minh Anh')));
    expect(find.text('Đã ẩn mọi bài của Minh Anh'), findsOneWidget);
    await _openTab(tester, 'Đà Nẵng');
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

    await _openTab(tester, 'Đà Nẵng');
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

  testWidgets('FR-T090-1: tab thành phố chỉ có bài gần, gần trước', (tester) async {
    await _pump(tester, _Repo(), height: 9000);
    await _openTab(tester, 'Đà Nẵng');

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

    await _openTab(tester, 'Đà Nẵng');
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
    await tester.pumpWidget(
      ProviderScope(
        overrides: communityOverrides(MockCommunityRepository(latency: const Duration(seconds: 2)), FakeCommunityNavigator()),
        child: const MaterialApp(home: ExploreScreen()),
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
    for (final label in ['Đà Nẵng', 'Bạn bè', 'Dành cho bạn']) {
      await _openTab(tester, label);
      expect(tester.takeException(), isNull);
    }
  });
}
