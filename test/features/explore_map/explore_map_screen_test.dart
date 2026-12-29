// TASK-133 · TC-T133-3, 10 → 19, 21, 22: màn RD-02 với ba lớp Đề xuất, Tham quan, Ăn uống.
// Bản đồ thay bằng `RecordingAppMap` của TASK-031: không cần SDK thật.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/map/app_map.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/explore_map/domain/explore_map_repository.dart';
import 'package:travel_connect/features/explore_map/domain/explore_place.dart';
import 'package:travel_connect/features/explore_map/presentation/explore_map_screen.dart';
import 'package:travel_connect/features/explore_map/state/explore_map_controller.dart';

import '../../support/fake_community_navigator.dart';
import '../../support/recording_app_map.dart';

const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
const _error = 'Đã có lỗi xảy ra. Vui lòng thử lại.';

ExplorePlace _place(ExplorePlaceKind kind, int i, {int? count}) => ExplorePlace(
  id: '${kind.wire}-$i',
  kind: kind,
  name: kind == ExplorePlaceKind.dining ? 'Quán $i' : 'Điểm $i',
  address: '$i Trần Phú',
  position: MapLatLng(16.05 + i * 0.002, 108.22),
  rating: 4.5,
  ratingCount: count ?? 1000 - i,
);

List<ExplorePlace> _places(ExplorePlaceKind kind, int n) => [for (var i = 1; i <= n; i++) _place(kind, i)];

class _Repo implements ExploreMapRepository {
  _Repo({int attractions = 6, int dining = 3})
    : replies = {
        ExplorePlaceKind.attraction: Ok(_page(_places(ExplorePlaceKind.attraction, attractions))),
        ExplorePlaceKind.dining: Ok(_page(_places(ExplorePlaceKind.dining, dining))),
      };

  final Map<ExplorePlaceKind, Result<ExplorePlacePage>> replies;
  final calls = <(String, ExplorePlaceKind)>[];

  /// Khác `null` thì lời gọi chờ tới khi hoàn tất.
  Completer<void>? gate;

  static ExplorePlacePage _page(List<ExplorePlace> items) => ExplorePlacePage(items: items, total: items.length);

  void set(ExplorePlaceKind kind, List<ExplorePlace> items) => replies[kind] = Ok(_page(items));

  @override
  Future<Result<ExplorePlacePage>> fetchPlaces(String destinationId, ExplorePlaceKind kind, {int offset = 0}) async {
    calls.add((destinationId, kind));
    await gate?.future;
    return replies[kind]!;
  }
}

class _Catalog implements DestinationCatalogRepository {
  Result<List<Destination>> reply = const Ok([
    Destination(id: 'd1', name: 'Đà Nẵng', province: ''),
    Destination(id: 'd2', name: 'Hội An', province: ''),
  ]);

  @override
  Future<Result<List<Destination>>> fetchAll() async => reply;
}

class _Env {
  _Env({_Repo? repo}) : repo = repo ?? _Repo();

  final _Repo repo;
  final catalog = _Catalog();
  final map = RecordingAppMap();
  final navigator = FakeCommunityNavigator();

  List<Override> get overrides => [
    exploreMapRepositoryProvider.overrideWithValue(repo),
    destinationCatalogRepositoryProvider.overrideWithValue(catalog),
    communityNavigatorProvider.overrideWithValue(navigator),
    ...map.overrides,
  ];

  List<String> get pinIds => [for (final p in map.args!.pins) p.id];
}

Widget _app(List<Override> overrides, Widget home, {bool dark = false, double textScale = 1}) => ProviderScope(
  retry: (_, _) => null,
  overrides: overrides,
  child: MaterialApp(
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, child) =>
        MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
    home: home,
  ),
);

