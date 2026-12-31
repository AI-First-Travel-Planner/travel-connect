// TASK-097 · TC-03 → TC-06: chi phí, chỗ ở và quán ăn của phương án đang xem (RD-62 → RD-63e → RD-64).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/itinerary/presentation/detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary_options/data/dto/plan_option_dto.dart';
import 'package:travel_connect/features/itinerary_options/data/plan_option_mapper.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_options_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_options_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _jobId = '01900000-0000-7000-8000-0000000c0001';

const _estimate = 'Chi phí ước tính';
const _section = 'Ăn uống trong ngày';
const _night = 'Đêm';
const _diningSheet = 'Quán ăn gợi ý';
const _lodgingSheet = 'Chỗ ở gợi ý';

Map<String, dynamic> _eatery(int rank, String name) => {
  'rank': rank,
  'isUsedForCost': rank == 1,
  'place': {
    'id': 'e-$name',
    'name': name,
    'price': {'amountVnd': 60000, 'status': 'known', 'unit': 'per_person'},
  },
  'distance': {'meters': null, 'status': 'unknown'},
};

Map<String, dynamic> _room(String name) => {
  'destinationId': name == 'Khách sạn A' ? 'dest-a' : 'dest-b',
  'choices': [
    {
      'rank': 1,
      'isUsedForCost': true,
      'place': {
        'id': 'l-$name',
        'name': name,
        'price': {'amountVnd': 450000, 'status': 'known', 'unit': 'per_room_night'},
      },
      'distance': {'meters': null, 'status': 'unknown'},
    },
  ],
};

Map<String, dynamic> _group(String category, int? amount, String status) => {
  'category': category,
  'amountVnd': amount,
  'status': status,
  'basedOnTopChoice': false,
  'sources': <Object?>[],
};

/// Ba ngày: ngày 1 ở điểm đến A (3 quán), ngày 2, 3 ở điểm đến B.
Map<String, dynamic> _json(int rank, {int total = 6237000, bool assumed = false}) => {
  'id': 'o-$rank',
  'jobId': _jobId,
  'rank': rank,
  'kind': 'valid',
  'violations': <Object?>[],
  'calendarDays': 3,
  'days': [
    for (final (i, dest) in ['dest-a', 'dest-b', 'dest-b'].indexed)
      {
        'date': '2026-12-0${i + 1}',
        'dayIndex': i + 1,
        'destinationId': dest,
        'activities': [
          {
            'id': 'a-$rank-$i',
            'startTime': '09:00',
            'endTime': '10:00',
            'place': {'id': 'p-$rank-$i', 'type': 'attraction', 'name': 'Nơi $rank-${i + 1}'},
            'isPinned': false,
          },
        ],
        'diningOptions': i == 0 ? [_eatery(1, 'Cao lầu Cô Sáu'), _eatery(2, 'Cơm gà Bà Lành'), _eatery(3, 'Mì Quảng')] : <Object?>[],
      },
  ],
  'lodgingOptions': [_room('Khách sạn A'), _room('Khách sạn B')],
  'costEstimate': {
    'totalVnd': total,
    'budgetVnd': 10000000,
    'isOverBudget': false,
    'overBudgetVnd': 0,
    'isIncomplete': false,
    'excludesIntercityTransport': false,
    'notIncluded': <String>[],
    'travelerCountUsed': assumed ? 1 : 3,
    'isTravelerCountAssumed': assumed,
    'categories': [
      _group('transport', 750000, 'known'),
      _group('lodging', 2400000, 'known'),
      _group('dining', 2160000, 'known'),
      _group('attraction_tickets', null, 'unknown'),
      _group('parking', null, 'not_applicable'),
      _group('contingency', 327000, 'known'),
    ],
  },
};

PlanOption _option(int rank, {int total = 6237000, bool assumed = false}) =>
    PlanOptionDto.fromJson(_json(rank, total: total, assumed: assumed)).toPlanOption();

class _FakeOptions implements PlanOptionsRepository {
  _FakeOptions(this.options);

