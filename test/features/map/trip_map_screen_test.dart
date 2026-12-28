// TASK-086 · TC-06, 07, 08, 11, 13, 14, 15, 21, 24 → 28, 30, 42, 43: màn RD-56 và lối vào từ RD-63.
// Bản đồ thay bằng `RecordingAppMap` của TASK-031: không cần SDK thật.


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/design_system/tokens/app_typography.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/map/app_map.dart';
import 'package:travel_connect/core/map/map_probe.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/features/itinerary/data/fake_itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/presentation/activity_detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/map/data/dto/trip_map_dto.dart';
import 'package:travel_connect/features/map/data/trip_map_mapper.dart';
import 'package:travel_connect/features/map/data/trip_map_repository_provider.dart';
import 'package:travel_connect/features/map/domain/trip_map.dart';
import 'package:travel_connect/features/map/presentation/trip_map_screen.dart';
import 'package:travel_connect/features/map/presentation/trip_map_sheet.dart';
import 'package:travel_connect/features/map/state/trip_map_photos_controller.dart';

import '../../support/fake_trip_map_photos_repository.dart';
import '../../support/fake_trip_map_repository.dart';
import '../../support/recording_app_map.dart';
import '../../support/sample_plan.dart';
import '../../support/trip_map_sample.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _noBasemap = 'Không tải được bản đồ.';
const _retry = 'Thử lại';

/// Điều khiển bản đồ giả báo ghim có thấy hay không và ghi lại các lần dời.
class _Controller extends RecordingMapController {
  final ensured = <MapLatLng>[];

  @override
  Future<void> ensureVisible(MapLatLng point, MapInsets insets) async {
    ensured.add(point);
    await super.ensureVisible(point, insets);
  }
}

class _Env {
  _Env({FakeTripMapRepository? repo, RecordingAppMap? map})
    : repo = repo ?? FakeTripMapRepository(),
      map = map ?? RecordingAppMap();

  final FakeTripMapRepository repo;
  final RecordingAppMap map;
  final opened = <String>[];

  List<Override> get overrides => [
    tripMapRepositoryProvider.overrideWithValue(repo),
    tripMapPhotosRepositoryProvider.overrideWithValue(FakeTripMapPhotosRepository()),
    ...map.overrides,
  ];

  List<String> get pinLabels => [for (final p in map.args!.pins) p.label];
}

/// [textScale] vắng thì giữ cỡ chữ của nền thử (để TC-28 cũ đặt được qua `textScaleFactorTestValue`).
Widget _app(_Env env, Widget home, {List<Override> extra = const [], bool dark = false, double? textScale}) => ProviderScope(
  retry: (_, _) => null,
  overrides: [...env.overrides, ...extra],
  child: MaterialApp(
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: textScale == null
        ? null
        : (context, child) =>
              MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
    home: home,
  ),
);

TripMapScreen _screen(_Env env, {DateTime? date, String? activityId}) => TripMapScreen(
  tripId: sampleTripId,
  title: 'Đà Nẵng',
  initialDate: date,
  initialActivityId: activityId,
  onOpenActivity: env.opened.add,
);

final _day1 = DateTime(2026, 12, 25);

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Mở màn, đợi dữ liệu và bản đồ dựng xong, rồi báo SDK nạp xong kiểu bản đồ.
Future<void> _open(
  WidgetTester tester,
  _Env env, {
  DateTime? date,
  String? activityId,
  bool styleLoaded = true,
  bool dark = false,
  double? textScale,
}) async {
  _phone(tester);
  // App đặt bảng màu theo công tắc trước khi dựng (lib/app/app.dart).
  AppColors.apply(dark ? Brightness.dark : Brightness.light);
  addTearDown(AppColors.reset);
  await tester.pumpWidget(
    _app(env, _screen(env, date: date ?? (activityId == null ? _day1 : null), activityId: activityId), dark: dark, textScale: textScale),
  );
  await tester.pumpAndSettle();
  if (styleLoaded && env.map.args != null) {
    env.map.styleLoaded();
    await tester.pumpAndSettle();
  }
}

Finder get _sheet => find.byKey(const ValueKey('trip-map-sheet'));

Finder _inSheet(Finder f) => find.descendant(of: _sheet, matching: f);

IconButton _iconButton(WidgetTester tester, String tooltip) =>
    tester.widget<IconButton>(find.ancestor(of: find.byTooltip(tooltip), matching: find.byType(IconButton)));

AppButton _appButton(WidgetTester tester, String label) => tester.widget<AppButton>(find.widgetWithText(AppButton, label));

/// Hàng ngày trượt ngang: cuộn tới tab rồi chạm.
Future<void> _tapDay(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// Tab ngày đang được chọn (nhãn đọc màn hình `selected`) trong RD-56.
bool _tabSelected(WidgetTester tester, String label) {
  final tab = find.ancestor(
    of: find.descendant(of: find.byType(TripMapScreen), matching: find.text(label)),
    matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.selected != null),
  );
  return tester.widget<Semantics>(tab.first).properties.selected!;
}

/// Tab nằm trọn trong bề ngang màn (FR-T086-2 "Tab đang chọn luôn thấy trọn").
bool _tabFullyVisible(WidgetTester tester, String label) {
  final tab = find.ancestor(
    of: find.descendant(of: find.byType(TripMapScreen), matching: find.text(label)),
    matching: find.byType(InkWell),
  );
  final rect = tester.getRect(tab.first);
  final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
  return rect.left >= 0 && rect.right <= width;
}

