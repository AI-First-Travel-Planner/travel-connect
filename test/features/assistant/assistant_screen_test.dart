// TASK-121 · TC-T121-11 → 17: màn RD-28 với repository giả, đồng hồ giả và navigator giả.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/assistant/state/assistant_chat_controller.dart';

import '../../support/fake_community_navigator.dart';

class _Navigator extends FakeCommunityNavigator {
  final placeIds = <String>[];

  @override
  Future<void> openPlace(BuildContext context, {required String placeId, required String name}) async =>
      placeIds.add(placeId);
}

class _FakeRepo implements AssistantRepository {
  final sendReplies = <Result<AssistantSendReceipt>>[];
  final fetchReplies = <Result<AssistantReply>>[];
  final sent = <({String? tripId, String text})>[];

  @override
  Future<Result<AssistantSendReceipt>> send({
    String? conversationId,
    String? tripId,
    required String text,
    required String idempotencyKey,
  }) async {
    sent.add((tripId: tripId, text: text));
    if (sendReplies.isNotEmpty) return sendReplies.removeAt(0);
    return const Ok(AssistantSendReceipt(conversationId: 'c1', userMessageId: 'u1', replyId: 'r1'));
  }

  @override
  Future<Result<AssistantReply>> fetchReply(String messageId) async => fetchReplies.isEmpty
      ? const Ok(AssistantReply(id: 'r1', conversationId: 'c1', status: AssistantReplyStatus.pending))
      : fetchReplies.removeAt(0);
}

/// Hẹn giờ không tự chạy: [fire] chạy mọi hẹn đang chờ một lần.
class _Timers {
  final _pending = <_Timer>[];

  Timer create(Duration d, void Function() cb) {
    final t = _Timer(cb);
    _pending.add(t);
    return t;
  }

  void fire() {
    final due = _pending.where((t) => t.isActive).toList();
    _pending.clear();
    for (final t in due) {
      t.fire();
    }
  }
}

class _Timer implements Timer {
  _Timer(this._cb);
  final void Function() _cb;
  bool _active = true;

  void fire() {
    _active = false;
    _cb();
  }

  @override
  void cancel() => _active = false;
  @override
  bool get isActive => _active;
  @override
  int get tick => 0;
}

AssistantReply _reply(AssistantReplyStatus status, {String? text, List<AssistantPlaceSuggestion> places = const []}) =>
    AssistantReply(id: 'r1', conversationId: 'c1', status: status, text: text, placeSuggestions: places);

class _Host {
  final repo = _FakeRepo();
  final timers = _Timers();
  final navigator = _Navigator();

  Future<void> pump(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          assistantRepositoryProvider.overrideWithValue(repo),
          assistantClockProvider.overrideWithValue(
            AssistantClock(now: () => DateTime.utc(2026, 12, 27, 3), createTimer: timers.create),
          ),
          communityNavigatorProvider.overrideWithValue(navigator),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const _Launcher(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    _screen = screen;
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
  }

  /// Chạy một nhịp hỏi trạng thái.
  Future<void> poll(WidgetTester tester) async {
    timers.fire();
    await tester.pumpAndSettle();
  }
}

Widget _screen = const SizedBox();

/// Màn trước RD-28, để nút quay lại có chỗ về.
class _Launcher extends StatelessWidget {
  const _Launcher();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _screen)),
        child: const Text('mở'),
      ),
    ),
  );
}

Finder get _send => find.byKey(const ValueKey('assistant-send'));
bool _sendEnabled(WidgetTester tester) => tester.widget<IconButton>(_send).onPressed != null;

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
}

