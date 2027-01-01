import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/utils/format.dart' show clock;
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/chat_thread.dart';
import '../state/chat_list_controller.dart' show chatClockProvider;
import '../state/chat_thread_controller.dart';
import 'widgets/chat_info_sheet.dart';
import 'widgets/message_bubble.dart';
import 'widgets/message_composer.dart';
import 'widgets/message_menu.dart';
import 'widgets/reply_bar.dart';

/// Còn cách đầu danh sách chừng này thì tải tin cũ.
const double _olderDistance = 400;

/// Vòng quay và dòng báo hỏng ở đầu danh sách cao bằng nhau, để đổi qua lại thì nút Thử lại không bị khuất.
const double _topHeight = 96;

/// Lệch chừng này vẫn coi là đang ở cuối.
const double _endSlack = 24;

/// Cuộc trò chuyện riêng với một người (RD-03g), hoặc nhóm của chuyến. Prototype: `spikes/design/man-03.js` (`SCREEN.chat`).
class ChatThreadScreen extends ConsumerStatefulWidget {
  const ChatThreadScreen({super.key, required String this.accountId})
      : thread = null,
        tripId = null;

  /// Mở cuộc đã có, từ danh sách, tìm, "Nhắn cho ai?".
  const ChatThreadScreen.thread(ChatThread this.thread, {super.key})
      : accountId = null,
        tripId = null;

  /// Mở nhóm của chuyến, từ Quản lý chuyến đi.
  const ChatThreadScreen.trip(String this.tripId, {super.key})
      : accountId = null,
        thread = null;

  final String? accountId;
  final ChatThread? thread;
  final String? tripId;

  @override
  ConsumerState<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends ConsumerState<ChatThreadScreen> {
  final _draft = TextEditingController();
  final _input = FocusNode();

  /// Snackbar của các thao tác trên tin hiện trong khung danh sách, ngay trên ô nhập.
  final _notices = GlobalKey<ScaffoldMessengerState>();
  final _list = GlobalKey<_MessageListState>();
  late final AppLifecycleListener _lifecycle;

  /// Giữ một bản suốt đời màn: route dựng lại có thể đưa vào một [ChatThread] khác cùng nội dung.
  late final ThreadTarget _target = (accountId: widget.accountId, thread: widget.thread, tripId: widget.tripId);

  ChatThreadController get _controller => ref.read(chatThreadControllerProvider(_target).notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: (s) => _controller.onLifecycle(s));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Màn, tấm, hộp thoại khác nằm trên thì ngừng hỏi tin mới (§6 quy tắc 5).
    _controller.setCovered(!(ModalRoute.isCurrentOf(context) ?? true));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _draft.dispose();
    _input.dispose();
    super.dispose();
  }

  void _send(String text) {
    _list.currentState?.toEnd();
    unawaited(_controller.send(text));
  }

  void _notify(String text) => _notices.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  /// Menu của một tin (TASK-197). Tin có thể đổi trong lúc menu, hộp thoại đang mở nên đọc lại trước khi làm.
  Future<void> _openMenu(ThreadMessage message, BubbleAnchor anchor) async {
    final id = message.id;
    final state = ref.read(chatThreadControllerProvider(_target));
    final action = await showMessageMenu(
      context,
      anchor: anchor,
      mine: message.isMine,
      hearted: state.heartOf(message).mine,
      canReply: state.canSend,
      canCopy: _hasText(message),
    );
    if (action == null || !mounted) return;
    final now = _controller.usable(id);
    if (now == null) return;
    switch (action) {
      case MessageAction.heart || MessageAction.unheart:
        final failure = await _controller.setHeart(id, action == MessageAction.heart);
        if (failure != null && mounted) _notify(communityFailureText(context, failure));
      case MessageAction.reply:
        if (!ref.read(chatThreadControllerProvider(_target)).canSend) return;
        _controller.startReply(id);
        _input.requestFocus();
      case MessageAction.copy:
        if (!_hasText(now)) return;
        await Clipboard.setData(ClipboardData(text: now.text!));
        if (mounted) _notify(context.l10n.chatCopied);
      case MessageAction.recall:
        await _recall(id);
    }
  }