  final List<PlanOption> options;
  final listIds = <String>[];
  var selects = 0;

  @override
  Future<Result<List<PlanOption>>> list(String jobId) async {
    listIds.add(jobId);
    return Ok(options);
  }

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
  }) async {
    selects++;
    return const Ok(null);
  }
}

TripDraft _draft() => TripDraft(
  destinations: const [Destination(id: '01900000-0000-7000-8000-000000000002', name: 'Đà Nẵng', province: '')],
  start: DateTime(2026, 12, 1),
  end: DateTime(2026, 12, 3),
  budget: 10000000,
);

class _Rig {
  _Rig(this.tester, this.repo);

  final WidgetTester tester;
  final _FakeOptions repo;
  final state = AppState();
  final navigatorKey = GlobalKey<NavigatorState>();

  Future<void> open() async {
    tester.view.physicalSize = const Size(2400, 3200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final job = PlanningJob(draft: _draft(), trip: state.previewTrip(_draft()), serverTripId: _tripId, jobId: _jobId)
      ..done = true
      ..optionCount = repo.options.length;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          planOptionsRepositoryProvider.overrideWithValue(repo),
          tripManageRepositoryProvider.overrideWith((ref, source) => FakeTripManageRepository(seed: const [])),
        ],
        child: AppScope(
          state: state,
          child: MaterialApp(
            navigatorKey: navigatorKey,
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: Text('TRANG CHỦ')),
          ),
        ),
      ),
    );
    navigatorKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => OptionsScreen(job: job)));
    await settle();
  }

  /// Không dùng `pumpAndSettle`: khung xương lấp lánh không dừng.
  Future<void> settle() async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await settle();
    await tester.tap(finder);
    await settle();
  }

  /// Mở thẻ của phương án [rank] rồi "Xem chi tiết" ⇒ RD-63e.
  Future<void> openDetail(int rank) async {
    if (rank > 1) await tap(find.text('Phương án $rank'));
    await tap(find.text(L10n.optionsViewDay).first);
    expect(find.byType(DetailScreen), findsOneWidget);
  }
}

Finder _inSheet(Finder finder) => find.descendant(of: find.byType(BottomSheet), matching: finder);

