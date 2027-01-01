// TASK-083 · TC-06 → TC-17, TC-19: dòng "Thứ tự điểm đến" ở RD-31 và màn Thứ tự (RD-31f, RD-31g).
// Repository thứ tự và danh mục là bản giả trong test/, không mạng. TC-18, TC-23 → TC-25 (lưu chuyến) nằm ở
// trip_info_create_remote_test.dart và trip_info_edit_remote_test.dart để dùng lại adapter đếm request.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/models/travel_profile.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/trip_create/domain/destination_order.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/destination_order_controller.dart';

import '../../support/fake_destination_order_repository.dart';

const _hn = Destination(id: 'id-hn', name: 'Hà Nội', province: '');
const _hcm = Destination(id: 'id-hcm', name: 'TP.HCM', province: '');
const _dn = Destination(id: 'id-dn', name: 'Đà Nẵng', province: '');
const _ha = Destination(id: 'id-ha', name: 'Hội An', province: '');
const _catalog = [_hn, _hcm, _dn, _ha];

// Chữ đúng theo page spec RD-31 và phiếu §4 (A1 Sang duyệt 24/12).
const _road = 'Thời gian di chuyển là ước tính theo đường bộ.';
const _plane = 'Thời gian di chuyển là ước tính theo máy bay.';
const _train = 'Thời gian di chuyển là ước tính theo tàu hoả.';
const _error = 'Đã có lỗi xảy ra. Vui lòng thử lại.';
const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
const _rowBusy = 'Di chuyển đang tính';
const _rowUnknown = 'Di chuyển chưa xác định';

class _Catalog implements DestinationCatalogRepository {
  _Catalog([this.handler]);
  FutureOr<Result<List<Destination>>> Function()? handler;
  int calls = 0;

  @override
  Future<Result<List<Destination>>> fetchAll() async {
    calls++;
    return await (handler?.call() ?? const Ok(_catalog));
  }
}

TripDraft _draft(List<Destination> places) => TripDraft(destinations: places);

Future<void> _pump(
  WidgetTester tester,
  Widget home,
  FakeDestinationOrderRepository order, {
  _Catalog? catalog,
  AppState? state,
  Size size = const Size(800, 800),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final List<Override> overrides = [
    destinationOrderRepositoryProvider.overrideWithValue(order),
    destinationCatalogRepositoryProvider.overrideWithValue(catalog ?? _Catalog()),
  ];
  await tester.pumpWidget(
    appRoot(
      overrides,
      child: AppScope(
        state: state ?? AppState(),
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: home,
        ),
      ),
    ),
  );
  await _frames(tester);
}

/// Vài khung hình thay cho `pumpAndSettle`: vòng chờ lặp mãi nên không bao giờ "yên".
Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().length == 1) await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder, warnIfMissed: false);
  await _frames(tester);
}

Future<void> _openOrder(WidgetTester tester) => _tap(tester, find.text(L10n.destinationOrder));
Future<void> _aiTab(WidgetTester tester) => _tap(tester, find.text(L10n.orderAi));
Future<void> _currentTab(WidgetTester tester) => _tap(tester, find.text(L10n.orderCurrent));
Future<void> _use(WidgetTester tester) => _tap(tester, find.widgetWithText(AppButton, L10n.orderUse));
Future<void> _moveFirstDown(WidgetTester tester) => _tap(tester, find.byIcon(Icons.keyboard_arrow_down).first);

AppButton _useButton(WidgetTester tester) => tester.widget<AppButton>(find.widgetWithText(AppButton, L10n.orderUse));

TextButton _retryButton(WidgetTester tester) => tester.widget<TextButton>(find.widgetWithText(TextButton, L10n.retry));

Finder _inSheet(Finder matching) => find.descendant(of: find.byType(BottomSheet), matching: matching);

/// Chạm một phương tiện trong nhóm "Đi giữa các thành phố" của tấm "Phương tiện" rồi "Xong".
Future<void> _chooseFar(WidgetTester tester, String name) async {
  await _tap(tester, find.text(L10n.transport));
  await _tap(tester, _inSheet(find.text(name)).first);
  await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
}

