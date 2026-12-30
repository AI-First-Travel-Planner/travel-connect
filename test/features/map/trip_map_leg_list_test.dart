// TASK-087 · TC-09, 10, 12, 31 → 38, 45: tay nắm của tấm dưới, danh sách chặng (RD-56c, 56d), nơi không định vị được (RD-56e).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/features/map/data/trip_map_repository_provider.dart';
import 'package:travel_connect/features/map/domain/trip_map.dart';
import 'package:travel_connect/features/map/presentation/trip_map_screen.dart';
import 'package:travel_connect/features/map/state/trip_map_photos_controller.dart';

import '../../support/fake_trip_map_photos_repository.dart';
import '../../support/fake_trip_map_repository.dart';
import '../../support/recording_app_map.dart';
import '../../support/trip_map_sample.dart';

const _noRoute = 'Không có dữ liệu tuyến đường';
const _estimate = 'Thời gian và quãng đường là ước tính.';
const _osm = '© OpenStreetMap contributors';
const _expand = 'Xem danh sách chặng';
const _collapse = 'Thu gọn';

class _Env {
  _Env({TripMap? data, TripMapScenario scenario = TripMapScenario.normal, Duration? delay})
    : repo = FakeTripMapRepository(data: data, scenario: scenario, delay: delay);

  final FakeTripMapRepository repo;
  final map = RecordingAppMap();
  final opened = <String>[];

  RecordingMapController get camera => map.controller;
}

/// [height] 2400: tấm mở đủ cao để cả danh sách nằm trong khung, không phải cuộn khi tìm chữ.
Future<void> _open(
  WidgetTester tester,
  _Env env, {
  double height = 2400,
  DateTime? date,
  double textScale = 1,
  bool dark = false,
  bool settle = true,
}) async {
  tester.view.physicalSize = Size(1080, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  AppColors.apply(dark ? Brightness.dark : Brightness.light);
  addTearDown(AppColors.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        tripMapRepositoryProvider.overrideWithValue(env.repo),
        tripMapPhotosRepositoryProvider.overrideWithValue(FakeTripMapPhotosRepository()),
        ...env.map.overrides,
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) =>
            MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TripMapScreen(
                    tripId: sampleTripId,
                    title: 'Đà Nẵng',
                    initialDate: date ?? DateTime(2026, 12, 25),
                    onOpenActivity: env.opened.add,
                  ),
                ),
              ),
              child: const Text('Mở bản đồ'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở bản đồ'));
  if (!settle) return;
  await tester.pumpAndSettle();
  env.map.styleLoaded();
  await tester.pumpAndSettle();
}

Finder get _sheet => find.byKey(const ValueKey('trip-map-sheet'));
Finder get _handle => find.byKey(const ValueKey('trip-map-handle'));
Finder get _list => find.byKey(const ValueKey('trip-map-leg-list'));
Finder _inList(String text) => find.descendant(of: _list, matching: find.text(text));

Future<void> _toggle(WidgetTester tester) async {
  await tester.tap(_handle);
  await tester.pumpAndSettle();
}

