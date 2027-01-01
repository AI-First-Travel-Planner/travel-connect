// TASK-121 · TC-T121-11 → 17: màn RD-28 với repository giả, đồng hồ giả và navigator giả.
// TASK-122 · TC-T122-9 → 16: thẻ đề xuất thay đổi với `ProposalApplier` giả.
// TASK-124 · TC-T124-15 → 19, 22: Hoàn tác đề xuất trên snackbar.
// TASK-210 · TC-T210-5 → 7: đủ thông tin thì mở màn tạo chuyến điền sẵn.
// BUG-062: ảnh trên thẻ nơi đi.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/change_proposal.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/planned_trip.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/widgets/app_mascot.dart';
import 'package:travel_connect/core/widgets/motion_clock.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/assistant/state/assistant_chat_controller.dart';

import '../../support/fake_community_navigator.dart';

class _FakeRepo implements AssistantRepository {
  /// Các ca ở file này mở cuộc chưa có tin; lịch sử có tin ở `assistant_history_screen_test.dart` (TASK-208).
  @override
  Future<Result<AssistantHistory>> fetchHistory(String tripId, {String? before}) async => const Ok(AssistantHistory());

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
  final navigator = FakeCommunityNavigator();

  /// Giờ của Hoàn tác đề xuất (TASK-124 FR-T124-4).
  var now = DateTime(2026, 12, 27, 10);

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
          proposalClockProvider.overrideWithValue(() => now),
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

/// Giá trị RD-28 trả khi đóng.
Object? _popped;

/// Màn trước RD-28, để nút quay lại có chỗ về.
class _Launcher extends StatelessWidget {
  const _Launcher();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () async => _popped = await Navigator.of(context).push<Object?>(
          MaterialPageRoute<Object?>(builder: (_) => _screen),
        ),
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