/// Tên [names] xuất hiện từ trên xuống (màn Thứ tự) theo đúng thứ tự đưa vào.
void _expectColumn(WidgetTester tester, List<String> names) {
  final ys = [for (final n in names) tester.getTopLeft(find.text(n)).dy];
  expect(ys, [...ys]..sort(), reason: 'thứ tự mong đợi: $names');
}

/// Tên [names] xuất hiện từ trái sang (dải thẻ ở RD-31) theo đúng thứ tự đưa vào.
void _expectRail(WidgetTester tester, List<String> names) {
  final xs = [for (final n in names) tester.getTopLeft(find.text(n)).dx];
  expect(xs, [...xs]..sort(), reason: 'thứ tự mong đợi: $names');
}

/// Màn gốc đẩy màn Thứ tự và giữ lại danh sách nó trả về.
Widget _opener(List<Destination> initial, void Function(List<Destination>?) onResult) => Builder(
  builder: (context) => Scaffold(
    body: TextButton(
      onPressed: () async => onResult(
        await Navigator.of(context).push<List<Destination>>(
          MaterialPageRoute(builder: (_) => DestinationOrderScreen(initial: initial)),
        ),
      ),
      child: const Text('Mở'),
    ),
  ),
);

/// Hà Nội, TP.HCM, Đà Nẵng: đề xuất Hà Nội → Đà Nẵng → TP.HCM, 300 và 215 phút (mẫu contract §2.2).
FakeDestinationOrderRepository _threeCities() => FakeDestinationOrderRepository(
  (ids, _) => ids.join(',') == 'id-hn,id-hcm,id-dn'
      ? suggested(['id-hn', 'id-dn', 'id-hcm'], input: 300, best: 215, inputLegs: [175, 125], bestLegs: [90, 125])
      : suggested(ids, input: 215),
);

/// Chữ thời gian giữa các nơi trong danh sách, từ trên xuống.
List<String> _legTexts(WidgetTester tester) => [
  for (final e in find
      .descendant(of: find.byType(ListView), matching: find.textContaining(RegExp(r'\d+ (giờ|phút)|chưa xác định')))
      .evaluate())
    (e.widget as Text).data!,
];

