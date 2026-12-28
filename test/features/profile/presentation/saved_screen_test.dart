// TASK-148 · TC-T148-6 đến 14, 22 (thẻ Địa điểm), 23, 24 và AC-T148-1, 2, 5, 7: màn Đã lưu RD-36m, 36n.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/saved/state/saved_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/profile/presentation/saved_screen.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_saved_repository.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

Future<FakeCommunityNavigator> _pump(WidgetTester tester, FakeSavedRepository repo,
    {double scale = 1, bool settle = true}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = const Size(400, 1600) * 3;
  addTearDown(tester.view.reset);
  final navigator = FakeCommunityNavigator();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      savedRepositoryProvider.overrideWithValue(repo),
      ...communityOverrides(MockCommunityRepository(latency: Duration.zero), navigator),
    ],
    retry: (_, _) => null,
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: const SavedScreen(),
    ),
  ));
  // Đang tải có hiệu ứng chạy mãi: chỉ dựng một khung.
  settle ? await tester.pumpAndSettle() : await tester.pump();
  return navigator;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder get _filledBookmark => find.byIcon(AppIcons.bookmarkSimpleFill);

void main() {
  group('thẻ Địa điểm', () {
    testWidgets('TC-T148-6 · AC-T148-1 · hai nơi, nơi thiếu địa chỉ ghi "chưa xác định", thẻ có số', (tester) async {
      final repo = FakeSavedRepository(places: [
        savedPlace('p1', name: 'Bãi biển Mỹ Khê', note: 'Ngắm bình minh', savedAt: DateTime.utc(2026, 12, 2)),
        savedPlace('p2', name: 'Chợ Hàn', address: null, type: 'dining', savedAt: DateTime.utc(2026, 12, 9)),
      ]);
      await _pump(tester, repo);

      expect(find.text('${L10n.savedPlaces} 2'), findsOneWidget);
      expect(find.text('Bãi biển Mỹ Khê'), findsOneWidget);
      expect(find.text('Võ Nguyên Giáp, Đà Nẵng'), findsOneWidget);
      expect(find.text('Ngắm bình minh'), findsOneWidget);
      expect(find.text('Chợ Hàn'), findsOneWidget);
      expect(find.text(L10n.meSavedAddressUnknown), findsOneWidget);
      // Lưu gần nhất trước.
      expect(tester.getTopLeft(find.text('Chợ Hàn')).dy, lessThan(tester.getTopLeft(find.text('Bãi biển Mỹ Khê')).dy));
      expect(_filledBookmark, findsNWidgets(2));
    });

    testWidgets('TC-T148-7 · máy chủ trả rỗng: "Chưa lưu nơi nào", nút "Mở Khám phá"', (tester) async {
      await _pump(tester, FakeSavedRepository());

      expect(find.text(L10n.savedEmptyPlace), findsOneWidget);
      expect(find.text(L10n.savedOpenExplore), findsOneWidget);
      expect(find.text(L10n.savedPlaces), findsOneWidget);
    });

    testWidgets('TC-T148-8 · lỗi máy chủ, Thử lại, lần sau hiện danh sách', (tester) async {
      final repo = FakeSavedRepository(places: [savedPlace('p1')])..placesFailure = const ServerFailure();
      await _pump(tester, repo);

      expect(find.byType(StateView), findsOneWidget);
      await _tap(tester, find.text(_vi.stateRetry));

      expect(find.text('Bãi biển Mỹ Khê'), findsOneWidget);
      expect(repo.calls.where((c) => c.startsWith('places:')), ['places:0', 'places:0']);
    });

    testWidgets('đang tải: StateView chờ, chưa có dòng; máy chủ trả xong thì hiện danh sách', (tester) async {
      final repo = FakeSavedRepository(places: [savedPlace('p1')])..placesGate = Completer<void>();
      await _pump(tester, repo, settle: false);

      expect(find.byType(StateView), findsOneWidget);
      expect(find.text('Bãi biển Mỹ Khê'), findsNothing);

      repo.placesGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(StateView), findsNothing);
      expect(find.text('Bãi biển Mỹ Khê'), findsOneWidget);
    });

    testWidgets('TC-T148-9 · mất mạng: StateView mất mạng có Thử lại', (tester) async {
      final repo = FakeSavedRepository()..placesFailure = const OfflineFailure();
      await _pump(tester, repo);

      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text(_vi.stateRetry), findsOneWidget);
    });

    testWidgets('chạm dòng mở RD-06 của nơi đó', (tester) async {
      final navigator = await _pump(tester, FakeSavedRepository(places: [savedPlace('p1')]));

      await _tap(tester, find.text('Bãi biển Mỹ Khê'));

      expect(navigator.placeIds, ['p1']);
    });

    testWidgets('TC-T148-10 · AC-T148-2 · bỏ lưu nơi có ghi chú "A", Hoàn tác gửi lại "A"', (tester) async {
      final repo = FakeSavedRepository(places: [savedPlace('p1', note: 'A')]);
      await _pump(tester, repo);

      await _tap(tester, _filledBookmark);
      expect(find.text('Bãi biển Mỹ Khê'), findsNothing);
      expect(find.text(_vi.savedRemoved), findsOneWidget);

      await _tap(tester, find.text(_vi.communityUndo));

      expect(repo.calls.where((c) => !c.startsWith('places:') && !c.startsWith('trips:')), ['delete:p1', 'put:p1:A']);
      expect(find.text('Bãi biển Mỹ Khê'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('TC-T148-11 · bỏ lưu lỗi mạng: dòng trở lại, báo lỗi', (tester) async {
      final repo = FakeSavedRepository(places: [savedPlace('p1')])..removeFailure = const NetworkFailure();
      await _pump(tester, repo);

      await _tap(tester, _filledBookmark);

      expect(find.text('Bãi biển Mỹ Khê'), findsOneWidget);
      expect(find.text(_vi.communityActionFailed), findsOneWidget);
    });

    testWidgets('review N1 · Hoàn tác đang gửi: dấu trang của dòng đó khoá tới khi xong', (tester) async {
      final repo = FakeSavedRepository(places: [savedPlace('p1', note: 'A')]);
      await _pump(tester, repo);
      await _tap(tester, _filledBookmark);
      repo.gate = Completer<void>();

      await _tap(tester, find.text(_vi.communityUndo));
      AppIconButton button() => tester.widget<AppIconButton>(find.widgetWithIcon(AppIconButton, AppIcons.bookmarkSimpleFill));
      expect(button().onPressed, isNull);

      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(button().onPressed, isNotNull);
    });

    testWidgets('TC-T148-22 · cỡ chữ 130%: thẻ Địa điểm không tràn', (tester) async {
      await _pump(
        tester,
        FakeSavedRepository(places: [
          savedPlace('p1',
              name: 'Bảo tàng Điêu khắc Chăm Đà Nẵng và khu trưng bày ngoài trời',
              note: 'Đi buổi sáng, mua vé ở cổng phụ, gửi xe bên hông bảo tàng cho tiện'),
        ]),
        scale: 1.3,
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('thẻ Lịch trình', () {
    testWidgets('TC-T148-12 · AC-T148-5 · ô có điểm đến, người đăng; chạm mở RD-10', (tester) async {
      final repo = FakeSavedRepository(trips: [savedTrip('t1', destinations: ['Hội An', 'Đà Nẵng'], author: 'Thu Hà')]);
      final navigator = await _pump(tester, repo);

      await _tap(tester, find.text('${L10n.savedPlans} 1'));
      expect(find.text('Hội An, Đà Nẵng'), findsOneWidget);
      expect(find.text('Thu Hà'), findsOneWidget);

      await _tap(tester, find.text('Hội An, Đà Nẵng'));
      expect(navigator.calls, ['trip:t1']);
    });

    testWidgets('TC-T148-13 · bỏ lưu một chuyến qua toggleSave: ô mất, báo "Đã bỏ lưu"; Hoàn tác đưa lại', (tester) async {
      final repo = FakeSavedRepository(trips: [savedTrip('t1'), savedTrip('t2', destinations: ['Huế'])]);
      await _pump(tester, repo);
      await _tap(tester, find.text('${L10n.savedPlans} 2'));

      await _tap(tester, _filledBookmark.first);

      final container = ProviderScope.containerOf(tester.element(find.byType(SavedScreen)));
      expect(container.read(communityInteractionsProvider).saves['t1'], isFalse);
      expect(find.text('Hội An'), findsNothing);
      expect(find.text('${L10n.savedPlans} 1'), findsOneWidget);
      expect(find.text(_vi.savedRemoved), findsOneWidget);

      await _tap(tester, find.text(_vi.communityUndo));
      expect(container.read(communityInteractionsProvider).saves['t1'], isTrue);
      expect(find.text('Hội An'), findsOneWidget);
    });

    testWidgets('review N3 · cỡ chữ 130%: lưới Lịch trình không tràn', (tester) async {
      final repo = FakeSavedRepository(trips: [
        savedTrip('t1', destinations: ['Thành phố Hồ Chí Minh', 'Bà Rịa - Vũng Tàu', 'Phan Thiết'], author: 'Nguyễn Thị Thu Hà Phương'),
        savedTrip('t2'),
      ], tripTotal: 2);
      await _pump(tester, repo, scale: 1.3);

      await _tap(tester, find.text('${L10n.savedPlans} 2'));

      expect(tester.takeException(), isNull);
    });

    testWidgets('TC-T148-23 · máy chủ trả rỗng: "Chưa lưu lịch trình nào", nút "Mở Khám phá"', (tester) async {
      await _pump(tester, FakeSavedRepository());

      await _tap(tester, find.text(L10n.savedPlans));

      expect(find.text(L10n.savedEmptyPlan), findsOneWidget);
      expect(find.text(L10n.savedOpenExplore), findsOneWidget);
    });

    testWidgets('đang tải: StateView chờ, chưa có ô; máy chủ trả xong thì hiện lưới', (tester) async {
      final repo = FakeSavedRepository(trips: [savedTrip('t1')])..tripsGate = Completer<void>();
      await _pump(tester, repo, settle: false);

      await tester.tap(find.text(L10n.savedPlans));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(StateView), findsOneWidget);
      expect(find.text('Hội An'), findsNothing);

      repo.tripsGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(StateView), findsNothing);
      expect(find.text('Hội An'), findsOneWidget);
    });

    testWidgets('lỗi trang đầu: StateView lỗi có Thử lại', (tester) async {
      final repo = FakeSavedRepository(trips: [savedTrip('t1')])..tripsFailure = const ServerFailure();
      await _pump(tester, repo);

      await _tap(tester, find.text(L10n.savedPlans));
      expect(find.byType(StateView), findsOneWidget);
      await _tap(tester, find.text(_vi.stateRetry));

      expect(find.text('Hội An'), findsOneWidget);
    });

    testWidgets('TC-T148-24 · trang 2 lỗi mạng: giữ 20 ô, "Thử lại" cuối lưới; lần sau đủ 25', (tester) async {
      final repo = FakeSavedRepository(trips: [for (var i = 0; i < 25; i++) savedTrip('t$i', destinations: ['Nơi $i'])]);
      await _pump(tester, repo);
      await _tap(tester, find.text('${L10n.savedPlans} 25'));
      repo.tripsFailure = const OfflineFailure();

      await tester.scrollUntilVisible(find.text(_vi.stateRetry), 300, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      expect(find.text('Nơi 19'), findsOneWidget);
      expect(find.text('Nơi 20'), findsNothing);

      await _tap(tester, find.text(_vi.stateRetry));
      await tester.scrollUntilVisible(find.text('Nơi 24'), 300, scrollable: find.byType(Scrollable).last);

      expect(find.text('Nơi 24'), findsOneWidget);
      expect(repo.calls.where((c) => c.startsWith('trips:')), ['trips:0', 'trips:20', 'trips:20']);
    });
  });

  testWidgets('TC-T148-14 · AC-T148-7 · Bài viết, Sự kiện luôn rỗng, không gọi máy chủ', (tester) async {
    final repo = FakeSavedRepository(places: [savedPlace('p1')], trips: [savedTrip('t1')]);
    await _pump(tester, repo);
    final before = [...repo.calls];

    await _tap(tester, find.text(L10n.savedPosts));
    expect(find.text(L10n.savedEmptyPost), findsOneWidget);
    await _tap(tester, find.text(L10n.savedEvents));
    expect(find.text(L10n.savedEmptyEvent), findsOneWidget);

    expect(repo.calls, before);
  });
}
