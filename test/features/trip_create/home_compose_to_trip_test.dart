// TASK-084: câu kể ở Trang chủ (RD-01) mở Thông tin chuyến (RD-31) điền sẵn; tạo chuyến xong thì RD-31 rời ngăn.
// Repository danh mục, tạo chuyến, danh sách chuyến là bản thật trên adapter giả để đếm đúng request.

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/shell/app_bottom_nav.dart';
import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/data/destination_api.dart';
import 'package:travel_connect/core/shared/destinations/data/remote_destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_options_repository.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_options_controller.dart';
import 'package:travel_connect/features/trip_create/data/remote_trip_create_repository.dart';
import 'package:travel_connect/features/trip_create/data/trip_create_api.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/destination_order_controller.dart';
import 'package:travel_connect/features/trip_create/state/trip_submit_controller.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import '../../support/fake_destination_order_repository.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

// Đúng nguyên văn FR-T084-3.
const _filled = 'Mình đã điền nơi đến. Phần kể thêm chưa gửi được cho AI.';
const _unknown = 'Mình chưa nhận ra nơi đến, bạn chọn giúp nhé. Phần kể thêm chưa gửi được cho AI.';

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _daNang = '01900000-0000-7000-8000-000000000002';
const _hoiAn = '01900000-0000-7000-8000-000000000003';

const _catalog = [
  {'id': _daNang, 'code': 'da_nang', 'name': 'Đà Nẵng', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': _hoiAn, 'code': 'hoi_an', 'name': 'Hội An', 'timezone': 'Asia/Ho_Chi_Minh'},
];

Map<String, dynamic> _page(List<Map<String, dynamic>> rows) => {
  'success': true,
  'data': rows,
  'pagination': {'limit': 50, 'offset': 0, 'total': rows.length},
};

Map<String, dynamic> _trip() => {
  'id': _tripId,
  'version': 1,
  'destinations': [
    {'destinationId': _daNang, 'name': 'Đà Nẵng', 'order': 1},
  ],
  'startDate': '2030-12-01',
  'endDate': '2030-12-03',
  'calendarDays': 3,
  'timezone': 'Asia/Ho_Chi_Minh',
  'budgetVnd': 10000000,
  'hasItinerary': false,
  'itineraryMismatch': false,
  'itineraryMismatchReasons': <String>[],
  'planning': null,
  'createdAt': '2026-12-24T07:00:00Z',
  'updatedAt': '2026-12-24T07:00:00Z',
};

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

enum _PostReply { offline, serverError }

/// Máy chủ giả: tạo chuyến, danh mục, danh sách chuyến.
class _Server implements HttpClientAdapter {
  bool catalogOffline = false;
  int catalogGets = 0;
  int listGets = 0;

  /// Câu trả lời lỗi cho các `POST` đầu; hết thì tạo được.
  final postReplies = <_PostReply>[];
  final posts = <RequestOptions>[];

  /// Khác `null` thì `POST` bị giữ tới khi hoàn tất, như mạng chậm.
  Completer<void>? postGate;
  final _stored = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    if (o.method == 'POST' && o.path == TripCreateApiPaths.trips) {
      posts.add(o);
      await postGate?.future;
      if (postReplies.isNotEmpty) {
        switch (postReplies.removeAt(0)) {
          case _PostReply.offline:
            throw DioException(requestOptions: o, type: DioExceptionType.connectionError);
          case _PostReply.serverError:
            return _json({
              'success': false,
              'error': {'code': 'COMMON_INTERNAL_ERROR', 'messageVi': 'Lỗi.', 'details': {'correlationId': 'c-1'}},
            }, status: 500);
        }
      }
      _stored.add(_trip());
      return _json({'success': true, 'data': _trip()}, status: 201);
    }
    if (o.path == DestinationApiPaths.destinations) {
      catalogGets++;
      if (catalogOffline) throw DioException(requestOptions: o, type: DioExceptionType.connectionError);
      return _json(_page(_catalog));
    }
    listGets++;
    return _json(_page(_stored));
  }

  @override
  void close({bool force = false}) {}
}

