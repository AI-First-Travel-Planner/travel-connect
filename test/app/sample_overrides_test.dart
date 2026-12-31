// TASK-125 · Dữ liệu mẫu chỉ có ở dev và staging; bản prod mở màn chờ RD-04 (AC-T125-7).
// TASK-135 · Như trên với RD-03 (AC-T135-7). TASK-187 · Màn chờ RD-03 vẫn tìm bạn bè được (AC-T187-1).
// TASK-136 · Nhắn tin ở RD-08 mở cuộc trò chuyện thật, chỉ dev và staging (AC-T136-1).
// TASK-196 · Danh sách trò chuyện nối máy chủ, app không còn cuộc mẫu (AC-T196-1, 8).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/di/sample_overrides.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/chat/data/remote_chat_repository.dart';
import 'package:travel_connect/features/chat/data/remote_chat_thread_repository.dart';
import 'package:travel_connect/features/chat/presentation/chat_list_screen.dart';
import 'package:travel_connect/features/chat/presentation/chat_thread_screen.dart';
import 'package:travel_connect/features/chat/state/chat_list_controller.dart';
import 'package:travel_connect/features/chat/state/chat_thread_controller.dart';
import 'package:travel_connect/features/people/presentation/find_person_screen.dart';
import 'package:travel_connect/features/search/domain/search_models.dart';
import 'package:travel_connect/features/search/presentation/search_screen.dart';
import 'package:travel_connect/features/search/state/search_controller.dart';
import 'package:travel_connect/features/tour/presentation/tour_detail_screen.dart';
import 'package:travel_connect/features/tour/state/tour_controllers.dart';

import '../features/chat/chat_thread_harness.dart' show FakeThreadRepository;
import '../support/fake_tour_repository.dart';

Future<void> _open(
  WidgetTester tester,
  List<Override> overrides,
  Future<void> Function(BuildContext context) go,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (context) => TextButton(onPressed: () => go(context), child: const Text('mở'))),
      ),
    ),
  );
  await tester.tap(find.text('mở'));
  await tester.pumpAndSettle();
}

String? _placeholder(WidgetTester tester) =>
    tester.widgetList<PlaceholderScreen>(find.byType(PlaceholderScreen)).firstOrNull?.code;

