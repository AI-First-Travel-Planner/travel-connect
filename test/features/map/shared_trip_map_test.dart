// TASK-221 · bản đồ của chuyến được chia sẻ: RD-56 mở từ RD-10.
// TC-T221-3, 4, 7 → 11, 16, 19, 21, 23, 24, 27.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/domain/community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/map/data/shared_trip_map_repository.dart';
import 'package:travel_connect/features/map/domain/trip_map.dart';
import 'package:travel_connect/features/map/presentation/trip_map_screen.dart';
import 'package:travel_connect/features/map/state/trip_map_photos_controller.dart';

import '../../support/fake_trip_map_photos_repository.dart';
import '../../support/recording_app_map.dart';

const _noLocatable = 'Chưa có địa điểm nào định vị được trên bản đồ.';
const _noRoute = 'Không có dữ liệu tuyến đường';
const _gone = ApiFailure(code: 'COMMUNITY_SHARED_TRIP_NOT_FOUND', messageVi: 'Không tìm thấy chuyến đi được chia sẻ.');

const _sonTra = MapLatLng(16.118, 108.278);
const _cho = MapLatLng(16.068, 108.224);
const _hoiAn = MapLatLng(15.877, 108.326);

class _Repo extends Fake implements SharedTripRepository {
  _Repo(this.replies);

  final List<FutureOr<Result<SharedTripDetail>> Function()> replies;
  final ids = <String>[];

  @override
  Future<Result<SharedTripDetail>> fetchSharedTrip(String sharedTripId) async {
    ids.add(sharedTripId);
    return replies.length > 1 ? replies.removeAt(0)() : replies.single();
  }
}

SharedActivity _at(
  String placeId,
  String name, {
  MapLatLng? position,
  StopType type = StopType.attraction,
  String start = '08:00',
  String? address,
}) => SharedActivity(
  placeId: placeId,
  name: name,
  type: type,
  startTime: start,
  endTime: '09:30',
  position: position,
  address: address,
);

SharedTripDetail _trip(
  List<SharedDay>? days, {
  List<(String, String)> destinations = const [('d1', 'Đà Nẵng')],
}) => SharedTripDetail(
  summary: SharedTripSummary(
    id: 't1',
    author: const AuthorRef(accountId: 'a1', displayName: 'Minh Anh'),
    destinationNames: [for (final d in destinations) d.$2],
    destinationIds: [for (final d in destinations) d.$1],
    dayCount: days?.length ?? 0,
    activityCount: 0,
    publishedAt: DateTime.utc(2026, 12, 18),
  ),
  days: days,
);

/// Ngày 1 hai nơi, ngày 2 hai nơi mà nơi thứ hai không có vị trí.
SharedTripDetail _twoDays({bool dates = true}) => _trip([
  SharedDay(
    dayIndex: 1,
    date: dates ? '2027-01-10' : null,
    destinationId: 'd1',
    activities: [
      _at('p1', 'Bán đảo Sơn Trà', position: _sonTra, address: 'Sơn Trà, Đà Nẵng'),
      _at('p2', 'Chợ Hàn', position: _cho, start: '10:00'),
    ],
  ),
  SharedDay(
    dayIndex: 2,
    date: dates ? '2027-01-11' : null,
    destinationId: 'd1',
    activities: [
      _at('p3', 'Phố cổ Hội An', position: _hoiAn, start: '09:00'),
      _at('p4', 'Quán không rõ chỗ', start: '12:00'),
    ],
  ),
]);

class _Env {
  _Env(this.repo);

  final _Repo repo;
  final map = RecordingAppMap();
  final opened = <(String, String)>[];

  List<String> get pinLabels => [for (final p in map.args!.pins) p.label];
}

/// Mở RD-56 từ một màn gốc để thấy màn đóng. [settle] tắt khi còn khung chờ chạy mãi.
Future<_Env> _open(
  WidgetTester tester,
  List<FutureOr<Result<SharedTripDetail>> Function()> replies, {
  bool settle = true,
  double textScale = 1,
}) async {
  final env = _Env(_Repo(replies));
  tester.view
    ..devicePixelRatio = 3
    ..physicalSize = const Size(360, 640) * 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sharedTripRepositoryProvider.overrideWithValue(env.repo),
        tripMapPhotosRepositoryProvider.overrideWithValue(FakeTripMapPhotosRepository()),
        ...env.map.overrides,
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => TripMapScreen.shared(
                    sharedTripId: 't1',
                    onOpenPlace: (placeId, name) {
                      env.opened.add((placeId, name));
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => Scaffold(appBar: AppBar(title: const Text('RD-06')))),
                      );
                    },
                  ),
                ),
              ),
              child: const Text('Mở'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở'));
  if (!settle) {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return env;
  }
  await tester.pumpAndSettle();
  if (env.map.args != null && find.byType(TripMapScreen).evaluate().isNotEmpty) {
    env.map.styleLoaded();
    await tester.pumpAndSettle();
  }
  return env;
}

