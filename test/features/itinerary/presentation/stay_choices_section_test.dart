// TASK-096 · TC-03 → TC-09: mục "Ăn uống trong ngày", dòng "Đêm" và hai tấm lựa chọn ở RD-63.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/itinerary/data/dto/itinerary_dto.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_plan_days.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';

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

Itinerary _itinerary(List<Map<String, dynamic>> days, {Map<String, List<Object>> lodging = const {}}) =>
    ItineraryDto.fromJson({
      'tripId': _tripId,
      'version': 4,
      'days': days,
      'lodgingOptions': [
        for (final MapEntry(:key, :value) in lodging.entries) {'destinationId': key, 'choices': value},
      ],
    }).toDomain();

final _threeEateries = [
  _choice(1, 'Cà phê Sông Hàn', price: 40000),
  _choice(2, 'Cao lầu Cô Sáu', used: true, price: 60000, rating: 4.6, ratingCount: 1284),
  _choice(3, 'Mì Quảng Chú Năm'),
];

Widget _host(Widget home, {_Repo? repo, double textScale = 1}) => ProviderScope(
  retry: (_, _) => null,
  overrides: [if (repo != null) itineraryRepositoryProvider.overrideWithValue(repo)],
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

  group('TC-06 · hai tấm chỉ xem', () {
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
      _expectReadOnlySheet();
    });
  });

  _test('TC-07: bảy quán, hai quán mang cờ', (tester) async {
    await _open(
      tester,
      _itinerary([
        _day(1, dining: [for (var i = 1; i <= 7; i++) _choice(i, 'Quán số $i', used: i == 1 || i == 3, price: 50000)]),
      ]),
    );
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
}
