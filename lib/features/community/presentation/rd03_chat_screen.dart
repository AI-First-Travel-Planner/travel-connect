import '../../../core/design_system/tokens/app_overlay.dart';

import 'package:flutter/material.dart';

import 'dart:async';

import 'package:flutter/services.dart';

import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../trips/data/rd13_data.dart';
import '../../trips/presentation/rd_poll_card.dart';
import '../../trips/presentation/rd13_shell.dart';
import '../../trips/presentation/rd13_polls_tab.dart';
import '../../trips/presentation/rd13_style.dart';
import '../data/rd03_data.dart';
import '../data/rd08_data.dart';
import '../data/rd09_data.dart';
import '../data/rd10_data.dart';
import 'rd08_profile_screen.dart';
import 'rd03_list_screen.dart';
import 'rd09_post_screen.dart';
import 'rd10_shared_trip_screen.dart';

class Rd03ChatScreen extends StatefulWidget {
  const Rd03ChatScreen({
    super.key,

    required this.chatKey,

    this.onChanged,

    this.highlightIndex,
  });

  final String chatKey;

  final VoidCallback? onChanged;

  final int? highlightIndex;

  @override
  State<Rd03ChatScreen> createState() => _Rd03ChatScreenState();
}

class _Rd03ChatScreenState extends State<Rd03ChatScreen> {
  final ScrollController _scroll = ScrollController();

  final TextEditingController _input = TextEditingController();

  Timer? _botTimer;

  int? _replyToIndex;

  int? _highlightIndex;

  bool _inSearch = false;

  final TextEditingController _searchInput = TextEditingController();
  final FocusNode _composerFocus = FocusNode();
  final GlobalKey _targetKey = GlobalKey();
  Timer? _highlightTimer;
  bool _popupOpen = false;
  bool _showSearchTarget = false;

  late final Rd03Chat _chat = Rd03Data.chats[widget.chatKey]!;

  Trip? get _trip => Rd03Data.tripFor(_chat, _app);

  String? get _replyText {
    final index = _replyToIndex;

    if (index == null || index < 0 || index >= _chat.messages.length) return null;

    final m = _chat.messages[index];

    return m.isSystem ? null : ': ';
  }

  AppState get _app => AppScope.read(context);

  @override
  void initState() {
    super.initState();

    Rd03Data.markRead(_chat);

    _input.text = _chat.draft;

    _replyToIndex = _chat.replyToId == null
        ? null
        : _chat.messages.indexWhere((m) => m.id == _chat.replyToId);

    if (_replyToIndex == -1) _replyToIndex = null;
    final index = widget.highlightIndex;
    if (index != null && index >= 0 && index < _chat.messages.length) {
      _reveal(index);
    }
  }

  @override
  void dispose() {
    if (_botTimer?.isActive == true) _chat.waitingBot = false;
    _botTimer?.cancel();
    _highlightTimer?.cancel();
    _composerFocus.dispose();
    _chat.draft = _input.text;

    _chat.replyToId = _replyText == null
        ? null
        : _chat.messages[_replyToIndex!].id;

    _searchInput.dispose();

    _scroll.dispose();

    _input.dispose();

    super.dispose();
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {});

