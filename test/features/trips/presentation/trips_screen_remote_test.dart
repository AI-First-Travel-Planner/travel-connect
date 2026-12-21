// TASK-019 · TC-09, TC-10, TC-11: màn RD-11 đọc và xoá chuyến qua staging (adapter giả, không mạng).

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
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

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

  Iterable<String> get calls => requests.map((r) => '${r.method} ${r.path.replaceFirst('/api/app/v1/trip', '')}');
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

Map<String, dynamic> _trip(
  String id, {
  String? start,
  String? end,
  bool hasItinerary = true,
  Map<String, dynamic>? planning,
}) => {
  'id': id,
  'destinations': [
    {'destinationId': '01900000-0000-7000-8000-000000000002', 'name': 'Đà Nẵng', 'order': 1},
    {'destinationId': '01900000-0000-7000-8000-000000000003', 'name': 'Hội An', 'order': 2},
  ],
  'startDate': start ?? _day(-1),
  'endDate': end ?? _day(4),
  'calendarDays': 6,
  'budgetVnd': 10000000,
  'hasItinerary': hasItinerary,
  'itineraryMismatch': false,
  'planning': planning,
  'updatedAt': '2026-12-19T08:00:00Z',
};

Map<String, dynamic> _page(List<Map<String, dynamic>> rows) => {
  'success': true,
  'data': rows,
  'pagination': {'limit': 50, 'offset': 0, 'total': rows.length},
};

const _a = '01900000-0000-7000-8000-0000000b0001';

/// Ngày `YYYY-MM-DD` cách hôm nay (giờ Việt Nam) [offset] ngày; repository thật dùng `vietnamTime()`.
String _day(int offset) => vietnamTime().add(Duration(days: offset)).toIso8601String().substring(0, 10);

