// TASK-095 · TC-03 → TC-11: RD-64 "Chi phí ước tính" của lịch đã lưu.

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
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
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/cost_estimate_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';
import 'package:travel_connect/features/trip_create/data/remote_trip_edit_repository.dart';
import 'package:travel_connect/features/trip_create/data/trip_edit_api.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/trip_edit_controller.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/sample_plan.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _destId = '01900000-0000-7000-8000-000000000002';

class _Repo implements ItineraryRepository {
  _Repo(this.replies);

  final List<FutureOr<Result<Itinerary>> Function()> replies;
  final loads = <String>[];

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loads.add(tripId);
    return replies.length > 1 ? replies.removeAt(0)() : replies.single();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Máy chủ giả cho RD-31.
class _TripAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async =>
      ResponseBody.fromString(
        jsonEncode({
          'success': true,
          'data': {
            'id': _tripId,
            'version': 4,
            'destinations': [
              {'destinationId': _destId, 'name': 'Đà Nẵng', 'order': 1},
            ],
            'startDate': '2026-12-01',
            'endDate': '2026-12-03',
            'budgetVnd': 10000000,
            'hasItinerary': true,
            'itineraryMismatch': false,
            'planning': null,
          },
        }),
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );

  @override
  void close({bool force = false}) {}
}

final _places = CostSource(name: 'Nguồn dữ liệu địa điểm', updatedAt: DateTime.utc(2026, 10, 20));

/// Dữ liệu TC-01 (ví dụ contract §3.8).
final _groups = [
  const CostGroup(
    category: CostCategory.transport,
    amountVnd: 750000,
    status: CostStatus.known,
    sources: [CostSource(name: 'Dịch vụ tuyến đường')],
  ),
  CostGroup(
    category: CostCategory.lodging,
    amountVnd: 2400000,
    status: CostStatus.known,
    basedOnTopChoice: true,
    sources: [_places],
  ),
  CostGroup(
    category: CostCategory.dining,
    amountVnd: 2160000,
    status: CostStatus.known,
    basedOnTopChoice: true,
    sources: [_places],
  ),
  CostGroup(
    category: CostCategory.attractionTickets,
    amountVnd: 360000,
    status: CostStatus.partial,
    sources: [_places],
  ),
  const CostGroup(category: CostCategory.parking, amountVnd: null, status: CostStatus.notApplicable),
  const CostGroup(category: CostCategory.contingency, amountVnd: 567000, status: CostStatus.known),
];

CostEstimate _cost({
  int total = 6237000,
  int budget = 10000000,
  int over = 0,
  bool incomplete = true,
  bool noIntercity = false,
  int people = 3,
  bool assumed = false,
  List<CostGroup>? groups,
}) => CostEstimate(
  totalVnd: total,
  budgetVnd: budget,
  isOverBudget: over > 0,
  overBudgetVnd: over,
  isIncomplete: incomplete,
  excludesIntercityTransport: noIntercity,
  travelerCountUsed: people,
  isTravelerCountAssumed: assumed,
  groups: groups ?? _groups,
);

CostEstimate _overCost({bool noIntercity = false}) =>
    _cost(total: 1175000, budget: 1000000, over: 175000, noIntercity: noIntercity);

Itinerary _itinerary(CostEstimate? cost) => Itinerary(
  tripId: _tripId,
  version: 4,
  costEstimate: cost,
  days: [
    for (var i = 1; i <= 3; i++)
      ItineraryDay(
        date: DateTime(2026, 12, i),
        dayIndex: i,
        destinationId: _destId,
        activities: const [],
        legs: const [],
      ),
  ],
);

Widget _host(Widget home, {required _Repo repo, AppState? state, double textScale = 1}) {
  final client = ApiClient(
    baseUrl: 'https://api.test',
    tokens: StaticAccessTokenSource('id-token'),
    adapter: _TripAdapter(),
  );
  addTearDown(client.close);
  return ProviderScope(
    retry: (_, _) => null,
    overrides: [
      itineraryRepositoryProvider.overrideWithValue(repo),
      tripEditRepositoryProvider.overrideWithValue(RemoteTripEditRepository(api: TripEditApi(client))),
      communityNavigatorProvider.overrideWithValue(FakeCommunityNavigator()),
      tripManageRepositoryProvider.overrideWith((ref, _) => RemoteTripManageRepository(api: TripManageApi(client))),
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
        home: home,
      ),
    ),
  );
}

