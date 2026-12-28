// TASK-125 · RD-04 Tìm tổng hợp: chưa gõ, kết quả, một thẻ, không thấy, lỗi, theo dõi, mở kết quả (§3, §4, §10).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/search/data/sample_search_repository.dart';
import 'package:travel_connect/features/search/domain/search_models.dart';
import 'package:travel_connect/features/search/presentation/search_screen.dart';
import 'package:travel_connect/features/search/presentation/widgets/search_hit_row.dart';
import 'package:travel_connect/features/search/state/search_controller.dart';

import '../../support/fake_community_navigator.dart';

/// Dữ liệu mẫu, cho đặt lỗi, giữ lời gọi và thay kết quả.
class _Repo extends SampleSearchRepository {
  _Repo({super.isBlocked = _nobody, super.blockedMeIds}) : super(latency: Duration.zero);

  static bool _nobody(String _) => false;

  Failure? fail;
  Failure? failNextPage;
  Completer<void>? hold;
  List<SearchHit>? only;
  int? total;

  @override
  Future<Result<List<SearchGroup>>> searchAll(String q) async {
    await hold?.future;
    if (fail case final f?) return Err(f);
    if (only case final hits?) {
      return Ok([SearchGroup(type: hits.first.type, hits: hits.take(3).toList(), hasMore: hits.length > 3)]);
    }
    return super.searchAll(q);
  }

  @override
  Future<Result<SearchPage>> searchType(String q, SearchType type, {int limit = 15, int offset = 0}) async {
    if (fail case final f?) return Err(f);
    if (failNextPage case final f? when offset > 0) return Err(f);
    if (only case final hits?) {
      return Ok(SearchPage(hits: hits.skip(offset).take(limit).toList(), total: total ?? hits.length));
    }
    return super.searchType(q, type, limit: limit, offset: offset);
  }

  @override
  Future<Result<void>> clearRecent() async {
    if (fail case final f?) return Err(f);
    return super.clearRecent();
  }
}

late FakeCommunityNavigator _navigator;
late MockCommunityRepository _community;

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  _Repo? repo,
  double width = 390,
  double height = 844,
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  _navigator = FakeCommunityNavigator();
  _community = MockCommunityRepository(latency: Duration.zero);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...communityOverrides(_community, _navigator),
        searchRepositoryProvider.overrideWith(
          (ref) => repo ?? _Repo(isBlocked: (id) => ref.read(communityInteractionsProvider).isBlocked(id)),
        ),
        searchMyAccountIdProvider.overrideWithValue('me'),
      ],
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const SearchScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(SearchScreen)));
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

Finder _tab(String label) => find.descendant(of: find.byType(TabBar), matching: find.text(label));

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.ensureVisible(_tab(label));
  await tester.tap(_tab(label));
  await tester.pumpAndSettle();
}

List<String> _tabs(WidgetTester tester) => [
      for (final t in tester.widgetList<Text>(find.descendant(of: find.byType(TabBar), matching: find.byType(Text))))
        t.data!,
    ];

List<String> _rows(WidgetTester tester) =>
    [for (final r in tester.widgetList<SearchHitRow>(find.byType(SearchHitRow))) r.hit.id];

