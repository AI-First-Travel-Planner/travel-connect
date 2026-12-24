// TASK-020 · TC-08 → TC-12, TC-16: màn Chọn điểm đến (RD-31c) đọc danh mục từ `GET /trip/destinations`.
// Repository thật, dựng trên `ApiClient` với adapter giả (giống `trips_screen_remote_test.dart`).

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/shared/destinations/data/destination_api.dart';
import 'package:travel_connect/core/shared/destinations/data/remote_destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/core/widgets/state_view.dart' show stateViewSkeletonDelay;
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/destination_order_controller.dart';

import '../../support/fake_destination_order_repository.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final FutureOr<ResponseBody> Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

const _daNang = '01900000-0000-7000-8000-000000000002';
const _hoiAn = '01900000-0000-7000-8000-000000000003';

/// Sáu điểm đến đúng ví dụ ở contract §2.1.
const _six = [
  {'id': '01900000-0000-7000-8000-000000000001', 'code': 'ha_noi', 'name': 'Hà Nội', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': _daNang, 'code': 'da_nang', 'name': 'Đà Nẵng', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': _hoiAn, 'code': 'hoi_an', 'name': 'Hội An', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': '01900000-0000-7000-8000-000000000004', 'code': 'da_lat', 'name': 'Đà Lạt', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': '01900000-0000-7000-8000-000000000005', 'code': 'tp_hcm', 'name': 'TP.HCM', 'timezone': 'Asia/Ho_Chi_Minh'},
  {'id': '01900000-0000-7000-8000-000000000006', 'code': 'vung_tau', 'name': 'Vũng Tàu', 'timezone': 'Asia/Ho_Chi_Minh'},
];

Map<String, dynamic> _page(List<Map<String, dynamic>> rows) => {
  'success': true,
  'data': rows,
  'pagination': {'limit': 50, 'offset': 0, 'total': rows.length},
};