void main() {
  const navigator = AppCommunityNavigator();

  testWidgets('TC-T125-16: chưa gắn dữ liệu mẫu thì mở màn chờ RD-04', (tester) async {
    await _open(tester, remoteOverrides, navigator.openSearch);
    expect(_placeholder(tester), 'RD-04');
    expect(find.byType(SearchScreen), findsNothing);
  });

  testWidgets('TC-T125-16: gắn dữ liệu mẫu thì mở màn Tìm', (tester) async {
    await _open(tester, [...remoteOverrides, ...sampleOverrides], navigator.openSearch);
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(_placeholder(tester), isNull);
  });

  testWidgets('TC-T135-20: chưa gắn dữ liệu mẫu thì mở màn chờ RD-03, gắn rồi thì mở Trò chuyện', (tester) async {
    await _open(tester, remoteOverrides, navigator.openChats);
    expect(_placeholder(tester), 'RD-03');
    expect(find.byType(ChatListScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());

    await _open(tester, [...remoteOverrides, ...sampleOverrides], navigator.openChats);
    expect(find.byType(ChatListScreen), findsOneWidget);
    expect(_placeholder(tester), isNull);
  });

  testWidgets('TC-T187-9: màn chờ Cộng đồng có icon Tìm bạn bè, màn chờ của Nhắn tin thì không', (tester) async {
    await _open(tester, remoteOverrides, (c) => navigator.openChat(c, 'a1'));
    expect(_placeholder(tester), 'RD-03');
    expect(find.bySemanticsLabel('Tìm bạn bè'), findsNothing);
    await tester.pumpWidget(const SizedBox());

    await _open(tester, remoteOverrides, navigator.openChats);
    expect(_placeholder(tester), 'RD-03');
    await tester.tap(find.bySemanticsLabel('Tìm bạn bè'));
    await tester.pumpAndSettle();
    expect(find.byType(FindPersonScreen), findsOneWidget);
  });

  testWidgets('TC-T136-27: Nhắn tin ở RD-08: chưa gắn cổng thì mở màn chờ, gắn rồi thì mở cuộc với đúng người',
      (tester) async {
    await _open(tester, remoteOverrides, (c) => navigator.openChat(c, 'a1'));
    expect(_placeholder(tester), 'RD-03');
    expect(find.byType(ChatThreadScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());

    final repo = FakeThreadRepository();
    await _open(
      tester,
      [...remoteOverrides, chatThreadRepositoryProvider.overrideWithValue(repo)],
      (c) => navigator.openChat(c, 'a1'),
    );
    expect(_placeholder(tester), isNull);
    expect(tester.widget<ChatThreadScreen>(find.byType(ChatThreadScreen)).accountId, 'a1');
    expect(repo.log.first, 'open a1');
    await tester.pumpWidget(const SizedBox());
  });

  test('TC-T136-27: bản dev, staging nối cuộc trò chuyện với máy chủ', () {
    final client = ApiClient(baseUrl: 'https://api.example.com', tokens: const StaticAccessTokenSource(null));
    addTearDown(client.close);
    final container = ProviderContainer(
      overrides: [apiClientProvider.overrideWithValue(client), ...sampleOverrides],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    expect(container.read(chatThreadRepositoryProvider), isA<RemoteChatThreadRepository>());
  });

  testWidgets('TC-T135-19: openAssistant mở Trợ lý RD-28', (tester) async {
    await _open(tester, [...remoteOverrides, ...sampleOverrides], navigator.openAssistant);
    expect(find.byType(AssistantScreen), findsOneWidget);
  });

  test('TC-T196-20: bản dev, staging nối danh sách trò chuyện với máy chủ', () {
    final client = ApiClient(baseUrl: 'https://api.example.com', tokens: const StaticAccessTokenSource(null));
    addTearDown(client.close);
    final container = ProviderContainer(
      overrides: [apiClientProvider.overrideWithValue(client), ...sampleOverrides],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    expect(container.read(chatRepositoryProvider), isA<RemoteChatRepository>());
  });

  testWidgets('TASK-034: openTour mở RD-19b của tour đó', (tester) async {
    await _open(tester, [
      ...remoteOverrides,
      tourRepositoryProvider.overrideWithValue(FakeTourRepository(details: {'tour-1': tourDetail('tour-1')})),
    ], (c) => navigator.openTour(c, 'tour-1'));
    expect(tester.widget<TourDetailScreen>(find.byType(TourDetailScreen)).tourId, 'tour-1');
    expect(_placeholder(tester), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Sự kiện, đóng góp địa điểm mở màn chờ của mình', (tester) async {
    for (final (go, code) in <(Future<void> Function(BuildContext), String)>[
      ((c) => navigator.openEvent(c, 'event-1'), 'RD-25'),
      (navigator.openContribution, 'RD-42'),
    ]) {
      await _open(tester, remoteOverrides, go);
      expect(_placeholder(tester), code);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Bản mẫu đọc người đang bị chặn lúc gọi, và bỏ lời tìm khi hết phiên', (tester) async {
    final container = ProviderContainer(overrides: [...remoteOverrides, ...sampleOverrides], retry: (_, _) => null);
    addTearDown(container.dispose);
    Future<List<SearchGroup>> find() async {
      final reply = container.read(searchRepositoryProvider)!.searchAll('minh anh');
      await tester.pump(const Duration(seconds: 1));
      return (await reply as Ok<List<SearchGroup>>).value;
    }

    expect(await find(), isNotEmpty);
    // Chặn đã đi qua staging (TASK-112) nên đặt thẳng trạng thái của phiên, không gọi lệnh chặn.
    container.read(communityInteractionsProvider.notifier).state =
        const CommunityInteractions(blocked: {'u-minh-anh': true});
    expect(await find(), isEmpty);

    final before = container.read(searchRepositoryProvider);
    container.invalidate(communitySessionProvider);
    expect(container.read(searchRepositoryProvider), isNot(same(before)));
  });

  test('TC-T125-17: chỉ bản dev, staging import dữ liệu mẫu', () {
    List<String> importers(String file) => [
          for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
            if (f.path.endsWith('.dart') && RegExp("import '[^']*$file'").hasMatch(f.readAsStringSync()))
              f.path.replaceAll(r'\', '/'),
        ]..sort();
    expect(importers('sample_overrides.dart'), ['lib/main_dev.dart', 'lib/main_staging.dart']);
    expect(importers('sample_search_repository.dart'), ['lib/core/di/sample_overrides.dart']);
    // TC-T135-21, đổi theo TASK-196 (AC-T196-8): app không còn bản mẫu trò chuyện.
    expect(importers('sample_chat_repository.dart'), isEmpty);
  });
}
