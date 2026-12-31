// "Lên lịch với AI" ở Trang chủ (RD-01) gửi câu kể vào trò chuyện La Cà (RD-28), Sang chốt 31/12.
// AC ở docs/progress/journal/2026-12-31-trang-chu-mo-la-ca.md.

import 'dart:async';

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

  /// Có thì lần gửi kế tiếp chờ tới khi hoàn tất (mạng chậm).
  Completer<void>? gate;

  @override
  Future<Result<AssistantSendReceipt>> send({
    String? conversationId,
    String? tripId,
    required String text,
    required String idempotencyKey,
  }) async {
    sent.add((tripId: tripId, text: text, key: idempotencyKey));
    final wait = gate;
    gate = null;
    await wait?.future;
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

Future<_Assistant> _pump(WidgetTester tester, {DateTime Function() now = DateTime.now}) async {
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
        assistantClockProvider.overrideWithValue(AssistantClock(now: now)),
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

  group('BUG-049', () {
    Finder send() => find.byKey(const ValueKey('assistant-send'));

    /// Kể [prompt], bấm lên lịch khi mạng chậm; câu còn đang gửi. Không `pumpAndSettle`: nút gửi đang quay.
    Future<Completer<void>> planSlowly(WidgetTester tester, _Assistant assistant, String prompt) async {
      final gate = assistant.gate = Completer<void>();
      await _tell(tester, prompt);
      await tester.tap(_plan);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(assistant.sent, hasLength(1));
      return gate;
    }

    /// Thanh báo "Thử lại" nằm đè lên nút gửi cho tới khi vuốt đóng.
    Future<void> closeBar(WidgetTester tester) async {
      await tester.drag(find.byType(SnackBar), const Offset(0, 200));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    }

    Future<void> leave(WidgetTester tester) async {
      await tester.tap(find.byTooltip(L10n.back));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(AssistantScreen), findsNothing);
    }

    testWidgets('AC 1: quay lại khi câu còn đang gửi rồi bấm lại thì gửi cùng key', (tester) async {
      final assistant = await _pump(tester);
      final gate = await planSlowly(tester, assistant, 'Đà Lạt');
      await leave(tester);
      gate.complete();
      await tester.pumpAndSettle();
      expect(_input(tester), 'Đà Lạt');

      await _tap(tester, _plan);
      expect(assistant.sent, hasLength(2));
      expect(assistant.sent[1], assistant.sent[0]);
      await tester.pump(assistantPollInterval);
      await tester.pumpAndSettle();
      expect(find.text('Đà Lạt hợp đó.'), findsOneWidget);
      await _back(tester);
      expect(_input(tester), isEmpty);
    });

    testWidgets('AC 1: không rõ máy chủ nhận chưa thì bấm lại, hoặc bấm nút gửi, vẫn cùng key', (tester) async {
      final assistant = await _pump(tester);
      assistant.failures.addAll([const NetworkFailure(), const ServerFailure()]);
      await _tell(tester, 'Đà Lạt');
      await _tap(tester, _plan);
      await closeBar(tester);
      await _tap(tester, send());
      expect(assistant.sent, hasLength(2));
      await _back(tester);
      await _tap(tester, _plan);
      expect(assistant.sent, hasLength(3));
      expect(assistant.sent.map((s) => s.key).toSet(), hasLength(1));
      await tester.pump(assistantPollInterval);
    });

    testWidgets('AC 2: đổi lựa chọn rồi bấm lại thì key mới', (tester) async {
      final assistant = await _pump(tester);
      assistant.failures.add(const NetworkFailure());
      await _tell(tester, 'Đà Lạt');
      await _tap(tester, _plan);
      await _back(tester);
      await _chip(tester, L10n.homeDays, '3 ngày');
      await _tap(tester, _plan);
      expect(assistant.sent.map((s) => s.text), ['Lên lịch Đà Lạt', 'Lên lịch Đà Lạt, 3 ngày']);
      expect(assistant.sent[1].key, isNot(assistant.sent[0].key));
      await tester.pump(assistantPollInterval);
    });

    testWidgets('AC 2: để quá một giờ, hoặc qua 0:00 giờ Việt Nam, thì bấm lại dùng key mới', (tester) async {
      for (final (start, wait, same) in [
        // 10:00 giờ Việt Nam.
        (DateTime.utc(2026, 12, 31, 3), const Duration(minutes: 59), true),
        (DateTime.utc(2026, 12, 31, 3), const Duration(minutes: 61), false),
        // 23:50 giờ Việt Nam.
        (DateTime.utc(2026, 12, 31, 16, 50), const Duration(minutes: 9), true),
        (DateTime.utc(2026, 12, 31, 16, 50), const Duration(minutes: 11), false),
      ]) {
        var now = start;
        await tester.pumpWidget(const SizedBox());
        final assistant = await _pump(tester, now: () => now);
        assistant.failures.add(const NetworkFailure());
        await _tell(tester, 'Đà Lạt');
        await _tap(tester, _plan);
        await _back(tester);
        now = start.add(wait);
        await _tap(tester, _plan);
        expect(assistant.sent, hasLength(2));
        expect(assistant.sent[1].key == assistant.sent[0].key, same, reason: '$start + $wait');
        await tester.pump(assistantPollInterval);
      }
    });

    testWidgets('AC 1: bấm lại khi La Cà cũ còn đang đóng thì chưa mở màn thứ hai', (tester) async {
      final assistant = await _pump(tester);
      final gate = await planSlowly(tester, assistant, 'Đà Lạt');
      await tester.tap(find.byTooltip(L10n.back));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(AssistantScreen), findsOneWidget, reason: 'còn đang đóng');
      await tester.tap(_plan, warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(AssistantScreen, skipOffstage: false), findsNothing);
      gate.complete();
      await tester.pumpAndSettle();

      await _tap(tester, _plan);
      expect(assistant.sent, hasLength(2));
      expect(assistant.sent[1], assistant.sent[0]);
      expect(_input(tester), isEmpty);
      await tester.pump(assistantPollInterval);
    });

    testWidgets('AC 2: máy chủ từ chối câu thì bấm lại dùng key mới', (tester) async {
      for (final code in ['COMMON_VALIDATION_FAILED', 'ASSISTANT_QUOTA_EXCEEDED']) {
        await tester.pumpWidget(const SizedBox());
        final assistant = await _pump(tester);
        assistant.failures.add(ApiFailure(code: code, messageVi: 'Không nhận.'));
        await _tell(tester, 'Đà Lạt');
        await _tap(tester, _plan);
        await _back(tester);
        expect(_input(tester), 'Đà Lạt', reason: code);
        await _tap(tester, _plan);
        expect(assistant.sent, hasLength(2), reason: code);
        expect(assistant.sent[1].key, isNot(assistant.sent[0].key), reason: code);
        await tester.pump(assistantPollInterval);
      }
    });

    testWidgets('AC 2: câu đã được nhận, gõ lại đúng câu đó ở La Cà là câu mới, key mới', (tester) async {
      final assistant = await _pump(tester);
      await _tell(tester, 'Đà Lạt');
      await _tap(tester, _plan);
      await tester.pump(assistantPollInterval);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Lên lịch Đà Lạt');
      await tester.pump();
      await _tap(tester, send());
      expect(assistant.sent, hasLength(2));
      expect(assistant.sent[1].key, isNot(assistant.sent[0].key));
      await tester.pump(assistantPollInterval);
    });

    testWidgets('AC 3: lần trước còn đang xử lý thì có Thử lại, cùng key', (tester) async {
      final assistant = await _pump(tester);
      assistant.failures.add(const ApiFailure(code: 'COMMON_IDEMPOTENCY_IN_PROGRESS', messageVi: 'Đang xử lý.'));
      await _tell(tester, 'Đà Lạt');
      await _tap(tester, _plan);
      await _tap(tester, find.widgetWithText(SnackBarAction, _vi.stateRetry));
      expect(assistant.sent, hasLength(2));
      expect(assistant.sent[1].key, assistant.sent[0].key);
      await tester.pump(assistantPollInterval);
    });

    testWidgets('AC 4: gõ thêm ở La Cà trong lúc chờ thì Trang chủ vẫn trống, chữ gõ thêm còn nguyên', (tester) async {
      final assistant = await _pump(tester);
      final gate = await planSlowly(tester, assistant, 'Huế');
      await tester.enterText(find.byType(TextField), 'Lên lịch Huế, ở gần sông');
      await tester.pump();
      gate.complete();
      await tester.pumpAndSettle();
      expect(_input(tester), 'Lên lịch Huế, ở gần sông');
      await _back(tester);
      expect(_input(tester), isEmpty);
    });

    testWidgets('AC 5: câu kể gửi lỗi, hỏi câu khác được thì Trang chủ còn nguyên', (tester) async {
      final assistant = await _pump(tester);
      assistant.failures.add(const OfflineFailure());
      await _chip(tester, L10n.homeDays, '3 ngày');
      await _tell(tester, 'Huế');
      await _tap(tester, _plan);
      await closeBar(tester);
      await tester.enterText(find.byType(TextField), 'Tháng này có mưa không?');
      await tester.pump();
      await _tap(tester, send());
      expect(assistant.sent.last.text, 'Tháng này có mưa không?');
      await tester.pump(assistantPollInterval);
      await tester.pumpAndSettle();

      // Cuộc đã có câu khác nên thân yêu cầu khác lần đầu: máy chủ không nhận lại key cũ.
      await tester.enterText(find.byType(TextField), 'Lên lịch Huế, 3 ngày');
      await tester.pump();
      final before = assistant.sent.first.key;
      assistant.failures.add(const OfflineFailure());
      await _tap(tester, send());
      expect(assistant.sent, hasLength(3));
      expect(assistant.sent.last.key, isNot(before));

      await _back(tester);
      expect(_input(tester), 'Huế');
      expect(find.text('3 ngày'), findsOneWidget);
    });

    testWidgets('AC 6: câu dài nhất kèm ba lựa chọn dài nhất vẫn trong 1.000 ký tự, đủ lựa chọn', (tester) async {
      final assistant = await _pump(tester);
      await _chip(tester, L10n.homeDays, '1 tuần');
      await _chip(tester, L10n.homePeople, 'Một mình');
      await _chip(tester, L10n.homeBudget, 'Thoải mái');
      await _tell(tester, 'a' * 1200);
      final kept = _input(tester).length;
      expect(find.text('$kept/$kept'), findsOneWidget, reason: 'báo đã chạm giới hạn');
      await _tap(tester, _plan);
      expect(assistant.sent.single.text.length, inInclusiveRange(900, assistantMaxLength));
      expect(assistant.sent.single.text, endsWith(', 1 tuần, một mình, ngân sách thoải mái'));
      await tester.pump(assistantPollInterval);
    });

    testWidgets('AC 6: chưa chạm giới hạn thì không hiện số ký tự', (tester) async {
      await _pump(tester);
      await _tell(tester, 'Đà Lạt');
      expect(find.textContaining(RegExp(r'^\d+/\d+$')), findsNothing);
    });
  });
}