Finder _tab(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.selected != null && w.properties.button == true),
);

/// Các tab ngày đang được chọn, trong số [labels].
List<String> _selectedTabs(WidgetTester tester, List<String> labels) => [
  for (final label in labels)
    if (tester.widget<Semantics>(_tab(label).first).properties.selected!) label,
];

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.ensureVisible(_tab(label).first);
  await tester.pumpAndSettle();
  await tester.tap(_tab(label).first);
  await tester.pumpAndSettle();
}

Future<void> _openList(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('trip-map-handle')));
  await tester.pumpAndSettle();
}

Finder get _unlocatableRow => find.byWidgetPredicate(
  (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('trip-map-unlocatable-'),
);

Iterable<String> _allTexts(WidgetTester tester) =>
    tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');

Future<TripMap> _load(SharedTripDetail trip) async {
  final result = await SharedTripMapRepository(trips: _Repo([() => Ok(trip)])).load('t1');
  return (result as Ok<TripMap>).value;
}

void main() {
  group('dữ liệu bản đồ', () {
    SharedTripDetail trip(StopType third) => _trip([
      SharedDay(
        dayIndex: 1,
        destinationId: 'd1',
        activities: [
          _at('p1', 'Bãi biển', type: StopType.beach, position: _sonTra),
          _at('p2', 'Quán ăn', type: StopType.dining),
          _at('p3', 'Khách sạn', type: third, position: _cho),
        ],
      ),
    ], destinations: const [('d1', 'Đà Nẵng'), ('d2', 'Hội An')]);

    test('TC-T221-3: số thứ tự tính cả nơi không có vị trí, không có chặng, loại nơi đúng nhãn', () async {
      final map = await _load(trip(StopType.lodging));

      final day = map.days.single;
      expect([for (final s in day.stops) s.order], [1, 2, 3]);
      expect([for (final s in day.stops) s.position], [_sonTra, null, _cho]);
      expect([for (final s in day.stops) s.type], [
        TripMapPlaceType.attraction,
        TripMapPlaceType.dining,
        TripMapPlaceType.lodging,
      ]);
      expect(day.segments, isEmpty);
      expect(map.title, 'Đà Nẵng, Hội An');
    });

    test('TC-T221-3: loại lạ thì để trống, màn ghi "chưa xác định"', () async {
      final map = await _load(trip(StopType.other));
      expect(map.days.single.stops.last.type, isNull);
    });

    test('TC-T221-4: cùng một nơi ở hai ngày và hai lần trong ngày là ba điểm dừng riêng', () async {
      final map = await _load(
        _trip([
          SharedDay(dayIndex: 1, activities: [_at('p1', 'Chợ Hàn', position: _cho), _at('p1', 'Chợ Hàn', position: _cho)]),
          SharedDay(dayIndex: 2, activities: [_at('p1', 'Chợ Hàn', position: _cho)]),
        ]),
      );
      final stops = [for (final d in map.days) ...d.stops];
      expect({for (final s in stops) s.activityId}, hasLength(3));
      expect({for (final s in stops) s.placeId}, {'p1'});
    });
  });

  testWidgets('TC-T221-4: cùng một nơi hai lần trong ngày thì chọn điểm này không chọn điểm kia', (tester) async {
    final env = await _open(tester, [
      () => Ok(
        _trip([
          SharedDay(dayIndex: 1, activities: [_at('p1', 'Chợ Hàn', position: _cho), _at('p1', 'Chợ Hàn', position: _cho)]),
        ]),
      ),
    ]);
    await tester.tap(find.byTooltip('Nơi sau'));
    await tester.pumpAndSettle();
    expect([for (final p in env.map.args!.pins) p.selected], [false, true]);
  });

  testWidgets('TC-T221-7: có ngày đi thì tab và thẻ ghi ngày tháng, không có tuyến', (tester) async {
    final env = await _open(tester, [() => Ok(_twoDays())]);

    expect(env.pinLabels, ['1', '2']);
    expect(env.map.args!.routes, isEmpty);
    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(_selectedTabs(tester, ['Tất cả', '10 thg 1', '11 thg 1']), ['10 thg 1']);

    await _openList(tester);
    expect(find.text(_noRoute), findsOneWidget);
    expect(env.repo.ids, ['t1']);
  });

  testWidgets('TC-T221-8: ẩn ngày đi thì ghi "Ngày 1", "Ngày 2"', (tester) async {
    final env = await _open(tester, [() => Ok(_twoDays(dates: false))]);

    expect(_tab('Tất cả'), findsOneWidget);
    expect(_tab('Ngày 1'), findsOneWidget);
    expect(_tab('Ngày 2'), findsOneWidget);
    expect(find.text('Ngày 1 · 08:00'), findsOneWidget);
    expect([for (final p in env.map.args!.pins) p.title], ['Bán đảo Sơn Trà', 'Chợ Hàn']);

    await _tapTab(tester, 'Ngày 2');
    expect([for (final p in env.map.args!.pins) p.title], ['Phố cổ Hội An']);

    await _tapTab(tester, 'Tất cả');
    expect(env.pinLabels, ['1·1', '1·2', '2·1']);
  });

  testWidgets('TC-T221-9: mở RD-06 đúng nơi, quay lại còn ngày và nơi đang chọn', (tester) async {
    final env = await _open(tester, [() => Ok(_twoDays())]);
    await _tapTab(tester, '11 thg 1');
    await tester.tap(find.byTooltip('Nơi sau'));
    await tester.pumpAndSettle();
    expect(find.text('2/2 · Lịch trình'), findsOneWidget);

    await tester.tap(find.text('Xem chi tiết'));
    await tester.pumpAndSettle();
    expect(env.opened, [('p4', 'Quán không rõ chỗ')]);
    expect(find.text('RD-06'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(_selectedTabs(tester, ['Tất cả', '10 thg 1', '11 thg 1']), ['11 thg 1']);
    expect(find.text('2/2 · Lịch trình'), findsOneWidget);
    expect(env.repo.ids, hasLength(1));

    env.opened.clear();
    await _openList(tester);
    await tester.ensureVisible(_unlocatableRow);
    await tester.pumpAndSettle();
    await tester.tap(_unlocatableRow);
    await tester.pumpAndSettle();
    expect(env.opened, [('p4', 'Quán không rõ chỗ')]);
  });

  testWidgets('TC-T221-10: lỗi và mất mạng có Thử lại, mỗi lần bấm tải lại chuyến', (tester) async {
    final l = lookupAppLocalizations(const Locale('vi'));
    final env = await _open(tester, [
      () => const Err(ServerFailure()),
      () => const Err(OfflineFailure()),
      () => Ok(_twoDays()),
    ]);
    expect(find.text(l.stateErrorMessage), findsOneWidget);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text(l.stateOfflineMessage), findsOneWidget);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(env.repo.ids, hasLength(3));
    expect(find.text('Bán đảo Sơn Trà'), findsOneWidget);
  });

  testWidgets('TC-T221-10: không nơi nào có vị trí thì báo, có danh sách và lối về', (tester) async {
    await _open(tester, [
      () => Ok(_trip([SharedDay(dayIndex: 1, activities: [_at('p1', 'Quán một'), _at('p2', 'Quán hai')])])),
    ]);
    expect(find.text(_noLocatable), findsOneWidget);
    expect(find.text('Quán một'), findsWidgets);

    await tester.tap(find.text('Xem dạng danh sách'));
    await tester.pumpAndSettle();
    expect(find.byType(TripMapScreen), findsNothing);
  });

  testWidgets('TC-T221-10: chuyến không còn lịch trình thì báo như trên, không có hàng ngày', (tester) async {
    await _open(tester, [() => Ok(_trip(null))]);
    expect(find.text(_noLocatable), findsOneWidget);
    expect(find.text('Tất cả'), findsNothing);

    await tester.tap(find.text('Xem dạng danh sách'));
    await tester.pumpAndSettle();
    expect(find.byType(TripMapScreen), findsNothing);
  });

  testWidgets('TC-T221-11: không còn xem được thì đóng màn, báo câu của máy chủ hoặc câu của app', (tester) async {
    await _open(tester, [() => const Err(_gone)]);
    expect(find.byType(TripMapScreen), findsNothing);
    expect(find.text('Không tìm thấy chuyến đi được chia sẻ.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _open(tester, [() => const Err(ApiFailure(code: 'COMMUNITY_SHARED_TRIP_NOT_FOUND'))]);
    expect(find.byType(TripMapScreen), findsNothing);
    expect(find.text('Chuyến này không còn được chia sẻ'), findsOneWidget);
  });

  testWidgets('TC-T221-16: 360×640, chữ 130%, ẩn ngày đi thì không tràn, nút cao từ 48', (tester) async {
    await _open(tester, [() => Ok(_twoDays(dates: false))], textScale: 1.3);
    expect(tester.takeException(), isNull);
    for (final button in find.byType(AppButton).evaluate()) {
      expect(button.size!.height, greaterThanOrEqualTo(48));
    }
    for (final label in ['Tất cả', 'Ngày 1', 'Ngày 2']) {
      expect(tester.getSize(_tab(label).first).height, greaterThanOrEqualTo(48));
    }
    await _openList(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TC-T221-19: ẩn ngày đi thì thẻ nổi, danh sách không lộ ngày tháng nào', (tester) async {
    final env = await _open(tester, [() => Ok(_twoDays(dates: false))]);
    expect(env.map.args!.pins.firstWhere((p) => p.selected).calloutMeta, 'Ngày 1');
    final dated = RegExp(r'thg|Th [2-7]|CN');
    expect(_allTexts(tester).where(dated.hasMatch), isEmpty);

    await _tapTab(tester, 'Tất cả');
    await _openList(tester);
    // Một ở hàng ngày, một là tiêu đề trong danh sách.
    expect(find.text('Ngày 1'), findsNWidgets(2));
    expect(find.text('Ngày 2'), findsNWidgets(2));
    expect(_allTexts(tester).where(dated.hasMatch), isEmpty);
  });

  for (final (name, failure) in <(String, Failure)>[
    ('401', const UnauthenticatedFailure(code: 'AUTH_TOKEN_EXPIRED')),
    ('403', const ApiFailure(code: 'ACCOUNT_NOT_REGISTERED')),
  ]) {
    testWidgets('TC-T221-21: lỗi phiên $name thì màn còn mở, có Thử lại, không báo ngừng chia sẻ', (tester) async {
      await _open(tester, [() => Err(failure)]);
      expect(find.byType(TripMapScreen), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('TC-T221-23: ẩn ngày đi thì mỗi lúc đúng một tab được chọn', (tester) async {
    await _open(tester, [() => Ok(_twoDays(dates: false))]);
    const tabs = ['Tất cả', 'Ngày 1', 'Ngày 2'];
    expect(_selectedTabs(tester, tabs), ['Ngày 1']);
    await _tapTab(tester, 'Ngày 2');
    expect(_selectedTabs(tester, tabs), ['Ngày 2']);
    await _tapTab(tester, 'Tất cả');
    expect(_selectedTabs(tester, tabs), ['Tất cả']);
  });

  testWidgets('TC-T221-24: ẩn ngày đi, ngày 1 trống thì mở ở ngày 2', (tester) async {
    final env = await _open(tester, [
      () => Ok(
        _trip([
          const SharedDay(dayIndex: 1),
          SharedDay(dayIndex: 2, activities: [_at('p1', 'Chợ Hàn', position: _cho)]),
        ]),
      ),
    ]);
    expect(_selectedTabs(tester, ['Tất cả', 'Ngày 1', 'Ngày 2']), ['Ngày 2']);
    expect(env.pinLabels, ['1']);

    await _tapTab(tester, 'Ngày 1');
    expect(find.text('Ngày này chưa có hoạt động.'), findsOneWidget);
    expect(env.map.args!.pins, isEmpty);
  });

  testWidgets('TC-T221-27: đang tải thì thanh trên ghi "Chuyến được chia sẻ", chưa có hàng ngày', (tester) async {
    final reply = Completer<Result<SharedTripDetail>>();
    await _open(tester, [() => reply.future], settle: false);
    expect(find.text('Chuyến được chia sẻ'), findsOneWidget);
    expect(find.text('Tất cả'), findsNothing);

    reply.complete(Ok(_twoDays()));
    await tester.pumpAndSettle();
    expect(find.text('Chuyến được chia sẻ'), findsNothing);
    expect(find.text('Đà Nẵng'), findsOneWidget);
  });
}
