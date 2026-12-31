// TASK-163 · RD-11d Quản lý chuyến đi: các dòng của màn, xuất, xoá, lối vào từ RD-11 và RD-63.
// Repository chuyến thật trên `ApiClient` với adapter giả; lịch và chia sẻ dùng bản thay trong test, không mạng.

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_trip_members_repository.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Tristate;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/trip_cost/domain/cost_estimate.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/shared/trip_members/state/trip_members_providers.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';
import 'package:travel_connect/features/share/presentation/share_trip_sheet.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';
import 'package:travel_connect/features/trip_create/data/remote_trip_edit_repository.dart';
import 'package:travel_connect/features/trip_create/data/trip_edit_api.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/trip_edit_controller.dart';
import 'package:travel_connect/features/trip_export/presentation/itinerary_table_screen.dart';
import 'package:travel_connect/features/trip_recap/domain/recap_film.dart';
import 'package:travel_connect/features/trip_recap/presentation/recap_screen.dart';
import 'package:travel_connect/features/trip_recap/state/recap_controller.dart';
import 'package:travel_connect/features/trips/presentation/trip_manage_screen.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import '../../../support/sample_plan.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _first = '01900000-0000-7000-8000-0000000b0001';
const _second = '01900000-0000-7000-8000-0000000b0002';
const _daNang = '01900000-0000-7000-8000-000000000002';

const _share = 'Chia sẻ chuyến đi';
const _info = 'Điểm đến và ngày đi';
const _retell = 'Kể lại chuyến đi';
const _recap = 'Nhìn lại chuyến đi';
const _export = 'Xuất lịch trình';
const _delete = 'Xoá chuyến đi';
const _gone = 'Không tìm thấy chuyến đi.';
const _deleted = 'Đã xoá chuyến đi.';

String _path(String id) => '/api/app/v1/trip/trips/$id';

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

ResponseBody _notFound() => _json({
  'success': false,
  'error': {'code': 'TRIP_NOT_FOUND', 'messageVi': _gone, 'messageEn': 'Trip not found.'},
}, status: 404);

ResponseBody _broken() => _json({'success': false}, status: 500);

Never _offline() =>
    throw DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError);

Map<String, dynamic> _trip(
  String id, {
  String city = 'Đà Nẵng',
  bool hasItinerary = true,
  Map<String, dynamic>? planning,
}) => {
  'id': id,
  'version': 4,
  'destinations': [
    {'destinationId': _daNang, 'name': city, 'order': 1},
  ],
  'startDate': '2027-02-01',
  'endDate': '2027-02-02',
  'calendarDays': 2,
  'timezone': 'Asia/Ho_Chi_Minh',
  'budgetVnd': 10000000,
  'travelerCount': 2,
  'hasItinerary': hasItinerary,
  'itineraryMismatch': false,
  'itineraryMismatchReasons': <String>[],
  'planning': planning,
  'createdAt': '2026-12-22T07:00:00Z',
  'updatedAt': '2026-12-22T07:00:00Z',
};

ResponseBody _ok(Object data) => _json({'success': true, 'data': data});

typedef _Reply = FutureOr<ResponseBody> Function();

/// Máy chủ giả cho `trip-api`. [detail] trả lần lượt từng câu, câu cuối lặp lại.
class _Server implements HttpClientAdapter {
  _Server({List<_Reply>? detail, _Reply? delete, this.rows = const [_first]})
    : detail = detail ?? [() => _ok(_trip(_first))],
      delete = delete ?? (() => _ok({'id': _first, 'deletedAt': '2026-12-29T00:00:00Z'}));

  final List<_Reply> detail;
  final _Reply delete;
  final List<String> rows;
  final calls = <String>[];

  int count(String call) => calls.where((c) => c == call).length;
  int get reads => calls.where((c) => c.startsWith('GET ${_path('')}')).length;
  int get lists => count('GET /api/app/v1/trip/trips');
  int get deletes => calls.where((c) => c.startsWith('DELETE')).length;

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    calls.add('${o.method} ${o.path}');
    if (o.method == 'DELETE') return delete();
    if (o.path == '/api/app/v1/trip/trips') {
      return _json({
        'success': true,
        'data': [for (final id in rows) _trip(id, city: id == _second ? 'Huế' : 'Đà Nẵng')],
        'pagination': {'limit': 50, 'offset': 0, 'total': rows.length},
      });
    }
    return detail.length > 1 ? detail.removeAt(0)() : detail.single();
  }

  @override
  void close({bool force = false}) {}
}

