// TASK-145 · dải ảnh ở tấm dưới RD-56. Cỡ ảnh, co giãn theo bản vẽ Sang duyệt 28/12/2026.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/map/data/dto/trip_map_dto.dart';
import 'package:travel_connect/features/map/data/trip_map_mapper.dart';
import 'package:travel_connect/features/map/data/trip_map_repository_provider.dart';
import 'package:travel_connect/features/map/domain/trip_map.dart';
import 'package:travel_connect/features/map/domain/trip_map_photos.dart';
import 'package:travel_connect/features/map/presentation/trip_map_photo_strip.dart';
import 'package:travel_connect/features/map/presentation/trip_map_screen.dart';
import 'package:travel_connect/features/map/state/trip_map_photos_controller.dart';

import '../../support/fake_trip_map_photos_repository.dart';
import '../../support/fake_trip_map_repository.dart';
import '../../support/recording_app_map.dart';
import '../../support/trip_map_sample.dart';

final _png = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

class _Client extends Mock implements HttpClient {}

class _Request extends Mock implements HttpClientRequest {}

class _Response extends Mock implements HttpClientResponse {}

class _Headers extends Mock implements HttpHeaders {}

/// Trả PNG 1×1, riêng ảnh có đường dẫn [broken] trả 403.
HttpClient _images({String? broken}) {
  final client = _Client();
  when(() => client.getUrl(any())).thenAnswer((call) async {
    final bad = (call.positionalArguments.single as Uri).path == broken;
    final response = _Response();
    when(() => response.statusCode).thenReturn(bad ? 403 : 200);
    when(() => response.contentLength).thenReturn(_png.length);
    when(() => response.compressionState).thenReturn(HttpClientResponseCompressionState.notCompressed);
    when(() => response.drain<List<int>>(any())).thenAnswer((_) async => <int>[]);
    when(
      () => response.listen(any(), onError: any(named: 'onError'), onDone: any(named: 'onDone'), cancelOnError: any(named: 'cancelOnError')),
    ).thenAnswer(
      (c) => Stream<List<int>>.value(_png).listen(
        c.positionalArguments.single as void Function(List<int>),
        onDone: c.namedArguments[#onDone] as void Function()?,
      ),
    );
    final request = _Request();
    when(() => request.headers).thenReturn(_Headers());
    when(request.close).thenAnswer((_) async => response);
    return request;
  });
  return client;
}

class _Env {
  _Env(this.photos, {this.data});
  final FakeTripMapPhotosRepository photos;
  final TripMap? data;
  final map = RecordingAppMap();
}

Future<void> _open(
  WidgetTester tester,
  _Env env, {
  double height = 800,
  double width = 360,
  bool dark = false,
  bool reduce = false,
  double textScale = 1,
  DateTime? date,
  bool settle = true,
}) async {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  AppColors.apply(dark ? Brightness.dark : Brightness.light);
  addTearDown(AppColors.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        tripMapRepositoryProvider.overrideWithValue(FakeTripMapRepository(data: env.data)),
        tripMapPhotosRepositoryProvider.overrideWithValue(env.photos),
        ...env.map.overrides,
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: reduce),
          child: child!,
        ),
        home: TripMapScreen(tripId: sampleTripId, title: 'Đà Nẵng', initialDate: date ?? DateTime(2026, 12, 25), onOpenActivity: (_) {}),
      ),
    ),
  );
  if (!settle) return;
  await tester.pumpAndSettle();
  env.map.styleLoaded();
  await tester.pumpAndSettle();
}

Finder _photo(int i, int n, String name) =>
    find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Ảnh $i trong $n của $name');

const _sonTra = 'Bán đảo Sơn Trà';
final _strip = find.byType(ListView);
final _loading = find.byKey(const ValueKey('trip-map-photo-loading'));

double _offset(WidgetTester tester) =>
    tester.state<ScrollableState>(find.descendant(of: _strip, matching: find.byType(Scrollable))).position.pixels;

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Nơi sau'));
  await tester.pumpAndSettle();
}