Future<void> _tapTooltip(WidgetTester tester, String tooltip) async {
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

TripMap _noLocatableDay1() {
  final map = sampleMapJson();
  final day = (map['days'] as List<dynamic>).first as Map<String, dynamic>;
  final points = (day['points'] as List<dynamic>).cast<Map<String, dynamic>>();
  (day['unlocatable'] as List<dynamic>).addAll(<Map<String, dynamic>>[
    for (final p in points) {'order': p['order'], 'activityId': p['activityId'], 'placeId': p['placeId'], 'name': p['name'], 'type': p['type']},
  ]);
  points.clear();
  return tripMapFromDtos(ItineraryMapDto.fromJson(map), MapItineraryDto.fromJson(sampleItineraryJson()));
}

void main() {
  group('TC-07 · TC-14 · RD-56 một ngày', () {
    testWidgets('TC-07: ngày 1 có ghim "1", "2", "4", một tuyến, thẻ "1/4 · Lịch trình"', (tester) async {
      final env = _Env();
      await _open(tester, env);

      expect(env.pinLabels, ['1', '2', '4']);
      expect(env.map.args!.routes, hasLength(1));
      expect(find.text('1/4 · Lịch trình'), findsOneWidget);
      expect(_inSheet(find.text('Bán đảo Sơn Trà')), findsOneWidget);
      expect(_iconButton(tester, 'Nơi trước').onPressed, isNull);
      expect(_iconButton(tester, 'Nơi sau').onPressed, isNotNull);
      expect(env.map.args!.pins.first.selected, isTrue);
      expect(env.repo.loads, 1);
    });

    testWidgets('thẻ: ngày, giờ, đánh giá, loại, địa chỉ là tên điểm đến, hai nút', (tester) async {
      final env = _Env();
      await _open(tester, env);

      expect(_inSheet(find.textContaining('Ngày 1')), findsOneWidget);
      expect(_inSheet(find.textContaining('08:30')), findsOneWidget);
      expect(_inSheet(find.textContaining('4,6')), findsOneWidget);
      expect(_inSheet(find.textContaining('1280')), findsOneWidget);
      expect(_inSheet(find.textContaining('Điểm đến')), findsOneWidget);
      // TASK-147 Q1 (Sang duyệt 28/12/2026): dòng địa chỉ là địa chỉ thật của nơi, không còn là tên điểm đến.
      expect(_inSheet(find.text(sonTraAddress)), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'Xem chi tiết'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'Chỉ đường'), findsOneWidget);
    });

    testWidgets('TC-14: "Thấy hết các nơi" gọi fitAll với các ghim đang hiện', (tester) async {
      final env = _Env();
      await _open(tester, env);
      final before = env.map.controller.fitAllCalls.length;

      await _tapTooltip(tester, 'Thấy hết các nơi');

      expect(env.map.controller.fitAllCalls, hasLength(before + 1));
      expect(env.map.controller.fitAllCalls.last, [for (final p in env.map.args!.pins) p.position]);
      expect(env.map.controller.fitAllCalls.last, hasLength(3));
    });

    testWidgets('TC-14: mở với initialActivityId của Cầu Rồng → thẻ "4/4", "Cầu Rồng"', (tester) async {
      final env = _Env();
      await _open(tester, env, activityId: cauRongId);

      expect(find.text('4/4 · Lịch trình'), findsOneWidget);
      expect(_inSheet(find.text('Cầu Rồng')), findsOneWidget);
      expect(_iconButton(tester, 'Nơi sau').onPressed, isNull);
    });

    testWidgets('mở chỉ với ngày 3 → tab ngày 3, ghim "1", "2", một tuyến', (tester) async {
      final env = _Env();
      await _open(tester, env, date: DateTime(2026, 12, 27));

      expect(_tabSelected(tester, '27 thg 12'), isTrue);
      expect(_tabSelected(tester, 'Tất cả'), isFalse);
      expect(_tabFullyVisible(tester, '27 thg 12'), isTrue);
      expect(env.pinLabels, ['1', '2']);
      expect(env.map.args!.routes, hasLength(1));
      expect(env.map.args!.pins.first.colorIndex, 2);
    });
  });

  group('TC-08 · đổi nơi', () {
    testWidgets('"Nơi sau" hai lần → "3/4", "Quán D", không định vị được, "Chỉ đường" tắt', (tester) async {
      final env = _Env();
      await _open(tester, env);

      await _tapTooltip(tester, 'Nơi sau');
      await _tapTooltip(tester, 'Nơi sau');

      expect(find.text('3/4 · Lịch trình'), findsOneWidget);
      expect(_inSheet(find.text('Quán D')), findsOneWidget);
      expect(_inSheet(find.text('Không định vị được trên bản đồ')), findsOneWidget);
      expect(_appButton(tester, 'Chỉ đường').onPressed, isNull);
      expect(_inSheet(find.textContaining('Đánh giá: chưa xác định')), findsOneWidget);
      expect(env.map.args!.pins.where((p) => p.selected), isEmpty, reason: 'nơi này không có ghim');
    });

    testWidgets('vuốt ngang trái → thẻ kế, ghim chọn đổi', (tester) async {
      final env = _Env();
      await _open(tester, env);

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1200);
      await tester.pumpAndSettle();

      expect(find.text('2/4 · Lịch trình'), findsOneWidget);
      expect(env.map.args!.pins.firstWhere((p) => p.selected).title, 'Bảo tàng Điêu khắc Chăm');
    });

    testWidgets('chạm ghim → chọn nơi đó', (tester) async {
      final env = _Env();
      await _open(tester, env);

      env.map.args!.onPinTap(cauRongId);
      await tester.pumpAndSettle();

      expect(find.text('4/4 · Lịch trình'), findsOneWidget);
    });

    testWidgets('ensureVisible chỉ gọi khi ghim ngoài vùng thấy; nơi không toạ độ thì camera đứng yên', (tester) async {
      final env = _Env();
      await _open(tester, env, styleLoaded: false);
      final controller = _Controller()..visible = true;
      env.map.args!.onStyleLoaded(controller);
      await tester.pumpAndSettle();

      await _tapTooltip(tester, 'Nơi sau');
      expect(controller.ensured, isEmpty, reason: 'ghim đã thấy');

      controller.visible = false;
      await _tapTooltip(tester, 'Nơi sau');
      expect(controller.ensured, isEmpty, reason: 'Quán D không có toạ độ');

      await _tapTooltip(tester, 'Nơi sau');
      expect(controller.ensured, [const MapLatLng(16.0610, 108.2272)]);
    });
  });

  group('TC-21 · cả chuyến', () {
    testWidgets('"Tất cả" → ghim "{ngày}·{thứ tự}", ngày 1 và ngày 3 khác colorIndex', (tester) async {
      final env = _Env();
      await _open(tester, env);

      await tester.tap(find.text('Tất cả'));
      await tester.pumpAndSettle();

      expect(env.pinLabels, ['1·1', '1·2', '1·4', '3·1', '3·2']);
      expect([for (final p in env.map.args!.pins) p.colorIndex], [0, 0, 0, 2, 2]);
      expect(env.map.args!.routes.map((r) => r.colorIndex).toSet(), {0, 2});
      expect(find.text('1/6 · Lịch trình'), findsOneWidget);
    });

    testWidgets('đổi ngày → chọn nơi đầu của ngày và gọi fitAll', (tester) async {
      final env = _Env();
      await _open(tester, env);
      final before = env.map.controller.fitAllCalls.length;

      await _tapDay(tester, '27 thg 12');

      expect(env.pinLabels, ['1', '2']);
      expect(find.text('1/2 · Lịch trình'), findsOneWidget);
      expect(_inSheet(find.text('Biển Mỹ Khê')), findsOneWidget);
      expect(env.map.controller.fitAllCalls, hasLength(before + 1));
    });
  });

  group('TC-11 · bốn trạng thái', () {
    testWidgets('đang tải quá 300 ms → khung xương trong tấm dưới', (tester) async {
      final env = _Env(repo: FakeTripMapRepository(delay: const Duration(seconds: 2)));
      _phone(tester);
      await tester.pumpWidget(_app(env, _screen(env, date: _day1)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(Skeleton), findsNothing);

      await tester.pump(const Duration(milliseconds: 400));
      expect(_inSheet(find.byType(Skeleton)), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.byType(Skeleton), findsNothing);
      expect(find.text('1/4 · Lịch trình'), findsOneWidget);
    });

    testWidgets('lỗi → câu lỗi chung, "Thử lại" gọi lại load', (tester) async {
      final env = _Env(repo: FakeTripMapRepository(scenario: TripMapScenario.error));
      await _open(tester, env);

      expect(_inSheet(find.text(_vi.stateErrorMessage)), findsOneWidget);
      expect(env.repo.loads, 1);

      env.repo.scenario = TripMapScenario.normal;
      await tester.tap(_inSheet(find.text(_retry)));
      await tester.pumpAndSettle();

      expect(env.repo.loads, 2);
      expect(find.text('1/4 · Lịch trình'), findsOneWidget);
    });

    testWidgets('mất mạng → câu mất mạng, "Thử lại" gọi lại load', (tester) async {
      final env = _Env(repo: FakeTripMapRepository(scenario: TripMapScenario.offline));
      await _open(tester, env);

      expect(_inSheet(find.text(_vi.stateOfflineMessage)), findsOneWidget);

      await tester.tap(_inSheet(find.text(_retry)));
      await tester.pumpAndSettle();

      expect(env.repo.loads, 2);
    });

    testWidgets('ngày 2 trống → "Ngày này chưa có hoạt động."', (tester) async {
      final env = _Env();
      await _open(tester, env);

      await _tapDay(tester, '26 thg 12');

      expect(_inSheet(find.text('Ngày này chưa có hoạt động.')), findsOneWidget);
      expect(env.map.args!.pins, isEmpty);
    });
  });

  testWidgets('TC-13: phiên bản lệch → load đúng hai lần, không lặp thêm, không hiện lỗi', (tester) async {
    final env = _Env(repo: FakeTripMapRepository()..setItineraryVersionDrift());
    await _open(tester, env);
    await tester.pump(const Duration(seconds: 5));

    expect(env.repo.loads, 2);
    expect(find.text('1/4 · Lịch trình'), findsOneWidget);
    expect(find.text(_vi.stateErrorMessage), findsNothing);
  });

  testWidgets('TC-24: TRIP_NOT_FOUND → snackbar messageVi và đóng màn', (tester) async {
    final env = _Env(
      repo: FakeTripMapRepository(
        scenario: TripMapScenario.error,
        failure: const ApiFailure(code: 'TRIP_NOT_FOUND', messageVi: 'Không tìm thấy chuyến đi.'),
      ),
    );
    _phone(tester);
    await tester.pumpWidget(
      _app(
        env,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _screen(env, date: _day1))),
              child: const Text('Mở bản đồ'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở bản đồ'));
    await tester.pumpAndSettle();

    expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
    expect(find.byType(TripMapScreen), findsNothing);
    expect(find.text('Mở bản đồ'), findsOneWidget);
  });

  testWidgets('§7: ITINERARY_NOT_FOUND không có messageVi → snackbar "Chuyến đi chưa có lịch trình." và đóng màn', (tester) async {
    final env = _Env(
      repo: FakeTripMapRepository(
        scenario: TripMapScenario.error,
        failure: const ApiFailure(code: 'ITINERARY_NOT_FOUND'),
      ),
    );
    _phone(tester);
    await tester.pumpWidget(
      _app(
        env,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _screen(env, date: _day1))),
              child: const Text('Mở bản đồ'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở bản đồ'));
    await tester.pumpAndSettle();

    expect(find.text('Chuyến đi chưa có lịch trình.'), findsOneWidget);
    expect(find.byType(TripMapScreen), findsNothing);
  });

  testWidgets('TC-25: ngày có nơi nhưng không nơi nào có toạ độ → thông báo, thẻ vẫn xem được, "Xem dạng danh sách" đóng màn', (
    tester,
  ) async {
    final env = _Env(repo: FakeTripMapRepository(data: _noLocatableDay1()));
    _phone(tester);
    await tester.pumpWidget(
      _app(
        env,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _screen(env, date: _day1))),
              child: const Text('Mở bản đồ'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở bản đồ'));
    await tester.pumpAndSettle();

    expect(find.text('Chưa có địa điểm nào định vị được trên bản đồ.'), findsOneWidget);
    expect(find.text('1/4 · Lịch trình'), findsOneWidget);
    expect(env.map.args?.pins ?? const <MapPin>[], isEmpty);

    await tester.tap(find.text('Xem dạng danh sách'));
    await tester.pumpAndSettle();

    expect(find.byType(TripMapScreen), findsNothing);
  });

  group('TC-26 · hai nút trên thẻ', () {
    testWidgets('"Chỉ đường" báo bản sau, không rời app', (tester) async {
      final env = _Env();
      await _open(tester, env);

      await tester.tap(find.widgetWithText(AppButton, 'Chỉ đường'));
      await tester.pump();

      expect(find.text('Chỉ đường sẽ có ở bản sau.'), findsOneWidget);
      expect(find.byType(TripMapScreen), findsOneWidget);
    });

    testWidgets('"Xem chi tiết" ở nơi 2 gọi onOpenActivity với đúng hoạt động', (tester) async {
      final env = _Env();
      await _open(tester, env);

      await _tapTooltip(tester, 'Nơi sau');
      await tester.tap(find.widgetWithText(AppButton, 'Xem chi tiết'));
      await tester.pumpAndSettle();

      expect(env.opened, [chamId]);
    });
  });

  group('TC-27 · không có bản đồ nền', () {
    testWidgets('token rỗng → "Không tải được bản đồ."; "Nơi sau" đổi thẻ sang "2/4"', (tester) async {
      final env = _Env(map: RecordingAppMap(key: ''));
      await _open(tester, env);

      expect(find.text(_noBasemap), findsOneWidget);
      expect(find.text('1/4 · Lịch trình'), findsOneWidget);

      await _tapTooltip(tester, 'Nơi sau');

      expect(find.text('2/4 · Lịch trình'), findsOneWidget);
      await _tapDay(tester, '26 thg 12');
      expect(find.text('Ngày này chưa có hoạt động.'), findsOneWidget);
    });
  });

  testWidgets('TC-28: cỡ chữ 1.3, màn 360×640 → không tràn bố cục', (tester) async {
    _phone(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final env = _Env();
    await _open(tester, env);
    expect(tester.takeException(), isNull);

    await _tapTooltip(tester, 'Nơi sau');
    await _tapTooltip(tester, 'Nơi sau');
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Tất cả'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    env.repo.scenario = TripMapScenario.error;
    final error = _Env(repo: FakeTripMapRepository(scenario: TripMapScenario.error));
    await tester.pumpWidget(_app(error, _screen(error, date: _day1)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  group('TC-42 · TC-43 · thử lại', () {
    testWidgets('TC-42: dữ liệu lỗi và bản đồ nền lỗi → "Thử lại" ở tấm dưới nạp lại cả hai', (tester) async {
      var probes = 0;
      final env = _Env(
        repo: FakeTripMapRepository(scenario: TripMapScenario.error),
        map: RecordingAppMap(prober: (_) async => probes++ == 0 ? MapKeyStatus.unavailable : MapKeyStatus.ok),
      );
      await _open(tester, env);
      expect(env.map.mounts, 0);
      expect(find.text(_noBasemap), findsOneWidget);

      env.repo.scenario = TripMapScenario.normal;
      await tester.tap(_inSheet(find.text(_retry)));
      await tester.pumpAndSettle();

      expect(env.repo.loads, 2);
      expect(env.map.mounts, 1);
      expect(find.text('1/4 · Lịch trình'), findsOneWidget);
    });

    testWidgets('TC-43: dữ liệu có, bản đồ nền lỗi → "Thử lại" ở vùng bản đồ chỉ nạp lại bản đồ, fitAll đúng một lần', (tester) async {
      var probes = 0;
      final env = _Env(map: RecordingAppMap(prober: (_) async => probes++ == 0 ? MapKeyStatus.unavailable : MapKeyStatus.ok));
      await _open(tester, env);
      await _tapTooltip(tester, 'Nơi sau');
      expect(env.map.mounts, 0);
      expect(find.text('2/4 · Lịch trình'), findsOneWidget);

      await tester.tap(find.descendant(of: find.byType(AppMap), matching: find.text(_retry)));
      await tester.pumpAndSettle();
      expect(env.map.mounts, 1);
      expect(env.map.controller.fitAllCalls, isEmpty);

      env.map.styleLoaded();
      await tester.pumpAndSettle();

      expect(env.repo.loads, 1, reason: 'không tải lại dữ liệu');
      expect(env.pinLabels, ['1', '2', '4']);
      expect(env.map.controller.fitAllCalls, hasLength(1));
      expect(env.map.controller.fitAllCalls.single, hasLength(3));
      expect(find.text('2/4 · Lịch trình'), findsOneWidget, reason: 'thẻ đang chọn không đổi');
    });

    testWidgets('TC-43 ca riêng: onReady đến trước dữ liệu → fitAll đúng một lần, sau khi dữ liệu về', (tester) async {
      final env = _Env(repo: FakeTripMapRepository(delay: const Duration(seconds: 2)));
      _phone(tester);
      await tester.pumpWidget(_app(env, _screen(env, date: _day1)));
      await tester.pump(const Duration(milliseconds: 500));
      expect(env.map.args, isNotNull);

      env.map.styleLoaded();
      await tester.pump();
      expect(env.map.controller.fitAllCalls, isEmpty);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(env.map.controller.fitAllCalls, hasLength(1));
      expect(env.map.controller.fitAllCalls.single, hasLength(3));
    });

    testWidgets('bản đồ đang hiện: dữ liệu tải lại do lệch phiên bản không gọi fitAll thêm', (tester) async {
      final env = _Env(repo: FakeTripMapRepository()..setItineraryVersionDrift());
      await _open(tester, env);

      expect(env.repo.loads, 2);
      expect(env.map.controller.fitAllCalls, hasLength(1));
    });
  });

  group('lối vào từ RD-63', () {
    late FakeItineraryRepository itineraryRepo;

    setUp(() => itineraryRepo = FakeItineraryRepository());

    Future<_Env> openPlan(
      WidgetTester tester, {
      required bool saved,
      required bool serverBacked,
    }) async {
      // Màn rộng như test RD-63 khác: hàng ngày nằm dưới ảnh bìa, màn nhỏ không dựng tới.
      tester.view.physicalSize = const Size(2400, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final env = _Env();
      final draft = TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: DateTime(2026, 12, 25),
        end: DateTime(2026, 12, 27),
        people: 2,
      );
      final state = AppState();
      await tester.pumpWidget(
        _app(
          env,
          AppScope(
            state: state,
            child: Scaffold(
              body: DayPlanView(
                days: samplePlan(draft).first.days,
                city: 'Đà Nẵng',
                planName: 'Thong thả',
                start: draft.start!,
                people: 2,
                saved: saved,
                serverBacked: serverBacked,
                tripId: saved ? sampleTripId : null,
              ),
            ),
          ),
          extra: [
            itineraryRepositoryProvider.overrideWithValue(itineraryRepo),
            tripManageRepositoryProvider.overrideWith((ref, source) => FakeTripManageRepository(source: source)),
          ],
        ),
      );
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('TC-06: lịch đã lưu đang ở ngày 3 → RD-56 ngày 3, ghim "1", "2", một tuyến, fitAll gọi', (tester) async {
      final env = await openPlan(tester, saved: true, serverBacked: true);
      await _tapDay(tester, '27 thg 12');

      await tester.tap(find.byTooltip(_vi.itineraryMapRoute));
      await tester.pumpAndSettle();
      expect(find.byType(TripMapScreen), findsOneWidget);
      env.map.styleLoaded();
      await tester.pumpAndSettle();

      expect(env.pinLabels, ['1', '2']);
      expect(env.map.args!.routes, hasLength(1));
      expect(env.map.controller.fitAllCalls, isNotEmpty);
      expect(env.repo.loadedTripIds, [sampleTripId]);
      expect(find.text('1/2 · Lịch trình'), findsOneWidget);
      expect(_tabSelected(tester, '27 thg 12'), isTrue);
    });

    testWidgets('AC-25: "Xem chi tiết" ở RD-56 mở RD-57 của hoạt động đó', (tester) async {
      final env = await openPlan(tester, saved: true, serverBacked: true);
      await tester.tap(find.byTooltip(_vi.itineraryMapRoute));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(AppButton, 'Xem chi tiết'));
      await tester.pumpAndSettle();

      final detail = tester.widget<ActivityDetailScreen>(find.byType(ActivityDetailScreen));
      expect(detail.activityId, sonTraId);
      expect(detail.tripId, sampleTripId);
      expect(env.opened, isEmpty, reason: 'RD-63 tự xử lý, không qua callback của test');
    });

    testWidgets('TC-15: phương án đang xem (saved = false) → snackbar cũ, không mở RD-56', (tester) async {
      await openPlan(tester, saved: false, serverBacked: true);

      await tester.tap(find.byTooltip(_vi.itineraryMapRoute));
      await tester.pump();

      expect(find.text('Màn Bản đồ chuyến đi (RD-56) sẽ làm ở bước bản đồ.'), findsOneWidget);
      expect(find.byType(TripMapScreen), findsNothing);
    });

    testWidgets('TC-30: lịch đã lưu nhưng chỉ có trong máy → "Chuyến này chưa có bản đồ.", không mở RD-56', (tester) async {
      await openPlan(tester, saved: true, serverBacked: false);

      await tester.tap(find.byTooltip(_vi.itineraryMapRoute));
      await tester.pump();

      expect(find.text('Chuyến này chưa có bản đồ.'), findsOneWidget);
      expect(find.byType(TripMapScreen), findsNothing);
    });
  });

  // ---- TASK-143 ----

  group('TASK-143 · giao diện mới', () {
    testWidgets('TC-06 ghim đang chọn mang thẻ nổi; hai nút secondary ngang hàng, có biểu tượng, không nút chính', (tester) async {
      final env = _Env();
      await _open(tester, env);

      final pins = env.map.args!.pins;
      final selected = pins.firstWhere((p) => p.selected);
      // TASK-147 Q1 (Sang duyệt 28/12/2026): hai phần đầu của địa chỉ thật.
      expect(selected.calloutSubtitle, 'Hoàng Sa, Sơn Trà', reason: 'hai phần đầu của địa chỉ');
      expect(selected.calloutMeta, startsWith('Ngày 1'));
      expect(selected.calloutMeta, isNot(contains('08:30')), reason: 'thẻ nổi không có giờ');
      expect(pins.where((p) => p.hasCallout), hasLength(1));
      expect(pins.where((p) => !p.selected && p.calloutSubtitle != null), isEmpty);

      final detail = tester.widget<AppButton>(find.widgetWithText(AppButton, 'Xem chi tiết'));
      final route = tester.widget<AppButton>(find.widgetWithText(AppButton, 'Chỉ đường'));
      expect(detail.variant, AppButtonVariant.secondary);
      expect(route.variant, AppButtonVariant.secondary);
      expect(detail.icon, AppIcons.arrowSquareOut);
      expect(route.icon, AppIcons.navigationArrow);
      expect(
        _inSheet(find.byWidgetPredicate((w) => w is AppButton && w.variant == AppButtonVariant.primary)),
        findsNothing,
        reason: 'màn này không có nút chính',
      );

      final a = tester.getRect(find.widgetWithText(AppButton, 'Xem chi tiết'));
      final b = tester.getRect(find.widgetWithText(AppButton, 'Chỉ đường'));
      expect(a.top, b.top);
      expect(a.height, b.height);
      expect(a.width, closeTo(b.width, 0.5));
      expect(a.right, lessThan(b.left));
    });

    testWidgets('TC-07 công tắc tối bật: AppMap nhận dark = true, tấm dưới nền bản tối', (tester) async {
      final env = _Env();
      await _open(tester, env, dark: true);

      expect(env.map.args!.dark, isTrue);
      final material = tester.widget<Material>(find.descendant(of: _sheet, matching: find.byType(Material)).first);
      expect(material.color, AppColorPalette.dark.surface);
    });

    testWidgets('TC-07 công tắc tắt: dark = false, tấm dưới nền bản sáng', (tester) async {
      final env = _Env();
      await _open(tester, env);

      expect(env.map.args!.dark, isFalse);
      final material = tester.widget<Material>(find.descendant(of: _sheet, matching: find.byType(Material)).first);
      expect(material.color, AppColorPalette.light.surface);
    });

    testWidgets('TC-08 nơi không có toạ độ: không thẻ nổi, "Chỉ đường" khoá, "Xem chi tiết" bật', (tester) async {
      final env = _Env();
      await _open(tester, env);
      await _tapTooltip(tester, 'Nơi sau');
      await _tapTooltip(tester, 'Nơi sau');

      expect(find.text('3/4 · Lịch trình'), findsOneWidget);
      expect(env.map.args!.pins.where((p) => p.hasCallout), isEmpty);
      expect(_appButton(tester, 'Chỉ đường').onPressed, isNull);
      expect(_appButton(tester, 'Xem chi tiết').onPressed, isNotNull);
    });

    testWidgets('TC-09 "Xem chi tiết" mở đúng hoạt động, "Chỉ đường" báo bản sau', (tester) async {
      final env = _Env();
      await _open(tester, env);

      await tester.tap(find.widgetWithText(AppButton, 'Xem chi tiết'));
      await tester.pump();
      expect(env.opened, hasLength(1));
      expect(env.opened.single, env.map.args!.pins.firstWhere((p) => p.selected).id);

      await tester.tap(find.widgetWithText(AppButton, 'Chỉ đường'));
      await tester.pump();
      expect(find.text('Chỉ đường sẽ có ở bản sau.'), findsOneWidget);
    });

    testWidgets('TC-10 chọn nơi kế: vùng thấy rõ thấp hơn mép trên thêm 70dp; chỉ lướt khi ghim bị che', (tester) async {
      final env = _Env();
      await _open(tester, env, styleLoaded: false);
      final controller = _Controller()..visible = true;
      env.map.args!.onStyleLoaded(controller);
      await tester.pumpAndSettle();

      final base = env.map.args!.insets;
      await _tapTooltip(tester, 'Nơi sau');
      expect(controller.isVisibleInsets, isNotEmpty);
      expect(controller.isVisibleInsets.last.top, base.top + 70);
      expect(controller.isVisibleInsets.last.bottom, base.bottom);
      expect(controller.ensured, isEmpty, reason: 'ghim đã thấy rõ');

      // Nơi kế (Quán D) không có toạ độ, nên đi tiếp tới Cầu Rồng rồi mới đo lại.
      controller.visible = false;
      await _tapTooltip(tester, 'Nơi sau');
      await _tapTooltip(tester, 'Nơi sau');
      expect(controller.ensured, hasLength(1));
      expect(controller.ensureInsets.single.top, base.top + 70);
      expect(controller.ensureInsets.single.bottom, base.bottom);
    });

    for (final (dark, scale) in [(false, 1.15), (false, 1.3), (true, 1.3), (false, 2.0)]) {
      testWidgets('TC-12 cỡ chữ ${(scale * 100).round()}% (${dark ? 'tối' : 'sáng'}): không tràn, hai nút đủ chữ', (tester) async {
        final env = _Env();
        await _open(tester, env, dark: dark, textScale: scale);

        expect(tester.takeException(), isNull);
        expect(find.widgetWithText(AppButton, 'Xem chi tiết'), findsOneWidget);
        expect(find.widgetWithText(AppButton, 'Chỉ đường'), findsOneWidget);
        for (final label in ['Xem chi tiết', 'Chỉ đường']) {
          final button = tester.getRect(find.widgetWithText(AppButton, label));
          expect(button.height, greaterThanOrEqualTo(48));
          final text = tester.getRect(find.descendant(of: find.widgetWithText(AppButton, label), matching: find.text(label)));
          expect(button.contains(text.topLeft) && button.contains(text.bottomRight), isTrue, reason: '$label không bị cắt: nút $button, chữ $text');
        }
        final sheet = tester.getRect(_sheet);
        final routeButton = tester.getRect(find.widgetWithText(AppButton, 'Chỉ đường'));
        expect(routeButton.bottom, lessThanOrEqualTo(sheet.bottom + 0.01), reason: 'nút nằm trọn trong tấm dưới: nút $routeButton, tấm $sheet');
        expect(routeButton.top, greaterThanOrEqualTo(sheet.top));
      });
    }

    for (final (name, scenario) in [
      ('lỗi', TripMapScenario.error),
      ('mất mạng', TripMapScenario.offline),
      ('rỗng', TripMapScenario.empty),
    ]) {
      testWidgets('TC-13 bản tối, $name: dựng được, nút Thử lại hoặc câu rỗng trong tấm dưới', (tester) async {
        final env = _Env(repo: FakeTripMapRepository(scenario: scenario));
        await _open(tester, env, dark: true);

        expect(tester.takeException(), isNull);
        expect(env.map.args!.dark, isTrue);
        final material = tester.widget<Material>(find.descendant(of: _sheet, matching: find.byType(Material)).first);
        expect(material.color, AppColorPalette.dark.surface, reason: 'tấm dưới dùng nền bản tối');
        switch (scenario) {
          case TripMapScenario.error:
            expect(_inSheet(find.text(_vi.stateErrorMessage)), findsOneWidget);
            expect(_inSheet(find.text(_retry)), findsOneWidget);
          case TripMapScenario.offline:
            expect(_inSheet(find.text(_vi.stateOfflineMessage)), findsOneWidget);
            expect(_inSheet(find.text(_retry)), findsOneWidget);
          default:
            expect(_inSheet(find.text('Ngày này chưa có hoạt động.')), findsOneWidget);
        }
      });
    }

    testWidgets('TC-11 màn: đổi công tắc tối khi đang mở → dựng lại bản đồ, giữ ngày và nơi đang chọn, fitAll một lần', (tester) async {
      final env = _Env();
      await _open(tester, env);
      await _tapTooltip(tester, 'Nơi sau');
      expect(find.text('2/4 · Lịch trình'), findsOneWidget);
      final selectedBefore = env.map.args!.pins.firstWhere((p) => p.selected).id;
      final fitsBefore = env.map.controller.fitAllCalls.length;
      final mountsBefore = env.map.mounts;

      AppColors.apply(Brightness.dark);
      await tester.pumpWidget(_app(env, _screen(env, date: _day1), dark: true));
      await tester.pumpAndSettle();
      expect(env.map.mounts, mountsBefore + 1, reason: 'bản đồ dựng lại với kiểu mới');
      expect(env.map.args!.dark, isTrue);
      env.map.styleLoaded();
      await tester.pumpAndSettle();

      expect(find.text('2/4 · Lịch trình'), findsOneWidget, reason: 'nơi đang chọn giữ nguyên');
      expect(env.map.args!.pins.firstWhere((p) => p.selected).id, selectedBefore);
      expect(env.map.controller.fitAllCalls, hasLength(fitsBefore + 1));
    });

    testWidgets('TC-13 bản tối, đang tải quá 300 ms: khung xương trong tấm dưới', (tester) async {
      final env = _Env(repo: FakeTripMapRepository(delay: const Duration(seconds: 2)));
      _phone(tester);
      AppColors.apply(Brightness.dark);
      addTearDown(AppColors.reset);
      await tester.pumpWidget(_app(env, _screen(env, date: _day1), dark: true));
      await tester.pump(const Duration(milliseconds: 500));
      expect(_inSheet(find.byType(Skeleton)), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });
  });

  // ---- TASK-147 · địa chỉ thật của nơi ----

  group('TASK-147 · địa chỉ thật', () {
    const unknown = 'Địa chỉ: chưa xác định';

    TripMap mapWithFirstAddress(String? address) {
      final itinerary = sampleItineraryJson();
      final activities = ((itinerary['days'] as List<dynamic>).first as Map<String, dynamic>)['activities'] as List<dynamic>;
      final place = (activities.first as Map<String, dynamic>)['place'] as Map<String, dynamic>;
      place['address'] = address;
      return tripMapFromDtos(ItineraryMapDto.fromJson(sampleMapJson()), MapItineraryDto.fromJson(itinerary));
    }

    testWidgets('TC-T147-4 thẻ tấm dưới ghi địa chỉ thật, không ghi tên điểm đến; thanh trên vẫn có tên', (tester) async {
      final env = _Env();
      await _open(tester, env);

      expect(_inSheet(find.text(sonTraAddress)), findsOneWidget);
      expect(_inSheet(find.text('Đà Nẵng')), findsNothing);
      expect(find.text('Đà Nẵng'), findsOneWidget, reason: 'tên điểm đến chỉ còn ở thanh trên');
    });

    testWidgets('TC-T147-5 nơi có toạ độ mà thiếu địa chỉ: thẻ và thẻ nổi ghi "Địa chỉ: chưa xác định"', (tester) async {
      final env = _Env();
      await _open(tester, env);
      for (var i = 0; i < 3; i++) {
        await _tapTooltip(tester, 'Nơi sau');
      }

      expect(find.text('4/4 · Lịch trình'), findsOneWidget);
      expect(_inSheet(find.text(unknown)), findsOneWidget);
      final selected = env.map.args!.pins.firstWhere((p) => p.selected);
      expect(selected.title, 'Cầu Rồng');
      expect(selected.calloutSubtitle, unknown);
      expect(selected.hasCallout, isTrue);
      expect(_inSheet(find.text('Đà Nẵng')), findsNothing, reason: 'không thay bằng tên điểm đến');
    });

    testWidgets('TC-T147-6 nơi không toạ độ: ghi "Không định vị được trên bản đồ" dù có địa chỉ, không thẻ nổi', (tester) async {
      final env = _Env();
      await _open(tester, env);
      await _tapTooltip(tester, 'Nơi sau');
      await _tapTooltip(tester, 'Nơi sau');

      expect(find.text('3/4 · Lịch trình'), findsOneWidget);
      expect(_inSheet(find.text('Không định vị được trên bản đồ')), findsOneWidget);
      expect(_inSheet(find.text(quanDAddress)), findsNothing);
      expect(env.map.args!.pins.where((p) => p.hasCallout), isEmpty);
      expect(_appButton(tester, 'Chỉ đường').onPressed, isNull);
    });

    test('TC-T147-7 tripMapCalloutAddress: hai phần đầu, một phần, phần rỗng, thiếu', () {
      expect(tripMapCalloutAddress('a, b, c', unknown), 'a, b');
      expect(tripMapCalloutAddress('a', unknown), 'a');
      expect(tripMapCalloutAddress('a,, b', unknown), 'a, b');
      expect(tripMapCalloutAddress(' a ,  b ,c', unknown), 'a, b');
      expect(tripMapCalloutAddress(null, unknown), unknown);
      expect(tripMapCalloutAddress('', unknown), unknown);
      expect(tripMapCalloutAddress(' , ', unknown), unknown);
    });

    for (final dark in [false, true]) {
      testWidgets('TC-T147-8 cỡ chữ 130% (${dark ? 'tối' : 'sáng'}), địa chỉ dài 255 ký tự: một dòng, không tràn', (tester) async {
        final longAddress = List.filled(36, 'Phố Cổ').join(', ').substring(0, 255);
        expect(longAddress.length, 255);
        final env = _Env(repo: FakeTripMapRepository(data: mapWithFirstAddress(longAddress)));
        await _open(tester, env, dark: dark, textScale: 1.3);

        expect(tester.takeException(), isNull);
        final text = tester.widget<Text>(_inSheet(find.text(longAddress)));
        expect(text.maxLines, 1);
        expect(text.overflow, TextOverflow.ellipsis);
        // Một dòng thật: cao bằng một dòng chữ `bodySm` ở cùng cỡ chữ (dòng thứ hai sẽ làm gấp đôi).
        final addressHeight = tester.getSize(_inSheet(find.text(longAddress))).height;
        final oneLine = (TextPainter(
          text: TextSpan(text: 'A', style: AppTypography.bodySm),
          textDirection: TextDirection.ltr,
          textScaler: const TextScaler.linear(1.3),
        )..layout()).height;
        expect(addressHeight, closeTo(oneLine, 1), reason: 'địa chỉ dài vẫn một dòng');
        final selected = env.map.args!.pins.firstWhere((p) => p.selected);
        expect(selected.calloutSubtitle, isNot(longAddress), reason: 'thẻ nổi chỉ lấy hai phần đầu');
      });
    }

    testWidgets('TC-T147-10 bản tối: dòng địa chỉ dùng màu chữ phụ của bản tối', (tester) async {
      final env = _Env();
      await _open(tester, env, dark: true);

      final text = tester.widget<Text>(_inSheet(find.text(sonTraAddress)));
      expect(text.style!.color, AppColorPalette.dark.textMuted);
    });
  });

  // ---- Bản vẽ Sang duyệt 28/12/2026 (journal 2026-12-28-rd-56-the-noi-anh-chuyen-dong.md) ----

  group('RD-56 · thẻ gọn và chuyển động', () {
    testWidgets('hai nút cách đáy tấm 12dp', (tester) async {
      final env = _Env();
      await _open(tester, env);
      final sheet = tester.getRect(_sheet);
      final button = tester.getRect(find.widgetWithText(AppButton, 'Chỉ đường'));
      expect(sheet.bottom - button.bottom, closeTo(12, 0.5));
    });

    testWidgets('hàng ngày cuộn tràn tới hai mép màn', (tester) async {
      final env = _Env();
      await _open(tester, env);
      final row = tester.getRect(find.ancestor(of: find.text('Tất cả'), matching: find.byType(SingleChildScrollView)).first);
      expect(row.left, 0);
      expect(row.right, 360);
    });

    for (final scale in [1.0, 1.3]) {
      testWidgets('canh khung chừa sẵn chỗ thẻ nổi ở cỡ chữ ${(scale * 100).round()}%, không dời thêm lần nào', (tester) async {
        final env = _Env();
        await _open(tester, env, styleLoaded: false, textScale: scale);
        final controller = _Controller()..visible = false;
        env.map.args!.onStyleLoaded(controller);
        await tester.pumpAndSettle();
        expect(controller.fitAllCalls, hasLength(1));
        expect(controller.fitAllInsets.single.top, closeTo(env.map.args!.insets.top + 70 * scale, 0.01));
        expect(controller.fitAllInsets.single.bottom, env.map.args!.insets.bottom);
        expect(controller.ensured, isEmpty);
      });
    }

    testWidgets('chạm ghim 2 rồi chạm lại ghim 1 khi tấm mới trượt: ở lại nơi 1', (tester) async {
      final env = _Env();
      await _open(tester, env);
      env.map.args!.onPinTap(env.map.args!.pins[1].id);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      env.map.args!.onPinTap(env.map.args!.pins[0].id);
      await tester.pumpAndSettle();
      expect(find.text('1/4 · Lịch trình'), findsOneWidget);
    });

    testWidgets('nhấn giữ nút: thu còn 97%, thả ra về cũ', (tester) async {
      final env = _Env();
      await _open(tester, env);
      final button = find.widgetWithText(AppButton, 'Chỉ đường');
      final width = tester.getRect(button).width;
      final gesture = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getRect(button).width, closeTo(width * 0.97, 0.5));
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(tester.getRect(button).width, closeTo(width, 0.01));
    });

    testWidgets('chạm ghim của nơi kế: tấm dưới trượt, không nhảy', (tester) async {
      final env = _Env();
      await _open(tester, env);
      env.map.args!.onPinTap(env.map.args!.pins[1].id);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final page = tester.widget<PageView>(find.byType(PageView)).controller!.page!;
      expect(page, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(find.text('2/4 · Lịch trình'), findsOneWidget);
    });
  });
}