void main() {
  testWidgets('TC-06 · 1 nơi: không có dòng, không gọi; thêm nơi 2 gọi 1 lần; bỏ còn 1 thì mất dòng', (tester) async {
    final order = FakeDestinationOrderRepository();
    await _pump(tester, TripInfoScreen(initialDraft: _draft([_hn])), order);

    expect(find.text(L10n.destinationOrder), findsNothing);
    expect(order.calls, isEmpty);

    await _tap(tester, find.byIcon(Icons.add).first);
    await _tap(tester, find.widgetWithText(ListTile, 'TP.HCM'));
    await _tap(tester, find.byType(AppButton).last);

    expect(find.text(L10n.destinationOrder), findsOneWidget);
    expect(find.text('Di chuyển 2 giờ'), findsOneWidget);
    expect(order.calls, hasLength(1));

    await _tap(tester, find.byIcon(Icons.add).first);
    await _tap(tester, find.widgetWithText(AppChip, 'TP.HCM'));
    await _tap(tester, find.byType(AppButton).last);

    expect(find.text(L10n.destinationOrder), findsNothing);
    expect(order.calls, hasLength(1));
  });

  testWidgets('TC-07 · chưa chọn phương tiện, hồ sơ có Máy bay: gửi private_car, câu "đường bộ"', (tester) async {
    final order = FakeDestinationOrderRepository();
    final state = AppState()..saveProfile(TravelProfile(far: {0}));
    await _pump(tester, TripInfoScreen(initialDraft: _draft([_hn, _hcm])), order, state: state);

    expect(order.calls.single.transport, 'private_car');
    expect(order.calls.single.ids, ['id-hn', 'id-hcm']);

    await _openOrder(tester);
    expect(find.text(_road), findsOneWidget);
    // Màn Thứ tự dùng chung kết quả cùng khoá với RD-31.
    expect(order.calls, hasLength(1));
  });

  testWidgets('TC-08 · đổi Máy bay, Tàu hoả, Xe khách: mã gửi, câu ghi và dòng ở RD-31 đổi theo', (tester) async {
    const minutes = {'private_car': 720, 'plane': 120, 'train': 900, 'coach': 780};
    final order = FakeDestinationOrderRepository((ids, t) => suggested(ids, input: minutes[t]!));
    await _pump(tester, TripInfoScreen(initialDraft: _draft([_hn, _hcm])), order);
    expect(find.text('Di chuyển 12 giờ'), findsOneWidget);

    for (final (name, code, row, sentence) in const [
      ('Máy bay', 'plane', 'Di chuyển 2 giờ', _plane),
      ('Tàu hoả', 'train', 'Di chuyển 15 giờ', _train),
      ('Xe khách', 'coach', 'Di chuyển 13 giờ', _road),
    ]) {
      await _chooseFar(tester, name);
      expect(order.calls.last.transport, code);
      expect(find.text(row), findsOneWidget);
      await _openOrder(tester);
      expect(find.text(sentence), findsOneWidget);
      await tester.pageBack();
      await _frames(tester);
    }
    expect(order.calls, hasLength(4));
  });

  testWidgets('TC-09 · đề xuất khác: hai tổng, áp ở tab AI đổi đúng thứ tự nháp, không tạo lượt AI', (tester) async {
    final order = _threeCities();
    final catalog = _Catalog();
    await _pump(tester, TripInfoScreen(initialDraft: _draft([_hn, _hcm, _dn])), order, catalog: catalog);
    expect(find.text('Di chuyển 5 giờ'), findsOneWidget);

    await _openOrder(tester);
    expect(find.text('5 giờ'), findsOneWidget);
    expect(find.text('3 giờ 30 phút'), findsOneWidget);
    expect(_useButton(tester).onPressed, isNull);

    await _aiTab(tester);
    _expectColumn(tester, ['Hà Nội', 'Đà Nẵng', 'TP.HCM']);
    await _use(tester);

    _expectRail(tester, ['Hà Nội', 'Đà Nẵng', 'TP.HCM']);
    expect(find.byType(PlanningScreen), findsNothing);
    // Nơi giữ `id` nên gọi theo thứ tự mới mà không phải tra danh mục.
    expect(order.calls.last.ids, ['id-hn', 'id-dn', 'id-hcm']);
    expect(catalog.calls, 0);
  });

  testWidgets('TC-09 · thứ tự trả về giữ nguyên đối tượng Destination đang có', (tester) async {
    final places = [_hn, _hcm, _dn];
    List<Destination>? result;
    await _pump(tester, _opener(places, (r) => result = r), _threeCities());
    await _tap(tester, find.text('Mở'));
    await _aiTab(tester);
    await _use(tester);

    expect(identical(result![0], _hn), isTrue);
    expect(identical(result![1], _dn), isTrue);
    expect(identical(result![2], _hcm), isTrue);
  });

  testWidgets('TC-10 · đề xuất trùng thứ tự đang có: báo đã là đề xuất, nút dùng mờ', (tester) async {
    await _pump(tester, const DestinationOrderScreen(initial: [_hn, _hcm]), FakeDestinationOrderRepository());

    await _aiTab(tester);

    expect(find.text(L10n.orderSame), findsOneWidget);
    expect(_useButton(tester).onPressed, isNull);
  });

  testWidgets('màn dựng với 1 nơi: không gọi, hai tab "chưa xác định", tab AI báo đã là đề xuất', (tester) async {
    final order = FakeDestinationOrderRepository();
    await _pump(tester, const DestinationOrderScreen(initial: [_hn]), order);

    expect(order.calls, isEmpty);
    expect(find.text(L10n.notDetermined), findsNWidgets(2));
    await _aiTab(tester);
    expect(find.text(L10n.orderSame), findsOneWidget);
    expect(_useButton(tester).onPressed, isNull);
    expect(find.textContaining('ước tính'), findsNothing);
  });

  testWidgets('TC-11 · plane trả insufficient_data: "chưa xác định", không câu ước tính, đúng 1 lần gọi', (tester) async {
    final order = FakeDestinationOrderRepository((_, _) => insufficient());
    await _pump(tester, const DestinationOrderScreen(initial: [_hn, _hcm], intercityTransport: 'plane'), order);

    expect(find.text(L10n.notDetermined), findsNWidgets(2));
    expect(find.textContaining('ước tính'), findsNothing);
    await _aiTab(tester);
    expect(find.text(L10n.orderNoData), findsOneWidget);
    expect(find.text(L10n.orderNoDataHint), findsOneWidget);
    expect(_useButton(tester).onPressed, isNull);
    expect(order.calls, hasLength(1));
    expect(order.calls.single.transport, 'plane');
  });

  testWidgets('TC-12 · đang tải: "đang tính" ở cả hai màn, vẫn tự xếp được, tab AI có vòng chờ', (tester) async {
    final pending = Completer<Result<DestinationOrder>>();
    final order = FakeDestinationOrderRepository((_, _) => pending.future);
    await _pump(tester, TripInfoScreen(initialDraft: _draft([_hn, _hcm])), order);
    expect(find.text(_rowBusy), findsOneWidget);

    await _openOrder(tester);
    expect(find.text(L10n.orderCalculating), findsNWidgets(2));
    expect(find.byTooltip('Đưa Hà Nội xuống'), findsOneWidget);
    expect(find.textContaining('ước tính'), findsNothing);

    await _aiTab(tester);
    final spinner = tester.widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator));
    expect(spinner.semanticsLabel, L10n.orderCalculating);
    expect(_useButton(tester).onPressed, isNull);

    // Đang chờ vẫn tự xếp và dùng được.
    await _currentTab(tester);
    await _moveFirstDown(tester);
    expect(_useButton(tester).onPressed, isNotNull);
  });

  testWidgets('TC-12 · chưa đủ dữ liệu: dòng "chưa xác định" ở RD-31', (tester) async {
    final order = FakeDestinationOrderRepository((_, _) => insufficient());
    await _pump(tester, TripInfoScreen(initialDraft: _draft([_hn, _hcm])), order);

    expect(find.text(_rowUnknown), findsOneWidget);
  });

  for (final (name, failure, message) in const [
    ('lỗi máy chủ', ServerFailure(messageVi: 'Nội bộ.'), _error),
    ('lỗi nghiệp vụ 422', ApiFailure(code: 'ROUTING_QUERY_INVALID', messageVi: 'Câu máy chủ.'), _error),
    ('quá giờ', NetworkFailure(), _error),
    ('mất mạng', OfflineFailure(), _offline),
  ]) {
    testWidgets('TC-12 · $name: dòng "chưa xác định", banner + "Thử lại" ở cả hai tab, không danh sách AI', (tester) async {
      final order = FakeDestinationOrderRepository((_, _) => Err(failure));
      await _pump(tester, TripInfoScreen(initialDraft: _draft([_hn, _hcm])), order);
      expect(find.text(_rowUnknown), findsOneWidget);

      await _openOrder(tester);
      expect(find.text(message), findsOneWidget);
      expect(_retryButton(tester).onPressed, isNotNull);
      expect(find.text(L10n.notDetermined), findsNWidgets(2));
      expect(find.textContaining('máy chủ'), findsNothing);
      expect(find.byTooltip('Đưa Hà Nội xuống'), findsOneWidget);

      await _aiTab(tester);
      expect(find.text(message), findsOneWidget);
      expect(find.text('Hà Nội'), findsNothing);
      expect(find.text(L10n.orderNoData), findsNothing);
      expect(_useButton(tester).onPressed, isNull);
      // Không tự thử lại: mỗi khoá đúng một lần gọi.
      expect(order.calls, hasLength(1));
    });
  }

  testWidgets('TC-13 · lỗi: đổi tay rồi "Dùng thứ tự này" trả thứ tự tay', (tester) async {
    final order = FakeDestinationOrderRepository((_, _) => const Err(ServerFailure()));
    await _pump(tester, TripInfoScreen(initialDraft: _draft([_hn, _hcm])), order);
    await _openOrder(tester);

    await _moveFirstDown(tester);
    await _use(tester);

    _expectRail(tester, ['TP.HCM', 'Hà Nội']);
  });

  testWidgets('TC-13 · "Thử lại": chờ thì hai tab "đang tính", nút mờ, chạm nữa không gọi; thành công thì hiện tổng', (tester) async {
    final pending = Completer<Result<DestinationOrder>>();
    final order = FakeDestinationOrderRepository((_, _) => const Err(OfflineFailure()));
    await _pump(tester, TripInfoScreen(initialDraft: _draft([_hn, _hcm])), order);
    await _openOrder(tester);
    order.handler = (_, _) => pending.future;

    // Hai lần chạm không chờ khung hình: lần thứ hai không được gọi thêm.
    await tester.tap(find.text(L10n.retry));
    await tester.tap(find.text(L10n.retry));
    await _frames(tester);

    expect(order.calls, hasLength(2));
    expect(find.text(L10n.orderCalculating), findsNWidgets(2));
    expect(find.text(_offline), findsOneWidget);
    expect(_retryButton(tester).onPressed, isNull);
    await _tap(tester, find.text(L10n.retry));
    expect(order.calls, hasLength(2));

    pending.complete(suggested(['id-hn', 'id-hcm'], input: 300));
    await _frames(tester);

    expect(find.text(_offline), findsNothing);
    expect(find.text('5 giờ'), findsNWidgets(2));
    expect(order.calls, hasLength(2));
  });

  testWidgets('TC-13 · "Thử lại" lại lỗi thì nút sáng lại', (tester) async {
    final order = FakeDestinationOrderRepository((_, _) => const Err(ServerFailure()));
    await _pump(tester, const DestinationOrderScreen(initial: [_hn, _hcm]), order);

    await _tap(tester, find.text(L10n.retry));

    expect(order.calls, hasLength(2));
    expect(_retryButton(tester).onPressed, isNotNull);
    expect(find.text(_error), findsOneWidget);
  });

  for (final lateFails in [false, true]) {
    final late = lateFails ? 'lỗi' : 'có số';
    testWidgets('TC-14 · đổi thứ tự A → B, B về trước, A về sau ($late): cả hai màn giữ kết quả B', (tester) async {
      final waits = <String, Completer<Result<DestinationOrder>>>{};
      final order = FakeDestinationOrderRepository((ids, _) => (waits[ids.join(',')] = Completer()).future);
      await _pump(tester, TripInfoScreen(initialDraft: _draft([_hn, _hcm])), order);
      await _openOrder(tester);
      await _moveFirstDown(tester);

      waits['id-hcm,id-hn']!.complete(suggested(['id-hcm', 'id-hn'], input: 120));
      await _frames(tester);
      waits['id-hn,id-hcm']!.complete(
        lateFails ? const Err(ServerFailure()) : suggested(['id-hn', 'id-hcm'], input: 600),
      );
      await _frames(tester);

      expect(find.text('2 giờ'), findsNWidgets(2));
      expect(find.text('10 giờ'), findsNothing);
      expect(find.text(_error), findsNothing);
      await _use(tester);
      expect(find.text('Di chuyển 2 giờ'), findsOneWidget);
      expect(order.calls, hasLength(2));
    });

    testWidgets('TC-14 · đổi phương tiện ở RD-31, lượt cũ về sau ($late): dòng giữ kết quả mới', (tester) async {
      final waits = <String, Completer<Result<DestinationOrder>>>{};
      final order = FakeDestinationOrderRepository((_, t) => (waits[t] = Completer()).future);
      await _pump(tester, TripInfoScreen(initialDraft: _draft([_hn, _hcm])), order);
      await _chooseFar(tester, 'Máy bay');

      waits['plane']!.complete(suggested(['id-hn', 'id-hcm'], input: 120));
      await _frames(tester);
      waits['private_car']!.complete(
        lateFails ? const Err(ServerFailure()) : suggested(['id-hn', 'id-hcm'], input: 600),
      );
      await _frames(tester);

      expect(find.text('Di chuyển 2 giờ'), findsOneWidget);
      expect(find.text('Di chuyển 10 giờ'), findsNothing);
    });
  }

  testWidgets('TC-15 · A đã có số, B đang chờ: "đang tính", không còn số của A', (tester) async {
    final pending = Completer<Result<DestinationOrder>>();
    final order = FakeDestinationOrderRepository(
      (ids, _) => ids.first == 'id-hn' ? suggested(ids, input: 300) : pending.future,
    );
    await _pump(tester, const DestinationOrderScreen(initial: [_hn, _hcm]), order);
    expect(find.text('5 giờ'), findsNWidgets(2));

    await _moveFirstDown(tester);

    expect(find.text(L10n.orderCalculating), findsNWidgets(2));
    expect(find.text('5 giờ'), findsNothing);
  });

  // Type B: Sang chốt 24/12 không ghi vì contract chưa có; route-api v0.3 đã có, Sang chốt 31/12 cho hiện.
  testWidgets('TC-16 · 3 nơi có đủ dữ liệu: 2 mũi tên, mỗi chặng ghi số phút của đúng tab', (tester) async {
    await _pump(tester, const DestinationOrderScreen(initial: [_hn, _hcm, _dn]), _threeCities());

    expect(find.byIcon(Icons.arrow_downward), findsNWidgets(2));
    expect(_legTexts(tester), ['3 giờ', '2 giờ']);
    await _aiTab(tester);
    expect(_legTexts(tester), ['1 giờ 30 phút', '2 giờ']);
  });

  testWidgets('chặng chưa có dữ liệu: đúng chặng đó "chưa xác định", chặng khác vẫn có số, tổng chưa xác định', (tester) async {
    final order = FakeDestinationOrderRepository((_, _) => insufficient(inputLegs: [175, null]));
    await _pump(tester, const DestinationOrderScreen(initial: [_hn, _hcm, _dn]), order);

    expect(_legTexts(tester), ['3 giờ', 'chưa xác định']);
    expect(find.text('chưa xác định'), findsNWidgets(3), reason: 'hai tổng và một chặng');
    expect(find.text(_road), findsOneWidget, reason: 'có số phút thì phải nói là ước tính');
  });

  testWidgets('đang tính, lỗi, phản hồi không có chặng: chỉ mũi tên, không giữ số của thứ tự cũ', (tester) async {
    final pending = Completer<Result<DestinationOrder>>();
    final order = FakeDestinationOrderRepository(
      (ids, _) => ids.first == 'id-hn' ? suggested(ids, input: 300, inputLegs: [175, 125]) : pending.future,
    );
    await _pump(tester, const DestinationOrderScreen(initial: [_hn, _hcm, _dn]), order);
    expect(_legTexts(tester), ['3 giờ', '2 giờ']);

    await _moveFirstDown(tester);
    expect(_legTexts(tester), isEmpty);
    expect(find.byIcon(Icons.arrow_downward), findsNWidgets(2));

    pending.complete(const Err(ServerFailure()));
    await _frames(tester);
    expect(_legTexts(tester), isEmpty);
    expect(find.byIcon(Icons.arrow_downward), findsNWidgets(2));
  });

  testWidgets('trình đọc màn hình: số phút kèm hai đầu chặng', (tester) async {
    await _pump(tester, const DestinationOrderScreen(initial: [_hn, _hcm, _dn]), _threeCities());
    expect(find.bySemanticsLabel(L10n.orderLeg('Hà Nội', 'TP.HCM', '3 giờ')), findsOneWidget);
  });

  group('TC-17 · nơi từ câu kể (chưa có id)', () {
    const story = [Destination(name: 'Hội An', province: 'Đà Nẵng'), Destination(name: 'Đà Nẵng', province: 'Đà Nẵng')];
    FakeDestinationOrderRepository swap() => FakeDestinationOrderRepository(
      (ids, _) => ids.first == 'id-ha' ? suggested(['id-dn', 'id-ha'], input: 120, best: 60) : suggested(ids, input: 60),
    );

    testWidgets('danh mục đang tải thì "đang tính", xong thì gọi bằng id danh mục; áp xong đổi đúng thứ tự', (tester) async {
      final pending = Completer<Result<List<Destination>>>();
      final order = swap();
      await _pump(tester, TripInfoScreen(initialDraft: _draft(story)), order, catalog: _Catalog(() => pending.future));
      expect(find.text(_rowBusy), findsOneWidget);
      expect(order.calls, isEmpty);

      pending.complete(const Ok(_catalog));
      await _frames(tester);
      expect(order.calls.single.ids, ['id-ha', 'id-dn']);
      expect(find.text('Di chuyển 2 giờ'), findsOneWidget);

      await _openOrder(tester);
      await _aiTab(tester);
      await _use(tester);
      _expectRail(tester, ['Đà Nẵng', 'Hội An']);
      expect(order.calls.last.ids, ['id-dn', 'id-ha']);
    });

    testWidgets('áp đề xuất chỉ đổi vị trí: id tra được không ghi vào nơi', (tester) async {
      List<Destination>? result;
      await _pump(tester, _opener(story, (r) => result = r), swap());
      await _tap(tester, find.text('Mở'));
      await _aiTab(tester);
      await _use(tester);

      expect([for (final d in result!) d.name], ['Đà Nẵng', 'Hội An']);
      expect([for (final d in result!) d.id], [null, null]);
      expect(identical(result![0], story[1]), isTrue);
    });

    testWidgets('tên không khớp danh mục: không gọi, "chưa xác định"', (tester) async {
      final order = FakeDestinationOrderRepository();
      const places = [Destination(name: 'Hồ Chí Minh', province: ''), Destination(name: 'Đà Nẵng', province: '')];
      await _pump(tester, TripInfoScreen(initialDraft: _draft(places)), order);

      expect(find.text(_rowUnknown), findsOneWidget);
      await _openOrder(tester);
      await _aiTab(tester);
      expect(find.text(L10n.orderNoData), findsOneWidget);
      expect(order.calls, isEmpty);
    });

    testWidgets('danh mục mất mạng: như lỗi; "Thử lại" tải lại cả danh mục rồi mới gọi', (tester) async {
      var fail = true;
      final catalog = _Catalog(() => fail ? const Err(OfflineFailure()) : const Ok(_catalog));
      final order = swap();
      await _pump(tester, TripInfoScreen(initialDraft: _draft(story)), order, catalog: catalog);
      expect(find.text(_rowUnknown), findsOneWidget);
      await _openOrder(tester);
      expect(find.text(_offline), findsOneWidget);
      expect(catalog.calls, 1);

      fail = false;
      await _tap(tester, find.text(L10n.retry));

      expect(catalog.calls, 2);
      expect(order.calls, hasLength(1));
      expect(find.text(_offline), findsNothing);
      expect(find.text('2 giờ'), findsOneWidget);
    });
  });

  testWidgets('TC-19 · 360dp, chữ 130%, tên dài, banner lỗi: không tràn, vùng chạm ≥48dp', (tester) async {
    const long = [
      Destination(id: 'a', name: 'Vườn quốc gia Phong Nha – Kẻ Bàng, Quảng Bình', province: ''),
      Destination(id: 'b', name: 'Khu bảo tồn thiên nhiên Pù Luông, Thanh Hoá', province: ''),
      Destination(id: 'c', name: 'Cao nguyên đá Đồng Văn, Tuyên Quang', province: ''),
    ];
    final order = FakeDestinationOrderRepository((_, _) => const Err(OfflineFailure()));
    await _pump(tester, const DestinationOrderScreen(initial: long), order, size: const Size(360, 720), textScale: 1.3);
    expect(tester.takeException(), isNull);

    for (final finder in [
      find.widgetWithText(TextButton, L10n.retry),
      find.ancestor(of: find.text(L10n.orderCurrent), matching: find.byType(InkWell)).first,
      find.ancestor(of: find.text(L10n.orderAi), matching: find.byType(InkWell)).first,
      find.widgetWithIcon(IconButton, Icons.keyboard_arrow_down).first,
      find.widgetWithIcon(IconButton, Icons.keyboard_arrow_up).last,
    ]) {
      final size = tester.getSize(finder);
      expect(size.height, greaterThanOrEqualTo(48), reason: '$finder');
      expect(size.width, greaterThanOrEqualTo(48), reason: '$finder');
    }
    await _aiTab(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TC-19 · RD-31 360dp, chữ 130%: dòng thứ tự không tràn', (tester) async {
    await _pump(
      tester,
      TripInfoScreen(initialDraft: _draft([_hn, _hcm])),
      FakeDestinationOrderRepository((ids, _) => suggested(ids, input: 1245)),
      size: const Size(360, 720),
      textScale: 1.3,
    );

    expect(find.text('Di chuyển 20 giờ 45 phút'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