/// Chiều cao tấm dưới khi không có dải ảnh nào.
Future<double> _plainBottom(WidgetTester tester) async {
  final env = _Env(FakeTripMapPhotosRepository());
  await _open(tester, env);
  final bottom = env.map.args!.insets.bottom;
  await tester.pumpWidget(const SizedBox());
  return bottom;
}

void main() {
  setUpAll(() async {
    registerFallbackValue(Uri());
    // Phông mặc định của khung test rộng bằng cỡ chữ nên mọi dòng đều xuống hàng, dải ảnh bị đẩy khỏi tấm.
    final font = File('assets/fonts/be_vietnam_pro/BeVietnamPro-Regular.ttf').readAsBytesSync();
    await (FontLoader('Roboto')..addFont(Future.value(ByteData.sublistView(font)))).load();
  });
  setUp(() {
    debugNetworkImageHttpClientProvider = () => _images();
    PaintingBinding.instance.imageCache.clear();
  });
  tearDown(() => debugNetworkImageHttpClientProvider = null);

  /// `debugNetworkImageHttpClientProvider` phải về null trước khi khung test kiểm biến gỡ lỗi.
  void testStrip(String name, Future<void> Function(WidgetTester) body) => testWidgets(name, (tester) async {
    try {
      await body(tester);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  });

  testStrip('TC-T145-6 ba ảnh: mỗi ảnh 156 × 104, ảnh thứ ba ló ra mép phải', (tester) async {
    await _open(tester, _Env(FakeTripMapPhotosRepository(samplePhotos(3))));
    final first = tester.getRect(_photo(1, 3, _sonTra));
    expect(first.left, closeTo(16, 1));
    expect(first.size, const Size(156, 104));
    expect(tester.getRect(_photo(2, 3, _sonTra)).right, lessThan(360));
    final third = tester.getRect(_photo(3, 3, _sonTra));
    expect(third.left, lessThan(360));
    expect(third.right, greaterThan(360));
    // Nhãn nút không khai phông nên trong khung test vẽ bằng phông giả và gập dòng, nút phồng. Đo chỗ tấm chừa dưới
    // dải ảnh cho hàng nút một dòng (đệm 12, nút 56, đệm 12) thay vì đo nút.
    final sheetBottom = tester.getRect(find.byKey(const ValueKey('trip-map-sheet'))).bottom;
    expect(sheetBottom - tester.getRect(_strip).bottom, greaterThanOrEqualTo(12 + 56 + 12));
  });

  testStrip('tên nơi hai dòng: tấm vẫn đủ chỗ cho ảnh, không cắt đáy', (tester) async {
    final json = sampleMapJson();
    final day = (json['days'] as List).first as Map<String, dynamic>;
    const name = 'Bảo tàng Lịch sử và Văn hoá phố cổ Hội An';
    ((day['points'] as List).first as Map<String, dynamic>)['name'] = name;
    final data = tripMapFromDtos(ItineraryMapDto.fromJson(json), MapItineraryDto.fromJson(sampleItineraryJson()));
    await _open(tester, _Env(FakeTripMapPhotosRepository(samplePhotos(3)), data: data));
    expect(tester.getSize(find.descendant(of: find.byType(PageView), matching: find.text(name))).height, greaterThan(40), reason: 'tên xuống hai dòng');
    final sheetBottom = tester.getRect(find.byKey(const ValueKey('trip-map-sheet'))).bottom;
    expect(sheetBottom - tester.getRect(_strip).bottom, greaterThanOrEqualTo(12 + 56 + 12));
  });

  testStrip('TC-T145-7 một ảnh: rộng hết khung', (tester) async {
    await _open(tester, _Env(FakeTripMapPhotosRepository(samplePhotos(1))));
    expect(tester.getSize(_photo(1, 1, _sonTra)), const Size(328, 104));
  });

  for (final (name, result) in <(String, Result<List<MapPhoto>>)>[
    ('rỗng', const Ok([])),
    ('lỗi', const Err(ServerFailure())),
    ('mất mạng', const Err(OfflineFailure())),
  ]) {
    testStrip('TC-T145-8 $name: không dải ảnh, tấm dưới như cũ', (tester) async {
      final plain = await _plainBottom(tester);
      final env = _Env(FakeTripMapPhotosRepository()..byPlace['p-$sonTraId'] = result);
      await _open(tester, env);
      expect(_strip, findsNothing);
      expect(_loading, findsNothing);
      expect(env.map.args!.insets.bottom, plain);
      expect(find.text('Thử lại'), findsNothing);
    });
  }

  testStrip('TC-T145-9 đang tải: khung chờ, chừa sẵn 116dp; ảnh về thì vùng bản đồ không đổi', (tester) async {
    final plain = await _plainBottom(tester);
    final pending = Completer<Result<List<MapPhoto>>>();
    final env = _Env(FakeTripMapPhotosRepository()..byPlace['p-$sonTraId'] = pending.future);
    await _open(tester, env);
    expect(tester.getSize(_loading), const Size(156, 104));
    expect(find.bySemanticsLabel('Đang tải ảnh'), findsOneWidget);
    expect(env.map.args!.insets.bottom, plain + 116);
    pending.complete(Ok(samplePhotos(2)));
    await tester.pumpAndSettle();
    expect(_loading, findsNothing);
    expect(_photo(1, 2, _sonTra), findsOneWidget);
    expect(env.map.args!.insets.bottom, plain + 116);
  });

  testStrip('co giãn tấm dưới 220ms; vùng bản đồ nhận ngay giá trị cuối', (tester) async {
    final pending = Completer<Result<List<MapPhoto>>>();
    final env = _Env(FakeTripMapPhotosRepository()..byPlace['p-$sonTraId'] = pending.future);
    await _open(tester, env);
    final sheet = find.byKey(const ValueKey('trip-map-sheet'));
    final tall = tester.getSize(sheet).height;
    pending.complete(const Ok([]));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getSize(sheet).height, inExclusiveRange(tall - 116, tall));
    expect(env.map.args!.insets.bottom, closeTo(tall - 116, 0.01));
    await tester.pumpAndSettle();
    expect(tester.getSize(sheet).height, closeTo(tall - 116, 0.01));
  });

  testStrip('giảm chuyển động: tấm dưới đổi ngay', (tester) async {
    final pending = Completer<Result<List<MapPhoto>>>();
    final env = _Env(FakeTripMapPhotosRepository()..byPlace['p-$sonTraId'] = pending.future);
    await _open(tester, env, reduce: true);
    final sheet = find.byKey(const ValueKey('trip-map-sheet'));
    final tall = tester.getSize(sheet).height;
    pending.complete(const Ok([]));
    await tester.pump();
    await tester.pump();
    expect(tester.getSize(sheet).height, closeTo(tall - 116, 0.01));
  });

  testStrip('TC-T145-10, 20 vuốt trên ảnh cuộn ảnh và khớp mép; vuốt ở chữ đổi nơi', (tester) async {
    await _open(tester, _Env(FakeTripMapPhotosRepository(samplePhotos(5))));
    await tester.drag(_strip, const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(_offset(tester), closeTo(164, 0.5));
    expect(find.text('1/4 · Lịch trình'), findsOneWidget);
    await tester.fling(find.textContaining('08:30'), const Offset(-250, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.text('2/4 · Lịch trình'), findsOneWidget);
  });

  testStrip('TC-T145-19 một ảnh, hoặc đã ở cuối dải: vuốt trên ảnh không đổi nơi', (tester) async {
    final env = _Env(FakeTripMapPhotosRepository(samplePhotos(1)));
    await _open(tester, env);
    await tester.fling(_strip, const Offset(-250, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.text('1/4 · Lịch trình'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    await _open(tester, _Env(FakeTripMapPhotosRepository(samplePhotos(3))));
    for (var i = 0; i < 3; i++) {
      await tester.fling(_strip, const Offset(-250, 0), 1200);
      await tester.pumpAndSettle();
    }
    final position = tester.state<ScrollableState>(find.descendant(of: _strip, matching: find.byType(Scrollable))).position;
    expect(position.pixels, position.maxScrollExtent);
    expect(find.text('1/4 · Lịch trình'), findsOneWidget);
  });

  testStrip('TC-T145-11 một ảnh lỗi: khung thay thế, ảnh khác còn, lỗi không lọt ra ngoài kèm URL', (tester) async {
    debugNetworkImageHttpClientProvider = () => _images(broken: '/2.png');
    final errors = <FlutterErrorDetails>[];
    final old = FlutterError.onError;
    FlutterError.onError = errors.add;
    try {
      await tester.runAsync(() async {
        await _open(tester, _Env(FakeTripMapPhotosRepository(samplePhotos(3))));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
    } finally {
      FlutterError.onError = old;
    }
    expect(find.descendant(of: _photo(2, 3, _sonTra), matching: find.byIcon(AppIcons.image)), findsOneWidget);
    expect(find.descendant(of: _photo(1, 3, _sonTra), matching: find.byIcon(AppIcons.image)), findsNothing);
    expect(errors.where((e) => e.toString().contains('sig=')), isEmpty);
  });

  for (final dark in [false, true]) {
    testStrip('TC-T145-12 cỡ chữ 130% ${dark ? 'tối' : 'sáng'}: không tràn, bản đồ còn ít nhất 160dp', (tester) async {
      final env = _Env(FakeTripMapPhotosRepository(samplePhotos(3)));
      await _open(tester, env, dark: dark, textScale: 1.3);
      expect(tester.takeException(), isNull);
      expect(_strip, findsOneWidget);
      final insets = env.map.args!.insets;
      expect(800 - insets.top - insets.bottom, greaterThanOrEqualTo(160));
    });
  }

  testStrip('TC-T145-13 nơi không có placeId: không gọi mạng, không chừa chỗ', (tester) async {
    final plain = await _plainBottom(tester);
    final json = sampleMapJson();
    final day = (json['days'] as List).first as Map<String, dynamic>;
    ((day['points'] as List).first as Map<String, dynamic>).remove('placeId');
    final data = tripMapFromDtos(ItineraryMapDto.fromJson(json), MapItineraryDto.fromJson(sampleItineraryJson()));
    final env = _Env(FakeTripMapPhotosRepository(samplePhotos(3)), data: data);
    await _open(tester, env);
    expect(env.photos.loaded, isEmpty);
    expect(_strip, findsNothing);
    expect(env.map.args!.insets.bottom, plain);
  });

  testStrip('TC-T145-14 kết quả về muộn của nơi đã rời đi không vẽ vào thẻ khác', (tester) async {
    final late_ = Completer<Result<List<MapPhoto>>>();
    final env = _Env(FakeTripMapPhotosRepository()..byPlace['p-$sonTraId'] = late_.future);
    await _open(tester, env);
    await _next(tester);
    await _next(tester);
    late_.complete(Ok(samplePhotos(3)));
    await tester.pumpAndSettle();
    expect(find.text('3/4 · Lịch trình'), findsOneWidget);
    expect(_strip, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testStrip('TC-T145-17 màn 360 × 640: không dải ảnh, không gọi mạng', (tester) async {
    final env = _Env(FakeTripMapPhotosRepository(samplePhotos(3)));
    await _open(tester, env, height: 640);
    expect(env.photos.loaded, isEmpty);
    expect(_strip, findsNothing);
  });

  testStrip('màn rộng 450dp: kéo chậm tới cuối dải rồi thả thì dừng ở cuối, không bật ngược', (tester) async {
    await _open(tester, _Env(FakeTripMapPhotosRepository(samplePhotos(3))), width: 450);
    await tester.timedDrag(_strip, const Offset(-200, 0), const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final position = tester.state<ScrollableState>(find.descendant(of: _strip, matching: find.byType(Scrollable))).position;
    expect(position.maxScrollExtent, lessThan(82), reason: 'cuối dải gần 0 hơn mép ảnh thứ hai');
    expect(position.pixels, position.maxScrollExtent);
  });

  testStrip('TC-T145-22 vuốt qua lại giữa hai nơi: mỗi nơi gọi một lần', (tester) async {
    final env = _Env(FakeTripMapPhotosRepository(samplePhotos(2)));
    await _open(tester, env);
    await _next(tester);
    await tester.tap(find.byTooltip('Nơi trước'));
    await tester.pumpAndSettle();
    await _next(tester);
    expect(env.photos.loaded, ['p-$sonTraId', 'p-$chamId']);
  });

  testStrip('TC-T145-18 ảnh về rỗng: tấm thấp xuống, không hỏi lại vùng thấy rõ', (tester) async {
    final plain = await _plainBottom(tester);
    final pending = Completer<Result<List<MapPhoto>>>();
    final env = _Env(FakeTripMapPhotosRepository()..byPlace['p-$chamId'] = pending.future);
    await _open(tester, env);
    await _next(tester);
    final asked = env.map.controller.isVisibleInsets.length;
    pending.complete(const Ok([]));
    await tester.pumpAndSettle();
    expect(env.map.args!.insets.bottom, plain);
    expect(env.map.controller.isVisibleInsets, hasLength(asked));
  });

  testStrip('TC-T145-18 sang nơi có ảnh: hỏi vùng thấy rõ đã trừ dải ảnh, ảnh về không hỏi lại', (tester) async {
    final plain = await _plainBottom(tester);
    final pending = Completer<Result<List<MapPhoto>>>();
    final env = _Env(FakeTripMapPhotosRepository()..byPlace['p-$chamId'] = pending.future);
    await _open(tester, env);
    final controller = env.map.controller..visible = false;
    final before = controller.isVisibleInsets.length;
    await _next(tester);
    expect(controller.isVisibleInsets, hasLength(before + 1));
    expect(controller.isVisibleInsets.last.bottom, plain + 116);
    pending.complete(Ok(samplePhotos(2)));
    await tester.pumpAndSettle();
    expect(controller.isVisibleInsets, hasLength(before + 1));
  });

  testStrip('TC-T145-21 đang vuốt dở: nơi chưa chọn không gọi mạng; vuốt xong gọi một lần', (tester) async {
    final env = _Env(FakeTripMapPhotosRepository(samplePhotos(3)));
    await _open(tester, env);
    expect(env.photos.loaded, ['p-$sonTraId']);
    final gesture = await tester.startGesture(tester.getCenter(find.textContaining('08:30')));
    await gesture.moveBy(const Offset(-30, 0));
    await gesture.moveBy(const Offset(-70, 0));
    await tester.pump();
    expect(find.byKey(const ValueKey('trip-map-card-$chamId')), findsOneWidget);
    expect(env.photos.loaded, ['p-$sonTraId']);
    await gesture.moveBy(const Offset(-160, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('2/4 · Lịch trình'), findsOneWidget);
    expect(env.photos.loaded, ['p-$sonTraId', 'p-$chamId']);
  });

  testStrip('AC-T145-9 bản tối: khung chờ dùng màu bản tối', (tester) async {
    final env = _Env(FakeTripMapPhotosRepository()..byPlace['p-$sonTraId'] = Completer<Result<List<MapPhoto>>>().future);
    await _open(tester, env, dark: true);
    final box = tester.widget<Container>(find.descendant(of: _loading, matching: find.byType(Container)));
    expect((box.decoration! as BoxDecoration).color, AppColorPalette.dark.surfaceVariant);
  });

  test('chỗ dải ảnh thêm vào tấm là 116dp', () => expect(tripMapPhotoStripHeight, 116));
}
