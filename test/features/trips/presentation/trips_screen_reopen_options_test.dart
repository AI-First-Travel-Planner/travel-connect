// BUG-029 · AC-1, AC-2, AC-4, AC-5, AC-6 (AC-3 xem BUG-029.md: nhánh phiên không chạy với dòng lấy từ backend): chạm dòng chuyến còn phương án chờ chọn thì mở lại RD-62 từ máy chủ,
// không rơi về "Chưa có lịch trình" khi phiên không còn `AppState.results`.

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/activity_extras/domain/activity_extras_lookup.dart';
import 'package:travel_connect/core/shared/activity_extras/state/activity_extras_provider.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_options_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_options_controller.dart';
import 'package:travel_connect/features/trip_create/domain/trip_detail.dart';
import 'package:travel_connect/features/trip_create/domain/trip_edit_repository.dart';
import 'package:travel_connect/features/trip_create/state/trip_edit_controller.dart';
import 'package:travel_connect/features/trips/presentation/reopen_options_screen.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _jobId = '01900000-0000-7000-8000-0000000c0001';
const _hanoi = '01900000-0000-7000-8000-000000000001';

class _ListAdapter implements HttpClientAdapter {
  _ListAdapter(this.rows);
  final List<Map<String, dynamic>> rows;
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async =>
      ResponseBody.fromString(
        jsonEncode({
          'success': true,
          'data': rows,
          'pagination': {'limit': 50, 'offset': 0, 'total': rows.length},
        }),
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _row({required bool hasItinerary, Map<String, dynamic>? planning}) => {
  'id': _tripId,
  'destinations': [
    {'destinationId': _hanoi, 'name': 'Hà Nội', 'order': 1},
  ],
  'startDate': '2099-01-15',
  'endDate': '2099-01-16',
  'calendarDays': 2,
  'budgetVnd': 3000000,
  'hasItinerary': hasItinerary,
  'itineraryMismatch': false,
  'planning': planning,
  'updatedAt': '2026-12-26T09:01:23Z',
};

const _pending = {'jobId': _jobId, 'jobStatus': 'succeeded', 'optionsPending': true};

TripDetail _detail({required bool hasItinerary, TripPlanning? planning, TripRole? myRole}) => TripDetail(
  id: _tripId,
  version: 1,
  destinations: const [TripStop(destinationId: _hanoi, name: 'Hà Nội', order: 1)],
  startDate: DateTime(2099, 1, 15),
  endDate: DateTime(2099, 1, 16),
  budgetVnd: 3000000,
  travelerCount: 2,
  hasItinerary: hasItinerary,
  itineraryMismatch: false,
  planning: planning,
  myRole: myRole,
);

class _FakeDetail implements TripEditRepository {
  _FakeDetail(this.replies);
  final List<Result<TripDetail> Function()> replies;
  var fetches = 0;
  @override
  Future<Result<TripDetail>> fetch(String id) async =>
      replies[fetches++ < replies.length ? fetches - 1 : replies.length - 1]();
  @override
  Future<Result<TripDetail>> update(String id, TripPatch patch) => throw UnimplementedError();
}

class _FakeOptions implements PlanOptionsRepository {
  final listed = <String>[];
  final selects = <({String tripId, String jobId, String optionId})>[];
  @override
  Future<Result<List<PlanOption>>> list(String jobId) async {
    listed.add(jobId);
    return Ok([
      for (var rank = 1; rank <= 3; rank++)
        PlanOption(
          name: 'Phương án $rank',
          summary: '',
          estimatedCost: 3000000,
          who: 'cho 2 người',
          days: [
            PlanDay(
              date: DateTime(2099, 1, 15),
              stops: [Stop(id: rank, name: 'Nơi $rank', time: 510, length: 120, kind: StopKind.spot, address: '')],
            ),
          ],
          overBudget: false,
          missing: const [],
          serverId: 'o-$rank',
          jobId: jobId,
          rank: rank,
        ),
    ]);
  }

  @override
  Future<Result<void>> report({
    required String jobId,
    required String optionId,
    required String? reason,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<Result<void>> select({
    required String tripId,
    required String jobId,
    required String optionId,
    required String idempotencyKey,
  }) async {
    selects.add((tripId: tripId, jobId: jobId, optionId: optionId));
    return const Ok(null);
  }
}

class _NoExtras implements ActivityExtrasLookup {
  @override
  Future<Result<List<ActivityWithExtras>>> of(String tripId) async => const Ok([]);
}

Future<({_FakeDetail detail, _FakeOptions options})> _pump(
  WidgetTester tester, {
  required Map<String, dynamic> row,
  required TripDetail Function() detail,
  List<Result<TripDetail> Function()>? detailReplies,
  Widget home = const TripsScreen(),
}) async {
  tester.view.physicalSize = const Size(2400, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final client = ApiClient(
    baseUrl: 'https://api.test',
    tokens: StaticAccessTokenSource('id-token'),
    adapter: _ListAdapter([row]),
  );
  addTearDown(client.close);
  final fakeDetail = _FakeDetail(detailReplies ?? [() => Ok(detail())]);
  final fakeOptions = _FakeOptions();
  final List<Override> overrides = [
    tripManageRepositoryProvider.overrideWith((ref, _) => RemoteTripManageRepository(api: TripManageApi(client))),
    tripEditRepositoryProvider.overrideWithValue(fakeDetail),
    planOptionsRepositoryProvider.overrideWithValue(fakeOptions),
    activityExtrasLookupProvider.overrideWithValue(_NoExtras()),
  ];
  await tester.pumpWidget(
    appRoot(
      overrides,
      child: AppScope(
        // Phiên mới: không còn `results`, đúng lúc người dùng mở lại app.
        state: AppState(),
        child: MaterialApp(theme: AppTheme.light(), home: home),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (detail: fakeDetail, options: fakeOptions);
}

void main() {
  testWidgets(
    'AC-1: dòng còn phương án chờ chọn mở RD-62 với đúng 3 phương án của lượt, không phải "Chưa có lịch trình"',
    (tester) async {
      final fakes = await _pump(
        tester,
        row: _row(hasItinerary: false, planning: _pending),
        detail: () => _detail(
          hasItinerary: false,
          planning: const TripPlanning(jobId: _jobId, jobStatus: 'succeeded', optionsPending: true),
        ),
      );

      await tester.tap(find.byKey(const ValueKey(_tripId)));
      await tester.pumpAndSettle();

      expect(find.byType(OptionsScreen), findsOneWidget);
      expect(find.text(L10n.tripIdle), findsNothing);
      expect(fakes.options.listed, [_jobId]);
      expect(find.text('Phương án 1'), findsWidgets);
      expect(find.text('Phương án 3'), findsWidgets);
    },
  );

  for (final role in [TripRole.editor, TripRole.viewer]) {
    testWidgets('TASK-037 AC 11: ${role.name} chạm thông báo phương án cũ thì xem lịch, không chọn phương án', (
      tester,
    ) async {
      final fakes = await _pump(
        tester,
        row: _row(hasItinerary: true, planning: _pending),
        detail: () => _detail(
          hasItinerary: true,
          planning: const TripPlanning(jobId: _jobId, jobStatus: 'succeeded', optionsPending: true),
          myRole: role,
        ),
        home: const ReopenOptionsScreen(tripId: _tripId),
      );

      expect(find.byType(OptionsScreen), findsNothing);
      expect(fakes.options.listed, isEmpty);
      expect(tester.widget<ItineraryScreen>(find.byType(ItineraryScreen)).role, role);
    });
  }

  testWidgets('AC-2: đọc chi tiết chuyến lỗi thì có Thử lại, bấm là đọc lại và mở RD-62', (tester) async {
    final fakes = await _pump(
      tester,
      row: _row(hasItinerary: false, planning: _pending),
      detail: () => throw StateError('không dùng'),
      detailReplies: [
        () => const Err(ServerFailure()),
        () => Ok(
          _detail(
            hasItinerary: false,
            planning: const TripPlanning(jobId: _jobId, jobStatus: 'succeeded', optionsPending: true),
          ),
        ),
      ],
    );

    await tester.tap(find.byKey(const ValueKey(_tripId)));
    await tester.pumpAndSettle();
    expect(find.text(L10n.tripIdle), findsNothing);
    expect(find.text('Thử lại'), findsOneWidget);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();

    expect(fakes.detail.fetches, 2);
    expect(find.byType(OptionsScreen), findsOneWidget);
  });

  testWidgets('AC-6: chuyến không còn phương án chờ chọn giữ hành vi cũ, không đọc phương án', (tester) async {
    final fakes = await _pump(tester, row: _row(hasItinerary: false), detail: () => _detail(hasItinerary: false));

    await tester.tap(find.byKey(const ValueKey(_tripId)));
    await tester.pumpAndSettle();

    expect(find.byType(OptionsScreen), findsNothing);
    expect(fakes.options.listed, isEmpty);
  });

  testWidgets(
    'AC-2: mất mạng khi đọc chi tiết chuyến thì báo mất mạng và có Thử lại, không rơi về "Chưa có lịch trình"',
    (tester) async {
      await _pump(
        tester,
        row: _row(hasItinerary: false, planning: _pending),
        detail: () => throw StateError('không dùng'),
        detailReplies: [() => const Err(OfflineFailure())],
      );

      await tester.tap(find.byKey(const ValueKey(_tripId)));
      await tester.pumpAndSettle();

      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.text(L10n.tripIdle), findsNothing);
    },
  );

  testWidgets('AC-4: chuyến đã bị xoá ở nơi khác (TRIP_NOT_FOUND) thì báo và về danh sách, không Thử lại mãi', (
    tester,
  ) async {
    await _pump(
      tester,
      row: _row(hasItinerary: false, planning: _pending),
      detail: () => throw StateError('không dùng'),
      detailReplies: [() => const Err(ApiFailure(code: 'TRIP_NOT_FOUND'))],
    );

    await tester.tap(find.byKey(const ValueKey(_tripId)));
    await tester.pumpAndSettle();

    expect(find.text(_vi.tripNotFound), findsOneWidget);
    expect(find.byType(TripsScreen), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);
    expect(find.byType(OptionsScreen), findsNothing);
  });

  testWidgets('AC-5: chọn từ RD-62 vừa mở lại gửi đúng chuyến và lượt, rồi mở lịch đọc từ máy chủ', (tester) async {
    final fakes = await _pump(
      tester,
      row: _row(hasItinerary: false, planning: _pending),
      detail: () => _detail(
        hasItinerary: false,
        planning: const TripPlanning(jobId: _jobId, jobStatus: 'succeeded', optionsPending: true),
      ),
    );
    await tester.tap(find.byKey(const ValueKey(_tripId)));
    await tester.pumpAndSettle();

    await tester.tap(find.text(L10n.optionsChoose).first);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));
    await tester.pumpAndSettle();

    expect(fakes.options.selects, [(tripId: _tripId, jobId: _jobId, optionId: 'o-1')]);
    expect(find.byType(OptionsScreen), findsNothing);
    expect(find.byType(ItineraryScreen), findsOneWidget);
  });

  testWidgets('AC-6: máy chủ đã hết phương án chờ chọn lúc mở (chọn ở nơi khác) thì mở lịch, không đọc phương án', (
    tester,
  ) async {
    final fakes = await _pump(
      tester,
      row: _row(hasItinerary: false, planning: _pending),
      detail: () => _detail(hasItinerary: true),
    );

    await tester.tap(find.byKey(const ValueKey(_tripId)));
    await tester.pumpAndSettle();

    expect(find.byType(OptionsScreen), findsNothing);
    expect(find.byType(ItineraryScreen), findsOneWidget);
    expect(fakes.options.listed, isEmpty);
  });

  testWidgets('AC-6: dòng có planning nhưng optionsPending=false mở lịch, không đọc chi tiết chuyến', (tester) async {
    final fakes = await _pump(
      tester,
      row: _row(
        hasItinerary: true,
        planning: const {'jobId': _jobId, 'jobStatus': 'succeeded', 'optionsPending': false},
      ),
      detail: () => throw StateError('không dùng'),
    );

    await tester.tap(find.byKey(const ValueKey(_tripId)));
    await tester.pumpAndSettle();

    expect(find.byType(ItineraryScreen), findsOneWidget);
    expect(find.byType(OptionsScreen), findsNothing);
    expect(fakes.detail.fetches, 0);
    expect(fakes.options.listed, isEmpty);
  });

  testWidgets('BUG-050 AC-5: phương án đã chọn ở nơi khác, mở từ thông báo (không có tên) thì lịch có tên và nơi đến', (
    tester,
  ) async {
    await _pump(
      tester,
      row: _row(hasItinerary: true),
      detail: () => _detail(hasItinerary: true),
      home: const ReopenOptionsScreen(tripId: _tripId),
    );

    final screen = tester.widget<ItineraryScreen>(find.byType(ItineraryScreen));
    expect(screen.title, 'Hà Nội');
    expect(screen.city, 'Hà Nội');
    expect(screen.cityNames, {_hanoi: 'Hà Nội'});
  });

  testWidgets('BUG-050 AC-5: mở từ RD-11 thì lịch cũng có nơi đến', (tester) async {
    await _pump(
      tester,
      row: _row(hasItinerary: false, planning: _pending),
      detail: () => _detail(hasItinerary: true),
    );
    await tester.tap(find.byKey(const ValueKey(_tripId)));
    await tester.pumpAndSettle();

    final screen = tester.widget<ItineraryScreen>(find.byType(ItineraryScreen));
    expect(screen.title, 'Hà Nội');
    expect(screen.city, 'Hà Nội');
  });
}
