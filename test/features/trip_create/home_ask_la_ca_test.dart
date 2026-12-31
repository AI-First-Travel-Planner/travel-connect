// "Lên lịch với AI" ở Trang chủ (RD-01) gửi câu kể vào trò chuyện La Cà (RD-28), Sang chốt 31/12.
// AC ở docs/progress/journal/2026-12-31-trang-chu-mo-la-ca.md.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/assistant/state/assistant_chat_controller.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';

import '../../support/profile_scope.dart' show legacyTripOverride;

final _vi = lookupAppLocalizations(const Locale('vi'));

class _Assistant implements AssistantRepository {
  final failures = <Failure>[];
  final sent = <({String? tripId, String text, String key})>[];

  @override
  Future<Result<AssistantSendReceipt>> send({
    String? conversationId,
    String? tripId,
    required String text,
    required String idempotencyKey,
  }) async {
    sent.add((tripId: tripId, text: text, key: idempotencyKey));
    if (failures.isNotEmpty) return Err(failures.removeAt(0));
    return const Ok(AssistantSendReceipt(conversationId: 'c1', userMessageId: 'u1', replyId: 'r1'));
  }

  @override
  Future<Result<AssistantReply>> fetchReply(String messageId) async => const Ok(
    AssistantReply(id: 'r1', conversationId: 'c1', status: AssistantReplyStatus.completed, text: 'Đà Lạt hợp đó.'),
  );

  @override
  Future<Result<AssistantHistory>> fetchHistory(String tripId, {String? before}) async => const Ok(AssistantHistory());
}

Future<_Assistant> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final assistant = _Assistant();
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        legacyTripOverride,
        assistantRepositoryProvider.overrideWithValue(assistant),
      ],
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const HomeScreen(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return assistant;
}

Finder get _plan => find.widgetWithText(FilledButton, L10n.homePlan);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _chip(WidgetTester tester, String button, String value) async {
  await _tap(tester, find.text(button));
  await _tap(tester, find.widgetWithText(ChoiceChip, value));
}

Future<void> _tell(WidgetTester tester, String prompt) async {
  await tester.enterText(find.byType(TextField), prompt);
  await tester.pump();
}

