// TASK-096 · TC-03 → TC-09: mục "Ăn uống trong ngày", dòng "Đêm" và hai tấm lựa chọn ở RD-63.
// TASK-166 · TC-T166-4 → 9: đổi chỗ ở trong tấm "Chỗ ở gợi ý".

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/stay_choices/domain/stay_choices.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/itinerary/data/dto/itinerary_dto.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/itinerary/presentation/detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_plan_days.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/stay_choices_section.dart';
import 'package:travel_connect/features/itinerary/presentation/timeline_row.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';

import '../../../support/sample_plan.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripId = '01900000-0000-7000-8000-0000000b0001';

const _section = 'Ăn uống trong ngày';
const _used = 'Dùng để tính chi phí';
const _night = 'Đêm';
const _diningSheet = 'Quán ăn gợi ý';
const _lodgingSheet = 'Chỗ ở gợi ý';
const _noLodging = 'Chỗ ở: chưa xác định';
const _noPrice = 'Giá: chưa xác định';
const _noRating = 'Đánh giá: chưa xác định';
const _noDistance = 'Khoảng cách: chưa xác định';

class _Repo implements ItineraryRepository {
  _Repo(this.replies);

  final List<FutureOr<Result<Itinerary>> Function()> replies;

  @override
  Future<Result<Itinerary>> load(String tripId) async =>
      replies.length > 1 ? replies.removeAt(0)() : replies.single();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _choice(
  int rank,
  String name, {
  bool used = false,
  int? price,
  String? unit = 'per_person',
  double? rating,
  int? ratingCount,
}) => {
  'rank': rank,
  'isUsedForCost': used,
  'place': {
    'id': 'p-$name',
    'name': name,
    'price': {'amountVnd': price, 'status': price == null ? 'unknown' : 'known', 'unit': unit},
    'rating': rating,
    'ratingCount': ratingCount,
  },
  'distance': {'meters': null, 'status': 'unknown'},
};

Map<String, dynamic> _room(int rank, String name, {bool used = false, int? price}) =>
    _choice(rank, name, used: used, price: price, unit: 'per_room_night');

Map<String, dynamic> _day(int index, {String destination = 'A', List<Object> dining = const [], bool withStop = false}) => {
  'date': '2026-12-0$index',
  'dayIndex': index,
  'destinationId': destination,
  'activities': [
    if (withStop)
      {
        'id': 'a-$index',
        'date': '2026-12-0$index',
        'startTime': '10:00',
        'endTime': '11:00',
        'place': {'id': 'p-chua', 'type': 'attraction', 'name': 'Chùa Linh Ứng'},
        'isPinned': false,
      },
  ],
  'legs': <Object>[],
  'diningOptions': dining,
};

Itinerary _itinerary(
  List<Map<String, dynamic>> days, {
  Map<String, List<Object>> lodging = const {},
  int version = 4,
  int? totalVnd,
}) =>
    ItineraryDto.fromJson({
      'tripId': _tripId,
      'version': version,
      'days': days,
      'lodgingOptions': [
        for (final MapEntry(:key, :value) in lodging.entries) {'destinationId': key, 'choices': value},
      ],
      if (totalVnd != null) 'costEstimate': {'totalVnd': totalVnd, 'budgetVnd': 10000000, 'travelerCountUsed': 2},
    }).toDomain();

/// Máy chủ giả nhận `lodgingOptions` của `PUT` (`itinerary-api.md` §2.8): thay danh sách của điểm đến được gửi, hạng 1
/// dùng để tính chi phí, `version` tăng 1. Tổng chi phí bằng giá chỗ ở đang dùng của điểm đến đầu tiên.
class _LodgingServer implements ItineraryRepository, ItinerarySaveRepository {
  _LodgingServer(this.days, Map<String, List<Map<String, dynamic>>> lodging) : _lodging = {...lodging};

  final List<Map<String, dynamic>> days;
  final Map<String, List<Map<String, dynamic>>> _lodging;
  final puts = <ItinerarySaveDraft>[];
  var loads = 0;
  var version = 4;

  /// Lỗi của các lần `PUT` kế tiếp; lịch không đổi.
  final failures = <Failure>[];

  /// Có thì lần `PUT` chờ tới khi xong.
  Completer<void>? gate;

  late final _rooms = {
    for (final rooms in _lodging.values)
      for (final room in rooms) (room['place'] as Map)['id'] as String: room,
  };

  Itinerary get _current => _itinerary(
    days,
    lodging: _lodging,
    version: version,
    totalVnd: ((_lodging.values.first.first['place'] as Map)['price'] as Map)['amountVnd'] as int?,
  );

  /// Danh sách chỗ ở máy chủ nhận cho [destination], theo thứ hạng.
  void put(String destination, List<String> ids) {
    version++;
    _lodging[destination] = [
      for (final (i, id) in ids.indexed) {..._rooms[id]!, 'rank': i + 1, 'isUsedForCost': i == 0},
    ];
  }

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loads++;
    return Ok(_current);
  }