  /// Thu hồi là xoá hẳn ở mọi bên và chưa có Hoàn tác nên hỏi lại trước.
  Future<void> _recall(String id) async {
    final l10n = context.l10n;
    final confirmed = await showAppDialog(
      context: context,
      title: l10n.chatRecallTitle,
      message: l10n.chatRecallBody,
      confirm: l10n.chatRecall,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    final result = await _controller.recall(id);
    if (!mounted) return;
    switch (result) {
      case Ok():
        _notify(l10n.chatRecallDone);
      case Err(:final failure):
        _notify(communityFailureText(context, failure));
      case null:
        break;
    }
  }

  Future<void> _unblock() async {
    final failure = await _controller.unblock();
    if (failure != null && mounted) showCommunitySnack(context, communityFailureText(context, failure));
  }

  @override
  Widget build(BuildContext context) {
    // Hết phiên thì bỏ chữ đang gõ của người trước.
    ref.listen(communitySessionProvider, (_, _) => _draft.clear());
    final state = ref.watch(chatThreadControllerProvider(_target));
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              thread: state.thread,
              onInfo: state.phase == ThreadPhase.ready && state.thread?.muted != null
                  ? () => showChatInfoSheet(context, _target)
                  : null,
            ),
            Expanded(
              child: ScaffoldMessenger(
                key: _notices,
                child: Scaffold(backgroundColor: AppOverlay.transparent, body: _body(context, state)),
              ),
            ),
            if (state.phase != ThreadPhase.blocked) ?_footer(context, state),
          ],
        ),
      ),
      // Nằm ngoài thân màn để câu báo bỏ chặn hỏng hiện ở trên, không che nút Bỏ chặn.
      bottomNavigationBar: state.phase == ThreadPhase.blocked ? SafeArea(child: _footer(context, state)!) : null,
    );
  }

  Widget _body(BuildContext context, ChatThreadState state) => switch (state.phase) {
        ThreadPhase.loading => const StateView.loading(skeleton: _ThreadSkeleton()),
        ThreadPhase.failed => StateView.failure(state.failure!, onRetry: _controller.retry),
        ThreadPhase.unavailable =>
          StateView.empty(message: state.failure?.displayMessage ?? context.l10n.stateErrorMessage),
        ThreadPhase.blocked => _Hello(thread: state.thread),
        ThreadPhase.ready when state.messages.isEmpty && state.pending.isEmpty =>
          _Hello(thread: state.thread, greeting: state.canSend),
        ThreadPhase.ready => _MessageList(
            key: _list,
            state: state,
            now: ref.watch(chatClockProvider)(),
            onOlder: _controller.loadOlder,
            onRetryOlder: () => _controller.loadOlder(retry: true),
            onResend: _controller.resend,
            onNewestVisible: _controller.newestVisible,
            onOpenMenu: _openMenu,
          ),
      };

  Widget? _footer(BuildContext context, ChatThreadState state) {
    final l10n = context.l10n;
    return switch (state.phase) {
      ThreadPhase.blocked => _FooterNote(
          text: l10n.personBlockedTitle(state.thread?.title ?? L10n.meUnnamed),
          action: AppButton(label: l10n.personUnblock, variant: AppButtonVariant.tonal, onPressed: _unblock),
        ),
      ThreadPhase.ready when !state.canSend => _FooterNote(text: l10n.chatRecipientGone),
      ThreadPhase.ready => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.replyingTo case final original?)
              ReplyBar(
                name: original.isMine ? l10n.chatMe : _senderName(context, state.thread!, original),
                text: _lines(context, original).last,
                onStop: _controller.stopReply,
              ),
            MessageComposer(controller: _draft, focusNode: _input, onSend: _send),
          ],
        ),
      _ => null,
    };
  }
}

bool _hasText(ThreadMessage message) => message.text?.isNotEmpty ?? false;

