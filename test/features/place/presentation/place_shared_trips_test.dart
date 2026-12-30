// TASK-185 · TC-T185-6 → 12, 17 → 23: dòng "Có trong {n} lịch trình" và tấm Lịch trình công khai ở RD-06.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/shared_post_revision.dart';
import 'package:travel_connect/core/shared/saved/state/saved_controller.dart';
import 'package:travel_connect/features/place/presentation/place_detail_screen.dart';
import 'package:travel_connect/features/place/state/place_detail_controller.dart';
import 'package:travel_connect/features/place/state/place_review_controller.dart';
import 'package:travel_connect/features/place/state/place_shared_trips_controller.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_place_repository.dart';
import '../../../support/fake_place_review_repository.dart';
import '../../../support/fake_place_shared_trip_repository.dart';
import '../../../support/fake_saved_repository.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _title = 'Lịch trình công khai';
const _hint = 'Chỉ hiện các lịch trình được chia sẻ công khai.';
String _line(int n) => 'Có trong $n lịch trình';

Future<FakeCommunityNavigator> _pump(
  WidgetTester tester,
  FakePlaceSharedTripRepository trips, {
  FakePlaceRepository? places,
  double scale = 1,
  Size size = const Size(400, 1600),
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final navigator = FakeCommunityNavigator();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        placeRepositoryProvider.overrideWithValue(places ?? FakePlaceRepository()),
        placeReviewRepositoryProvider.overrideWithValue(FakePlaceReviewRepository()),
        placeSharedTripRepositoryProvider.overrideWithValue(trips),
        placeUtcNowProvider.overrideWithValue(() => DateTime.utc(2027, 1, 4, 3)),
        savedRepositoryProvider.overrideWithValue(FakeSavedRepository()),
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
        home: const PlaceDetailScreen(placeId: 'p1', initialName: 'Chùa Cầu'),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return navigator;
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(PlaceDetailScreen, skipOffstage: false)));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder get _list => find.descendant(of: find.byType(BottomSheet), matching: find.byType(Scrollable));

/// Phần khác của trang vẫn hiện.
void _expectRestOfPage() {
  expect(find.text('Chùa Cầu'), findsOneWidget);
  expect(find.text(_vi.placeDetailOpeningHours), findsOneWidget);
}