class _Plans extends Fake implements ItineraryRepository {
  _Plans(this.replies);
  final List<FutureOr<Result<Itinerary>> Function()> replies;
  final loads = <String>[];

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loads.add(tripId);
    return replies.length > 1 ? replies.removeAt(0)() : replies.single();
  }
}

/// Phim rỗng: chỉ cần biết RD-15 đã mở, không dựng bản đồ.
class _EmptyRecap implements RecapRepository {
  @override
  Future<Result<RecapFilm>> load(String tripId) async => const Ok(RecapFilm(days: []));

  @override
  Future<Result<RecapPhoto?>> placePhoto(String placeId) async => const Ok(null);
}

class _Shares extends Mock implements TripShareRepository {}

/// Vai trò khác Chủ chuyến: staging chỉ trả chuyến của mình nên phải thay repository.
class _RoleRepo extends Fake implements TripManageRepository {
  @override
  Future<Result<TripSummary>> fetchTrip(String tripId) async => Ok(
    TripSummary(
      id: tripId,
      title: 'Đà Nẵng',
      destinations: const [TripDestinationRef(destinationId: _daNang, name: 'Đà Nẵng', order: 1)],
      scheduleStatus: ScheduleStatus.saved,
      hasItinerary: true,
      myRole: TripRole.editor,
      membership: const TripMembership(status: MembershipStatus.active),
    ),
  );
}

Itinerary _plan({int days = 2, int people = 2, int total = 6237000}) => Itinerary(
  tripId: _first,
  version: 4,
  costEstimate: CostEstimate(
    totalVnd: total,
    budgetVnd: 10000000,
    isOverBudget: false,
    overBudgetVnd: 0,
    isIncomplete: false,
    excludesIntercityTransport: false,
    travelerCountUsed: people,
    isTravelerCountAssumed: false,
    groups: const [],
  ),
  days: [
    for (var i = 1; i <= days; i++)
      ItineraryDay(
        date: DateTime(2027, 2, i),
        dayIndex: i,
        destinationId: _daNang,
        activities: const [],
        legs: const [],
      ),
  ],
);

class _Rig {
  _Rig(this.server, this.plans, this.shares);
  final _Server server;
  final _Plans plans;
  final _Shares shares;
}

/// Màn gốc có nút "Mở" đẩy RD-11d, để thấy màn đóng.
Widget _opener() => Builder(
  builder: (context) => Scaffold(
    body: TextButton(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const TripManageScreen(tripId: _first, title: 'Tên từ nơi gọi')),
      ),
      child: const Text('Mở'),
    ),
  ),
);

const _plan63 = ItineraryScreen.server(tripId: _first, title: 'Đà Nẵng', city: 'Đà Nẵng');

