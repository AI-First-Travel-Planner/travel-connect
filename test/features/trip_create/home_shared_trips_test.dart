// RD-01 mục "Lịch trình mọi người đã đi" (Sang chốt 31/12): đọc GET /community/feed?tab=for_you.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show avatarOverride, displayNameOverride;
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import '../../support/fake_community_navigator.dart';
import '../../support/profile_scope.dart' show legacyTripOverride;

final _vi = lookupAppLocalizations(const Locale('vi'));

SharedTripPost _post(String id, {bool isMine = false, List<String> places = const ['Đà Lạt']}) => SharedTripPost(
      SharedTripSummary(
        id: id,
        author: AuthorRef(accountId: 'a-$id', displayName: 'Người $id'),
        destinationNames: places,
        dayCount: 3,
        activityCount: 7,
        isMine: isMine,
        publishedAt: DateTime.utc(2026, 12, 1),
      ),
    );

class _Feed extends MockCommunityRepository {
  _Feed(this.posts) : super(latency: Duration.zero);

  List<FeedPost> posts;
  Failure? failure;
  Completer<void>? gate;
  final calls = <(FeedTab, int)>[];

  @override
  Future<Result<CommunityPage<FeedPost>>> fetchFeed(
    FeedTab tab, {
    String? destinationId,
    int limit = 20,
    int offset = 0,
  }) async {
    calls.add((tab, limit));
    await gate?.future;
    final error = failure;
    return error != null ? Err(error) : Ok(CommunityPage(items: posts, total: posts.length));
  }
}

Future<FakeCommunityNavigator> _pumpHome(WidgetTester tester, _Feed feed, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final navigator = FakeCommunityNavigator();
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        displayNameOverride,
        avatarOverride,
        legacyTripOverride,
        ...communityOverrides(feed, navigator),
      ],
      retry: (_, _) => null,
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const HomeScreen(),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return navigator;
}

Future<void> _scrollToEnd(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pump(const Duration(milliseconds: 500));
  }
}

void main() {
  final title = _vi.homeSharedTrips;

  testWidgets('hiện thẻ: điểm đến, số ngày, số điểm dừng, người đăng; bỏ chuyến của mình', (tester) async {
    final feed = _Feed([
      _post('1', places: ['Đà Lạt', 'Nha Trang']),
      _post('2', isMine: true, places: ['Huế']),
    ]);
    await _pumpHome(tester, feed);
    await _scrollToEnd(tester);

    expect(find.text(title), findsOneWidget);
    expect(find.text('Đà Lạt, Nha Trang'), findsOneWidget);
    expect(find.text('${_vi.postCardDays(3)} · ${_vi.postCardStops(7)}'), findsOneWidget);
    expect(find.text('Người 1'), findsOneWidget);
    expect(find.text('Người 2'), findsNothing);
    expect(find.text(_vi.sharedTripUse), findsOneWidget);
    expect(feed.calls, [(FeedTab.forYou, 10)]);
  });

  testWidgets('chạm thẻ mở RD-10; "Dùng lịch này" mở RD-10 kèm bước dùng lịch', (tester) async {
    final navigator = await _pumpHome(tester, _Feed([_post('1')]));
    await _scrollToEnd(tester);

    await tester.tap(find.text('Người 1'));
    await tester.tap(find.text(_vi.sharedTripUse));

    expect(navigator.calls, ['trip:1', 'use:1']);
  });

  testWidgets('không có chuyến của người khác thì ẩn cả mục', (tester) async {
    await _pumpHome(tester, _Feed([_post('1', isMine: true)]));
    await _scrollToEnd(tester);

    expect(find.text(title), findsNothing);
  });

  testWidgets('đang tải thì hiện tiêu đề và khung chờ, chưa có thẻ', (tester) async {
    final feed = _Feed([_post('1')])..gate = Completer<void>();
    await _pumpHome(tester, feed);
    await _scrollToEnd(tester);

    expect(find.text(title), findsOneWidget);
    expect(find.text(_vi.sharedTripUse), findsNothing);

    feed.gate!.complete();
    await tester.pump();
    await _scrollToEnd(tester);
    expect(find.text(_vi.sharedTripUse), findsOneWidget);
  });

  for (final (name, failure, message) in [
    ('lỗi máy chủ', const ServerFailure() as Failure, null),
    ('mất mạng', const OfflineFailure() as Failure, _vi.stateOfflineMessage),
  ]) {
    testWidgets('$name: báo ở mục, bấm Thử lại thì tải lại', (tester) async {
      final feed = _Feed([_post('1')])..failure = failure;
      await _pumpHome(tester, feed);
      await _scrollToEnd(tester);
      if (message != null) expect(find.text(message), findsOneWidget);

      feed.failure = null;
      await tester.tap(find.text(_vi.stateRetry));
      await tester.pump();
      await _scrollToEnd(tester);

      expect(find.text(_vi.sharedTripUse), findsOneWidget);
    });
  }

  testWidgets('chữ 130% không vỡ bố cục', (tester) async {
    await _pumpHome(tester, _Feed([_post('1', places: ['Thành phố Hồ Chí Minh', 'Vũng Tàu'])]), textScale: 1.3);
    await _scrollToEnd(tester);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.widgetWithText(OutlinedButton, _vi.sharedTripUse)).height, greaterThanOrEqualTo(48));
  });
}