    widget.onChanged?.call();
  }

  void _reveal(int index) {
    _highlightTimer?.cancel();
    _showSearchTarget = true;
    _highlightIndex = index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _inSearch || _highlightIndex != index) return;
      final target = _targetKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(target, alignment: 0.4);
      }
      _highlightTimer = Timer(const Duration(milliseconds: 1600), () {
        if (mounted) setState(() => _highlightIndex = null);
      });
    });
  }

  void _toBottom() {
    if (!mounted || _inSearch) return;
    if (_showSearchTarget) {
      setState(() {
        _showSearchTarget = false;
        _highlightIndex = null;
      });
      return;
    }
    if (_scroll.positions.length == 1) {
      _scroll.jumpTo(_scroll.position.minScrollExtent);
    }
  }

  void _send({String? override}) {
    final text = (override ?? _input.text).trim();

    if (text.isEmpty) return;

    final replyId =
        _replyToIndex != null && _replyToIndex! < _chat.messages.length
        ? _chat.messages[_replyToIndex!].id
        : null;

    Rd03Data.sendText(_chat, text, replyToId: replyId);

    _input.clear();

    _replyToIndex = null;

    _chat.replyToId = null;

    _refresh();

    WidgetsBinding.instance.addPostFrameCallback((_) => _toBottom());

    if (_chat.isGroup && Rd03Data.asksBot(text) && !_chat.waitingBot) {
      _chat.waitingBot = true;

      _refresh();

      _botTimer?.cancel();

      _botTimer = Timer(const Duration(milliseconds: 1200), () {
        if (!mounted) return;

        final chat = Rd03Data.chats[widget.chatKey];

        if (chat == null || !identical(chat, _chat)) return;

        for (final reply in Rd03Data.botResponses(_app, text, trip: _trip)) {
          Rd03Data.append(chat, reply);
        }

        chat.waitingBot = false;

        _refresh();

        WidgetsBinding.instance.addPostFrameCallback((_) => _toBottom());
      });
    }
  }

  void _toast(String text, {VoidCallback? undo}) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(text),

        action: undo == null
            ? null
            : SnackBarAction(label: L10n.undo, onPressed: undo),
      ),
    );
  }

  Future<void> _showPopupMenu(
    List<(IconData, String, VoidCallback, Color?)> items, {
    Rect? anchor,
    required bool leftAlign,
  }) async {
    if (!mounted || _popupOpen || items.isEmpty) return;
    final nav = Navigator.of(context);
    final owner = ModalRoute.of(context);
    if (owner == null || !owner.isCurrent) return;
    final route = _Rd03PopupRoute(
      items: items,
      anchor: anchor,
      leftAlign: leftAlign,
      pillBuilder: _popupPill,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    );
    _popupOpen = true;
    final int? selection;
    try {
      selection = await nav.push<int>(route);
      await route.completed;
    } finally {
      _popupOpen = false;
    }
    if (!mounted || !owner.isCurrent || selection == null) return;
    items[selection].$3();
  }

  void _openAttachmentMenu() {
    final chat = _chat;
    final trip = _trip;
    final items = <(IconData, String, VoidCallback, Color?)>[];
    items.add((
      Icons.image_outlined,
      L10n.rd03PhotoOption,
      () => _openPhotoPicker(chat),
      null,
    ));
    if (chat.isGroup) {
      if (trip != null && trip.hasPlan) {
        items.add((
          Icons.place_outlined,
          L10n.rd03TripPlaceOption,
          () => _openPlaceSheet(chat, trip: trip),
          null,
        ));
        items.add((
          Icons.bar_chart_outlined,
          L10n.rd03PollOption,
          () => _openPollFlow(chat),
          null,
        ));
      }
      items.add((
        Icons.auto_awesome,
        L10n.rd03AskBotOption,
        () {
          _addMention(L10n.rd03AssistantName);
        },
        null,
      ));
    } else {
      items.add((
        Icons.bookmark_border,
        L10n.rd03SavedPlaceOption,
        () => _openPlaceSheet(chat, trip: null),
        null,
      ));
    }
    unawaited(_showPopupMenu(items, leftAlign: true));
  }

  Future<void> _onMessageTap(Rd03Message message, BuildContext bubble) async {
    final box = bubble.findRenderObject();
    final overlay = Navigator.of(bubble).overlay?.context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize ||
        overlay is! RenderBox || !overlay.attached) {
      return;
    }
    final anchor = Rect.fromPoints(
      box.localToGlobal(Offset.zero, ancestor: overlay),
      box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
    );
    final liked = message.likes.contains(Rd03Data.me);
    final destructive = AppColors.error;
    final items = <(IconData, String, VoidCallback, Color?)>[
      (
        Icons.favorite_border,
        liked ? L10n.rd03Unlike : L10n.rd03Like,
        () => _toggleLike(message),
        null,
      ),
      (
        Icons.format_quote,
        L10n.rd03Reply,
        () {
          final index = _chat.messages.indexOf(message);
          if (index < 0) return;
          setState(() => _replyToIndex = index);
          _composerFocus.requestFocus();
        },
        null,
      ),
      (
        Icons.content_copy,
        L10n.rd03Copy,
        () async {
          await Clipboard.setData(
            ClipboardData(text: Rd03Data.preview(message)),
          );
          _toast(L10n.rd03CopiedToast);
        },
        null,
      ),
      if (!message.isBot)
        (
          message.isMe ? Icons.delete_outline : Icons.flag_outlined,
          message.isMe ? L10n.rd03Revoke : L10n.rd03Report,
          message.isMe
              ? () {
                  Rd03Data.revoke(message);
                  _refresh();
                  _toast(
                    L10n.rd03RevokedToast,
                    undo: () {
                      Rd03Data.restoreRevoked(message);
                      _refresh();
                    },
                  );
                }
              : () => _confirmReport(message),
          destructive,
        ),
    ];
    await _showPopupMenu(
      items,
      anchor: anchor,
      leftAlign: !message.isMe,
    );
  }

  Future<void> _confirmReport(Rd03Message message) async {
    final ok = await showAppDialog(
      context: context,

      title: L10n.rd03ReportTitle,

      message: L10n.rd03ReportBody(Rd03Data.senderName(message)),

      cancel: L10n.cancel,

      confirm: L10n.rd03Report,

      destructive: true,
    );

    if (ok != true || !mounted) return;

    Rd03Data.report(message);

    _refresh();

    _toast(L10n.rd03ReportedToast);
  }

  void _toggleLike(Rd03Message message) {
    Rd03Data.toggleLike(_chat, message);

    _refresh();
  }

  bool _blocked() => !_chat.isGroup && Rd03Data.isBlocked(_chat.name, _app);

  void _unblock() {
    Rd08Data.blocked.remove(_chat.name);

    _app.unblock(_chat.name);

    _refresh();

    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(L10n.rd03UnblockedToast(_chat.name))),
    );
  }

  static Widget _popupPill(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Color? color,
  }) {
    final tint = color ?? AppColors.textPrimary;
    return Material(
      color: AppColors.surface,
      elevation: AppElevation.dialog,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.s1,
              AppSpace.s1,
              AppSpace.s4 + AppSpace.s1 / 2,
              AppSpace.s1,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: AppSize.touchMin - AppSpace.s2,
                  height: AppSize.touchMin - AppSpace.s2,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: Icon(icon, color: tint)),
                ),
                const SizedBox(width: AppSpace.s2 + AppSpace.s1 / 2),
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.bodyMd.copyWith(
                      color: tint,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openCard(Rd03Message message) async {
    if (message.pollKey != null) {
      final poll = Rd03Data.sharedPolls[message.pollKey];
      if (poll == null) return;
      final state = Rd13State(
        members: const [L10n.rd03You, 'Minh Anh'],
        accounts: const {'Minh Anh': 'minhanh'},
      );
      await showAppSheet<void>(
        context: context,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.s4,
            AppSpace.s2,
            AppSpace.s4,
            AppSpace.s5,
          ),
          child: RdPollCard(
            poll: poll,
            state: state,
            compact: true,
            margin: EdgeInsets.zero,
            alreadyInPlan: false,
            onVote: (option) {
              if (poll.winner != null) return;
              if (poll.votes[0] == option) {
                poll.votes.remove(0);
              } else {
                poll.votes[0] = option;
              }
              _refresh();
            },
            onClose: () {
              final leaders = poll.leading;
              if (leaders.isEmpty) return;
              poll.winner = leaders.first;
              _refresh();
              Navigator.of(context).pop();
            },
            onPut: () => Navigator.of(context).pop(),
          ),
        ),
      );
      return;
    }
    if (message.postId != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              Rd09PostScreen(postId: message.postId!, onChanged: _refresh),
        ),
      );

      return;
    }

    if (message.sharedTripId != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Rd10SharedTripScreen(
            tripId: message.sharedTripId!,
            onChanged: _refresh,
          ),
        ),
      );

      return;
    }

    if (message.placeName != null) {
      final post = Rd09Data.posts
          .where((p) => p.place == message.placeName)
          .firstOrNull;

      if (post != null) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                Rd09PostScreen(postId: post.id, onChanged: _refresh),
          ),
        );
      }
    }
  }

  void _openPoll(Rd03Message message) {
    final poll = Rd03Data.sharedPolls[message.pollKey];

    if (poll == null) return;

    final state = Rd13State(
      members: const [L10n.rd03You, 'Minh Anh'],
      accounts: const {'Minh Anh': 'minhanh'},
    );

    state.polls.add(poll);

    showAppSheet<void>(
      context: context,

      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,

          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.s4,
                AppSpace.s2,
                AppSpace.s4,
                AppSpace.s5,
              ),

              child: RdPollCard(
                poll: poll,

                state: state,

                compact: true,

                margin: EdgeInsets.zero,

                alreadyInPlan: false,

                onVote: (option) {
                  if (poll.winner != null) return;

                  if (poll.votes[0] == option) {
                    poll.votes.remove(0);
                  } else {
                    poll.votes[0] = option;
                  }

                  _refresh();
                },

                onClose: () {
                  final leaders = poll.leading;

                  if (leaders.isEmpty) return;

                  poll.winner = leaders.first;

                  _refresh();

                  Navigator.of(context).pop();
                },

                onPut: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateHeader(String day) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpace.s4,
      AppSpace.s5 - AppSpace.s2,
      AppSpace.s4,
      AppSpace.s2,
    ),
    child: Center(
      child: Text(
        day,
        style: AppTypography.bodySm.copyWith(
          color: AppColors.textMuted,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );

  void _openBotAction(String action) {
    final trip = _trip;

    if (trip == null) return;
    final Widget? destination = switch (action) {
      'members' => Rd13Shell(trip: trip, onChanged: _refresh),
      'itinerary' => ItineraryScreen(trip: trip),
      'spend' => ItineraryScreen.spend(trip: trip),
      _ => null,
    };
    if (destination == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => destination),
    );
  }

  Widget _systemRow(Rd03Message message) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpace.s4,
      AppSpace.s1,
      AppSpace.s4,
      AppSpace.s3,
    ),

    child: Center(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s4,
          vertical: AppSpace.s2,
        ),

        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,

          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),

        child: Text(
          message.text ?? '',

          textAlign: TextAlign.center,

          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
        ),
      ),
    ),
  );

  Widget _quoteHeader(Rd03Message message, Color base) {
    final source = Rd03Data.findMessage(_chat, message.replyToId);
    if (source == null || source.isSystem || source.revoked) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s2 - AppSpace.s1),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 230),
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.s3 - AppSpace.s1,
            0,
            0,
            0,
          ),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: base)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                Rd03Data.senderName(source),
                style: AppTypography.bodySm.copyWith(
                  color: base,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                Rd03Data.preview(source),
                style: AppTypography.bodySm.copyWith(color: base),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _botLines(List<(String, String)> lines, Color base) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.s2),

    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        for (final (time, name) in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),

            child: Text(
              '$time  $name',

              style: AppTypography.bodySm.copyWith(color: base),
            ),
          ),
      ],
    ),
  );

  Widget _cardBody(Rd03Message message) {
    if (message.pollKey != null) {
      final trip = _trip;
      final poll = Rd03Data.sharedPolls[message.pollKey];
      if (poll == null) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.s4,
            vertical: AppSpace.s3,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Text(
            L10n.rd03PollDeleted,
            style: AppTypography.bodySm.copyWith(color: AppColors.textMuted),
          ),
        );
      }
      return SizedBox(
        width: 282,
        child: RdPollCard(
          poll: poll,
          state: trip != null && _chat.tripId != null
              ? Rd13Data.stateOf(trip.id)
              : Rd13State(
            members: const [L10n.rd03You, 'Minh Anh'],
            accounts: const {'Minh Anh': 'minhanh'},
          ),
          compact: true,
          margin: EdgeInsets.zero,
          alreadyInPlan: false,
          onVote: (option) {
            if (poll.winner != null) return;
            if (poll.votes[0] == option) {
              poll.votes.remove(0);
            } else {
              poll.votes[0] = option;
            }
            _refresh();
          },
          onClose: () {
            final leaders = poll.leading;
            if (leaders.isEmpty) return;
            poll.winner = leaders.first;
            _refresh();
          },
          onPut: () => _openPoll(message),
        ),
      );
    }
    if (message.photo != null) {
      return Semantics(
        button: true,

        label: L10n.rd03OpenPhoto,

        child: Material(
          color: AppColors.surfaceVariant,

          borderRadius: BorderRadius.circular(AppRadius.card),

          clipBehavior: Clip.antiAlias,

          child: InkWell(
            onTap: () => showDialog<void>(
              context: context,

              builder: (dialog) => Dialog(
                backgroundColor: AppColors.surface,

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    SizedBox(
                      width: 300,

                      height: 300,

                      child: PlacePhoto(name: message.photo!),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.s4,
                        AppSpace.s2,
                        AppSpace.s2,
                        AppSpace.s4,
                      ),

                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${Rd03Data.senderName(message)}, ${message.hour ?? ''} ${message.day ?? ''}',

                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),

                          if (message.isMe)
                            AppIconButton(
                              icon: Icons.delete_outline,

                              label: L10n.rd03RevokePhoto,

                              onPressed: () {
                                final nav = Navigator.of(dialog);

                                nav.pop();

                                Rd03Data.revoke(message);

                                _refresh();

                                _toast(
                                  L10n.rd03RevokedToast,
                                  undo: () {
                                    Rd03Data.restoreRevoked(message);

                                    _refresh();
                                  },
                                );
                              },
                            ),

                          AppIconButton(
                            icon: Icons.close,

                            label: L10n.close,

                            onPressed: () => Navigator.of(dialog).pop(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            child: SizedBox(
              width: 230,

              height: 230,

              child: PlacePhoto(name: message.photo!),
            ),
          ),
        ),
      );
    }

    String title;

    String subtitle;

    String? photo;

    final post = message.postId == null
        ? null
        : Rd09Data.posts.where((p) => p.id == message.postId).firstOrNull;

    final trip = message.sharedTripId == null
        ? null
        : Rd10Data.list[message.sharedTripId];

    if (post != null) {
      title = post.place;

      subtitle = '${L10n.rd03CheckinOf} ${post.author.name}';

      photo = post.photo;
    } else if (trip != null) {
      title = trip.title;

      subtitle = '${L10n.rd03TripOf} ${trip.author}';

      photo = trip.pics.isEmpty ? null : trip.pics.first;
    } else if (message.placeName != null) {
      title = message.placeName!;

      subtitle = message.placeSubtitle ?? L10n.rd03PlaceFallback;

      photo = Rd03PlaceCatalog.photoFor(message.placeName!);
    } else {
      title = '';

      subtitle = '';
    }

    final thumb = photo ?? Rd03PlaceCatalog.photoFor(title);
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      elevation: AppElevation.card,
      child: SizedBox(
        width: 246,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: message.ownPlace ? null : () => _openCard(message),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpace.s2),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    AppRadius.lg + AppSpace.s1 / 2,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 150,
                    child: thumb.isNotEmpty
                        ? PlacePhoto(name: thumb)
                        : ColoredBox(
                            color: AppColors.surfaceVariant,
                            child: Center(
                              child: Icon(
                                Icons.place_outlined,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.s4,
                  AppSpace.s1 / 2,
                  AppSpace.s4,
                  0,
                ),
                child: Text(
                  title,
                  style: AppTypography.bodyLg.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.s4,
                  0,
                  AppSpace.s4,
                  AppSpace.s3 + AppSpace.s1 / 2,
                ),
                child: Text(
                  subtitle,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _messageRow(Rd03Message message, int index, List<Rd03Message> list) {
    final me = message.isMe;
    final group = _chat.isGroup;
    bool same(Rd03Message? x) =>
        x != null &&
        !x.system &&
        x.author == message.author &&
        x.day == message.day;
    final first = !same(index > 0 ? list[index - 1] : null);
    final last = !same(index + 1 < list.length ? list[index + 1] : null);
    final showAvatar = group && !me && last;
    final likes = message.likes;
    final bubbleColor = me ? AppColors.primary : AppColors.surface;
    final bubbleText = me ? AppColors.onPrimary : AppColors.textPrimary;
    return Padding(
      padding: EdgeInsets.only(bottom: last ? AppSpace.s4 : AppSpace.s1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: me ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (showAvatar) ...[
            message.isBot
                ? Rd03Avatar.bot(size: 36)
                : Rd03Avatar(
                    name: message.author ?? '',
                    size: 36,
                    author: Rd03Data.people[message.author],
                    initials: Rd03Data.initialsOf(message.author ?? ''),
                    tone: Rd03Data.toneOf(message.author ?? ''),
                  ),
            const SizedBox(width: AppSpace.s2),
          ] else if (!me && group)
            const SizedBox(width: 36 + AppSpace.s2),
          Flexible(
            child: Column(
              crossAxisAlignment: me
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (first && !me && group)
                  Padding(
                    padding: const EdgeInsets.only(
                      left: AppSpace.s3 + 2,
                      bottom: 2,
                    ),
                    child: Text(
                      Rd03Data.senderName(message),
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (message.revoked)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 282),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.s4,
                        vertical: AppSpace.s3,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(AppRadius.card),
                      ),
                      child: Text(
                        L10n.rd03Revoked,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  )
                else if (message.isCard)
                  _cardBody(message)
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 282),
                    child: Material(
                      color: bubbleColor,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(22),
                        topRight: const Radius.circular(22),
                        bottomLeft: Radius.circular(!me && last ? 6 : 22),
                        bottomRight: Radius.circular(me && last ? 6 : 22),
                      ),
                      elevation: me ? 0 : AppElevation.card,
                      child: Builder(
                        builder: (bubble) => InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () => _onMessageTap(message, bubble),
                          child: Container(
                            decoration: _highlightIndex == index
                                ? BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.primary,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(22),
                                  )
                                : null,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.s4,
                              vertical: AppSpace.s3,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _quoteHeader(message, bubbleText),
                                RichText(
                                  textScaler: MediaQuery.textScalerOf(context),
                                  text: TextSpan(
                                    style: AppTypography.body.copyWith(
                                      color: bubbleText,
                                    ),
                                    children: _highlightBot(
                                      message.text ?? '',
                                      bubbleText,
                                    ),
                                  ),
                                ),
                                if (message.lines.isNotEmpty)
                                  _botLines(message.lines, bubbleText),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (message.goAction != null && message.goLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s2),
                    child: AppButton(
                      label: message.goLabel!,
                      variant: AppButtonVariant.tonal,
                      onPressed: () => _openBotAction(message.goAction!),
                    ),
                  ),
                if (likes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2, right: AppSpace.s2),
                    child: Semantics(
                      button: true,
                      selected: likes.contains(Rd03Data.me),
                      label: '${likes.length} ${L10n.rd03LikeCount}',
                      child: InkWell(
                        onTap: () => _toggleLike(message),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.s2,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(13),
                            boxShadow: AppShadows.card,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.favorite,
                                size: 15,
                                color: likes.contains(Rd03Data.me)
                                    ? AppColors.error
                                    : AppColors.textSecondary,
                              ),
                              if (likes.length > 1) ...[
                                const SizedBox(width: 3),
                                Text(
                                  '${likes.length}',
                                  style: AppTypography.captionSm.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<InlineSpan> _highlightBot(String text, Color base) {
    const tag = L10n.rd03BotTag;

    final parts = text.split(tag);

    if (parts.length == 1) return [TextSpan(text: text)];

    final spans = <InlineSpan>[];

    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isNotEmpty) spans.add(TextSpan(text: parts[i]));

      if (i < parts.length - 1) {
        spans.add(
          TextSpan(
            text: tag,

            style: TextStyle(color: base, fontWeight: FontWeight.w700),
          ),
        );
      }
    }

    return spans;
  }

  List<String> _mentionSuggestions() {
    if (_trip == null || _chat.waitingBot) return const [];

    final v = _input.text;

    final at = RegExp(r'(^|\s)@([^@]*)$').firstMatch(v);

    if (at == null) return const [];

    final q = Rd13Data.bare(at.group(2) ?? '');

    return Rd03Data.mentionNames(
      _chat,
      _app,
    ).where((n) => Rd13Data.bare(n).startsWith(q)).toList();
  }

  bool _showAskChips() {
    if (_trip == null || _chat.waitingBot) {
      return false;
    }

    final v = _input.text.trim();

    if (v == L10n.rd03BotTag) return true;

    if (v.isNotEmpty) return false;

    final last = _chat.messages.where((m) => !m.isSystem).lastOrNull;

    return last?.isBot ?? false;
  }

  void _addMention(String name) {
    if (!mounted) return;
    final v = _input.text;

    final replaced = RegExp(r'(^|\s)@[^@]*$').hasMatch(v)
        ? v.replaceFirst(RegExp(r'@[^@]*$'), '@$name ')
        : '${v.trimRight()} @$name '.trimLeft();

    _input.text = replaced;

    _input.selection = TextSelection.collapsed(offset: replaced.length);
    _composerFocus.requestFocus();

    _refresh();
  }

  Widget _chipRail() {
    final mentions = _mentionSuggestions();

    final ask = _showAskChips();

    if (mentions.isEmpty && !ask) return const SizedBox.shrink();

    return SizedBox(
      height: AppSize.touchMin + AppSpace.s2,

      child: ListView.separated(
        scrollDirection: Axis.horizontal,

        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),

        itemCount: ask ? Rd03Data.askPrompts.length : mentions.length,

        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),

        itemBuilder: (ctx, i) => AppChip(
          label: ask ? Rd03Data.askPrompts[i] : '@${mentions[i]}',

          selected: false,

          leading: ask ? const Icon(Icons.auto_awesome, size: 18) : null,

          onPressed: () {
            if (ask) {
              _send(override: '${L10n.rd03BotTag} ${Rd03Data.askPrompts[i]}');
            } else {
              _addMention(mentions[i]);
            }
          },
        ),
      ),
    );
  }

  Widget _replyBar() {
    final text = _replyText;
    if (text == null) return const SizedBox.shrink();
    final source = _chat.messages[_replyToIndex!];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s4,
        AppSpace.s1,
        AppSpace.s3,
        0,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpace.s3, 0, 0, 0),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: AppColors.primary,
              width: AppSpace.s1 * 0.75,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    L10n.rd03ReplyingTo(Rd03Data.senderName(source)),
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    Rd03Data.preview(source),
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            AppIconButton(
              icon: Icons.close,
              label: L10n.rd03ReplyCancel,
              onPressed: () {
                setState(() {
                  _replyToIndex = null;
                  _chat.replyToId = null;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _typingRow() => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpace.s4,
      vertical: AppSpace.s2,
    ),

    child: Row(
      children: [
        Rd03Avatar.bot(size: 36),

        const SizedBox(width: AppSpace.s2),

        Semantics(
          label: L10n.rd03BotTyping,

          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s4,
              vertical: AppSpace.s3,
            ),

            decoration: BoxDecoration(
              color: AppColors.surface,

              borderRadius: BorderRadius.circular(AppRadius.card),

              boxShadow: AppShadows.card,
            ),

            child: Row(
              mainAxisSize: MainAxisSize.min,

              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 6),

                  _Dot(delay: i * 200),
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _searchHeader() => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpace.s1,
      AppSpace.s4,
      AppSpace.s2,
      AppSpace.s2,
    ),

    child: Row(
      children: [
        AppIconButton(
          icon: Icons.arrow_back,

          label: L10n.rd03StopSearch,

          onPressed: () {
            _searchInput.clear();

            setState(() => _inSearch = false);
          },
        ),

        Expanded(
          child: Container(
            height: AppSize.touchMin,

            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),

            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,

              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),

            child: Row(
              children: [
                Icon(Icons.search, size: 20, color: AppColors.textMuted),

                const SizedBox(width: AppSpace.s2),

                Expanded(
                  child: TextField(
                    controller: _searchInput,

                    autofocus: true,

                    maxLength: 40,

                    onChanged: (_) => _refresh(),

                    decoration: InputDecoration(
                      hintText: L10n.rd03SearchInChat,

                      border: InputBorder.none,

                      counterText: '',

                      hintStyle: AppTypography.body.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),

                    style: AppTypography.body.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _inSearchBody() {
    if (_searchInput.text.trim().isEmpty) return const SizedBox.shrink();
    final hits = Rd03Data.searchInChat(_chat, _searchInput.text);

    if (hits.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.s5),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              AppMascot(size: 96, mood: MascotMood.oops),

              const SizedBox(height: AppSpace.s4),

              Text(
                L10n.rd03SearchEmptyTitle,

                style: AppTypography.titleMd.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: AppSpace.s2),

              Text(
                L10n.rd03SearchInChatEmptyHint,

                style: AppTypography.bodySm.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s4,
        AppSpace.s2,
        AppSpace.s4,
        AppSpace.s5,
      ),

      itemCount: hits.length,

      separatorBuilder: (_, _) => const SizedBox(height: AppSpace.s1),

      itemBuilder: (ctx, i) {
        final m = hits[i];

        return Material(
          color: AppColors.surface,

          borderRadius: BorderRadius.circular(AppRadius.card),

          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.card),

            onTap: () {
              final index = _chat.messages.indexOf(m);
              if (index < 0) return;
              _searchInput.clear();
              setState(() {
                _inSearch = false;
                _reveal(index);
              });
            },

            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.s4,
                vertical: AppSpace.s3,
              ),

              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSize.touchMin),

                child: Row(
                  children: [
                    m.isBot
                        ? Rd03Avatar.bot(size: 40)
                        : Rd03Avatar(
                            name: m.author ?? '',

                            size: 40,

                            author: Rd03Data.people[m.author],

                            initials: Rd03Data.initialsOf(m.author ?? ''),

                            tone: Rd03Data.toneOf(m.author ?? ''),
                          ),

                    const SizedBox(width: AppSpace.s3),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        mainAxisSize: MainAxisSize.min,

                        children: [
                          Text(
                            Rd03Data.senderName(m),

                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),

                            maxLines: 1,
                          ),

                          Text(
                            Rd03Data.searchText(m),

                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.textSecondary,
                            ),

                            maxLines: 2,

                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: AppSpace.s2),

                    Text(
                      m.day ?? '',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openInfoSheet() async {
    final chat = _chat;
    final trip = _trip;
    final name = chat.isGroup ? L10n.rd03GroupTitle(chat.name) : chat.name;
    final dateRange = trip == null ? '' : '${dm(trip.start)} – ${dm(trip.end)}';
    var muted = Rd03Data.isMuted(chat, _app);
    final remove = await showAppSheet<bool>(
      context: context,
      child: StatefulBuilder(
        builder: (sheetCtx, setSheet) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Rd13Style.sheetHeader(
              name,
              subtitle: chat.isGroup ? dateRange : '@${chat.username}',
              onClose: () => Navigator.of(sheetCtx).pop(),
            ),
            if (chat.isGroup) ...[
              if (trip != null && trip.hasPlan)
                _infoRow(
                  Icons.calendar_today_outlined,
                  L10n.rd03OpenItinerary,
                  '',
                  () {
                    Navigator.of(sheetCtx).pop();
                    _openBotAction('itinerary');
                  },
                ),
              _infoRow(
                Icons.group_outlined,
                L10n.rd03Members,
                L10n.rd03MemberDescription(chat.memberCount),
                () {
                  Navigator.of(sheetCtx).pop();
                  _openBotAction('members');
                },
              ),
            ] else
              _infoRow(Icons.person_outline, L10n.rd03ViewProfile, '', () {
                Navigator.of(sheetCtx).pop();
                Rd08Flow.open(
                  context: context,
                  name: chat.name,
                  onChanged: _refresh,
                );
              }),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.s4,
                0,
                AppSpace.s4,
                AppSpace.s3,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          L10n.rd03Muted,
                          style: AppTypography.body.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          L10n.rd03MuteHint,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: muted,
                    onChanged: (value) {
                      Rd03Data.setMuted(chat, value, _app);
                      setSheet(() => muted = value);
                      _refresh();
                    },
                  ),
                ],
              ),
            ),
            if (!chat.isGroup) ...[
              const Divider(height: 1),
              TextButton(
                onPressed: () {
                  Navigator.of(sheetCtx).pop(true);
                },
                child: Text(
                  L10n.rd03DeleteChat,
                  style: AppTypography.body.copyWith(color: AppColors.error),
                ),
              ),
              if (!Rd03Data.isBlocked(chat.name, _app))
                TextButton(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    _confirmBlock(chat.name);
                  },
                  child: Text(
                    L10n.rd03Block(chat.name),
                    style: AppTypography.body.copyWith(color: AppColors.error),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
    if (!mounted || remove != true || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final messenger = ScaffoldMessenger.maybeOf(context);
    final changed = widget.onChanged;
    Rd03Data.deleteChat(chat.key);
    changed?.call();
    Navigator.of(context).pop();
    messenger?.showSnackBar(
      SnackBar(
        content: const Text(L10n.rd03DeleteChatToast),
        action: SnackBarAction(
          label: L10n.undo,
          onPressed: () {
            if (Rd03Data.chats.containsKey(chat.key)) return;
            Rd03Data.restoreChat(chat);
            changed?.call();
          },
        ),
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String subtitle,
    VoidCallback onTap,
  ) => Material(
    color: AppColors.surface.withValues(alpha: 0),

    child: InkWell(
      onTap: onTap,

      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.touchMin),

        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.textSecondary),

            const SizedBox(width: AppSpace.s3),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                mainAxisSize: MainAxisSize.min,

                children: [
                  Text(
                    label,
                    style: AppTypography.body.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),

                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),

            if (subtitle.isEmpty)
              Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    ),
  );

  Future<void> _confirmBlock(String name) async {
    final shared = Rd08Data.togetherWith(name).any((t) => !t.past);

    final ok = await showAppDialog(
      context: context,

      title: L10n.rd08BlockTitle(name),

      message: L10n.rd08BlockBody(name, shared),

      cancel: L10n.cancel,

      confirm: L10n.rd08BlockShort,

      destructive: true,
    );

    if (ok != true || !mounted) return;

    Rd08Data.blocked.add(name);

    Rd08Data.setMuted(name, muted: true);

    Rd08Data.setFollowing(name, false);

    final app = _app;

    if (app.me.following.remove(name)) app.refresh();

    app.block(name);

    _refresh();

    _toast(L10n.rd08BlockToast(name));
  }

  void _openPlaceSheet(Rd03Chat chat, {Trip? trip}) {
    final spots = Rd03Data.spotsFor(chat, _app);
    showAppSheet<void>(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Rd13Style.sheetHeader(
            L10n.rd03ChoosePlace,
            onClose: () => Navigator.of(context).pop(),
          ),
          if (spots.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.s4,
                AppSpace.s2,
                AppSpace.s4,
                AppSpace.s5,
              ),
              child: Text(
                L10n.rd03NoSavedPlaces,
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.55,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.s4,
                  AppSpace.s2,
                  AppSpace.s4,
                  AppSpace.s5,
                ),
                itemCount: spots.length,
                itemBuilder: (ctx, i) {
                  final (name, subtitle, thumb) = spots[i];
                  return Material(
                    color: AppColors.surface.withValues(alpha: 0),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                        Rd03Data.sendPlace(
                          chat,
                          name,
                          subtitle: subtitle,
                          own: trip == null,
                        );
                        _refresh();
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => _toBottom(),
                        );
                      },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppSize.touchMin + AppSpace.s2,
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(AppSpace.s3),
                              child: SizedBox(
                                width: 56,
                                height: 56,
                                child: thumb.isNotEmpty
                                    ? PlacePhoto(name: thumb)
                                    : ColoredBox(
                                        color: AppColors.surfaceVariant,
                                      ),
                              ),
                            ),
                            const SizedBox(width: AppSpace.s3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    name,
                                    style: AppTypography.body.copyWith(
                                      color: AppColors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    subtitle,
                                    style: AppTypography.bodySm.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _openPollFlow(Rd03Chat chat) {
    final trip = _trip;
    if (trip == null) return;
    final state = Rd13Data.stateOf(trip.id);
    final existing = state.polls.toSet();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Rd13PollsTab(
          trip: trip,
          onChanged: () {
            if (!mounted) return;
            for (final poll in state.polls) {
              if (!existing.add(poll)) continue;
              Rd03Data.sendPoll(
                chat,
                poll,
                'poll${DateTime.now().microsecondsSinceEpoch}',
              );
              _refresh();
              WidgetsBinding.instance.addPostFrameCallback((_) => _toBottom());
            }
          },
        ),
      ),
    );
  }

  Widget _history(Rd03Chat chat) {
    const padding = EdgeInsets.fromLTRB(
      AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s3 + AppSpace.s1 / 2,
    );
    final count = chat.messages.length + (chat.waitingBot ? 1 : 0);
    Widget row(int index) {
      if (index == chat.messages.length) return _typingRow();
      final message = chat.messages[index];
      return Column(
        key: index == _highlightIndex ? _targetKey : ValueKey(message.id),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message.day != null &&
              (index == 0 || chat.messages[index - 1].day != message.day))
            _dateHeader(message.day!),
          if (message.isSystem)
            _systemRow(message)
          else
            _messageRow(message, index, chat.messages),
        ],
      );
    }

    if (_showSearchTarget) {
      return SingleChildScrollView(
        primary: false,
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: List.generate(count, row),
        ),
      );
    }
    return ListView.builder(
      controller: _scroll,
      reverse: true,
      padding: padding,
      itemCount: count,
      itemBuilder: (_, i) => row(count - 1 - i),
    );
  }

  void _openPhotoPicker(Rd03Chat chat) {
    showAppSheet<void>(
      context: context,

      child: Column(
        mainAxisSize: MainAxisSize.min,

        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          Rd13Style.sheetHeader(
            L10n.rd03ChoosePhoto,
            onClose: () => Navigator.of(context).pop(),
          ),

          SizedBox(
            height: 220,

            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.s4,
                AppSpace.s2,
                AppSpace.s4,
                AppSpace.s4,
              ),

              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,

                mainAxisSpacing: AppSpace.s2,

                crossAxisSpacing: AppSpace.s2,
              ),

              itemCount: Rd03Data.photoRoll.length,

              itemBuilder: (ctx, i) {
                final photo = Rd03Data.photoRoll[i];

                return Material(
                  clipBehavior: Clip.antiAlias,

                  borderRadius: BorderRadius.circular(AppRadius.md),

                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();

                      Rd03Data.sendPhoto(chat, photo);

                      _refresh();

                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => _toBottom(),
                      );
                    },

                    child: PlacePhoto(name: photo),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chat = _chat;

    final blocked = _blocked();

    final canSend = _input.text.trim().isNotEmpty && _input.text.length <= 500;

    final username = chat.username.isEmpty ? '' : '@${chat.username}';

    final subtitle = chat.isGroup
        ? '${chat.memberCount} ${L10n.rd03MemberCount}'
        : username;

    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        bottom: false,

        child: Column(
          children: [
            if (_inSearch)
              _searchHeader()
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.s1,
                  AppSpace.s4,
                  AppSpace.s1,
                  AppSpace.s2,
                ),

                child: Row(
                  children: [
                    AppIconButton(
                      icon: Icons.arrow_back,

                      label: L10n.rd03Back,

                      onPressed: () => Navigator.of(context).pop(),
                    ),

                    Expanded(
                      child: InkWell(
                        onTap: _openInfoSheet,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: AppSize.touchMin,
                          ),

                          child: Row(
                            children: [
                              Rd03Avatar(
                                name: chat.name,

                                size: 44,

                                photo: chat.avatarPhoto,

                                author: Rd03Data.people[chat.name],

                                initials: chat.avatarInitials,

                                tone: chat.avatarTone,
                              ),

                              const SizedBox(width: AppSpace.s3),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  mainAxisSize: MainAxisSize.min,

                                  children: [
                                    Text(
                                      chat.name,

                                      style: AppTypography.bodyLg.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),

                                      maxLines: 1,

                                      overflow: TextOverflow.ellipsis,
                                    ),

                                    if (subtitle.isNotEmpty)
                                      Text(
                                        subtitle,

                                        style: AppTypography.bodySm.copyWith(
                                          color: AppColors.textSecondary,
                                        ),

                                        maxLines: 1,

                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    AppIconButton(
                      icon: Icons.search,

                      label: L10n.rd03SearchInChat,

                      onPressed: () => setState(() => _inSearch = true),
                    ),

                    AppIconButton(
                      icon: Icons.info_outline,

                      label: L10n.rd03Info,

                      onPressed: _openInfoSheet,
                    ),
                  ],
                ),
              ),

            Expanded(
              child: _inSearch
                  ? _inSearchBody()
                  : chat.messages.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(AppSpace.s5),

                        child: Column(
                          mainAxisSize: MainAxisSize.min,

                          children: [
                            Rd03Avatar(
                              name: chat.name,

                              size: 96,

                              photo: chat.avatarPhoto,

                              author: Rd03Data.people[chat.name],

                              initials: chat.avatarInitials,

                              tone: chat.avatarTone,
                            ),

                            const SizedBox(height: AppSpace.s4),

                            Text(
                              chat.name,

                              style: AppTypography.titleMd.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            const SizedBox(height: AppSpace.s2),

                            Text(
                              L10n.rd03Greeting,

                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _history(chat),
            ),
            if (!_inSearch && blocked)
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.s4,
                  AppSpace.s3,
                  AppSpace.s4,
                  AppSpace.s4,
                ),

                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: AppShadows.card,
                ),

                child: SafeArea(
                  top: false,

                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${L10n.rd03Blocked} ${chat.name}',

                          style: AppTypography.body.copyWith(
                            color: AppColors.textSecondary,
                          ),

                          maxLines: 2,

                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      const SizedBox(width: AppSpace.s3),

                      AppButton(
                        label: L10n.rd03Unblock,
                        variant: AppButtonVariant.tonal,
                        onPressed: _unblock,
                      ),
                    ],
                  ),
                ),
              )
            else if (!_inSearch)
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.s1 * 1.5,
                  AppSpace.s1 * 1.5,
                  AppSpace.s3,
                  AppSpace.s4 + AppSpace.s1,
                ),
                color: AppColors.background,
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _chipRail(),
                      _replyBar(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: AppSize.touchMin,
                            height: AppSize.touchMin,
                            child: IconButton(
                              onPressed: _openAttachmentMenu,
                              tooltip: L10n.rd03Clip,
                              icon: Icon(
                                Icons.attach_file,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpace.s1 * 1.5),
                          Expanded(
                            child: Container(
                              constraints: const BoxConstraints(
                                minHeight: AppSize.touchMin + AppSpace.s1 / 2,
                              ),
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.s4 + AppSpace.s1 / 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill + 1,
                                ),
                                boxShadow: AppShadows.card,
                              ),
                              child: TextField(
                                controller: _input,
                                focusNode: _composerFocus,
                                maxLength: 500,
                                minLines: 1,
                                maxLines: 4,
                                textInputAction: TextInputAction.send,
                                onSubmitted: (_) => _send(),
                                decoration: InputDecoration(
                                  hintText: L10n.rd03InputHint,
                                  border: InputBorder.none,
                                  counterText: '',
                                  hintStyle: AppTypography.body.copyWith(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                style: AppTypography.body.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                                onChanged: (_) => _refresh(),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpace.s1 * 1.5),
                          SizedBox(
                            width: AppSize.touchMin + AppSpace.s1 / 2,
                            height: AppSize.touchMin + AppSpace.s1 / 2,
                            child: Material(
                              color: canSend
                                  ? AppColors.primary
                                  : AppColors.surfaceVariant,
                              shape: const CircleBorder(),
                              clipBehavior: Clip.antiAlias,
                              child: IconButton(
                                onPressed: canSend ? _send : null,
                                tooltip: L10n.rd03Send,
                                icon: Icon(
                                  Icons.send,
                                  color: canSend
                                      ? AppColors.onPrimary
                                      : AppColors.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Rd03PopupRoute extends PopupRoute<int> {
  _Rd03PopupRoute({
    required this.items,
    required this.anchor,
    required this.leftAlign,
    required this.pillBuilder,
    required this.barrierLabel,
  }) : super(requestFocus: false);

  final List<(IconData, String, VoidCallback, Color?)> items;
  final Rect? anchor;
  final bool leftAlign;
  final Widget Function(IconData, String, VoidCallback, {Color? color})
      pillBuilder;
  bool _chosen = false;

  @override
  bool get barrierDismissible => true;

  @override
  Color get barrierColor => AppOverlay.bar;

  @override
  final String barrierLabel;

  @override
  Duration get transitionDuration => Duration.zero;

  void _select(int index) {
    if (_chosen || !isCurrent) return;
    _chosen = true;
    navigator?.pop<int>(index);
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final media = MediaQuery.of(context);
    return CustomSingleChildLayout(
      delegate: _MenuPosition(
        anchor: anchor,
        leftAlign: leftAlign,
        top: media.padding.top + AppSize.touchMin + AppSpace.s5,
        bottom: media.viewInsets.bottom + media.padding.bottom +
            AppSize.touchMin + AppSpace.s6 + AppSpace.s2,
      ),
      child: SingleChildScrollView(
        primary: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              leftAlign ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          spacing: AppSpace.s2,
          children: [
            for (var i = 0; i < items.length; i++)
              pillBuilder(
                items[i].$1,
                items[i].$2,
                () => _select(i),
                color: items[i].$4,
              ),
          ],
        ),
      ),
    );
  }
}

class _MenuPosition extends SingleChildLayoutDelegate {
  const _MenuPosition({
    required this.anchor,
    required this.leftAlign,
    required this.top,
    required this.bottom,
  });

  final Rect? anchor;
  final bool leftAlign;
  final double top;
  final double bottom;

  double get _edge => anchor == null ? AppSpace.s3 : AppSpace.s4;

  double _limit(Size size) =>
      (size.height - bottom).clamp(0.0, size.height).toDouble();

  double _start(Size size) => top.clamp(0.0,
      (_limit(size) - AppSize.touchMin).clamp(0.0, size.height)).toDouble();

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final size = constraints.biggest;
    return BoxConstraints(
      maxWidth: (size.width - 2 * _edge).clamp(0.0, size.width).toDouble(),
      maxHeight: _limit(size) - _start(size),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final rect = anchor;
    final x = leftAlign ? _edge : size.width - _edge - childSize.width;
    final minY = _start(size);
    final maxY = (_limit(size) - childSize.height)
        .clamp(minY, size.height).toDouble();
    if (rect == null) return Offset(x, maxY);
    final below = _limit(size) - rect.bottom;
    final above = rect.top - minY;
    final y = below >= childSize.height || below >= above
        ? rect.bottom
        : rect.top - childSize.height;
    return Offset(x, y.clamp(minY, maxY).toDouble());
  }

  @override
  bool shouldRelayout(_MenuPosition oldDelegate) =>
      anchor != oldDelegate.anchor || leftAlign != oldDelegate.leftAlign ||
      top != oldDelegate.top || bottom != oldDelegate.bottom;
}

class _Dot extends StatefulWidget {
  const _Dot({required this.delay});

  final int delay;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,

    duration: const Duration(milliseconds: 600),
  );
  Timer? _startTimer;

  @override
  void initState() {
    super.initState();

    _startTimer = Timer(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,

    builder: (_, _) => Opacity(
      opacity: 0.3 + _controller.value * 0.7,

      child: Container(
        width: 7,

        height: 7,

        decoration: BoxDecoration(
          color: AppColors.primary,

          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    ),
  );
}

abstract final class Rd03Flow {
  static Future<void> openList(BuildContext context) => Navigator.of(
    context,
  ).push<void>(MaterialPageRoute<void>(builder: (_) => const Rd03ListScreen()));

  static Future<void> openChat(
    BuildContext context, {

    required String name,

    VoidCallback? onChanged,
  }) {
    final app = AppScope.read(context);

    final chat = Rd03Data.openDirect(name, app);

    Rd03Data.markRead(chat);

    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd03ChatScreen(chatKey: chat.key, onChanged: onChanged),
      ),
    );
  }

  static Future<void> openGroup(
    BuildContext context, {

    required Trip trip,

    VoidCallback? onChanged,
  }) {
    final app = AppScope.read(context);

    final chat = Rd03Data.openGroup(trip, app);

    Rd03Data.markRead(chat);

    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd03ChatScreen(chatKey: chat.key, onChanged: onChanged),
      ),
    );
  }

  static Future<void> openKey(
    BuildContext context, {

    required String key,

    int? messageIndex,

    VoidCallback? onChanged,
  }) {
    final app = AppScope.read(context);

    final chat =
        Rd03Data.chats[key] ??
        Rd03Data.openDirect(key.replaceFirst('d:', ''), app);

    Rd03Data.markRead(chat);

    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd03ChatScreen(
          chatKey: chat.key,

          highlightIndex: messageIndex,

          onChanged: onChanged,
        ),
      ),
    );
  }
}