Future<_Rig> _pump(
  WidgetTester tester, {
  _Server? server,
  _Plans? plans,
  TripManageRepository? trips,
  Widget? home,
  AppState? state,
  bool open = true,
  Size size = const Size(800, 1000),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final rig = _Rig(server ?? _Server(), plans ?? _Plans([() => Ok(_plan())]), _Shares());
  when(() => rig.shares.fetch(any())).thenAnswer(
    (i) async => Ok(
      TripShare(
        tripId: i.positionalArguments.single as String,
        level: ShareLevel.private,
        linkUrl: null,
        showDates: false,
        showCost: false,
      ),
    ),
  );
  final client = ApiClient(
    baseUrl: 'https://api.test',
    tokens: StaticAccessTokenSource('id-token'),
    adapter: rig.server,
  );
  addTearDown(client.close);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        tripManageRepositoryProvider.overrideWith(
          (ref, _) => trips ?? RemoteTripManageRepository(api: TripManageApi(client)),
        ),
        tripEditRepositoryProvider.overrideWithValue(RemoteTripEditRepository(api: TripEditApi(client))),
        itineraryRepositoryProvider.overrideWithValue(rig.plans),
        tripShareRepositoryProvider.overrideWithValue(rig.shares),
        recapRepositoryProvider.overrideWithValue(_EmptyRecap()),
        communityNavigatorProvider.overrideWithValue(FakeCommunityNavigator()),
        tripMembersRepositoryProvider.overrideWithValue(FakeTripMembersRepository()),
      ],
      child: AppScope(
        state: state ?? AppState(),
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: home ?? _opener(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (home == null && open) await _tap(tester, find.text('Mở'));
  return rig;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Vòng chờ quay mãi nên không `pumpAndSettle` được.
Future<void> _pumpFor(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _openFromPlan(WidgetTester tester) async {
  await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
  await _tap(tester, find.text('Quản lý chuyến đi'));
}

Finder _row(String label) => find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first;
bool _enabled(WidgetTester tester, String label) => tester.widget<InkWell>(_row(label)).onTap != null;
final _screen = find.byType(TripManageScreen);

void main() {
  setUpAll(() => registerFallbackValue(ShareLevel.private));

  group('Lối vào', () {
    testWidgets('TC-01 · RD-11, menu chuyến thứ hai: mở RD-11d của đúng chuyến, không mở RD-31', (tester) async {
      final rig = await _pump(
        tester,
        server: _Server(rows: [_first, _second], detail: [() => _ok(_trip(_second, city: 'Huế'))]),
        home: const TripsScreen(),
      );
      await _tap(tester, find.byIcon(Icons.more_vert).at(1));
      await _tap(tester, find.text('Quản lý chuyến đi'));

      expect(tester.widget<TripManageScreen>(_screen).tripId, _second);
      expect(find.byType(TripInfoScreen), findsNothing);
      expect(rig.server.count('GET ${_path(_second)}'), 1);
      expect(rig.server.count('GET ${_path(_first)}'), 0);
    });

    testWidgets('TC-02 · RD-63: mở RD-11d, quay lại thì đọc lại lịch và không chớp lịch cũ', (tester) async {
      final reread = Completer<Result<Itinerary>>();
      final rig = await _pump(
        tester,
        home: _plan63,
        plans: _Plans([() => Ok(_plan()), () => reread.future]),
      );
      await _openFromPlan(tester);
      expect(tester.widget<TripManageScreen>(_screen).tripId, _first);
      expect(find.byType(TripInfoScreen), findsNothing);

      await _tap(tester, find.byType(BackButton));

      expect(_screen, findsNothing);
      expect(rig.plans.loads, [_first, _first]);
      expect(find.byType(DayPlanView), findsOneWidget);
      reread.complete(Ok(_plan()));
      await tester.pumpAndSettle();
      expect(find.byType(DayPlanView), findsOneWidget);
    });

    testWidgets('TC-17 · RD-63 với chuyến chỉ có trong phiên: mục "Thông tin chuyến" mở RD-31', (tester) async {
      final state = AppState();
      final draft = TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: DateTime(2026, 12, 12),
        end: DateTime(2026, 12, 13),
      );
      final trip = state.addTrip(draft);
      state.savePlan(trip, samplePlan(draft).first);
      await _pump(tester, home: ItineraryScreen(trip: trip), state: state);

      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      expect(find.text('Quản lý chuyến đi'), findsNothing);
      await _tap(tester, find.text(L10n.infoTripInfo));

      expect(tester.widget<TripInfoScreen>(find.byType(TripInfoScreen)).existingTrip?.id, trip.id);
      expect(_screen, findsNothing);
    });
  });

  group('Các dòng của màn', () {
    testWidgets('TC-03 · đã có lịch: đủ dòng, đúng thứ tự, không có phần chưa làm', (tester) async {
      await _pump(tester);

      final tops = [
        for (final label in [_share, 'Thành viên', _info, _retell, _recap, _export, _delete])
          tester.getTopLeft(find.text(label)).dy,
      ];
      expect(tops, [...tops]..sort());
      expect(find.descendant(of: _screen, matching: find.byType(AppRowLayout)), findsNWidgets(6));
      // Tiêu đề khối nằm gần mép hộp, không lùi sâu hơn icon của dòng (khung RD-11d).
      final icon = find.descendant(of: _row(_export), matching: find.byType(Icon)).first;
      expect(tester.getTopLeft(find.text(_retell)).dx, lessThan(tester.getTopLeft(icon).dx));
      expect(find.widgetWithText(AppBar, 'Đà Nẵng'), findsOneWidget);
      for (final hidden in ['Trò chuyện', 'Đổi ảnh bìa', 'Bình chọn', 'Hoạt động']) {
        expect(find.text(hidden), findsNothing, reason: hidden);
      }
    });

    testWidgets('TC-04 · chưa có lịch: không có khối Kể lại chuyến đi', (tester) async {
      await _pump(tester, server: _Server(detail: [() => _ok(_trip(_first, hasItinerary: false))]));

      expect(find.text(_retell), findsNothing);
      expect(find.text(_recap), findsNothing);
      expect(find.text(_export), findsNothing);
      for (final label in [_share, _info, _delete]) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('TASK-043 TC-14 · Nhìn lại chuyến đi mở RD-15 của đúng chuyến', (tester) async {
      await _pump(tester);
      await tester.tap(find.text(_recap));
      await _pumpFor(tester);

      expect(tester.widget<RecapScreen>(find.byType(RecapScreen)).trip.id, _first);
    });

    testWidgets('TC-05 · đã có lịch mà AI đang lên lịch lại: vẫn xuất được', (tester) async {
      const planning = {'jobId': 'job-1', 'jobStatus': 'running', 'optionsPending': false};
      await _pump(tester, server: _Server(detail: [() => _ok(_trip(_first, planning: planning))]));

      expect(_enabled(tester, _export), isTrue);
    });

    testWidgets('TC-06 · Điểm đến và ngày đi mở RD-31, quay lại thì đọc lại và hiện tên mới', (tester) async {
      final rig = await _pump(
        tester,
        server: _Server(
          detail: [() => _ok(_trip(_first)), () => _ok(_trip(_first)), () => _ok(_trip(_first, city: 'Hội An'))],
        ),
      );
      await _tap(tester, find.text(_info));
      expect(tester.widget<TripInfoScreen>(find.byType(TripInfoScreen)).tripId, _first);
      expect(rig.server.reads, 2, reason: 'RD-11d một lần, RD-31 một lần');

      await _tap(tester, find.byType(BackButton));

      expect(rig.server.reads, 3);
      expect(find.widgetWithText(AppBar, 'Hội An'), findsOneWidget);
    });

    testWidgets('TC-07 · Chia sẻ chuyến đi mở tấm RD-14 của đúng chuyến', (tester) async {
      final rig = await _pump(tester);
      await _tap(tester, find.text(_share));

      expect(tester.widget<ShareTripSheet>(find.byType(ShareTripSheet)).trip.id, _first);
      verify(() => rig.shares.fetch(_first)).called(1);
    });

    testWidgets('TC-07 · tấm Chia sẻ báo chuyến không còn: RD-11d đọc lại và hiện chuyến không còn', (tester) async {
      final rig = await _pump(tester, server: _Server(detail: [() => _ok(_trip(_first)), _notFound]));
      when(() => rig.shares.fetch(any())).thenAnswer((_) async => const Err(ApiFailure(code: 'TRIP_NOT_FOUND')));

      await _tap(tester, find.text(_share));

      expect(find.byType(ShareTripSheet), findsNothing);
      expect(find.text(_gone), findsOneWidget);
      expect(find.text(_info), findsNothing);
    });

    testWidgets('TC-15 · không phải Trưởng nhóm: không có Chia sẻ, Điểm đến, Xoá; Rời chuyến đi hỏi trước (TASK-037)', (
      tester,
    ) async {
      await _pump(tester, trips: _RoleRepo());

      expect(find.text(_share), findsNothing);
      expect(find.text(_info), findsNothing);
      expect(find.text(_delete), findsNothing);
      await _tap(tester, find.text('Rời chuyến đi'));
      expect(find.text('Rời chuyến Đà Nẵng?'), findsOneWidget);
    });

    testWidgets('TC-18 · chữ 130%, màn 360 × 640: không tràn, dòng cao ≥ 48dp, là nút có nhãn', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, size: const Size(360, 640), textScale: 1.3);

      expect(tester.takeException(), isNull);
      for (final label in [_share, _info, _export, _delete]) {
        await tester.ensureVisible(find.text(label));
        expect(tester.getSize(_row(label)).height, greaterThanOrEqualTo(48), reason: label);
        final node = tester.getSemantics(find.text(label));
        expect(node.label, label);
        expect(node.flagsCollection.isButton, isTrue, reason: label);
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue, reason: label);
      }
      semantics.dispose();
    });
  });

  group('Trạng thái', () {
    testWidgets('TC-16 · đang tải: tên từ nơi gọi, chưa có dòng nào', (tester) async {
      final pending = Completer<ResponseBody>();
      await _pump(tester, server: _Server(detail: [() => pending.future]), open: false);
      await tester.tap(find.text('Mở'));
      await _pumpFor(tester);

      expect(find.widgetWithText(AppBar, 'Tên từ nơi gọi'), findsOneWidget);
      expect(find.byType(StateView), findsOneWidget);
      expect(find.text(_info), findsNothing);

      pending.complete(_ok(_trip(_first)));
      await tester.pumpAndSettle();
      expect(find.text(_info), findsOneWidget);
    });

    for (final (name, fail, message) in <(String, _Reply, String)>[
      ('5xx', _broken, _vi.stateErrorMessage),
      ('mất mạng', _offline, _vi.stateOfflineMessage),
    ]) {
      testWidgets('TC-16 · $name lần đầu: câu đúng, "Thử lại" đọc lại', (tester) async {
        final rig = await _pump(tester, server: _Server(detail: [fail, () => _ok(_trip(_first))]));
        expect(find.text(message), findsOneWidget);
        expect(find.text(_info), findsNothing);

        await _tap(tester, find.text(_vi.stateRetry));

        expect(rig.server.reads, 2);
        expect(find.text(_info), findsOneWidget);
      });

      testWidgets('TC-24 · $name khi đọc lại sau RD-31: giữ các dòng, báo bằng snackbar', (tester) async {
        await _pump(tester, server: _Server(detail: [() => _ok(_trip(_first)), () => _ok(_trip(_first)), fail]));
        await _tap(tester, find.text(_info));
        await _tap(tester, find.byType(BackButton));

        expect(find.widgetWithText(SnackBar, message), findsOneWidget);
        expect(find.byType(StateView), findsNothing);
        for (final label in [_share, _info, _export, _delete]) {
          expect(_enabled(tester, label), isTrue, reason: label);
        }
      });
    }

    testWidgets('TC-16 · 404: chuyến không còn, không có dòng nào, không có "Thử lại"', (tester) async {
      await _pump(tester, server: _Server(detail: [_notFound]));

      expect(find.text(_gone), findsOneWidget);
      expect(find.text(_vi.stateRetry), findsNothing);
      for (final label in [_share, _info, _export, _delete]) {
        expect(find.text(label), findsNothing, reason: label);
      }
    });
  });

  group('Xuất lịch trình', () {
    testWidgets('TC-08 · mở từ RD-11, lịch về chậm: một GET, khoá mọi dòng, tấm mở một lần', (tester) async {
      final pending = Completer<Result<Itinerary>>();
      final rig = await _pump(tester, plans: _Plans([() => pending.future]));
      await tester.tap(find.text(_export));
      await _pumpFor(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.getSemantics(find.text(_info)).flagsCollection.isEnabled, Tristate.isFalse);
      for (final label in [_export, _info, _delete]) {
        await tester.tap(find.text(label), warnIfMissed: false);
        await _pumpFor(tester);
      }
      expect(find.byType(TripInfoScreen), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      expect(rig.server.calls, ['GET ${_path(_first)}']);

      pending.complete(Ok(_plan()));
      await tester.pumpAndSettle();

      expect(rig.plans.loads, [_first]);
      expect(find.text('Bảng lịch trình'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
    });

    for (final (name, reply, message, rereads) in <(String, Result<Itinerary>, String, bool)>[
      ('mất mạng', const Err(OfflineFailure()), _vi.stateOfflineMessage, false),
      ('quá giờ', const Err(NetworkFailure()), _vi.stateOfflineMessage, false),
      ('5xx', const Err(ServerFailure()), _vi.stateErrorMessage, false),
      (
        'chưa có lịch trình',
        const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND', messageVi: 'Chuyến đi chưa có lịch trình.')),
        'Chuyến đi chưa có lịch trình.',
        true,
      ),
      ('chuyến không còn', const Err(ApiFailure(code: 'TRIP_NOT_FOUND', messageVi: _gone)), _gone, true),
      ('lịch không có ngày nào', Ok(_plan(days: 0)), _vi.stateErrorMessage, false),
    ]) {
      testWidgets('TC-09 · $name: báo câu đúng, không mở tấm', (tester) async {
        final rig = await _pump(tester, plans: _Plans([() => reply]));
        await _tap(tester, find.text(_export));

        expect(find.widgetWithText(SnackBar, message), findsOneWidget);
        expect(find.text('Bảng lịch trình'), findsNothing);
        expect(rig.server.reads, rereads ? 2 : 1);
        expect(_enabled(tester, _info), isTrue);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('TC-09 · lịch vừa mất ở máy khác: đọc lại thì khối Kể lại chuyến đi tự ẩn', (tester) async {
      await _pump(
        tester,
        server: _Server(detail: [() => _ok(_trip(_first)), () => _ok(_trip(_first, hasItinerary: false))]),
        plans: _Plans([() => const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND'))]),
      );
      await _tap(tester, find.text(_export));

      expect(find.widgetWithText(SnackBar, L10n.tripIdle), findsOneWidget, reason: 'máy chủ không gửi câu');
      expect(find.text(_retell), findsNothing);
      expect(find.text(_export), findsNothing);
      expect(find.text(_info), findsOneWidget);
    });

    testWidgets('TC-10 · lịch về đúng lúc màn đang đóng: không mở tấm trên màn dưới', (tester) async {
      final pending = Completer<Result<Itinerary>>();
      await _pump(tester, plans: _Plans([() => pending.future]));
      await tester.tap(find.text(_export));
      await _pumpFor(tester);
      await tester.tap(find.byType(BackButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(_screen, findsOneWidget, reason: 'còn đang chạy hiệu ứng đóng');

      pending.complete(Ok(_plan()));
      await tester.pumpAndSettle();

      expect(_screen, findsNothing);
      expect(find.text('Bảng lịch trình'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('TC-10 · rời màn khi lịch chưa về: không mở tấm, không báo', (tester) async {
      final pending = Completer<Result<Itinerary>>();
      await _pump(tester, plans: _Plans([() => pending.future]));
      await tester.tap(find.text(_export));
      await _pumpFor(tester);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(_screen, findsNothing);

      pending.complete(Ok(_plan()));
      await tester.pumpAndSettle();

      expect(find.text('Bảng lịch trình'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('TC-22 · mở từ RD-63, sửa số người ở RD-31 rồi xuất: bảng dùng số của lần đọc mới', (tester) async {
      final rig = await _pump(
        tester,
        home: _plan63,
        plans: _Plans([() => Ok(_plan()), () => Ok(_plan(people: 4, total: 9000000))]),
      );
      await _openFromPlan(tester);
      await _tap(tester, find.text(_info));
      await _tap(tester, find.byType(BackButton));
      expect(rig.plans.loads, hasLength(1));

      await _tap(tester, find.text(_export));
      expect(rig.plans.loads, hasLength(2));
      await _tap(tester, find.text('Bảng lịch trình'));

      final sheet = tester.widget<ItineraryTableScreen>(find.byType(ItineraryTableScreen)).sheet;
      expect(sheet.name, 'Đà Nẵng');
      expect(sheet.cost?.travelerCount, 4);
      expect(sheet.cost?.totalVnd, 9000000);
    });

    testWidgets('mở từ RD-63, đọc lại lỗi: báo lỗi, không xuất lịch đang giữ', (tester) async {
      await _pump(tester, home: _plan63, plans: _Plans([() => Ok(_plan()), () => const Err(OfflineFailure())]));
      await _openFromPlan(tester);
      await _tap(tester, find.text(_export));

      expect(find.widgetWithText(SnackBar, _vi.stateOfflineMessage), findsOneWidget);
      expect(find.text('Bảng lịch trình'), findsNothing);
    });
  });

  group('Xoá chuyến đi', () {
    testWidgets('TC-11 · "Huỷ": hộp hỏi đúng tên, không gọi DELETE, vẫn ở RD-11d và mở khoá', (tester) async {
      final rig = await _pump(tester);
      await _tap(tester, find.text(_delete));
      expect(find.text('Xoá chuyến Đà Nẵng?'), findsOneWidget);
      expect(rig.server.deletes, 0);

      await _tap(tester, find.text('Huỷ'));

      expect(rig.server.deletes, 0);
      expect(_screen, findsOneWidget);
      for (final label in [_share, _info, _export, _delete]) {
        expect(_enabled(tester, label), isTrue, reason: label);
      }
      await _tap(tester, find.byType(BackButton));
      expect(_screen, findsNothing);
    });

    for (final (name, reply) in <(String, _Reply?)>[('DELETE 200', null), ('DELETE 404', _notFound)]) {
      testWidgets('TC-12 · mở từ RD-11, $name: đóng màn, báo đã xoá, đọc lại danh sách', (tester) async {
        final rig = await _pump(tester, server: _Server(delete: reply), home: const TripsScreen());
        await _tap(tester, find.byIcon(Icons.more_vert));
        await _tap(tester, find.text('Quản lý chuyến đi'));
        expect(rig.server.lists, 1);

        await _tap(tester, find.text(_delete));
        await _tap(tester, find.text('Xoá'));

        expect(rig.server.deletes, 1);
        expect(_screen, findsNothing);
        expect(find.byType(TripsScreen), findsOneWidget);
        expect(find.widgetWithText(SnackBar, _deleted), findsOneWidget);
        expect(rig.server.lists, greaterThan(1));
      });
    }

    testWidgets('TC-13 · mở từ RD-63: đóng cả RD-11d và RD-63', (tester) async {
      await _pump(
        tester,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _plan63)),
              child: const Text('Mở lịch'),
            ),
          ),
        ),
      );
      await _tap(tester, find.text('Mở lịch'));
      await _openFromPlan(tester);
      await _tap(tester, find.text(_delete));
      await _tap(tester, find.text('Xoá'));

      expect(_screen, findsNothing);
      expect(find.byType(ItineraryScreen), findsNothing);
      expect(find.text('Mở lịch'), findsOneWidget);
      expect(find.widgetWithText(SnackBar, _deleted), findsOneWidget);
    });

    for (final (name, fail, message) in <(String, _Reply, String)>[
      ('5xx', _broken, _vi.stateErrorMessage),
      ('mất mạng', _offline, _vi.stateOfflineMessage),
    ]) {
      testWidgets('TC-14 · DELETE $name: ở lại RD-11d, báo đúng câu, chuyến còn trong danh sách', (tester) async {
        await _pump(tester, server: _Server(delete: fail), home: const TripsScreen());
        await _tap(tester, find.byIcon(Icons.more_vert));
        await _tap(tester, find.text('Quản lý chuyến đi'));
        await _tap(tester, find.text(_delete));
        await _tap(tester, find.text('Xoá'));

        expect(_screen, findsOneWidget);
        expect(find.widgetWithText(SnackBar, message), findsOneWidget);
        expect(_enabled(tester, _delete), isTrue);
        await _tap(tester, find.byType(BackButton));
        expect(find.descendant(of: find.byType(TripsScreen), matching: find.text('Đà Nẵng')), findsOneWidget);
      });
    }

    testWidgets('TC-21 · xem trước trả 404: không hỏi, không DELETE, màn sang chuyến không còn', (tester) async {
      final rig = await _pump(tester, server: _Server(detail: [() => _ok(_trip(_first)), _notFound]));
      await _tap(tester, find.text(_delete));

      expect(find.text('Xoá chuyến Đà Nẵng?'), findsNothing);
      expect(rig.server.deletes, 0);
      expect(find.widgetWithText(SnackBar, _gone), findsOneWidget);
      expect(find.descendant(of: _screen, matching: find.widgetWithText(Center, _gone)), findsWidgets);
      expect(find.text(_info), findsNothing);
    });

    testWidgets('TC-23 · DELETE chậm: khoá mọi dòng và nút quay lại, xong thì đóng và báo', (tester) async {
      final pending = Completer<ResponseBody>();
      final rig = await _pump(tester, server: _Server(delete: () => pending.future));
      await _tap(tester, find.text(_delete));
      expect(find.byType(CircularProgressIndicator), findsNothing, reason: 'hộp hỏi đang mở');
      await tester.tap(find.text('Xoá'));
      await _pumpFor(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final before = [...rig.server.calls];

      for (final label in [_share, _info, _export, _delete]) {
        await tester.tap(find.text(label), warnIfMissed: false);
        await _pumpFor(tester);
      }
      await tester.binding.handlePopRoute();
      await tester.tap(find.byType(BackButton));
      await _pumpFor(tester);

      expect(_screen, findsOneWidget);
      expect(find.byType(ShareTripSheet), findsNothing);
      expect(find.byType(TripInfoScreen), findsNothing);
      expect(rig.server.calls, before);
      expect(rig.plans.loads, isEmpty);

      pending.complete(_ok({'id': _first, 'deletedAt': '2026-12-29T00:00:00Z'}));
      await tester.pumpAndSettle();
      expect(_screen, findsNothing);
      expect(find.widgetWithText(SnackBar, _deleted), findsOneWidget);
    });
  });
}