Future<_Adapter> _pump(WidgetTester tester, Widget home, FutureOr<ResponseBody> Function(RequestOptions) handler) async {
  tester.view.physicalSize = const Size(2400, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final adapter = _Adapter(handler);
  final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
  addTearDown(client.close);
  // Dựng đúng lớp mà `remoteOverrides` gắn (TC-13 kiểm riêng phần nối).
  final List<Override> overrides = [
    destinationCatalogRepositoryProvider.overrideWith(
      (ref) => RemoteDestinationCatalogRepository(api: DestinationApi(client)),
    ),
    // TASK-083: máy chủ chưa đủ dữ liệu thứ tự; repository giả để adapter chỉ đếm request danh mục.
    destinationOrderRepositoryProvider.overrideWithValue(FakeDestinationOrderRepository((_, _) => insufficient())),
  ];
  await tester.pumpWidget(
    appRoot(
      overrides,
      child: AppScope(
        state: AppState(),
        child: MaterialApp(theme: AppTheme.light(), home: home),
      ),
    ),
  );
  return adapter;
}

/// Nút "Mở" đẩy màn Chọn điểm đến và giữ kết quả trả về.
class _Opener extends StatelessWidget {
  const _Opener({required this.initial, required this.onResult});
  final List<Destination> initial;
  final void Function(List<Destination>?) onResult;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: AppButton(
        label: 'Mở',
        onPressed: () async => onResult(
          await Navigator.of(context).push<List<Destination>>(
            MaterialPageRoute(builder: (_) => WhereScreen(initial: initial)),
          ),
        ),
      ),
    ),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

Finder _place(String name) => find.widgetWithText(ListTile, name);

void main() {
  group('TC-08 · bốn trạng thái', () {
    // Type B (Sang chốt 22/12): trạng thái tải chung của AsyncStateView là 300 ms trống rồi Skeleton (MASTER §6).
    testWidgets('đang tải: khung xương thay danh sách, chưa có nơi nào, dải chip vẫn hiện', (tester) async {
      final pending = Completer<ResponseBody>();
      await _pump(
        tester,
        const WhereScreen(initial: [Destination(name: 'Huế', province: 'Huế')]),
        (_) => pending.future,
      );
      await tester.pump();
      await tester.pump(stateViewSkeletonDelay);

      expect(find.byType(Skeleton), findsOneWidget);
      expect(_place('Đà Nẵng'), findsNothing);
      expect(find.widgetWithText(AppChip, 'Huế'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);

      pending.complete(_json(_page(_six)));
      await tester.pumpAndSettle();
      expect(_place('Đà Nẵng'), findsOneWidget);
    });

    testWidgets('rỗng: total 0 báo "Chưa tìm thấy nơi này"', (tester) async {
      await _pump(tester, const WhereScreen(initial: []), (_) => _json(_page(const [])));
      await tester.pumpAndSettle();

      expect(find.text(L10n.noPlace), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
    });

    testWidgets('lỗi 500: báo lỗi, "Thử lại" gọi lại GET rồi hiện danh sách', (tester) async {
      var calls = 0;
      final adapter = await _pump(
        tester,
        const WhereScreen(initial: []),
        (_) => calls++ == 0 ? _json({'success': false}, status: 500) : _json(_page(_six)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);
      await _tap(tester, find.text('Thử lại'));

      expect(adapter.requests, hasLength(2));
      expect(_place('Vũng Tàu'), findsOneWidget);
    });

    testWidgets('mất mạng: báo mất mạng, "Thử lại" gọi lại GET', (tester) async {
      var calls = 0;
      final adapter = await _pump(
        tester,
        const WhereScreen(initial: []),
        (_) => calls++ == 0 ? throw const SocketException('mất mạng') : _json(_page(_six)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
      await _tap(tester, find.text('Thử lại'));

      expect(adapter.requests, hasLength(2));
      expect(_place('Hà Nội'), findsOneWidget);
    });
  });

  testWidgets('AC-1 · chỉ liệt kê nơi máy chủ trả về, đúng thứ tự', (tester) async {
    await _pump(tester, const WhereScreen(initial: []), (_) => _json(_page(_six)));
    await tester.pumpAndSettle();

    final names = tester.widgetList<ListTile>(find.byType(ListTile)).map((t) => (t.title! as Text).data).toList();
    expect(names, ['Hà Nội', 'Đà Nẵng', 'Hội An', 'Đà Lạt', 'TP.HCM', 'Vũng Tàu']);
    expect(_place('Huế'), findsNothing);
  });

  testWidgets('AC-6 · tìm không dấu trên danh mục máy chủ: "tp hcm" ra TP.HCM', (tester) async {
    await _pump(tester, const WhereScreen(initial: []), (_) => _json(_page(_six)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'tp hcm');
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsOneWidget);
    expect(_place('TP.HCM'), findsOneWidget);
  });

  testWidgets('TC-09 · chọn Đà Nẵng rồi Hội An, "Chọn 2 nơi" trả đúng thứ tự, mỗi nơi có id', (tester) async {
    List<Destination>? result;
    await _pump(tester, _Opener(initial: const [], onResult: (r) => result = r), (_) => _json(_page(_six)));
    await _tap(tester, find.text('Mở'));

    await _tap(tester, _place('Đà Nẵng'));
    await _tap(tester, _place('Hội An'));
    await _tap(tester, find.widgetWithText(AppButton, 'Chọn 2 nơi'));

    expect(result?.map((d) => d.name).toList(), ['Đà Nẵng', 'Hội An']);
    expect(result?.map((d) => d.id).toList(), [_daNang, _hoiAn]);
  });

  testWidgets('TC-10 · dòng nơi không có dòng phụ tỉnh thành, không có "Việt Nam" bịa', (tester) async {
    await _pump(tester, const WhereScreen(initial: []), (_) => _json(_page(_six)));
    await tester.pumpAndSettle();

    for (final tile in tester.widgetList<ListTile>(find.byType(ListTile))) {
      expect(tile.subtitle, isNull);
    }
    expect(find.text('Việt Nam'), findsNothing);
  });

  testWidgets('TC-11 · nơi không id trong nháp ("Huế" từ câu kể) hiện ở dải chip, bỏ chọn được', (tester) async {
    List<Destination>? result;
    await _pump(
      tester,
      _Opener(
        initial: const [Destination(name: 'Huế', province: 'Huế'), Destination(id: _daNang, name: 'Đà Nẵng', province: '')],
        onResult: (r) => result = r,
      ),
      (_) => _json(_page(_six)),
    );
    await _tap(tester, find.text('Mở'));

    expect(find.widgetWithText(AppChip, 'Huế'), findsOneWidget);
    expect(_place('Huế'), findsNothing);

    await _tap(tester, find.widgetWithText(AppChip, 'Huế'));
    expect(find.widgetWithText(AppChip, 'Huế'), findsNothing);

    await _tap(tester, find.widgetWithText(AppButton, L10n.done));
    expect(result?.map((d) => d.name).toList(), ['Đà Nẵng']);
  });

  testWidgets('TC-12 · Thông tin chuyến: 2 nơi từ máy chủ ghi "Di chuyển chưa xác định"', (tester) async {
    await _pump(tester, const TripInfoScreen(), (_) => _json(_page(_six)));
    await tester.pumpAndSettle();

    await _tap(tester, find.byIcon(Icons.add).first);
    await _tap(tester, _place('Đà Nẵng'));
    await _tap(tester, _place('Hội An'));
    await _tap(tester, find.widgetWithText(AppButton, 'Chọn 2 nơi'));

    expect(find.text('Di chuyển chưa xác định'), findsOneWidget);
  });

  testWidgets('TC-16 · đã chọn 5 nơi từ máy chủ, chạm nơi thứ 6 báo tối đa và vẫn 5 nơi', (tester) async {
    await _pump(tester, const WhereScreen(initial: []), (_) => _json(_page(_six)));
    await tester.pumpAndSettle();

    for (final name in ['Hà Nội', 'Đà Nẵng', 'Hội An', 'Đà Lạt', 'TP.HCM']) {
      await _tap(tester, _place(name));
    }
    await _tap(tester, _place('Vũng Tàu'));

    expect(find.text('Chọn tối đa 5 điểm đến.'), findsOneWidget);
    expect(find.byType(AppChip), findsNWidgets(5));
    expect(find.widgetWithText(AppChip, 'Vũng Tàu'), findsNothing);
  });
}
