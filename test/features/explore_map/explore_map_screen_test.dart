// TASK-133 · TC-T133-3, 10 → 19, 21, 22: màn RD-02 với ba lớp Đề xuất, Tham quan, Ăn uống.
// TASK-134 · TC-T134-4, 7 → 10, 14, 15, 19, 20: đổi thành phố, lưu nơi, thẻ đầu lớp Đề xuất, ảnh bìa.
// TASK-034 AC-13: lớp Tour & vé đọc máy chủ.
// Bản đồ thay bằng `RecordingAppMap` của TASK-031: không cần SDK thật.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart' show Mock, any, registerFallbackValue, when;
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/map/app_map.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/shared/saved/state/saved_controller.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart' show AppIconButton;
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/explore_map/data/sample_explore_layers.dart';
import 'package:travel_connect/features/explore_map/domain/explore_map_repository.dart';
import 'package:travel_connect/features/explore_map/domain/explore_place.dart';
import 'package:travel_connect/features/explore_map/presentation/explore_map_screen.dart';
import 'package:travel_connect/features/explore_map/state/explore_map_controller.dart';
import 'package:travel_connect/features/tour/presentation/tour_list_screen.dart';
import 'package:travel_connect/features/tour/state/tour_controllers.dart';

import '../../support/fake_community_navigator.dart';
import '../../support/fake_saved_repository.dart';
import '../../support/fake_tour_repository.dart';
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

  /// Nơi, và chốt chờ, riêng của một thành phố; vắng thì dùng [replies], [gate].
  final byCity = <String, Map<ExplorePlaceKind, List<ExplorePlace>>>{};
  final gateByCity = <String, Completer<void>>{};

  static ExplorePlacePage _page(List<ExplorePlace> items) => ExplorePlacePage(items: items, total: items.length);

  void set(ExplorePlaceKind kind, List<ExplorePlace> items) => replies[kind] = Ok(_page(items));

  @override
  Future<Result<ExplorePlacePage>> fetchPlaces(String destinationId, ExplorePlaceKind kind, {int offset = 0}) async {
    calls.add((destinationId, kind));
    await (gateByCity[destinationId] ?? gate)?.future;
    if (byCity[destinationId] case final city?) return Ok(_page(city[kind] ?? const []));
    return replies[kind]!;
  }
}

class _Catalog implements DestinationCatalogRepository {
  Result<List<Destination>> reply = const Ok([
    Destination(id: 'd1', name: 'Đà Nẵng', province: ''),
    Destination(id: 'd2', name: 'Hội An', province: ''),
  ]);

  var calls = 0;

  @override
  Future<Result<List<Destination>>> fetchAll() async {
    calls++;
    return reply;
  }
}

class _Source implements LocalTripSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

final _source = _Source();

