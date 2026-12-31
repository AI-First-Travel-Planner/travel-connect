// TASK-208 · TC-T208-12 → 18, 20, 24 → 26: RD-28 mở lại tin cũ của cuộc theo chuyến.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/change_proposal.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/planned_trip.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/assistant/state/assistant_chat_controller.dart';

import '../../support/fake_community_navigator.dart';

const _greeting = 'Chào bạn, mình là La Cà của chuyến này.';
const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
const _failed = 'Đã có lỗi xảy ra. Vui lòng thử lại.';
const _olderFailed = 'Chưa tải được tin cũ.';
const _past = 'Đề xuất trước đó';
const _title = 'Đề xuất thay đổi';

typedef _HistoryReply = FutureOr<Result<AssistantHistory>>;

class _FakeRepo implements AssistantRepository {
  final histories = <_HistoryReply>[];
  final befores = <String?>[];
  final fetchReplies = <Result<AssistantReply>>[];
  final sent = <({String? conversationId, String? tripId, String text})>[];

  @override
  Future<Result<AssistantHistory>> fetchHistory(String tripId, {String? before}) async {
    befores.add(before);
    return await histories.removeAt(0);
  }

  @override
  Future<Result<AssistantSendReceipt>> send({
    String? conversationId,
    String? tripId,
    required String text,
    required String idempotencyKey,
  }) async {
    sent.add((conversationId: conversationId, tripId: tripId, text: text));
    final n = sent.length;
    return Ok(AssistantSendReceipt(conversationId: 'c1', userMessageId: 'su$n', replyId: 'sr$n'));
  }

  @override
  Future<Result<AssistantReply>> fetchReply(String messageId) async => fetchReplies.isEmpty
      ? Ok(_a(messageId, status: AssistantReplyStatus.pending))
      : fetchReplies.removeAt(0);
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

class _Handle extends AppliedProposalHandle {
  const _Handle(this.undoUntil);

  @override
  final DateTime? undoUntil;
}

class _Applier implements ProposalApplier {
  _Applier(this.version);

  int? version;
  final applied = <ChangeProposal>[];
  var undone = 0;

  @override
  int? get currentVersion => version;

  @override
  Future<ProposalApplyResult> apply(ChangeProposal proposal) async {
    applied.add(proposal);
    version = proposal.baseVersion + 1;
    return ProposalApplied(_Handle(_now.add(const Duration(seconds: 5))), DateTime(2026, 12, 29));
  }

  @override
  Future<ProposalUndoResult> undo(AppliedProposalHandle handle) async {
    undone++;
    return const ProposalUndone();
  }
}

final _now = DateTime(2026, 12, 27, 10);

AssistantQuestion _q(String id, [String? text]) => AssistantQuestion(id: id, text: text ?? 'Câu $id');

AssistantReply _a(
  String id, {
  String? text,
  AssistantReplyStatus status = AssistantReplyStatus.completed,
  ChangeProposal? proposal,
  PlannedTrip? plan,
}) => AssistantReply(
  id: id,
  conversationId: 'c1',
  status: status,
  text: status == AssistantReplyStatus.completed ? text ?? 'Trả lời $id' : text,
  proposal: proposal,
  isPlanningTrip: plan != null,
  plannedTrip: plan,
);

/// [count] tin xen kẽ, id `m<from>` trở đi.
List<AssistantMessage> _run(int from, int count) => [
  for (var i = from; i < from + count; i++) i.isEven ? _q('m$i') : _a('m$i'),
];

Result<AssistantHistory> _page(List<AssistantMessage> messages, {bool hasMore = false}) => Ok(
  AssistantHistory(
    conversationId: messages.isEmpty ? null : 'c1',
    greeting: _greeting,
    messages: messages,
    hasMore: hasMore,
    oldestId: messages.firstOrNull?.id,
  ),
);

/// Hồ Xuân Hương 08:00 → 09:00, chưa biết giờ mở cửa.
ChangeProposal _proposal({bool expired = false, String name = 'Hồ Xuân Hương'}) => ChangeProposal(
  baseVersion: 5,
  expiresAt: DateTime.utc(2026, 12, 28, 1),
  isExpired: expired,
  changes: [
    ProposalChange(
      kind: ProposalChangeKind.changeTime,
      activityId: 'a2',
      before: ProposalPoint(date: DateTime(2026, 12, 29), startTime: 480, placeName: name),
      after: ProposalPoint(date: DateTime(2026, 12, 29), startTime: 540, placeName: name),
      openingHoursUnknown: true,
    ),
  ],
  days: const [],
  cost: const ProposalCost(differenceVnd: -150000),
);

class _Host {
  final repo = _FakeRepo();
  final navigator = FakeCommunityNavigator();
  final _timers = <_Timer>[];
  Object? popped;

