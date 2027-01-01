import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/core/shared/activity_extras/state/activity_extras_provider.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_extras_lookup.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_options_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_options_controller.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/domain/trip_detail.dart';
import 'package:travel_connect/features/trip_create/domain/trip_edit_repository.dart';
import 'package:travel_connect/features/trip_create/state/trip_edit_controller.dart';

import '../../support/fake_community_navigator.dart';

const _tripId = '01900000-0000-7000-8000-0000000b0001';

Map<String, dynamic> _trip({
  String id = _tripId,
  String name = 'Huế',
  bool saved = true,
  String updated = '2026-12-27T10:00:00Z',
  bool past = false,
}) => {
  'id': id,
  'destinations': [
    {'destinationId': 'd-1', 'name': name, 'order': 1},
  ],
  'startDate': past ? '2000-01-01' : '2100-01-01',
  'endDate': past ? '2000-01-03' : '2100-01-03',
  'calendarDays': 3,
  'budgetVnd': 3000000,
  'hasItinerary': saved,
  'itineraryMismatch': false,
  'planning': null,
  'updatedAt': updated,
};

/// Chuyến đi sớm hơn mọi chuyến khác nên chiếm thẻ ghim, để ca kiểm dòng thường còn dòng mà kiểm.
Map<String, dynamic> _pinned() => _trip(id: 'pinned', name: 'Đà Nẵng')
  ..['startDate'] = '2099-01-01'
  ..['endDate'] = '2099-01-03';