/// Tên người gửi một tin không phải của mình.
String _senderName(BuildContext context, ChatThread thread, ThreadMessage message) =>
    thread.isGroup ? message.sender?.displayName ?? context.l10n.chatDeletedUser : thread.title;

/// Thẻ ảnh, nơi, bài làm ở TASK-198; trước đó hiện câu thay thế rồi tới chữ kèm theo.
List<String> _lines(BuildContext context, ThreadMessage message) {
  final l10n = context.l10n;
  if (message.hiddenByBlock) return [l10n.chatHiddenByBlock];
  if (message.recalled) return [l10n.chatRecalled];
  final hasText = _hasText(message);
  final instead = switch (message.kind) {
    ThreadMessageKind.text => hasText ? null : l10n.chatUnknownKind,
    ThreadMessageKind.image => l10n.chatSentImage,
    ThreadMessageKind.place =>
      message.placeName == null ? l10n.chatSentUnknownPlace : l10n.chatSentPlace(message.placeName!),
    ThreadMessageKind.post => l10n.chatSentPost,
    ThreadMessageKind.unknown => l10n.chatUnknownKind,
  };
  return [?instead, if (hasText) message.text!];
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.thread, this.onInfo});

  /// `null` là chưa mở được cuộc nên chưa có tên.
  final ChatThread? thread;

  /// `null` là chưa có gì để mở tấm Thông tin.
  final VoidCallback? onInfo;

  @override
  Widget build(BuildContext context) {
    final username = thread?.other?.username;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s2, AppSize.layoutGutter, AppSpace.s2),
      child: Row(
        children: [
          AppIconButton(
            icon: AppIcons.arrowLeft,
            label: context.l10n.chatThreadBack,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          if (thread case final thread?) ...[
            const SizedBox(width: AppSpace.s1),
            Expanded(
              // Trình đọc màn hình đã có nút Thông tin.
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: onInfo,
                child: Row(
                  children: [
                    CommunityAvatar(name: thread.title, photo: thread.other?.avatar),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              thread.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                            ),
                          ),
                          if (username != null)
                            Text(
                              '@$username',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (onInfo case final onInfo?)
              AppIconButton(icon: AppIcons.info, label: context.l10n.chatInfo, onPressed: onInfo),
          ],
        ],
      ),
    );
  }
}

/// Cuộc chưa có tin, hoặc đã bỏ tin vì chặn: ảnh và tên ở giữa.
class _Hello extends StatelessWidget {
  const _Hello({required this.thread, this.greeting = false});

  final ChatThread? thread;
  final bool greeting;

  @override
  Widget build(BuildContext context) {
    final thread = this.thread;
    if (thread == null) return const SizedBox.shrink();
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CommunityAvatar(name: thread.title, photo: thread.other?.avatar, size: 72),
            const SizedBox(height: AppSpace.s3),
            Text(
              thread.title,
              textAlign: TextAlign.center,
              style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
            ),
            if (greeting) ...[
              const SizedBox(height: AppSpace.s1),
              Text(
                context.l10n.chatGreeting,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Thay ô nhập khi không nhắn được.
class _FooterNote extends StatelessWidget {
  const _FooterNote({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s3),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  text,
                  textAlign: action == null ? TextAlign.center : TextAlign.start,
                  style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ),
            if (action case final action?) ...[const SizedBox(width: AppSpace.s3), action],
          ],
        ),
      );
}

/// Một dòng của danh sách: tin của máy chủ hoặc tin đang chờ trên máy.
class _Entry {
  _Entry.message(ThreadMessage this.message)
      : pending = null,
        key = message.clientMessageId ?? message.id,
        mine = message.isMine,
        at = message.createdAt.toLocal();

  _Entry.pending(PendingMessage this.pending)
      : message = null,
        key = pending.clientMessageId,
        mine = true,
        at = pending.createdAt.toLocal();

  final ThreadMessage? message;
  final PendingMessage? pending;