Future<_Adapter> _pump(WidgetTester tester, FutureOr<ResponseBody> Function(RequestOptions) handler) async {
  tester.view.physicalSize = const Size(2400, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final adapter = _Adapter(handler);
  final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
  addTearDown(client.close);
  // Màn chỉ cần repository chuyến đi; dựng đúng lớp mà `remoteOverrides` gắn (TC-12 kiểm riêng phần nối).
  final List<Override> overrides = [
    tripManageRepositoryProvider.overrideWith((ref, _) => RemoteTripManageRepository(api: TripManageApi(client))),
  ];
  await tester.pumpWidget(
    appRoot(
      overrides,
      child: AppScope(
        state: AppState(),
        child: MaterialApp(theme: AppTheme.light(), home: const TripsScreen()),
      ),
    ),
  );
  return adapter;
}

void main() {
  group('TC-09 · bốn trạng thái', () {
    testWidgets('đang tải: chưa có nội dung nào của trạng thái khác', (tester) async {
      final pending = Completer<ResponseBody>();
      await _pump(tester, (_) => pending.future);
      await tester.pump();

      expect(find.text('Bạn chưa có chuyến đi nào'), findsNothing);
      expect(find.text('Thử lại'), findsNothing);
      pending.complete(_json(_page(const [])));
      await tester.pumpAndSettle();
    });

    testWidgets('rỗng: total 0 hiện màn RD-11b', (tester) async {
      await _pump(tester, (_) => _json(_page(const [])));
      await tester.pumpAndSettle();

      expect(find.text('Bạn chưa có chuyến đi nào'), findsOneWidget);
    });

    testWidgets('lỗi 500: có Thử lại và bấm là gọi lại GET', (tester) async {
      var fail = true;
      final adapter = await _pump(
        tester,
        (_) => fail
            ? _json({'success': false, 'error': {'code': 'COMMON_INTERNAL_ERROR', 'messageVi': 'Lỗi.'}}, status: 500)
            : _json(_page([_trip(_a)])),
      );
      await tester.pumpAndSettle();
      expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);

      fail = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(adapter.calls.where((c) => c == 'GET /trips'), hasLength(2));
      expect(find.text('Đà Nẵng, Hội An'), findsOneWidget);
    });

    testWidgets('mất mạng: câu mất mạng và Thử lại', (tester) async {
      await _pump(tester, (_) => throw const SocketException('mất mạng'));
      await tester.pumpAndSettle();

      expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });
  });

  group('TC-10 · nhãn dữ liệu thiếu', () {
    testWidgets('thẻ Đang đi chưa biết việc kế tiếp thì ẩn dòng, không hiện "không còn hoạt động"', (tester) async {
      await _pump(tester, (_) => _json(_page([_trip(_a)])));
      await tester.pumpAndSettle();

      expect(find.text('Đang đi'), findsOneWidget);
      expect(find.text('Đà Nẵng, Hội An'), findsOneWidget);
      expect(find.text('Hôm nay không còn hoạt động'), findsNothing);
    });

    testWidgets('chưa biết số người thì ẩn ô, không hiện 0', (tester) async {
      await _pump(tester, (_) => _json(_page([_trip(_a, start: _day(30), end: _day(32), hasItinerary: false)])));
      await tester.pumpAndSettle();

      expect(find.text('Sắp đi'), findsOneWidget);
      expect(find.text('Người đi'), findsNothing);
      expect(find.text('Chưa có lịch trình'), findsOneWidget);
    });
  });

  group('TC-11 · xoá chuyến đang lập lịch', () {
    List<Map<String, dynamic>> rows() => [
      _trip(_a, planning: {'jobId': 'j1', 'jobStatus': 'running', 'optionsPending': false}),
    ];

    testWidgets('Xoá → hộp có cảnh báo → Xoá: GET chi tiết, rồi DELETE, rồi tải lại danh sách', (tester) async {
      var data = rows();
      final adapter = await _pump(tester, (o) {
        if (o.method == 'DELETE') {
          data = [];
          return _json({'success': true, 'data': {'id': _a, 'deletedAt': '2026-12-21T03:00:00Z'}});
        }
        if (o.path.endsWith('/$_a')) return _json({'success': true, 'data': data.single});
        return _json(_page(data));
      });
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xoá chuyến đi'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Lượt AI đang lên lịch trình sẽ bị dừng'), findsOneWidget);
      // Chưa xác nhận thì chưa có DELETE.
      expect(adapter.calls, ['GET /trips', 'GET /trips/$_a']);

      await tester.tap(find.text('Xoá'));
      await tester.pumpAndSettle();

      expect(adapter.calls, ['GET /trips', 'GET /trips/$_a', 'DELETE /trips/$_a', 'GET /trips']);
      expect(find.text('Đã xoá chuyến đi.'), findsOneWidget);
      expect(find.text('Bạn chưa có chuyến đi nào'), findsOneWidget);
    });

    testWidgets('bấm Huỷ thì không có DELETE', (tester) async {
      final data = rows();
      final adapter = await _pump(tester, (o) {
        if (o.path.endsWith('/$_a')) return _json({'success': true, 'data': data.single});
        return _json(_page(data));
      });
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xoá chuyến đi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Huỷ'));
      await tester.pumpAndSettle();

      expect(adapter.calls.any((c) => c.startsWith('DELETE')), isFalse);
      expect(find.text('Đà Nẵng, Hội An'), findsOneWidget);
    });

    testWidgets('xoá khi chuyến đã mất (404) coi như xong và tải lại', (tester) async {
      var data = rows();
      await _pump(tester, (o) {
        if (o.method == 'DELETE') {
          data = [];
          return _json({
            'success': false,
            'error': {'code': 'TRIP_NOT_FOUND', 'messageVi': 'Không tìm thấy chuyến đi.'},
          }, status: 404);
        }
        if (o.path.endsWith('/$_a')) return _json({'success': true, 'data': rows().single});
        return _json(_page(data));
      });
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xoá chuyến đi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xoá'));
      await tester.pumpAndSettle();

      expect(find.text('Bạn chưa có chuyến đi nào'), findsOneWidget);
    });
  });
}