class _Backend implements HttpClientAdapter {
  List<Map<String, dynamic>> rows = [_trip()];
  int reads = 0;
  int status = 200;
  bool offline = false;
  Completer<void>? gate;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    reads++;
    await gate?.future;
    if (offline) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    expect(options.method, 'GET');
    expect(options.path, '/api/app/v1/trip/trips');
    return ResponseBody.fromString(
      jsonEncode(
        status == 200
            ? {
                'success': true,
                'data': rows,
                'pagination': {'limit': 50, 'offset': 0, 'total': rows.length},
              }
            : {
                'success': false,
                'error': {
                  'code': 'COMMON_INTERNAL_ERROR',
                  'messageVi': 'Lỗi máy chủ.',
                },
              },
      ),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

final _option = PlanOption(
  name: 'Phương án 1',
  summary: '',
  estimatedCost: 3000000,
  who: '1 người',
  days: [PlanDay(date: DateTime(2100, 1, 1), stops: [])],
  overBudget: false,
  missing: [],
  serverId: 'option-1',
  jobId: 'job-1',
  rank: 1,
);

class _Options implements PlanOptionsRepository {
  _Options(this.backend);
  final _Backend backend;
  int selections = 0;
  @override
  Future<Result<List<PlanOption>>> list(String jobId) async => Ok([_option]);
  @override
  Future<Result<void>> select({
    required String tripId,
    required String jobId,
    required String optionId,
    required String idempotencyKey,
  }) async {
    selections++;
    expect(tripId, _tripId);
    backend.rows = [_pinned(), _trip()];
    return const Ok(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Itineraries implements ItineraryRepository {
  final loads = <String>[];
  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loads.add(tripId);
    return Ok(
      Itinerary(
        tripId: tripId,
        version: 1,
        days: [
          ItineraryDay(
            date: DateTime(2100, 1, 1),
            dayIndex: 1,
            destinationId: 'd-1',
            activities: [],
            legs: [],
          ),
        ],
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Rig {
  final state = AppState();
  final backend = _Backend();
  final itineraries = _Itineraries();
  final navigator = GlobalKey<NavigatorState>();
  late final options = _Options(backend);
  late final client = ApiClient(
    baseUrl: 'https://test.invalid',
    tokens: const StaticAccessTokenSource(null),
    adapter: backend,
  );

  PlanningJob job() {
    final draft = TripDraft(
      destinations: const [Destination(id: 'd-1', name: 'Huế', province: '')],
      start: DateTime(2100, 1, 1),
      end: DateTime(2100, 1, 3),
      budget: 3000000,
    );
    return PlanningJob(
        draft: draft,
        trip: state.previewTrip(draft),
        serverTripId: _tripId,
        jobId: 'job-1',
      )
      ..done = true
      ..optionCount = 1;
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1500, 3900);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    addTearDown(client.close);
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
          tripManageRepositoryProvider.overrideWith(
            (ref, source) =>
                RemoteTripManageRepository(api: TripManageApi(client)),
          ),
          planOptionsRepositoryProvider.overrideWithValue(options),
          itineraryRepositoryProvider.overrideWithValue(itineraries),
          activityExtrasLookupProvider.overrideWithValue(ItineraryExtrasLookup(itineraries)),
          tripEditRepositoryProvider.overrideWithValue(_TripEdits()),
          // Mục "Lịch trình mọi người đã đi" có dữ liệu, để lỗi ở đây chỉ là của danh sách chuyến.
          ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
        ],
        retry: (_, _) => null,
        child: AppScope(
          state: state,
          child: MaterialApp(
            navigatorKey: navigator,
            theme: AppTheme.light(),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeScreen(),
          ),
        ),
      ),
    );
    await settle(tester);
  }
}

class _TripEdits implements TripEditRepository {
  @override
  Future<Result<TripDetail>> fetch(String id) async =>
      const Err(OfflineFailure());
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  test('BUG-028: chọn A giữ kết quả B vừa xong trong khi đang xem phương án A', () {
    final rig = _Rig();
    final first = rig.job();
    final draft = TripDraft(destinations: const [Destination(name: 'Hội An', province: '')],
      start: DateTime(2100, 2, 1), end: DateTime(2100, 2, 2), budget: 3000000);
    final second = PlanningJob(draft: draft, trip: rig.state.previewTrip(draft),
      serverTripId: 'other-trip', jobId: 'other-job')..done = true;
    rig.state.results = first;
    rig.state.beginPlanning(second);
    rig.state.finishPlanning(second);
    rig.state.savePlan(first.trip, _option);
    expect(rig.state.results, same(second));
    rig.state.dispose();
  });

  testWidgets(
    'BUG-028: bộ nhớ chuyến rỗng vẫn hiện chuyến backend khi mở Trang chủ',
    (tester) async {
      final rig = _Rig();
      rig.backend.rows = [_pinned(), _trip()];
      await rig.open(tester);
      expect(rig.state.trips, isEmpty);
      expect(rig.backend.reads, 1);
      expect(find.text('Huế, 3 ngày'), findsOneWidget);
      expect(find.text(L10n.homeTripSaved), findsOneWidget);
      expect(find.byTooltip(L10n.homeSeeTrips), findsOneWidget);
    },
  );

  testWidgets(
    'BUG-028: chọn phương án thật, mở lịch rồi quay về vẫn thấy thẻ đã lưu đúng một lần',
    (tester) async {
      final rig = _Rig();
      rig.backend.rows = [_trip(saved: false)];
      final job = rig.job();
      rig.state.results = job;
      await rig.open(tester);
      expect(
        find.text('Huế, 3 ngày'),
        findsNothing,
        reason: 'dòng chờ trong phiên thay thẻ cùng UUID',
      );
      rig.navigator.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => OptionsScreen(job: job)),
      );
      await settle(tester);
      await tester.tap(find.text(L10n.optionsChoose).first);
      await settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text(L10n.optionsChoose),
        ),
      );
      await settle(tester);
      expect(rig.options.selections, 1);
      expect(find.byType(ItineraryScreen), findsOneWidget);
      expect(rig.itineraries.loads, [_tripId, _tripId], reason: 'một lần trước hộp hỏi lại, một lần khi mở RD-63');
      final readsBeforeReturn = rig.backend.reads;
      rig.navigator.currentState!.pop();
      await settle(tester);
      expect(rig.state.trips, isEmpty);
      expect(rig.state.results, isNull);
      expect(find.text('Huế, 3 ngày'), findsOneWidget);
      expect(find.text(L10n.homeTripSaved), findsOneWidget);
      expect(rig.backend.reads, greaterThanOrEqualTo(2));
      expect(rig.backend.reads, greaterThan(readsBeforeReturn), reason: 'đọc lại lúc trở về, không chỉ lúc chọn xong');
    },
  );

  testWidgets(
    'BUG-028: chạm thẻ đã lưu mở lịch bằng UUID backend, trở về thì đọc lại danh sách',
    (tester) async {
      final rig = _Rig();
      await rig.open(tester);
      await tester.tap(find.text('Huế, 3 ngày'));
      await settle(tester);
      expect(
        tester
            .widget<ItineraryScreen>(find.byType(ItineraryScreen))
            .serverTripId,
        _tripId,
      );
      expect(rig.itineraries.loads, [_tripId]);
      rig.backend.rows = [_trip(name: 'Hội An')];
      rig.navigator.currentState!.pop();
      await settle(tester);
      expect(find.text('Hội An, 3 ngày'), findsOneWidget);
      expect(find.text('Huế, 3 ngày'), findsNothing);
    },
  );