  @override
  Future<Result<Itinerary>> saveActivities(String tripId, ItinerarySaveDraft draft) async {
    puts.add(draft);
    await gate?.future;
    if (failures.isNotEmpty) return Err(failures.removeAt(0));
    for (final l in draft.lodgingOptions ?? const []) {
      put(l.destinationId, l.placeIds);
    }
    return Ok(_current);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Bốn ngày: ba ngày đầu ở A (ba chỗ ở), ngày cuối ở B.
_LodgingServer _fourDays() => _LodgingServer(
  [_day(1, withStop: true), _day(2), _day(3), _day(4, destination: 'B')],
  {
    'A': [
      _room(1, 'Khách sạn A1', used: true, price: 600000),
      _room(2, 'Homestay A2', price: 400000),
      _room(3, 'Nhà nghỉ A3', price: 250000),
    ],
    'B': [_room(1, 'Khách sạn B', used: true, price: 700000)],
  },
);

/// Danh sách chỗ ở trong từng thân `PUT`: điểm đến và các `placeId` theo thứ hạng.
List<List<List<Object>>> _sentLodging(_LodgingServer server) => [
  for (final draft in server.puts)
    [for (final l in draft.lodgingOptions ?? const []) [l.destinationId, l.placeIds]],
];

final _threeEateries = [
  _choice(1, 'Cà phê Sông Hàn', price: 40000),
  _choice(2, 'Cao lầu Cô Sáu', used: true, price: 60000, rating: 4.6, ratingCount: 1284),
  _choice(3, 'Mì Quảng Chú Năm'),
];

Widget _host(Widget home, {_Repo? repo, _LodgingServer? server, double textScale = 1}) => ProviderScope(
  retry: (_, _) => null,
  overrides: [
    if (repo != null) itineraryRepositoryProvider.overrideWithValue(repo),
    if (server != null) ...[
      itineraryRepositoryProvider.overrideWithValue(server),
      itinerarySaveRepositoryProvider.overrideWithValue(server),
    ],
  ],
  child: AppScope(
    state: AppState(),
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

const _screen = ItineraryScreen.server(tripId: _tripId, title: 'Đà Nẵng 3 ngày', city: 'Đà Nẵng');

void _test(String description, Future<void> Function(WidgetTester) body, {Size size = const Size(800, 1200)}) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

Future<void> _open(WidgetTester tester, Itinerary itinerary, {double textScale = 1}) async {
  await tester.pumpWidget(_host(_screen, repo: _Repo([() => Ok(itinerary)]), textScale: textScale));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _inSheet(Finder finder) => find.descendant(of: find.byType(BottomSheet), matching: finder);

final _chooseButtons = _inSheet(find.widgetWithText(AppButton, 'Chọn'));
Finder _choose(String name) => _inSheet(find.byTooltip('Chọn $name'));

/// Tấm chỉ xem: chỉ có một nút là nút đóng, không có dấu chọn.
void _expectReadOnlySheet() {
  expect(_inSheet(find.byWidgetPredicate((w) => w is ButtonStyleButton)), findsOneWidget);
  expect(_inSheet(find.byTooltip('Đóng')), findsOneWidget);
  expect(_inSheet(find.byWidgetPredicate((w) => w is Radio || w is Checkbox || w is ListTile)), findsNothing);
  for (final word in ['Đổi', 'Chọn']) {
    expect(_inSheet(find.textContaining(word)), findsNothing, reason: word);
  }
}

void main() {
  group('TC-03 · mục Ăn uống trong ngày', () {
    _test('quán mang cờ ở hạng 2: hiện quán đó, kèm nhãn và số quán', (tester) async {
      await _open(tester, _itinerary([_day(1, dining: _threeEateries, withStop: true)]));

      expect(find.text(_section), findsOneWidget);
      expect(find.text('Cao lầu Cô Sáu'), findsOneWidget);
      expect(find.text('60.000 đ/người'), findsOneWidget);
      expect(find.text(_used), findsOneWidget);
      expect(find.text('Xem 3 quán gợi ý'), findsOneWidget);
      expect(find.text('Cà phê Sông Hàn'), findsNothing);
      // Nằm dưới danh sách nơi của ngày; không tính vào số hoạt động.
      expect(tester.getTopLeft(find.text(_section)).dy, greaterThan(tester.getTopLeft(find.text('Chùa Linh Ứng')).dy));
      expect(find.textContaining('· 1 hoạt động'), findsOneWidget);
    });

    _test('chỉ có quán cà phê, không cờ: hiện quán đầu, không nhãn, không "Xem"', (tester) async {
      await _open(tester, _itinerary([_day(1, dining: [_choice(1, 'Cà phê Sông Hàn', price: 40000)])]));

      expect(find.text('Cà phê Sông Hàn'), findsOneWidget);
      expect(find.text(_used), findsNothing);
      expect(find.textContaining('quán gợi ý'), findsNothing);
    });

    _test('ngày chỉ có một quán: thẻ là một nút đọc được tên và giá', (tester) async {
      final semantics = tester.ensureSemantics();
      await _open(tester, _itinerary([_day(1, dining: [_choice(1, 'Cà phê Sông Hàn', price: 40000)])]));

      final card = tester.getSemantics(find.ancestor(of: find.text('Cà phê Sông Hàn'), matching: find.byType(InkWell)));
      expect(card, isSemantics(isButton: true, hasTapAction: true));
      expect(card.getSemanticsData().label, allOf(contains('Cà phê Sông Hàn'), contains('40.000 đ/người')));
      semantics.dispose();
    });

    _test('ngày không có quán thì ẩn mục; ngày trống hoạt động mà có quán vẫn hiện', (tester) async {
      await _open(tester, _itinerary([_day(1, withStop: true), _day(2, dining: _threeEateries)]));
      expect(find.text(_section), findsNothing);

      await _tap(tester, find.text('2 thg 12'));
      expect(find.text(_section), findsOneWidget);
    });
  });

  _test('TC-04: dòng "Đêm" theo điểm đến của ngày, ngày cuối không có', (tester) async {
    await _open(
      tester,
      _itinerary(
        [_day(1), _day(2), _day(3, destination: 'B')],
        lodging: {
          'A': [_room(1, 'Khách sạn A', used: true)],
          'B': [_room(1, 'Khách sạn B', used: true)],
        },
      ),
    );

    for (final day in ['1 thg 12', '2 thg 12']) {
      await _tap(tester, find.text(day));
      expect(find.text(_night), findsOneWidget, reason: day);
      expect(find.text('Khách sạn A'), findsOneWidget, reason: day);
    }
    await _tap(tester, find.text('3 thg 12'));
    expect(find.text(_night), findsNothing);
    expect(find.textContaining('Khách sạn'), findsNothing);
    expect(find.text(_noLodging), findsNothing);
  });

  group('TC-05 · giá chỗ ở', () {
    for (final (price, text) in [(600000, '600.000 đ/phòng/đêm'), (null, _noPrice), (0, 'Miễn phí')]) {
      _test('giá $price ghi "$text"', (tester) async {
        await _open(
          tester,
          _itinerary([_day(1), _day(2)], lodging: {'A': [_room(1, 'Khách sạn A', used: true, price: price)]}),
        );
        expect(find.text(text), findsOneWidget);
      });
    }

    _test('điểm đến không có lựa chọn: "Chỗ ở: chưa xác định", không chạm được', (tester) async {
      await _open(tester, _itinerary([_day(1), _day(2)]));
      expect(find.text(_night), findsOneWidget);

      await _tap(tester, find.text(_noLodging));
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.ancestor(of: find.text(_noLodging), matching: find.byType(InkWell)), findsNothing);
    });

    _test('không dòng nào mang cờ: hiện chỗ ở đầu, tấm không có nhãn', (tester) async {
      await _open(
        tester,
        _itinerary([_day(1), _day(2)], lodging: {'A': [_room(1, 'Khách sạn A1'), _room(2, 'Khách sạn A2')]}),
      );
      expect(find.text('Khách sạn A1'), findsOneWidget);
      expect(find.text('Khách sạn A2'), findsNothing);

      await _tap(tester, find.text('Khách sạn A1'));
      expect(_inSheet(find.text('Khách sạn A2')), findsOneWidget);
      expect(find.text(_used), findsNothing);
    });
  });

  group('TC-06 · hai tấm lựa chọn', () {
    _test('quán ăn: đủ dòng đúng thứ tự, giá, đánh giá, một nhãn', (tester) async {
      await _open(tester, _itinerary([_day(1, dining: _threeEateries)]));
      await _tap(tester, find.text('Xem 3 quán gợi ý'));

      expect(_inSheet(find.text(_diningSheet)), findsOneWidget);
      final tops = [
        for (final name in ['Cà phê Sông Hàn', 'Cao lầu Cô Sáu', 'Mì Quảng Chú Năm'])
          tester.getTopLeft(_inSheet(find.text(name))).dy,
      ];
      expect(tops, [...tops]..sort());
      expect(_inSheet(find.text('40.000 đ/người')), findsOneWidget);
      expect(_inSheet(find.text(_noPrice)), findsOneWidget);
      expect(_inSheet(find.text('4.6 (1.284)')), findsOneWidget);
      expect(_inSheet(find.text(_noRating)), findsNWidgets(2));
      expect(_inSheet(find.text(_used)), findsOneWidget);
      // Contract chưa có khoảng cách của quán (§11 G1).
      expect(_inSheet(find.textContaining('Khoảng cách')), findsNothing);
      _expectReadOnlySheet();

      await _tap(tester, find.byTooltip('Đóng'));
      expect(find.byType(BottomSheet), findsNothing);
    });

    _test('chỗ ở: thêm khoảng cách', (tester) async {
      await _open(
        tester,
        _itinerary(
          [_day(1), _day(2)],
          lodging: {
            'A': [_room(2, 'Homestay A2'), _room(1, 'Khách sạn A1', used: true, price: 600000)],
          },
        ),
      );
      await _tap(tester, find.text('Khách sạn A1'));

      expect(_inSheet(find.text(_lodgingSheet)), findsOneWidget);
      expect(
        tester.getTopLeft(_inSheet(find.text('Khách sạn A1'))).dy,
        lessThan(tester.getTopLeft(_inSheet(find.text('Homestay A2'))).dy),
      );
      expect(_inSheet(find.text('600.000 đ/phòng/đêm')), findsOneWidget);
      expect(_inSheet(find.text(_noDistance)), findsNWidgets(2));
      expect(_inSheet(find.text(_used)), findsOneWidget);
      // TASK-166 §10.1 (Sang duyệt 29/12): tấm chỗ ở chọn được, không còn chỉ xem.
      expect(_chooseButtons, findsOneWidget);
      expect(_choose('Homestay A2'), findsOneWidget);
    });
  });

  _test('TC-07: bảy quán, hai quán mang cờ', (tester) async {
    await _open(
      tester,
      _itinerary([
        _day(1, dining: [for (var i = 1; i <= 7; i++) _choice(i, 'Quán số $i', used: i == 1 || i == 3, price: 50000)]),
      ]),
    );
    // Hàng nút dưới các ngày đẩy thẻ quán xuống dưới màn 640dp.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.text('Quán số 1'), findsOneWidget);
    expect(find.text('Quán số 3'), findsOneWidget);
    expect(find.textContaining('Quán số'), findsNWidgets(2));
    expect(find.text(_used), findsNWidgets(2));

    await _tap(tester, find.text('Xem 7 quán gợi ý'));
    await tester.scrollUntilVisible(
      _inSheet(find.text('Quán số 7')),
      100,
      scrollable: _inSheet(find.byType(Scrollable)).first,
    );
    expect(_inSheet(find.text('Quán số 7')).hitTestable(), findsOneWidget);
  }, size: const Size(360, 640));

  group('TC-08 · trạng thái', () {
    _test('đang tải: khung xương, chưa có mục', (tester) async {
      final gate = Completer<Result<Itinerary>>();
      await tester.pumpWidget(_host(_screen, repo: _Repo([() => gate.future])));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(StateView), findsOneWidget);
      expect(find.text(_section), findsNothing);
      expect(find.text(_night), findsNothing);

      gate.complete(Ok(_itinerary([_day(1, dining: _threeEateries)])));
      await tester.pumpAndSettle();
      expect(find.text(_section), findsOneWidget);
    });

    _test('mất mạng khi còn lịch cũ: mục và dòng theo lịch cũ', (tester) async {
      final plan = _itinerary(
        [_day(1, dining: _threeEateries), _day(2)],
        lodging: {'A': [_room(1, 'Khách sạn A', used: true)]},
      );
      await tester.pumpWidget(_host(_screen, repo: _Repo([() => Ok(plan), () => const Err(OfflineFailure())])));
      await tester.pumpAndSettle();

      ProviderScope.containerOf(tester.element(find.byType(DayPlanView))).invalidate(savedItineraryProvider(_tripId));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Cao lầu Cô Sáu'), findsOneWidget);
      expect(find.text('Khách sạn A'), findsOneWidget);
    });

    _test('chữ 130% ở khung 360dp không tràn, vùng chạm ≥ 48dp, đọc được tên, giá và nhãn', (tester) async {
      final semantics = tester.ensureSemantics();
      await _open(
        tester,
        _itinerary(
          [
            _day(1, dining: [
              _choice(1, 'Nhà hàng Hải sản Bé Mặn Võ Nguyên Giáp', used: true, price: 1250000, rating: 4.6, ratingCount: 12840),
              _choice(2, 'Quán 2'),
            ]),
            _day(2),
          ],
          lodging: {
            'A': [_room(1, 'Khu nghỉ dưỡng Bán đảo Sơn Trà Đà Nẵng', used: true, price: 12600000)],
          },
        ),
        textScale: 1.3,
      );
      for (final name in ['Nhà hàng Hải sản Bé Mặn Võ Nguyên Giáp', 'Khu nghỉ dưỡng Bán đảo Sơn Trà Đà Nẵng']) {
        final target = find.ancestor(of: find.text(name), matching: find.byType(InkWell));
        // Màn chỉ dựng phần gần khung nhìn: cuộn tới nơi, không gọi thẳng.
        await tester.dragUntilVisible(target, find.byType(CustomScrollView), const Offset(0, -100));
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
      }
      expect(find.bySemanticsLabel(RegExp(r'Đêm\s+Khu nghỉ dưỡng[^]*12\.600\.000 đ/phòng/đêm')), findsOneWidget);

      await _tap(tester, find.text('Xem 2 quán gợi ý'));
      expect(
        find.bySemanticsLabel(RegExp(r'^Nhà hàng Hải sản[^]*1\.250\.000 đ/người[^]*4\.6 \(12\.840\)[^]*Dùng để tính chi phí$')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    }, size: const Size(360, 640));
  });

  _test('TC-09: chuyến cục bộ không có mục và dòng, kể cả khi ngày có quán, chỗ ở', (tester) async {
    final days = itineraryPlanDays(
      _itinerary(
        [_day(1, dining: _threeEateries, withStop: true), _day(2)],
        lodging: {'A': [_room(1, 'Khách sạn A', used: true)]},
      ),
    );
    Widget view({required bool serverBacked}) => Scaffold(
      body: DayPlanView(
        key: ValueKey(serverBacked),
        days: days,
        city: 'Đà Nẵng',
        planName: '',
        start: DateTime(2026, 12, 1),
        people: 1,
        saved: false,
        serverBacked: serverBacked,
      ),
    );

    // Đối chứng: cùng dữ liệu, lịch máy chủ thì có.
    await tester.pumpWidget(_host(view(serverBacked: true)));
    await tester.pumpAndSettle();
    expect(find.text(_section), findsOneWidget);
    expect(find.text(_night), findsOneWidget);

    await tester.pumpWidget(_host(view(serverBacked: false)));
    await tester.pumpAndSettle();
    expect(find.text('Chùa Linh Ứng'), findsOneWidget);
    expect(find.text(_section), findsNothing);
    expect(find.text(_night), findsNothing);
  });

  // Journal 2026-12-29-rd-63-gop-quan-cho-o.md.
  group('Quán ăn, chỗ ở trong dòng thời gian', () {
    Map<String, dynamic> eatery(String meal, int rank, String name, {bool used = false}) => {
      ..._choice(rank, name, used: used, price: 60000),
      'meal': meal,
      'isSelected': used,
    };
    const planned = 'dự kiến';
    final meals = [
      eatery('lunch', 1, 'Quán trưa 1', used: true),
      eatery('lunch', 2, 'Quán trưa 2'),
      eatery('dinner', 1, 'Quán tối 1', used: true),
      eatery('cafe', 1, 'Cà phê 1'),
    ];
    Map<String, dynamic> day(List<(String, String, String)> stops, {List<Object> dining = const [], int index = 1}) => {
      ..._day(index, dining: dining),
      'activities': [
        for (final (start, end, name) in stops)
          {
            'id': 'a-$name',
            'date': '2026-12-0$index',
            'startTime': start,
            'endTime': end,
            'place': {'id': 'p-$name', 'type': 'attraction', 'name': name},
            'isPinned': false,
          },
      ],
    };
    void expectOrder(WidgetTester tester, List<String> texts) {
      final tops = [for (final t in texts) tester.getTopLeft(find.text(t)).dy];
      expect(tops, [...tops]..sort(), reason: '$texts');
      expect(tops.toSet(), hasLength(texts.length));
    }

    _test('quán trưa, tối nằm giữa các nơi; chỗ ở nối tiếp; cà phê giữa trưa và tối', (tester) async {
      await _open(
        tester,
        _itinerary(
          [
            day([('09:00', '11:45', 'Nơi sáng'), ('14:00', '16:00', 'Nơi chiều'), ('19:30', '21:00', 'Nơi tối')], dining: meals),
            _day(2),
          ],
          lodging: {'A': [_room(1, 'Khách sạn A', used: true)]},
        ),
      );
      expectOrder(tester, [
        'Nơi sáng', 'Quán trưa 1', 'Nơi chiều', 'Cà phê 1', 'Quán tối 1', 'Nơi tối', 'Khách sạn A',
      ]);
      expect(find.text(_section), findsNothing);
      expect(find.text('16:00'), findsOneWidget);
      expect(find.text('12:00'), findsOneWidget);
      expect(find.text('18:30'), findsOneWidget);
      expect(find.text(planned), findsNWidgets(3));
      expect(find.textContaining('· 3 hoạt động'), findsOneWidget);
    }, size: const Size(800, 1600));

    _test('không có nơi sau bữa thì bữa ở sau nơi cuối', (tester) async {
      await _open(tester, _itinerary([day([('09:00', '10:00', 'Nơi sáng')], dining: meals.sublist(0, 3))]));
      expectOrder(tester, ['Nơi sáng', 'Quán trưa 1', 'Quán tối 1']);
      expect(find.text(_section), findsNothing);
    });

    _test('ngày trống vẫn hiện quán theo bữa', (tester) async {
      await _open(tester, _itinerary([day([], dining: meals)]));
      expectOrder(tester, ['Quán trưa 1', 'Cà phê 1', 'Quán tối 1']);
    });

    _test('bữa có nhiều quán: thẻ ghi số quán của bữa đó, chạm vào mở tấm; một quán thì không ghi', (tester) async {
      await _open(tester, _itinerary([day([('09:00', '10:00', 'Nơi sáng')], dining: meals)]));
      expect(find.textContaining('quán gợi ý'), findsOneWidget, reason: 'quán tối và cà phê chỉ có một');
      await _tap(tester, find.text('Xem 2 quán gợi ý'));
      expect(_inSheet(find.text('Quán trưa 2')), findsOneWidget);
    });

    _test('chạm dòng bữa ăn: tấm đổi quán chỉ có quán của bữa đó', (tester) async {
      await _open(tester, _itinerary([day([('09:00', '10:00', 'Nơi sáng')], dining: meals)]));
      await _tap(tester, find.text('Quán trưa 1'));
      expect(_inSheet(find.text('Đổi quán bữa trưa')), findsOneWidget);
      expect(_inSheet(find.text('Quán trưa 2')), findsOneWidget);
      expect(_inSheet(find.text('Quán tối 1')), findsNothing);
    });

    _test('chữ 130% ở khung 360dp không tràn; dòng bữa ăn là một nút đọc đủ', (tester) async {
      final semantics = tester.ensureSemantics();
      await _open(
        tester,
        _itinerary([day([('09:00', '10:00', 'Nơi sáng')], dining: meals), _day(2)]),
        textScale: 1.3,
      );
      await tester.ensureVisible(find.text('Quán trưa 1'));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp(r'^Trưa\s+chưa xác định\s+12:00\s+dự kiến\s+Quán trưa 1[^]*60\.000 đ/người\s+Xem 2 quán gợi ý$')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    }, size: const Size(360, 640));

    _test('nơi ngắn ngay 12:00: quán vào khoảng trống dài hơn ở phía sau', (tester) async {
      await _open(
        tester,
        _itinerary([
          day([('09:00', '11:30', 'Nơi A'), ('12:00', '12:30', 'Nơi B'), ('14:00', '15:00', 'Nơi C')], dining: meals),
          _day(2),
        ]),
      );
      expectOrder(tester, ['Nơi A', 'Nơi B', 'Quán trưa 1', 'Nơi C']);
      expect(find.text('12:30'), findsOneWidget);
    });

    _test('khoảng trống dưới 60 phút: chỉ ghi tên bữa', (tester) async {
      await _open(
        tester,
        _itinerary([
          day([('09:00', '12:00', 'Nơi A'), ('12:59', '15:00', 'Nơi B')], dining: meals.sublist(0, 2)),
          _day(2),
        ]),
      );
      expectOrder(tester, ['Nơi A', 'Quán trưa 1', 'Nơi B']);
      expect(find.text('Trưa'), findsOneWidget);
      expect(find.text(planned), findsNothing);
    });

    _test('một nơi phủ kín khung bữa: quán ở sau nơi đó, không giờ', (tester) async {
      await _open(
        tester,
        _itinerary([day([('09:00', '15:00', 'Nơi A')], dining: meals.sublist(0, 2)), _day(2)]),
      );
      expectOrder(tester, ['Nơi A', 'Quán trưa 1']);
      expect(find.text(planned), findsNothing);
    });

    _test('đầu ngày đầu, cuối ngày cuối chưa biết giờ tới, giờ về: không ghi giờ; ngày giữa thì ghi', (tester) async {
      await _open(
        tester,
        _itinerary([
          day([('14:00', '15:00', 'Nơi A')], dining: meals.sublist(0, 2)),
          day([('14:00', '15:00', 'Nơi B')], dining: meals, index: 2),
          day([('14:00', '15:00', 'Nơi C')], dining: [meals[2]], index: 3),
        ]),
      );
      expect(find.text('Quán trưa 1'), findsOneWidget);
      expect(find.text(planned), findsNothing);
      await _tap(tester, find.text('2 thg 12'));
      expect(find.text('12:00'), findsOneWidget);
      expect(find.text('18:30'), findsOneWidget);
      await _tap(tester, find.text('3 thg 12'));
      expect(find.text('Quán tối 1'), findsOneWidget);
      expect(find.text(planned), findsNothing);
    });

    _test('số km từ dòng ngay trên: chặng có quán, chỗ ở ước tính từ toạ độ, thiếu toạ độ thì chưa xác định', (tester) async {
      Map<String, dynamic> at(Map<String, dynamic> row, double? lat) => {
        ...row,
        'place': {
          ...row['place'] as Map<String, dynamic>,
          'coordinates': lat == null ? null : {'lat': lat, 'lng': 108},
        },
      };
      Itinerary plan(double? lunchLat) {
        final base = day([('09:00', '10:00', 'Nơi A'), ('10:30', '11:30', 'Nơi B'), ('14:00', '15:00', 'Nơi C')]);
        final activities = (base['activities'] as List).cast<Map<String, dynamic>>();
        return _itinerary(
          [
            {
              ...base,
              'activities': [at(activities[0], 16.05), at(activities[1], 16), at(activities[2], 16.03)],
              'diningOptions': [at(meals[0], lunchLat)],
              'legs': [
                for (final (from, to, m) in [('Nơi A', 'Nơi B', 8200), ('Nơi B', 'Nơi C', 4100)])
                  {
                    'id': '$from-$to',
                    'scope': 'intracity',
                    'fromActivityId': 'a-$from',
                    'toActivityId': 'a-$to',
                    'transportMode': 'motorbike',
                    'distance': {'meters': m, 'status': 'known'},
                  },
              ],
            },
            _day(2),
          ],
          lodging: {'A': [at(_room(1, 'Khách sạn A', used: true), 16.0)]},
        );
      }

      // 0,01 độ vĩ = 1.112 m đường chim bay, × 1,3 = 1.446 m.
      await _open(tester, plan(16.01));
      expectOrder(tester, ['8.2 km', '~1.4 km', '~2.9 km', '~4.3 km']);
      expect(find.text('4.1 km'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await _open(tester, plan(null));
      expect(find.text('8.2 km'), findsOneWidget);
      expect(find.text('chưa xác định'), findsNWidgets(2));
      expect(find.text('~4.3 km'), findsOneWidget);
    });

    _test('mọi thẻ cùng kiểu: biểu tượng theo loại, địa chỉ bỏ tên thành phố, nhãn giá; thiếu địa chỉ thì ghi thành phố', (tester) async {
      Map<String, dynamic> withPlace(Map<String, dynamic> row, Map<String, dynamic> extra) => {
        ...row,
        'place': {...row['place'] as Map<String, dynamic>, ...extra},
      };
      Map<String, dynamic> ticket(int? amount) => {
        'price': {'amountVnd': amount, 'status': amount == null ? 'unknown' : 'known', 'unit': 'per_person'},
      };
      final base = day([
        ('08:00', '09:00', 'Nơi có vé'), ('09:30', '10:30', 'Nơi miễn phí'), ('10:40', '11:00', 'Nơi chưa rõ giá'),
      ]);
      final activities = (base['activities'] as List).cast<Map<String, dynamic>>();
      await _open(
        tester,
        _itinerary(
          [
            {
              ...base,
              'activities': [
                withPlace(activities[0], {'address': ' 2 Đường 2 Tháng 9, Hải Châu, Đà Nẵng ', ...ticket(40000)}),
                withPlace(activities[1], ticket(0)),
                withPlace(activities[2], ticket(null)),
              ],
              'diningOptions': [
                withPlace(meals[0], {'address': '19 Trần Bình Trọng, Đà Nẵng, Việt Nam'}),
              ],
            },
            _day(2),
          ],
          lodging: {
            'A': [withPlace(_room(1, 'Khách sạn A', used: true, price: 600000), {'address': '1 Bạch Đằng, Hội An'})],
          },
        ),
      );
      // Nơi ở thành phố khác thì giữ tên thành phố đó.
      for (final text in ['2 Đường 2 Tháng 9, Hải Châu', '19 Trần Bình Trọng', '1 Bạch Đằng, Hội An']) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.byIcon(AppIcons.mapPin), findsNWidgets(3));
      expect(find.byIcon(AppIcons.forkKnife), findsOneWidget);
      expect(find.byIcon(AppIcons.bed), findsOneWidget);
      expect(find.text('Đà Nẵng'), findsNWidgets(3), reason: 'ảnh bìa và hai nơi thiếu địa chỉ');
      expect(find.text('40.000 đ/người'), findsOneWidget);
      expect(find.text('60.000 đ/người'), findsOneWidget);
      expect(find.text('600.000 đ/phòng/đêm'), findsOneWidget);
      expect(find.text('Miễn phí'), findsNothing);
      expect(find.text(_noPrice), findsNothing);
      // Nhãn tính chi phí chỉ còn trong tấm lựa chọn.
      expect(find.text(_used), findsNothing);
    });

    Map<String, dynamic> priced(Map<String, dynamic> base, String type, int? amount) => {
      ...base,
      'activities': [
        for (final a in (base['activities'] as List).cast<Map<String, dynamic>>())
          {
            ...a,
            'place': {
              ...a['place'] as Map<String, dynamic>,
              'type': type,
              'price': {'amountVnd': amount, 'status': amount == null ? 'unknown' : 'known', 'unit': 'per_person'},
            },
          },
      ],
    };

    _test('chuyến nhiều điểm đến: nơi thiếu địa chỉ ghi thành phố của ngày đó, không rõ thì "chưa xác định"', (tester) async {
      final plan = _itinerary(
        [
          day([('08:00', '09:00', 'Nơi A')], dining: [meals[0]]),
          {...day([('08:00', '09:00', 'Nơi B')], dining: [meals[0]], index: 2), 'destinationId': 'B'},
          _day(3, destination: 'B'),
        ],
        lodging: {'A': [_room(1, 'Khách sạn A', used: true)], 'B': [_room(1, 'Khách sạn B', used: true)]},
      );
      Future<void> openDay2(ItineraryScreen screen) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(_host(screen, repo: _Repo([() => Ok(plan)])));
        await tester.pumpAndSettle();
        expect(find.text('Đà Nẵng'), findsNWidgets(4), reason: 'ảnh bìa, nơi, quán, chỗ ở của ngày 1');
        await _tap(tester, find.text('2 thg 12'));
        expect(find.text('Khách sạn B'), findsOneWidget);
        expect(find.text('Đà Nẵng'), findsOneWidget, reason: 'chỉ còn ảnh bìa');
      }

      await openDay2(
        ItineraryScreen.summary(
          summary: const TripSummary(
            id: _tripId,
            title: 'Miền Trung',
            membership: TripMembership(status: MembershipStatus.active),
            destinations: [
              TripDestinationRef(destinationId: 'B', name: 'Hội An', order: 2),
              TripDestinationRef(destinationId: 'A', name: 'Đà Nẵng', order: 1),
            ],
          ),
        ),
      );
      expect(find.text('Hội An'), findsNWidgets(3));

      // Nơi mở màn không có danh sách điểm đến: chỉ biết tên điểm đến đầu tiên.
      await openDay2(_screen);
      expect(find.text('Hội An'), findsNothing);
      expect(
        find.descendant(of: find.byType(TimelineCard), matching: find.text('chưa xác định')),
        findsNWidgets(3),
      );
    });

    group('thành phố của ngày ở chuyến trong app', () {
      Trip tripOf(AppState state, List<Destination> destinations, List<PlanDay> days) => state.addTrip(
        TripDraft(destinations: destinations, start: DateTime(2026, 12, 1), end: DateTime(2026, 12, 3), people: 2),
      )..days.addAll(days);
      const daNang = Destination(id: 'A', name: 'Đà Nẵng', province: '');
      const hoiAn = Destination(id: 'B', name: 'Hội An', province: '');
      final cities = find.descendant(of: find.byType(TimelineCard), matching: find.text('Đà Nẵng'));
      Widget host(AppState state, Widget home) => ProviderScope(
        child: AppScope(
          state: state,
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('vi'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: home,
          ),
        ),
      );

      for (final id in ['A', null]) {
        _test('một điểm đến (id $id), thêm ngày trống vào đầu: nơi thiếu địa chỉ vẫn ghi đúng thành phố', (tester) async {
          final state = AppState();
          final trip = tripOf(state, [Destination(id: id, name: 'Đà Nẵng', province: '')], [
            PlanDay(date: DateTime(2026, 12, 1), stops: []),
            ...itineraryPlanDays(_itinerary([day([('08:00', '09:00', 'Nơi A')], index: 2)])),
          ]);
          await tester.pumpWidget(host(state, ItineraryScreen(trip: trip)));
          await tester.pumpAndSettle();
          await _tap(tester, find.byType(ChoiceChip).at(1));
          expect(find.text('Nơi A'), findsOneWidget);
          expect(cities, findsOneWidget);
        });
      }

      final hoiAnFirst = _itinerary([
        {...day([('08:00', '09:00', 'Nơi B')]), 'destinationId': 'B'},
        _day(2),
      ]);

      _test('chuyến trong app, ngày Hội An lên đầu: ghi "Hội An"', (tester) async {
        final state = AppState();
        final trip = tripOf(state, const [daNang, hoiAn], itineraryPlanDays(hoiAnFirst));
        await tester.pumpWidget(host(state, ItineraryScreen(trip: trip)));
        await tester.pumpAndSettle();
        expect(find.text('Hội An'), findsOneWidget);
        expect(cities, findsNothing);
      });

      _test('phương án đang xem ghi đúng tên điểm đến của ngày', (tester) async {
        final state = AppState();
        final trip = tripOf(state, const [daNang, hoiAn], []);
        final draft = TripDraft(destinations: const [hoiAn], start: trip.start, end: trip.end, people: 2);
        final job = PlanningJob(draft: draft, trip: trip)
          ..options = samplePlan(draft)
          ..done = true;
        job.options.first.days
          ..clear()
          ..addAll(itineraryPlanDays(hoiAnFirst));
        await tester.pumpWidget(host(state, DetailScreen(job: job, optionIndex: 0, onChoose: () {})));
        await tester.pumpAndSettle();
        expect(find.text('Hội An'), findsOneWidget);
        expect(cities, findsNothing);
      });
    });

    _test('quán người dùng đã xếp mà chưa rõ giá thì ghi "chưa xác định", miễn phí thì ghi miễn phí', (tester) async {
      final base = day([('08:00', '09:00', 'Quán tự thêm')]);
      await _open(tester, _itinerary([priced(base, 'dining', null), _day(2)]));
      expect(find.text(_noPrice), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await _open(tester, _itinerary([priced(base, 'dining', 0), _day(2)]));
      expect(find.text('Miễn phí'), findsOneWidget);
    });

    test('mealSpot: khoảng bằng nhau lấy khoảng sớm; khung kín thì đứng trước nơi đầu tiên bắt đầu từ đầu khung', () {
      Stop at(int from, int to) =>
          Stop(id: from, name: '$from', time: from * 60, length: (to - from) * 60, kind: StopKind.spot, address: '');
      final lunch = mealWindows[DiningMeal.lunch]!;
      expect(mealSpot([at(9, 11), at(12, 13), at(14, 15)], lunch, firstDay: false, lastDay: false).index, 1);
      expect(mealSpot([at(9, 11), at(11, 14), at(15, 16)], lunch, firstDay: false, lastDay: false), (index: 1, time: null));
    });

    _test('đang xem ngày cuối, đọc lại lịch còn ít ngày hơn: cuối ngày cuối mới vẫn không ghi giờ', (tester) async {
      List<PlanDay> days(int count) => itineraryPlanDays(
        _itinerary([
          for (var i = 1; i <= count; i++) day([('09:00', '10:00', 'Nơi $i')], dining: [meals[2]], index: i),
        ]),
      );
      Widget view(List<PlanDay> days) => _host(
        Scaffold(
          body: DayPlanView(
            days: days,
            city: 'Đà Nẵng',
            planName: '',
            start: DateTime(2026, 12, 1),
            people: 1,
            saved: false,
            serverBacked: true,
          ),
        ),
      );
      await tester.pumpWidget(view(days(3)));
      await tester.pumpAndSettle();
      expect(find.text(planned), findsOneWidget, reason: 'phương án chưa chọn cũng có dòng bữa ăn');
      await _tap(tester, find.byType(ChoiceChip).last);
      await tester.pumpWidget(view(days(2)));
      await tester.pumpAndSettle();
      expect(find.text('Nơi 2'), findsOneWidget);
      expect(find.text(planned), findsNothing);
    });

    // Journal 2026-12-31-rd-63-nhan-phong.md.
    group('Nhận phòng', () {
      const checkInA = 'Nhận phòng · Khách sạn A';
      const hint = 'Giờ nhận phòng thường từ 14:00, hỏi lại khách sạn';
      final hotels = {
        'A': [_room(1, 'Khách sạn A', used: true, price: 600000)],
        'B': [_room(1, 'Khách sạn B', used: true)],
      };
      Future<void> openDay1(WidgetTester tester, Map<String, dynamic> first) =>
          _open(tester, _itinerary([first, _day(2)], lodging: hotels));

      _test('AC-1: chỉ ngày đầu ở mỗi điểm đến có qua đêm có thẻ, 14:00 dự kiến; dòng "Đêm" giữ nguyên', (tester) async {
        await _open(
          tester,
          _itinerary([
            day([('09:00', '10:00', 'Nơi 1')]),
            day([('09:00', '10:00', 'Nơi 2')], index: 2),
            {...day([('09:00', '10:00', 'Nơi 3')], index: 3), 'destinationId': 'B'},
            {...day([('09:00', '10:00', 'Nơi 4')], index: 4), 'destinationId': 'B'},
          ], lodging: hotels),
        );
        expectOrder(tester, ['Nơi 1', checkInA, _night]);
        expect(find.text('14:00'), findsOneWidget);
        expect(find.text(planned), findsOneWidget);
        expect(find.text(hint), findsOneWidget);
        expect(find.text('Khách sạn A'), findsOneWidget, reason: 'dòng "Đêm"');
        expect(find.textContaining('· 4 hoạt động'), findsOneWidget);

        await _tap(tester, find.text('2 thg 12'));
        expect(find.textContaining('Nhận phòng'), findsNothing);
        await _tap(tester, find.text('3 thg 12'));
        expect(find.text('Nhận phòng · Khách sạn B'), findsOneWidget);
        await _tap(tester, find.text('4 thg 12'));
        expect(find.textContaining('Nhận phòng'), findsNothing);
      });

      _test('AC-1: điểm đến chưa có chỗ ở thì không có thẻ', (tester) async {
        await _open(tester, _itinerary([day([('09:00', '10:00', 'Nơi 1')]), _day(2)]));
        expect(find.text(_noLodging), findsOneWidget);
        expect(find.textContaining('Nhận phòng'), findsNothing);
      });

      _test('AC-2: 14:00 đang bận thì dời vào khoảng trống trong khung', (tester) async {
        await openDay1(tester, day([('13:30', '15:15', 'Nơi A'), ('18:00', '19:00', 'Nơi B')]));
        expectOrder(tester, ['Nơi A', checkInA, 'Nơi B']);
        expect(find.text('15:15'), findsOneWidget);
        expect(find.text(planned), findsOneWidget);
      });

      for (final (name, stops, order) in [
        ('kín cả khung', [('14:00', '17:00', 'Nơi A'), ('18:00', '19:00', 'Nơi B')], ['Nơi A', checkInA, 'Nơi B']),
        (
          'chỉ còn 45 phút',
          [('13:00', '15:00', 'Nơi A'), ('15:45', '17:30', 'Nơi B'), ('19:00', '20:00', 'Nơi C')],
          ['Nơi A', 'Nơi B', checkInA, 'Nơi C'],
        ),
      ]) {
        _test('AC-3: khung $name thì thẻ ở sau các nơi buổi chiều, không ghi giờ', (tester) async {
          await openDay1(tester, day(stops));
          expectOrder(tester, order);
          expect(find.text('Nhận phòng'), findsOneWidget);
          expect(find.text(planned), findsNothing);
        });
      }

      _test('AC-4: nhận phòng trước, cà phê tính từ phần trống còn lại', (tester) async {
        await openDay1(tester, day([('09:00', '10:00', 'Nơi A')], dining: meals));
        expectOrder(tester, ['Nơi A', 'Quán trưa 1', checkInA, 'Cà phê 1', 'Quán tối 1']);
        expectOrder(tester, ['12:00', '14:00', '15:00', '18:30']);

        await tester.pumpWidget(const SizedBox());
        await openDay1(tester, day([('13:30', '15:15', 'Nơi A')], dining: [meals[3]]));
        expectOrder(tester, ['Nơi A', checkInA, 'Cà phê 1']);
        expect(find.text('15:15'), findsOneWidget);
        expect(find.text('Cà phê'), findsOneWidget, reason: 'còn 45 phút: chỉ ghi tên bữa');
        expect(find.text(planned), findsOneWidget);
      });

      _test('AC-5: ghi quãng đường tới chỗ ở một lần, dòng "Đêm" ngay sau không ghi nữa', (tester) async {
        Map<String, dynamic> at(Map<String, dynamic> row, double lat) => {
          ...row,
          'place': {...row['place'] as Map<String, dynamic>, 'coordinates': {'lat': lat, 'lng': 108}},
        };
        final base = day([('09:00', '10:00', 'Nơi A')]);
        final stop = at((base['activities'] as List).cast<Map<String, dynamic>>().single, 16.03);
        await _open(
          tester,
          _itinerary(
            [{...base, 'activities': [stop]}, _day(2)],
            lodging: {'A': [at(_room(1, 'Khách sạn A', used: true), 16.0)]},
          ),
        );
        // 0,03 độ vĩ = 3.336 m đường chim bay, × 1,3 = 4.337 m. Chặng nằm trên giờ nhận phòng, không ở dòng "Đêm".
        expectOrder(tester, ['Nơi A', '~4.3 km', '14:00', _night]);
        expect(find.text('~4.3 km'), findsOneWidget);
        expect(find.textContaining('~'), findsOneWidget);
        expect(find.text('chưa xác định'), findsNothing);
      });

      _test('AC-6: chuyến cục bộ không có thẻ', (tester) async {
        await tester.pumpWidget(_host(Scaffold(
          body: DayPlanView(
            days: itineraryPlanDays(_itinerary([day([('09:00', '10:00', 'Nơi A')]), _day(2)], lodging: hotels)),
            city: 'Đà Nẵng',
            planName: '',
            start: DateTime(2026, 12, 1),
            people: 1,
            saved: false,
          ),
        )));
        await tester.pumpAndSettle();
        expect(find.text('Nơi A'), findsOneWidget);
        expect(find.textContaining('Nhận phòng'), findsNothing);
      });

      for (final (name, stops) in [
        ('có giờ', [('09:00', '10:00', 'Nơi A')]),
        ('không giờ', [('14:00', '17:00', 'Nơi A')]),
      ]) {
        _test('màn 360, cỡ chữ 130%, $name: không vỡ bố cục, câu nhắc hiện đủ', (tester) async {
          await _open(tester, _itinerary([day(stops), _day(2)], lodging: hotels), textScale: 1.3);
          await tester.ensureVisible(find.text(hint));
          await tester.pumpAndSettle();
          expect(tester.renderObject<RenderParagraph>(find.text(hint)).didExceedMaxLines, isFalse);
          expect(tester.takeException(), isNull);
        }, size: const Size(360, 640));
      }
    });

    _test('phương án chưa chọn: chạm dòng bữa ăn mở tấm chỉ xem', (tester) async {
      await tester.pumpWidget(_host(Scaffold(
        body: DayPlanView(
          days: itineraryPlanDays(_itinerary([day([('09:00', '10:00', 'Nơi sáng')], dining: [meals[2]])])),
          city: 'Đà Nẵng',
          planName: '',
          start: DateTime(2026, 12, 1),
          people: 1,
          saved: false,
          serverBacked: true,
        ),
      )));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Quán tối 1'));
      expect(find.byType(BottomSheet), findsOneWidget);
      _expectReadOnlySheet();
    });

    _test('chuyến cục bộ không có dòng bữa ăn', (tester) async {
      await tester.pumpWidget(_host(Scaffold(
        body: DayPlanView(
          days: itineraryPlanDays(_itinerary([day([('09:00', '10:00', 'Nơi sáng')], dining: meals)])),
          city: 'Đà Nẵng',
          planName: '',
          start: DateTime(2026, 12, 1),
          people: 1,
          saved: false,
        ),
      )));
      await tester.pumpAndSettle();
      expect(find.text('Nơi sáng'), findsOneWidget);
      expect(find.text('Quán trưa 1'), findsNothing);
    });
  });

  group('TASK-166 · đổi chỗ ở trong tấm "Chỗ ở gợi ý"', () {
    const allNights = 'Áp dụng cho mọi đêm ở điểm đến này.';
    const saving = 'Đang lưu lịch trình…';
    String swapped(String name) => 'Đã đổi chỗ ở sang $name';

    Future<void> openPlan(WidgetTester tester, _LodgingServer server, {double textScale = 1}) async {
      await tester.pumpWidget(_host(_screen, server: server, textScale: textScale));
      await tester.pumpAndSettle();
    }

    Future<void> swap(WidgetTester tester, {required String from, required String to}) async {
      await _tap(tester, find.text(from));
      await _tap(tester, _choose(to));
    }

    _test('TC-T166-4: chọn chỗ hạng 3 ở ngày 1: một PUT, ba đêm ở A đều đổi, B giữ nguyên', (tester) async {
      final server = _fourDays();
      await openPlan(tester, server);

      await _tap(tester, find.text('Khách sạn A1'));
      expect(_chooseButtons, findsNWidgets(2));
      expect(_choose('Khách sạn A1'), findsNothing);
      expect(_inSheet(find.text(allNights)), findsOneWidget);
      expect(_inSheet(find.text(_used)), findsOneWidget);

      await _tap(tester, _choose('Nhà nghỉ A3'));

      expect(find.byType(BottomSheet), findsNothing);
      expect(_sentLodging(server), [
        [['A', ['p-Nhà nghỉ A3', 'p-Khách sạn A1', 'p-Homestay A2']]],
      ]);
      final sent = server.puts.single;
      expect(sent.version, 4);
      expect([for (final d in sent.days) [for (final a in d.activities) (a.id, a.placeId, a.startTime, a.endTime)]], [
        [('a-1', 'p-chua', 600, 660)],
        <Object>[],
        <Object>[],
        <Object>[],
      ]);
      expect(find.text(swapped('Nhà nghỉ A3')), findsOneWidget);
      expect(find.text(L10n.undo), findsOneWidget);
      for (final day in ['1 thg 12', '2 thg 12', '3 thg 12']) {
        await _tap(tester, find.text(day));
        expect(find.text('Nhà nghỉ A3'), findsOneWidget, reason: day);
        expect(find.text('Khách sạn A1'), findsNothing, reason: day);
      }
    });

    _test('TC-T166-4: đổi chỗ ở và Hoàn tác thì số km về chỗ ở tính lại theo chỗ đang dùng', (tester) async {
      Map<String, dynamic> at(Map<String, dynamic> row, double lat) => {
        ...row,
        'place': {
          ...row['place'] as Map<String, dynamic>,
          'coordinates': {'lat': lat, 'lng': 108},
        },
      };
      final first = _day(1, withStop: true);
      final server = _LodgingServer(
        [
          {
            ...first,
            'activities': [at((first['activities'] as List).single as Map<String, dynamic>, 16.05)],
          },
          _day(2),
        ],
        {
          'A': [at(_room(1, 'Khách sạn A1', used: true), 16.04), at(_room(2, 'Homestay A2'), 16.03)],
        },
      );
      await openPlan(tester, server);
      // 0,01 độ vĩ = 1.112 m đường chim bay, × 1,3 = 1.446 m.
      expect(find.text('~1.4 km'), findsOneWidget);

      await swap(tester, from: 'Khách sạn A1', to: 'Homestay A2');
      expect(find.text('~2.9 km'), findsOneWidget);
      expect(find.text('~1.4 km'), findsNothing);

      await _tap(tester, find.text(L10n.undo));
      expect(find.text('~1.4 km'), findsOneWidget);
      expect(find.text('~2.9 km'), findsNothing);
    });

    _test('đang gửi thì báo "Đang lưu lịch trình…"', (tester) async {
      final server = _fourDays()..gate = Completer();
      await openPlan(tester, server);
      await swap(tester, from: 'Khách sạn A1', to: 'Homestay A2');
      expect(find.text(saving), findsOneWidget);
      expect(find.text('Khách sạn A1'), findsOneWidget);

      server.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text(saving), findsNothing);
      expect(find.text(swapped('Homestay A2')), findsOneWidget);
    });

    _test('TC-T166-5: Hoàn tác gửi lại danh sách cũ đúng thứ tự, dòng "Đêm" về chỗ cũ', (tester) async {
      final server = _fourDays();
      await openPlan(tester, server);
      await swap(tester, from: 'Khách sạn A1', to: 'Nhà nghỉ A3');

      await _tap(tester, find.text(L10n.undo));

      expect(_sentLodging(server)[1], [
        ['A', ['p-Khách sạn A1', 'p-Homestay A2', 'p-Nhà nghỉ A3']],
      ]);
      expect(server.puts[1].version, 5);
      expect(find.text('Khách sạn A1'), findsOneWidget);
      expect(find.text('Nhà nghỉ A3'), findsNothing);
    });

    _test('TC-T166-5: quá 5 giây: snackbar tự đóng, không gửi thêm', (tester) async {
      final server = _fourDays();
      await openPlan(tester, server);
      await swap(tester, from: 'Khách sạn A1', to: 'Nhà nghỉ A3');

      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
      expect(server.puts, hasLength(1));
      expect(find.text('Nhà nghỉ A3'), findsOneWidget);
    });

    _test('TC-T166-6: RD-64 theo chi phí của từng phản hồi, trước và sau Hoàn tác', (tester) async {
      Future<void> expectCost(String total) async {
        await _tap(tester, find.byTooltip(_vi.itineraryTripOptions));
        await _tap(tester, find.text(_vi.itineraryMenuEstimate));
        expect(find.text(total), findsOneWidget);
        await _tap(tester, find.byType(BackButton));
      }

      final server = _fourDays();
      await openPlan(tester, server);
      await swap(tester, from: 'Khách sạn A1', to: 'Nhà nghỉ A3');
      await expectCost('250.000 đ');

      await _tap(tester, find.text(L10n.undo));
      await expectCost('600.000 đ');
    });

    _test('TC-T166-7: 409 giữ chỗ cũ, mời "Tải lại", không gửi lại', (tester) async {
      const message = 'Lịch trình vừa được sửa ở thiết bị khác. Vui lòng tải lại.';
      final server = _fourDays()
        ..failures.add(const ApiFailure(code: 'ITINERARY_VERSION_CONFLICT', messageVi: message));
      await openPlan(tester, server);
      await swap(tester, from: 'Khách sạn A1', to: 'Nhà nghỉ A3');

      expect(find.text(message), findsOneWidget);
      expect(find.text('Khách sạn A1'), findsOneWidget);
      expect(server.loads, 1);
      await _tap(tester, find.text(L10n.activityReload));
      expect(server.loads, 2);
      expect(server.puts, hasLength(1));
    });

    for (final (name, failure, message) in <(String, Failure, String)>[
      ('mất mạng', const OfflineFailure(), _vi.stateOfflineMessage),
      ('quá giờ', const NetworkFailure(), _vi.stateErrorMessage),
      ('5xx', const ServerFailure(), _vi.stateErrorMessage),
      (
        '422',
        const ApiFailure(
          code: 'ITINERARY_VALIDATION_FAILED',
          messageVi: 'Chỉnh sửa chưa hợp lệ.',
          fieldErrors: [
            FieldError(
              field: 'lodgingOptions[0].placeIds[0]',
              code: 'ITINERARY_PLACE_NOT_ALLOWED',
              messageVi: 'Địa điểm không thuộc điểm đến của chuyến đi.',
            ),
          ],
        ),
        'Địa điểm không thuộc điểm đến của chuyến đi.',
      ),
    ]) {
      _test('TC-T166-7: $name: báo câu lỗi, đọc lại một lần, không tự gửi lại', (tester) async {
        final server = _fourDays()..failures.add(failure);
        await openPlan(tester, server);
        await swap(tester, from: 'Khách sạn A1', to: 'Nhà nghỉ A3');

        expect(find.text(message), findsOneWidget);
        expect(find.text(L10n.undo), findsNothing);
        expect(server.loads, 2);
        expect(server.puts, hasLength(1));
        expect(find.text('Khách sạn A1'), findsOneWidget);
      });
    }

    _test('TC-T166-8: chỗ đang dùng đã khác lúc mở tấm: báo chọn lại, không gửi', (tester) async {
      final server = _fourDays();
      await openPlan(tester, server);
      await _tap(tester, find.text('Khách sạn A1'));

      server.put('A', ['p-Homestay A2', 'p-Khách sạn A1', 'p-Nhà nghỉ A3']);
      await ProviderScope.containerOf(
        tester.element(find.byType(DayPlanView)),
      ).read(savedItineraryProvider(_tripId).notifier).reload();
      await tester.pumpAndSettle();
      await _tap(tester, _choose('Nhà nghỉ A3'));

      expect(find.text('Lịch vừa thay đổi. Bạn chọn lại nhé.'), findsOneWidget);
      expect(server.puts, isEmpty);
      expect(find.text('Homestay A2'), findsOneWidget);
    });

    _test('TC-T166-8: đang có lần lưu khác: báo bận, không gửi lần hai', (tester) async {
      final server = _fourDays()..gate = Completer();
      await openPlan(tester, server);
      await swap(tester, from: 'Khách sạn A1', to: 'Homestay A2');

      await swap(tester, from: 'Khách sạn A1', to: 'Nhà nghỉ A3');

      expect(find.text(_vi.assistantProposalBusy), findsOneWidget);
      expect(server.puts, hasLength(1));
      server.gate!.complete();
      await tester.pumpAndSettle();
    });

    _test('TC-T166-9: phương án chưa chọn: tấm chỉ để xem', (tester) async {
      await tester.pumpWidget(_host(Scaffold(
        body: DayPlanView(
          days: itineraryPlanDays(_fourDays()._current),
          city: 'Đà Nẵng',
          planName: '',
          start: DateTime(2026, 12, 1),
          people: 1,
          saved: false,
          serverBacked: true,
        ),
      )));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Khách sạn A1'));
      expect(_inSheet(find.text('Nhà nghỉ A3')), findsOneWidget);
      expect(find.text(allNights), findsNothing);
      _expectReadOnlySheet();
    });

    _test('TC-T166-9: một chỗ ở duy nhất: tấm mở để xem, không có nút', (tester) async {
      await openPlan(
        tester,
        _LodgingServer([_day(1), _day(2)], {'A': [_room(1, 'Khách sạn A1', used: true, price: 600000)]}),
      );
      await _tap(tester, find.text('Khách sạn A1'));
      expect(_inSheet(find.text('Khách sạn A1')), findsOneWidget);
      expect(find.text(allNights), findsNothing);
      _expectReadOnlySheet();
    });

    _test('TC-T166-9: thiếu giá vẫn chọn được; chữ 130% ở 360dp không tràn, nút ≥ 48dp, đọc "Chọn {tên}"', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      const long = 'Khu nghỉ dưỡng Bán đảo Sơn Trà Đà Nẵng';
      final server = _LodgingServer(
        [_day(1), _day(2)],
        {'A': [_room(1, 'Khách sạn A1', used: true, price: 600000), _room(2, long)]},
      );
      await openPlan(tester, server, textScale: 1.3);
      await tester.dragUntilVisible(find.text('Khách sạn A1'), find.byType(CustomScrollView), const Offset(0, -100));
      await _tap(tester, find.text('Khách sạn A1'));

      expect(_inSheet(find.text(_noPrice)), findsOneWidget);
      expect(tester.getSize(_chooseButtons).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(_chooseButtons).width, greaterThanOrEqualTo(48));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Chọn $long')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(tester.takeException(), isNull);

      await _tap(tester, _choose(long));
      expect(_sentLodging(server), [
        [['A', ['p-$long', 'p-Khách sạn A1']]],
      ]);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    }, size: const Size(360, 640));
  });
}