  /// Mở RD-28 theo chuyến Đà Nẵng. [settle] `false` khi trang đầu còn treo.
  Future<void> open(
    WidgetTester tester,
    List<_HistoryReply> pages, {
    ProposalApplier? applier,
    Size size = const Size(360, 800),
    bool settle = true,
  }) async {
    repo.histories.addAll(pages);
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          assistantRepositoryProvider.overrideWithValue(repo),
          assistantClockProvider.overrideWithValue(
            AssistantClock(
              now: () => DateTime.utc(2026, 12, 27, 3),
              createTimer: (_, cb) {
                final t = _Timer(cb);
                _timers.add(t);
                return t;
              },
            ),
          ),
          communityNavigatorProvider.overrideWithValue(navigator),
          proposalClockProvider.overrideWithValue(() => _now),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => popped = await Navigator.of(context).push<Object?>(
                  MaterialPageRoute<Object?>(
                    builder: (_) => AssistantScreen(tripId: 't1', destinationName: 'Đà Nẵng', applier: applier),
                  ),
                ),
                child: const Text('mở'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('mở'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    if (settle) await tester.pumpAndSettle();
  }

  /// Chạy một nhịp hỏi trạng thái.
  Future<void> poll(WidgetTester tester) async {
    final due = _timers.where((t) => t.isActive).toList();
    _timers.clear();
    for (final t in due) {
      t.fire();
    }
    await tester.pumpAndSettle();
  }
}

Finder get _list => find.byKey(const ValueKey('assistant-messages'));
Finder get _accept => find.widgetWithText(FilledButton, 'Đồng ý');
Finder get _keep => find.widgetWithText(FilledButton, 'Giữ nguyên');
Finder get _retry => find.text('Thử lại');
Finder get _undo => find.widgetWithText(SnackBarAction, 'Hoàn tác');

ScrollPosition _position(WidgetTester tester) =>
    tester.state<ScrollableState>(find.descendant(of: _list, matching: find.byType(Scrollable)).first).position;

bool _sendEnabled(WidgetTester tester) =>
    tester.widget<IconButton>(find.byKey(const ValueKey('assistant-send'))).onPressed != null;

/// [finder] nằm trọn trong vùng tin.
void _expectVisible(WidgetTester tester, Finder finder) {
  final view = tester.getRect(_list);
  final rect = tester.getRect(finder);
  expect(rect.top, greaterThanOrEqualTo(view.top - 1));
  expect(rect.bottom, lessThanOrEqualTo(view.bottom + 1));
}

/// Bàn phím trượt tới [height] qua vài khung hình như trên máy; [onFrame] chạy sau mỗi khung.
Future<void> _keyboard(WidgetTester tester, double height, {void Function()? onFrame}) async {
  final from = tester.view.viewInsets.bottom / 3;
  for (var i = 1; i <= 6; i++) {
    tester.view.viewInsets = FakeViewPadding(bottom: (from + (height - from) * i / 6) * 3);
    await tester.pump(const Duration(milliseconds: 16));
    onFrame?.call();
  }
  await tester.pump();
}

double _toEnd(WidgetTester tester) => _position(tester).maxScrollExtent - _position(tester).pixels;

void main() {
  testWidgets('TC-T208-12: mở ra ở tin mới nhất; lời chào nằm trên cùng', (tester) async {
    final host = _Host();
    await host.open(tester, [_page(_run(1, 20))]);

    _expectVisible(tester, find.text('Câu m20'));
    expect(find.text('Chuyến Đà Nẵng, bạn muốn đổi gì?'), findsNothing);

    _position(tester).jumpTo(0);
    await tester.pumpAndSettle();
    _expectVisible(tester, find.text(_greeting));
    expect(tester.getTopLeft(find.text(_greeting)).dy, lessThan(tester.getTopLeft(find.text('Trả lời m1')).dy));
  });

  testWidgets('TC-T208-13: tải thêm 30 tin thì tin đang thấy đứng yên, không lúc nào nhảy', (tester) async {
    final host = _Host();
    final older = Completer<Result<AssistantHistory>>();
    await host.open(tester, [_page(_run(31, 30), hasMore: true), older.future]);
    expect(host.repo.befores, [null], reason: 'chưa gần đầu thì chưa tải');

    _position(tester).jumpTo(100);
    await tester.pump();
    await tester.pump();
    expect(host.repo.befores, [null, 'm31']);
    expect(find.descendant(of: _list, matching: find.byType(CircularProgressIndicator)), findsOneWidget);
    expect(find.text(_greeting), findsNothing, reason: 'còn tin cũ thì chưa có lời chào');
    final before = tester.getTopLeft(find.text('Câu m34')).dy;

    older.complete(_page(_run(1, 30)));
    for (var i = 0; i < 4; i++) {
      await tester.pump();
      expect(tester.getTopLeft(find.text('Câu m34')).dy, closeTo(before, 1), reason: 'khung hình $i');
    }
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Câu m34')).dy, closeTo(before, 1));
    expect(find.text('Câu m2'), findsOneWidget);
  });

  testWidgets('đang kéo mà tin cũ về thì ngón tay vẫn giữ đúng tin', (tester) async {
    final host = _Host();
    final older = Completer<Result<AssistantHistory>>();
    await host.open(tester, [_page(_run(31, 30), hasMore: true), older.future]);
    _position(tester).jumpTo(300);
    await tester.pump();
    final gesture = await tester.startGesture(tester.getCenter(_list));
    await gesture.moveBy(const Offset(0, 60));
    await tester.pump();
    final before = tester.getTopLeft(find.text('Câu m36')).dy;

    older.complete(_page(_run(1, 30)));
    await tester.pump();
    await tester.pump();
    await gesture.moveBy(const Offset(0, 10));
    await tester.pump();

    expect(tester.getTopLeft(find.text('Câu m36')).dy, closeTo(before + 10, 1));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('TC-T208-14: chưa nhắn câu nào thì khung cuộc mới có lời chào; bấm gợi ý thì gửi', (tester) async {
    final host = _Host();
    await host.open(tester, [_page(const [])]);

    final title = find.text('Chuyến Đà Nẵng, bạn muốn đổi gì?');
    expect(title, findsOneWidget);
    expect(tester.getTopLeft(find.text(_greeting)).dy, greaterThan(tester.getBottomLeft(title).dy));
    expect(find.text('Đổi quán ăn ngày 1'), findsOneWidget);
    expect(find.text('Ngày 2 đi nhẹ hơn'), findsOneWidget);

    await tester.tap(find.text('Ngày 2 bắt đầu muộn hơn'));
    await tester.pumpAndSettle();
    expect(host.repo.sent.single, (conversationId: null, tripId: 't1', text: 'Ngày 2 bắt đầu muộn hơn'));
    expect(find.text('La Cà đang xem lịch trình'), findsOneWidget);
  });

  testWidgets('TC-T208-15: khung xương, mất mạng, lỗi, rồi có tin; chữ đang gõ còn nguyên', (tester) async {
    final host = _Host();
    final first = Completer<Result<AssistantHistory>>();
    await host.open(tester, [first.future, const Err(ServerFailure()), _page(_run(1, 4))], settle: false);
    String typed() => tester.widget<TextField>(find.byType(TextField)).controller!.text;

    await tester.enterText(find.byType(TextField), 'Đổi quán');
    await tester.pump();
    expect(find.byType(StateView), findsOneWidget);
    expect(find.bySemanticsLabel('Đang tải'), findsOneWidget);
    expect(_sendEnabled(tester), isFalse);

    first.complete(const Err(OfflineFailure()));
    await tester.pumpAndSettle();
    expect(find.text(_offline), findsOneWidget);
    expect((typed(), _sendEnabled(tester)), ('Đổi quán', false));

    await tester.tap(_retry);
    await tester.pumpAndSettle();
    expect(find.text(_failed), findsOneWidget);
    expect((typed(), _sendEnabled(tester)), ('Đổi quán', false));

    await tester.tap(_retry);
    await tester.pumpAndSettle();
    expect(find.text('Trả lời m1'), findsOneWidget);
    expect((typed(), _sendEnabled(tester)), ('Đổi quán', true));
  });

  testWidgets('chuyến không còn: câu của máy chủ, có Thử lại, không gửi được', (tester) async {
    final host = _Host();
    await host.open(tester, [
      const Err(ApiFailure(code: 'TRIP_NOT_FOUND', messageVi: 'Không tìm thấy chuyến đi.')),
    ]);

    expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
    expect(_retry, findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Đổi quán');
    await tester.pump();
    expect(_sendEnabled(tester), isFalse);
  });

  testWidgets('cuộc theo chuyến: thông tin chuyến trong tin cũ hay câu vừa về đều không mở RD-31, không có nút', (tester) async {
    final host = _Host();
    final plan = PlannedTrip(
      destinations: const [(id: 'd-vt', name: 'Vũng Tàu')],
      startDate: DateTime(2027, 1, 8),
      endDate: DateTime(2027, 1, 10),
      budgetVnd: 5000000,
    );
    await host.open(tester, [
      _page([_q('u1'), _a('r1', plan: plan), _q('u2'), _a('r2', status: AssistantReplyStatus.pending)]),
    ], settle: false);
    host.repo.fetchReplies.add(Ok(_a('r2', plan: plan)));
    await host.poll(tester);

    expect(find.text('Trả lời r1'), findsOneWidget);
    expect(find.text('Trả lời r2'), findsOneWidget);
    expect(host.navigator.plans, isEmpty);
    expect(find.text('Xem lại thông tin chuyến'), findsNothing);
  });

  testWidgets('đang chờ câu dở mà đọc lại ra trang rỗng thì về màn mới, không lỗi', (tester) async {
    final host = _Host();
    await host.open(tester, [
      _page([_q('u1'), _a('r1', status: AssistantReplyStatus.pending)], hasMore: true),
      const Err(ApiFailure(code: 'ASSISTANT_MESSAGE_NOT_FOUND')),
      _page(const []),
    ], settle: false);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Câu u1'), findsNothing);
    expect(find.text(_greeting), findsOneWidget);
  });

  testWidgets('TC-T208-5: câu lỗi ở giữa không có Thử lại, câu lỗi ở cuối có', (tester) async {
    final host = _Host();
    const failed = AssistantReplyStatus.failed;
    await host.open(tester, [
      _page([_q('u1'), _a('r1', status: failed), _q('u2'), _a('r2', status: failed)]),
    ]);

    expect(find.text('La Cà chưa trả lời được câu này. Bạn thử lại nhé.'), findsNWidgets(2));
    expect(_retry, findsOneWidget);
    await tester.tap(_retry);
    await tester.pumpAndSettle();
    expect(host.repo.sent.single.text, 'Câu u2');
  });

  testWidgets('câu lỗi mà câu hỏi nằm ở trang chưa tải thì chưa có Thử lại', (tester) async {
    final host = _Host();
    final older = Completer<Result<AssistantHistory>>();
    await host.open(tester, [
      _page([_a('r1', status: AssistantReplyStatus.failed)], hasMore: true),
      older.future,
    ], settle: false);

    expect(find.text('La Cà chưa trả lời được câu này. Bạn thử lại nhé.'), findsOneWidget);
    expect(_retry, findsNothing);
  });

  testWidgets('tin cũ về đúng lúc đang cuộn tới câu vừa gửi thì vẫn thấy câu đó', (tester) async {
    final host = _Host();
    final older = Completer<Result<AssistantHistory>>();
    await host.open(tester, [_page(_run(31, 9), hasMore: true), older.future], settle: false);
    await tester.enterText(find.byType(TextField), 'Câu vừa gõ');
    await tester.pump();
    _position(tester).jumpTo(0);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('assistant-send')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    older.complete(_page(_run(1, 30)));
    await tester.pump();
    await tester.pumpAndSettle();

    _expectVisible(tester, find.text('Câu vừa gõ'));
  });

  group('BUG-047: bàn phím', () {
    for (final (count, last) in [(20, 'Câu m20'), (4, 'Câu m4')]) {
      testWidgets('AC 1, 3: cuộc $count tin đang ở cuối thì tin mới nhất luôn thấy trọn, đóng lại về chỗ cũ', (
        tester,
      ) async {
        final host = _Host();
        await host.open(tester, [_page(_run(1, count))]);
        final before = _position(tester).pixels;
        void check() => _expectVisible(tester, find.text(last));

        await _keyboard(tester, 300, onFrame: check);
        expect(_toEnd(tester), closeTo(0, 1));
        await _keyboard(tester, 0, onFrame: check);

        expect(_position(tester).pixels, closeTo(before, 1));
      });
    }

    for (final (name, up) in [('giữa cuộc', 600.0), ('đầu cuộc', double.infinity)]) {
      testWidgets('AC 2, 3: đang đọc tin cũ ở $name thì dòng sát mép dưới đứng yên trên bàn phím, đóng lại về chỗ cũ', (
        tester,
      ) async {
        final host = _Host();
        await host.open(tester, [_page(_run(1, 40))]);
        final p = _position(tester);
        p.jumpTo((p.maxScrollExtent - up).clamp(0, p.maxScrollExtent));
        await tester.pumpAndSettle();
        final (before, toEnd) = (p.pixels, _toEnd(tester));
        void check() => expect(_toEnd(tester), closeTo(toEnd, 1));

        await _keyboard(tester, 300, onFrame: check);
        await _keyboard(tester, 0, onFrame: check);

        expect(p.pixels, closeTo(before, 1));
      });
    }

    testWidgets('AC 4: ô nhập giãn bốn dòng rồi co lại thì tin mới nhất vẫn thấy trọn', (tester) async {
      final host = _Host();
      await host.open(tester, [_page(_run(1, 20))]);
      final height = tester.getSize(_list).height;

      await tester.enterText(find.byType(TextField), 'a\nb\nc\nd');
      await tester.pumpAndSettle();
      expect(tester.getSize(_list).height, lessThan(height));
      expect(_toEnd(tester), closeTo(0, 1), reason: 'thấy trọn cả bong bóng');

      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      expect(_toEnd(tester), closeTo(0, 1));
    });

    testWidgets('AC 5: tin cũ về lúc bàn phím đang mở thì tin đang thấy đứng yên; đóng lại vẫn đúng chỗ', (
      tester,
    ) async {
      final host = _Host();
      final older = Completer<Result<AssistantHistory>>();
      await host.open(tester, [_page(_run(31, 30), hasMore: true), older.future]);
      _position(tester).jumpTo(100);
      await tester.pump();
      await tester.pump();
      final closed = tester.getTopLeft(find.text('Câu m36')).dy;
      await _keyboard(tester, 300);
      final open = tester.getTopLeft(find.text('Câu m36')).dy;

      older.complete(_page(_run(1, 30)));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Câu m36')).dy, closeTo(open, 1));

      await _keyboard(tester, 0);
      expect(tester.getTopLeft(find.text('Câu m36')).dy, closeTo(closed, 1));
    });

    for (final (name, from, to) in [('mở', 0.0, 300.0), ('đóng', 300.0, 0.0)]) {
      testWidgets('AC 6: bàn phím $name giữa lúc đang cuộn tới câu vừa gửi thì vẫn tới đúng câu đó', (tester) async {
        final host = _Host();
        await host.open(tester, [_page(_run(1, 20))]);
        await _keyboard(tester, from);
        await tester.enterText(find.byType(TextField), 'Câu vừa gõ');
        await tester.pump();
        _position(tester).jumpTo(0);
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('assistant-send')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));

        await _keyboard(tester, to);
        await tester.pump(const Duration(milliseconds: 400));

        _expectVisible(tester, find.text('Câu vừa gõ'));
        expect(_toEnd(tester), closeTo(0, 1), reason: 'câu mới chưa có trả lời nên cuộn hết cỡ');
      });
    }

    testWidgets('hỏi xong, có câu trả lời dài rồi mới đóng bàn phím thì thấy thêm phần dưới, câu hỏi đứng yên', (
      tester,
    ) async {
      final host = _Host();
      await host.open(tester, [_page(_run(1, 20))]);
      await _keyboard(tester, 300);
      await tester.enterText(find.byType(TextField), 'Câu vừa gõ');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('assistant-send')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      host.repo.fetchReplies.add(Ok(_a('sr1', text: List.filled(60, 'Dòng trả lời dài.').join('\n'))));
      await host.poll(tester);
      final question = tester.getTopLeft(find.text('Câu vừa gõ')).dy;

      await _keyboard(tester, 0);

      expect(tester.getTopLeft(find.text('Câu vừa gõ')).dy, closeTo(question, 1));
    });
  });

  group('BUG-056: xoay màn', () {
    // Tin dài để đổi chiều rộng là đổi số dòng.
    List<AssistantMessage> long(int count) => [
      for (var i = 1; i <= count; i++)
        i.isEven ? _q('m$i') : _a('m$i', text: 'Trả lời m$i. ${'Một câu khá dài về chuyến đi. ' * 12}'),
    ];

    Future<void> rotate(WidgetTester tester, {required bool landscape, double keyboard = 0}) async {
      tester.view.physicalSize = (landscape ? const Size(800, 360) : const Size(360, 800)) * 3;
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard * 3);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
    }

    double fromTop(WidgetTester tester, Finder finder) => tester.getTopLeft(finder).dy - tester.getTopLeft(_list).dy;

    for (final (name, messages, last) in [
      ('20 tin ngắn', _run(1, 20), 'Câu m20'),
      ('4 tin ngắn', _run(1, 4), 'Câu m4'),
      ('20 tin dài', long(20), 'Câu m20'),
    ]) {
      testWidgets('AC 1: $name, đang ở tin mới nhất thì xoay đi, xoay lại vẫn ở đó', (tester) async {
        final host = _Host();
        await host.open(tester, [_page(messages)]);

        for (final landscape in [true, false, true, false]) {
          await rotate(tester, landscape: landscape);
          _expectVisible(tester, find.text(last));
          expect(_toEnd(tester), closeTo(0, 1), reason: landscape ? 'ngang' : 'dọc');
        }
      });
    }

    testWidgets('AC 2: đang đọc câu trả lời dài ngay dưới câu vừa hỏi thì câu hỏi vẫn ở đầu vùng tin', (tester) async {
      final host = _Host();
      await host.open(tester, [_page(long(20))]);
      await tester.enterText(find.byType(TextField), 'Câu vừa gõ');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('assistant-send')));
      await tester.pumpAndSettle();
      host.repo.fetchReplies.add(Ok(_a('sr1', text: 'Một câu khá dài về chuyến đi. ' * 120)));
      await host.poll(tester);
      await tester.ensureVisible(find.text('Câu vừa gõ'));
      _position(tester).jumpTo(_position(tester).pixels + fromTop(tester, find.text('Câu vừa gõ')) - 20);
      await tester.pump();

      for (final landscape in [true, false]) {
        await rotate(tester, landscape: landscape);
        expect(fromTop(tester, find.text('Câu vừa gõ')), inInclusiveRange(0, 40), reason: landscape ? 'ngang' : 'dọc');
      }
    });

    testWidgets('AC 2: đang đọc giữa một tin cũ dài thì tin đó vẫn ở đầu, xoay lại về đúng chỗ', (tester) async {
      final host = _Host();
      await host.open(tester, [_page(long(20))]);
      final reading = find.textContaining('Trả lời m9.');
      final p = _position(tester);
      p.jumpTo(p.pixels + fromTop(tester, reading) + 60);
      await tester.pump();
      final before = p.pixels;

      await rotate(tester, landscape: true);
      expect(fromTop(tester, reading), lessThan(1));
      expect(tester.getBottomLeft(reading).dy, greaterThan(tester.getTopLeft(_list).dy));

      await rotate(tester, landscape: false);
      expect(_position(tester).pixels, closeTo(before, 2));
    });

    testWidgets('AC 3: xoay giữa lúc đang cuộn tới câu vừa gửi thì vẫn tới đúng câu đó', (tester) async {
      final host = _Host();
      await host.open(tester, [_page(long(20))]);
      await tester.enterText(find.byType(TextField), 'Câu vừa gõ');
      await tester.pump();
      _position(tester).jumpTo(0);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('assistant-send')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      await rotate(tester, landscape: true);
      await tester.pump(const Duration(milliseconds: 400));

      _expectVisible(tester, find.text('Câu vừa gõ'));
    });

    testWidgets('AC 4: mở bàn phím, xoay, rồi đóng bàn phím thì vẫn ở tin mới nhất', (tester) async {
      final host = _Host();
      await host.open(tester, [_page(long(20))]);
      await _keyboard(tester, 300);
      await rotate(tester, landscape: true, keyboard: 120);
      expect(_toEnd(tester), closeTo(0, 1));
      await _keyboard(tester, 0);
      expect(_toEnd(tester), closeTo(0, 1));
      await rotate(tester, landscape: false);
      expect(_toEnd(tester), closeTo(0, 1));
    });

    testWidgets('AC 4: đang đọc tin cũ, mở bàn phím, xoay, đóng bàn phím thì tin ở đầu đứng yên', (tester) async {
      final host = _Host();
      await host.open(tester, [_page(long(20))]);
      final p = _position(tester);
      p.jumpTo(p.pixels + fromTop(tester, find.textContaining('Trả lời m9.')) + 60);
      await tester.pump();
      await _keyboard(tester, 300);
      await rotate(tester, landscape: true, keyboard: 120);
      final before = _position(tester).pixels;

      await _keyboard(tester, 0);

      expect(_position(tester).pixels, closeTo(before, 1));
    });

    for (final landscape in [true, false]) {
      final name = landscape ? 'dọc sang ngang' : 'ngang sang dọc';

      Future<void> rotateCovered(WidgetTester tester) async {
        final navigator = tester.state<NavigatorState>(find.byType(Navigator))
          ..push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('màn khác'))));
        await tester.pumpAndSettle();
        await rotate(tester, landscape: landscape);
        navigator.pop();
        await tester.pumpAndSettle();
      }

