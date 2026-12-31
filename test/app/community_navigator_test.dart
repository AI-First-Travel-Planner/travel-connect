// TASK-113 · TC-T113-9: `openMyTrip` mở lịch của đúng chuyến vừa chép, không mở danh sách chuyến.
// TASK-179 · TC-T179-16: từ tấm Chia sẻ sang bài, từ mã bài sang tấm Chia sẻ và màn Sửa bài đăng.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_itinerary_source.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/shared/trip_members/state/trip_members_providers.dart';
import 'package:travel_connect/features/chat/presentation/chat_thread_screen.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/share/domain/my_trip_shares.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';
import 'package:travel_connect/features/share/presentation/publish_post_screen.dart';
import 'package:travel_connect/features/share/presentation/share_trip_sheet.dart';
import 'package:travel_connect/features/share/state/my_trip_shares_provider.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';
import 'package:travel_connect/features/shared_trip/presentation/shared_trip_screen.dart';
import 'package:travel_connect/features/trip_collab/presentation/join_trip_screen.dart';
import 'package:travel_connect/features/trip_collab/presentation/trip_members_screen.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import '../features/chat/chat_thread_harness.dart';
import '../support/fake_trip_expense_repository.dart';
import '../support/fake_trip_members_repository.dart';

/// Chỉ cần biết màn lịch xin chuyến nào; mất mạng là đủ để màn dựng xong.
class _LoadsOffline implements ItineraryRepository {
  final loaded = <String>[];

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loaded.add(tripId);
    return const Err(OfflineFailure());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Shares extends Fake implements MyTripSharesRepository {
  @override
  Future<Result<String?>> findTripId(String sharedTripId) async => Ok(sharedTripId == 't1' ? 'trip-9' : null);
}

class _Trips extends Fake implements TripManageRepository {
  @override
  Future<Result<TripSummary>> fetchTrip(String tripId) async => Ok(_summary(tripId));
}

TripSummary _summary(String id) => TripSummary(
  id: id,
  title: 'Biển Đà Nẵng',
  scheduleStatus: ScheduleStatus.saved,
  myRole: TripRole.owner,
  membership: const TripMembership(status: MembershipStatus.active),
);

class _Share extends Fake implements TripShareRepository {
  @override
  Future<Result<TripShare>> fetch(String tripId) async => Ok(TripShare(
    tripId: tripId,
    sharedTripId: 't1',
    level: ShareLevel.public,
    showDates: false,
    showCost: false,
  ));
}

void main() {
  testWidgets('TC-T113-9: openMyTrip(context, "trip-9") đẩy ItineraryScreen có serverTripId == "trip-9"', (tester) async {
    final repo = _LoadsOffline();
    final appState = AppState();
    await tester.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: [
        itineraryRepositoryProvider.overrideWithValue(repo),
        tripExpenseRepositoryProvider.overrideWithValue(FakeTripExpenseRepository()),
        localItinerarySourceProvider.overrideWithValue(AppItinerarySource.of(appState)),
      ],
      child: AppScope(
        state: appState,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => const AppCommunityNavigator().openMyTrip(context, 'trip-9'),
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();

    expect(tester.widget<ItineraryScreen>(find.byType(ItineraryScreen)).serverTripId, 'trip-9');
    expect(find.byType(TripsScreen), findsNothing);
    expect(repo.loaded, ['trip-9']);
  });

  testWidgets('TASK-037 · mở RD-13, màn nhập mã và nhóm chat của đúng chuyến; bản chưa gắn trò chuyện thì không mời',
      (tester) async {
    const navigator = AppCommunityNavigator();
    late BuildContext host;
    Future<void> pump({required bool chat}) async {
      await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        retry: (_, _) => null,
        overrides: [
          tripMembersRepositoryProvider.overrideWithValue(FakeTripMembersRepository()),
          if (chat) ...threadOverrides(FakeThreadRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) {
              host = context;
              return const Scaffold(body: Text('gốc'));
            },
          ),
        ),
      ));
    }

    await pump(chat: false);
    expect(navigator.canOpenTripChat(host), isFalse);
    unawaited(navigator.openTripMembers(host, 'trip-9', title: 'Biển Đà Nẵng'));
    await tester.pumpAndSettle();
    final members = tester.widget<TripMembersScreen>(find.byType(TripMembersScreen));
    expect((members.tripId, members.title), ('trip-9', 'Biển Đà Nẵng'));
    Navigator.of(host).popUntil((route) => route.isFirst);
    await tester.pumpAndSettle();
    unawaited(navigator.openJoinTrip(host));
    await tester.pumpAndSettle();
    expect(find.byType(JoinTripScreen), findsOneWidget);

    await pump(chat: true);
    expect(navigator.canOpenTripChat(host), isTrue);
    unawaited(navigator.openTripChat(host, 'trip-9'));
    await tester.pumpAndSettle();
    expect(tester.widget<ChatThreadScreen>(find.byType(ChatThreadScreen)).tripId, 'trip-9');
  });

  group('TC-T179-16 · bài của mình', () {
    const navigator = AppCommunityNavigator();
    late BuildContext host;

    Future<void> open(WidgetTester tester, {bool enabled = true}) async {
      tester.view.physicalSize = const Size(1200, 2600);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final community = MockCommunityRepository(latency: Duration.zero);
      final appState = AppState();
      addTearDown(appState.dispose);
      await tester.pumpWidget(ProviderScope(
        retry: (_, _) => null,
        overrides: [
          feedRepositoryProvider.overrideWithValue(community),
          peopleRepositoryProvider.overrideWithValue(community),
          commentRepositoryProvider.overrideWithValue(community),
          safetyRepositoryProvider.overrideWithValue(community),
          sharedTripRepositoryProvider.overrideWithValue(community),
          communityNavigatorProvider.overrideWithValue(navigator),
          myTripSharesRepositoryProvider.overrideWithValue(_Shares()),
          tripManageRepositoryProvider.overrideWith((ref, _) => _Trips()),
          tripShareRepositoryProvider.overrideWithValue(_Share()),
          shareLevelsEnabledProvider.overrideWithValue(enabled),
        ],
        child: AppScope(
          state: appState,
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('vi'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  host = context;
                  return const Text('gốc');
                },
              ),
            ),
          ),
        ),
      ));
    }

    testWidgets('từ tấm Chia sẻ mở "Xem bài đăng" ra RD-10 đúng bài, quay lại thấy lại tấm', (tester) async {
      await open(tester);
      unawaited(showShareTripSheet(host, _summary('trip-9')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xem bài đăng'));
      await tester.pumpAndSettle();

      expect(tester.widget<SharedTripScreen>(find.byType(SharedTripScreen)).sharedTripId, 't1');
      Navigator.of(tester.element(find.byType(SharedTripScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(SharedTripScreen), findsNothing);
      expect(find.text('Ai xem được chuyến đi này?'), findsOneWidget);
    });

    testWidgets('"Dùng lịch này" ở Trang chủ ra RD-10 kèm tấm dùng lịch, mở thường thì không', (tester) async {
      await open(tester);
      for (final use in [true, false]) {
        unawaited(navigator.openSharedTrip(host, 't1', use: use));
        await tester.pumpAndSettle();
        final screen = tester.widget<SharedTripScreen>(find.byType(SharedTripScreen));
        expect(screen.openUse, use);
        Navigator.of(host).popUntil((route) => route.isFirst);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('"Ai xem được" theo mã bài ra tấm Chia sẻ của đúng chuyến', (tester) async {
      await open(tester);
      unawaited(navigator.openSharedTripAudience(host, 't1'));
      await tester.pumpAndSettle();

      expect(tester.widget<ShareTripSheet>(find.byType(ShareTripSheet)).trip.id, 'trip-9');
    });

    testWidgets('"Sửa bài đăng" theo mã bài ra màn sửa của đúng chuyến', (tester) async {
      await open(tester);
      unawaited(navigator.openSharedTripEditor(host, 't1'));
      await tester.pumpAndSettle();

      expect(tester.widget<PublishPostScreen>(find.byType(PublishPostScreen)).trip.id, 'trip-9');
    });

    for (final enabled in [true, false]) {
      testWidgets('hỏi cho sửa bài khi cờ ${enabled ? 'bật' : 'tắt'}', (tester) async {
        await open(tester, enabled: enabled);
        expect(navigator.canEditSharedTrip(host), enabled);
      });
    }
  });
}
