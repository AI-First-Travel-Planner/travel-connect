// TASK-136 · Dùng chung cho test màn cuộc trò chuyện: máy chủ giả, bộ hẹn giờ bấm tay, khung dựng màn.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/chat/domain/chat_thread.dart';
import 'package:travel_connect/features/chat/domain/chat_thread_repository.dart';
import 'package:travel_connect/features/chat/presentation/chat_thread_screen.dart';
import 'package:travel_connect/features/chat/state/chat_list_controller.dart';
import 'package:travel_connect/features/chat/state/chat_thread_controller.dart';

import '../../support/fake_community_navigator.dart';

/// 30/12/2026 09:00 giờ máy (phiếu §10).
final threadNow = DateTime(2026, 12, 30, 9);

const peerId = 'a1';

const peerThread = ChatThread(
  id: 'c1',
  title: 'Minh Anh',
  other: AuthorRef(accountId: peerId, displayName: 'Minh Anh', username: 'minhanh'),
);

const notFound =
    ApiFailure(code: 'CHAT_CONVERSATION_NOT_FOUND', messageVi: 'Không tìm thấy cuộc trò chuyện này.');
const syncTooOld = ApiFailure(code: 'CHAT_SYNC_TOO_OLD', messageVi: 'Cần tải lại cuộc trò chuyện.');
const signedOut = UnauthenticatedFailure(code: 'AUTH_TOKEN_EXPIRED');
const rateLimited = ApiFailure(code: 'COMMON_RATE_LIMITED', messageVi: 'Bạn gửi hơi nhanh, chờ chút nhé.');
const messageInvalid = ApiFailure(code: 'CHAT_MESSAGE_INVALID', messageVi: 'Tin nhắn chưa hợp lệ. Bạn xem lại nhé.');
const recipientGone =
    ApiFailure(code: 'CHAT_RECIPIENT_UNAVAILABLE', messageVi: 'Người này không còn dùng ứng dụng.');
const messageRecalled = ApiFailure(code: 'CHAT_MESSAGE_RECALLED', messageVi: 'Tin nhắn này đã được thu hồi.');
const replyGone = ApiFailure(code: 'CHAT_REPLY_NOT_FOUND', messageVi: 'Tin bạn trả lời không còn.');

ThreadMessage message(
  int seq, {
  bool mine = false,
  String? text,
  int? sync,
  bool recalled = false,
  String? clientId,
  ThreadMessageKind kind = ThreadMessageKind.text,
  String? placeName,
  DateTime? at,
  AuthorRef? sender,
  bool hidden = false,
  int hearts = 0,
  bool hearted = false,
  ReplyQuote? reply,
}) =>
    ThreadMessage(
      id: 'm$seq',
      clientMessageId: clientId,
      seq: seq,
      syncSeq: sync ?? seq,
      kind: kind,
      isMine: mine,
      text: recalled ? null : text ?? (kind == ThreadMessageKind.text ? 'Tin $seq' : null),
      placeName: placeName,
      recalled: recalled,
      sender: sender,
      hiddenByBlock: hidden,
      heartCount: hearts,
      isHeartedByMe: hearted,
      replyTo: reply,
      createdAt: (at ?? threadNow.subtract(const Duration(minutes: 5))).toUtc(),
    );

/// Dòng trích máy chủ trả cho tin trả lời [to].
ReplyQuote quoteOf(ThreadMessage to, {String? senderId = peerId}) => ReplyQuote(
      messageId: to.id,
      preview: to.text ?? '',
      senderId: to.isMine ? 'me' : senderId,
      isMine: to.isMine,
      recalled: to.recalled,
    );

/// Các tin từ [from] đến [to] của người kia.
List<ThreadMessage> messages(int from, int to) => [for (var i = from; i <= to; i++) message(i)];

/// Máy chủ giả: giữ tin, trả trang theo đúng luật của `chat-api.md` §2.4. Đặt các hàm `on…` để đổi một câu trả lời.
class FakeThreadRepository implements ChatThreadRepository {
  FakeThreadRepository({List<ThreadMessage> messages = const [], this.thread = peerThread}) : stored = [...messages] {
    latestSyncSeq = stored.fold(0, (max, m) => m.syncSeq > max ? m.syncSeq : max);
  }