const _screen = CostEstimateScreen(tripId: _tripId);

void _test(String description, Future<void> Function(WidgetTester) body, {Size size = const Size(800, 1200)}) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

Future<_Repo> _open(WidgetTester tester, CostEstimate? cost) async {
  final repo = _Repo([() => Ok(_itinerary(cost))]);
  await tester.pumpWidget(_host(_screen, repo: repo));
  await tester.pumpAndSettle();
  return repo;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _pumpFor(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

const _noIntercity = 'Chưa gồm chi phí di chuyển liên tỉnh';
const _assumed = 'Tạm tính 1 người';
const _stale = 'Chi phí có thể đã cũ.';

void main() {
  _test('TC-03: khối tổng, ngân sách và các nhóm với dữ liệu contract', (tester) async {
    await _open(tester, _cost());

    for (final text in [
      'Chi phí ước tính',
      '3 người, 3 ngày',
      '6.237.000 đ',
      'Ước tính chưa đủ',
      'Trong ngân sách',
      'Còn 3.763.000 đ',
      '360.000 đ',
      'Có khoản chưa gồm',
      'Chi phí ước tính, không phải giá đặt dịch vụ.',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Gửi xe'), findsNothing);
    expect(find.text(_noIntercity), findsNothing);
    expect(find.text(_assumed), findsNothing);
    final tops = [
      for (final name in ['Di chuyển', 'Lưu trú', 'Ăn uống', 'Vé tham quan', 'Dự phòng'])
        tester.getTopLeft(find.text(name)).dy,
    ];
    expect(tops, [...tops]..sort());
  });

  _test('TC-03: đủ giá thì không có nhãn "Ước tính chưa đủ"; hết đúng ngân sách ghi "Còn 0 đ"', (tester) async {
    await _open(tester, _cost(total: 10000000, incomplete: false));

    expect(find.text('Ước tính chưa đủ'), findsNothing);
    expect(find.text('Còn 0 đ'), findsOneWidget);
  });

  _test('TC-04: vượt ngân sách', (tester) async {
    await _open(tester, _overCost());

    expect(find.text('Vượt ngân sách 175.000 đ'), findsOneWidget);
    expect(find.text('Ngân sách 1.000.000 đ'), findsOneWidget);
    expect(find.text('Trong ngân sách'), findsNothing);
    expect(find.textContaining('Còn '), findsNothing);
    expect(find.textContaining('AI'), findsNothing);
  });

  group('TC-05 · chưa gồm liên tỉnh', () {
    _test('không vượt', (tester) async {
      await _open(tester, _cost(noIntercity: true));

      expect(find.text(_noIntercity), findsNWidgets(2));
      expect(find.text('Phần đã tính nằm trong ngân sách'), findsOneWidget);
      expect(find.text('Trong ngân sách'), findsNothing);
    });

    _test('vượt', (tester) async {
      await _open(tester, _overCost(noIntercity: true));

      expect(find.text(_noIntercity), findsNWidgets(2));
      expect(find.text('Vượt ngân sách 175.000 đ'), findsOneWidget);
      expect(find.text('Phần đã tính nằm trong ngân sách'), findsNothing);
    });
  });

  group('TC-06 · thiếu khác 0', () {
    for (final status in [CostStatus.unknown, CostStatus.partial]) {
      _test('${status.name} không có số: "chưa gồm", không có 0 đ', (tester) async {
        await _open(
          tester,
          _cost(groups: [CostGroup(category: CostCategory.lodging, amountVnd: null, status: status)]),
        );

        expect(find.text('Lưu trú'), findsOneWidget);
        expect(find.text('chưa gồm'), findsOneWidget);
        expect(find.text('0 đ'), findsNothing);
        expect(find.text('Có khoản chưa gồm'), findsNothing);
      });
    }

    _test('known bằng 0: "0 đ"', (tester) async {
      await _open(
        tester,
        _cost(
          groups: const [CostGroup(category: CostCategory.attractionTickets, amountVnd: 0, status: CostStatus.known)],
        ),
      );

      expect(find.text('0 đ'), findsOneWidget);
      expect(find.text('chưa gồm'), findsNothing);
    });
  });

  group('TC-07 · sửa ở RD-31', () {
    _test('"Tạm tính 1 người" mở RD-31; quay lại đọc một lần, số mới', (tester) async {
      final reread = Completer<Result<Itinerary>>();
      final repo = _Repo([
        () => Ok(_itinerary(_cost(total: 2100000, people: 1, assumed: true))),
        () => reread.future,
      ]);
      await tester.pumpWidget(_host(_screen, repo: repo));
      await tester.pumpAndSettle();
      expect(find.text('Nhập số người để tính đúng hơn'), findsOneWidget);

      await _tap(tester, find.text(_assumed));
      final form = tester.widget<TripInfoScreen>(find.byType(TripInfoScreen));
      expect(form.tripId, _tripId);

      await tester.tap(find.byType(BackButton));
      await _pumpFor(tester);
      // Đang đọc lại: số cũ kèm thanh tiến trình.
      expect(find.text('2.100.000 đ'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      reread.complete(Ok(_itinerary(_cost())));
      await tester.pumpAndSettle();
      expect(repo.loads, [_tripId, _tripId]);
      expect(find.text('6.237.000 đ'), findsOneWidget);
      expect(find.text('3 người, 3 ngày'), findsOneWidget);
      expect(find.text(_assumed), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    _test('bút "Sửa ngân sách" mở RD-31; quay lại đọc một lần', (tester) async {
      final repo = await _open(tester, _cost());

      await _tap(tester, find.bySemanticsLabel('Sửa ngân sách'));
      expect(tester.widget<TripInfoScreen>(find.byType(TripInfoScreen)).tripId, _tripId);
      await _tap(tester, find.byType(BackButton));

      expect(find.byType(CostEstimateScreen), findsOneWidget);
      expect(repo.loads, [_tripId, _tripId]);
    });
  });

  group('TC-08 · đọc lại sau RD-31 bị lỗi', () {
    Future<_Repo> editAndBack(WidgetTester tester, List<Result<Itinerary>> rereads) async {
      final repo = _Repo([
        () => Ok(_itinerary(_cost())),
        for (final r in rereads) () => r,
      ]);
      // Mở như từ RD-63 để màn có nút quay lại.
      await tester.pumpWidget(_host(const Scaffold(), repo: repo));
      unawaited(
        tester.state<NavigatorState>(find.byType(Navigator)).push(MaterialPageRoute<void>(builder: (_) => _screen)),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.bySemanticsLabel('Sửa ngân sách'));
      await _tap(tester, find.byType(BackButton));
      return repo;
    }

    _test('mất mạng: số cũ kèm banner; Thử lại xong thì số mới, banner mất', (tester) async {
      final repo = await editAndBack(tester, [
        const Err(OfflineFailure()),
        Ok(_itinerary(_cost(total: 7000000))),
      ]);
      expect(find.text('6.237.000 đ'), findsOneWidget);
      expect(find.text(_stale), findsOneWidget);

      await _tap(tester, find.text(_vi.stateRetry));

      expect(repo.loads, hasLength(3));
      expect(find.text('7.000.000 đ'), findsOneWidget);
      expect(find.text(_stale), findsNothing);
    });

    _test('đang Thử lại mà mở RD-31 rồi quay lại: đọc thêm một lần, không giữ số trước khi sửa', (tester) async {
      final early = Completer<Result<Itinerary>>();
      final repo = _Repo([
        () => Ok(_itinerary(_cost())),
        () => const Err(OfflineFailure()),
        () => early.future,
        () => Ok(_itinerary(_cost(total: 7000000))),
      ]);
      await tester.pumpWidget(_host(_screen, repo: repo));
      await tester.pumpAndSettle();
      await _tap(tester, find.bySemanticsLabel('Sửa ngân sách'));
      await _tap(tester, find.byType(BackButton));

      await tester.tap(find.text(_vi.stateRetry));
      await _pumpFor(tester);
      await tester.tap(find.bySemanticsLabel('Sửa ngân sách'));
      await _pumpFor(tester);
      await tester.tap(find.byType(BackButton));
      await _pumpFor(tester);
      early.complete(Ok(_itinerary(_cost())));
      await tester.pumpAndSettle();

      expect(repo.loads, hasLength(4));
      expect(find.text('7.000.000 đ'), findsOneWidget);
    });

    for (final (code, message) in [('TRIP_NOT_FOUND', _vi.tripNotFound), ('ITINERARY_NOT_FOUND', L10n.tripIdle)]) {
      _test('$code: chỉ còn câu báo, bỏ số cũ', (tester) async {
        await editAndBack(tester, [Err(ApiFailure(code: code))]);

        expect(find.text(message), findsOneWidget);
        expect(find.text('6.237.000 đ'), findsNothing);
        expect(find.text(_stale), findsNothing);
        expect(find.text(_vi.stateRetry), findsNothing);
        expect(find.byType(BackButton), findsOneWidget);
      });
    }
  });

  group('Review · số cũ không được hiện như số mới', () {
    const plan = ItineraryScreen.server(tripId: _tripId, title: 'Đà Nẵng', city: 'Đà Nẵng');

    Future<void> openFromMenu(WidgetTester tester, String item) async {
      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      await _tap(tester, find.text(item));
    }

    Future<void> back(WidgetTester tester) => _tap(tester, find.byType(BackButton));

    _test('RD-63 đọc lại lỗi mà còn lịch: mở RD-64 vẫn hiện số cũ kèm banner, Thử lại được', (tester) async {
      final repo = _Repo([
        () => Ok(_itinerary(_cost())),
        () => const Err(OfflineFailure()),
        () => Ok(_itinerary(_cost(total: 7000000))),
      ]);
      await tester.pumpWidget(_host(plan, repo: repo));
      await tester.pumpAndSettle();
      await openFromMenu(tester, _vi.itineraryMenuManage);
      await back(tester);

      await openFromMenu(tester, _vi.itineraryMenuEstimate);
      expect(find.text('6.237.000 đ'), findsOneWidget);
      expect(find.text(_stale), findsOneWidget);
      expect(find.byType(StateView), findsNothing, reason: 'không phải lỗi toàn màn; snackbar là của RD-63');

      await _tap(tester, find.text(_vi.stateRetry));
      expect(repo.loads, hasLength(3));
      expect(find.text('7.000.000 đ'), findsOneWidget);
      expect(find.text(_stale), findsNothing);
    });

    for (final leaveEarly in [false, true]) {
      _test('đọc lại lỗi ${leaveEarly ? 'sau khi đã rời màn' : 'rồi rời màn'}: mở lại vẫn báo có thể đã cũ', (
        tester,
      ) async {
        final reread = Completer<Result<Itinerary>>();
        final repo = _Repo([() => Ok(_itinerary(_cost())), () => reread.future]);
        await tester.pumpWidget(_host(plan, repo: repo));
        await tester.pumpAndSettle();
        await openFromMenu(tester, _vi.itineraryMenuEstimate);
        await _tap(tester, find.bySemanticsLabel('Sửa ngân sách'));
        await tester.tap(find.byType(BackButton));
        await _pumpFor(tester);
        if (leaveEarly) {
          await tester.tap(find.byType(BackButton));
          await _pumpFor(tester);
        }
        reread.complete(const Err(OfflineFailure()));
        await tester.pumpAndSettle();
        if (!leaveEarly) await back(tester);

        await openFromMenu(tester, _vi.itineraryMenuEstimate);

        expect(find.text('6.237.000 đ'), findsOneWidget);
        expect(find.text(_stale), findsOneWidget);
      });
    }

    // BUG-031: lần đọc do nơi khác, hoặc do lần mở RD-64 trước, bắt đầu.
    SavedItineraryController controllerOf(WidgetTester tester) => ProviderScope.containerOf(
      tester.element(find.byType(ItineraryScreen, skipOffstage: false)),
    ).read(savedItineraryProvider(_tripId).notifier);

    Future<void> reopenWhileReading(WidgetTester tester) async {
      await tester.tap(find.byTooltip(_vi.itineraryTripOptions));
      await _pumpFor(tester);
      await tester.tap(find.text(_vi.itineraryMenuEstimate));
      await _pumpFor(tester);
    }

    for (final (name, start) in <(String, void Function(WidgetTester))>[
      ('tấm Thêm địa điểm đang đọc lại', (tester) => unawaited(controllerOf(tester).reload())),
      (
        'RD-63 đang đọc lại',
        (tester) => ProviderScope.containerOf(
          tester.element(find.byType(ItineraryScreen)),
        ).invalidate(savedItineraryProvider(_tripId)),
      ),
    ]) {
      _test('BUG-031 · $name từ trước khi sửa RD-31: quay lại vẫn đọc thêm một lần, hiện số mới', (tester) async {
        final before = Completer<Result<Itinerary>>();
        final repo = _Repo([
          () => Ok(_itinerary(_cost())),
          () => before.future,
          () => Ok(_itinerary(_cost(total: 7000000))),
        ]);
        await tester.pumpWidget(_host(plan, repo: repo));
        await tester.pumpAndSettle();
        start(tester);
        await _pumpFor(tester);
        await reopenWhileReading(tester);
        await tester.tap(find.bySemanticsLabel('Sửa ngân sách'));
        await _pumpFor(tester);
        await tester.tap(find.byType(BackButton));
        await _pumpFor(tester);

        before.complete(Ok(_itinerary(_cost())));
        await tester.pumpAndSettle();

        expect(repo.loads, hasLength(3));
        expect(find.text('7.000.000 đ'), findsOneWidget);
        expect(find.text(_stale), findsNothing);
      });
    }

    _test('BUG-031 · mở lại RD-64 khi lần đọc còn treo: có thanh đang đọc, lỗi thì báo ngay, Thử lại được', (
      tester,
    ) async {
      final reread = Completer<Result<Itinerary>>();
      final repo = _Repo([
        () => Ok(_itinerary(_cost())),
        () => reread.future,
        () => Ok(_itinerary(_cost(total: 7000000))),
      ]);
      await tester.pumpWidget(_host(plan, repo: repo));
      await tester.pumpAndSettle();
      await openFromMenu(tester, _vi.itineraryMenuEstimate);
      await _tap(tester, find.bySemanticsLabel('Sửa ngân sách'));
      await tester.tap(find.byType(BackButton));
      await _pumpFor(tester);
      await tester.tap(find.byType(BackButton));
      await _pumpFor(tester);
      await reopenWhileReading(tester);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      reread.complete(const Err(OfflineFailure()));
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('6.237.000 đ'), findsOneWidget);
      expect(find.text(_stale), findsOneWidget);

      await _tap(tester, find.text(_vi.stateRetry));
      expect(find.text('7.000.000 đ'), findsOneWidget);
      expect(find.text(_stale), findsNothing);
    });

    _test('BUG-031 · đang có banner mà nơi khác đọc lại: khoá Thử lại, có bản mới thì bỏ banner', (tester) async {
      final other = Completer<Result<Itinerary>>();
      final repo = _Repo([
        () => Ok(_itinerary(_cost())),
        () => const Err(OfflineFailure()),
        () => other.future,
      ]);
      await tester.pumpWidget(_host(plan, repo: repo));
      await tester.pumpAndSettle();
      await controllerOf(tester).reload();
      await openFromMenu(tester, _vi.itineraryMenuEstimate);
      expect(find.text(_stale), findsOneWidget);

      unawaited(controllerOf(tester).reload());
      await _pumpFor(tester);
      expect(tester.widget<TextButton>(find.widgetWithText(TextButton, _vi.stateRetry)).onPressed, isNull);

      other.complete(Ok(_itinerary(_cost(total: 7000000))));
      await tester.pumpAndSettle();
      expect(find.text('7.000.000 đ'), findsOneWidget);
      expect(find.text(_stale), findsNothing);
    });

    _test('đọc lại thấy lịch không còn ngày nào: như chưa có lịch, không hiện "0 ngày"', (tester) async {
      await tester.pumpWidget(
        _host(
          _screen,
          repo: _Repo([
            () => Ok(Itinerary(tripId: _tripId, version: 5, days: const [], costEstimate: _cost())),
          ]),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(L10n.tripIdle), findsOneWidget);
      expect(find.textContaining('0 ngày'), findsNothing);
    });
  });

  group('Review · thanh chia màu', () {
    const groups = [
      CostGroup(category: CostCategory.transport, amountVnd: 300000, status: CostStatus.known),
      CostGroup(category: CostCategory.lodging, amountVnd: 700000, status: CostStatus.known),
      CostGroup(category: CostCategory.dining, amountVnd: null, status: CostStatus.unknown),
    ];
    final bar = find.byKey(const Key('cost-bar'));
    Finder segment(CostCategory category) => find.byKey(ValueKey('cost-bar-${category.name}'));

    _test('trong ngân sách: cả thanh là ngân sách, không có vạch', (tester) async {
      await _open(tester, _cost(total: 1000000, budget: 2000000, groups: groups));

      final full = tester.getRect(bar);
      expect(tester.getRect(segment(CostCategory.transport)).width / full.width, closeTo(0.15, 0.01));
      expect((tester.getRect(segment(CostCategory.lodging)).right - full.left) / full.width, closeTo(0.5, 0.01));
      expect(segment(CostCategory.dining), findsNothing);
      expect(find.byKey(const Key('cost-bar-budget')), findsNothing);
    });

    _test('vượt: các nhóm kín thanh, vạch ở mức ngân sách', (tester) async {
      await _open(tester, _cost(total: 1000000, budget: 800000, over: 200000, groups: groups));

      final full = tester.getRect(bar);
      expect(tester.getRect(segment(CostCategory.lodging)).right, closeTo(full.right, 0.01));
      final marker = tester.getRect(find.byKey(const Key('cost-bar-budget')));
      expect((marker.left - full.left) / full.width, closeTo(0.8, 0.01));
    });
  });

  group('TC-09 · lối vào từ menu RD-63', () {
    _test('lịch trên máy chủ: mở RD-64, không GET thêm', (tester) async {
      final repo = _Repo([() => Ok(_itinerary(_cost()))]);
      await tester.pumpWidget(
        _host(const ItineraryScreen.server(tripId: _tripId, title: 'Đà Nẵng', city: 'Đà Nẵng'), repo: repo),
      );
      await tester.pumpAndSettle();

      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      await _tap(tester, find.text(_vi.itineraryMenuEstimate));

      expect(find.byType(CostEstimateScreen), findsOneWidget);
      expect(find.text('6.237.000 đ'), findsOneWidget);
      expect(repo.loads, [_tripId]);
    });

    _test('chuyến cục bộ: vẫn mở màn chờ RD-64', (tester) async {
      final state = AppState();
      final draft = TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: DateTime(2026, 12, 20),
        end: DateTime(2026, 12, 21),
        people: 2,
      );
      final trip = state.addTrip(draft);
      state.savePlan(trip, samplePlan(draft).first);
      final repo = _Repo([() => Ok(_itinerary(_cost()))]);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), repo: repo, state: state));
      await tester.pumpAndSettle();

      await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
      await _tap(tester, find.text(_vi.itineraryMenuEstimate));

      expect(tester.widget<PlaceholderScreen>(find.byType(PlaceholderScreen)).code, 'RD-64');
      expect(repo.loads, isEmpty);
    });
  });

  group('TC-10 · trạng thái', () {
    _test('đang tải: khung xương, chưa có số', (tester) async {
      final gate = Completer<Result<Itinerary>>();
      await tester.pumpWidget(_host(_screen, repo: _Repo([() => gate.future])));
      await _pumpFor(tester);

      expect(find.bySemanticsLabel(_vi.stateLoading), findsOneWidget);
      expect(find.textContaining(' đ'), findsNothing);

      gate.complete(Ok(_itinerary(_cost())));
      await tester.pumpAndSettle();
      expect(find.text('6.237.000 đ'), findsOneWidget);
    });

    for (final (name, failure, message) in <(String, Failure, String)>[
      ('lỗi máy chủ', const ServerFailure(correlationId: 'req-1'), _vi.stateErrorMessage),
      ('mất mạng', const OfflineFailure(), _vi.stateOfflineMessage),
    ]) {
      _test('$name: câu lỗi, Thử lại đọc lại được', (tester) async {
        final repo = _Repo([() => Err(failure), () => Ok(_itinerary(_cost()))]);
        await tester.pumpWidget(_host(_screen, repo: repo));
        await tester.pumpAndSettle();
        expect(find.text(message), findsOneWidget);
        expect(
          find.text(_vi.stateErrorReference('req-1')),
          failure is ServerFailure ? findsOneWidget : findsNothing,
        );

        await _tap(tester, find.text(_vi.stateRetry));

        expect(repo.loads, hasLength(2));
        expect(find.text('6.237.000 đ'), findsOneWidget);
      });
    }

    _test('không có costEstimate: "chưa xác định"; Thử lại lỗi thì báo lỗi, có số thì hiện', (tester) async {
      final repo = _Repo([
        () => Ok(_itinerary(null)),
        () => const Err(OfflineFailure()),
        () => Ok(_itinerary(_cost())),
      ]);
      await tester.pumpWidget(_host(_screen, repo: repo));
      await tester.pumpAndSettle();
      expect(find.text('Chi phí ước tính: chưa xác định'), findsOneWidget);
      expect(find.text('0 đ'), findsNothing);

      await _tap(tester, find.text(_vi.stateRetry));
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);

      await _tap(tester, find.text(_vi.stateRetry));
      expect(repo.loads, hasLength(3));
      expect(find.text('6.237.000 đ'), findsOneWidget);
    });

    for (final (name, cost) in [
      ('trong ngân sách', _cost(noIntercity: true, assumed: true)),
      ('vượt', _overCost(noIntercity: true)),
    ]) {
      _test('cỡ chữ 130% ở 360dp, $name: không tràn, vùng chạm ≥48dp', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_screen, repo: _Repo([() => Ok(_itinerary(cost))]), textScale: 1.3));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await tester.scrollUntilVisible(find.text('Lưu trú'), 100, scrollable: find.byType(Scrollable).first);
        await _tap(tester, find.text('Lưu trú'));
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        handle.dispose();
      }, size: const Size(360, 720));
    }

    _test('cỡ chữ 130% ở 360dp, banner số cũ: không tràn, vùng chạm ≥48dp', (tester) async {
      final handle = tester.ensureSemantics();
      final repo = _Repo([() => Ok(_itinerary(null)), () => Ok(_itinerary(_cost())), () => const Err(OfflineFailure())]);
      await tester.pumpWidget(_host(_screen, repo: repo, textScale: 1.3));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(_vi.stateRetry));
      await tester.scrollUntilVisible(
        find.bySemanticsLabel('Sửa ngân sách'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await _tap(tester, find.bySemanticsLabel('Sửa ngân sách'));
      await _tap(tester, find.byType(BackButton));
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 900));
      await tester.pumpAndSettle();

      expect(find.text(_stale), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    }, size: const Size(360, 720));
  });

  group('TC-11 · mở nhóm', () {
    const basis = 'Tính theo lựa chọn dùng để tính chi phí';
    const placesLine = 'Nguồn: Nguồn dữ liệu địa điểm, cập nhật 20/10/2026';

    _test('mỗi lúc mở một nhóm; cách tính và nguồn đúng nhóm', (tester) async {
      await _open(tester, _cost());
      expect(find.text(basis), findsNothing);

      await _tap(tester, find.text('Lưu trú'));
      expect(find.text(basis), findsOneWidget);
      expect(find.text(placesLine), findsOneWidget);

      await _tap(tester, find.text('Di chuyển'));
      expect(find.text(basis), findsNothing);
      expect(find.text(placesLine), findsNothing);
      expect(find.text('Chưa tính đường từ nhà tới điểm đến và về.'), findsOneWidget);
      expect(find.text('Nguồn: Dịch vụ tuyến đường'), findsOneWidget);

      await _tap(tester, find.text('Dự phòng'));
      expect(find.text('Nguồn: Dịch vụ tuyến đường'), findsNothing);
      expect(find.text('10% các khoản đã biết, làm tròn lên 1.000 đ.'), findsOneWidget);

      await _tap(tester, find.text('Dự phòng'));
      expect(find.text('10% các khoản đã biết, làm tròn lên 1.000 đ.'), findsNothing);
    });

    _test('không có cách tính và nguồn: không mũi tên, chạm không mở', (tester) async {
      await _open(
        tester,
        _cost(groups: const [CostGroup(category: CostCategory.dining, amountVnd: null, status: CostStatus.unknown)]),
      );
      expect(find.byIcon(Icons.expand_more), findsNothing);

      await _tap(tester, find.text('Ăn uống'));

      expect(find.byIcon(Icons.expand_less), findsNothing);
      expect(find.textContaining('Nguồn:'), findsNothing);
    });

    _test('trình đọc màn hình: một dòng đọc tên, số tiền và trạng thái mở', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester, _cost());
      final row = find.bySemanticsLabel(RegExp(r'Lưu trú\s+2\.400\.000 đ'));

      expect(tester.getSemantics(row), isSemantics(isButton: true, hasExpandedState: true, isExpanded: false));
      await _tap(tester, find.text('Lưu trú'));
      expect(tester.getSemantics(row), isSemantics(isButton: true, hasExpandedState: true, isExpanded: true));
      handle.dispose();
    });
  });
}