class _Planner implements PlannerRepository {
  final starts = <String>[];
  Failure? startFailure;
  PlanJobStatus status = PlanJobStatus.running;

  PlanJob _job(PlanJobStatus status) => PlanJob(
    id: 'job-1',
    tripId: _tripId,
    kind: PlanJobKind.initial,
    status: status,
    optionCount: status == PlanJobStatus.succeeded ? 2 : null,
  );

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async {
    starts.add(tripId);
    final failure = startFailure;
    return failure == null ? Ok(_job(PlanJobStatus.queued)) : Err(failure);
  }

  @override
  Future<Result<PlanJob>> get(String jobId) async => Ok(_job(status));
}

class _Options implements PlanOptionsRepository {
  @override
  Future<Result<List<PlanOption>>> list(String jobId) async => Ok([
    for (var rank = 1; rank <= 2; rank++)
      PlanOption(
        name: 'Phương án $rank',
        summary: '',
        estimatedCost: 1000000,
        who: 'cho 1 người',
        days: const [],
        overBudget: false,
        missing: const [],
        serverId: 'o-$rank',
        jobId: jobId,
        rank: rank,
      ),
  ]);

  @override
  Future<Result<void>> report({
    required String jobId,
    required String optionId,
    required String? reason,
    required String idempotencyKey,
  }) async => const Ok(null);

  @override
  Future<Result<void>> select({
    required String tripId,
    required String jobId,
    required String optionId,
    required String idempotencyKey,
  }) async => const Ok(null);
}

class _Rig {
  _Rig(this.tester);

  final WidgetTester tester;
  final server = _Server();
  final planner = _Planner();
  final state = AppState();

