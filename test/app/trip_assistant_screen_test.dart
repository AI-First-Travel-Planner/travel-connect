// TASK-209 · TC-T209-17, 18, 21, 22: La Cà của một chuyến mở từ Trò chuyện (RD-03), có lịch để áp đề xuất.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_itinerary_source.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/change_proposal.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/assistant/state/assistant_chat_controller.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';

import '../support/fake_server_itinerary.dart';
import '../support/fake_trip_expense_repository.dart';

const _tripId = 'trip-1';
const _past = 'Đề xuất trước đó';
const _open = 'Đề xuất thay đổi';
const _home = 'Màn Trò chuyện';
const _tripNotFound = ApiFailure(code: 'TRIP_NOT_FOUND', messageVi: 'Không tìm thấy chuyến đi.');

/// Dời "Bảo tàng" ngày 01/12 từ 09:00 sang 10:00, dựa trên lịch v5.
ChangeProposal _proposal() => ChangeProposal(
  baseVersion: 5,
  expiresAt: DateTime.utc(2026, 12, 28),
  isExpired: false,
  changes: [
    ProposalChange(
      kind: ProposalChangeKind.changeTime,
      activityId: 'a',
      before: ProposalPoint(date: DateTime(2026, 12), startTime: 540, placeName: 'Bảo tàng'),
      after: ProposalPoint(date: DateTime(2026, 12), startTime: 600, placeName: 'Bảo tàng'),
    ),
  ],
  days: [
    ProposalDay(
      date: DateTime(2026, 12),
      activities: const [
        ProposalActivity(id: 'a', placeId: 'p-a', startTime: 600, endTime: 720),
        ProposalActivity(id: 'b', placeId: 'p-b', startTime: 780, endTime: 840),
      ],
    ),
    for (final day in [2, 3]) ProposalDay(date: DateTime(2026, 12, day), activities: const []),
  ],
);

AssistantReply _reply(String id) => AssistantReply(
  id: id,
  conversationId: 'c1',
  status: AssistantReplyStatus.completed,
  text: 'Mình dời Bảo tàng nhé.',
  proposal: _proposal(),
);

class _Assistant implements AssistantRepository {
  /// Lỗi của các lần đọc tin cũ kế tiếp.
  final historyFailures = <Failure>[];
  final sent = <({String? conversationId, String? tripId, String text})>[];

  @override
  Future<Result<AssistantHistory>> fetchHistory(String tripId, {String? before}) async {
    if (historyFailures.isNotEmpty) return Err(historyFailures.removeAt(0));
    return Ok(
      AssistantHistory(
        conversationId: 'c1',
        greeting: 'Chào bạn.',
        messages: [
          const AssistantQuestion(id: 'm1', text: 'Dời Bảo tàng muộn hơn'),
          _reply('m2'),
        ],
        hasMore: false,
        oldestId: 'm1',
      ),
    );
  }

  @override
  Future<Result<AssistantSendReceipt>> send({
    String? conversationId,
    String? tripId,
    required String text,
    required String idempotencyKey,
  }) async {
    sent.add((conversationId: conversationId, tripId: tripId, text: text));
    return const Ok(AssistantSendReceipt(conversationId: 'c1', userMessageId: 'm3', replyId: 'm4'));
  }

  @override
  Future<Result<AssistantReply>> fetchReply(String messageId) async => Ok(_reply(messageId));
}

