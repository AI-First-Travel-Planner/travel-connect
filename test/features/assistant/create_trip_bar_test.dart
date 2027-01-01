// TASK-211 · TC-T211-6 → 14, 16 → 22: thanh Tạo chuyến ở cuộc hỏi chung với La Cà.
// BUG-048: thanh hiện, ẩn không làm lệch tin.
// BUG-054: đóng bàn phím thì giữ chỗ người dùng dừng tay.
// BUG-055: gõ thì ẩn thanh nhưng giữ chỗ trống, chiều cao nội dung không đổi theo bàn phím.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/partial_trip.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/planned_trip.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/assistant/presentation/create_trip_bar.dart';
import 'package:travel_connect/features/assistant/state/assistant_chat_controller.dart';

import '../../support/fake_community_navigator.dart';

const _daLat = (id: 'd-dl', name: 'Đà Lạt');
const _vungTau = (id: 'd-vt', name: 'Vũng Tàu');

final _plan = PlannedTrip(
  destinations: const [(id: 'd-dl', name: 'Đà Lạt')],
  startDate: DateTime(2027, 1, 8),
  endDate: DateTime(2027, 1, 10),
  budgetVnd: 5000000,
);

Result<AssistantReply> _reply({
  AssistantReplyStatus status = AssistantReplyStatus.completed,
  String? text = 'Trả lời.',
  PartialTrip? partial,
  PlannedTrip? plan,
  bool planning = false,
  List<AssistantPlaceSuggestion> places = const [],
}) => Ok(
  AssistantReply(
    id: 'r1',
    conversationId: 'c1',
    status: status,
    text: text,
    partialTrip: partial,
    plannedTrip: plan,
    isPlanningTrip: planning || partial != null || plan != null,
    placeSuggestions: places,
  ),
);

const _quota = ApiFailure(code: 'ASSISTANT_QUOTA_EXCEEDED', messageVi: 'Hết lượt hôm nay.');

class _Repo implements AssistantRepository {
  final sendReplies = <Result<AssistantSendReceipt>>[];
  final fetchReplies = <Result<AssistantReply>>[];

  /// Khác `null` thì `POST` bị giữ tới khi hoàn tất.
  Completer<void>? gate;

  @override
  Future<Result<AssistantSendReceipt>> send({
    String? conversationId,
    String? tripId,
    required String text,
    required String idempotencyKey,
  }) async {
    await gate?.future;
    return sendReplies.isNotEmpty
      ? sendReplies.removeAt(0)
      : const Ok(AssistantSendReceipt(conversationId: 'c1', userMessageId: 'u1', replyId: 'r1'));
  }

  @override
  Future<Result<AssistantReply>> fetchReply(String messageId) async => fetchReplies.removeAt(0);

  @override
  Future<Result<AssistantHistory>> fetchHistory(String tripId, {String? before}) async =>
      const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND'));
}

/// Hẹn giờ chỉ chạy khi [fire].
class _Timers {
  final _pending = <_Timer>[];

  Timer create(Duration d, void Function() run) {
    final timer = _Timer(run);
    _pending.add(timer);
    return timer;
  }

  void fire() {
    final due = _pending.where((t) => t.isActive).toList();
    _pending.clear();
    for (final timer in due) {
      timer.run();
    }
  }
}

class _Timer implements Timer {
  _Timer(this.run);

  final void Function() run;

  @override
  bool isActive = true;

  @override
  void cancel() => isActive = false;

  @override
  int get tick => 0;
}

/// Mở một màn thật, để kiểm bấm liên tiếp và quay lại.
class _PushingNavigator extends FakeCommunityNavigator {
  @override
  Future<void> openPartialTrip(BuildContext context, PartialTrip trip) async {
    await super.openPartialTrip(context, trip);
    if (!context.mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('RD-31'))));
  }
}

class _Host {
  _Host(this.tester, {FakeCommunityNavigator? navigator}) : navigator = navigator ?? FakeCommunityNavigator();

  final WidgetTester tester;
  final repo = _Repo();
  final timers = _Timers();
  final FakeCommunityNavigator navigator;

  Future<void> pump({Widget screen = const AssistantScreen(), Size size = const Size(390, 844), double scale = 1}) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          assistantRepositoryProvider.overrideWithValue(repo),
          assistantClockProvider.overrideWithValue(
            AssistantClock(now: () => DateTime.utc(2026, 12, 31, 3), createTimer: timers.create),
          ),
          communityNavigatorProvider.overrideWithValue(navigator),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await tester.pump();
  }

  /// Gửi một câu; chưa có câu trả lời.
  Future<void> send(String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('assistant-send')));
    await settle();
  }

  /// Câu trả lời của nhịp hỏi kế tiếp.
  Future<void> answer(Result<AssistantReply> reply) async {
    repo.fetchReplies.add(reply);
    timers.fire();
    await settle();
  }

  Future<void> ask(String text, Result<AssistantReply> reply) async {
    await send(text);
    await answer(reply);
  }

  /// Không dùng `pumpAndSettle`: La Cà và ba chấm chuyển động liên tục lúc chờ.
  Future<void> settle() async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}

final _bar = find.byType(CreateTripBar);
final _again = find.text('Xem lại thông tin chuyến');
final _button = find.descendant(of: _bar, matching: find.byType(AppButton));

Finder _inBar(String text) => find.descendant(of: _bar, matching: find.text(text));
bool _enabled(WidgetTester tester) => tester.widget<AppButton>(_button).onPressed != null;