      testWidgets('AC 1: xoay $name lúc có màn khác che thì quay lại vẫn ở tin mới nhất', (tester) async {
        final host = _Host();
        await host.open(tester, [_page(long(20))], size: landscape ? const Size(360, 800) : const Size(800, 360));
        expect(_toEnd(tester), closeTo(0, 1));

        await rotateCovered(tester);

        expect(_toEnd(tester), closeTo(0, 1));
      });

      testWidgets('AC 2: xoay $name lúc có màn khác che thì quay lại vẫn ở tin đang đọc', (tester) async {
        final host = _Host();
        await host.open(tester, [_page(long(20))], size: landscape ? const Size(360, 800) : const Size(800, 360));
        final reading = find.textContaining('Trả lời m9.');
        final p = _position(tester);
        p.jumpTo(p.pixels + fromTop(tester, reading) + 30);
        await tester.pump();

        await rotateCovered(tester);

        expect(fromTop(tester, reading), lessThan(1));
        expect(tester.getBottomLeft(reading).dy, greaterThan(tester.getTopLeft(_list).dy));
      });
    }

    testWidgets('AC 2: tin cũ về đúng khung hình xoay thì tin đang đọc vẫn ở đầu', (tester) async {
      final host = _Host();
      final older = Completer<Result<AssistantHistory>>();
      final messages = long(40);
      await host.open(tester, [
        _page(messages.sublist(20), hasMore: true),
        older.future,
        Completer<Result<AssistantHistory>>().future,
      ]);
      _position(tester).jumpTo(200);
      await tester.pump();
      await tester.pump();
      final reading = find.textContaining('Trả lời m21.');
      final p = _position(tester);
      p.jumpTo(p.pixels + fromTop(tester, reading) + 30);
      await tester.pump();
      expect(host.repo.befores, [null, 'm21']);

      older.complete(_page(messages.sublist(0, 20), hasMore: true));
      await rotate(tester, landscape: true);

      expect(find.textContaining('Trả lời m1.'), findsOneWidget, reason: 'tin cũ đã vào');
      expect(fromTop(tester, reading), lessThan(1));
      expect(tester.getBottomLeft(reading).dy, greaterThan(tester.getTopLeft(_list).dy));
    });

