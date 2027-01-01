// TASK-113 · TC-T113-9: `openMyTrip` mở lịch của đúng chuyến vừa chép, không mở danh sách chuyến.
// TASK-179 · TC-T179-16: từ tấm Chia sẻ sang bài, từ mã bài sang tấm Chia sẻ và màn Sửa bài đăng.
// TASK-236 · TC-T236-11: từ RD-10 bài của mình chạm hai lần liền chỉ mở một màn, đúng chuyến.
// TASK-221 · TC-T221-15, 22: nút Bản đồ, Video ở RD-10 mở màn thật, chỉ đọc route chuyến chia sẻ.

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_itinerary_source.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/data/remote_shared_trip_repository.dart';
import 'package:travel_connect/core/shared/community/data/shared_trip_api.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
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
import 'package:travel_connect/features/map/data/remote_trip_map_photos_repository.dart';
import 'package:travel_connect/features/map/data/remote_trip_map_repository.dart';
import 'package:travel_connect/features/map/data/trip_map_api.dart';
import 'package:travel_connect/features/map/data/trip_map_repository_provider.dart';
import 'package:travel_connect/features/map/presentation/trip_map_screen.dart';
import 'package:travel_connect/features/map/state/trip_map_photos_controller.dart';
import 'package:travel_connect/features/share/domain/my_trip_shares.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';
import 'package:travel_connect/features/share/presentation/publish_post_screen.dart';
import 'package:travel_connect/features/share/presentation/share_trip_sheet.dart';
import 'package:travel_connect/features/share/state/my_trip_shares_provider.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';
import 'package:travel_connect/features/shared_trip/presentation/shared_trip_screen.dart';
import 'package:travel_connect/features/trip_collab/presentation/join_trip_screen.dart';
import 'package:travel_connect/features/trip_collab/presentation/trip_members_screen.dart';
import 'package:travel_connect/features/trip_create/domain/trip_detail.dart';
import 'package:travel_connect/features/trip_create/domain/trip_edit_repository.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/trip_edit_controller.dart';
import 'package:travel_connect/features/trip_recap/data/remote_recap_repository.dart';
import 'package:travel_connect/features/trip_recap/presentation/recap_screen.dart';
import 'package:travel_connect/features/trip_recap/state/recap_controller.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import '../features/chat/chat_thread_harness.dart';
import '../support/fake_trip_expense_repository.dart';
import '../support/fake_trip_members_repository.dart';
import '../support/recording_app_map.dart';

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
  _Trips([this.status = ScheduleStatus.saved]);

  final ScheduleStatus status;

  @override
  Future<Result<TripSummary>> fetchTrip(String tripId) async => Ok(_summary(tripId, status));
}

/// `t1` là bài của mình, để RD-10 có nút mở lịch trình.
class _MyPost extends MockCommunityRepository {
  _MyPost() : super(latency: Duration.zero);

  @override
  Future<Result<SharedTripDetail>> fetchSharedTrip(String sharedTripId) async =>
      switch (await super.fetchSharedTrip(sharedTripId)) {
        Ok(:final value) => Ok(SharedTripDetail(
          summary: SharedTripSummary(
            id: value.summary.id,
            author: value.summary.author,
            destinationNames: value.summary.destinationNames,
            dayCount: value.summary.dayCount,
            activityCount: value.summary.activityCount,
            isMine: true,
            publishedAt: value.summary.publishedAt,
          ),
          days: value.days,
        )),
        Err(:final failure) => Err(failure),
      };
}

/// Chỉ cần màn thông tin chuyến dựng xong.
class _EditOffline extends Fake implements TripEditRepository {
  @override
  Future<Result<TripDetail>> fetch(String tripId) async => const Err(OfflineFailure());
}

