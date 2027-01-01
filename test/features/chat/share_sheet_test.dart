// TASK-240: tấm "Gửi cho ai?" qua chat-api §2.11: gửi đủ, gửi một phần, lỗi cả lời gọi, nơi chưa lưu.

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/saved/domain/saved_models.dart';
import 'package:travel_connect/core/shared/saved/state/saved_controller.dart';
import 'package:travel_connect/features/chat/data/chat_api.dart';
import 'package:travel_connect/features/chat/data/remote_chat_repository.dart';
import 'package:travel_connect/features/chat/domain/chat_repository.dart';
import 'package:travel_connect/features/chat/presentation/widgets/share_sheet.dart';
import 'package:travel_connect/features/chat/state/chat_list_controller.dart';

import '../../support/fake_community_navigator.dart';
import '../../support/fake_saved_repository.dart';

/// Máy chủ giả: danh bạ ba người, trả lời `POST chat/shares` theo [reply].
class _Server implements HttpClientAdapter {
  final shares = <RequestOptions>[];
  (int, Object) Function(List<String> accountIds) reply = (ids) => (200, _results(ids));

  static Object _results(List<String> ids, {Set<String> missed = const {}}) => {
        'success': true,
        'data': {
          'results': [
            for (final id in ids)
              {
                'accountId': id,
                'isSent': !missed.contains(id),
                'conversationId': missed.contains(id) ? null : 'c-$id',
                'messageId': missed.contains(id) ? null : 'm-$id',
                'errorCode': missed.contains(id) ? 'COMMUNITY_PROFILE_NOT_FOUND' : null,
              },
          ],
        },
        'error': null,
      };

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    final (status, body) = options.path.endsWith('/shares')
        ? _share(options)
        : (
            200,
            {
              'success': true,
              'data': [
                for (final (id, name) in [('a1', 'Minh Anh'), ('a2', 'Quốc Huy'), ('a3', 'Thu Hà')])
                  {'accountId': id, 'displayName': name, 'username': id, 'avatar': null, 'isFollowing': true},
              ],
              'pagination': {'total': 3, 'limit': 50, 'offset': 0},
              'error': null,
            },
          );
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  (int, Object) _share(RequestOptions options) {
    shares.add(options);
    return reply(((options.data as Map)['accountIds'] as List).cast<String>());
  }

  String key(int i) => shares[i].headers[ApiHeaderInterceptor.idempotencyKeyHeader] as String;

  @override
  void close({bool force = false}) {}
}

final _place = SavedPlace(
  id: 'p1',
  type: 'attraction',
  name: 'Biển Mỹ Khê',
  savedAt: DateTime.utc(2027),
);

void main() {
  late _Server server;
  late FakeSavedRepository saved;

  setUp(() {
    server = _Server();
    saved = FakeSavedRepository(catalog: {'p1': _place});
  });

  Future<void> open(WidgetTester tester, ShareItem item, {SavedPlace? place}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final client = ApiClient(
      baseUrl: 'https://api.example.com',
      tokens: const StaticAccessTokenSource('t'),
      adapter: server,
    );
    addTearDown(client.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
          chatRepositoryProvider.overrideWithValue(RemoteChatRepository(ChatApi(client))),
          savedRepositoryProvider.overrideWithValue(saved),
        ],
        retry: (_, _) => null,
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(onPressed: () => showShareSheet(context, item, place: place), child: const Text('mở')),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('gửi đủ: đúng thân, có khoá, đóng tấm và báo', (tester) async {
    await open(tester, const SharePost('b1'));
    await tap(tester, 'Quốc Huy');
    await tap(tester, 'Minh Anh');
    await tester.enterText(find.byType(TextField), '  Đi chỗ này nhé ');
    await tap(tester, 'Gửi cho 2 người');

    expect(server.shares.single.data, {
      'postId': 'b1',
      'accountIds': ['a1', 'a2'],
      'text': 'Đi chỗ này nhé',
    });
    expect(server.key(0), isNotEmpty);
    expect(find.text('Gửi cho ai?'), findsNothing);
    expect(find.text('Đã gửi cho 2 người'), findsOneWidget);
  });

  testWidgets('gửi một phần: giữ tấm, nói rõ ai chưa nhận, không gửi lại người đã nhận', (tester) async {
    server.reply = (ids) => (200, _Server._results(ids, missed: {'a3'}));
    await open(tester, const SharePost('b1'));
    await tap(tester, 'Minh Anh');
    await tap(tester, 'Thu Hà');
    await tap(tester, 'Gửi cho 2 người');

    expect(find.text('Gửi cho ai?'), findsOneWidget);
    expect(find.text('Đã gửi'), findsOneWidget);
    expect(find.text('Chưa gửi được'), findsOneWidget);
    expect(find.text('Đã gửi cho 1 người. Chưa gửi được cho Thu Hà.'), findsOneWidget);

    await tap(tester, 'Minh Anh');
    await tap(tester, 'Thu Hà');
    await tap(tester, 'Gửi');
    expect((server.shares.last.data as Map)['accountIds'], ['a3']);
    expect(server.key(1), isNot(server.key(0)));
  });

  testWidgets('lỗi cả lời gọi: giữ lựa chọn và lời nhắn, thử lại cùng khoá', (tester) async {
    server.reply = (_) => (
          429,
          {
            'success': false,
            'data': null,
            'error': {
              'code': 'COMMON_RATE_LIMITED',
              'messageVi': 'Bạn thao tác quá nhanh.',
              'messageEn': 'Too many requests.',
              'details': null,
            },
          },
        );
    await open(tester, const SharePost('b1'));
    await tap(tester, 'Minh Anh');
    await tester.enterText(find.byType(TextField), 'Xem nè');
    await tap(tester, 'Gửi');
    expect(find.text('Gửi cho ai?'), findsOneWidget);
    expect(find.text('Xem nè'), findsOneWidget);
    expect(find.text('Chưa gửi được'), findsNothing);

    server.reply = (ids) => (200, _Server._results(ids));
    await tap(tester, 'Gửi');
    expect(server.key(1), server.key(0));
    expect(server.shares[1].data, server.shares[0].data);
    expect(find.text('Đã gửi cho Minh Anh'), findsOneWidget);
  });

  testWidgets('nơi chưa lưu: nói trước, lưu rồi mới gửi placeId', (tester) async {
    await open(tester, const SharePlace('p1'), place: _place);
    expect(find.text('Biển Mỹ Khê'), findsOneWidget);
    await tap(tester, 'Minh Anh');
    expect(saved.places, isEmpty);
    await tap(tester, 'Lưu và gửi');

    expect(saved.places.map((p) => p.id), ['p1']);
    expect(server.shares.single.data, {
      'placeId': 'p1',
      'accountIds': ['a1'],
    });
  });

  testWidgets('đang lưu dở thì chờ máy chủ lưu xong mới gửi', (tester) async {
    await open(tester, const SharePlace('p1'), place: _place);
    await tap(tester, 'Minh Anh');
    final container = ProviderScope.containerOf(tester.element(find.text('Gửi cho ai?')));
    saved.gate = Completer<void>();
    unawaited(container.read(savedPlacesProvider.notifier).save(_place));
    await tester.pump();
    await tester.tap(find.text('Gửi'));
    await tester.pump();
    expect(server.shares, isEmpty);

    saved.gate!.complete();
    await tester.pumpAndSettle();
    expect(saved.calls.where((c) => c.startsWith('put:')), hasLength(1));
    expect(server.shares, hasLength(1));
    expect(find.text('Đã gửi cho Minh Anh'), findsOneWidget);
  });
}