Future<void> _open(
  WidgetTester tester,
  _Env env, {
  bool dark = false,
  double textScale = 1,
  bool styleLoaded = true,
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  AppColors.apply(dark ? Brightness.dark : Brightness.light);
  addTearDown(AppColors.reset);
  await tester.pumpWidget(_app(env.overrides, const ExploreMapScreen(), dark: dark, textScale: textScale));
  if (!settle) return;
  await tester.pumpAndSettle();
  if (styleLoaded) {
    env.map.styleLoaded();
    await tester.pumpAndSettle();
  }
}

Finder _layer(String name) => find.descendant(of: find.byType(TabBar), matching: find.text(name));

double _sheetHeight(WidgetTester tester) => tester.getSize(find.byKey(const ValueKey('explore-map-sheet'))).height;

Future<void> _pickLayer(WidgetTester tester, String name) async {
  // Hàng lớp cuộn ngang: lớp cuối có thể nằm ngoài màn 360.
  await tester.ensureVisible(_layer(name));
  await tester.pumpAndSettle();
  await tester.tap(_layer(name));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('TC-T133-10: mở ở lớp Đề xuất, 4 nơi tham quan và 2 quán', (tester) async {
    final env = _Env();
    await _open(tester, env);

    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 0);
    expect(env.pinIds, [
      'attraction-1', 'attraction-2', 'attraction-3', 'attraction-4', 'dining-1', 'dining-2', //
    ]);
    expect(env.map.args!.pins.every((p) => p.icon != null && p.colorIndex == 0), isTrue);
    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(find.text('Sáng nay đi đâu?'), findsOneWidget);
    expect(find.text('Nổi bật quanh Đà Nẵng'), findsOneWidget);
    expect(env.map.controller.fitAllCalls.last, hasLength(6));
  });

  testWidgets('TC-T133-11: đổi lớp thì đổi ghim, thu tấm, không gọi lại', (tester) async {
    final env = _Env();
    await _open(tester, env);
    final collapsed = _sheetHeight(tester);

    await tester.tap(find.bySemanticsLabel('Mở rộng'));
    await tester.pumpAndSettle();
    expect(_sheetHeight(tester), greaterThan(collapsed + 100));

    await _pickLayer(tester, 'Ăn uống');
    expect(env.pinIds, ['dining-1', 'dining-2', 'dining-3']);
    expect(_sheetHeight(tester), collapsed);
    expect(find.text('Ăn uống quanh Đà Nẵng'), findsOneWidget);
    expect(find.text('Điểm 1'), findsNothing);
    expect(env.map.controller.fitAllCalls.last, hasLength(3));
    expect(env.map.controller.fitAllInsets.last.bottom, collapsed);

    await _pickLayer(tester, 'Tham quan');
    await _pickLayer(tester, 'Đề xuất');
    expect(env.repo.calls, unorderedEquals([
      ('d1', ExplorePlaceKind.attraction),
      ('d1', ExplorePlaceKind.dining),
    ]));
  });

  testWidgets('kéo tay nắm lên thì mở rộng, kéo xuống thì thu; chip và tiêu đề đổi lớp', (tester) async {
    final env = _Env();
    await _open(tester, env);
    final collapsed = _sheetHeight(tester);

    await tester.drag(find.bySemanticsLabel('Mở rộng'), const Offset(0, -120));
    await tester.pumpAndSettle();
    expect(_sheetHeight(tester), greaterThan(collapsed + 100));
    await tester.drag(find.bySemanticsLabel('Thu gọn'), const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(_sheetHeight(tester), collapsed);

    await tester.tap(find.text('Cà phê'));
    await tester.pumpAndSettle();
    expect(find.text('Ăn uống quanh Đà Nẵng'), findsOneWidget);
    await _pickLayer(tester, 'Đề xuất');
    await tester.tap(find.text('Nổi bật quanh Đà Nẵng'));
    await tester.pumpAndSettle();
    expect(find.text('Tham quan quanh Đà Nẵng'), findsOneWidget);
  });

  testWidgets('TC-T133-12: ghim, thẻ mở chi tiết; ô tìm mở Tìm', (tester) async {
    final env = _Env();
    await _open(tester, env);
    await _pickLayer(tester, 'Ăn uống');

    env.map.args!.onPinTap('dining-2');
    await tester.pump();
    await tester.tap(find.text('Quán 1'));
    await tester.tap(find.text('Tìm địa điểm'));
    await tester.pump();

    expect(env.navigator.placeIds, ['dining-2', 'dining-1']);
    expect(env.navigator.calls.last, 'search');
  });

  testWidgets('TC-T133-3, 13: thiếu dữ liệu ghi chưa xác định, không ghim đoán, không ảnh mạng', (tester) async {
    final env = _Env();
    env.repo.set(ExplorePlaceKind.dining, [
      _place(ExplorePlaceKind.dining, 1, count: 12850),
      const ExplorePlace(id: 'thieu', kind: ExplorePlaceKind.dining, name: 'Quán Thiếu'),
    ]);
    await _open(tester, env);
    await _pickLayer(tester, 'Ăn uống');

    expect(env.pinIds, ['dining-1']);
    expect(find.text('4.5 (12.850)'), findsOneWidget);
    expect(find.text('Quán Thiếu'), findsOneWidget);
    expect(find.text('Đánh giá: chưa xác định'), findsOneWidget);
    expect(find.text('Địa chỉ chưa xác định'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is Image && w.image is NetworkImage), findsNothing);
  });

  testWidgets('TC-T133-14: lớp rỗng ghi rõ chưa có dữ liệu', (tester) async {
    final env = _Env(repo: _Repo(dining: 0));
    await _open(tester, env);
    await _pickLayer(tester, 'Ăn uống');

    expect(find.text('Chưa có dữ liệu quán ăn ở Đà Nẵng'), findsOneWidget);
    expect(find.text('Bạn vẫn có thể kể cho AI để được gợi ý nơi đi ở đây.'), findsOneWidget);
    expect(env.pinIds, isEmpty);
  });

  testWidgets('TC-T133-15: đang tải, mất mạng, lỗi, Thử lại; bản đồ vẫn còn', (tester) async {
    final env = _Env();
    final gate = env.repo.gate = Completer<void>();
    await _open(tester, env, settle: false);
    // Khung xương chỉ hiện sau 300 ms để khỏi nháy (StateView).
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.descendant(of: find.byKey(const ValueKey('explore-map-sheet')), matching: find.byType(Skeleton)),
      findsOneWidget,
    );

    for (final kind in ExplorePlaceKind.values) {
      env.repo.replies[kind] = const Err(OfflineFailure());
    }
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text(_offline), findsOneWidget);
    expect(find.byType(AppMap), findsOneWidget);

    for (final kind in ExplorePlaceKind.values) {
      env.repo.replies[kind] = const Err(ServerFailure());
    }
    await tester.ensureVisible(find.text('Thử lại'));
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text(_error), findsOneWidget);
    expect(find.byType(AppMap), findsOneWidget);

    env.repo
      ..set(ExplorePlaceKind.attraction, _places(ExplorePlaceKind.attraction, 2))
      ..set(ExplorePlaceKind.dining, _places(ExplorePlaceKind.dining, 1));
    await tester.ensureVisible(find.text('Thử lại'));
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(env.pinIds, ['attraction-1', 'attraction-2', 'dining-1']);
  });

  testWidgets('TC-T133-16: Đề xuất vẫn hiện loại đạt khi loại kia lỗi', (tester) async {
    final env = _Env();
    env.repo.replies[ExplorePlaceKind.dining] = const Err(ServerFailure());
    await _open(tester, env);

    expect(env.pinIds, hasLength(4));
    expect(find.text('Điểm 1'), findsOneWidget);
    expect(find.byType(StateView), findsNothing);
  });

  testWidgets('TC-T133-21: Đề xuất, một loại lỗi và loại kia rỗng là lỗi', (tester) async {
    final env = _Env(repo: _Repo(dining: 0));
    env.repo.replies[ExplorePlaceKind.attraction] = const Err(ServerFailure());
    await _open(tester, env);

    expect(find.text(_error), findsOneWidget);
    expect(find.textContaining('Chưa có dữ liệu'), findsNothing);
  });

  testWidgets('TC-T133-21: Đề xuất chỉ có quán ăn thì ẩn khối Nổi bật', (tester) async {
    final env = _Env(repo: _Repo(attractions: 0, dining: 2));
    await _open(tester, env);

    expect(find.textContaining('Nổi bật quanh'), findsNothing);
    expect(find.text('Sáng nay đi đâu?'), findsOneWidget);
    expect(env.pinIds, ['dining-1', 'dining-2']);
  });

  testWidgets('TC-T133-22: dữ liệu về trước bản đồ, đổi giao diện tối: canh khung sau mỗi lần sẵn sàng', (tester) async {
    final env = _Env();
    await _open(tester, env, styleLoaded: false);
    expect(env.map.controller.fitAllCalls, isEmpty);

    env.map.styleLoaded();
    await tester.pumpAndSettle();
    expect(env.map.controller.fitAllCalls, hasLength(1));

    await tester.pumpWidget(_app(env.overrides, const ExploreMapScreen(), dark: true));
    await tester.pumpAndSettle();
    env.map.styleLoaded();
    await tester.pumpAndSettle();
    expect(env.map.args!.dark, isTrue);
    expect(env.map.controller.fitAllCalls, hasLength(2));
  });

  testWidgets('TC-T133-17: danh mục điểm đến lỗi rồi Thử lại; danh mục rỗng', (tester) async {
    final env = _Env();
    env.catalog.reply = const Err(ServerFailure());
    await _open(tester, env);
    expect(find.text(_error), findsOneWidget);
    expect(find.byType(TabBar), findsNothing);

    env.catalog.reply = const Ok([]);
    await tester.ensureVisible(find.text('Thử lại'));
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.byType(StateView), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);

    env.catalog.reply = const Ok([Destination(id: 'd2', name: 'Hội An', province: '')]);
    await tester.ensureVisible(find.text('Thử lại'));
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Nổi bật quanh Hội An'), findsOneWidget);
    expect(env.repo.calls.first.$1, 'd2');
  });

  testWidgets('điểm đến không còn: Thử lại tải lại cả danh mục', (tester) async {
    final env = _Env();
    for (final kind in ExplorePlaceKind.values) {
      env.repo.replies[kind] = const Err(ApiFailure(code: 'PLACE_DESTINATION_NOT_FOUND'));
    }
    await _open(tester, env);
    env.catalog.reply = const Ok([Destination(id: 'd2', name: 'Hội An', province: '')]);
    env.repo
      ..set(ExplorePlaceKind.attraction, _places(ExplorePlaceKind.attraction, 1))
      ..set(ExplorePlaceKind.dining, const []);

    await tester.ensureVisible(find.text('Thử lại'));
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Hội An'), findsOneWidget);
  });

  testWidgets('TC-T133-18: nút Bản đồ mở màn thật với dữ liệu máy chủ', (tester) async {
    final env = _Env();
    await tester.pumpWidget(
      _app(
        [...remoteOverrides, ...env.map.overrides],
        Builder(
          builder: (context) => TextButton(
            onPressed: () => const AppCommunityNavigator().openExploreMap(context),
            child: const Text('mở'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
    expect(find.byType(ExploreMapScreen), findsOneWidget);
    expect(find.byType(PlaceholderScreen), findsNothing);
  });

  testWidgets('tên thành phố không bị cắt ở rộng 360, chữ 130%', (tester) async {
    final env = _Env();
    await _open(tester, env, textScale: 1.3);
    // Phông của môi trường test rộng bằng cỡ chữ.
    env.catalog.reply = const Ok([Destination(id: 'd3', name: 'Đà Lạt', province: '')]);
    await tester.pumpWidget(const SizedBox());
    await _open(tester, env, textScale: 1.3);
    final paragraph = tester.renderObject<RenderParagraph>(find.text('Đà Lạt'));
    expect(paragraph.didExceedMaxLines, isFalse);
  });

  for (final dark in [false, true]) {
    testWidgets('TC-T133-19: chữ 130%, rộng 360, ${dark ? 'tối' : 'sáng'}: không tràn', (tester) async {
      final env = _Env(repo: _Repo(dining: 0));
      await _open(tester, env, dark: dark, textScale: 1.3);
      for (final layer in ['Tham quan', 'Ăn uống', 'Đề xuất']) {
        await _pickLayer(tester, layer);
        await tester.tap(find.bySemanticsLabel('Mở rộng'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