    testWidgets('AC 2: đang ở đầu danh sách mà tin cũ về đúng khung hình xoay thì không nhảy lên tin cũ', (tester) async {
      final host = _Host();
      final older = Completer<Result<AssistantHistory>>();
      final messages = long(40);
      await host.open(tester, [
        _page(messages.sublist(20), hasMore: true),
        older.future,
        Completer<Result<AssistantHistory>>().future,
      ]);
      _position(tester).jumpTo(0);
      await tester.pump();
      await tester.pump();
      final reading = find.textContaining('Trả lời m21.');
      final before = fromTop(tester, reading);

      older.complete(_page(messages.sublist(0, 20), hasMore: true));
      await rotate(tester, landscape: true);

      expect(find.textContaining('Trả lời m1.'), findsOneWidget, reason: 'tin cũ đã vào');
      expect(fromTop(tester, reading), closeTo(before, 1));
      expect(host.repo.befores, [null, 'm21']);
    });

    testWidgets('AC 2: đang ở đầu cuộc thì xoay đi, xoay lại vẫn ở đầu cuộc', (tester) async {
      final host = _Host();
      await host.open(tester, [_page(long(20))]);
      _position(tester).jumpTo(0);
      await tester.pump();
      for (final landscape in [true, false]) {
        await rotate(tester, landscape: landscape);
        expect(_position(tester).pixels, closeTo(0, 1), reason: landscape ? 'ngang' : 'dọc');
      }
    });

