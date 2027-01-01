// TASK-238: tab Kỷ niệm ở RD-63, ảnh từ bài check-in gắn chuyến.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/data/remote_trip_memory_repository.dart';
import 'package:travel_connect/features/itinerary/domain/trip_memory.dart';
import 'package:travel_connect/features/itinerary/presentation/memory_tab.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_trip_memory_repository.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

TripMemory _memory(String id, {required int day, String? checkInId, String? placeName}) => TripMemory(
  id: id,
  visitedOn: DateTime(2026, 12, day),
  author: const AuthorRef(accountId: 'u-1', displayName: 'Minh Anh'),
  checkInId: checkInId,
  placeName: placeName,
);

/// Đặt tab trong vùng cuộn như RD-63.
Widget _host(FakeTripMemoryRepository repository, {FakeCommunityNavigator? navigator}) => ProviderScope(
  retry: (_, _) => null,
  overrides: [
    tripMemoryRepositoryProvider.overrideWithValue(repository),
    communityNavigatorProvider.overrideWithValue(navigator ?? FakeCommunityNavigator()),
  ],
  child: MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: const Scaffold(
      body: CustomScrollView(
        slivers: [SliverFillRemaining(hasScrollBody: false, child: MemoryTab(tripId: 't-1'))],
      ),
    ),
  ),
);

class _Adapter implements HttpClientAdapter {
  _Adapter(this.body);

  final Map<String, Object?> body;
  final uris = <Uri>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    uris.add(options.uri);
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

void main() {
  testWidgets('ảnh gom theo ngày, xem thêm nối trang kế; chạm ảnh mở tấm rồi mở bài', (tester) async {
    final repository = FakeTripMemoryRepository([
      Ok(
        TripMemoryPage(
          items: [
            _memory('m-1', day: 2, checkInId: 'post-1', placeName: 'Chùa Linh Ứng'),
            _memory('m-2', day: 1),
          ],
          rowCount: 2,
          total: 3,
        ),
      ),
      const Err(OfflineFailure()),
      Ok(TripMemoryPage(items: [_memory('m-3', day: 1, placeName: 'Cầu Rồng')], rowCount: 1, total: 3)),
    ]);
    final navigator = FakeCommunityNavigator();
    await tester.pumpWidget(_host(repository, navigator: navigator));
    await tester.pumpAndSettle();

    expect(find.textContaining('2 thg 12'), findsOneWidget);
    expect(find.textContaining('1 thg 12'), findsOneWidget);

    await _tap(tester, find.text(_vi.tripMemoryMore));
    await tester.pumpAndSettle();
    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(find.bySemanticsLabel(_vi.tripMemoryPhoto('Chùa Linh Ứng', '2/12/2026')), findsOneWidget);

    ScaffoldMessenger.of(tester.element(find.byType(MemoryTab))).clearSnackBars();
    await tester.pumpAndSettle();
    await _tap(tester, find.text(_vi.tripMemoryMore));
    await tester.pumpAndSettle();
    expect(repository.offsets, [0, 2, 2]);
    expect(find.bySemanticsLabel(_vi.tripMemoryPhoto('Cầu Rồng', '1/12/2026')), findsOneWidget);
    expect(find.text(_vi.tripMemoryMore), findsNothing);

    // Không xem được bài: chỉ có ảnh, nơi ghi "chưa xác định".
    await _tap(tester, find.bySemanticsLabel(_vi.tripMemoryPhoto(_vi.notDetermined, '1/12/2026')));
    await tester.pumpAndSettle();
    expect(find.text(_vi.notDetermined), findsOneWidget);
    expect(find.text(_vi.tripMemoryOpenPost), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await _tap(tester, find.bySemanticsLabel(_vi.tripMemoryPhoto('Chùa Linh Ứng', '2/12/2026')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Minh Anh'), findsOneWidget);
    await tester.ensureVisible(find.text(_vi.tripMemoryOpenPost));
    await tester.tap(find.text(_vi.tripMemoryOpenPost));
    await tester.pumpAndSettle();
    expect(navigator.calls, ['checkin:post-1']);
  });

  testWidgets('đang tải, mất mạng, lỗi rồi rỗng; Thử lại đọc lại từ đầu', (tester) async {
    final repository = FakeTripMemoryRepository([const Err(OfflineFailure()), const Err(ServerFailure())]);
    final gate = repository.gate = Completer<void>();
    await tester.pumpWidget(_host(repository));
    await tester.pump(stateViewSkeletonDelay);
    expect(find.byType(Skeleton), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);

    await tester.tap(find.text(_vi.stateRetry));
    await tester.pumpAndSettle();
    expect(find.text(_vi.stateErrorMessage), findsOneWidget);

    await tester.tap(find.text(_vi.stateRetry));
    await tester.pumpAndSettle();
    expect(find.text(_vi.tripMemoryEmpty), findsOneWidget);
    expect(find.text(_vi.tripMemoryEmptyHint), findsOneWidget);
    expect(repository.offsets, [0, 0, 0]);
  });

  test('đọc đúng route, bỏ qua nguồn lạ nhưng vẫn tính vào offset trang kế', () async {
    final adapter = _Adapter({
      'success': true,
      'data': [
        {
          'id': 'm-1',
          'source': 'checkin',
          'photo': {'mediaId': 'p-1', 'url': 'https://img.test/l.jpg', 'thumbUrl': 'https://img.test/s.jpg'},
          'checkInId': null,
          'placeName': null,
          'visitedOn': '2026-12-02',
          'createdBy': {'accountId': 'u-1', 'displayName': 'Minh Anh'},
          'createdAt': '2026-12-02T03:00:00Z',
        },
        {'id': 'm-2', 'source': 'upload'},
      ],
      'pagination': {'total': 2, 'limit': 30, 'offset': 0},
    });
    final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
    addTearDown(client.close);

    final result = await RemoteTripMemoryRepository(client).fetchMemories('t-1', limit: 30, offset: 0);

    final page = (result as Ok<TripMemoryPage>).value;
    expect(adapter.uris.single.path, '/api/app/v1/trip/trips/t-1/memories');
    expect(adapter.uris.single.queryParameters, {'limit': '30', 'offset': '0'});
    expect((page.rowCount, page.total), (2, 2));
    final memory = page.items.single;
    expect(memory.thumb?.url, 'https://img.test/s.jpg');
    expect(memory.photo?.url, 'https://img.test/l.jpg');
    expect(memory.visitedOn, DateTime(2026, 12, 2));
    expect((memory.checkInId, memory.placeName), (null, null));
  });
}