  Future<void> pump({Widget home = const HomeScreen(), Size size = const Size(2400, 2400)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: server);
    addTearDown(client.close);
    final List<Override> overrides = [
      destinationCatalogRepositoryProvider.overrideWith(
        (ref) => RemoteDestinationCatalogRepository(api: DestinationApi(client)),
      ),
      tripCreateRepositoryProvider.overrideWith((ref) => RemoteTripCreateRepository(api: TripCreateApi(client))),
      tripManageRepositoryProvider.overrideWith((ref, _) => RemoteTripManageRepository(api: TripManageApi(client))),
      plannerRepositoryProvider.overrideWithValue(planner),
      planOptionsRepositoryProvider.overrideWithValue(_Options()),
      destinationOrderRepositoryProvider.overrideWithValue(FakeDestinationOrderRepository()),
    ];
    await tester.pumpWidget(
      appRoot(
        overrides,
        child: AppScope(
          state: state,
          child: MaterialApp(theme: AppTheme.light(), home: home),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

/// Chờ hết hiệu ứng chuyển màn mà không chờ hoạt ảnh lặp (quả địa cầu ở RD-61).
Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().length == 1) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

/// Bấm nút mở RD-61 (hoặc đi tiếp từ RD-61): không dùng `pumpAndSettle`.
Future<void> _tapFrames(WidgetTester tester, Finder finder) async {
  await tester.tap(finder, warnIfMissed: false);
  await _frames(tester);
}

Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await _frames(tester);
}

Finder _inSheet(Finder matching) => find.descendant(of: find.byType(BottomSheet), matching: matching);

Finder get _homePlan => find.widgetWithText(FilledButton, L10n.homePlan);
Finder get _planAi => find.widgetWithText(AppButton, L10n.homePlan);
Finder get _saveForLater => find.widgetWithText(AppButton, L10n.saveForLater);

/// Mọi RD-31 còn trong ngăn, kể cả bị màn khác che.
Finder get _anyTripInfo => find.byType(TripInfoScreen, skipOffstage: false);

Finder _place(int index, String name) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == 'Điểm đến $index: $name',
);

/// Dòng [title] của RD-31 (InkWell chứa tiêu đề dòng).
Finder _row(String title) => find.ancestor(of: find.text(title), matching: find.byType(InkWell)).first;

String _composerText(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;

Future<void> _tell(WidgetTester tester, String prompt) async {
  await tester.enterText(find.byType(TextField), prompt);
  await tester.pump();
}

/// Chọn một chip của "Mấy ngày", "Mấy người", "Ngân sách".
Future<void> _chip(WidgetTester tester, String button, String value) async {
  await _tap(tester, find.text(button));
  await _tap(tester, find.widgetWithText(ChoiceChip, value));
}

/// Kể một câu rồi bấm "Lên lịch với AI" ở Trang chủ.
Future<void> _compose(WidgetTester tester, String prompt) async {
  await _tell(tester, prompt);
  await _tap(tester, _homePlan);
}

/// Chọn ngày đi, ngày về và ngân sách ở RD-31.
Future<void> _fillDatesAndBudget(WidgetTester tester) async {
  // Snackbar của câu kể tự tắt, không che dòng cần chạm.
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
  await _tap(tester, find.text(L10n.chooseDates));
  final now = DateTime.now();
  const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  Finder dayOf(DateTime d) => find.byWidgetPredicate((w) {
    final label = w is Semantics ? (w.properties.label ?? '') : '';
    return label.startsWith('${d.day}, ') && label.contains(months[d.month - 1]) && label.contains('${d.year}');
  });
  for (final offset in [1, 3]) {
    await tester.tap(dayOf(now.add(Duration(days: offset))).first);
    await tester.pumpAndSettle();
  }
  await _tap(tester, find.text(L10n.done).last);
  await _tap(tester, find.text(L10n.budgetWholeTrip));
  await tester.enterText(find.byType(TextField).last, '10000000');
  await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
}

/// Đi từ câu kể tới RD-61 của chuyến mới.
Future<_Rig> _toPlanning(WidgetTester tester, {PlanJobStatus status = PlanJobStatus.running}) async {
  final rig = _Rig(tester)..planner.status = status;
  await rig.pump();
  await _compose(tester, 'Đà Nẵng rồi Hội An, thích biển');
  await _fillDatesAndBudget(tester);
  await _tapFrames(tester, _planAi);
  expect(find.byType(PlanningScreen), findsOneWidget);
  return rig;
}

/// Ô kể và ba nút chọn nhanh đã về trống.
void _expectComposerEmpty(WidgetTester tester) {
  expect(_composerText(tester), isEmpty);
  expect(find.text(L10n.homeDays), findsOneWidget);
  expect(find.text(L10n.homePeople), findsOneWidget);
  expect(find.text(L10n.homeBudget), findsOneWidget);
}

void main() {
  group('RD-01 câu kể mở RD-31', () {
    testWidgets('TC-01 · ô trống hoặc chỉ khoảng trắng thì nút mờ, có chữ thì bật', (tester) async {
      await _Rig(tester).pump();
      bool enabled() => tester.widget<FilledButton>(_homePlan).onPressed != null;

      expect(enabled(), isFalse);
      await _tell(tester, '   ');
      expect(enabled(), isFalse);
      await _tell(tester, 'Huế');
      expect(enabled(), isTrue);
    });

    testWidgets('TC-02, TC-04 · mở RD-31 điền nơi theo thứ tự và số người, báo phần chưa gửi được, không POST', (tester) async {
      final rig = _Rig(tester);
      await rig.pump();
      await _chip(tester, L10n.homePeople, '2 người');

      await _compose(tester, 'Huế rồi Đà Nẵng, thích biển');

      expect(find.byType(TripInfoScreen), findsOneWidget);
      expect(_place(1, 'Huế'), findsOneWidget);
      expect(_place(2, 'Đà Nẵng'), findsOneWidget);
      expect(find.descendant(of: _row(L10n.people), matching: find.text('2 người')), findsOneWidget);
      expect(find.text(_filled), findsOneWidget);
      expect(find.byType(PlanningScreen), findsNothing);
      expect(rig.server.posts, isEmpty);
      expect(rig.planner.starts, isEmpty);
      expect(rig.state.trips, isEmpty);
    });

    testWidgets('"Một mình" điền 1 người', (tester) async {
      await _Rig(tester).pump();
      await _chip(tester, L10n.homePeople, 'Một mình');

      await _compose(tester, 'Đà Lạt');

      expect(find.descendant(of: _row(L10n.people), matching: find.text('1 người')), findsOneWidget);
    });

    testWidgets('TC-03 · không nhận ra nơi: RD-31 trống nơi đến, nói rõ, nút mờ', (tester) async {
      await _Rig(tester).pump();

      await _compose(tester, 'đi biển cho mát');

      expect(find.byType(TripInfoScreen), findsOneWidget);
      expect(
        find.byWidgetPredicate((w) => w is Semantics && (w.properties.label ?? '').startsWith('Điểm đến ')),
        findsNothing,
      );
      expect(find.text(_unknown), findsOneWidget);
      expect(tester.widget<AppButton>(_planAi).onPressed, isNull);
    });

    testWidgets('TC-05 · "Mấy ngày", "Ngân sách", "Nhóm bạn", "Cả nhà" để trống ở RD-31', (tester) async {
      for (final group in ['Nhóm bạn', 'Cả nhà']) {
        await tester.pumpWidget(const SizedBox());
        await _Rig(tester).pump();
        await _chip(tester, L10n.homeDays, '3 ngày');
        await _chip(tester, L10n.homeBudget, 'Tiết kiệm');
        await _chip(tester, L10n.homePeople, group);

        await _compose(tester, 'Đà Lạt');

        expect(find.text(L10n.chooseDates), findsOneWidget, reason: group);
        expect(find.text(L10n.enterAmount), findsOneWidget, reason: group);
        expect(find.descendant(of: _row(L10n.people), matching: find.text(L10n.notChosen)), findsOneWidget, reason: group);
      }
    });

    testWidgets('TC-06 · quay lại khi chưa tạo chuyến: câu kể và ba lựa chọn còn nguyên', (tester) async {
      await _Rig(tester).pump();
      await _chip(tester, L10n.homeDays, '3 ngày');
      await _chip(tester, L10n.homePeople, '2 người');
      await _chip(tester, L10n.homeBudget, 'Tiết kiệm');
      await _compose(tester, 'Đà Lạt, thích cà phê');

      await _tap(tester, find.byType(BackButton));

      expect(find.byType(AlertDialog), findsNothing);
      expect(_anyTripInfo, findsNothing);
      expect(_composerText(tester), 'Đà Lạt, thích cà phê');
      expect(find.text('3 ngày'), findsOneWidget);
      expect(find.text('2 người'), findsOneWidget);
      expect(find.text('Tiết kiệm'), findsOneWidget);

      // RD-31 đã đóng thì bấm lần nữa mở lại được.
      await _tap(tester, _homePlan);
      expect(find.byType(TripInfoScreen), findsOneWidget);
    });

    testWidgets('TC-14 · bấm nhanh hai lần chỉ mở một RD-31', (tester) async {
      await _Rig(tester).pump();
      await _tell(tester, 'Đà Lạt');
      Focus.of(tester.element(find.text(L10n.homePlan))).requestFocus();
      await tester.pump();

      // Chạm lần hai đã bị Navigator nuốt; phím Enter thì không, nên chốt ở Trang chủ mới chặn được.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(_anyTripInfo, findsOneWidget);
    });

    testWidgets('đang có snackbar khác thì câu báo của câu kể vẫn hiện ngay', (tester) async {
      await _Rig(tester).pump();
      ScaffoldMessenger.of(tester.element(find.byType(HomeScreen))).showSnackBar(
        const SnackBar(content: Text(L10n.planningMinimizedToast), duration: Duration(minutes: 1)),
      );
      await tester.pumpAndSettle();

      await _compose(tester, 'Đà Lạt');

      expect(find.text(_filled), findsOneWidget);
      expect(find.text(L10n.planningMinimizedToast), findsNothing);
    });

    testWidgets('TC-21 · nơi ngoài danh sách nhận diện thì chỉ điền nơi nhận ra', (tester) async {
      await _Rig(tester).pump();

      await _compose(tester, 'Huế rồi Lô Lô Chải');

      expect(_place(1, 'Huế'), findsOneWidget);
      expect(
        find.byWidgetPredicate((w) => w is Semantics && (w.properties.label ?? '').startsWith('Điểm đến ')),
        findsOneWidget,
      );
      expect(find.text(_filled), findsOneWidget);
    });

    testWidgets('TC-09 · Trang chủ kết thúc ở "Thử một ý tưởng", không tràn ở 360dp cỡ chữ 100% và 130%', (tester) async {
      for (final scale in [1.0, 1.3]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(const SizedBox());
        await _Rig(tester).pump(size: const Size(1080, 1920));

        final list = find.byType(ListView).first;
        for (var i = 0; i < 6; i++) {
          await tester.drag(list, const Offset(0, -400));
          await tester.pumpAndSettle();
        }

        expect(find.text('Lịch trình mọi người đã đi', skipOffstage: false), findsNothing, reason: '$scale');
        expect(find.text('Dùng lịch này', skipOffstage: false), findsNothing, reason: '$scale');
        // Thẻ ý tưởng là phần cuối, nằm trọn trên thanh đáy.
        final card = find.ancestor(of: find.text('3 ngày, 2 người'), matching: find.byType(InkWell)).first;
        expect(
          tester.getRect(card).bottom,
          lessThanOrEqualTo(tester.getRect(find.byType(AppBottomNav)).top),
          reason: '$scale',
        );
        expect(tester.takeException(), isNull, reason: '$scale');
      }
    });
  });

  group('tạo chuyến từ câu kể', () {
    testWidgets('TC-07 · đúng một POST chuyến, một POST lượt; thu nhỏ về Trang chủ, ô kể trống', (tester) async {
      final rig = _Rig(tester);
      await rig.pump();
      await _chip(tester, L10n.homeDays, '3 ngày');
      await _chip(tester, L10n.homePeople, '2 người');
      await _chip(tester, L10n.homeBudget, 'Tiết kiệm');
      await _compose(tester, 'Đà Nẵng rồi Hội An');
      await _fillDatesAndBudget(tester);
      await _tapFrames(tester, _planAi);

      expect(rig.server.posts, hasLength(1));
      expect((rig.server.posts.single.data as Map)['destinationIds'], [_daNang, _hoiAn]);
      expect(rig.planner.starts, [_tripId]);

      await _tapFrames(tester, find.widgetWithText(AppButton, L10n.planningMinimize));

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(_anyTripInfo, findsNothing);
      _expectComposerEmpty(tester);
      expect(find.text(L10n.tripWaitingAi), findsOneWidget);
      expect(rig.state.trips, isEmpty);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('lượt AI gửi lỗi sau khi chuyến đã tạo: vẫn xoá trống câu kể', (tester) async {
      final rig = _Rig(tester)..planner.startFailure = const NetworkFailure();
      await rig.pump();
      await _compose(tester, 'Đà Nẵng');
      await _fillDatesAndBudget(tester);
      await _tapFrames(tester, _planAi);

      await _systemBack(tester);

      expect(rig.server.posts, hasLength(1));
      expect(_anyTripInfo, findsNothing);
      _expectComposerEmpty(tester);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('TC-08 · "Lưu, lên lịch sau": quay về Trang chủ thì ô kể trống', (tester) async {
      final rig = _Rig(tester);
      await rig.pump();
      await _compose(tester, 'Đà Nẵng');
      await _fillDatesAndBudget(tester);

      await _tap(tester, _saveForLater);
      expect(find.byType(TripsScreen), findsOneWidget);
      await _tap(tester, find.byType(BackButton));

      expect(rig.server.posts, hasLength(1));
      _expectComposerEmpty(tester);
    });

    testWidgets('TC-08 · POST lỗi 500 rồi quay lại: giữ câu kể', (tester) async {
      final rig = _Rig(tester)..server.postReplies.add(_PostReply.serverError);
      await rig.pump();
      await _compose(tester, 'Đà Nẵng');
      await _fillDatesAndBudget(tester);
      await _tap(tester, _saveForLater);
      expect(find.text(_vi.stateErrorMessage), findsOneWidget);

      await _tap(tester, find.byType(BackButton));
      await _tap(tester, find.widgetWithText(AppButton, L10n.discardDraftConfirm));

      expect(_anyTripInfo, findsNothing);
      expect(_composerText(tester), 'Đà Nẵng');
    });

    testWidgets('TC-19 · POST mất mạng ở lại RD-31 đủ dữ liệu; Thử lại cùng key rồi mở RD-61', (tester) async {
      final rig = _Rig(tester)..server.postReplies.add(_PostReply.offline);
      await rig.pump();
      await _compose(tester, 'Đà Nẵng');
      await _fillDatesAndBudget(tester);

      await _tap(tester, _planAi);

      expect(find.byType(TripInfoScreen), findsOneWidget);
      expect(find.byType(PlanningScreen), findsNothing);
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(_place(1, 'Đà Nẵng'), findsOneWidget);
      expect(find.text(L10n.chooseDates), findsNothing);
      expect(find.text('10.000.000 đ'), findsOneWidget);

      await _tapFrames(tester, find.widgetWithText(TextButton, L10n.retry));

      expect(rig.server.posts, hasLength(2));
      expect(rig.server.posts[0].headers['Idempotency-Key'], rig.server.posts[1].headers['Idempotency-Key']);
      expect(find.byType(PlanningScreen), findsOneWidget);
      expect(_anyTripInfo, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('TC-16 · danh mục lỗi lúc vào RD-31, có mạng lại: lên lịch ở lần bấm đầu', (tester) async {
      final rig = _Rig(tester)..server.catalogOffline = true;
      await rig.pump();
      await _compose(tester, 'Đà Nẵng rồi Hội An');
      expect(rig.server.catalogGets, 1);
      rig.server.catalogOffline = false;
      await _fillDatesAndBudget(tester);

      await _tapFrames(tester, _planAi);

      expect(rig.server.catalogGets, 2);
      expect(rig.server.posts, hasLength(1));
      expect(find.byType(PlanningScreen), findsOneWidget);
      expect(find.text(_vi.stateOfflineMessage), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('TC-16 · danh mục lỗi lúc vào RD-31, có mạng lại: lưu ở lần bấm đầu', (tester) async {
      final rig = _Rig(tester)..server.catalogOffline = true;
      await rig.pump();
      await _compose(tester, 'Đà Nẵng rồi Hội An');
      rig.server.catalogOffline = false;
      await _fillDatesAndBudget(tester);

      await _tap(tester, _saveForLater);

      expect(rig.server.posts, hasLength(1));
      expect(find.text(L10n.tripSaved), findsOneWidget);
      expect(find.text(_vi.stateOfflineMessage), findsNothing);
    });

    testWidgets('TC-20 · AI đang bận chuyến khác: vẫn mở RD-31, lên lịch thì báo đợi, lưu được', (tester) async {
      final rig = _Rig(tester);
      final other = TripDraft(destinations: const [Destination(name: 'Huế', province: 'Huế')]);
      final job = PlanningJob(draft: other, trip: rig.state.previewTrip(other), serverTripId: 'trip-b', jobId: 'job-b');
      rig.state.running = job;
      await rig.pump();

      await _compose(tester, 'Đà Nẵng');
      expect(find.byType(TripInfoScreen), findsOneWidget);
      await _fillDatesAndBudget(tester);
      expect(tester.widget<AppButton>(_planAi).onPressed, isNotNull);

      await _tap(tester, _planAi);

      expect(find.text(L10n.planningOtherTrip), findsOneWidget);
      expect(rig.server.posts, isEmpty);
      expect(rig.planner.starts, isEmpty);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await _tap(tester, _saveForLater);

      expect(rig.server.posts, hasLength(1));
      expect(rig.planner.starts, isEmpty);
      expect(find.byType(TripsScreen), findsOneWidget);
      expect(rig.state.running, same(job));
    });
  });

  group('đang gửi chuyến mới (review)', () {
    /// Ba chỗ mở thêm route trên RD-31.
    final spots = <String, Finder Function()>{
      'Ngân sách': () => find.text(L10n.budgetWholeTrip),
      'Ngày đi': () => find.text(L10n.dates),
      'ô thêm điểm đến': () => find.byIcon(Icons.add).first,
    };

    bool somethingOpened() => [
      find.byType(BottomSheet, skipOffstage: false),
      find.byType(DateRangePickerDialog, skipOffstage: false),
      find.byType(WhereScreen, skipOffstage: false),
    ].any((f) => f.evaluate().isNotEmpty);

    /// RD-31 điền đủ, mở từ câu kể.
    Future<_Rig> filled(WidgetTester tester) async {
      final rig = _Rig(tester);
      await rig.pump();
      await _compose(tester, 'Đà Nẵng');
      await _fillDatesAndBudget(tester);
      return rig;
    }

    /// Đúng một chuyến, RD-61 nằm trên Trang chủ, không còn RD-31 hay route nào mở từ nó.
    Future<void> expectReplaced(WidgetTester tester, _Rig rig) async {
      expect(_anyTripInfo, findsNothing);
      expect(somethingOpened(), isFalse);
      expect(find.byType(PlanningScreen), findsOneWidget);
      expect(rig.server.posts, hasLength(1));
      await _systemBack(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(_anyTripInfo, findsNothing);
      await tester.pumpWidget(const SizedBox());
    }

    for (final MapEntry(key: name, value: spot) in spots.entries) {
      testWidgets('chạm "$name" lúc đang gửi: form khoá, máy chủ trả 201 thì RD-61 thay RD-31', (tester) async {
        final rig = await filled(tester);
        final gate = rig.server.postGate = Completer<void>();
        await _tapFrames(tester, _planAi);
        expect(rig.server.posts, hasLength(1));

        await _tapFrames(tester, spot());
        final opened = somethingOpened();
        gate.complete();
        await _frames(tester);

        expect(_anyTripInfo, findsNothing);
        expect(opened, isFalse, reason: 'đang gửi thì form không nhận chạm');
        await expectReplaced(tester, rig);
      });

      testWidgets('"$name" đã mở trước khi gửi: RD-61 vẫn thay đúng RD-31', (tester) async {
        final rig = await filled(tester);
        await _tap(tester, spot());
        expect(somethingOpened(), isTrue);

        // Lệnh gửi tới khi route khác đang nằm trên (hai ngón, lệnh đã xếp hàng): gọi thẳng nút của RD-31.
        tester.widget<AppButton>(find.widgetWithText(AppButton, L10n.homePlan, skipOffstage: false)).onPressed!();
        await _frames(tester);

        await expectReplaced(tester, rig);
      });
    }

    testWidgets('đang gửi: trình đọc màn hình, bàn phím và quay lại đều không tác động', (tester) async {
      final semantics = tester.ensureSemantics();
      final rig = await filled(tester);
      bool tappable(Finder f) => tester.getSemantics(f).getSemanticsData().hasAction(SemanticsAction.tap);
      for (final entry in spots.entries) {
        expect(tappable(entry.value()), isTrue, reason: '${entry.key} trước khi gửi');
      }
      final gate = rig.server.postGate = Completer<void>();
      await _tapFrames(tester, _planAi);

      for (final entry in spots.entries) {
        expect(tappable(entry.value()), isFalse, reason: '${entry.key} đang gửi');
      }
      for (var i = 0; i < 15; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump(const Duration(milliseconds: 100));
        expect(somethingOpened(), isFalse, reason: 'Tab lần ${i + 1}');
      }
      await _tapFrames(tester, find.byType(BackButton));
      await _systemBack(tester);
      expect(find.byType(TripInfoScreen), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);

      gate.complete();
      await _frames(tester);
      expect(_anyTripInfo, findsNothing);
      expect(rig.server.posts, hasLength(1));
      await tester.pumpWidget(const SizedBox());
      semantics.dispose();
    });

    testWidgets('RD-31 đang đóng khi máy chủ trả 201: không mở RD-61, Trang chủ còn nguyên', (tester) async {
      final rig = await filled(tester);
      final gate = rig.server.postGate = Completer<void>();
      await _tapFrames(tester, _planAi);

      // Quay lại đã khoá; chỉ lệnh trong app mới đóng được RD-31 lúc này.
      Navigator.of(tester.element(find.byType(TripInfoScreen))).pop();
      await tester.pump(const Duration(milliseconds: 50));
      gate.complete();
      await _frames(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(PlanningScreen, skipOffstage: false), findsNothing);
      expect(rig.server.posts, hasLength(1));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('tạo lỗi thì form mở khoá lại, còn đủ dữ liệu', (tester) async {
      final rig = await filled(tester);
      rig.server.postReplies.add(_PostReply.serverError);
      final gate = rig.server.postGate = Completer<void>();
      await _tapFrames(tester, _planAi);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      expect(_place(1, 'Đà Nẵng'), findsOneWidget);
      expect(find.text(L10n.chooseDates), findsNothing);
      expect(find.text('10.000.000 đ'), findsOneWidget);
      await _tap(tester, find.text(L10n.budgetWholeTrip));
      expect(find.byType(BottomSheet), findsOneWidget);
    });
  });

  group('tạo chuyến xong thì RD-31 rời ngăn', () {
    testWidgets('TC-17 · ở RD-61 bấm quay lại của máy: về Trang chủ, không còn RD-31', (tester) async {
      final rig = await _toPlanning(tester);

      await _systemBack(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(PlanningScreen, skipOffstage: false), findsNothing);
      expect(_anyTripInfo, findsNothing);
      expect(rig.server.posts, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('TC-17 · ở RD-61 bấm thu nhỏ: về Trang chủ, không còn RD-31', (tester) async {
      final rig = await _toPlanning(tester);

      await _tapFrames(tester, find.byTooltip(L10n.planningMinimize));

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(_anyTripInfo, findsNothing);
      expect(rig.server.posts, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });

    /// Chờ lượt xong và RD-62 tự mở.
    Future<_Rig> toOptions(WidgetTester tester) async {
      final rig = await _toPlanning(tester, status: PlanJobStatus.succeeded);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 1800));
      await _frames(tester);
      expect(find.byType(OptionsScreen), findsOneWidget);
      return rig;
    }

    testWidgets('TC-18 · ở RD-62 bấm quay lại của máy: về Trang chủ, không còn RD-31', (tester) async {
      final rig = await toOptions(tester);

      await _systemBack(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(_anyTripInfo, findsNothing);
      expect(rig.server.posts, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('TC-18 · ở RD-62 bấm đóng: về Trang chủ, không còn RD-31', (tester) async {
      final rig = await toOptions(tester);

      await _tapFrames(tester, find.byTooltip('Đóng, về Trang chủ'));

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(_anyTripInfo, findsNothing);
      expect(rig.server.posts, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('TC-22 · tạo từ RD-11 tới RD-62, quay lại: về RD-11 đã tải lại, không còn RD-31', (tester) async {
      final rig = _Rig(tester)..planner.status = PlanJobStatus.succeeded;
      await rig.pump(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TripsScreen())),
              child: const Text('Mở'),
            ),
          ),
        ),
      );
      await _tap(tester, find.text('Mở'));
      await _tap(tester, find.widgetWithText(AppButton, _vi.tripsPlanWithAi));
      await _tap(tester, find.byIcon(Icons.add).first);
      await _tap(tester, find.widgetWithText(ListTile, 'Đà Nẵng'));
      await _tap(tester, find.byType(AppButton).last);
      await _fillDatesAndBudget(tester);
      await _tapFrames(tester, _planAi);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 1800));
      await _frames(tester);
      expect(find.byType(OptionsScreen), findsOneWidget);
      final getsBeforeBack = rig.server.listGets;

      await _systemBack(tester);

      expect(find.byType(TripsScreen), findsOneWidget);
      expect(_anyTripInfo, findsNothing);
      expect(rig.server.listGets, getsBeforeBack + 1);
      expect(find.byKey(const ValueKey(_tripId)), findsOneWidget);
      expect(rig.server.posts, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });
  });
}