  /// Giữ nguyên khi tin trên máy thành tin của máy chủ.
  final String key;
  final bool mine;
  final DateTime at;

  bool isSameDay(_Entry other) => DateUtils.isSameDay(at, other.at);

  /// Cùng người gửi. Cuộc riêng chỉ có hai bên nên người gửi luôn khớp.
  bool isSameSender(_Entry other) =>
      mine == other.mine && (mine || message?.sender?.accountId == other.message?.sender?.accountId);
}

/// Danh sách tin, tin mới ở dưới. Cuộn từ dưới lên nên trang tin cũ nối vào đầu không làm nhảy chỗ đang đọc.
///
/// Chia hai phần: phần đã có lúc rời cuối, và phần tới sau. Phần tới sau mọc xuống dưới nên cũng không đẩy chỗ đang
/// đọc, kể cả tin phải nằm trên tin chưa gửi được; về tới cuối thì xếp lại đúng thứ tự.
class _MessageList extends StatefulWidget {
  const _MessageList({
    super.key,
    required this.state,
    required this.now,
    required this.onOlder,
    required this.onRetryOlder,
    required this.onResend,
    required this.onNewestVisible,
    required this.onOpenMenu,
  });

  final ChatThreadState state;
  final DateTime now;
  final VoidCallback onOlder;
  final VoidCallback onRetryOlder;
  final void Function(String clientMessageId) onResend;
  final void Function(int? seq) onNewestVisible;
  final void Function(ThreadMessage message, BubbleAnchor anchor) onOpenMenu;

  @override
  State<_MessageList> createState() => _MessageListState();
}

class _MessageListState extends State<_MessageList> {
  final _scroll = ScrollController();
  final _center = GlobalKey();
  final _newest = GlobalKey();

  /// Chỗ của từng bong bóng theo id tin, để menu bám theo.
  final _anchors = <String, BubbleAnchor>{};

  bool _atEnd = true;

  /// Các dòng đã có và `seq` cũ nhất ở lần dựng cuối cùng còn ở cuối.
  Set<String> _known = const {};
  int _oldest = 0;

  /// Tin của người kia trong lượt mới nhất, để trình đọc màn hình đọc lên.
  Set<String> _fresh = const {};

  @override
  void initState() {
    super.initState();
    _fresh = _arrived(const []);
    _scroll.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(_MessageList old) {
    super.didUpdateWidget(old);
    final before = old.state.messages;
    if (identical(before, widget.state.messages)) return;
    final arrived = _arrived(before);
    if (arrived.isNotEmpty) _fresh = arrived;
    // Vừa tải lại cả trang, không còn tin nào chung: không có chỗ đọc nào để giữ.
    final ids = {for (final m in widget.state.messages) m.id};
    if (before.isNotEmpty && !before.any((m) => ids.contains(m.id))) _known = const {};
  }

  Set<String> _arrived(List<ThreadMessage> before) {
    final old = {for (final m in before) m.id};
    return {
      for (final m in widget.state.messages)
        if (!m.isMine && m.seq > widget.state.openedAt && !old.contains(m.id)) m.id,
    };
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Về cuối và cuộn theo tin mới từ đây.
  void toEnd() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() => _atEnd = true);
  }

  void _onScroll() {
    if (_scroll.position.pixels > _scroll.position.minScrollExtent + _endSlack) _atEnd = false;
    _afterLayout();
  }