void main() {
  group('dòng ở đầu trang', () {
    testWidgets('TC-T185-6 · AC-T185-1 · có 2 lịch trình', (tester) async {
      await _pump(tester, FakePlaceSharedTripRepository(sharedTrips(2)));

      expect(find.text(_line(2)), findsOneWidget);
      expect(tester.getTopLeft(find.text(_line(2))).dy, greaterThan(tester.getTopLeft(find.text('Điểm đến')).dy));
      final node = tester.getSemantics(find.bySemanticsLabel(_line(2)));
      expect(node.rect.height, greaterThanOrEqualTo(48));
      expect(node.flagsCollection.isButton, isTrue);
      final style = tester.widget<Text>(find.text(_line(2))).style!;
      expect(style.color, AppColors.primary);
      expect(style.decoration, TextDecoration.underline);
    });

    testWidgets('TC-T185-7 · AC-T185-2 · không có lịch trình nào: ẩn', (tester) async {
      await _pump(tester, FakePlaceSharedTripRepository());
      expect(find.textContaining('Có trong'), findsNothing);
      _expectRestOfPage();
    });

    testWidgets('TC-T185-7 · AC-T185-2 · đọc lỗi: ẩn', (tester) async {
      await _pump(tester, FakePlaceSharedTripRepository()..onFetch = (_, _) async => const Err(NetworkFailure()));
      expect(find.textContaining('Có trong'), findsNothing);
      _expectRestOfPage();
    });

    testWidgets('TC-T185-7 · đang tải: ẩn', (tester) async {
      final pending = Completer<Result<CommunityPage<SharedTripSummary>>>();
      await _pump(tester, FakePlaceSharedTripRepository()..onFetch = (_, _) => pending.future);
      expect(find.textContaining('Có trong'), findsNothing);
      _expectRestOfPage();
    });

    testWidgets('TC-T185-20 · AC-T185-8 · Thử lại của trang đọc lại cả danh sách này', (tester) async {
      final trips = FakePlaceSharedTripRepository(sharedTrips(2))
        ..onFetch = (_, _) async => const Err(OfflineFailure());
      final places = FakePlaceRepository()..detailFailure = const OfflineFailure();
      await _pump(tester, trips, places: places);
      expect(find.textContaining('Có trong'), findsNothing);

      trips.onFetch = null;
      places.detailFailure = null;
      await _tap(tester, find.text(_vi.stateRetry));

      expect(find.text(_line(2)), findsOneWidget);
      expect(trips.offsets, [0, 0]);
    });
  });

  group('tấm Lịch trình công khai', () {
    testWidgets('TC-T185-8, 9 · AC-T185-3 · nội dung tấm, dùng lại trang đầu', (tester) async {
      final trips = FakePlaceSharedTripRepository([sharedTrip('t1'), sharedTrip('t2', destinations: ['Huế'], isMine: true)]);
      await _pump(tester, trips);
      await _tap(tester, find.text(_line(2)));

      expect(find.text(_title), findsOneWidget);
      expect(find.text(_hint), findsOneWidget);
      expect(find.text('Đà Nẵng, Hội An'), findsOneWidget);
      expect(find.text('Minh Anh · 3 ngày'), findsOneWidget);
      expect(find.text('Huế'), findsOneWidget);
      expect(find.text('Chuyến của bạn'), findsOneWidget);
      expect(find.descendant(of: find.byType(BottomSheet), matching: find.byIcon(AppIcons.path)), findsNWidgets(2));
      expect(find.descendant(of: find.byType(BottomSheet), matching: find.byIcon(AppIcons.caretRight)), findsNWidgets(2));
      expect(trips.offsets, [0]);

      await _tap(tester, find.byIcon(AppIcons.x));
      expect(find.text(_title), findsNothing);
    });

    testWidgets('TC-T185-21 · chuyến không có điểm đến: "chưa xác định"', (tester) async {
      await _pump(tester, FakePlaceSharedTripRepository([sharedTrip('t1', destinations: const [])]));
      await _tap(tester, find.text(_line(1)));
      expect(find.text('chưa xác định'), findsOneWidget);
    });

    testWidgets('TC-T185-10 · AC-T185-4 · chạm một chuyến: đóng tấm, mở RD-10', (tester) async {
      final navigator = await _pump(tester, FakePlaceSharedTripRepository(sharedTrips(2)));
      await _tap(tester, find.text(_line(2)));
      await _tap(tester, find.text('Người 1 · 3 ngày'));

      expect(find.text(_title), findsNothing);
      expect(navigator.calls, ['trip:t1']);
    });

    testWidgets('TC-T185-17 · AC-T185-7 · mở tấm chưa cuộn thì chưa tải; cuộn tới cuối tải đúng một lần', (tester) async {
      final trips = FakePlaceSharedTripRepository(sharedTrips(25));
      await _pump(tester, trips, size: const Size(400, 800));
      await _tap(tester, find.text(_line(25)));
      expect(trips.offsets, [0]);

      await tester.drag(_list, const Offset(0, -3000));
      await tester.pumpAndSettle();
      await tester.drag(_list, const Offset(0, -3000));
      await tester.pumpAndSettle();

      expect(trips.offsets, [0, 20]);
      expect(find.text('Người 24 · 3 ngày'), findsOneWidget);
    });

    testWidgets('TC-T185-22 · danh sách không lấp đầy tấm: tự tải trang sau đúng một lần', (tester) async {
      final trips = FakePlaceSharedTripRepository(sharedTrips(25));
      await _pump(tester, trips, size: const Size(400, 2400));
      await _tap(tester, find.text(_line(25)));

      expect(trips.offsets, [0, 20]);
      expect(find.byIcon(AppIcons.path, skipOffstage: true), findsWidgets);
      expect(find.text('Người 24 · 3 ngày'), findsOneWidget);
    });

    testWidgets('§6 luật 5 · trang sau toàn chuyến trùng mà chưa lấp đầy: vẫn tải tiếp', (tester) async {
      final trips = FakePlaceSharedTripRepository()
        // Trả lời ngay trong cùng khung hình: vòng xoay chưa kịp vẽ, số đo cuộn không đổi.
        ..onFetch = (offset, _) async => Ok(CommunityPage(
          items: offset == 40 ? [sharedTrip('cuoi', author: 'Cuối')] : sharedTrips(20),
          total: 41,
        ));
      await _pump(tester, trips, size: const Size(400, 2400));
      await _tap(tester, find.text(_line(41)));

      expect(trips.offsets, [0, 20, 40]);
      expect(find.text('Cuối · 3 ngày'), findsOneWidget);
    });

    testWidgets('TC-T185-11 · AC-T185-5, 9 · trang sau mất mạng: giữ dòng, cuộn không gọi lại, Thử lại mới gọi', (
      tester,
    ) async {
      final trips = FakePlaceSharedTripRepository(sharedTrips(25));
      await _pump(tester, trips, size: const Size(400, 800));
      await _tap(tester, find.text(_line(25)));
      trips.onFetch = (_, _) async => const Err(OfflineFailure());
      for (final dy in [-3000.0, -3000.0, 600.0, -3000.0]) {
        await tester.drag(_list, Offset(0, dy));
        await tester.pumpAndSettle();
      }

      expect(trips.offsets, [0, 20]);
      expect(find.text('Người 19 · 3 ngày'), findsOneWidget);
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);

      trips.onFetch = null;
      await tester.ensureVisible(find.text(_vi.stateRetry));
      await tester.pumpAndSettle();
      expect(trips.offsets, [0, 20]);
      await _tap(tester, find.text(_vi.stateRetry));
      await tester.drag(_list, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(trips.offsets, [0, 20, 20]);
      expect(find.text('Người 24 · 3 ngày'), findsOneWidget);
    });

    testWidgets('TC-T185-12 · chữ 130%, bốn điểm đến: không tràn, dòng cao ít nhất 48dp', (tester) async {
      final trips = FakePlaceSharedTripRepository([
        sharedTrip('t1', destinations: ['Thành phố Hồ Chí Minh', 'Đà Nẵng', 'Hội An', 'Phong Nha Kẻ Bàng'], author: 'Nguyễn Hoàng Minh Anh'),
      ]);
      await _pump(tester, trips, scale: 1.3, size: const Size(320, 1600));
      await _tap(tester, find.text(_line(1)));

      expect(tester.takeException(), isNull);
      final row = find.ancestor(of: find.textContaining('Phong Nha'), matching: find.byType(InkWell));
      expect(tester.getSize(row.first).height, greaterThanOrEqualTo(48));
    });
  });

  group('đọc lại khi ẩn, chặn', () {
    testWidgets('TC-T185-18 · AC-T185-6 · ẩn bài ở màn khác rồi quay về; Hoàn tác ẩn', (tester) async {
      final trips = FakePlaceSharedTripRepository(sharedTrips(2));
      await _pump(tester, trips);
      final interactions = _container(tester).read(communityInteractionsProvider.notifier);
      // RD-10 che RD-06 lúc ẩn, như đường đi thật.
      final navigator = Navigator.of(tester.element(find.byType(PlaceDetailScreen)));
      unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('RD-10')))));
      await tester.pumpAndSettle();

      trips.trips = [sharedTrip('t1', author: 'Người 1')];
      await interactions.setPostHidden('t0', true);
      navigator.pop();
      await tester.pumpAndSettle();

      expect(trips.offsets, [0, 0]);
      expect(find.text(_line(1)), findsOneWidget);
      await _tap(tester, find.text(_line(1)));
      expect(find.text('Người 0 · 3 ngày'), findsNothing);
      expect(find.text('Người 1 · 3 ngày'), findsOneWidget);
      await _tap(tester, find.byIcon(AppIcons.x));

      trips.trips = sharedTrips(2);
      await interactions.setPostHidden('t0', false);
      await tester.pumpAndSettle();
      expect(find.text(_line(2)), findsOneWidget);
    });

    for (final offline in [false, true]) {
      testWidgets('TC-T185-19 · chặn người đăng, đọc lại ${offline ? 'lỗi mạng' : 'về rỗng'}: ẩn dòng', (tester) async {
        final trips = FakePlaceSharedTripRepository(sharedTrips(1));
        await _pump(tester, trips);
        trips.trips = const [];
        if (offline) trips.onFetch = (_, _) async => const Err(NetworkFailure());

        await _container(tester).read(communityInteractionsProvider.notifier).setBlocked('a-t0', true);
        await tester.pumpAndSettle();

        expect(trips.offsets, [0, 0]);
        expect(find.textContaining('Có trong'), findsNothing);
        _expectRestOfPage();
      });
    }

    testWidgets('TC-T185-23 · tấm đang mở, đọc lại về rỗng: vòng xoay rồi tự đóng', (tester) async {
      final trips = FakePlaceSharedTripRepository(sharedTrips(2));
      await _pump(tester, trips);
      await _tap(tester, find.text(_line(2)));
      final next = Completer<Result<CommunityPage<SharedTripSummary>>>();
      trips.onFetch = (_, _) => next.future;

      _container(tester).read(sharedPostRevisionProvider.notifier).bump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.descendant(of: find.byType(BottomSheet), matching: find.byType(CircularProgressIndicator)), findsOneWidget);
      expect(find.text(_line(2)), findsOneWidget, reason: 'đầu trang giữ số cũ');

      next.complete(const Ok(CommunityPage(items: [], total: 0)));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);
      expect(find.byType(PlaceDetailScreen), findsOneWidget);
      expect(find.textContaining('Có trong'), findsNothing);
    });

    testWidgets('TC-T185-23 · tấm đang mở, đọc lại mất mạng rồi Thử lại', (tester) async {
      final trips = FakePlaceSharedTripRepository(sharedTrips(2));
      await _pump(tester, trips);
      await _tap(tester, find.text(_line(2)));
      trips.onFetch = (_, _) async => const Err(OfflineFailure());
      _container(tester).read(sharedPostRevisionProvider.notifier).bump();
      await tester.pumpAndSettle();
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);

      trips.onFetch = null;
      await _tap(tester, find.text(_vi.stateRetry));
      expect(find.text('Người 0 · 3 ngày'), findsOneWidget);
      expect(find.text(_line(2)), findsOneWidget);
    });
  });
}