void main() {
  testWidgets('TC-T211-6: chưa hỏi, đang chờ câu đầu thì không có thanh; có câu trả lời thì hiện', (tester) async {
    final host = _Host(tester);
    await host.pump();
    expect(_bar, findsNothing);
    await host.send('Lên lịch Đà Lạt, 2 người');
    expect(_bar, findsNothing);
    await host.answer(_reply());

    expect(_inBar('Đà Lạt'), findsOneWidget);
    expect(_inBar('2 người'), findsOneWidget);
    expect(_inBar('Tạo chuyến'), findsOneWidget);
    expect(tester.widget<PlaceImage>(find.descendant(of: _bar, matching: find.byType(PlaceImage))).name, 'dalat');
    await tester.tap(_button);
    await host.settle();
    expect(host.navigator.calls, ['partial-trip']);
    expect(host.navigator.partials.single.destinations.single.name, 'Đà Lạt');
    expect(host.navigator.partials.single.travelerCount, 2);
  });

  testWidgets('TC-T211-7: theo tripDraft gần nhất, null thì giữ bản trước', (tester) async {
    final host = _Host(tester);
    await host.pump();
    // Câu kể nhắc Huế: đã có `tripDraft` thì không đọc câu kể nữa.
    await host.ask('Huế hay Đà Lạt', _reply(partial: const PartialTrip(destinations: [_daLat])));
    expect(_inBar('Đà Lạt'), findsOneWidget);
    await host.ask('Ở đó lạnh không', _reply());
    expect(_inBar('Đà Lạt'), findsOneWidget);
    await host.ask('Đổi nơi', _reply(partial: const PartialTrip(destinations: [_vungTau], travelerCount: 4)));
    expect(_inBar('Vũng Tàu'), findsOneWidget);
    expect(_inBar('4 người'), findsOneWidget);
    expect(_inBar('Đà Lạt'), findsNothing);
  });

  for (final status in [AssistantReplyStatus.failed, AssistantReplyStatus.unsupported]) {
    testWidgets('TC-T211-8: câu trả lời ${status.name} thì thanh lấy từ câu người dùng', (tester) async {
      final host = _Host(tester);
      await host.pump();
      await host.ask('Đà Lạt, một mình', _reply(status: status, text: 'Mình chưa làm được.'));
      expect(_inBar('Đà Lạt'), findsOneWidget);
      expect(_inBar('1 người'), findsOneWidget);
      expect(_enabled(tester), isTrue);
    });
  }

  testWidgets('TC-T211-8: hết lượt ngay câu đầu thì đọc câu còn trong ô nhập', (tester) async {
    final host = _Host(tester);
    host.repo.sendReplies.add(const Err(_quota));
    await host.pump();
    await host.send('Đà Lạt, 2 người');

    expect(find.byType(TextField), findsNothing);
    expect(_inBar('Đà Lạt'), findsOneWidget);
    await tester.tap(_button);
    await host.settle();
    expect(host.navigator.partials.single.travelerCount, 2);
  });

  testWidgets('TC-T211-9: chưa nhắc nơi nào vẫn bấm được', (tester) async {
    final host = _Host(tester);
    await host.pump();
    await host.ask('đi biển cho mát', _reply());
    expect(_inBar('Chưa có nơi đến'), findsOneWidget);
    expect(_inBar('Chọn ở bước sau'), findsOneWidget);
    await tester.tap(_button);
    await host.settle();
    expect(host.navigator.partials.single.destinations, isEmpty);
  });

  testWidgets('TC-T211-10, 18: đủ thông tin thì nhường nút Xem lại; gom lại chưa đủ thì thanh hiện', (tester) async {
    final host = _Host(tester);
    await host.pump();
    await host.ask('Lên lịch Đà Lạt', _reply(plan: _plan, partial: const PartialTrip(destinations: [_daLat])));
    expect(_again, findsOneWidget);
    expect(_bar, findsNothing);

    await host.ask('Đổi sang Vũng Tàu', _reply(partial: const PartialTrip(destinations: [_vungTau])));
    expect(_again, findsNothing);
    expect(_inBar('Vũng Tàu'), findsOneWidget);
  });

  testWidgets('TC-T211-18: có nút Xem lại mà hết lượt thì vẫn không có thanh', (tester) async {
    final host = _Host(tester);
    await host.pump();
    await host.ask('Lên lịch Đà Lạt', _reply(plan: _plan, partial: const PartialTrip(destinations: [_daLat])));
    host.repo.sendReplies.add(const Err(_quota));
    await host.send('Hỏi thêm');
    expect(find.byType(TextField), findsNothing);
    expect(_again, findsOneWidget);
    expect(_bar, findsNothing);
  });

  testWidgets('TC-T211-11: mở bàn phím thì ẩn, đóng thì hiện lại', (tester) async {
    final host = _Host(tester);
    await host.pump();
    await host.ask('Đà Lạt', _reply());
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await host.settle();
    expect(_bar, findsNothing);
    tester.view.viewInsets = FakeViewPadding.zero;
    await host.settle();
    expect(_bar, findsOneWidget);
  });

  testWidgets('TC-T211-12: cuộc theo chuyến không có thanh', (tester) async {
    final host = _Host(tester);
    await host.pump(screen: const AssistantScreen(tripId: 't1', destinationName: 'Đà Lạt'));
    await host.settle();
    await host.ask('Đà Lạt có gì', _reply(partial: const PartialTrip(destinations: [_daLat])));
    expect(find.text('Trả lời.'), findsOneWidget);
    expect(_bar, findsNothing);
  });

  testWidgets('TC-T211-13: hai lệnh bấm liền nhau chỉ mở một màn', (tester) async {
    final host = _Host(tester, navigator: _PushingNavigator());
    await host.pump();
    await host.ask('Đà Lạt', _reply());
    final create = tester.widget<CreateTripBar>(_bar).onCreate!;
    create();
    await tester.idle();
    create();
    await host.settle();
    expect(host.navigator.partials, hasLength(1));
  });

  testWidgets('TC-T211-13: Enter hai lần liền chỉ mở một màn; quay lại thì cuộc trò chuyện còn', (tester) async {
    final host = _Host(tester, navigator: _PushingNavigator());
    await host.pump();
    await host.ask('Đà Lạt', _reply());
    Focus.of(tester.element(_inBar('Tạo chuyến'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await host.settle();
    expect(host.navigator.partials, hasLength(1));

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await host.settle();
    expect(find.text('Trả lời.'), findsOneWidget);
    expect(_inBar('Đà Lạt'), findsOneWidget);
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('TC-T211-14: khung 360×640, chữ $scale, ba nơi đến không tràn', (tester) async {
      final host = _Host(tester);
      await host.pump(size: const Size(360, 640), scale: scale);
      await host.ask('Huế rồi Đà Nẵng, Hội An, 4 người', _reply());

      expect(tester.takeException(), isNull);
      final names = _inBar('Huế, Đà Nẵng, Hội An');
      expect(names, findsOneWidget);
      expect(tester.getSize(_button).height, greaterThanOrEqualTo(48));
      final below = tester.getRect(_button).top >= tester.getRect(names).bottom;
      expect(below, scale > 1.2);
      if (below) expect(tester.getSize(_button).width, greaterThan(tester.getSize(_bar).width * 0.8));
    });
  }

  testWidgets('TC-T211-16: nút đọc kèm tên nơi đến, chưa có nơi thì chỉ đọc Tạo chuyến', (tester) async {
    final semantics = tester.ensureSemantics();
    final host = _Host(tester);
    await host.pump();
    await host.ask('đi chơi', _reply());
    expect(find.bySemanticsLabel('Tạo chuyến'), findsOneWidget);
    await host.ask('Đà Lạt', _reply());
    expect(
      tester.getSemantics(find.bySemanticsLabel('Tạo chuyến Đà Lạt')),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('TC-T211-17: đang chờ câu sau thì thanh còn, nút mờ', (tester) async {
    final host = _Host(tester);
    await host.pump();
    await host.ask('Đà Lạt', _reply());
    await host.send('Ăn gì ngon');
    expect(_inBar('Đà Lạt'), findsOneWidget);
    expect(_enabled(tester), isFalse);
    await tester.tap(_button, warnIfMissed: false);
    await host.settle();
    expect(host.navigator.calls, isEmpty);
    await host.answer(_reply());
    expect(_enabled(tester), isTrue);
  });

  testWidgets('TC-T211-17: đang gửi, chưa có 202 thì nút mờ; gửi mất mạng thì bấm lại được', (tester) async {
    final host = _Host(tester);
    await host.pump();
    await host.ask('Đà Lạt', _reply());
    final gate = host.repo.gate = Completer<void>();
    host.repo.sendReplies.add(const Err(OfflineFailure()));
    await host.send('Ăn gì ngon');
    expect(_enabled(tester), isFalse);
    gate.complete();
    await host.settle();
    expect(_enabled(tester), isTrue);
  });

  testWidgets('TC-T211-17: thử lại câu lỗi thì thanh không biến mất', (tester) async {
    final host = _Host(tester);
    await host.pump();
    await host.ask('Đà Lạt', _reply(status: AssistantReplyStatus.failed));
    await tester.tap(find.text('Thử lại'));
    await host.settle();
    expect(_bar, findsOneWidget);
    expect(_enabled(tester), isFalse);
    await host.answer(_reply());
    expect(_enabled(tester), isTrue);
  });

  testWidgets('TC-T211-19: mất mạng khi gửi câu đầu thì không có thanh, câu còn trong ô nhập', (tester) async {
    final host = _Host(tester);
    host.repo.sendReplies.add(const Err(OfflineFailure()));
    await host.pump();
    await host.send('Đà Lạt');
    expect(_bar, findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Đà Lạt');
  });

  testWidgets('TC-T211-20: hết lượt ở câu sau thì thanh giữ thông tin, nằm trên khối hết lượt', (tester) async {
    final host = _Host(tester);
    await host.pump();
    await host.ask('Lên lịch', _reply(partial: const PartialTrip(destinations: [_daLat])));
    host.repo.sendReplies.add(const Err(_quota));
    await host.send('Vũng Tàu thì sao');

    expect(_inBar('Đà Lạt'), findsOneWidget);
    expect(_enabled(tester), isTrue);
    expect(
      tester.getRect(_bar).bottom,
      lessThanOrEqualTo(tester.getRect(find.textContaining('Hết lượt hôm nay.')).top),
    );
  });

  testWidgets('TC-T211-20: hết lượt ở câu sau, La Cà chưa gom gì thì đọc câu còn trong ô nhập', (tester) async {
    final host = _Host(tester);
    await host.pump();
    await host.ask('Đà Lạt, 2 người', _reply());
    host.repo.sendReplies.add(const Err(_quota));
    await host.send('Thôi đi Vũng Tàu');
    expect(_inBar('Vũng Tàu'), findsOneWidget);
    expect(_inBar('2 người'), findsOneWidget);
  });

  testWidgets('TC-T211-21: nơi không có ảnh sẵn thì hiện biểu tượng ghim', (tester) async {
    final host = _Host(tester);
    await host.pump();
    await host.ask('Sa Pa', _reply());
    expect(_inBar('Sa Pa'), findsOneWidget);
    expect(find.descendant(of: _bar, matching: find.byType(PlaceImage)), findsNothing);
    expect(find.descendant(of: _bar, matching: find.byIcon(AppIcons.mapPin)), findsOneWidget);
  });

  testWidgets('TC-T211-22: bản đủ thông tin rồi bản sai dạng thì hết nút Xem lại, thanh theo bản đủ', (tester) async {
    final host = _Host(tester);
    await host.pump();
    await host.ask('Lên lịch', _reply(plan: _plan, partial: const PartialTrip(destinations: [_daLat])));
    await host.ask('Đổi ngày', _reply(planning: true));
    expect(_again, findsNothing);
    expect(_inBar('Đà Lạt'), findsOneWidget);
  });

  group('thanh không làm xê dịch tin đang đọc', () {
    final long = List.filled(60, 'Câu trả lời dài của La Cà.').join(' ');
    final scrollable = find.descendant(
      of: find.byKey(const ValueKey('assistant-messages')),
      matching: find.byType(Scrollable),
    );
    ScrollPosition position(WidgetTester tester) => tester.state<ScrollableState>(scrollable).position;

    /// Bàn phím trượt qua sáu khung hình, nhịp mở và nhịp đóng khác nhau như Android.
    Future<void> keyboard(WidgetTester tester, {required bool open}) async {
      for (final inset in open ? [60.0, 420.0, 660.0, 800.0, 870.0, 900.0] : [640.0, 460.0, 330.0, 220.0, 150.0, 0.0]) {
        tester.view.viewInsets = FakeViewPadding(bottom: inset);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('câu trả lời đầu dài: câu vừa hỏi vẫn ở đầu vùng tin khi thanh hiện ra', (tester) async {
      final host = _Host(tester);
      await host.pump(size: const Size(360, 640));
      await host.ask('Đà Lạt', _reply(text: long));

      expect(_bar, findsOneWidget);
      final top = tester.getRect(find.byKey(const ValueKey('assistant-messages'))).top;
      final question = find.descendant(
        of: find.byKey(const ValueKey('assistant-messages')),
        matching: find.text('Đà Lạt'),
      );
      expect(tester.getRect(question.first).top, greaterThanOrEqualTo(top));
    });

    testWidgets('đang đọc giữa chừng: mở rồi đóng bàn phím ba lần thì tin về đúng chỗ cũ', (tester) async {
      final host = _Host(tester);
      await host.pump(size: const Size(360, 640));
      await host.ask('Đà Lạt', _reply(text: long));
      position(tester).jumpTo(200);
      await tester.pump();
      for (var i = 0; i < 3; i++) {
        await keyboard(tester, open: true);
        expect(_bar, findsNothing);
        await keyboard(tester, open: false);
        expect(_bar, findsOneWidget);
      }
      expect(position(tester).pixels, moreOrLessEquals(200, epsilon: 1));
    });

    testWidgets('đang ở cuối: mở, đóng bàn phím vẫn thấy trọn tin cuối trên thanh', (tester) async {
      final host = _Host(tester);
      await host.pump(size: const Size(360, 640));
      await host.ask('Đà Lạt', _reply(text: long));
      position(tester).jumpTo(position(tester).maxScrollExtent);
      await tester.pump();
      double lastBottom() => tester.getRect(find.text(long)).bottom;
      expect(lastBottom(), lessThanOrEqualTo(tester.getRect(_bar).top));

      await keyboard(tester, open: true);
      expect(lastBottom(), lessThanOrEqualTo(tester.getRect(find.byType(TextField)).top));
      await keyboard(tester, open: false);
      expect(lastBottom(), lessThanOrEqualTo(tester.getRect(_bar).top));
    });
  });

  group('BUG-048', () {
    String answer(int sentences) => List.filled(sentences, 'Câu trả lời của La Cà.').join(' ');
    final messages = find.byKey(const ValueKey('assistant-messages'));
    ScrollPosition position(WidgetTester tester) =>
        tester.state<ScrollableState>(find.descendant(of: messages, matching: find.byType(Scrollable)).first).position;
    // Câu người dùng đứng trước; khoảng chừa ẩn của thanh ở cuối cũng có tên nơi đến.
    double topOf(WidgetTester tester, String text) =>
        tester.getRect(find.descendant(of: messages, matching: find.text(text)).first).top;

    Future<void> keyboard(WidgetTester tester, {required bool open}) async {
      // Bước cuối ngắn như Android: khung hình trước khi thanh hiện lại gần như đã đủ chiều cao.
      for (final inset in open ? [15.0, 240.0, 540.0, 780.0, 885.0, 900.0] : [660.0, 420.0, 210.0, 75.0, 15.0, 0.0]) {
        tester.view.viewInsets = FakeViewPadding(bottom: inset);
        await tester.pump(const Duration(milliseconds: 16));
      }
      // Đủ khung hình cho hoạt ảnh cuộn chạy hết, nếu có.
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    // Từ ngắn hơn một màn, vừa sát một màn, tới dài nhiều màn.
    for (final (length, scale) in [
      for (final n in [1, 7, 8, 9, 10, 11, 40]) (n, 1.0),
      for (final n in [2, 3, 4, 5, 40]) (n, 1.3),
    ]) {
      testWidgets('1: mở rồi đóng bàn phím mà không cuộn thì tin về đúng chỗ cũ, $length câu, chữ $scale', (
        tester,
      ) async {
        final host = _Host(tester);
        await host.pump(size: const Size(360, 640), scale: scale);
        await host.ask('Đà Lạt', _reply(text: answer(length)));
        final end = position(tester).maxScrollExtent;
        for (final start in {0.0, end / 2, end - 30, end}.where((p) => p >= 0)) {
          position(tester).jumpTo(start);
          await tester.pump();
          await keyboard(tester, open: true);
          expect(_bar, findsNothing);
          await keyboard(tester, open: false);
          expect(_bar, findsOneWidget);
          expect(position(tester).pixels, moreOrLessEquals(start, epsilon: 1), reason: 'đứng ở $start, cuối là $end');
        }
      });

      testWidgets('1: có trả lời lúc bàn phím mở rồi mới đóng thì câu vừa hỏi không khuất, $length câu, chữ $scale', (
        tester,
      ) async {
        final host = _Host(tester);
        await host.pump(size: const Size(360, 640), scale: scale);
        await keyboard(tester, open: true);
        await host.ask('Đà Lạt', _reply(text: answer(length)));
        await keyboard(tester, open: false);
        expect(_bar, findsOneWidget);
        expect(topOf(tester, 'Đà Lạt'), greaterThanOrEqualTo(tester.getRect(messages).top));
      });
    }

    for (final (length, scale) in [(1, 1.0), (40, 1.0), (1, 1.3), (40, 1.3)]) {
      testWidgets('2: thanh hiện cùng câu trả lời mới thì không che câu đó, câu vừa hỏi còn thấy, $length câu, chữ $scale', (
        tester,
      ) async {
        final host = _Host(tester);
        await host.pump(size: const Size(360, 640), scale: scale);
        await host.ask(
          'Lên lịch Đà Lạt',
          _reply(text: answer(30), plan: _plan, partial: const PartialTrip(destinations: [_daLat])),
        );
        expect(_bar, findsNothing);
        await host.ask(
          'Đổi sang Vũng Tàu',
          _reply(text: 'Mới. ${answer(length)}', partial: const PartialTrip(destinations: [_vungTau])),
        );

        final reply = tester.getRect(find.textContaining('Mới.'));
        final bar = tester.getRect(_bar);
        expect(reply.top, lessThan(bar.top - 40));
        if (length == 1) expect(reply.bottom, lessThanOrEqualTo(bar.top));
        final question = topOf(tester, 'Đổi sang Vũng Tàu') - tester.getRect(messages).top;
        expect(question, greaterThanOrEqualTo(0));
        // Câu trả lời dài thì câu hỏi lên sát đầu vùng tin, nhường hết chỗ cho câu trả lời.
        if (length == 40) expect(question, lessThan(40));
      });
    }

    for (final (length, scale) in [
      for (final n in [6, 7, 8, 9, 10, 40]) (n, 1.0),
      for (final n in [2, 3, 4, 5, 40]) (n, 1.3),
    ]) {
      testWidgets('đã tự cuộn tới cuối lúc bàn phím mở thì đóng lại vẫn thấy trọn tin cuối, $length câu, chữ $scale', (
        tester,
      ) async {
        final host = _Host(tester);
        await host.pump(size: const Size(360, 640), scale: scale);
        await host.ask('Đà Lạt', _reply(text: answer(length)));
        await keyboard(tester, open: true);
        await tester.drag(messages, const Offset(0, -4000));
        await host.settle();
        await keyboard(tester, open: false);
        expect(tester.getRect(find.text(answer(length))).bottom, lessThanOrEqualTo(tester.getRect(_bar).top));
      });

      testWidgets('đã tự cuộn về đầu lúc bàn phím mở thì đóng lại câu hỏi vẫn thấy, $length câu, chữ $scale', (
        tester,
      ) async {
        final host = _Host(tester);
        await host.pump(size: const Size(360, 640), scale: scale);
        await host.ask('Đà Lạt', _reply(text: answer(length)));
        await keyboard(tester, open: true);
        await tester.drag(messages, const Offset(0, 4000));
        await host.settle();
        await keyboard(tester, open: false);
        expect(topOf(tester, 'Đà Lạt'), greaterThanOrEqualTo(tester.getRect(messages).top));
      });
    }

    for (final (length, scale, ready) in [
      for (final n in [2, 40])
        for (final scale in [1.0, 1.3])
          for (final ready in [false, true]) (n, scale, ready),
    ]) {
      testWidgets('mở bàn phím lúc chờ, trả lời về, đóng lại thì thấy câu trả lời, '
          '$length câu, chữ $scale${ready ? ', đang có nút Xem lại' : ''}', (tester) async {
        final host = _Host(tester);
        await host.pump(size: const Size(360, 640), scale: scale);
        const partial = PartialTrip(destinations: [_daLat]);
        await host.ask('Lên lịch Đà Lạt', _reply(text: answer(30), plan: ready ? _plan : null, partial: partial));
        await host.send('Đổi sang Vũng Tàu');
        await keyboard(tester, open: true);
        await host.answer(
          _reply(text: 'Mới. ${answer(length)}', partial: const PartialTrip(destinations: [_vungTau])),
        );
        await keyboard(tester, open: false);

        final reply = tester.getRect(find.textContaining('Mới.'));
        final bar = tester.getRect(_bar);
        if (length == 2) expect(reply.bottom, lessThanOrEqualTo(bar.top));
        final question = topOf(tester, 'Đổi sang Vũng Tàu') - tester.getRect(messages).top;
        expect(question, greaterThanOrEqualTo(0));
        if (length == 40) expect(question, lessThan(40));
      });
    }

    group('BUG-055', () {
      Future<void> insets(WidgetTester tester, List<double> values) async {
        for (final inset in values) {
          tester.view.viewInsets = FakeViewPadding(bottom: inset);
          await tester.pump(const Duration(milliseconds: 16));
        }
      }

      Future<void> open(
        WidgetTester tester,
        _Host host, {
        int length = 40,
        bool forTrip = false,
        double scale = 1,
        double height = 640,
      }) async {
        await host.pump(
          size: Size(360, height),
          scale: scale,
          screen: forTrip
              ? const AssistantScreen(tripId: 't1', destinationName: 'Đà Lạt')
              : const AssistantScreen(),
        );
        await host.settle();
        await host.ask('Đà Lạt', _reply(text: answer(length)));
      }

      testWidgets('AC 1: gõ thì thanh ẩn, chiều cao nội dung không đổi', (tester) async {
        final host = _Host(tester);
        await open(tester, host);
        double content() => position(tester).maxScrollExtent + position(tester).viewportDimension;
        final before = content();
        await keyboard(tester, open: true);
        expect(_bar, findsNothing);
        expect(content(), before);
        await keyboard(tester, open: false);
        expect(_bar, findsOneWidget);
        expect(content(), before);
      });

      for (final scale in [1.0, 1.3]) {
        testWidgets('AC 4: vuốt tới cuối rồi đóng bàn phím khi tin còn trôi thì tin cuối thấy trọn, chữ $scale', (
          tester,
        ) async {
          final host = _Host(tester);
          await open(tester, host, scale: scale);
          var hits = 0;
          for (final (gap, speed) in [
            for (final gap in [120.0, 200.0, 260.0, 290.0, 300.0])
              for (final speed in [400.0, 700.0, 1000.0, 1600.0]) (gap, speed),
          ]) {
            await keyboard(tester, open: true);
            position(tester).jumpTo(position(tester).maxScrollExtent - gap - 40);
            await tester.pump();
            await tester.fling(messages, const Offset(0, -40), speed);
            var reachedEnd = false;
            for (final inset in [660.0, 420.0, 210.0, 120.0, 75.0, 45.0, 30.0, 15.0, 6.0, 0.0]) {
              await insets(tester, [inset]);
              reachedEnd = reachedEnd || position(tester).extentAfter < 1;
            }
            await host.settle();
            if (reachedEnd) {
              hits++;
              expect(
                tester.getRect(find.text(answer(40))).bottom,
                lessThanOrEqualTo(tester.getRect(_bar).top),
                reason: 'cách cuối $gap, vận tốc $speed',
              );
            }
          }
          expect(hits, greaterThan(3), reason: 'phải có lần tin chạm cuối lúc bàn phím đang trượt');
        });
      }

      for (final (scale, back, length) in [
        for (final n in [7, 8, 9, 10, 11]) (1.0, 20.0, n),
        for (final n in [3, 4, 5, 6]) (1.3, 40.0, n),
      ]) {
        testWidgets('AC 3: kéo đọc lúc chờ, trả lời cỡ một màn về, đóng bàn phím thì giữ chỗ, $length câu, chữ $scale', (
          tester,
        ) async {
          final host = _Host(tester);
          await open(tester, host, scale: scale);
          await keyboard(tester, open: true);
          await host.send('Còn gì nữa');
          final hold = await tester.startGesture(tester.getCenter(messages));
          await hold.moveBy(const Offset(0, kDragSlopDefault));
          await hold.moveBy(Offset(0, back));
          await tester.pump(const Duration(seconds: 1));
          await hold.up();
          await host.settle();
          final stopped = position(tester).pixels;
          await host.answer(_reply(text: 'Mới. ${answer(length)}'));
          await keyboard(tester, open: false);

          final now = position(tester);
          expect(now.pixels, moreOrLessEquals(stopped.clamp(0, now.maxScrollExtent), epsilon: 1));
          expect(topOf(tester, 'Còn gì nữa'), greaterThanOrEqualTo(tester.getRect(messages).top));
        });
      }

      for (final forTrip in [false, true]) {
        testWidgets('AC 3: kéo tin lúc bàn phím mở dở rồi đóng thì đứng yên, ${forTrip ? 'theo chuyến' : 'hỏi chung'}', (
          tester,
        ) async {
          final host = _Host(tester);
          await open(tester, host, forTrip: forTrip);
          position(tester).jumpTo(500);
          await insets(tester, [15, 120]);
          final hold = await tester.startGesture(tester.getCenter(messages));
          await hold.moveBy(const Offset(0, kDragSlopDefault + 30));
          await insets(tester, [400, 700, 900]);
          await tester.pump(const Duration(seconds: 1));
          await hold.up();
          await host.settle();
          final stopped = position(tester).pixels;
          for (final inset in [660.0, 420.0, 210.0, 75.0, 15.0, 0.0]) {
            await insets(tester, [inset]);
            expect(position(tester).pixels, moreOrLessEquals(stopped, epsilon: 1), reason: 'bàn phím còn $inset');
          }
        });
      }

      testWidgets('AC 3: giữ tay ở cuối, trả lời về, kéo ngược rồi đóng bàn phím thì không tự cuộn', (tester) async {
        final host = _Host(tester);
        await open(tester, host);
        await keyboard(tester, open: true);
        await host.send('Còn gì nữa');
        final hold = await tester.startGesture(tester.getCenter(messages));
        await hold.moveBy(const Offset(0, -kDragSlopDefault - 10));
        await tester.pump();
        await host.answer(_reply(text: 'Mới. ${answer(40)}'));
        await hold.moveBy(const Offset(0, 200));
        await tester.pump(const Duration(seconds: 1));
        await hold.up();
        await host.settle();
        final stopped = position(tester).pixels;
        await keyboard(tester, open: false);
        expect(position(tester).pixels, moreOrLessEquals(stopped, epsilon: 1));
      });

      for (final typing in [false, true]) {
        testWidgets('AC 5: đã có thanh, trả lời về lúc ở cuối thì câu vừa hỏi lên đầu, '
            'bàn phím ${typing ? 'mở' : 'đóng'}', (tester) async {
          final host = _Host(tester);
          await open(tester, host);
          await host.send('Còn gì nữa');
          if (typing) await keyboard(tester, open: true);
          await host.answer(_reply(text: 'Mới. ${answer(40)}'));
          await host.settle();
          if (typing) await keyboard(tester, open: false);
          final question = topOf(tester, 'Còn gì nữa') - tester.getRect(messages).top;
          expect(question, inInclusiveRange(0, 40));
        });
      }

      // Quét chiều cao máy: có cỡ mà lúc gõ câu hỏi đã nằm sẵn sát đầu vùng tin, không phải cuộn gì.
      for (final height in [for (var h = 660.0; h <= 860; h += 20) h]) {
        testWidgets('AC 5: mở bàn phím lúc chờ, trả lời về rồi đóng thì câu vừa hỏi ở đầu, máy cao $height', (
          tester,
        ) async {
          final host = _Host(tester);
          await open(tester, host, height: height);
          await host.send('Còn gì nữa');
          await keyboard(tester, open: true);
          await host.answer(_reply(text: 'Mới. ${answer(40)}'));
          await host.settle();
          await keyboard(tester, open: false);
          final question = topOf(tester, 'Còn gì nữa') - tester.getRect(messages).top;
          expect(question, inInclusiveRange(0, 40));
        });
      }

      for (final scale in [1.0, 1.3]) {
        testWidgets('AC 5: câu hỏi gần đầy màn, vuốt xuống cuối chờ, trả lời về thì thanh không che hết, chữ $scale', (
          tester,
        ) async {
          final host = _Host(tester);
          await open(tester, host, scale: scale);
          await host.send(List.filled(scale == 1 ? 9 : 5, 'Mình muốn hỏi thật kỹ.').join(' '));
          position(tester).jumpTo(position(tester).maxScrollExtent);
          await tester.pump();
          await host.answer(_reply(text: 'Mới. ${answer(40)}'));
          await host.settle();
          final reply = tester.getRect(find.textContaining('Mới.')).top;
          expect(reply, lessThanOrEqualTo(tester.getRect(_bar).top - 24));
        });
      }

      testWidgets('AC 5: ngón tay đang đặt yên trên thẻ nơi đi mà trả lời về thì tin không tự cuộn', (tester) async {
        final host = _Host(tester);
        await host.pump(size: const Size(360, 640));
        const card = AssistantPlaceSuggestion(
          placeId: 'p1',
          name: 'Hồ Xuân Hương',
          type: SuggestedPlaceType.attraction,
          reason: 'Đi bộ buổi sớm',
        );
        await host.ask('Đà Lạt', _reply(text: answer(20), places: const [card]));
        await host.send('Còn gì nữa');
        // Trên thứ bấm được thì chưa rõ là chạm hay kéo: Flutter giữ tin, chưa tính là đang cuộn.
        final finger = await tester.startGesture(tester.getCenter(find.text('Hồ Xuân Hương')));
        await tester.pump(const Duration(milliseconds: 200));
        expect(position(tester).isScrollingNotifier.value, isFalse);
        final before = position(tester).pixels;
        await host.answer(_reply(text: 'Mới. ${answer(40)}'));
        await host.settle();
        expect(position(tester).pixels, before);
        await finger.cancel();
      });

      testWidgets('AC 5: câu hỏi dài hơn vùng tin lúc gõ thì vẫn thấy đầu câu trả lời', (tester) async {
        final host = _Host(tester);
        await open(tester, host);
        await host.send(List.filled(4, 'Mình muốn hỏi thật kỹ.').join(' '));
        await keyboard(tester, open: true);
        await host.answer(_reply(text: 'Mới. ${answer(40)}'));
        await host.settle();
        final reply = tester.getRect(find.textContaining('Mới.')).top;
        final view = tester.getRect(messages);
        expect(reply, inInclusiveRange(view.top, view.bottom - 24));
      });
    });

    group('BUG-054', () {
      Future<_Host> opened(WidgetTester tester, {int length = 40, double scale = 1}) async {
        final host = _Host(tester);
        await host.pump(size: const Size(360, 640), scale: scale);
        await host.ask('Đà Lạt', _reply(text: answer(length)));
        await keyboard(tester, open: true);
        await tester.drag(messages, const Offset(0, -9000));
        await host.settle();
        return host;
      }

      /// Đúng chỗ đã dừng, hoặc ở cuối khi không còn đủ tin; ở cuối thì tin cuối thấy trọn.
      void expectKept(WidgetTester tester, double stopped, int length) {
        final now = position(tester);
        expect(now.pixels, moreOrLessEquals(stopped.clamp(0, now.maxScrollExtent), epsilon: 1));
        if (now.extentAfter < 1) {
          expect(tester.getRect(find.text(answer(length))).bottom, lessThanOrEqualTo(tester.getRect(_bar).top));
        }
      }

      for (final (length, scale) in [(8, 1.0), (11, 1.0), (40, 1.0), (4, 1.3), (40, 1.3)]) {
        testWidgets('1: dừng tay cách cuối bao xa thì đóng bàn phím cũng giữ chỗ, $length câu, chữ $scale', (
          tester,
        ) async {
          final host = await opened(tester, length: length, scale: scale);
          for (final gap in [4.0, 20.0, 36.0, 100.0, 220.0, 290.0, 330.0, 600.0]) {
            await tester.drag(messages, const Offset(0, -9000));
            await host.settle();
            // Bỏ quãng bắt đầu kéo để dừng đúng chỗ muốn thử.
            final drag = await tester.startGesture(tester.getCenter(messages));
            await drag.moveBy(const Offset(0, kDragSlopDefault));
            await drag.moveBy(Offset(0, gap));
            await tester.pump(const Duration(seconds: 1));
            await drag.up();
            await host.settle();
            final stopped = position(tester).pixels;
            await keyboard(tester, open: false);
            expectKept(tester, stopped, length);
            await keyboard(tester, open: true);
          }
        });
      }

      testWidgets('2: đóng bàn phím lúc tin còn đang trôi thì tin trôi tiếp, không nhảy về cuối', (tester) async {
        final host = await opened(tester);
        await tester.fling(messages, const Offset(0, 200), 2500);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        expect(position(tester).isScrollingNotifier.value, isTrue);
        var last = position(tester).pixels;
        for (final inset in [660.0, 420.0, 210.0, 75.0, 15.0, 0.0]) {
          tester.view.viewInsets = FakeViewPadding(bottom: inset);
          await tester.pump(const Duration(milliseconds: 16));
          expect(position(tester).pixels, lessThanOrEqualTo(last), reason: 'bàn phím còn $inset');
          last = position(tester).pixels;
        }
        expect(_bar, findsOneWidget);
        expect(position(tester).isScrollingNotifier.value, isTrue, reason: 'thanh hiện khi tin còn trôi');
        await host.settle();
        expect(position(tester).pixels, lessThanOrEqualTo(last));
      });

      for (final scale in [1.0, 1.3]) {
        testWidgets('1: kéo đọc lúc chờ, câu trả lời về rồi mới đóng bàn phím thì vẫn thấy trọn tin cuối, chữ $scale', (
          tester,
        ) async {
          final host = await opened(tester, scale: scale);
          await host.send('Còn gì nữa');
          await tester.drag(messages, const Offset(0, 120));
          await host.settle();
          expect(position(tester).extentAfter, greaterThan(1));
          await host.answer(_reply(text: 'Hết rồi.'));
          await keyboard(tester, open: false);
          expect(tester.getRect(find.text('Hết rồi.')).bottom, lessThanOrEqualTo(tester.getRect(_bar).top));
        });
      }

      testWidgets('3: trình đọc màn hình đưa câu hỏi cũ vào màn thì đóng bàn phím vẫn thấy câu đó', (tester) async {
        final host = _Host(tester);
        await host.pump(size: const Size(360, 640));
        await host.ask('Đà Lạt', _reply(text: answer(40)));
        position(tester).jumpTo(position(tester).maxScrollExtent);
        await tester.pump();
        await keyboard(tester, open: true);
        final question = find.descendant(of: messages, matching: find.text('Đà Lạt')).first;
        // Android gửi SHOW_ON_SCREEN khi tiêu điểm chuyển ra ngoài màn.
        tester.renderObject(question).showOnScreen();
        await tester.pump();
        final stopped = position(tester).pixels;
        expect(topOf(tester, 'Đà Lạt'), greaterThanOrEqualTo(tester.getRect(messages).top));

        await keyboard(tester, open: false);
        expectKept(tester, stopped, 40);
        expect(topOf(tester, 'Đà Lạt'), greaterThanOrEqualTo(tester.getRect(messages).top));
      });
    });

    testWidgets('đã cuộn lên đọc lúc bàn phím mở thì đóng lại giữ yên dòng trên cùng', (tester) async {
      final host = _Host(tester);
      await host.pump(size: const Size(360, 640));
      await host.ask('Đà Lạt', _reply(text: answer(60)));
      position(tester).jumpTo(position(tester).maxScrollExtent);
      await tester.pump();
      await keyboard(tester, open: true);
      await tester.drag(messages, const Offset(0, 500));
      await host.settle();
      final before = position(tester).pixels;
      await keyboard(tester, open: false);
      expect(position(tester).pixels, moreOrLessEquals(before, epsilon: 1));
    });
  });

  group('BUG-056: xoay màn khi có thanh Tạo chuyến', () {
    const portrait = Size(360, 640);
    const landscape = Size(640, 360);
    final answer = List.filled(60, 'Câu trả lời của La Cà.').join(' ');
    final messages = find.byKey(const ValueKey('assistant-messages'));

    Future<void> resize(WidgetTester tester, Size size, {double keyboard = 0}) async {
      tester.view.physicalSize = size * 3;
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard * 3);
      await tester.pump();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    void expectEndAboveBar(WidgetTester tester, String reason) => expect(
      tester.getRect(_bar).top - tester.getRect(find.text(answer)).bottom,
      inInclusiveRange(0, 60),
      reason: reason,
    );

    for (final (name, from, to) in [('dọc sang ngang', portrait, landscape), ('ngang sang dọc', landscape, portrait)]) {
      testWidgets('đang ở cuối, xoay $name rồi xoay lại thì dòng cuối vẫn ngay trên thanh', (tester) async {
        final host = _Host(tester);
        await host.pump(size: from);
        await host.ask('Đà Lạt', _reply(text: answer));
        await tester.drag(messages, const Offset(0, -4000));
        await host.settle();
        expectEndAboveBar(tester, 'trước khi xoay');
        await resize(tester, to);
        expectEndAboveBar(tester, 'xoay đi');
        await resize(tester, from);
        expectEndAboveBar(tester, 'xoay lại');
      });

      testWidgets('kéo tới cuối lúc bàn phím mở, xoay $name rồi đóng bàn phím thì vẫn ở cuối', (tester) async {
        final host = _Host(tester);
        await host.pump(size: from);
        await host.ask('Đà Lạt', _reply(text: answer));
        await resize(tester, from, keyboard: 120);
        await tester.drag(messages, const Offset(0, -4000));
        await host.settle();
        await resize(tester, to, keyboard: 120);
        await resize(tester, to);
        expectEndAboveBar(tester, name);
      });
    }

    testWidgets('câu hỏi dài, câu trả lời về lúc có màn khác che và máy đã xoay thì thanh không che đầu câu trả lời',
        (tester) async {
      final host = _Host(tester);
      await host.pump(size: const Size(360, 800));
      await host.ask('Đà Lạt', _reply(text: answer));
      await host.send(List.filled(5, 'Mình muốn hỏi thật kỹ.').join(' '));
      final p = tester.state<ScrollableState>(find.descendant(of: messages, matching: find.byType(Scrollable))).position;
      expect(p.extentAfter, lessThan(1), reason: 'đang ở cuối');
      final navigator = tester.state<NavigatorState>(find.byType(Navigator))
        ..push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('màn khác'))));
      await host.settle();
      await resize(tester, const Size(800, 360));
      await host.answer(_reply(text: 'Mới. $answer'));
      navigator.pop();
      await host.settle();
      await host.settle();

      final reply = tester.getRect(find.textContaining('Mới.')).top;
      expect(reply, inInclusiveRange(tester.getRect(messages).top, tester.getRect(_bar).top - 24));
    });

    // Bàn phím đóng dần, bước cuối ngắn như Android: thanh hiện lại lúc vùng tin gần như đã đủ chiều cao.
    Future<void> closeKeyboard(WidgetTester tester, Size size) async {
      for (final keyboard in [100.0, 60.0, 25.0, 5.0, 0.0]) {
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard * 3);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await resize(tester, size);
    }

    for (final (name, from, to) in [('dọc sang ngang', portrait, landscape), ('ngang sang dọc', landscape, portrait)]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('không kéo tin: ở cuối, mở bàn phím, xoay $name, đóng bàn phím thì thanh không che dòng cuối, '
            'chữ $scale', (tester) async {
          final host = _Host(tester);
          await host.pump(size: from, scale: scale);
          await host.ask('Đà Lạt', _reply(text: answer));
          final p = tester.state<ScrollableState>(find.descendant(of: messages, matching: find.byType(Scrollable))).position;
          p.jumpTo(p.maxScrollExtent);
          await tester.pump();
          await resize(tester, from, keyboard: 120);
          await resize(tester, to, keyboard: 120);
          await closeKeyboard(tester, to);
          expectEndAboveBar(tester, name);
        });

        testWidgets('không kéo tin: gần cuối, mở bàn phím, xoay $name, đóng bàn phím thì dòng trên cùng đứng yên, '
            'chữ $scale', (tester) async {
          final host = _Host(tester);
          await host.pump(size: from, scale: scale);
          await host.ask('Đà Lạt', _reply(text: answer));
          final p = tester.state<ScrollableState>(find.descendant(of: messages, matching: find.byType(Scrollable))).position;
          p.jumpTo(p.maxScrollExtent - 100);
          await tester.pump();
          await resize(tester, from, keyboard: 120);
          await resize(tester, to, keyboard: 120);
          final before = p.pixels;
          await closeKeyboard(tester, to);
          expect(p.pixels, moreOrLessEquals(before.clamp(0, p.maxScrollExtent), epsilon: 1));
        });
      }
    }

    testWidgets('chỉ còn khoảng chừa của thanh trong vùng tin thì xoay về dọc không nhảy lên đầu cuộc', (tester) async {
      final host = _Host(tester);
      await host.pump(size: landscape);
      await host.ask('Đà Lạt', _reply(text: answer));
      await resize(tester, landscape, keyboard: 120);
      final p = tester.state<ScrollableState>(find.descendant(of: messages, matching: find.byType(Scrollable))).position;
      p.jumpTo(p.maxScrollExtent - 2);
      await tester.pump();
      expect(tester.getRect(find.text(answer)).bottom, lessThan(tester.getRect(messages).top));
      await resize(tester, portrait, keyboard: 120);
      expect(p.extentAfter, lessThan(portrait.height));
    });
  });

  testWidgets('bỏ con trỏ khỏi ô nhập trước khi mở màn tạo chuyến', (tester) async {
    final host = _Host(tester);
    await host.pump();
    await host.ask('Đà Lạt', _reply());
    await tester.showKeyboard(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(_button);
    await host.settle();
    expect(tester.testTextInput.isVisible, isFalse);
    await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  });
}