  bool _onScrollEnd(ScrollEndNotification _) {
    final position = _scroll.position;
    if (!_atEnd && position.pixels <= position.minScrollExtent + _endSlack) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_scroll.position.isScrollingNotifier.value) toEnd();
      });
      WidgetsBinding.instance.ensureVisualUpdate();
    }
    return false;
  }

  void _afterLayout() {
    if (!mounted || !_scroll.hasClients) return;
    final position = _scroll.position;
    if (!position.hasContentDimensions) return;
    if (_atEnd && position.pixels != 0 && !position.isScrollingNotifier.value) position.jumpTo(0);
    if (position.pixels > position.maxScrollExtent - _olderDistance) widget.onOlder();
    widget.onNewestVisible(_isNewestVisible() ? widget.state.messages.lastOrNull?.seq : null);
  }

  /// Thấy tới mép dưới của tin mới nhất từ máy chủ.
  bool _isNewestVisible() {
    final bubble = _newest.currentContext?.findRenderObject();
    final view = context.findRenderObject();
    if (bubble is! RenderBox || view is! RenderBox || !bubble.attached || !bubble.hasSize) return false;
    final bottom = bubble.localToGlobal(Offset(0, bubble.size.height), ancestor: view).dy;
    return bottom > 0 && bottom <= view.size.height + 1;
  }

  @override
  Widget build(BuildContext context) {
    final sorted = [
      for (final m in widget.state.messages) _Entry.message(m),
      for (final p in widget.state.pending) _Entry.pending(p),
    ];
    if (_atEnd || _known.isEmpty) {
      _known = {for (final e in sorted) e.key};
      _oldest = widget.state.messages.firstOrNull?.seq ?? 0;
    }
    bool isAbove(_Entry e) => _known.contains(e.key) || (e.message != null && e.message!.seq < _oldest);
    final above = sorted.where(isAbove);
    final split = above.length;
    final entries = [...above, ...sorted.where((e) => !isAbove(e))];
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterLayout());
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        // Bàn phím mở, đóng làm đổi khung nhìn mà không dựng lại danh sách.
        WidgetsBinding.instance.addPostFrameCallback((_) => _afterLayout());
        return false;
      },
      child: NotificationListener<ScrollEndNotification>(
        onNotification: _onScrollEnd,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
          child: CustomScrollView(
            controller: _scroll,
            reverse: true,
            center: _center,
            slivers: [
              if (split < entries.length)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [for (var i = split; i < entries.length; i++) _row(context, entries, i)],
                  ),
                ),
              SliverList.builder(
                key: _center,
                itemCount: split + 1,
                itemBuilder: (context, i) => i == split ? _top(context) : _row(context, entries, split - 1 - i),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Đầu danh sách: đang tải tin cũ, hoặc tải hỏng.
  Widget _top(BuildContext context) {
    final l10n = context.l10n;
    final failed = widget.state.olderFailure != null;
    if (!failed && !widget.state.hasMore) return const SizedBox(height: AppSpace.s2);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _topHeight),
      child: failed
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.chatOlderFailed,
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(AppSize.touchMin, AppSize.touchMin)),
                  onPressed: widget.onRetryOlder,
                  child: Text(l10n.stateRetry),
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _row(BuildContext context, List<_Entry> entries, int i) {
    final entry = entries[i];
    final above = i == 0 ? null : entries[i - 1];
    final below = i == entries.length - 1 ? null : entries[i + 1];
    final newDay = above == null || !above.isSameDay(entry);
    final sameRun = !newDay && above.isSameSender(entry);
    final message = entry.message;
    final isNewest = message != null && message.id == widget.state.messages.last.id;
    return Column(
      key: ValueKey(entry.key),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (newDay)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.s2, bottom: AppSpace.s3),
            child: Semantics(
              header: true,
              child: Text(
                _day(context, entry.at),
                textAlign: TextAlign.center,
                style: AppTypography.bodySm.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        if (!sameRun && !newDay) const SizedBox(height: AppSpace.s1),
        if (widget.state.thread!.isGroup && !entry.mine && !sameRun)
          Padding(
            padding: const EdgeInsets.only(left: AppSpace.s3, bottom: AppSpace.s1),
            // Nhãn của bong bóng đã đọc tên.
            child: ExcludeSemantics(
              child: Text(
                _senderName(context, widget.state.thread!, message!),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
            ),
          ),
        KeyedSubtree(
          key: isNewest ? _newest : null,
          child: _bubble(
            context,
            entry,
            lastOfRun: below == null || !below.isSameSender(entry) || !below.isSameDay(entry),
            announce: _fresh.contains(message?.id),
          ),
        ),
        if (entry.pending case final p?)
          PendingStatus(
            sending: p.isSending,
            reason: p.failure?.displayMessage,
            onResend: p.canResend ? () => widget.onResend(p.clientMessageId) : null,
          ),
        // Dòng nào cũng chừa như nhau, để có dòng mới bên dưới thì chiều cao không đổi. Cũng là chỗ cho bóng.
        const SizedBox(height: AppSpace.s2),
      ],
    );
  }

  Widget _bubble(BuildContext context, _Entry entry, {required bool lastOfRun, required bool announce}) {
    final l10n = context.l10n;
    final state = widget.state;
    final message = entry.message;
    final lines = message == null ? [entry.pending!.text] : _lines(context, message);
    final quote = switch (entry) {
      _Entry(message: ThreadMessage(:final replyTo?)) => _quote(context, replyTo),
      _Entry(pending: PendingMessage(:final replyTo?)) => l10n.chatSaid(
          replyTo.isMine ? l10n.chatMe : _senderName(context, state.thread!, replyTo),
          _lines(context, replyTo).last,
        ),
      _ => null,
    };
    final hearts = message == null ? 0 : state.heartOf(message).count;
    final label = l10n.chatMessageLabel(
      entry.mine ? l10n.chatMe : _senderName(context, state.thread!, message!),
      [if (quote != null) l10n.chatReplySpoken(quote), ...lines].join('. '),
      clock(entry.at.hour * 60 + entry.at.minute),
    );
    final recalling = state.recalling.contains(message?.id);
    final anchor = message == null || message.isGone || recalling
        ? null
        : _anchors.putIfAbsent(message.id, BubbleAnchor.new);
    return MessageBubble(
      lines: lines,
      quote: quote,
      hearts: hearts,
      semanticsLabel: hearts == 0 ? label : l10n.chatHeartsSpoken(label, hearts),
      mine: entry.mine,
      lastOfRun: lastOfRun,
      recalled: message?.isGone ?? false,
      sending: recalling || (entry.pending?.isSending ?? false),
      announce: announce,
      anchor: anchor,
      onOpenMenu: anchor == null ? null : () => widget.onOpenMenu(message!, anchor),
    );
  }

  /// "{người}: {trích}". Không tra được tên thì chỉ có nội dung.
  String _quote(BuildContext context, ReplyQuote quote) {
    final l10n = context.l10n;
    final text = quote.recalled ? l10n.chatRecalled : quote.preview;
    final name = quote.isMine ? l10n.chatMe : _quotedName(context, quote.senderId);
    return name == null ? text : l10n.chatSaid(name, text);
  }

  String? _quotedName(BuildContext context, String? senderId) {
    if (senderId == null) return context.l10n.chatDeletedUser;
    final thread = widget.state.thread!;
    if (!thread.isGroup) return thread.title;
    return thread.members
        .followedBy([for (final m in widget.state.messages) ?m.sender])
        .where((person) => person.accountId == senderId)
        .firstOrNull
        ?.displayName;
  }

  String _day(BuildContext context, DateTime at) {
    final l10n = context.l10n;
    final now = widget.now;
    if (DateUtils.isSameDay(at, now)) return l10n.chatToday;
    if (DateUtils.isSameDay(at, DateTime(now.year, now.month, now.day - 1))) return l10n.chatYesterday;
    final date = l10n.commentDate(at.day, at.month);
    return at.year == now.year ? date : l10n.chatDayWithYear(date, '${at.year}');
  }
}

/// Khung xương: vài bong bóng hai bên.
class _ThreadSkeleton extends StatelessWidget {
  const _ThreadSkeleton();

  static const _bubbles = [(false, 200.0), (false, 140.0), (true, 180.0), (false, 240.0), (true, 120.0)];

  @override
  Widget build(BuildContext context) => Semantics(
        label: context.l10n.stateLoading,
        container: true,
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (mine, width) in _bubbles)
                Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: width,
                    height: AppSize.touchMin,
                    margin: const EdgeInsets.only(bottom: AppSpace.s3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
}