  testWidgets('hình mở đầu cuộc mới nhún theo nhịp, cả hỏi chung lẫn theo chuyến', (tester) async {
    for (final screen in const [AssistantScreen(), AssistantScreen(tripId: 't1')]) {
      final host = _Host();
      await host.pump(tester, screen);
      expect(find.descendant(of: find.byType(MascotBob), matching: find.byType(Image)), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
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
    final thinking = tester.widget<AppMascot>(find.byType(AppMascot));
    expect((thinking.mood, thinking.motion), (MascotMood.think, MascotMotion.waiting));
    await _type(tester, 'Câu nữa');
    expect(_sendEnabled(tester), isFalse);

    await tester.tap(find.byTooltip(L10n.back));
    await tester.pumpAndSettle();
    expect(find.byType(AssistantScreen), findsNothing);
  });

  testWidgets('ba chấm nhấp nhô lần lượt trong lúc La Cà đang nghĩ', (tester) async {
    final host = _Host();
    await host.pump(tester, const AssistantScreen());
    MotionClock.debugLoops = true;
    addTearDown(() => MotionClock.debugLoops = false);

    await tester.tap(find.text('Gợi ý nơi đi cuối tuần'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final dots = find.text('•');
    expect(dots, findsNWidgets(3));
    List<double> tops() => [for (var i = 0; i < 3; i++) tester.getTopLeft(dots.at(i)).dy];

    final seen = <List<double>>[];
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      seen.add(tops());
    }
    expect(seen.any((t) => t.toSet().length > 1), isTrue, reason: 'các chấm lệch nhịp nhau');
    for (var i = 0; i < 3; i++) {
      expect(seen.map((t) => t[i]).toSet().length, greaterThan(1), reason: 'chấm $i có nhảy');
    }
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

  group('BUG-062 · ảnh trên thẻ nơi đi', () {
    final url = Uri.parse('https://cdn.example.com/hxh.jpg?sig=bi-mat');
    final photo = find.byWidgetPredicate((w) => w is Image && w.image == NetworkImage(url.toString()));
    final typeIcon = find.byWidgetPredicate((w) => w is Icon && w.icon == AppIcons.mapTrifold && w.size == 32);

    setUpAll(() => registerFallbackValue(Uri()));
    setUp(() {
      imageCache.clear();
      imageCache.clearLiveImages();
    });
    tearDown(() => debugNetworkImageHttpClientProvider = null);

    Future<_Host> open(WidgetTester tester, {Uri? photoUrl}) async {
      final host = _Host();
      host.repo.fetchReplies.add(
        Ok(
          _reply(
            AssistantReplyStatus.completed,
            text: 'Cuối năm hợp đi nơi này.',
            places: [
              AssistantPlaceSuggestion(
                placeId: 'p-hxh',
                name: 'Hồ Xuân Hương',
                type: SuggestedPlaceType.attraction,
                reason: 'Đi dạo buổi sáng',
                photoUrl: photoUrl,
              ),
            ],
          ),
        ),
      );
      await host.pump(tester, const AssistantScreen());
      await tester.tap(find.text('Gợi ý nơi đi cuối tuần'));
      await tester.pumpAndSettle();
      await host.poll(tester);
      return host;
    }

    Future<void> settle(WidgetTester tester) async {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
    }

    testWidgets('đang tải là biểu tượng, tải xong là ảnh phủ kín khung; chạm ảnh mở RD-06', (tester) async {
      final client = _imageClient(HttpStatus.ok);
      debugNetworkImageHttpClientProvider = () => client;
      final host = await open(tester, photoUrl: url);
      expect(photo, findsOneWidget);
      expect(typeIcon, findsOneWidget, reason: 'chưa giải mã xong');

      await settle(tester);
      expect(typeIcon, findsNothing, reason: 'ảnh đã hiện');
      expect(tester.getSize(photo), const Size(200, 96));
      expect(tester.widget<Image>(photo).fit, BoxFit.cover);

      await tester.tap(photo);
      await tester.pumpAndSettle();
      expect(host.navigator.placeIds, ['p-hxh']);
      debugNetworkImageHttpClientProvider = null;
    });

    testWidgets('ảnh tải lỗi: về biểu tượng, lỗi có URL ký không vào FlutterError.onError', (tester) async {
      final client = _imageClient(HttpStatus.forbidden);
      debugNetworkImageHttpClientProvider = () => client;
      final errors = <FlutterErrorDetails>[];
      final old = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        await open(tester, photoUrl: url);
        await settle(tester);
      } finally {
        FlutterError.onError = old;
      }

      verify(() => client.getUrl(url)).called(1);
      expect(errors, isEmpty);
      expect(typeIcon, findsOneWidget);
      debugNetworkImageHttpClientProvider = null;
    });

    testWidgets('không có ảnh: biểu tượng theo loại nơi', (tester) async {
      await open(tester);

      expect(find.byWidgetPredicate((w) => w is Image && w.image is NetworkImage), findsNothing);
      expect(typeIcon, findsOneWidget);
    });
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

  group('lên lịch qua chat (TASK-210)', () {
    PlannedTrip plan(int budget) => PlannedTrip(
      destinations: const [(id: 'd-vt', name: 'Vũng Tàu')],
      startDate: DateTime(2027, 1, 8),
      endDate: DateTime(2027, 1, 10),
      budgetVnd: budget,
    );
    Result<AssistantReply> answer(String? text, {PlannedTrip? plan, bool planning = false}) => Ok(
      AssistantReply(
        id: 'r1',
        conversationId: 'c1',
        status: AssistantReplyStatus.completed,
        text: text,
        plannedTrip: plan,
        isPlanningTrip: planning || plan != null,
      ),
    );
    final again = find.widgetWithText(OutlinedButton, 'Xem lại thông tin chuyến');

    testWidgets('TC-T210-5: đủ thông tin thì tự mở đúng một lần; nút dưới câu mở lại', (tester) async {
      final host = _Host();
      final ready = plan(5000000);
      host.repo.fetchReplies.add(answer('Mình gom đủ rồi.', plan: ready));
      await host.pump(tester, const AssistantScreen());
      await _type(tester, '5 triệu');
      await _tapSend(tester);
      expect(host.navigator.calls, isEmpty);
      await _type(tester, 'gõ dở');
      expect(tester.testTextInput.isVisible, isTrue);
      await host.poll(tester);

      expect(host.navigator.calls, ['planned-trip']);
      expect(find.text('gõ dở'), findsOneWidget);
      expect(host.navigator.plans.single, same(ready));
      expect(tester.testTextInput.isVisible, isFalse, reason: 'bàn phím đóng trước khi mở');
      expect(find.text('Mình gom đủ rồi.'), findsOneWidget);

      await _type(tester, 'gõ thêm');
      expect(host.navigator.calls, hasLength(1));

      expect(tester.getSize(again).height, greaterThanOrEqualTo(48));
      await tester.tap(again);
      await tester.pumpAndSettle();
      expect(host.navigator.plans, [same(ready), same(ready)]);
    });

    testWidgets('TC-T210-6: đang có màn khác nằm trên thì đợi chat hiện lại rồi mở một lần', (tester) async {
      final host = _Host();
      host.repo.fetchReplies.add(answer('Mình gom đủ rồi.', plan: plan(5000000)));
      await host.pump(tester, const AssistantScreen());
      await _type(tester, '5 triệu');
      await _tapSend(tester);

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      Future<void> cover() async {
        navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('màn khác'))));
        await tester.pumpAndSettle();
      }

      await cover();
      await host.poll(tester);
      expect(host.navigator.calls, isEmpty);

      navigator.pop();
      await tester.pumpAndSettle();
      expect(host.navigator.calls, ['planned-trip']);

      await cover();
      navigator.pop();
      await tester.pumpAndSettle();
      expect(host.navigator.calls, hasLength(1));
    });

    testWidgets('TC-T210-6: câu trả lời về lúc chat đang đóng thì không mở', (tester) async {
      final host = _Host();
      host.repo.fetchReplies.add(answer('Mình gom đủ rồi.', plan: plan(5000000)));
      await host.pump(tester, const Scaffold(body: Text('Trang chủ')));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(MaterialPageRoute<void>(builder: (_) => const AssistantScreen()));
      await tester.pumpAndSettle();
      await _type(tester, '5 triệu');
      await _tapSend(tester);

      navigator.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(AssistantScreen), findsOneWidget, reason: 'đang trượt ra');
      await host.poll(tester);
      await tester.pumpAndSettle();

      expect(find.byType(AssistantScreen), findsNothing);
      expect(host.navigator.calls, isEmpty);
    });

    testWidgets('TC-T210-7: chưa đủ thì không nút, không mở; hai câu đủ thì một nút ở câu sau', (tester) async {
      final host = _Host();
      final last = plan(7000000);
      host.repo.fetchReplies.addAll([
        answer('Bạn định chi bao nhiêu?'),
        answer('Mình gom đủ rồi.', plan: plan(5000000)),
        answer('Đã đổi ngân sách.', plan: last),
      ]);
      await host.pump(tester, const AssistantScreen());
      Future<void> ask(String text) async {
        await _type(tester, text);
        await _tapSend(tester);
        await host.poll(tester);
      }

      await ask('thứ Sáu tuần sau');
      expect(again, findsNothing);
      expect(host.navigator.calls, isEmpty);

      await ask('5 triệu');
      await ask('à 7 triệu');
      expect(host.navigator.calls, hasLength(2));
      expect(again, findsOneWidget);
      expect(
        tester.getTopLeft(again).dy,
        greaterThan(tester.getBottomLeft(find.text('Đã đổi ngân sách.')).dy),
      );
      await tester.tap(again);
      await tester.pumpAndSettle();
      expect(host.navigator.plans.last, same(last));
    });

    testWidgets('TC-T210-7b: nói chuyện khác thì còn nút; gom lại chưa đủ thì hết nút', (tester) async {
      final host = _Host();
      host.repo.fetchReplies.addAll([
        answer(null, plan: plan(5000000)),
        answer('Vũng Tàu tháng này nắng.'),
        answer('Bạn muốn đổi sang ngày nào?', planning: true),
      ]);
      await host.pump(tester, const AssistantScreen());
      Future<void> ask(String text) async {
        await _type(tester, text);
        await _tapSend(tester);
        await host.poll(tester);
      }

      await ask('5 triệu');
      expect(again, findsOneWidget, reason: 'câu trả lời không có chữ vẫn có nút');
      await ask('trời thế nào?');
      expect(again, findsOneWidget);
      await ask('đổi ngày nhé');
      expect(again, findsNothing);
      expect(host.navigator.calls, hasLength(1));
    });
  });

  group('thẻ đề xuất (TASK-122)', () {
    Future<(_Host, _Applier)> ask(WidgetTester tester, ChangeProposal proposal, {bool withApplier = true}) async {
      final host = _Host();
      final applier = _Applier();
      host.repo.fetchReplies.add(
        Ok(
          AssistantReply(
            id: 'r1',
            conversationId: 'c1',
            status: AssistantReplyStatus.completed,
            text: 'Dời ngày 2 muộn hơn 1 giờ nhé?',
            proposal: proposal,
          ),
        ),
      );
      await host.pump(
        tester,
        AssistantScreen(tripId: 't1', destinationName: 'Đà Lạt', applier: withApplier ? applier : null),
      );
      await _type(tester, 'Ngày 2 bắt đầu muộn hơn');
      await _tapSend(tester);
      await host.poll(tester);
      return (host, applier);
    }

    Finder accept() => find.widgetWithText(FilledButton, 'Đồng ý');

    Future<void> tapAccept(WidgetTester tester) async {
      await tester.ensureVisible(accept());
      await tester.tap(accept());
      await tester.pumpAndSettle();
    }

    testWidgets('TC-T122-9: thẻ có tiêu đề, giờ cũ gạch ngang, giờ mới đậm, dòng tiền, hai nút; chưa áp dụng', (
      tester,
    ) async {
      final (_, applier) = await ask(tester, _proposal(difference: -150000));

      expect(find.text('Dời ngày 2 muộn hơn 1 giờ nhé?'), findsOneWidget);
      expect(find.text('Đề xuất thay đổi'), findsOneWidget);
      expect(find.text('Hồ Xuân Hương'), findsOneWidget);
      expect(tester.widget<Text>(find.text('08:00')).style?.decoration, TextDecoration.lineThrough);
      expect(tester.widget<Text>(find.text('09:00')).style?.fontWeight, FontWeight.w700);
      expect(find.text('Bớt 150.000 đ, ước tính'), findsOneWidget);
      expect(find.text('Giữ nguyên'), findsOneWidget);
      expect(accept(), findsOneWidget);
      expect(applier.calls, 0);
      expect(find.bySemanticsLabel(RegExp('trước: 08:00, sau: 09:00')), findsOneWidget);
    });

    testWidgets('dòng tiền dương "Thêm …"; bằng 0 thì ẩn', (tester) async {
      await ask(tester, _proposal(difference: 200000));
      expect(find.text('Thêm 200.000 đ, ước tính'), findsOneWidget);
    });

    testWidgets('chênh lệch bằng 0 thì không có dòng tiền', (tester) async {
      await ask(tester, _proposal(difference: 0));
      expect(find.textContaining('ước tính'), findsNothing);
      expect(find.textContaining('Chênh lệch'), findsNothing);
    });

    testWidgets('TC-T122-10: chênh lệch null → "chưa xác định", không hiện 0 đ; cảnh báo giờ mở cửa', (tester) async {
      await ask(tester, _proposal(difference: null, hoursUnknown: true));

      expect(find.text('Chênh lệch: chưa xác định'), findsOneWidget);
      expect(find.text('Hồ Xuân Hương: chưa có giờ mở cửa — hãy kiểm tra trước khi đi'), findsOneWidget);
      expect(find.textContaining('0 đ'), findsNothing);
    });

    testWidgets('TC-T122-11: Đồng ý → "Đã đổi lịch trình", nút Xem lịch trình, snackbar không có Hoàn tác', (
      tester,
    ) async {
      final (_, applier) = await ask(tester, _proposal());
      applier.results.add(ProposalApplied(const _Handle(), DateTime(2026, 12, 29)));

      await tapAccept(tester);

      expect(applier.calls, 1);
      expect(find.text('Đã đổi lịch trình'), findsNWidgets(2), reason: 'tiêu đề thẻ và snackbar');
      expect(find.text('Xem lịch trình'), findsOneWidget);
      expect(accept(), findsNothing);
      expect(find.text('Giữ nguyên'), findsNothing);
      expect(find.text('Hoàn tác'), findsNothing);
    });

    testWidgets('Xem lịch trình đóng RD-28 và trả ngày có thay đổi đầu tiên', (tester) async {
      final (_, applier) = await ask(tester, _proposal());
      applier.results.add(ProposalApplied(const _Handle(), DateTime(2026, 12, 29)));
      await tapAccept(tester);
      _popped = null;

      await tester.tap(find.text('Xem lịch trình'));
      await tester.pumpAndSettle();

      expect(find.byType(AssistantScreen), findsNothing);
      expect(_popped, DateTime(2026, 12, 29));
    });

    testWidgets('TC-T122-12: Giữ nguyên → "Lịch trình giữ nguyên", không còn nút, không gọi applier', (tester) async {
      final (_, applier) = await ask(tester, _proposal());

      await tester.ensureVisible(find.text('Giữ nguyên'));
      await tester.tap(find.text('Giữ nguyên'));
      await tester.pumpAndSettle();

      expect(find.text('Lịch trình giữ nguyên'), findsOneWidget);
      expect(find.text('Giữ nguyên'), findsNothing);
      expect(accept(), findsNothing);
      expect(applier.calls, 0);
    });

    testWidgets('TC-T122-13: ProposalConflict → snackbar "Lịch trình đã khác…", thẻ giữ nguyên', (tester) async {
      final (_, applier) = await ask(tester, _proposal());
      applier.results.add(const ProposalConflict());

      await tapAccept(tester);

      expect(find.text('Lịch trình đã khác lúc đề xuất. Bạn nhờ La Cà lại nhé'), findsOneWidget);
      expect(find.text('Lịch trình giữ nguyên'), findsOneWidget);
      expect(accept(), findsNothing);
    });

    testWidgets('ProposalExpired lúc lưu → snackbar quá giờ, thẻ giữ nguyên', (tester) async {
      final (_, applier) = await ask(tester, _proposal());
      applier.results.add(const ProposalExpired());

      await tapAccept(tester);

      expect(find.text('Đề xuất này đã quá giờ. Bạn nhờ La Cà lại nhé'), findsOneWidget);
      expect(find.text('Lịch trình giữ nguyên'), findsOneWidget);
    });

    testWidgets('TC-T122-14: isExpired → Đồng ý mờ, có dòng quá giờ; Giữ nguyên vẫn bấm được', (tester) async {
      final (_, applier) = await ask(tester, _proposal(expired: true));

      expect(tester.widget<FilledButton>(accept()).onPressed, isNull);
      expect(find.text('Đề xuất này đã quá giờ. Bạn nhờ La Cà lại nhé'), findsOneWidget);
      await tester.tap(accept(), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(applier.calls, 0);
      expect(find.text('Giữ nguyên'), findsOneWidget);
    });

    testWidgets('TC-T122-15: mất mạng → snackbar, thẻ còn hai nút; Đồng ý lại thì gọi apply lần hai', (tester) async {
      final (_, applier) = await ask(tester, _proposal());
      applier.results
        ..add(const ProposalFailed(OfflineFailure()))
        ..add(ProposalApplied(const _Handle(), null));

      await tapAccept(tester);

      expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
      expect(find.text('Giữ nguyên'), findsOneWidget);
      expect(accept(), findsOneWidget);

      await tapAccept(tester);
      expect(applier.calls, 2);
      expect(applier.received.toSet(), hasLength(1), reason: 'cùng một đề xuất');
    });

    testWidgets('lỗi 4xx → snackbar câu của máy chủ, thẻ còn hai nút', (tester) async {
      final (_, applier) = await ask(tester, _proposal());
      applier.results.add(
        const ProposalFailed(ApiFailure(code: 'ITINERARY_VALIDATION_FAILED', messageVi: 'Nơi này không xếp được.')),
      );

      await tapAccept(tester);

      expect(find.text('Nơi này không xếp được.'), findsOneWidget);
      expect(accept(), findsOneWidget);
    });

    testWidgets('ProposalBusy → snackbar đang lưu, thẻ còn hai nút', (tester) async {
      final (_, applier) = await ask(tester, _proposal());
      applier.results.add(const ProposalBusy());

      await tapAccept(tester);

      expect(find.text('Lịch trình đang được lưu. Bạn thử lại sau một chút nhé.'), findsOneWidget);
      expect(accept(), findsOneWidget);
      expect(find.text('Giữ nguyên'), findsOneWidget);
    });

    testWidgets('đang áp dụng: hai nút mờ, bấm thêm không gọi apply lần hai', (tester) async {
      final (_, applier) = await ask(tester, _proposal());
      final gate = Completer<ProposalApplyResult>();
      applier.pending = gate;

      await tester.ensureVisible(accept());
      await tester.tap(accept());
      await tester.pump();

      expect(tester.widget<FilledButton>(accept()).onPressed, isNull);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Giữ nguyên')).onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(accept(), warnIfMissed: false);
      gate.complete(ProposalApplied(const _Handle(), null));
      await tester.pumpAndSettle();
      expect(applier.calls, 1);
    });

    testWidgets('TC-T122-16: cuộc hỏi chung (không có applier) nhận proposal → chỉ có chữ, không có thẻ', (tester) async {
      await ask(tester, _proposal(), withApplier: false);

      expect(find.text('Dời ngày 2 muộn hơn 1 giờ nhé?'), findsOneWidget);
      expect(find.text('Đề xuất thay đổi'), findsNothing);
      expect(accept(), findsNothing);
    });

    testWidgets('dòng theo từng loại thay đổi (§4)', (tester) async {
      await ask(tester, _proposal(changes: _everyKind()));

      for (final text in [
        'Chùa Cầu',
        '28/12',
        '29/12',
        'Hồ Xuân Hương',
        'Biển An Bàng',
        'Thêm Phố cổ',
        '29/12 15:00',
        'Bỏ Chợ đêm',
        'Quán ăn trưa',
        'Cao lầu Cô Sáu',
        'Mì Quảng Chú Năm',
        'Cà phê',
        'chưa chọn',
        'Quán ăn tối',
        'bỏ quán',
        'Chỗ ở',
        'Khách sạn Cũ',
        'Khách sạn Mới',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
    });

    testWidgets('thẻ đề xuất ở cỡ chữ 130% không tràn', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await ask(tester, _proposal(difference: null, hoursUnknown: true, changes: _everyKind()));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(accept()).height, greaterThanOrEqualTo(48));
    });

    group('Hoàn tác (TASK-124)', () {
      Finder undo() => find.widgetWithText(SnackBarAction, 'Hoàn tác');

      /// Hỏi, Đồng ý thành công với handle còn Hoàn tác tới 5 giây sau [_Host.now].
      Future<(_Host, _Applier)> accepted(WidgetTester tester) async {
        final (host, applier) = await ask(tester, _proposal());
        applier.results.add(ProposalApplied(_Handle(host.now.add(const Duration(seconds: 5))), DateTime(2026, 12, 29)));
        await tapAccept(tester);
        return (host, applier);
      }

      Future<void> tapUndo(WidgetTester tester) async {
        await tester.tap(undo());
        await tester.pumpAndSettle();
      }

      testWidgets('TC-T124-15: bấm Hoàn tác → snackbar đóng, thẻ giữ tới khi xong; xong thì "Lịch trình giữ nguyên"', (
        tester,
      ) async {
        final (_, applier) = await accepted(tester);
        expect(undo(), findsOneWidget);
        final gate = Completer<ProposalUndoResult>();
        applier.undoPending = gate;

        await tapUndo(tester);

        expect(undo(), findsNothing);
        expect(find.byType(SnackBar), findsNothing);
        expect(find.text('Đã đổi lịch trình'), findsOneWidget, reason: 'chỉ còn tiêu đề thẻ');
        gate.complete(const ProposalUndone());
        await tester.pumpAndSettle();

        expect(find.text('Lịch trình giữ nguyên'), findsOneWidget);
        expect(find.text('Xem lịch trình'), findsNothing);
        expect(accept(), findsNothing);
        expect(find.text('Giữ nguyên'), findsNothing);
        expect(find.text('Đã hoàn tác'), findsOneWidget);
        expect(applier.undoCalls, 1);
      });

      testWidgets('TC-T124-16: ProposalUndoConflict → snackbar xung đột; thẻ còn "Đã đổi lịch trình", Xem lịch trình', (
        tester,
      ) async {
        final (_, applier) = await accepted(tester);
        applier.undoResults.add(const ProposalUndoConflict());

        await tapUndo(tester);

        expect(find.text('Lịch trình vừa được sửa ở thiết bị khác. Vui lòng tải lại.'), findsOneWidget);
        expect(find.text('Đã đổi lịch trình'), findsOneWidget);
        expect(find.text('Xem lịch trình'), findsOneWidget);
        expect(undo(), findsNothing);
      });

      testWidgets('TC-T124-17: mất mạng khi còn 3 giây → snackbar mất mạng kèm Hoàn tác sống 3 giây; bấm lại gọi undo lần hai', (
        tester,
      ) async {
        final (host, applier) = await accepted(tester);
        applier.undoResults
          ..add(const ProposalUndoFailed(OfflineFailure()))
          ..add(const ProposalUndone());
        host.now = host.now.add(const Duration(seconds: 2));

        await tapUndo(tester);

        expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
        expect(undo(), findsOneWidget);
        expect(tester.widget<SnackBar>(find.byType(SnackBar)).duration, const Duration(seconds: 3));
        await tapUndo(tester);
        expect(applier.undoCalls, 2);
        expect(find.text('Lịch trình giữ nguyên'), findsOneWidget);
      });

      testWidgets('5xx khi đã hết hạn → snackbar lỗi chung, không kèm Hoàn tác', (tester) async {
        final (host, applier) = await accepted(tester);
        applier.undoResults.add(const ProposalUndoFailed(ServerFailure()));
        host.now = host.now.add(const Duration(seconds: 6));

        await tapUndo(tester);

        expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);
        expect(undo(), findsNothing);
      });

      testWidgets('ProposalUndoBusy → snackbar đang lưu kèm Hoàn tác', (tester) async {
        final (_, applier) = await accepted(tester);
        applier.undoResults.add(const ProposalUndoBusy());

        await tapUndo(tester);

        expect(find.text('Lịch trình đang được lưu. Bạn thử lại sau một chút nhé.'), findsOneWidget);
        expect(undo(), findsOneWidget);
      });

      testWidgets('TC-T124-18: không bấm gì, qua 5 giây → không còn Hoàn tác', (tester) async {
        await accepted(tester);
        expect(undo(), findsOneWidget);

        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();

        expect(undo(), findsNothing);
        expect(find.text('Xem lịch trình'), findsOneWidget);
      });

      testWidgets('TC-T124-19: handle không có bản trước → snackbar "Đã đổi lịch trình" không có Hoàn tác', (tester) async {
        final (_, applier) = await ask(tester, _proposal());
        applier.results.add(ProposalApplied(const _Handle(), DateTime(2026, 12, 29)));

        await tapAccept(tester);

        expect(find.text('Đã đổi lịch trình'), findsNWidgets(2));
        expect(undo(), findsNothing);
      });

      testWidgets('TC-T124-22: ProposalUndoRejected → snackbar câu của máy chủ, không Hoàn tác; thẻ giữ', (tester) async {
        final (_, applier) = await accepted(tester);
        applier.undoResults.add(
          const ProposalUndoRejected(ApiFailure(code: 'ITINERARY_VALIDATION_FAILED', messageVi: 'X')),
        );

        await tapUndo(tester);

        expect(find.text('X'), findsOneWidget);
        expect(undo(), findsNothing);
        expect(find.text('Đã đổi lịch trình'), findsOneWidget);
        expect(find.text('Xem lịch trình'), findsOneWidget);
      });
    });
  });
}

class _Handle extends AppliedProposalHandle {
  const _Handle([this.undoUntil]);

  @override
  final DateTime? undoUntil;
}

class _Applier implements ProposalApplier {
  final results = <ProposalApplyResult>[];
  final received = <ChangeProposal>[];
  Completer<ProposalApplyResult>? pending;
  var calls = 0;

  final undoResults = <ProposalUndoResult>[];
  Completer<ProposalUndoResult>? undoPending;
  var undoCalls = 0;

  @override
  int? get currentVersion => null;

  @override
  Future<ProposalUndoResult> undo(AppliedProposalHandle handle) {
    undoCalls++;
    final gate = undoPending;
    if (gate != null) {
      undoPending = null;
      return gate.future;
    }
    return Future.value(undoResults.removeAt(0));
  }

  @override
  Future<ProposalApplyResult> apply(ChangeProposal proposal) {
    calls++;
    received.add(proposal);
    final gate = pending;
    if (gate != null) {
      pending = null;
      return gate.future;
    }
    return Future.value(results.removeAt(0));
  }
}

ProposalPoint _at(int day, int start, String name) =>
    ProposalPoint(date: DateTime(2026, 12, day), startTime: start, endTime: start + 60, placeId: 'p-$name', placeName: name);

/// Ngày 29/12 Hồ Xuân Hương 08:00 → 09:00.
ChangeProposal _proposal({
  int? difference = -150000,
  bool expired = false,
  bool hoursUnknown = false,
  List<ProposalChange>? changes,
}) => ChangeProposal(
  baseVersion: 7,
  expiresAt: DateTime.utc(2026, 12, 28, 1),
  isExpired: expired,
  changes:
      changes ??
      [
        ProposalChange(
          kind: ProposalChangeKind.changeTime,
          activityId: 'a2',
          before: _at(29, 480, 'Hồ Xuân Hương'),
          after: _at(29, 540, 'Hồ Xuân Hương'),
          openingHoursUnknown: hoursUnknown,
        ),
      ],
  days: [
    ProposalDay(
      date: DateTime(2026, 12, 29),
      activities: const [ProposalActivity(id: 'a2', placeId: 'p2', startTime: 540, endTime: 660)],
    ),
  ],
  cost: ProposalCost(differenceVnd: difference),
);

List<ProposalChange> _everyKind() => [
  ProposalChange(kind: ProposalChangeKind.moveDay, activityId: 'a1', before: _at(28, 480, 'Chùa Cầu'), after: _at(29, 480, 'Chùa Cầu')),
  ProposalChange(
    kind: ProposalChangeKind.replacePlace,
    activityId: 'a2',
    before: _at(29, 600, 'Hồ Xuân Hương'),
    after: _at(29, 600, 'Biển An Bàng'),
  ),
  ProposalChange(kind: ProposalChangeKind.add, after: _at(29, 900, 'Phố cổ')),
  ProposalChange(kind: ProposalChangeKind.remove, activityId: 'a3', before: _at(29, 1200, 'Chợ đêm')),
  ProposalChange(
    kind: ProposalChangeKind.changeDining,
    before: ProposalPoint(date: DateTime(2026, 12, 29), placeName: 'Cao lầu Cô Sáu', meal: ProposalMealKind.lunch),
    after: ProposalPoint(date: DateTime(2026, 12, 29), placeName: 'Mì Quảng Chú Năm', meal: ProposalMealKind.lunch),
  ),
  ProposalChange(
    kind: ProposalChangeKind.changeDining,
    after: ProposalPoint(date: DateTime(2026, 12, 29), placeName: 'Cà phê Muối', meal: ProposalMealKind.cafe),
  ),
  ProposalChange(
    kind: ProposalChangeKind.changeDining,
    before: ProposalPoint(date: DateTime(2026, 12, 29), placeName: 'Bánh xèo Bà Dưỡng', meal: ProposalMealKind.dinner),
  ),
  const ProposalChange(
    kind: ProposalChangeKind.changeLodging,
    before: ProposalPoint(placeName: 'Khách sạn Cũ'),
    after: ProposalPoint(placeName: 'Khách sạn Mới'),
  ),
];

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _Client extends Mock implements HttpClient {}

class _Request extends Mock implements HttpClientRequest {}

class _Response extends Mock implements HttpClientResponse {}

class _Headers extends Mock implements HttpHeaders {}

/// Trả PNG 1×1 với mã [status] cho mọi địa chỉ.
HttpClient _imageClient(int status) {
  final response = _Response();
  when(() => response.statusCode).thenReturn(status);
  when(() => response.contentLength).thenReturn(_png.length);
  when(() => response.compressionState).thenReturn(HttpClientResponseCompressionState.notCompressed);
  when(
    () => response.listen(
      any(),
      onError: any(named: 'onError'),
      onDone: any(named: 'onDone'),
      cancelOnError: any(named: 'cancelOnError'),
    ),
  ).thenAnswer(
    (c) => Stream<List<int>>.value(_png).listen(
      c.positionalArguments.single as void Function(List<int>),
      onDone: c.namedArguments[#onDone] as void Function()?,
    ),
  );
  final request = _Request();
  when(() => request.headers).thenReturn(_Headers());
  when(request.close).thenAnswer((_) async => response);
  final client = _Client();
  when(() => client.getUrl(any())).thenAnswer((_) async => request);
  return client;
}