class _Host {
  final server = FakeServerItinerary(serverItinerary());
  final assistant = _Assistant();
  late ProviderContainer container;

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final appState = AppState();
    addTearDown(appState.dispose);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          assistantRepositoryProvider.overrideWithValue(assistant),
          itineraryRepositoryProvider.overrideWithValue(server),
          itinerarySaveRepositoryProvider.overrideWithValue(server),
          tripExpenseRepositoryProvider.overrideWithValue(FakeTripExpenseRepository()),
          localItinerarySourceProvider.overrideWithValue(AppItinerarySource.of(appState)),
          communityNavigatorProvider.overrideWithValue(const AppCommunityNavigator()),
          proposalClockProvider.overrideWithValue(() => DateTime(2026, 11, 30, 10)),
        ],
        child: AppScope(
          state: appState,
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('vi'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              appBar: AppBar(title: const Text(_home)),
              body: Consumer(
                builder: (context, ref, _) {
                  container = ProviderScope.containerOf(context, listen: false);
                  return TextButton(
                    onPressed: () => ref
                        .read(communityNavigatorProvider)
                        .openTripAssistant(
                          context,
                          _tripId,
                          destinationName: 'Đà Nẵng',
                          tripName: 'Đà Nẵng, Hội An',
                        ),
                    child: const Text('mở'),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
  }
}

Finder get _accept => find.widgetWithText(FilledButton, 'Đồng ý');
Finder get _viewItinerary => find.text('Xem lịch trình');
Finder get _undo => find.widgetWithText(SnackBarAction, 'Hoàn tác');
Finder get _assistantScreen => find.byType(AssistantScreen);

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _backgroundAndReturn(WidgetTester tester) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('TC-T209-17: đề xuất cũ có nút khi lịch tải xong; Đồng ý lưu một lần; Xem lịch trình rồi quay lại La Cà', (
    tester,
  ) async {
    final host = _Host();
    final loading = Completer<Result<Itinerary>>();
    host.server.loadReplies.add(() => loading.future);
    await host.start(tester);
    await host.open(tester);

    expect(tester.widget<AssistantScreen>(_assistantScreen).tripId, _tripId);
    expect(find.text('Dời Bảo tàng muộn hơn'), findsOneWidget);
    expect(find.text(_open), findsOneWidget);
    expect(_accept, findsNothing);

    loading.complete(Ok(host.server.current));
    await tester.pumpAndSettle();
    expect(find.text(_past), findsNothing);
    await _tap(tester, _accept);
    expect(host.server.puts, hasLength(1));
    expect(host.server.puts.single.version, 5);
    expect(host.server.current.find('a')!.activity.startTime, 600);

    final loads = host.server.loads;
    await _tap(tester, _viewItinerary);
    final itinerary = tester.widget<ItineraryScreen>(find.byType(ItineraryScreen));
    expect((itinerary.serverTripId, itinerary.title, itinerary.city), (_tripId, 'Đà Nẵng, Hội An', 'Đà Nẵng'));
    expect(itinerary.readTrip, isTrue, reason: 'BUG-050 AC-8: Trò chuyện không có mã các nơi đến');
    expect(find.textContaining('Đà Nẵng'), findsWidgets);

    await _back(tester);
    expect(find.byType(ItineraryScreen), findsNothing);
    expect(_assistantScreen, findsOneWidget);
    expect(host.server.loads, loads + 1);
    expect(host.server.puts, hasLength(1));
  });

  testWidgets('TC-T209-18: lịch tải lỗi vẫn đọc và nhắn được; app về từ nền thì lịch tải lại, đề xuất cũ có nút', (
    tester,
  ) async {
    final host = _Host();
    // Lỗi sau khi tin cũ đã về: chưa có gì để lịch tự tải lại.
    host.server.loadReplies.add(
      () => Future.delayed(const Duration(milliseconds: 50), () => const Err(OfflineFailure())),
    );
    await host.start(tester);
    await host.open(tester);

    expect(find.text(_open), findsOneWidget);
    expect(_accept, findsNothing);

    expect(host.server.loads, 1);
    await _backgroundAndReturn(tester);
    expect(host.server.loads, 2);
    expect(_accept, findsOneWidget);

    // Lịch đã có thì về từ nền không đọc lại.
    await _backgroundAndReturn(tester);
    expect(host.server.loads, 2);

    await _tap(tester, _accept);
    expect(_undo, findsOneWidget);
    await _back(tester);
    expect(find.text(_home), findsOneWidget);
    expect(_undo, findsNothing);
  });

  testWidgets('TC-T209-18: lịch lỗi, nhắn tin vẫn gửi theo đúng cuộc', (tester) async {
    final host = _Host();
    // Lỗi sau khi tin cũ đã về: chưa có gì để lịch tự tải lại.
    host.server.loadReplies.add(
      () => Future.delayed(const Duration(milliseconds: 50), () => const Err(OfflineFailure())),
    );
    await host.start(tester);
    await host.open(tester);

    expect(host.container.read(savedItineraryProvider(_tripId)).hasError, isTrue);
    await tester.enterText(find.byType(TextField), 'Ngày 2 có gì vui?');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('assistant-send')));
    await tester.pump();
    expect(host.assistant.sent, [(conversationId: 'c1', tripId: null, text: 'Ngày 2 có gì vui?')]);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });

  testWidgets('§6 quy tắc 7: lịch lỗi trước, tin cũ tải được thì lịch tự tải lại', (tester) async {
    final host = _Host();
    host.server.loadReplies.add(() => const Err(OfflineFailure()));
    await host.start(tester);
    await host.open(tester);

    expect(host.server.loads, 2);
    expect(_accept, findsOneWidget);
  });

  testWidgets('TC-T209-18: tin cũ và lịch cùng lỗi; Thử lại được tin cũ thì lịch tải lại theo', (tester) async {
    final host = _Host();
    host.assistant.historyFailures.add(const OfflineFailure());
    host.server.loadReplies.add(() => const Err(OfflineFailure()));
    await host.start(tester);
    await host.open(tester);
    expect(host.server.loads, 1);

    await _tap(tester, find.text('Thử lại'));

    expect(host.server.loads, 2);
    expect(_accept, findsOneWidget);
  });

  testWidgets('§6 quy tắc 7: lịch dựng lại vẫn nhớ lần Đồng ý chưa rõ kết quả, không lưu hai lần', (tester) async {
    final host = _Host();
    await host.start(tester);
    await host.open(tester);
    await tester.enterText(find.byType(TextField), 'Dời lại giúp mình');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('assistant-send')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    host.server.lateFailures.add(const OfflineFailure());
    await _tap(tester, _accept.last);
    await host.container.read(savedItineraryProvider(_tripId).notifier).reload();
    await tester.pumpAndSettle();
    await _tap(tester, _accept.last);

    expect(host.server.current.version, 6);
    expect(_viewItinerary, findsOneWidget);
  });

  for (final (name, failure) in [('thành công', null), ('409 xung đột', versionConflict)]) {
    testWidgets('TC-T209-21: Đồng ý rồi rời La Cà trước khi máy chủ trả lời ($name): lưu một lần, không ném lỗi', (
      tester,
    ) async {
      final host = _Host();
      await host.start(tester);
      await host.open(tester);
      final gate = host.server.gate = Completer<void>();
      if (failure != null) host.server.failures.add(failure);

      await tester.tap(_accept);
      await tester.pump();
      await _back(tester);
      expect(_assistantScreen, findsNothing);
      gate.complete();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(host.server.puts, hasLength(1));
      expect(find.byType(SnackBar), findsNothing);

      final loads = host.server.loads;
      await host.open(tester);
      expect(host.server.loads, loads + 1);
      expect(
        host.container.read(savedItineraryProvider(_tripId)).value!.version,
        failure == null ? 6 : 5,
      );
    });
  }

  testWidgets('TC-T209-21: Hoàn tác rồi rời La Cà trước khi máy chủ trả lời: lịch về như cũ, không ném lỗi', (
    tester,
  ) async {
    final host = _Host();
    await host.start(tester);
    await host.open(tester);
    await _tap(tester, _accept);
    final gate = host.server.gate = Completer<void>();

    await tester.tap(_undo);
    await tester.pump();
    await _back(tester);
    gate.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(host.server.puts, hasLength(2));
    expect(host.server.current.find('a')!.activity.startTime, 540);
  });

  testWidgets('TC-T209-22: chuyến bị xoá lúc đang xem lịch trình; quay về thì La Cà đóng, thấy Trò chuyện', (
    tester,
  ) async {
    final host = _Host();
    await host.start(tester);
    await host.open(tester);
    await _tap(tester, _accept);
    await _tap(tester, _viewItinerary);
    host.server.loadReplies.add(() => const Err(_tripNotFound));

    await _back(tester);

    expect(_assistantScreen, findsNothing);
    expect(find.byType(ItineraryScreen), findsNothing);
    expect(find.text(_home), findsOneWidget);
  });
}