  ChatThread thread;
  final List<ThreadMessage> stored;
  late int latestSyncSeq;

  /// Lời gọi theo thứ tự: `open a1`, `load`, `before 101`, `since 45`, `send A`, `read 42`, `heart m5`, `unheart m5`,
  /// `recall m5`, `mute`, `unmute`.
  final log = <String>[];

  /// `(clientMessageId, Idempotency-Key)` của từng lần gửi.
  final sendKeys = <(String, String)>[];

  /// `replyToMessageId` của từng lần gửi.
  final replies = <String?>[];

  Future<Result<ChatThread>> Function()? onOpen;
  Future<Result<ThreadPage>> Function(int? before, int? since)? onMessages;
  Future<Result<ThreadMessage>> Function(String clientId, String text)? onSend;
  Future<Result<void>> Function(int upToSeq)? onRead;
  Future<Result<void>> Function(String messageId, bool on)? onHeart;
  Future<Result<ThreadMessage>> Function(String messageId)? onRecall;
  Future<Result<void>> Function(bool muted)? onMute;

  List<String> logOf(String prefix) => [...log.where((l) => l.startsWith(prefix))];

  /// Tin mới hoặc bản mới của tin cũ.
  void put(ThreadMessage m) {
    stored
      ..removeWhere((old) => old.id == m.id)
      ..add(m)
      ..sort((a, b) => a.seq.compareTo(b.seq));
    if (m.syncSeq > latestSyncSeq) latestSyncSeq = m.syncSeq;
  }

  /// Nhận tin của mình như máy chủ: gửi lại cùng `clientMessageId` thì ra cùng tin.
  ThreadMessage accept(String clientId, String text, {String? replyTo}) {
    final old = stored.where((m) => m.clientMessageId == clientId).firstOrNull;
    if (old != null) return old;
    final next = message(
      (stored.lastOrNull?.seq ?? 0) + 1,
      sync: latestSyncSeq + 1,
      mine: true,
      text: text,
      clientId: clientId,
      at: threadNow,
      reply: switch (stored.where((m) => m.id == replyTo).firstOrNull) { final to? => quoteOf(to), null => null },
    );
    put(next);
    return next;
  }

  /// Thả, bỏ tim như máy chủ: tăng `syncSeq` của tin.
  void acceptHeart(String messageId, bool on) {
    final m = stored.firstWhere((m) => m.id == messageId);
    if (m.isHeartedByMe == on) return;
    put(message(
      m.seq,
      sync: latestSyncSeq + 1,
      mine: m.isMine,
      text: m.text,
      clientId: m.clientMessageId,
      at: m.createdAt,
      sender: m.sender,
      hearts: m.heartCount + (on ? 1 : -1),
      hearted: on,
      reply: m.replyTo,
    ));
  }

  /// Thu hồi như máy chủ, kể cả khi người kia làm từ máy của họ.
  ThreadMessage acceptRecall(String messageId) {
    final m = stored.firstWhere((m) => m.id == messageId);
    final gone = message(
      m.seq,
      sync: latestSyncSeq + 1,
      mine: m.isMine,
      clientId: m.clientMessageId,
      at: m.createdAt,
      sender: m.sender,
      recalled: true,
    );
    put(gone);
    return gone;
  }

  ThreadPage page({int? before, int? since}) {
    if (since != null) {
      return ThreadPage(
        messages: [...stored.where((m) => m.syncSeq > since)],
        latestSyncSeq: latestSyncSeq,
        hasMore: false,
      );
    }
    final older = [...stored.where((m) => before == null || m.seq < before)];
    final start = older.length > threadPageSize ? older.length - threadPageSize : 0;
    return ThreadPage(messages: older.sublist(start), latestSyncSeq: latestSyncSeq, hasMore: start > 0);
  }

  @override
  Future<Result<ChatThread>> openDirect(String accountId) {
    log.add('open $accountId');
    return onOpen?.call() ?? Future.value(Ok(thread));
  }

  @override
  Future<Result<ChatThread>> openTripGroup(String tripId) {
    log.add('group $tripId');
    return onOpen?.call() ?? Future.value(Ok(thread));
  }

  @override
  Future<Result<ThreadPage>> messages(String conversationId, {int? before, int? since}) {
    log.add(since != null ? 'since $since' : (before != null ? 'before $before' : 'load'));
    return onMessages?.call(before, since) ?? Future.value(Ok(page(before: before, since: since)));
  }