Future<void> _tapSend(WidgetTester tester) async {
  await tester.tap(_send);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('TC-T121-11: hỏi chung có lời chào, hai gợi ý; không ảnh, danh sách cuộc, lượt; nút gửi mờ', (
    tester,
  ) async {
    final host = _Host();
    await host.pump(tester, const AssistantScreen());

    expect(find.text('Mình là La Cà, bạn cần gì nào?'), findsOneWidget);
    expect(find.text('Gợi ý nơi đi cuối tuần'), findsOneWidget);
    expect(find.text('Tháng này đi biển ở đâu?'), findsOneWidget);
    expect(find.text('Hỏi La Cà'), findsOneWidget, reason: 'gợi ý trong ô nhập');
    expect(find.text('Đừng gõ thông tin riêng tư'), findsOneWidget);
    expect(find.text('Ảnh này chụp ở đâu?'), findsNothing);
    expect(find.text('Các cuộc trò chuyện'), findsNothing);
    expect(find.byTooltip('Các cuộc trò chuyện'), findsNothing);
    expect(find.textContaining('lượt'), findsNothing);
    expect(_sendEnabled(tester), isFalse);

    await _type(tester, 'Đi đâu?');
    expect(_sendEnabled(tester), isTrue);
  });

  testWidgets('TC-T121-12: theo chuyến có tiêu đề điểm đến, ba gợi ý, ô nhập "Nhờ La Cà sửa lịch"', (tester) async {
    final host = _Host();
    await host.pump(tester, const AssistantScreen(tripId: 't1', destinationName: 'Đà Lạt'));

    expect(find.text('Chuyến Đà Lạt, bạn muốn đổi gì?'), findsOneWidget);
    expect(find.text('Ngày 2 bắt đầu muộn hơn'), findsOneWidget);
    expect(find.text('Đổi quán ăn ngày 1'), findsOneWidget);
    expect(find.text('Ngày 2 đi nhẹ hơn'), findsOneWidget);
    expect(find.text('Nhờ La Cà sửa lịch'), findsOneWidget);

    await tester.tap(find.text('Ngày 2 bắt đầu muộn hơn'));
    await tester.pumpAndSettle();
    expect(host.repo.sent.single, (tripId: 't1', text: 'Ngày 2 bắt đầu muộn hơn'));
  });

  testWidgets('TC-T121-13: bấm gợi ý thì hiện câu bên phải và "La Cà đang nghĩ"; nút gửi mờ; vẫn quay lại được', (
    tester,
  ) async {
    final host = _Host();
    await host.pump(tester, const AssistantScreen());

    await tester.tap(find.text('Gợi ý nơi đi cuối tuần'));
    await tester.pumpAndSettle();

    expect(find.text('Gợi ý nơi đi cuối tuần'), findsOneWidget);
    expect(find.text('La Cà đang nghĩ'), findsOneWidget);
    await _type(tester, 'Câu nữa');
    expect(_sendEnabled(tester), isFalse);

    await tester.tap(find.byTooltip(L10n.back));
    await tester.pumpAndSettle();
    expect(find.byType(AssistantScreen), findsNothing);
  });

  testWidgets('TC-T121-14: trả lời có thẻ nơi đi: thấy tên và lý do, không "Lên lịch"; chạm thẻ mở RD-06', (
    tester,
  ) async {
    final host = _Host();
    host.repo.fetchReplies.add(
      Ok(
        _reply(
          AssistantReplyStatus.completed,
          text: 'Cuối năm hợp đi ba nơi này.',
          places: const [
            AssistantPlaceSuggestion(
              placeId: 'p-hxh',
              name: 'Hồ Xuân Hương',
              type: SuggestedPlaceType.attraction,
              reason: 'Đi dạo buổi sáng',
            ),
          ],
        ),
      ),
    );
    await host.pump(tester, const AssistantScreen());
    await tester.tap(find.text('Gợi ý nơi đi cuối tuần'));
    await tester.pumpAndSettle();
    await host.poll(tester);

    expect(find.text('Cuối năm hợp đi ba nơi này.'), findsOneWidget);
    expect(find.text('Hồ Xuân Hương'), findsOneWidget);
    expect(find.text('Đi dạo buổi sáng'), findsOneWidget);
    expect(find.text('Lên lịch'), findsNothing);

    await tester.tap(find.text('Hồ Xuân Hương'));
    await tester.pumpAndSettle();
    expect(host.navigator.placeIds, ['p-hxh']);
  });

  testWidgets('TC-T121-15: theo chuyến, unsupported: đúng câu máy chủ và ba gợi ý theo chuyến', (tester) async {
    const text = 'Mình chưa làm được việc này nên lịch trình vẫn giữ nguyên. Bạn thử nhờ mình như bên dưới nhé.';
    final host = _Host();
    host.repo.fetchReplies.add(Ok(_reply(AssistantReplyStatus.unsupported, text: text)));
    await host.pump(tester, const AssistantScreen(tripId: 't1', destinationName: 'Hội An'));
    await _type(tester, 'Đặt vé máy bay giúp mình');
    await _tapSend(tester);
    await host.poll(tester);

    expect(find.text(text), findsOneWidget);
    expect(find.text('Ngày 2 bắt đầu muộn hơn'), findsOneWidget);
    expect(find.text('Đổi quán ăn ngày 1'), findsOneWidget);
    expect(find.text('Ngày 2 đi nhẹ hơn'), findsOneWidget);

    await tester.tap(find.text('Đổi quán ăn ngày 1'));
    await tester.pumpAndSettle();
    expect(host.repo.sent.last.text, 'Đổi quán ăn ngày 1');
  });

  testWidgets('TC-T121-16: gửi mất mạng: thanh báo có "Thử lại", ô nhập giữ nguyên câu', (tester) async {
    final host = _Host();
    host.repo.sendReplies.add(const Err(OfflineFailure()));
    await host.pump(tester, const AssistantScreen());
    await _type(tester, 'Gợi ý nơi đi cuối tuần');
    await _tapSend(tester);

    expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Gợi ý nơi đi cuối tuần');

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(host.repo.sent, hasLength(2));
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty, reason: 'gửi được thì xoá ô');
  });

  testWidgets('TC-T121-17: 429 thay ô nhập bằng La Cà ngủ và câu của lỗi; tin cũ vẫn hiện', (tester) async {
    final host = _Host();
    host.repo.fetchReplies.add(Ok(_reply(AssistantReplyStatus.completed, text: 'Đây là ba nơi.')));
    host.repo.sendReplies.addAll([
      const Ok(AssistantSendReceipt(conversationId: 'c1', userMessageId: 'u1', replyId: 'r1')),
      const Err(ApiFailure(code: 'ASSISTANT_QUOTA_EXCEEDED', messageVi: 'Hết lượt hôm nay. Ngày mai bạn hỏi tiếp nhé.')),
    ]);
    await host.pump(tester, const AssistantScreen());
    await _type(tester, 'Câu đầu');
    await _tapSend(tester);
    await host.poll(tester);
    await _type(tester, 'Câu hai');
    await _tapSend(tester);

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Hết lượt hôm nay. Ngày mai bạn hỏi tiếp nhé.'), findsOneWidget);
    expect(find.text('Bạn vẫn tự sửa lịch trình được.'), findsOneWidget);
    expect(find.text('Đây là ba nơi.'), findsOneWidget);
    expect(find.textContaining('lượt còn'), findsNothing);
  });

  testWidgets('trả lời failed có nút Thử lại gửi lại câu', (tester) async {
    final host = _Host();
    host.repo.fetchReplies.add(Ok(_reply(AssistantReplyStatus.failed)));
    await host.pump(tester, const AssistantScreen());
    await _type(tester, 'lỗi hệ thống');
    await _tapSend(tester);
    await host.poll(tester);

    expect(find.text('La Cà chưa trả lời được câu này. Bạn thử lại nhé.'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(host.repo.sent.map((s) => s.text), ['lỗi hệ thống', 'lỗi hệ thống']);
  });

  testWidgets('cỡ chữ 130% không tràn bố cục', (tester) async {
    final host = _Host();
    host.repo.fetchReplies.add(
      Ok(
        _reply(
          AssistantReplyStatus.completed,
          text: 'Cuối năm hợp đi ba nơi này. Bạn thích nơi nào?',
          places: const [
            AssistantPlaceSuggestion(
              placeId: 'p1',
              name: 'Hồ Xuân Hương thật dài để thử xuống dòng',
              type: SuggestedPlaceType.dining,
              reason: 'Lý do khá dài để xem thẻ có tự cao lên khi chữ to hay không',
            ),
          ],
        ),
      ),
    );
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await host.pump(tester, const AssistantScreen());
    await tester.tap(find.text('Gợi ý nơi đi cuối tuần'));
    await tester.pumpAndSettle();
    await host.poll(tester);

    expect(tester.takeException(), isNull);
  });
}
