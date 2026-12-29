// TASK-134 · TC-T134-5, 6, 12, 13: tấm "Đổi thành phố" (RD-02j).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/features/explore_map/presentation/widgets/explore_city_sheet.dart';
import 'package:travel_connect/features/explore_map/state/explore_city_controller.dart';

const _daNang = Destination(id: 'd1', name: 'Đà Nẵng', province: 'Đà Nẵng');
const _hoiAn = Destination(id: 'd2', name: 'Hội An', province: 'Đà Nẵng');
const _daLat = Destination(id: 'd3', name: 'Đà Lạt', province: 'Lâm Đồng');

const _error = 'Đã có lỗi xảy ra. Vui lòng thử lại.';
const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';

class _Catalog implements DestinationCatalogRepository {
  Result<List<Destination>> reply = const Ok([_daNang, _hoiAn, _daLat]);
  Completer<void>? gate;

  @override
  Future<Result<List<Destination>>> fetchAll() async {
    await gate?.future;
    return reply;
  }
}

class _Rig {
  final catalog = _Catalog();
  Destination? chosen;
  bool closed = false;
  late ProviderContainer container;

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    List<Destination> recents = const [],
    bool settle = true,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: [destinationCatalogRepositoryProvider.overrideWithValue(catalog)],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) =>
            MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                chosen = await showExploreCitySheet(context, current: _daNang);
                closed = true;
              },
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    ));
    container = ProviderScope.containerOf(tester.element(find.text('mở')));
    for (final city in recents) {
      container.read(recentCitiesProvider.notifier).leave(city, _daNang);
    }
    await tester.tap(find.text('mở'));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pumpAndSettle();
}

Finder _row(String name) => find.byKey(ValueKey('explore-city-$name'));

void main() {
  testWidgets('danh mục đủ, mỗi dòng có tên và Việt Nam; dòng đang xem đọc là đang chọn', (tester) async {
    final semantics = tester.ensureSemantics();
    final rig = _Rig();
    await rig.open(tester);

    expect(find.text('Đổi thành phố'), findsOneWidget);
    expect(find.text('Điểm đến gợi ý'), findsOneWidget);
    expect(find.text('Việt Nam'), findsNWidgets(3));
    expect(find.text('Tìm gần đây'), findsNothing);
    SemanticsData data(String id) => tester.getSemantics(_row(id)).getSemanticsData();
    expect(data('d1').value, 'đang chọn');
    expect(data('d2').value, isEmpty);
    expect(tester.getSize(_row('d2')).height, greaterThanOrEqualTo(48));
    semantics.dispose();
  });

  testWidgets('chạm một nơi thì đóng tấm và trả nơi đó', (tester) async {
    final rig = _Rig();
    await rig.open(tester);
    await tester.tap(_row('d2'));
    await tester.pumpAndSettle();
    expect(rig.closed, isTrue);
    expect(rig.chosen?.id, 'd2');
    expect(find.text('Đổi thành phố'), findsNothing);
  });

  testWidgets('TC-T134-5: tìm không phân biệt dấu, hoa thường; không thấy thì ghi số điểm đến đang có', (tester) async {
    final rig = _Rig();
    await rig.open(tester, recents: [_daLat]);

    for (final query in ['da nang', 'DA NANG', ' Đà Nẵng ']) {
      await _type(tester, query);
      expect(_row('d1'), findsOneWidget, reason: query);
      expect(_row('d3'), findsNothing, reason: query);
      expect(find.text('Tìm gần đây'), findsNothing);
    }

    await _type(tester, ' Tokyo ');
    expect(find.text('Chưa có “Tokyo”. Ứng dụng đang có 3 điểm đến trong nước.'), findsOneWidget);

    await _type(tester, 'x' * 60);
    expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, hasLength(40));
  });

  testWidgets('TC-T134-6: chọn được nơi tìm gần đây; Xoá hết thì ẩn cả khối', (tester) async {
    final rig = _Rig();
    await rig.open(tester, recents: [_daLat, _hoiAn]);
    expect(find.text('Tìm gần đây'), findsOneWidget);

    await tester.tap(find.text('Xoá hết'));
    await tester.pumpAndSettle();
    expect(find.text('Tìm gần đây'), findsNothing);
    expect(find.text('Xoá hết'), findsNothing);
    expect(rig.container.read(recentCitiesProvider), isEmpty);
    expect(rig.closed, isFalse);
  });

  testWidgets('Tìm gần đây không gồm nơi đang xem và nơi danh mục không còn', (tester) async {
    final rig = _Rig();
    await rig.open(tester, recents: [_daNang, const Destination(id: 'cu', name: 'Nơi cũ', province: '')]);
    expect(find.text('Tìm gần đây'), findsNothing);
    expect(find.text('Nơi cũ'), findsNothing);
  });

  testWidgets('TC-T134-12: đang tải, mất mạng, lỗi, Thử lại', (tester) async {
    final rig = _Rig();
    final gate = rig.catalog.gate = Completer<void>();
    rig.catalog.reply = const Err(OfflineFailure());
    await rig.open(tester, settle: false);
    expect(find.byType(Skeleton), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text(_offline), findsOneWidget);

    rig.catalog.reply = const Err(ServerFailure());
    await tester.ensureVisible(find.text('Thử lại'));
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text(_error), findsOneWidget);

    rig.catalog.reply = const Ok([_daNang, _hoiAn]);
    await tester.ensureVisible(find.text('Thử lại'));
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(_row('d2'), findsOneWidget);
  });

  testWidgets('TC-T134-13: chữ 130%, rộng 360, bàn phím mở: không tràn, thấy kết quả', (tester) async {
    final rig = _Rig();
    await rig.open(tester, textScale: 1.3, recents: [_daLat, _hoiAn]);
    const keyboard = 300.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: keyboard * 3);
    addTearDown(tester.view.resetViewInsets);
    await _type(tester, 'da lat');

    expect(tester.takeException(), isNull);
    final visibleBottom = tester.view.physicalSize.height / 3 - keyboard;
    expect(tester.getRect(_row('d3')).bottom, lessThanOrEqualTo(visibleBottom));
    expect(tester.getRect(find.byType(TextField)).top, greaterThanOrEqualTo(0));

    await _type(tester, 'Tokyo');
    expect(tester.getRect(find.textContaining('Chưa có “Tokyo”')).bottom, lessThanOrEqualTo(visibleBottom));
    expect(tester.takeException(), isNull);
  });
}