TripSummary _summary(String id, [ScheduleStatus status = ScheduleStatus.saved]) => TripSummary(
  id: id,
  title: 'Biển Đà Nẵng',
  scheduleStatus: status,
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

/// Máy chủ giả: trả một chuyến có hai nơi có vị trí, ghi lại mọi đường dẫn được gọi.
class _Server implements HttpClientAdapter {
  _Server({required this.isMine});

  final bool isMine;
  final paths = <String>[];

  int get tripReads => paths.where((p) => p == '/api/app/v1/community/shared-trips/t1').length;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? body, Future<void>? cancel) async {
    paths.add(options.uri.path);
    final trip = options.uri.path == '/api/app/v1/community/shared-trips/t1';
    return ResponseBody.fromString(
      jsonEncode(
        trip
            ? {'success': true, 'data': _sharedTripJson(isMine)}
            : {'success': false, 'error': {'code': 'COMMON_NOT_FOUND', 'messageVi': 'Không tìm thấy.'}},
      ),
      trip ? 200 : 404,
      headers: {Headers.contentTypeHeader: ['application/json']},
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> _sharedTripJson(bool isMine) => {
  'id': 't1',
  'author': {'accountId': 'a1', 'displayName': 'Minh Anh', 'username': 'minhanh', 'isFollowing': false},
  'isMine': isMine,
  'destinations': [
    {'id': 'd1', 'name': 'Đà Nẵng'},
  ],
  'dayCount': 1,
  'activityCount': 2,
  'stopCountsByType': <Object>[],
  'likeCount': 0,
  'commentCount': 0,
  'isLiked': false,
  'isSaved': false,
  'publishedAt': '2026-12-18T01:00:00Z',
  'updatedAt': '2026-12-18T01:00:00Z',
  'itinerary': {
    'days': [
      {
        'date': null,
        'destinationId': 'd1',
        'activities': [
          for (final (i, name) in ['Bán đảo Sơn Trà', 'Chợ Hàn'].indexed)
            {
              'startTime': '0${8 + i}:00',
              'endTime': '0${8 + i}:30',
              'place': {
                'id': 'p$i',
                'name': name,
                'type': 'attraction',
                'coordinates': {'lat': 16.07 + i / 100, 'lng': 108.22},
              },
            },
        ],
      },
    ],
  },
};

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

    Future<void> open(
      WidgetTester tester, {
      bool enabled = true,
      MockCommunityRepository? posts,
      ScheduleStatus status = ScheduleStatus.saved,
      List<Override> overrides = const [],
    }) async {
      tester.view.physicalSize = const Size(1200, 2600);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final community = posts ?? MockCommunityRepository(latency: Duration.zero);
      final appState = AppState();
      addTearDown(appState.dispose);
      await tester.pumpWidget(ProviderScope(
        retry: (_, _) => null,
        overrides: [
          ...overrides,
          localItinerarySourceProvider.overrideWithValue(AppItinerarySource.of(appState)),
          feedRepositoryProvider.overrideWithValue(community),
          peopleRepositoryProvider.overrideWithValue(community),
          commentRepositoryProvider.overrideWithValue(community),
          safetyRepositoryProvider.overrideWithValue(community),
          sharedTripRepositoryProvider.overrideWithValue(community),
          communityNavigatorProvider.overrideWithValue(navigator),
          myTripSharesRepositoryProvider.overrideWithValue(_Shares()),
          tripManageRepositoryProvider.overrideWith((ref, _) => _Trips(status)),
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

    for (final (name, status, target) in <(String, ScheduleStatus, Type)>[
      ('Mở lịch trình, chuyến có lịch', ScheduleStatus.saved, ItineraryScreen),
      ('Mở lịch trình, chuyến không còn lịch', ScheduleStatus.none, TripInfoScreen),
      ('nút chia sẻ', ScheduleStatus.saved, ShareTripSheet),
    ]) {
      testWidgets('TC-T236-11: RD-10 bài của mình, chạm hai lần liền "$name" chỉ mở một màn', (tester) async {
        final itineraries = _LoadsOffline();
        await open(tester, posts: _MyPost(), status: status, overrides: [
          itineraryRepositoryProvider.overrideWithValue(itineraries),
          tripExpenseRepositoryProvider.overrideWithValue(FakeTripExpenseRepository()),
          tripMembersRepositoryProvider.overrideWithValue(FakeTripMembersRepository()),
          tripEditRepositoryProvider.overrideWith((ref) => _EditOffline()),
        ]);
        unawaited(navigator.openSharedTrip(host, 't1'));
        await tester.pumpAndSettle();

        final button = target == ShareTripSheet ? find.byIcon(AppIcons.shareNetwork) : find.text('Mở lịch trình');
        if (target != ShareTripSheet) {
          await Scrollable.ensureVisible(tester.element(button), alignment: 0.5);
          await tester.pumpAndSettle();
        }
        await tester.tap(button);
        await tester.tap(button, warnIfMissed: false);
        await tester.pumpAndSettle();

        final opened = find.byType(target, skipOffstage: false);
        expect(opened, findsOneWidget);
        expect(find.byType(TripsScreen), findsNothing);
        switch (tester.widget(opened)) {
          case ItineraryScreen(:final serverTripId):
            expect(serverTripId, 'trip-9');
            expect(itineraries.loaded, ['trip-9']);
          case TripInfoScreen(:final tripId):
            expect(tripId, 'trip-9');
          case ShareTripSheet(:final trip):
            expect(trip.id, 'trip-9');
        }

        Navigator.of(tester.element(opened)).pop();
        await tester.pumpAndSettle();
        expect(find.byType(target, skipOffstage: false), findsNothing);
        expect(find.byType(SharedTripScreen), findsOneWidget);
      });
    }

    for (final enabled in [true, false]) {
      testWidgets('hỏi cho sửa bài khi cờ ${enabled ? 'bật' : 'tắt'}', (tester) async {
        await open(tester, enabled: enabled);
        expect(navigator.canEditSharedTrip(host), enabled);
      });
    }
  });

  for (final isMine in [false, true]) {
    testWidgets('TC-T221-15, 22 · ${isMine ? 'bài của mình' : 'bài của người khác'}: Bản đồ, Video mở màn thật, '
        'mỗi lần đọc chuyến một lượt, không có Xuất video', (tester) async {
      tester.view.physicalSize = const Size(1200, 2600);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final server = _Server(isMine: isMine);
      final client = ApiClient(
        baseUrl: 'https://api.example.com',
        tokens: const StaticAccessTokenSource('t'),
        adapter: server,
      );
      addTearDown(client.close);
      final community = MockCommunityRepository(latency: Duration.zero);
      final appState = AppState();
      addTearDown(appState.dispose);
      final map = RecordingAppMap();
      await tester.pumpWidget(ProviderScope(
        retry: (_, _) => null,
        overrides: [
          feedRepositoryProvider.overrideWithValue(community),
          peopleRepositoryProvider.overrideWithValue(community),
          commentRepositoryProvider.overrideWithValue(community),
          safetyRepositoryProvider.overrideWithValue(community),
          sharedTripRepositoryProvider.overrideWithValue(RemoteSharedTripRepository(trips: SharedTripApi(client))),
          communityNavigatorProvider.overrideWithValue(const AppCommunityNavigator()),
          shareLevelsEnabledProvider.overrideWithValue(true),
          tripMapRepositoryProvider.overrideWithValue(RemoteTripMapRepository(api: TripMapApi(client))),
          tripMapPhotosRepositoryProvider.overrideWithValue(RemoteTripMapPhotosRepository(api: TripMapApi(client))),
          recapRepositoryProvider.overrideWithValue(RemoteRecapRepository(client)),
          ...map.overrides,
        ],
        child: AppScope(
          state: appState,
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('vi'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const SharedTripScreen(sharedTripId: 't1'),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      final before = server.tripReads;

      await tester.tap(find.text('Bản đồ'));
      await tester.pumpAndSettle();
      expect(find.byType(TripMapScreen), findsOneWidget);
      expect([for (final p in map.args!.pins) p.title], ['Bán đảo Sơn Trà', 'Chợ Hàn']);
      expect(server.tripReads, before + 1);

      Navigator.of(tester.element(find.byType(TripMapScreen))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Video'));
      await tester.pumpAndSettle();
      map.styleLoaded();
      await tester.pump();
      expect(find.byType(SharedRecapScreen), findsOneWidget);
      expect(find.bySemanticsLabel('Tạm dừng'), findsOneWidget);
      expect(find.text('Xuất video'), findsNothing);
      expect(server.tripReads, before + 2);

      expect(server.paths.where((p) => p.contains('/routing/') || p.contains('/itinerary/')), isEmpty);
    });
  }
}