  testWidgets('BUG-028: đóng app, bộ nhớ mới vẫn nạp được chuyến đã lưu', (
    tester,
  ) async {
    final first = _Rig();
    await first.open(tester);
    expect(find.text('Huế, 3 ngày'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    final reopened = _Rig();
    reopened.backend.rows = first.backend.rows;
    await reopened.open(tester);
    expect(reopened.state.trips, isEmpty);
    expect(reopened.state.results, isNull);
    expect(reopened.backend.reads, 1);
    expect(find.text('Huế, 3 ngày'), findsOneWidget);
  });

  testWidgets(
    'BUG-028: chuyến chưa có lịch mở thông tin theo UUID, không mở lịch cục bộ',
    (tester) async {
      final rig = _Rig();
      rig.backend.rows = [_trip(saved: false)];
      await rig.open(tester);
      await tester.tap(find.text('Huế, 3 ngày'));
      await settle(tester);
      expect(
        tester.widget<TripInfoScreen>(find.byType(TripInfoScreen)).tripId,
        _tripId,
      );
      expect(rig.itineraries.loads, isEmpty);
    },
  );

  testWidgets(
    'BUG-028: giữ lượt chuyến khác khi chuyến đã lưu hiện từ backend',
    (tester) async {
      final rig = _Rig();
      final draft = TripDraft(
        destinations: const [Destination(name: 'Hội An', province: '')],
        start: DateTime(2100, 2, 1),
        end: DateTime(2100, 2, 2),
        budget: 3000000,
      );
      rig.state.running = PlanningJob(
        draft: draft,
        trip: rig.state.previewTrip(draft),
        serverTripId: 'other-trip',
        jobId: 'other-job',
      );
      await rig.open(tester);
      expect(find.text('Huế, 3 ngày'), findsOneWidget);
      // Thẻ ý tưởng cũng có chữ "Hội An": tìm trong dòng chờ AI.
      final row = find.ancestor(of: find.text(L10n.tripWaitingAi), matching: find.byType(InkWell));
      expect(find.text(L10n.tripWaitingAi), findsOneWidget);
      expect(find.descendant(of: row, matching: find.text('Hội An')), findsOneWidget);
    },
  );

  testWidgets(
    'BUG-028: chỉ hai chuyến mới nhất chưa đi xong, không theo thứ tự nhóm RD-11',
    (tester) async {
      final rig = _Rig();
      rig.backend.rows = [
        _trip(id: 'a', name: 'Cũ', saved: false, updated: '2026-12-20T00:00:00Z'),
        _trip(
          id: 'past',
          name: 'Đã đi',
          updated: '2026-12-27T23:00:00Z',
          past: true,
        ),
        _trip(id: 'b', name: 'Mới nhất', saved: false, updated: '2026-12-27T12:00:00Z'),
        _trip(id: 'c', name: 'Kế tiếp', saved: false, updated: '2026-12-26T00:00:00Z'),
      ];
      await rig.open(tester);
      expect(find.text('Mới nhất, 3 ngày'), findsOneWidget);
      expect(find.text('Kế tiếp, 3 ngày'), findsOneWidget);
      expect(find.text('Cũ, 3 ngày'), findsNothing);
      expect(find.text('Đã đi, 3 ngày'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Mới nhất, 3 ngày')).dy,
        lessThan(tester.getTopLeft(find.text('Kế tiếp, 3 ngày')).dy),
      );
    },
  );

  testWidgets('BUG-028: thứ tự mới nhất so theo thời điểm kể cả ISO có phần giây lẻ', (tester) async {
    final rig = _Rig();
    rig.backend.rows = [
      _trip(id: 'a', name: 'Giây nguyên', saved: false, updated: '2026-12-27T10:00:00Z'),
      _trip(id: 'b', name: 'Nửa giây', saved: false, updated: '2026-12-27T10:00:00.500Z'),
      _trip(id: 'c', name: 'Một phần tư giây', saved: false, updated: '2026-12-27T10:00:00.250Z'),
    ];
    await rig.open(tester);
    expect(find.text('Nửa giây, 3 ngày'), findsOneWidget);
    expect(find.text('Một phần tư giây, 3 ngày'), findsOneWidget);
    expect(find.text('Giây nguyên, 3 ngày'), findsNothing);
  });

  for (final status in ['running', 'succeeded']) {
    testWidgets('BUG-028: $status của lượt mới vẫn mở lịch đã lưu nếu không có job trong phiên', (tester) async {
      final rig = _Rig();
      rig.backend.rows.first['planning'] = {
        'jobId': 'job-new', 'jobStatus': status, 'optionsPending': status == 'succeeded',
      };
      await rig.open(tester);
      await tester.tap(find.text('Huế, 3 ngày'));
      await settle(tester);
      expect(find.byType(ItineraryScreen), findsOneWidget);
      expect(rig.itineraries.loads, [_tripId]);
    });
  }

  testWidgets('BUG-028: dữ liệu rỗng ẩn khối chuyến sau khi tải', (
    tester,
  ) async {
    final rig = _Rig();
    rig.backend.rows = [];
    await rig.open(tester);
    expect(rig.backend.reads, 1);
    expect(find.text(L10n.homeMyTrips), findsNothing);
  });

  testWidgets(
    'BUG-028: đang tải chỉ khối chuyến hiện skeleton, giữ câu đang gõ',
    (tester) async {
      final rig = _Rig();
      rig.backend.gate = Completer<void>();
      await rig.open(tester);
      await tester.enterText(find.byType(TextField).first, 'Giữ câu của tôi');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(Skeleton), findsOneWidget);
      rig.backend.gate!.complete();
      await settle(tester);
      expect(find.text('Huế, 3 ngày'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        'Giữ câu của tôi',
      );
    },
  );

  for (final offline in [false, true]) {
    testWidgets(
      'BUG-028: ${offline ? "mất mạng" : "500"} có Thử lại, không mất câu đang gõ',
      (tester) async {
        final rig = _Rig();
        rig.backend.status = 500;
        rig.backend.offline = offline;
        await rig.open(tester);
        await tester.enterText(find.byType(TextField).first, 'Giữ câu của tôi');
        final l = AppLocalizations.of(tester.element(find.byType(HomeScreen)))!;
        expect(
          find.text(offline ? l.stateOfflineMessage : l.stateErrorMessage),
          findsOneWidget,
        );
        rig.backend.status = 200;
        rig.backend.offline = false;
        await tester.ensureVisible(find.text(l.stateRetry));
        await tester.tap(find.text(l.stateRetry));
        await settle(tester);
        expect(find.text('Huế, 3 ngày'), findsOneWidget);
        expect(
          tester
              .widget<TextField>(find.byType(TextField).first)
              .controller!
              .text,
          'Giữ câu của tôi',
        );
        expect(rig.backend.reads, 2);
      },
    );
  }

  // Review BUG-028 mục 2: đọc lại khi danh sách đang rỗng không làm tiêu đề hiện ra rồi mất.
  testWidgets('BUG-028: trở về Trang chủ khi chưa có chuyến, lúc đọc lại không hiện tiêu đề khối chuyến', (tester) async {
    final rig = _Rig();
    rig.backend.rows = [];
    await rig.open(tester);
    expect(find.text(L10n.homeMyTrips), findsNothing);

    rig.navigator.currentState!.push(MaterialPageRoute<void>(builder: (_) => const SizedBox()));
    await settle(tester);
    rig.backend.gate = Completer<void>();
    rig.navigator.currentState!.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(rig.backend.reads, 2);
    expect(find.text(L10n.homeMyTrips), findsNothing);

    rig.backend.gate!.complete();
    await settle(tester);
    expect(find.text(L10n.homeMyTrips), findsNothing);
  });

  // Review BUG-028 mục 3 (AC 6): thiếu tên điểm đến và số ngày thì hiện "chưa xác định", không bịa số ngày.
  testWidgets('BUG-028: dòng thiếu điểm đến và số ngày hiện chưa xác định, không hiện số ngày', (tester) async {
    final rig = _Rig();
    rig.backend.rows = [
      _pinned(),
      _trip()
        ..['destinations'] = <Map<String, dynamic>>[]
        ..['calendarDays'] = null,
    ];
    await rig.open(tester);
    final l = AppLocalizations.of(tester.element(find.byType(HomeScreen)))!;
    expect(find.text(l.notDetermined), findsOneWidget);
    expect(find.textContaining('${l.notDetermined},'), findsNothing);
    expect(find.text(L10n.homeTripSaved), findsOneWidget);
  });
}
