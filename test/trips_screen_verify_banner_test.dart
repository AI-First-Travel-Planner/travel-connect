// TASK-018 · TC-02: RD-11 đặt dải nhắc xác minh theo AccountScope, danh sách vẫn đủ bốn trạng thái.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/account_scope.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart' show vietnamTime;
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import 'support/auth_mocks.dart';

const _banner = 'Email của bạn chưa được xác minh. Chưa xác minh thì không đặt lại mật khẩu được.';
const _resend = 'Gửi lại email';
const _empty = 'Bạn chưa có chuyến đi nào';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final FutureOr<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async =>
      handler(options);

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

String _day(int offset) => vietnamTime().add(Duration(days: offset)).toIso8601String().substring(0, 10);

Map<String, dynamic> _page(List<Map<String, dynamic>> rows) => {
      'success': true,
      'data': rows,
      'pagination': {'limit': 50, 'offset': 0, 'total': rows.length},
    };

Map<String, dynamic> _trip() => {
      'id': '01900000-0000-7000-8000-0000000b0001',
      'destinations': [
        {'destinationId': '01900000-0000-7000-8000-000000000002', 'name': 'Đà Nẵng', 'order': 1},
      ],
      'startDate': _day(10),
      'endDate': _day(12),
      'calendarDays': 3,
      'budgetVnd': 5000000,
      'hasItinerary': true,
      'itineraryMismatch': false,
      'planning': null,
      'updatedAt': '2026-12-19T08:00:00Z',
    };

Future<void> _pump(
  WidgetTester tester, {
  required AuthAccount? account,
  FutureOr<ResponseBody> Function(RequestOptions)? handler,
  void Function(BuildContext)? resend,
  bool busy = false,
}) async {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final client = ApiClient(
    baseUrl: 'https://api.test',
    tokens: StaticAccessTokenSource('id-token'),
    adapter: _Adapter(handler ?? (_) => _json(_page(const []))),
  );
  addTearDown(client.close);
  final List<Override> overrides = [
    tripManageRepositoryProvider.overrideWith((ref, _) => RemoteTripManageRepository(api: TripManageApi(client))),
  ];
  await tester.pumpWidget(
    appRoot(
      overrides,
      child: AppScope(
        state: AppState(),
        child: MaterialApp(
          theme: AppTheme.light(),
          home: AccountScope(account: account, busy: busy, resend: resend ?? (_) {}, child: const TripsScreen()),
        ),
      ),
    ),
  );
}

void main() {
  group('hiện khi chưa xác minh', () {
    testWidgets('nhánh rỗng RD-11b có dải nhắc phía trên', (tester) async {
      await _pump(tester, account: testAccount());
      await tester.pumpAndSettle();

      expect(find.text(_empty), findsOneWidget);
      expect(find.text(_banner), findsOneWidget);
      expect(find.text(_resend), findsOneWidget);
      expect(tester.getTopLeft(find.text(_banner)).dy, lessThan(tester.getTopLeft(find.text(_empty)).dy));
    });

    testWidgets('nhánh có chuyến cũng có dải nhắc', (tester) async {
      await _pump(tester, account: testAccount(), handler: (_) => _json(_page([_trip()])));
      await tester.pumpAndSettle();

      expect(find.text('Đà Nẵng'), findsWidgets);
      expect(find.text(_banner), findsOneWidget);
    });

    testWidgets('bấm Gửi lại email gọi resend của scope một lần', (tester) async {
      var calls = 0;
      await _pump(tester, account: testAccount(), resend: (_) => calls++);
      await tester.pumpAndSettle();

      await tester.tap(find.text(_resend));
      await tester.pump();

      expect(calls, 1);
    });
  });

  group('không hiện', () {
    final cases = <String, AuthAccount?>{
      'verified': testAccount(verification: EmailVerificationStatus.verified),
      'not_required': testAccount(verification: EmailVerificationStatus.notRequired),
      'unknown': testAccount(verification: EmailVerificationStatus.unknown),
      'chỉ Google': testAccount(methods: const [SignInMethod.google]),
      'email rỗng': testAccount(email: ''),
      'chưa có account': null,
    };
    for (final entry in cases.entries) {
      testWidgets(entry.key, (tester) async {
        await _pump(tester, account: entry.value);
        await tester.pumpAndSettle();

        expect(find.text(_empty), findsOneWidget);
        expect(find.text(_banner), findsNothing);
      });
    }
  });

  group('danh sách vẫn đủ bốn trạng thái khi có dải nhắc', () {
    testWidgets('đang tải', (tester) async {
      final pending = Completer<ResponseBody>();
      await _pump(tester, account: testAccount(), handler: (_) => pending.future);
      await tester.pump();

      expect(find.text(_banner), findsOneWidget);
      expect(find.text(_empty), findsNothing);
      expect(find.text('Thử lại'), findsNothing);
      pending.complete(_json(_page(const [])));
      await tester.pumpAndSettle();
    });

    testWidgets('lỗi có Thử lại', (tester) async {
      await _pump(
        tester,
        account: testAccount(),
        handler: (_) => _json({'success': false, 'error': {'code': 'COMMON_INTERNAL_ERROR', 'messageVi': 'Lỗi.'}}, status: 500),
      );
      await tester.pumpAndSettle();

      expect(find.text(_banner), findsOneWidget);
      expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('mất mạng', (tester) async {
      await _pump(tester, account: testAccount(), handler: (_) => throw const SocketException('mất mạng'));
      await tester.pumpAndSettle();

      expect(find.text(_banner), findsOneWidget);
      expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
    });
  });

  testWidgets('chữ 130% trên màn hẹp không tràn', (tester) async {
    await _pump(tester, account: testAccount(), handler: (_) => _json(_page([_trip()])));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(_banner), findsOneWidget);
  });
}