void main() {
  testWidgets('TC-03: phương án 2 → "Chi phí ước tính" mở RD-64 của chính nó, không có lối sửa, không gọi mạng', (
    tester,
  ) async {
    final repo = _FakeOptions([_option(1), _option(2, total: 4500000), _option(3, total: 7000000)]);
    final rig = _Rig(tester, repo);
    await rig.open();
    await rig.openDetail(2);
    final calls = repo.listIds.length;

    await rig.tap(find.byTooltip(_estimate));

    expect(find.text('4.500.000 đ'), findsOneWidget);
    expect(find.text('6.237.000 đ'), findsNothing);
    // Sáu nhóm của đúng phương án: tên nhóm Lưu trú và số tiền của nhóm.
    expect(find.text('Lưu trú'), findsOneWidget);
    expect(find.text('2.400.000 đ'), findsOneWidget);
    expect(find.byTooltip(_vi.costEditBudget), findsNothing);
    expect(find.bySemanticsLabel(_vi.costEditBudget), findsNothing);
    expect(repo.listIds.length, calls, reason: 'RD-64 của phương án đọc dữ liệu đã có');
    expect(repo.selects, 0);
  });

  testWidgets('TC-04: chưa có số người → "Tạm tính 1 người" chỉ là nhãn, chạm không mở gì', (tester) async {
    final rig = _Rig(tester, _FakeOptions([_option(1, assumed: true)]));
    await rig.open();
    await rig.openDetail(1);
    await rig.tap(find.byTooltip(_estimate));

    expect(find.text(_vi.costAssumedOneTraveler), findsOneWidget);
    expect(find.text(_vi.costEnterTravelers), findsNothing);

    await rig.tap(find.text(_vi.costAssumedOneTraveler));

    expect(find.byType(TripInfoScreen), findsNothing);
    expect(find.text(_vi.costAssumedOneTraveler), findsOneWidget);
    expect(find.byTooltip(_vi.costEditBudget), findsNothing);
  });

  testWidgets('TC-05: RD-63e có mục quán, dòng "Đêm" theo ngày; hai tấm chỉ xem', (tester) async {
    final rig = _Rig(tester, _FakeOptions([_option(1)]));
    await rig.open();
    await rig.openDetail(1);

    // Ngày 1: quán đang dùng để tính, dòng Đêm theo điểm đến A.
    expect(find.text(_section), findsOneWidget);
    expect(find.text('Cao lầu Cô Sáu'), findsOneWidget);
    expect(find.text('Cơm gà Bà Lành'), findsNothing);
    expect(find.text(_night), findsOneWidget);
    expect(find.text('Khách sạn A'), findsOneWidget);

    await rig.tap(find.text('Xem 3 quán gợi ý'));
    expect(_inSheet(find.text(_diningSheet)), findsOneWidget);
    expect(_inSheet(find.text('Cơm gà Bà Lành')), findsOneWidget);
    expect(_inSheet(find.text('Mì Quảng')), findsOneWidget);
    expect(_inSheet(find.byWidgetPredicate((w) => w is Radio || w is Checkbox || w is ListTile)), findsNothing);
    for (final word in ['Đổi', 'Chọn']) {
      expect(_inSheet(find.textContaining(word)), findsNothing, reason: word);
    }
    await rig.tap(_inSheet(find.byTooltip('Đóng')));
    expect(find.byType(BottomSheet), findsNothing);

    await rig.tap(find.text('Khách sạn A'));
    expect(_inSheet(find.text(_lodgingSheet)), findsOneWidget);
    expect(_inSheet(find.byWidgetPredicate((w) => w is Radio || w is Checkbox || w is ListTile)), findsNothing);
    await rig.tap(_inSheet(find.byTooltip('Đóng')));

    // Ngày 2: không có quán, dòng Đêm theo điểm đến B.
    await rig.tap(find.text('${L10n.dayN} 2'));
    expect(find.text(_section), findsNothing);
    expect(find.text('Khách sạn B'), findsOneWidget);
    expect(find.text('Khách sạn A'), findsNothing);

    // Ngày cuối: không ngủ lại.
    await rig.tap(find.text('${L10n.dayN} 3'));
    expect(find.text(_night), findsNothing);
    expect(find.textContaining('Khách sạn'), findsNothing);
  });

  testWidgets('TC-06: savePlan rồi mở chuyến cục bộ → có các nơi, không có mục quán và dòng "Đêm"', (tester) async {
    tester.view.physicalSize = const Size(2400, 3200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final option = _option(1);
    expect(option.days.first.dining, isNotEmpty, reason: 'phương án có quán thì phép thử mới có nghĩa');
    final state = AppState();
    final trip = state.addTrip(_draft());
    state.savePlan(trip, option);

    await tester.pumpWidget(
      ProviderScope(
        child: AppScope(
          state: state,
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ItineraryScreen(trip: trip),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nơi 1-1'), findsOneWidget);
    expect(find.text(_section), findsNothing);
    expect(find.text('Cao lầu Cô Sáu'), findsNothing);
    expect(find.text(_night), findsNothing);
    expect(find.textContaining('Khách sạn'), findsNothing);
  });

  testWidgets('Phương án không kèm chi phí chi tiết: RD-63e ẩn nút, không dựng màn rỗng', (tester) async {
    final full = _option(1);
    final bare = PlanOption(
      name: full.name,
      summary: '',
      estimatedCost: full.estimatedCost,
      who: full.who,
      days: full.days,
      overBudget: false,
      missing: const [],
      serverId: full.serverId,
      jobId: _jobId,
      rank: 1,
    );
    final rig = _Rig(tester, _FakeOptions([bare]));
    await rig.open();
    await rig.openDetail(1);

    expect(find.byTooltip(_estimate), findsNothing);
    expect(find.text('Nơi 1-1'), findsOneWidget);
  });
}