Future<void> _tapDay(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void _expectHandle(WidgetTester tester, String label, {required bool enabled}) => expect(
  tester.getSemantics(_handle),
  isSemantics(label: label, isButton: true, hasEnabledState: true, isEnabled: enabled, hasTapAction: enabled),
);

void main() {
  group('TC-31 · tay nắm', () {
    testWidgets('chạm mở danh sách, chạm lại về thẻ, nhãn đọc đổi theo', (tester) async {
      final env = _Env();
      await _open(tester, env, height: 640);
      expect(_list, findsNothing);
      _expectHandle(tester, _expand, enabled: true);
      expect(tester.getSize(_handle).height, greaterThanOrEqualTo(48));

      await _toggle(tester);
      expect(_list, findsOneWidget);
      expect(find.byType(PageView), findsNothing);
      _expectHandle(tester, _collapse, enabled: true);

      await _toggle(tester);
      expect(_list, findsNothing);
      expect(find.text('1/4 · Lịch trình'), findsOneWidget);
      _expectHandle(tester, _expand, enabled: true);
    });

    testWidgets('kéo lên mở, kéo xuống thu; kéo ngược chiều không đổi mức', (tester) async {
      await _open(tester, _Env(), height: 640);

      await tester.drag(_handle, const Offset(0, 60));
      await tester.pumpAndSettle();
      expect(_list, findsNothing);

      await tester.drag(_handle, const Offset(0, -60));
      await tester.pumpAndSettle();
      expect(_list, findsOneWidget);

      await tester.drag(_handle, const Offset(0, -60));
      await tester.pumpAndSettle();
      expect(_list, findsOneWidget);

      await tester.drag(_handle, const Offset(0, 60));
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
    });

    testWidgets('mở: tấm cao tối đa 60% màn, MapInsets đổi theo, camera đứng yên', (tester) async {
      final env = _Env();
      await _open(tester, env, height: 640);
      final fits = env.camera.fitAllCalls.length;
      final collapsed = env.map.args!.insets.bottom;

      await _toggle(tester);

      expect(tester.getSize(_sheet).height, lessThanOrEqualTo(640 * 0.6 + 0.01));
      expect(env.map.args!.insets.bottom, closeTo(tester.getSize(_sheet).height, 0.01));
      expect(env.map.args!.insets.bottom, isNot(collapsed));
      expect(env.camera.fitAllCalls, hasLength(fits));
      expect(env.camera.ensureInsets, isEmpty);

      await _toggle(tester);
      expect(env.map.args!.insets.bottom, collapsed);
    });

    testWidgets('chọn ghim khi tấm đang mở rồi thu: thẻ là nơi vừa chọn', (tester) async {
      final env = _Env();
      await _open(tester, env, height: 640);
      await _toggle(tester);

      env.map.args!.onPinTap(cauRongId);
      await tester.pumpAndSettle();
      expect(_list, findsOneWidget);

      await _toggle(tester);
      expect(find.text('4/4 · Lịch trình'), findsOneWidget);
      expect(find.descendant(of: _sheet, matching: find.text('Cầu Rồng')), findsOneWidget);
    });

    testWidgets('đổi ngày khi đang mở: giữ mức mở, danh sách về đầu', (tester) async {
      await _open(tester, _Env(), height: 640);
      await _toggle(tester);
      await tester.drag(_list, const Offset(0, -200));
      await tester.pumpAndSettle();
      final scrollable = find.descendant(of: _list, matching: find.byType(Scrollable));
      expect(tester.state<ScrollableState>(scrollable).position.pixels, greaterThan(0));

      await _tapDay(tester, 'Tất cả');

      expect(_list, findsOneWidget);
      expect(tester.state<ScrollableState>(scrollable).position.pixels, 0);
      expect(_inList('Bán đảo Sơn Trà'), findsOneWidget);
    });
  });

  group('TC-10 · danh sách chặng của ngày', () {
    testWidgets('nơi, chặng, đoạn không tuyến, thiếu thời gian, mục không định vị được', (tester) async {
      await _open(tester, _Env());
      await _toggle(tester);

      for (final text in ['Bán đảo Sơn Trà', '08:30', 'Bảo tàng Điêu khắc Chăm', 'Cầu Rồng', '15:00']) {
        expect(_inList(text), findsOneWidget, reason: text);
      }
      expect(_inList('Taxi, xe công nghệ · 25 phút · 11.8 km'), findsOneWidget);
      expect(_inList('Taxi, xe công nghệ · thời gian chưa xác định · 3.2 km'), findsOneWidget);
      expect(_inList('Không định vị được (1)'), findsOneWidget);
      expect(_inList('Nơi thứ 3 của ngày 1'), findsOneWidget);
      expect(_inList('Quán D'), findsNWidgets(2));

      // Giữa nơi 2 và nơi 3 chỉ có câu "không có dữ liệu", không có dòng chặng.
      final between = tester.getTopLeft(_inList(_noRoute).first).dy;
      expect(between, greaterThan(tester.getTopLeft(_inList('Bảo tàng Điêu khắc Chăm')).dy));
      expect(between, lessThan(tester.getTopLeft(_inList('Quán D').first).dy));
      expect(find.descendant(of: _list, matching: find.byIcon(AppIcons.travelTaxi)), findsNWidgets(2));
    });

    testWidgets('nhãn đọc "Nơi {i}, ngày {n}: {tên}", mỗi dòng nơi cao ≥ 48dp', (tester) async {
      await _open(tester, _Env());
      await _toggle(tester);

      final row = find.byKey(const ValueKey('trip-map-row-$chamId'));
      expect(tester.getSemantics(row), isSemantics(label: 'Nơi 2, ngày 1: Bảo tàng Điêu khắc Chăm', isButton: true, hasTapAction: true));
      for (final id in [sonTraId, chamId, quanDId, cauRongId]) {
        expect(tester.getSize(find.byKey(ValueKey('trip-map-row-$id'))).height, greaterThanOrEqualTo(48));
      }
      expect(tester.getSize(find.byKey(const ValueKey('trip-map-unlocatable-$quanDId'))).height, greaterThanOrEqualTo(48));
    });
  });

  testWidgets('TC-09 · TC-36: "Tất cả" có tiêu đề từng ngày, ngày trống có câu báo, không nối chặng giữa hai ngày', (tester) async {
    final env = _Env();
    await _open(tester, env);
    await _tapDay(tester, 'Tất cả');
    await _toggle(tester);

    expect([for (final p in env.map.args!.pins) p.label], ['1·1', '1·2', '1·4', '3·1', '3·2']);
    for (final text in ['Ngày 1 · Th 6, 25/12', 'Ngày 2 · Th 7, 26/12', 'Ngày 3 · CN, 27/12', '1·3', '3·1']) {
      expect(_inList(text), findsWidgets, reason: text);
    }
    final empty = tester.getTopLeft(_inList('Ngày này chưa có hoạt động.')).dy;
    expect(empty, greaterThan(tester.getTopLeft(_inList('Ngày 2 · Th 7, 26/12')).dy));
    expect(empty, lessThan(tester.getTopLeft(_inList('Ngày 3 · CN, 27/12')).dy));
    // Ngày 1: hai đoạn không tuyến. Ngày 3: đoạn có tuyến. Giữa hai ngày không thêm dòng nào.
    expect(_inList(_noRoute), findsNWidgets(2));
    expect(_inList('Xe máy · 15 phút · 5.2 km'), findsOneWidget);
  });

  testWidgets('TC-36: mọi nơi có toạ độ → không có mục "Không định vị được", không có tiêu đề ngày', (tester) async {
    await _open(tester, _Env(), date: DateTime(2026, 12, 27));
    await _toggle(tester);

    expect(_inList('Biển Mỹ Khê'), findsOneWidget);
    expect(find.textContaining('Không định vị được'), findsNothing);
    expect(_inList('Ngày 3 · CN, 27/12'), findsNothing);
  });

  group('TC-32 · chạm nơi trong danh sách', () {
    for (final (visible, calls) in [(false, 1), (true, 0)]) {
      testWidgets('"Cầu Rồng", isVisible = $visible → thẻ "4/4", ensureVisible gọi $calls lần', (tester) async {
        final env = _Env();
        await _open(tester, env, height: 640);
        final collapsed = env.map.args!.insets.bottom;
        await _toggle(tester);
        env.camera.visible = visible;

        await tester.scrollUntilVisible(_inList('Cầu Rồng'), 80, scrollable: find.descendant(of: _list, matching: find.byType(Scrollable)));
        await tester.tap(_inList('Cầu Rồng'));
        await tester.pumpAndSettle();

        expect(_list, findsNothing);
        expect(find.text('4/4 · Lịch trình'), findsOneWidget);
        expect(env.map.args!.pins.singleWhere((p) => p.selected).id, cauRongId);
        expect(env.camera.ensureInsets, hasLength(calls));
        // Đo theo tấm đã thu, không theo tấm đang mở.
        expect(env.camera.isVisibleInsets.last.bottom, collapsed);
      });
    }

    testWidgets('chạm nơi đang chọn sẵn mà ghim bị che: vẫn thu tấm và dời bản đồ', (tester) async {
      final env = _Env();
      await _open(tester, env, height: 640);
      await _toggle(tester);
      env.camera.visible = false;

      await tester.tap(_inList('Bán đảo Sơn Trà'));
      await tester.pumpAndSettle();

      expect(find.text('1/4 · Lịch trình'), findsOneWidget);
      expect(env.camera.ensureInsets, hasLength(1));
    });

    testWidgets('chạm nơi không có toạ độ trong chuỗi: hiện thẻ của nơi đó, bản đồ đứng yên', (tester) async {
      final env = _Env();
      await _open(tester, env);
      await _toggle(tester);
      env.camera.visible = false;

      await tester.tap(find.byKey(const ValueKey('trip-map-row-$quanDId')));
      await tester.pumpAndSettle();

      expect(find.text('3/4 · Lịch trình'), findsOneWidget);
      expect(find.text('Không định vị được trên bản đồ'), findsOneWidget);
      expect(env.camera.ensureInsets, isEmpty);
    });
  });

  testWidgets('TC-33: chặng đi bộ có phút, mét mà không có tuyến → cả dòng chặng và câu không có tuyến', (tester) async {
    final data = editedTripMap((map, itinerary) {
      legsOf(itinerary, 0).first
        ..['transportMode'] = 'walking'
        ..['duration'] = {'minutes': 7, 'status': 'known'}
        ..['distance'] = {'meters': 600, 'status': 'known'};
      final segments = mapDayOf(map, 0)['segments'] as List<dynamic>;
      (segments.first as Map<String, dynamic>)
        ..['status'] = 'unavailable'
        ..['encodedPolyline'] = null;
    });
    await _open(tester, _Env(data: data));
    await _toggle(tester);

    expect(_inList('Đi bộ · 7 phút · 0.6 km'), findsOneWidget);
    expect(find.descendant(of: _list, matching: find.byIcon(AppIcons.travelWalking)), findsOneWidget);
    expect(_inList(_noRoute), findsNWidgets(3));
  });

  testWidgets('TC-34: chạm dòng trong mục "Không định vị được" → mở RD-57 của nơi đó, tấm giữ mức mở', (tester) async {
    final env = _Env();
    await _open(tester, env);
    await _toggle(tester);

    await tester.tap(_inList('Nơi thứ 3 của ngày 1'));
    await tester.pumpAndSettle();

    expect(env.opened, [quanDId]);
    expect(_list, findsOneWidget);
  });

  group('TC-35 · thiếu dữ liệu chặng', () {
    Future<void> openWith(WidgetTester tester, Map<String, Object?> leg) async {
      await _open(tester, _Env(data: editedTripMap((_, itinerary) => legsOf(itinerary, 0).first.addAll(leg))));
      await _toggle(tester);
    }

    testWidgets('thiếu phương tiện và mét → "chưa xác định" ở đúng chỗ, không có số 0', (tester) async {
      await openWith(tester, {
        'transportMode': null,
        'duration': {'minutes': 12, 'status': 'known'},
        'distance': {'meters': null, 'status': 'unknown'},
      });
      expect(_inList('chưa xác định · 12 phút · chưa xác định'), findsOneWidget);
      expect(find.descendant(of: _list, matching: find.textContaining('0 phút')), findsNothing);
      expect(find.descendant(of: _list, matching: find.textContaining('0.0 km')), findsNothing);
    });

    testWidgets('0 phút đã biết → "0 phút"', (tester) async {
      await openWith(tester, {
        'duration': {'minutes': 0, 'status': 'known'},
      });
      expect(_inList('Taxi, xe công nghệ · 0 phút · 11.8 km'), findsOneWidget);
    });
  });

  group('Chặng thiếu hết dữ liệu', () {
    const unknown = 'chưa xác định · thời gian chưa xác định · chưa xác định';

    for (final (name, edit) in <(String, void Function(Map<String, dynamic>))>[
      ('lịch không có chặng', (itinerary) => legsOf(itinerary, 0).removeAt(0)),
      (
        'chặng rỗng cả bốn phần',
        (itinerary) => legsOf(itinerary, 0).first
          ..['transportMode'] = null
          ..['duration'] = {'minutes': null, 'status': 'unknown'}
          ..['distance'] = {'meters': null, 'status': 'unknown'}
          ..['source'] = null,
      ),
    ]) {
      testWidgets('có tuyến, $name → dòng chặng ghi "chưa xác định", không để trống', (tester) async {
        await _open(tester, _Env(data: editedTripMap((_, itinerary) => edit(itinerary))));
        await _toggle(tester);

        final line = tester.getTopLeft(_inList(unknown)).dy;
        expect(line, greaterThan(tester.getTopLeft(_inList('Bán đảo Sơn Trà')).dy));
        expect(line, lessThan(tester.getTopLeft(_inList('Bảo tàng Điêu khắc Chăm')).dy));
        // Đoạn 1→2 có tuyến, chỉ hai đoạn sau không có.
        expect(_inList(_noRoute), findsNWidgets(2));
      });
    }

    testWidgets('không tuyến, lịch có chặng nhưng rỗng cả bốn phần → cả dòng chặng và câu không có tuyến', (tester) async {
      final data = editedTripMap((_, itinerary) {
        legsOf(itinerary, 0).last
          ..['transportMode'] = null
          ..['duration'] = {'minutes': null, 'status': 'unknown'}
          ..['distance'] = {'meters': null, 'status': 'unknown'}
          ..['source'] = null;
      });
      await _open(tester, _Env(data: data));
      await _toggle(tester);

      // Đoạn 3→4 có chặng rỗng; đoạn 2→3 không có chặng nên chỉ có câu không có tuyến.
      final line = tester.getTopLeft(_inList(unknown)).dy;
      expect(line, greaterThan(tester.getTopLeft(find.byKey(const ValueKey('trip-map-row-$quanDId'))).dy));
      expect(line, lessThan(tester.getTopLeft(_inList('Cầu Rồng')).dy));
      expect(_inList(_noRoute), findsNWidgets(2));
    });

    testWidgets('không tuyến, không chặng → chỉ câu không có tuyến', (tester) async {
      await _open(tester, _Env());
      await _toggle(tester);
      expect(_inList(unknown), findsNothing);
      expect(_inList(_noRoute), findsNWidgets(2));
    });
  });

  testWidgets('FR-T087-2: nơi thiếu giờ → bỏ phần giờ, không ghi thay', (tester) async {
    final data = editedTripMap((_, itinerary) {
      final day = (itinerary['days'] as List<dynamic>).first as Map<String, dynamic>;
      ((day['activities'] as List<dynamic>)[1] as Map<String, dynamic>)['startTime'] = null;
    });
    await _open(tester, _Env(data: data));
    await _toggle(tester);

    final row = find.byKey(const ValueKey('trip-map-row-$chamId'));
    final texts = tester.widgetList<Text>(find.descendant(of: row, matching: find.byType(Text))).map((w) => w.data);
    expect(texts, ['2', 'Bảo tàng Điêu khắc Chăm']);
  });

  group('TC-12 · không nơi nào có toạ độ', () {
    testWidgets('câu báo, danh sách hiện sẵn, tay nắm tắt; "Xem dạng danh sách" đóng màn', (tester) async {
      final env = _Env(data: editedTripMap((map, _) => dropCoordinates(map, 0)));
      await _open(tester, env);

      expect(find.text('Chưa có địa điểm nào định vị được trên bản đồ.'), findsOneWidget);
      expect(_inList('Bán đảo Sơn Trà'), findsNWidgets(2));
      expect(_inList('Không định vị được (4)'), findsOneWidget);
      _expectHandle(tester, _collapse, enabled: false);

      await tester.tap(find.byKey(const ValueKey('trip-map-row-$chamId')));
      await tester.pumpAndSettle();
      expect(env.opened, [chamId], reason: 'không có thẻ để hiện, nên mở RD-57');
      expect(find.text('2/4 · Lịch trình'), findsOneWidget);
      expect(_list, findsOneWidget);

      await tester.tap(find.text('Xem dạng danh sách'));
      await tester.pumpAndSettle();
      expect(find.byType(TripMapScreen), findsNothing);
    });

    testWidgets('sang ngày có toạ độ: về thẻ một nơi', (tester) async {
      await _open(tester, _Env(data: editedTripMap((map, _) => dropCoordinates(map, 0))));
      await _tapDay(tester, '27 thg 12');
      expect(_list, findsNothing);
      expect(find.text('1/2 · Lịch trình'), findsOneWidget);
    });
  });

  group('TC-37 · tay nắm tắt', () {
    for (final scenario in [TripMapScenario.error, TripMapScenario.offline, TripMapScenario.empty]) {
      testWidgets(scenario.name, (tester) async {
        await _open(tester, _Env(scenario: scenario), height: 640);
        _expectHandle(tester, _expand, enabled: false);

        await tester.tap(_handle, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(_list, findsNothing);
      });
    }

    testWidgets('đang tải', (tester) async {
      await _open(tester, _Env(delay: const Duration(seconds: 2)), height: 640, settle: false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      _expectHandle(tester, _expand, enabled: false);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      _expectHandle(tester, _expand, enabled: true);
    });
  });

  group('TC-38 · cỡ chữ lớn, màn 360×640', () {
    for (final (scale, dark) in [(1.3, false), (1.3, true), (2.0, false)]) {
      testWidgets('${(scale * 100).round()}% ${dark ? 'tối' : 'sáng'}: không tràn', (tester) async {
        await _open(tester, _Env(), height: 640, textScale: scale, dark: dark);
        await _toggle(tester);
        expect(tester.takeException(), isNull);
        await _tapDay(tester, 'Tất cả');
        await tester.fling(_list, const Offset(0, -2000), 3000);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('${(scale * 100).round()}% ${dark ? 'tối' : 'sáng'}, không nơi nào có toạ độ: không tràn', (tester) async {
        final data = editedTripMap((map, _) => dropCoordinates(map, 0));
        await _open(tester, _Env(data: data), height: 640, textScale: scale, dark: dark);
        expect(_list, findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('TC-45 · ước tính và nguồn ở cuối danh sách', () {
    void walkingSource(Map<String, dynamic> itinerary) => legsOf(itinerary, 0).last
      ..['transportMode'] = 'walking'
      ..['source'] = {'name': 'Ước lượng theo đường chim bay', 'isEstimate': true, 'updatedAt': null};

    testWidgets('Vietmap và ước lượng: câu ước tính, hai nguồn, không có ©', (tester) async {
      await _open(tester, _Env(data: editedTripMap((_, itinerary) => walkingSource(itinerary))));
      await _toggle(tester);

      expect(_inList(_estimate), findsOneWidget);
      expect(_inList('Nguồn: Vietmap, Ước lượng theo đường chim bay'), findsOneWidget);
      expect(find.textContaining('©'), findsNothing);
      expect(
        tester.getTopLeft(_inList(_estimate)).dy,
        greaterThan(tester.getTopLeft(_inList('Không định vị được (1)')).dy),
      );
    });

    testWidgets('thêm nguồn OpenStreetMap → có dòng ghi công', (tester) async {
      final data = editedTripMap((_, itinerary) {
        walkingSource(itinerary);
        legsOf(itinerary, 0).insert(1, {
          'id': '01900000-0000-7000-8000-0000000a2002',
          'fromActivityId': chamId,
          'toActivityId': quanDId,
          'transportMode': 'walking',
          'duration': {'minutes': 9, 'status': 'known'},
          'distance': {'meters': 700, 'status': 'known'},
          'source': {'name': 'OpenStreetMap (Valhalla)', 'isEstimate': true, 'updatedAt': null},
        });
      });
      await _open(tester, _Env(data: data));
      await _toggle(tester);

      expect(_inList('Nguồn: Vietmap, OpenStreetMap (Valhalla), Ước lượng theo đường chim bay'), findsOneWidget);
      expect(_inList(_osm), findsOneWidget);
    });

    testWidgets('mọi chặng thiếu cả phút lẫn mét → không có khối này', (tester) async {
      final data = editedTripMap((_, itinerary) {
        for (final leg in legsOf(itinerary, 0)) {
          leg['duration'] = {'minutes': null, 'status': 'unknown'};
          leg['distance'] = {'meters': null, 'status': 'unknown'};
        }
      });
      await _open(tester, _Env(data: data));
      await _toggle(tester);

      expect(_inList(_estimate), findsNothing);
      expect(find.textContaining('Nguồn:'), findsNothing);
      expect(find.textContaining('©'), findsNothing);
    });

    testWidgets('chặng không phải ước tính: chỉ có nguồn; "Tất cả" bỏ tên nguồn trùng', (tester) async {
      await _open(tester, _Env(), date: DateTime(2026, 12, 27));
      await _toggle(tester);
      expect(_inList(_estimate), findsNothing);
      expect(_inList('Nguồn: Vietmap'), findsOneWidget);

      await _tapDay(tester, 'Tất cả');
      expect(_inList(_estimate), findsOneWidget);
      expect(_inList('Nguồn: Vietmap'), findsOneWidget);
    });
  });
}