class _Trips implements TripManageRepository {
  List<TripSummary> items = const [];

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async => Ok(
    TripListResult(
      items: items,
      pagination: (limit: limit, offset: offset, total: items.length),
      counts: (ongoing: 0, upcoming: 0, past: 0),
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

const _hoiAnTrip = TripSummary(
  id: 't1',
  phase: TripPhase.ongoing,
  startDate: '2026-12-28',
  endDate: '2026-12-31',
  destinations: [TripDestinationRef(destinationId: 'd2', name: 'Hội An', order: 1)],
  membership: TripMembership(status: MembershipStatus.active),
);

class _Env {
  _Env({_Repo? repo, this.tours}) : repo = repo ?? _Repo();

  final _Repo repo;

  /// Khác `null` thì là bản dev, staging: có lớp Sự kiện, Tour & vé.
  final FakeTourRepository? tours;
  final catalog = _Catalog();
  final map = RecordingAppMap();
  final navigator = FakeCommunityNavigator();
  final saved = FakeSavedRepository(
    catalog: {for (var i = 1; i <= 6; i++) 'attraction-$i': savedPlace('attraction-$i', name: 'Điểm $i')},
  );
  final trips = _Trips();

  List<Override> get overrides => [
    exploreMapRepositoryProvider.overrideWithValue(repo),
    destinationCatalogRepositoryProvider.overrideWithValue(catalog),
    communityNavigatorProvider.overrideWithValue(navigator),
    savedRepositoryProvider.overrideWithValue(saved),
    tripManageRepositoryProvider.overrideWith((ref, _) => trips),
    if (tours case final tours?) ...[
      tourRepositoryProvider.overrideWithValue(tours),
      exploreSampleLayersProvider.overrideWithValue(SampleExploreLayers(() => DateTime.utc(2027))),
    ],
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
  await tester.pumpWidget(_app(env.overrides, ExploreMapScreen(source: _source), dark: dark, textScale: textScale));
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

/// Mở tấm Đổi thành phố rồi chọn [name].
Future<void> _changeCity(WidgetTester tester, String id, {bool settle = true}) async {
  await tester.tap(find.byKey(const ValueKey('explore-map-city')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey('explore-city-$id')));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }
}

SavedPlaces _savedState(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(ExploreMapScreen))).read(savedPlacesProvider).requireValue;

Finder _button(String label) =>
    find.byWidgetPredicate((w) => w is AppIconButton && w.label == label, skipOffstage: false);

/// Chạm nút có nhãn [label], cuộn tới nếu cần.
Future<void> _tapLabel(WidgetTester tester, String label) async {
  final button = _button(label);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

/// Hết giờ snackbar đang hiện.
Future<void> _snackGone(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
}

class _HttpClient extends Mock implements HttpClient {}

/// Mọi `Image` đọc từ mạng, kể cả khi bọc `ResizeImage`.
List<String> _networkUrls(WidgetTester tester) => [
  for (final image in tester.widgetList<Image>(find.byType(Image, skipOffstage: false)))
    if (switch (image.image) { ResizeImage(:final imageProvider) => imageProvider, final other => other }
        case NetworkImage(:final url))
      url,
];

void main() {
  setUpAll(() => registerFallbackValue(Uri()));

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
    await tester.ensureVisible(find.text('Nổi bật quanh Đà Nẵng', skipOffstage: false));
    await tester.pumpAndSettle();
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
    // Dải thẻ nằm dưới thẻ đầu lớp Đề xuất nên có thể chưa cuộn tới.
    expect(find.text('Điểm 1', skipOffstage: false), findsOneWidget);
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

    await tester.pumpWidget(_app(env.overrides, ExploreMapScreen(source: _source), dark: true));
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
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: _app(
          [...remoteOverrides, ...env.map.overrides],
          Builder(
            builder: (context) => TextButton(
              onPressed: () => const AppCommunityNavigator().openExploreMap(context),
              child: const Text('mở'),
            ),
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

  testWidgets('TC-T134-4: đổi thành phố giữ lớp, thu tấm, gọi theo thành phố mới, canh lại khung', (tester) async {
    final env = _Env();
    env.repo.byCity['d2'] = {
      ExplorePlaceKind.dining: [
        const ExplorePlace(
          id: 'hoi-an-1',
          kind: ExplorePlaceKind.dining,
          name: 'Cao lầu',
          position: MapLatLng(15.88, 108.33),
        ),
      ],
    };
    await _open(tester, env);
    await _pickLayer(tester, 'Ăn uống');
    final collapsed = _sheetHeight(tester);
    await tester.tap(find.bySemanticsLabel('Mở rộng'));
    await tester.pumpAndSettle();
    final fits = env.map.controller.fitAllCalls.length;

    await _changeCity(tester, 'd2');

    expect(find.text('Đổi thành phố'), findsNothing);
    expect(find.text('Ăn uống quanh Hội An'), findsOneWidget);
    expect(find.text('Hội An'), findsOneWidget);
    expect(_sheetHeight(tester), collapsed);
    expect(env.repo.calls.skip(2), unorderedEquals([
      ('d2', ExplorePlaceKind.attraction),
      ('d2', ExplorePlaceKind.dining),
    ]));
    expect(env.pinIds, ['hoi-an-1']);
    expect(env.map.controller.fitAllCalls, hasLength(fits + 1));
    expect(env.map.controller.fitAllCalls.last, const [MapLatLng(15.88, 108.33)]);
  });

  testWidgets('TC-T134-14: nơi của thành phố cũ về muộn không lẫn sang thành phố mới', (tester) async {
    final env = _Env();
    final late = env.repo.gateByCity['d1'] = Completer<void>();
    env.repo.byCity['d2'] = {
      ExplorePlaceKind.attraction: [
        const ExplorePlace(
          id: 'chua-cau',
          kind: ExplorePlaceKind.attraction,
          name: 'Chùa Cầu',
          position: MapLatLng(15.877, 108.326),
        ),
      ],
    };
    await _open(tester, env, settle: false);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('explore-map-city')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('explore-city-d2')));
    await tester.pumpAndSettle();
    expect(env.pinIds, ['chua-cau']);

    late.complete();
    await tester.pumpAndSettle();
    expect(env.pinIds, ['chua-cau']);
    expect(find.text('Chùa Cầu', skipOffstage: false), findsOneWidget);
    expect(find.text('Điểm 1', skipOffstage: false), findsNothing);
  });

  testWidgets('TC-T134-7: lưu, Hoàn tác, bỏ lưu, máy chủ lỗi thì trả dấu trang', (tester) async {
    final env = _Env();
    await _open(tester, env);

    await _tapLabel(tester, 'Lưu Điểm 1');
    expect(find.text('Đã lưu Điểm 1.'), findsOneWidget);
    expect(_savedState(tester).of('attraction-1')?.name, 'Điểm 1');
    expect(_savedState(tester).of('attraction-1')?.type, 'attraction');
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(_savedState(tester).of('attraction-1'), isNull);
    expect(find.bySemanticsLabel('Lưu Điểm 1'), findsOneWidget);

    await _tapLabel(tester, 'Lưu Điểm 1');
    await _snackGone(tester);
    await _tapLabel(tester, 'Bỏ lưu Điểm 1');
    expect(find.text('Đã bỏ lưu.'), findsOneWidget);
    await _snackGone(tester);

    env.saved.saveFailure = const OfflineFailure();
    await _tapLabel(tester, 'Lưu Điểm 1');
    expect(find.text(_offline), findsOneWidget);
    expect(find.bySemanticsLabel('Lưu Điểm 1'), findsOneWidget);
    expect(env.navigator.placeIds, isEmpty, reason: 'chạm dấu trang không mở nơi');
  });

  testWidgets('đang gửi thì dấu trang khoá; hai lần chạm trong một khung hình chỉ là một lần lưu', (tester) async {
    final env = _Env();
    await _open(tester, env);
    final gate = env.saved.gate = Completer<void>();
    final save = _button('Lưu Điểm 1');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Đã bỏ lưu.'), findsNothing);
    expect(tester.widget<AppIconButton>(_button('Bỏ lưu Điểm 1')).onPressed, isNull);

    gate.complete();
    await tester.pumpAndSettle();
    expect(env.saved.calls, ['places:0', 'put:attraction-1:']);
    expect(find.text('Đã lưu Điểm 1.'), findsOneWidget);
    expect(tester.widget<AppIconButton>(_button('Bỏ lưu Điểm 1')).onPressed, isNotNull);
  });

  testWidgets('AC-T134-5: bỏ lưu lỗi thì dấu trang và ghi chú trở lại, có báo', (tester) async {
    final env = _Env();
    env.saved.places.add(savedPlace('attraction-1', name: 'Điểm 1', note: 'A'));
    await _open(tester, env);
    env.saved.removeFailure = const OfflineFailure();
    await _tapLabel(tester, 'Bỏ lưu Điểm 1');
    expect(find.text(_offline), findsOneWidget);
    expect(_savedState(tester).of('attraction-1')?.note, 'A');
    expect(_button('Bỏ lưu Điểm 1'), findsOneWidget);
  });

  testWidgets('đổi sang thành phố mà lớp đang xem rỗng: bản đồ vẫn về thành phố mới; đổi lớp rỗng thì giữ khung',
      (tester) async {
    final env = _Env();
    env.repo.byCity['d2'] = {
      ExplorePlaceKind.attraction: [
        const ExplorePlace(
          id: 'chua-cau',
          kind: ExplorePlaceKind.attraction,
          name: 'Chùa Cầu',
          position: MapLatLng(15.877, 108.326),
        ),
      ],
    };
    await _open(tester, env);
    await _pickLayer(tester, 'Ăn uống');
    await _changeCity(tester, 'd2');
    expect(find.text('Chưa có dữ liệu quán ăn ở Hội An'), findsOneWidget);
    expect(env.pinIds, isEmpty);
    expect(env.map.controller.fitAllCalls.last, const [MapLatLng(15.877, 108.326)]);

    await _pickLayer(tester, 'Tham quan');
    final fits = env.map.controller.fitAllCalls.length;
    await _pickLayer(tester, 'Ăn uống');
    expect(env.map.controller.fitAllCalls, hasLength(fits));
  });

  testWidgets('đổi sang thành phố mà lớp đang xem tải lỗi: bản đồ vẫn về thành phố mới', (tester) async {
    final env = _Env();
    await _open(tester, env);
    await _pickLayer(tester, 'Ăn uống');
    env.repo
      ..set(ExplorePlaceKind.attraction, [_place(ExplorePlaceKind.attraction, 50)])
      ..replies[ExplorePlaceKind.dining] = const Err(ServerFailure());
    await _changeCity(tester, 'd2');
    expect(find.text(_error), findsOneWidget);
    expect(env.map.controller.fitAllCalls.last, [_place(ExplorePlaceKind.attraction, 50).position]);
  });

  testWidgets('bản đồ dựng lại (đổi sáng, tối) lúc lớp rỗng: vẫn canh về thành phố đang xem', (tester) async {
    final env = _Env(repo: _Repo(attractions: 2, dining: 0));
    await _open(tester, env);
    await _pickLayer(tester, 'Ăn uống');
    final fits = env.map.controller.fitAllCalls.length;

    await tester.pumpWidget(_app(env.overrides, ExploreMapScreen(source: _source), dark: true));
    await tester.pumpAndSettle();
    env.map.styleLoaded();
    await tester.pumpAndSettle();
    expect(env.map.controller.fitAllCalls, hasLength(fits + 1));
    expect(env.map.controller.fitAllCalls.last, hasLength(2));
  });

  testWidgets('TC-T134-15: Hoàn tác bỏ lưu gửi lại ghi chú; 404 thì về chưa lưu và báo', (tester) async {
    final env = _Env();
    env.saved.places.addAll([
      savedPlace('attraction-1', name: 'Điểm 1', note: 'A'),
      savedPlace('attraction-2', name: 'Điểm 2'),
    ]);
    await _open(tester, env);

    await _tapLabel(tester, 'Bỏ lưu Điểm 1');
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(env.saved.calls.last, 'put:attraction-1:A');
    expect(_savedState(tester).of('attraction-1')?.note, 'A');
    await _snackGone(tester);

    env.saved.removeFailure = const ApiFailure(
      code: 'COMMUNITY_PLACE_NOT_FOUND',
      messageVi: 'Không tìm thấy địa điểm.',
    );
    await _tapLabel(tester, 'Bỏ lưu Điểm 2');
    expect(find.bySemanticsLabel('Lưu Điểm 2'), findsOneWidget);
    expect(find.text('Không tìm thấy địa điểm.'), findsOneWidget);
  });

  testWidgets('TC-T134-8: danh sách đã lưu lỗi thì khoá dấu trang; mở lại màn thì tải lại', (tester) async {
    final env = _Env();
    env.saved.placesFailure = const ServerFailure();
    await _open(tester, env);
    expect(env.saved.calls, ['places:0']);
    await _tapLabel(tester, 'Lưu Điểm 1');
    expect(env.saved.calls, ['places:0']);
    await tester.ensureVisible(find.text('Điểm 1', skipOffstage: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Điểm 1'));
    expect(env.navigator.placeIds, ['attraction-1']);

    // Đóng rồi mở lại màn trong cùng phiên.
    await tester.pumpWidget(_app(env.overrides, const SizedBox()));
    await tester.pumpWidget(_app(env.overrides, ExploreMapScreen(source: _source)));
    await tester.pumpAndSettle();
    expect(env.saved.calls, ['places:0', 'places:0']);
    await _tapLabel(tester, 'Lưu Điểm 1');
    expect(env.saved.calls.last, 'put:attraction-1:');
  });

  testWidgets('TC-T134-8: đang tải danh sách đã lưu thì khoá dấu trang; Thử lại ở tấm tải lại danh sách lỗi',
      (tester) async {
    final env = _Env();
    final gate = env.saved.placesGate = Completer<void>();
    await _open(tester, env);
    await _tapLabel(tester, 'Lưu Điểm 1');
    expect(env.saved.calls, ['places:0']);
    gate.complete();
    await tester.pumpAndSettle();

    final other = _Env();
    other.saved.placesFailure = const ServerFailure();
    for (final kind in ExplorePlaceKind.values) {
      other.repo.replies[kind] = const Err(ServerFailure());
    }
    await tester.pumpWidget(const SizedBox());
    await _open(tester, other);
    await tester.ensureVisible(find.text('Thử lại'));
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(other.saved.calls, ['places:0', 'places:0']);
  });

  testWidgets('TC-T134-9: thẻ Đang đi ở thành phố của chuyến; đổi thành phố thì thành thẻ lên lịch', (tester) async {
    final env = _Env();
    env.trips.items = const [_hoiAnTrip];
    await _open(tester, env);

    expect(find.text('Nổi bật quanh Hội An'), findsOneWidget);
    expect(find.text('Đang đi'), findsOneWidget);
    expect(find.text('28/12 – 31/12/2026'), findsOneWidget);
    expect(find.text('Lên lịch ở Hội An cùng AI'), findsNothing);
    await tester.tap(find.text('Đang đi'));
    expect(env.navigator.calls.last, 'trip-summary:t1');

    await _changeCity(tester, 'd1');
    expect(find.text('Đang đi'), findsNothing);
    expect(find.text('Lên lịch ở Đà Nẵng cùng AI'), findsOneWidget);
    expect(find.text('Kể ngày đi và sở thích, AI gợi ý tới 3 phương án.'), findsOneWidget);
  });

  testWidgets('TC-T134-10: thẻ lên lịch và nút ở lớp rỗng về Trang chủ với tên thành phố', (tester) async {
    final env = _Env(repo: _Repo(dining: 0));
    env.catalog.reply = const Ok([Destination(id: 'd2', name: 'Hội An', province: '')]);
    await _open(tester, env);

    await tester.tap(find.text('Lên lịch ở Hội An cùng AI'));
    await _pickLayer(tester, 'Ăn uống');
    await tester.ensureVisible(find.text('Lên lịch với AI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lên lịch với AI'));
    expect(env.navigator.calls, ['home:Hội An, ', 'home:Hội An, ']);
  });

  testWidgets('TC-T134-20: chạm mép trên của thẻ đầu là mở thẻ, tấm giữ nguyên nấc', (tester) async {
    final env = _Env();
    await _open(tester, env);
    final collapsed = _sheetHeight(tester);
    final card = tester.getRect(find.byKey(const ValueKey('explore-top-card')));

    await tester.tapAt(card.topCenter + const Offset(0, 2));
    await tester.pumpAndSettle();
    expect(env.navigator.calls, ['home:Đà Nẵng, ']);
    expect(_sheetHeight(tester), collapsed);
  });

  testWidgets('TC-T134-19: thẻ có ảnh tải đúng địa chỉ; không ảnh, ảnh lỗi thì khung theo loại', (tester) async {
    final client = _HttpClient();
    when(() => client.getUrl(any())).thenThrow(const SocketException('mất mạng'));
    debugNetworkImageHttpClientProvider = () => client;
    try {
      final env = _Env();
      env.repo
        ..set(ExplorePlaceKind.attraction, [
          ExplorePlace(
            id: 'co-anh',
            kind: ExplorePlaceKind.attraction,
            name: 'Có ảnh',
            photoUrl: Uri.parse('https://img.example.com/a.jpg?sig=bi-mat'),
          ),
          const ExplorePlace(id: 'khong-anh', kind: ExplorePlaceKind.attraction, name: 'Không ảnh'),
        ])
        ..set(ExplorePlaceKind.dining, const []);
      await _open(tester, env);

      expect(_networkUrls(tester), ['https://img.example.com/a.jpg?sig=bi-mat']);
      final frames = find.byWidgetPredicate(
        (w) => w is Icon && w.icon == AppIcons.bank && w.size == 32,
        skipOffstage: false,
      );
      expect(frames, findsNWidgets(2), reason: 'ảnh tải lỗi về khung theo loại');
      expect(tester.takeException(), isNull);

      // Đang tải: phản hồi không bao giờ về.
      when(() => client.getUrl(any())).thenAnswer((_) => Completer<HttpClientRequest>().future);
      imageCache.clear();
      imageCache.clearLiveImages();
      await tester.pumpWidget(const SizedBox());
      await _open(tester, env);
      expect(frames, findsNWidgets(2), reason: 'đang tải cũng là khung theo loại');
    } finally {
      debugNetworkImageHttpClientProvider = null;
      imageCache.clear();
      imageCache.clearLiveImages();
    }
  });

  testWidgets('AC-T134-7: ảnh tải xong thì hiện ảnh thay khung theo loại', (tester) async {
    const url = 'https://img.example.com/a.jpg';
    final image = (await tester.runAsync(() => createTestImage(width: 4, height: 4)))!;
    imageCache.putIfAbsent(
      const NetworkImage(url),
      () => OneFrameImageStreamCompleter(SynchronousFuture(ImageInfo(image: image))),
    );
    addTearDown(() {
      imageCache.clear();
      imageCache.clearLiveImages();
    });
    final env = _Env();
    env.repo
      ..set(ExplorePlaceKind.attraction, [
        ExplorePlace(id: 'a', kind: ExplorePlaceKind.attraction, name: 'Có ảnh', photoUrl: Uri.parse(url)),
        const ExplorePlace(id: 'b', kind: ExplorePlaceKind.attraction, name: 'Không ảnh'),
      ])
      ..set(ExplorePlaceKind.dining, const []);
    await _open(tester, env);

    final shown = tester.widgetList<RawImage>(find.byType(RawImage, skipOffstage: false)).where((w) => w.image != null);
    expect(shown.where((w) => w.image!.width == 4 && w.image!.height == 4), hasLength(1));
    expect(
      find.byWidgetPredicate((w) => w is Icon && w.icon == AppIcons.bank && w.size == 32, skipOffstage: false),
      findsOneWidget,
      reason: 'chỉ còn khung của nơi không có ảnh',
    );
  });

  group('TASK-034 AC-13: lớp Tour & vé', () {
    testWidgets('đọc tour của thành phố đang xem: tên, giá, nhãn mẫu, không ghim, không điểm; chạm mở tour', (
      tester,
    ) async {
      final env = _Env(
        tours: FakeTourRepository(
          tours: [
            tourSummary('a', destinationId: 'd1', name: 'Sơn Trà nửa ngày'),
            tourSummary('b', destinationId: 'd1', name: 'Tour thiếu giá', priceVnd: null, isSample: false),
            tourSummary('c', destinationId: 'd2', name: 'Phố cổ lên đèn'),
          ],
        ),
      );
      await _open(tester, env);
      expect(env.tours!.calls, isEmpty, reason: 'chưa xem lớp thì chưa đọc');
      await _pickLayer(tester, 'Tour & vé');

      expect(env.tours!.calls, [(destinationId: 'd1', q: null, limit: 20, offset: 0)]);
      expect(find.text('Tour & vé tại Đà Nẵng'), findsOneWidget);
      expect(find.text('Sơn Trà nửa ngày'), findsOneWidget);
      expect(find.text('390.000 đ'), findsOneWidget);
      expect(find.text('Giá: chưa xác định'), findsOneWidget);
      expect(find.text('Dữ liệu mẫu'), findsOneWidget);
      expect(find.text('Phố cổ lên đèn'), findsNothing);
      expect(find.textContaining('Đánh giá'), findsNothing);
      expect(find.text('Xem tất cả Tour'), findsNothing);
      expect(env.pinIds, isEmpty);

      await tester.tap(find.text('Sơn Trà nửa ngày'));
      expect(env.navigator.calls.last, 'tour:a');
    });

    testWidgets('còn tour ở trang sau thì có lối sang RD-19 của thành phố đó', (tester) async {
      final env = _Env(
        tours: FakeTourRepository(tours: [for (var i = 0; i < 21; i++) tourSummary('$i', destinationId: 'd1')]),
      );
      await _open(tester, env);
      await _pickLayer(tester, 'Tour & vé');
      await tester.scrollUntilVisible(
        find.text('Xem tất cả Tour'),
        200,
        scrollable: find.descendant(
          of: find.byKey(const ValueKey('tours-d1')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.text('Xem tất cả Tour'));
      await tester.pumpAndSettle();
      expect(tester.widget<TourListScreen>(find.byType(TourListScreen)).initialDestinationId, 'd1');
    });

    testWidgets('không có tour thì ghi chưa có dữ liệu; đọc lỗi thì có Thử lại', (tester) async {
      final env = _Env(tours: FakeTourRepository()..failure = const OfflineFailure());
      await _open(tester, env);
      await _pickLayer(tester, 'Tour & vé');
      expect(find.text(_offline), findsOneWidget);

      env.tours!.failure = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Chưa có dữ liệu tour ở Đà Nẵng'), findsOneWidget);
    });

    testWidgets('điểm đến không còn ở máy chủ: hiện câu của máy chủ, Thử lại đọc lại cả danh mục', (tester) async {
      final env = _Env(
        tours: FakeTourRepository(tours: [tourSummary('c', destinationId: 'd2', name: 'Phố cổ lên đèn')])
          ..failure = const ApiFailure(code: 'TRIP_DESTINATION_NOT_FOUND', messageVi: 'Không tìm thấy điểm đến.'),
      );
      await _open(tester, env);
      await _pickLayer(tester, 'Tour & vé');
      expect(find.text('Không tìm thấy điểm đến.'), findsOneWidget);
      final (catalogCalls, tourCalls) = (env.catalog.calls, env.tours!.calls.length);

      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(env.catalog.calls, catalogCalls + 1);
      expect(env.tours!.calls.length, tourCalls + 1);

      // Danh mục mới không còn Đà Nẵng: lớp chuyển sang tour của thành phố còn lại.
      env.catalog.reply = const Ok([Destination(id: 'd2', name: 'Hội An', province: '')]);
      env.tours!.failure = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy điểm đến.'), findsNothing);
      expect(find.text('Tour & vé tại Hội An'), findsOneWidget);
      expect(find.text('Phố cổ lên đèn'), findsOneWidget);
    });

    testWidgets('bản prod không có lớp này', (tester) async {
      await _open(tester, _Env());
      expect(_layer('Tour & vé'), findsNothing);
    });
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