void main() {
  testWidgets('TC-T125-1: chưa có lời tìm cũ thì có gợi ý và khối chào, ô tìm nhận chữ ngay', (tester) async {
    await _pump(tester);
    expect(find.text('Đi đâu, ăn gì?'), findsOneWidget);
    expect(find.text('Tìm mọi thứ cho chuyến đi'), findsOneWidget);
    expect(find.text('Tìm gần đây'), findsNothing);
    expect(find.byTooltip('Xoá chữ đang tìm'), findsNothing);
    expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isTrue);
  });

  testWidgets('TC-T125-2: gõ "minh anh" có nhóm Người dùng với Minh Anh', (tester) async {
    await _pump(tester);
    await _type(tester, 'minh anh');
    expect(_tab('Người dùng · 1'), findsOneWidget);
    expect(find.widgetWithText(SearchHitRow, '@minhanh'), findsOneWidget);
  });

  testWidgets('Chạm chip gợi ý thì điền vào ô và tìm; nút x xoá chữ, về phần chưa gõ', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Vũng Tàu'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Vũng Tàu');
    expect(find.byType(SearchHitRow), findsWidgets);
    await tester.tap(find.byTooltip('Xoá chữ đang tìm'));
    await tester.pumpAndSettle();
    expect(find.text('Đi đâu, ăn gì?'), findsOneWidget);
    expect(find.byTooltip('Xoá chữ đang tìm'), findsNothing);
  });

  testWidgets('Thẻ theo export, nhóm theo page spec; nhóm còn nữa ghi 3+; chạm tiêu đề nhóm thì sang thẻ của loại', (tester) async {
    await _pump(tester, height: 4000);
    await _type(tester, 'da nang');
    final tabs = _tabs(tester);
    expect(tabs.first, 'Tất cả');
    expect([for (final t in tabs.skip(1)) t.split(' · ').first], ['Bài viết', 'Lịch trình', 'Địa điểm', 'Tour', 'Sự kiện']);
    final types = <SearchType>{for (final r in tester.widgetList<SearchHitRow>(find.byType(SearchHitRow))) r.hit.type};
    expect(types.toList(), [SearchType.place, SearchType.tripPost, SearchType.post, SearchType.tour, SearchType.event]);
    expect(tabs, contains('Bài viết · 3+'));
    await tester.tap(find.text('Bài viết · 3+').last);
    await tester.pumpAndSettle();
    expect(_tab('Bài viết · 6'), findsOneWidget);
    expect(_rows(tester), hasLength(6));
    expect(find.text('Đã hiện hết kết quả'), findsOneWidget);
  });

  testWidgets('TC-T125-7: gõ mà không mở kết quả thì không lưu', (tester) async {
    await _pump(tester);
    await _type(tester, 'da nang');
    await _openTab(tester, 'Bài viết · 3+');
    await tester.tap(find.byTooltip('Xoá chữ đang tìm'));
    await tester.pumpAndSettle();
    expect(find.text('Tìm gần đây'), findsNothing);
  });

  testWidgets('TC-T125-6 và 8: mở kết quả thì lưu; "Xoá hết" lỗi thì chip trở lại, xong thì mất khối', (tester) async {
    final repo = _Repo();
    await repo.saveRecent('Đà Nẵng');
    await _pump(tester, repo: repo);
    expect(find.text('Tìm mọi thứ cho chuyến đi'), findsNothing);
    await _type(tester, 'Da Nang');
    await tester.tap(find.byType(SearchHitRow).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Xoá chữ đang tìm'));
    await tester.pumpAndSettle();
    expect(find.text('Tìm gần đây'), findsOneWidget);
    expect(find.text('Da Nang'), findsOneWidget);
    // Chỉ còn chip gợi ý mang chữ có dấu.
    expect(find.text('Đà Nẵng'), findsOneWidget);

    repo.fail = const OfflineFailure();
    await tester.tap(find.text('Xoá hết'));
    await tester.pumpAndSettle();
    expect(find.text('Da Nang'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);

    repo.fail = null;
    await tester.tap(find.text('Xoá hết'));
    await tester.pumpAndSettle();
    expect(find.text('Tìm gần đây'), findsNothing);
    expect(find.text('Tìm mọi thứ cho chuyến đi'), findsOneWidget);
  });

  testWidgets('TC-T125-9: không thấy kết quả', (tester) async {
    await _pump(tester);
    await _type(tester, 'zzzz');
    expect(find.text('Không thấy kết quả cho “zzzz”'), findsOneWidget);
    expect(find.text('Thử tên thành phố, tên quán hoặc tên người.'), findsOneWidget);
    expect(find.byType(TabBar), findsNothing);
    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(find.text('Hội An'), findsOneWidget);
    expect(find.text('Vũng Tàu'), findsOneWidget);
    expect(find.text('Cà phê'), findsNothing);
    await tester.tap(find.text('Đóng góp địa điểm'));
    expect(_navigator.calls, ['contribution']);
  });

  testWidgets('TC-T125-10: theo dõi ngay trên dòng; lỗi thì trả lại và báo', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    await _type(tester, 'quoc huy');
    await _openTab(tester, 'Người dùng · 1');
    expect(find.bySemanticsLabel('Theo dõi Quốc Huy'), findsOneWidget);
    await tester.tap(find.text('Theo dõi'));
    await tester.pumpAndSettle();
    expect(find.text('Đang theo dõi'), findsOneWidget);
    expect(find.bySemanticsLabel('Đang theo dõi Quốc Huy'), findsOneWidget);
    expect(_navigator.calls, isEmpty);

    await tester.tap(find.text('Đang theo dõi'));
    await tester.pumpAndSettle();
    _community.failWith = const NetworkFailure();
    await tester.tap(find.text('Theo dõi'));
    await tester.pumpAndSettle();
    expect(find.text('Theo dõi'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('TC-T125-22: máy chủ báo đang theo dõi thì nút hiện "Đang theo dõi" ngay', (tester) async {
    final repo = _Repo()
      ..only = const [
        SearchHit(
          type: SearchType.person,
          id: 'u-1',
          title: 'Hà',
          author: AuthorRef(accountId: 'u-1', displayName: 'Hà', isFollowing: true),
        ),
      ];
    await _pump(tester, repo: repo);
    await _type(tester, 'ha');
    expect(find.text('Đang theo dõi'), findsOneWidget);
  });

  testWidgets('Dòng của chính mình không có nút Theo dõi, chạm mở Trang cá nhân', (tester) async {
    await _pump(tester);
    await _type(tester, 'ban');
    await _openTab(tester, 'Người dùng · 1');
    expect(find.text('Theo dõi'), findsNothing);
    await tester.tap(find.byType(SearchHitRow));
    expect(_navigator.calls, ['me']);
  });

  testWidgets('TC-T125-11: chặn ở màn đang mở phía trên, quay lại thì màn đã tải lại', (tester) async {
    final container = await _pump(tester);
    await _type(tester, 'minh anh');
    expect(find.text('Minh Anh'), findsWidgets);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold())));
    await tester.pumpAndSettle();
    await container.read(communityInteractionsProvider.notifier).setBlocked('u-minh-anh', true);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.text('Minh Anh'), findsNothing);
    expect(find.byType(SearchHitRow), findsNothing);
    await _type(tester, 'da nang');
    await _openTab(tester, 'Bài viết · 3+');
    expect(_rows(tester), allOf(contains('p1'), isNot(contains('p2')), isNot(contains('p5'))));
    await _openTab(tester, 'Lịch trình · 1');
    expect(_rows(tester), ['t2']);
  });

  testWidgets('TC-T125-12 và 13: cuộn tới cuối; trang hai lỗi thì giữ dòng cũ, Thử lại, rồi hết', (tester) async {
    final repo = _Repo()
      ..only = [for (var i = 0; i < 20; i++) SearchHit(type: SearchType.place, id: 'x$i', title: 'Nơi $i')]
      ..failNextPage = const NetworkFailure();
    final container = await _pump(tester, repo: repo);
    await _type(tester, 'noi');
    await _openTab(tester, 'Địa điểm · 3+');
    expect(_tab('Địa điểm · 20'), findsOneWidget);
    final list = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.text('Thử lại'), 400, scrollable: list);
    await tester.pumpAndSettle();
    List<SearchHit> hits() => container.read(searchControllerProvider).list!.requireValue.hits;
    expect(hits(), hasLength(15));
    expect(find.text('Đã hiện hết kết quả'), findsNothing);
    repo.failNextPage = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Đã hiện hết kết quả'), 400, scrollable: list);
    expect({for (final h in hits()) h.id}, hasLength(20));
    expect(find.text('Nơi 19'), findsOneWidget);
  });

  testWidgets('TC-T125-14: khung xương, mất mạng, lỗi máy chủ, Thử lại; chữ đang gõ còn nguyên', (tester) async {
    final repo = _Repo()..hold = Completer<void>();
    await _pump(tester, repo: repo);
    await tester.enterText(find.byType(TextField), 'da nang');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('searchSkeleton')), findsOneWidget);

    repo.fail = const OfflineFailure();
    repo.hold!.complete();
    repo.hold = null;
    await tester.pumpAndSettle();
    expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);

    repo.fail = const ServerFailure();
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsNothing);
    expect(find.text('Thử lại'), findsOneWidget);

    repo.fail = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchHitRow), findsWidgets);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'da nang');
  });

  testWidgets('Máy chủ báo lời tìm không hợp lệ thì hiện câu của máy chủ', (tester) async {
    final repo = _Repo()
      ..fail = const ApiFailure(
        code: 'SEARCH_QUERY_INVALID',
        messageVi: 'Bạn nhập ít nhất 2 ký tự để tìm nhé.',
      );
    await _pump(tester, repo: repo);
    await _type(tester, 'da nang');
    expect(find.text('Bạn nhập ít nhất 2 ký tự để tìm nhé.'), findsOneWidget);
  });

  testWidgets('TC-T125-15: mỗi loại mở đúng màn', (tester) async {
    const paths = {
      SearchType.person: 'person:id',
      SearchType.post: 'checkin:id',
      SearchType.tripPost: 'trip:id',
      SearchType.place: 'place:Tên',
      SearchType.lodging: 'place:Tên',
      SearchType.tour: 'tour:id',
      SearchType.event: 'event:id',
    };
    final repo = _Repo();
    await _pump(tester, repo: repo);
    for (final MapEntry(key: type, value: path) in paths.entries) {
      repo.only = [
        SearchHit(
          type: type,
          id: 'id',
          title: 'Tên',
          author: type == SearchType.person ? const AuthorRef(accountId: 'id', displayName: 'Tên') : null,
        ),
      ];
      await _type(tester, 'ten ${type.name}');
      await tester.tap(find.descendant(of: find.byType(SearchHitRow), matching: find.text('Tên')));
      expect(_navigator.calls.last, path);
    }
  });

  testWidgets('TC-T125-23: người đã chặn mình không có trong kết quả', (tester) async {
    await _pump(tester, repo: _Repo(blockedMeIds: {'u-quoc-huy'}));
    await _type(tester, 'quoc huy');
    expect(find.byType(SearchHitRow), findsNothing);
    await _type(tester, 'da nang');
    await _openTab(tester, 'Bài viết · 3+');
    expect(_rows(tester), allOf(contains('p2'), isNot(contains('p1')), isNot(contains('p6'))));
  });

  testWidgets('TC-T125-24: trên 99 thì ghi 99+', (tester) async {
    final repo = _Repo()
      ..only = [for (var i = 0; i < 20; i++) SearchHit(type: SearchType.tour, id: 'x$i', title: 'Tour $i')]
      ..total = 120;
    await _pump(tester, repo: repo);
    await _type(tester, 'tour');
    await _openTab(tester, 'Tour · 3+');
    expect(_tab('Tour · 99+'), findsOneWidget);
  });

  testWidgets('Đổi thẻ thì thẻ đang chọn nằm giữa hàng và đọc là tab đang chọn', (tester) async {
    await _pump(tester, width: 360);
    await _type(tester, 'da nang');
    await _openTab(tester, 'Địa điểm · 3+');
    expect(tester.getCenter(_tab('Địa điểm · 5')).dx, closeTo(180, 24));
    final bar = tester.widget<TabBar>(find.byType(TabBar));
    expect(bar.controller!.index, 3);
  });

  testWidgets('TC-T125-19: hết phiên thì ô tìm và kết quả trống', (tester) async {
    final container = await _pump(tester);
    await _type(tester, 'da nang');
    container.invalidate(communitySessionProvider);
    await tester.pumpAndSettle();
    expect(find.byType(SearchHitRow), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });

  for (final brightness in Brightness.values) {
    testWidgets('TC-T125-18: chữ 130%, rộng 360, ${brightness.name} không tràn, vùng chạm đủ 48', (tester) async {
      AppColors.apply(brightness);
      addTearDown(() => AppColors.apply(Brightness.light));
      final semantics = tester.ensureSemantics();
      await _pump(tester, width: 360, height: 640, textScale: 1.3, brightness: brightness);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      for (final q in ['zzzz', 'quoc huy', 'da nang']) {
        await _type(tester, q);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      }
      await _type(tester, 'quoc huy');
      await _openTab(tester, 'Người dùng · 1');
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tester.tap(find.text('Theo dõi'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }
}