/// Chữ trong ô nhập duy nhất đang hiện (Trang chủ, hoặc RD-28 khi đã mở).
String _input(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;

Future<void> _back(WidgetTester tester) => _tap(tester, find.byTooltip(L10n.back));

void main() {
  testWidgets('AC 1: mở RD-28 hỏi chung, gửi ngay câu kể kèm ba lựa chọn, không mở RD-31', (tester) async {
    final assistant = await _pump(tester);
    await _chip(tester, L10n.homeDays, '3 ngày');
    await _chip(tester, L10n.homePeople, 'Cả nhà');
    await _chip(tester, L10n.homeBudget, 'Tiết kiệm');
    await _tell(tester, 'Đà Lạt, thích cà phê');
    await _tap(tester, _plan);

    const question = 'Lên lịch Đà Lạt, thích cà phê, 3 ngày, cả nhà, ngân sách tiết kiệm';
    expect(find.byType(AssistantScreen), findsOneWidget);
    expect(find.byType(TripInfoScreen, skipOffstage: false), findsNothing);
    expect(assistant.sent.map((s) => (s.tripId, s.text)), [(null, question)]);
    expect(find.text(question), findsOneWidget, reason: 'câu vừa gửi nằm trong vùng tin');
    expect(_input(tester), isEmpty);
    await tester.pump(assistantPollInterval);
    await tester.pumpAndSettle();
    expect(find.text('Đà Lạt hợp đó.'), findsOneWidget);
  });

  testWidgets('AC 2: chưa chọn gì thì chỉ thêm lời nhờ lên lịch trước câu kể', (tester) async {
    final assistant = await _pump(tester);
    await _tell(tester, '  đi biển cho mát ');
    await _tap(tester, _plan);
    expect(assistant.sent.single.text, 'Lên lịch đi biển cho mát');
    await tester.pump(assistantPollInterval);
  });

  testWidgets('câu kể đã có dấu cuối thì không chèn thêm dấu phẩy', (tester) async {
    for (final (prompt, expected) in [
      ('Hội An, ', 'Lên lịch Hội An, 2 người'),
      ('Cuối tuần đi đâu?', 'Lên lịch Cuối tuần đi đâu? 2 người'),
    ]) {
      await tester.pumpWidget(const SizedBox());
      final assistant = await _pump(tester);
      await _chip(tester, L10n.homePeople, '2 người');
      await _tell(tester, prompt);
      await _tap(tester, _plan);
      expect(assistant.sent.single.text, expected);
      await tester.pump(assistantPollInterval);
    }
  });

  testWidgets('câu kể đã có lời nhờ lên lịch thì không thêm lần nữa', (tester) async {
    for (final prompt in ['Lên lịch Huế 3 ngày', 'Nhờ bạn lên lịch đi Huế']) {
      await tester.pumpWidget(const SizedBox());
      final assistant = await _pump(tester);
      await _tell(tester, prompt);
      await _tap(tester, _plan);
      expect(assistant.sent.single.text, prompt);
      await tester.pump(assistantPollInterval);
    }
  });

  testWidgets('AC 3: gửi được thì quay lại Trang chủ ô kể và ba lựa chọn đã trống', (tester) async {
    await _pump(tester);
    await _chip(tester, L10n.homeDays, '3 ngày');
    await _chip(tester, L10n.homePeople, '2 người');
    await _chip(tester, L10n.homeBudget, 'Vừa phải');
    await _tell(tester, 'Huế');
    await _tap(tester, _plan);
    await _back(tester);

    expect(find.byType(AssistantScreen), findsNothing);
    expect(_input(tester), isEmpty);
    for (final label in [L10n.homeDays, L10n.homePeople, L10n.homeBudget]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(tester.widget<FilledButton>(_plan).onPressed, isNull);
  });

  testWidgets('AC 4: mất mạng thì câu ở lại ô nhập RD-28, Trang chủ còn nguyên, bấm lại mở lại được', (tester) async {
    final assistant = await _pump(tester);
    assistant.failures.add(const OfflineFailure());
    await _chip(tester, L10n.homeDays, '3 ngày');
    await _tell(tester, 'Huế');
    await _tap(tester, _plan);

    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(_input(tester), 'Lên lịch Huế, 3 ngày');
    await _back(tester);
    expect(_input(tester), 'Huế');
    expect(find.text('3 ngày'), findsOneWidget);

    await _tap(tester, _plan);
    expect(find.byType(AssistantScreen), findsOneWidget);
    expect(assistant.sent, hasLength(2));
    await tester.pump(assistantPollInterval);
  });

  testWidgets('AC 4: Thử lại gửi cùng key; gửi được thì Trang chủ mới xoá trống', (tester) async {
    final assistant = await _pump(tester);
    assistant.failures.add(const OfflineFailure());
    await _tell(tester, 'Huế');
    await _tap(tester, _plan);
    await _tap(tester, find.widgetWithText(SnackBarAction, _vi.stateRetry));

    expect(assistant.sent, hasLength(2));
    expect(assistant.sent[0].key, assistant.sent[1].key);
    expect(_input(tester), isEmpty);
    await _back(tester);
    expect(_input(tester), isEmpty);
  });

  testWidgets('AC 5: bấm liên tiếp chỉ mở một RD-28, gửi một câu', (tester) async {
    final assistant = await _pump(tester);
    await _tell(tester, 'Đà Lạt');
    Focus.of(tester.element(find.text(L10n.homePlan))).requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.byType(AssistantScreen, skipOffstage: false), findsOneWidget);
    expect(assistant.sent, hasLength(1));
    await tester.pump(assistantPollInterval);
  });

  testWidgets('mở La Cà bằng nút nổi thì vẫn là cuộc mới, không gửi gì', (tester) async {
    final assistant = await _pump(tester);
    await _tell(tester, 'Đà Lạt');
    await _tap(tester, find.bySemanticsLabel(L10n.homeAskAi));
    expect(find.text(_vi.assistantGreeting), findsOneWidget);
    expect(assistant.sent, isEmpty);
  });
}