  @override
  Future<Result<ThreadMessage>> send(
    String conversationId, {
    required String clientMessageId,
    required String text,
    required String idempotencyKey,
    String? replyToMessageId,
  }) {
    log.add('send $text');
    sendKeys.add((clientMessageId, idempotencyKey));
    replies.add(replyToMessageId);
    return onSend?.call(clientMessageId, text) ??
        Future.value(Ok(accept(clientMessageId, text, replyTo: replyToMessageId)));
  }

  @override
  Future<Result<void>> setHeart(String conversationId, String messageId, bool on) {
    log.add('${on ? 'heart' : 'unheart'} $messageId');
    if (onHeart case final answer?) return answer(messageId, on);
    acceptHeart(messageId, on);
    return Future.value(const Ok(null));
  }

  @override
  Future<Result<ThreadMessage>> recall(String conversationId, String messageId) {
    log.add('recall $messageId');
    return onRecall?.call(messageId) ?? Future.value(Ok(acceptRecall(messageId)));
  }

  @override
  Future<Result<void>> markRead(String conversationId, int upToSeq) {
    log.add('read $upToSeq');
    return onRead?.call(upToSeq) ?? Future.value(const Ok(null));
  }

  /// Khung giả chỉ mang `seq`; tin lấy từ [stored].
  @override
  ThreadMessage? messageFromFrame(Object? json) =>
      stored.where((m) => m.seq == (json as Map<String, dynamic>)['seq']).firstOrNull;

  @override
  Future<Result<void>> setMuted(String conversationId, bool muted) {
    log.add(muted ? 'mute' : 'unmute');
    return onMute?.call(muted) ?? Future.value(const Ok(null));
  }
}

/// Bộ hẹn giờ bấm tay: giữ từng lần hẹn, [fire] chạy lần hẹn còn sống.
class ManualTimers {
  final delays = <Duration>[];
  _ManualTimer? _active;

  Timer create(Duration delay, void Function() callback) {
    delays.add(delay);
    return _active = _ManualTimer(callback);
  }

  bool get isPending => _active?.isActive ?? false;

  /// Hết giờ chờ. Test màn gọi hàm này rồi `pump`.
  void tick() {
    final timer = _active;
    expect(timer?.isActive, isTrue, reason: 'không có lần hỏi nào đang hẹn');
    timer!
      ..isActive = false
      ..callback();
  }

  /// [tick] rồi chạy hết việc đang đợi; không dùng được trong `testWidgets`.
  Future<void> fire() async {
    tick();
    await pumpEventQueue();
  }
}

class _ManualTimer implements Timer {
  _ManualTimer(this.callback);

  final void Function() callback;

  @override
  bool isActive = true;

  @override
  int get tick => 0;

  @override
  void cancel() => isActive = false;
}

List<Override> threadOverrides(
  FakeThreadRepository repo, {
  ManualTimers? timers,
  MockCommunityRepository? community,
  FakeCommunityNavigator? navigator,
}) =>
    [
      ...communityOverrides(
        community ?? MockCommunityRepository(latency: Duration.zero),
        navigator ?? FakeCommunityNavigator(),
      ),
      chatThreadRepositoryProvider.overrideWithValue(repo),
      chatPollTimerProvider.overrideWithValue((timers ?? ManualTimers()).create),
      chatClockProvider.overrideWithValue(() => threadNow),
    ];

Future<ProviderContainer> pumpThread(
  WidgetTester tester,
  FakeThreadRepository repo, {
  ManualTimers? timers,
  MockCommunityRepository? community,
  double width = 390,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  bool settle = true,
  ChatThreadScreen screen = const ChatThreadScreen(accountId: peerId),
}) async {
  tester.view.physicalSize = Size(width * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  // Bảng màu là bảng tĩnh, ngoài app thật thì phải tự đổi.
  AppColors.apply(brightness);
  addTearDown(() => AppColors.apply(Brightness.light));
  await tester.pumpWidget(
    ProviderScope(
      overrides: threadOverrides(repo, timers: timers, community: community),
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => screen)),
            child: const Text('Trang gốc'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Trang gốc'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }
  return ProviderScope.containerOf(tester.element(find.byType(ChatThreadScreen)));
}