    testWidgets('câu trả lời dài về đúng khung hình xoay thì câu vừa hỏi không trôi lên khuất', (tester) async {
      final host = _Host();
      await host.open(tester, [_page(long(20))]);
      await tester.enterText(find.byType(TextField), 'Câu vừa gõ');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('assistant-send')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(_toEnd(tester), closeTo(0, 1));

      host.repo.fetchReplies.add(Ok(_a('sr1', text: 'Một câu khá dài về chuyến đi. ' * 120)));
      tester.view.physicalSize = const Size(800, 360) * 3;
      await host.poll(tester);

      _expectVisible(tester, find.text('Câu vừa gõ'));
    });

    for (final (name, reply) in [('ngắn', 'Mới.'), ('dài', 'Mới. ${'Một câu khá dài về chuyến đi. ' * 120}')]) {
      testWidgets('AC 1: đang chờ ở cuối, mở màn khác, xoay ngang, câu trả lời $name về thì quay lại thấy câu trả lời',
          (tester) async {
        final host = _Host();
        await host.open(tester, [_page(_run(1, 20))]);
        await tester.enterText(find.byType(TextField), 'Câu vừa gõ');
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('assistant-send')));
        await tester.pumpAndSettle();
        expect(_toEnd(tester), closeTo(0, 1));

        final navigator = tester.state<NavigatorState>(find.byType(Navigator))
          ..push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('màn khác'))));
        await tester.pumpAndSettle();
        await rotate(tester, landscape: true);
        host.repo.fetchReplies.add(Ok(_a('sr1', text: reply)));
        await host.poll(tester);
        navigator.pop();
        await tester.pumpAndSettle();

        _expectVisible(tester, find.text('Câu vừa gõ'));
        final top = tester.getTopLeft(find.textContaining('Mới.')).dy;
        expect(top, lessThan(tester.getRect(_list).bottom - 24));
      });
    }

    for (final (name, old) in [('ngắn', _run(1, 20)), ('dài', long(20))]) {
      testWidgets('AC 2: câu trả lời dài vừa về, chưa cuộn tay, tin cũ $name: xoay đi, xoay lại vẫn thấy câu hỏi và câu trả lời',
          (tester) async {
        final host = _Host();
        await host.open(tester, [_page(old)]);
        await tester.enterText(find.byType(TextField), 'Câu vừa gõ');
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('assistant-send')));
        await tester.pumpAndSettle();
        host.repo.fetchReplies.add(Ok(_a('sr1', text: 'Mới. ${'Một câu khá dài về chuyến đi. ' * 120}')));
        await host.poll(tester);
        _expectVisible(tester, find.text('Câu vừa gõ'));

        for (final landscape in [true, false]) {
          await rotate(tester, landscape: landscape);
          _expectVisible(tester, find.text('Câu vừa gõ'));
          expect(
            tester.getTopLeft(find.textContaining('Mới.')).dy,
            lessThan(tester.getRect(_list).bottom - 24),
            reason: landscape ? 'ngang' : 'dọc',
          );
        }
      });
    }

    testWidgets('AC 4: đang chờ ở cuối, mở bàn phím, xoay, câu trả lời dài về, đóng bàn phím thì tin đứng yên',
        (tester) async {
      final host = _Host();
      await host.open(tester, [_page(long(20))]);
      await tester.enterText(find.byType(TextField), 'Câu vừa gõ');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('assistant-send')));
      await tester.pumpAndSettle();
      await _keyboard(tester, 300);
      await rotate(tester, landscape: true, keyboard: 120);
      host.repo.fetchReplies.add(Ok(_a('sr1', text: 'Một câu khá dài về chuyến đi. ' * 120)));
      await host.poll(tester);
      final before = _position(tester).pixels;

      await _keyboard(tester, 0);

      expect(_position(tester).pixels, closeTo(before, 1));
    });

    testWidgets('AC 3: chỉ chiều rộng đổi (chia đôi màn hình) giữa lúc đang cuộn thì vẫn tới đúng câu vừa gửi',
        (tester) async {
      final host = _Host();
      await host.open(tester, [_page(long(20))], size: const Size(800, 360));
      await tester.enterText(find.byType(TextField), 'Câu vừa gõ');
      await tester.pump();
      _position(tester).jumpTo(0);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('assistant-send')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      tester.view.physicalSize = const Size(400, 360) * 3;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      _expectVisible(tester, find.text('Câu vừa gõ'));
    });
  });

  testWidgets('gửi câu mới thì cuộn câu đó lên; nạp tin cũ không cuộn', (tester) async {
    final host = _Host();
    await host.open(tester, [_page(_run(1, 20))]);
    await tester.enterText(find.byType(TextField), 'Câu vừa gõ');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('assistant-send')));
    await tester.pumpAndSettle();

    _expectVisible(tester, find.text('Câu vừa gõ'));
    expect(host.repo.sent.single.conversationId, 'c1');
    host.repo.fetchReplies.add(Ok(_a('sr1', text: List.filled(60, 'Một dòng khá dài.').join('\n'))));
    final before = tester.getTopLeft(find.text('Câu vừa gõ')).dy;
    await host.poll(tester);
    expect(tester.getTopLeft(find.text('Câu vừa gõ')).dy, closeTo(before, 1), reason: 'trả lời mọc xuống dưới');
  });

  group('đề xuất trong lịch sử', () {
    testWidgets('TC-T208-16: còn hạn, lịch chưa đổi → hai nút; Đồng ý gọi applier một lần, có Hoàn tác', (tester) async {
      final host = _Host();
      final applier = _Applier(5);
      await host.open(tester, [_page([_q('u1'), _a('r1', proposal: _proposal())])], applier: applier);

      expect(find.text(_title), findsOneWidget);
      expect(_keep, findsOneWidget);
      await tester.tap(_accept);
      await tester.pumpAndSettle();

      expect(applier.applied, hasLength(1));
      expect(find.text('Đã đổi lịch trình'), findsNWidgets(2), reason: 'tiêu đề thẻ và thanh báo');
      expect(_undo, findsOneWidget);
    });

    for (final (reason, proposal, version) in [
      ('lịch đã đổi', _proposal(), 6),
      ('quá hạn', _proposal(expired: true), 5),
      ('quá hạn, chưa đọc xong lịch', _proposal(expired: true), null),
    ]) {
      testWidgets('TC-T208-17: $reason → "Đề xuất trước đó", không nút, không cảnh báo', (tester) async {
        final host = _Host();
        await host.open(tester, [_page([_q('u1'), _a('r1', proposal: proposal)])], applier: _Applier(version));

        expect(find.text(_past), findsOneWidget);
        expect(find.text(_title), findsNothing);
        expect(find.text('Hồ Xuân Hương'), findsOneWidget);
        expect(find.text('09:00'), findsOneWidget);
        expect(find.text('Bớt 150.000 đ, ước tính'), findsOneWidget);
        expect(_accept, findsNothing);
        expect(_keep, findsNothing);
        expect(find.textContaining('chưa có giờ mở cửa'), findsNothing);
        expect(find.textContaining('quá giờ'), findsNothing);
      });
    }

    testWidgets('TC-T208-17b: chưa đọc xong lịch → chưa có nút; đọc xong thì có hai nút', (tester) async {
      final host = _Host();
      final applier = _Applier(null);
      await host.open(tester, [_page([_q('u1'), _a('r1', proposal: _proposal())])], applier: applier);

      expect(find.text(_title), findsOneWidget);
      expect(find.text(_past), findsNothing);
      expect(_accept, findsNothing);

      applier.version = 5;
      tester.element(find.byType(AssistantScreen)).markNeedsBuild();
      await tester.pump();
      expect(find.text(_past), findsNothing);
      expect(_accept, findsOneWidget);
      expect(_keep, findsOneWidget);
    });

    testWidgets('TC-T208-18: đồng ý một đề xuất thì đề xuất kia thành "Đề xuất trước đó"', (tester) async {
      final host = _Host();
      await host.open(
        tester,
        [
          _page([_q('u1'), _a('r1', proposal: _proposal(name: 'Chùa Cầu')), _q('u2'), _a('r2', proposal: _proposal())]),
        ],
        applier: _Applier(5),
        size: const Size(360, 1400),
      );
      expect(_accept, findsNWidgets(2));

      await tester.tap(_accept.last);
      await tester.pumpAndSettle();

      expect(_accept, findsNothing);
      expect(find.text(_past), findsOneWidget);
      expect(tester.getTopLeft(find.text(_past)).dy, lessThan(tester.getTopLeft(find.text('Xem lịch trình')).dy));
      expect(find.text('Đã đổi lịch trình'), findsNWidgets(2));
    });

    testWidgets('không có applier thì không hiện thẻ', (tester) async {
      final host = _Host();
      await host.open(tester, [_page([_q('u1'), _a('r1', proposal: _proposal())])]);

      expect(find.text('Trả lời r1'), findsOneWidget);
      expect(find.text(_title), findsNothing);
      expect(find.text(_past), findsNothing);
    });

    testWidgets('TC-T208-25: đề xuất của câu đang dở có hai nút dù chưa đọc xong lịch', (tester) async {
      final host = _Host();
      host.repo.fetchReplies.add(Ok(_a('r1', proposal: _proposal())));
      await host.open(
        tester,
        [_page([_q('u1'), _a('r1', status: AssistantReplyStatus.pending)])],
        applier: _Applier(null),
      );
      expect(find.text('La Cà đang xem lịch trình'), findsOneWidget);

      await host.poll(tester);

      expect(find.text(_title), findsOneWidget);
      expect(_accept, findsOneWidget);
      expect(_keep, findsOneWidget);
    });
  });

  for (final byButton in [false, true]) {
    testWidgets('TC-T208-24: đang có Hoàn tác mà ${byButton ? 'bấm Xem lịch trình' : 'quay lại'} → thanh báo đóng', (
      tester,
    ) async {
      final host = _Host();
      final applier = _Applier(5);
      await host.open(tester, [_page([_q('u1'), _a('r1', proposal: _proposal())])], applier: applier);
      await tester.tap(_accept);
      // Thanh báo vừa hiện hết, chưa tới hạn 5 giây.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(_undo, findsOneWidget);

      await tester.tap(byButton ? find.text('Xem lịch trình') : find.byTooltip(L10n.back));
      await tester.pump();
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(find.byType(AssistantScreen), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
      expect(host.popped, byButton ? DateTime(2026, 12, 29) : null);
      await tester.pumpAndSettle();
    });
  }

  testWidgets('TC-T208-26: tin chưa đầy thì tự tải một lần rồi dừng, vẫn đứng ở tin mới nhất', (tester) async {
    final host = _Host();
    await host.open(tester, [_page(_run(31, 3), hasMore: true), _page(_run(1, 30), hasMore: true)]);

    expect(host.repo.befores, [null, 'm31']);
    _expectVisible(tester, find.text('Trả lời m33'));
  });

  testWidgets('TC-T208-26b: tự tải mà lỗi thì hiện Thử lại, không tự gọi lại; bấm thì tải', (tester) async {
    final host = _Host();
    await host.open(tester, [
      _page(_run(31, 3), hasMore: true),
      const Err(OfflineFailure()),
      _page(_run(1, 30)),
    ]);

    expect(host.repo.befores, [null, 'm31']);
    expect(find.text(_olderFailed), findsOneWidget);
    expect(find.text('Trả lời m31'), findsOneWidget);

    await tester.tap(_retry);
    await tester.pumpAndSettle();
    expect(host.repo.befores, [null, 'm31', 'm31']);
    expect(find.text(_olderFailed), findsNothing);
    _expectVisible(tester, find.text('Trả lời m33'));
  });

  testWidgets('TC-T208-20: cỡ chữ 130% ở khung 360×640 không tràn; nút Thử lại đủ 48', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final host = _Host();
    await host.open(
      tester,
      [
        _page([_q('u1'), _a('r1', proposal: _proposal(expired: true))], hasMore: true),
        const Err(ServerFailure()),
      ],
      applier: _Applier(5),
      size: const Size(360, 640),
    );

    expect(find.text(_past), findsOneWidget);
    expect(find.text(_olderFailed), findsOneWidget);
    expect(tester.getSize(find.ancestor(of: _retry, matching: find.byType(TextButton))).height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });
}
