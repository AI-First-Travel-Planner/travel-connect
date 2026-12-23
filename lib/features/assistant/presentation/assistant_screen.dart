import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../profile/presentation/widgets/me_avatar.dart';
import '../data/assistant_data.dart';

/// Trợ lý La Cà (RD-28): hội thoại minh hoạ cục bộ, gửi ảnh mẫu, đồng ý đề
/// xuất sửa lịch trên đúng chuyến và danh sách các cuộc trò chuyện trong phiên.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key, this.trip, this.tripName, this.tripCode, this.onViewPlan});

  /// Chuyến đang nói tới; có thì đề xuất sửa lịch áp dụng lên chính chuyến này.
  final Trip? trip;
  final String? tripName;
  final String? tripCode;
  final VoidCallback? onViewPlan;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  late AssistantChat _chat;
  bool _ready = false;
  int _left = AssistantData.maxTurns;
  bool _waiting = false;
  bool _remember = false;
  final _notes = <String>[];
  int? _picIndex;
  Timer? _timer;

  AppState get _state => AppScope.read(context);

  Trip? get _planTrip {
    final id = _chat.tripId;
    if (id == null) return null;
    for (final t in _state.trips) {
      if (t.id == id) return t;
    }
    return widget.trip?.id == id ? widget.trip : null;
  }

  String? get _tripTitle => _planTrip?.title ?? (_chat.tripId != null ? _chat.tripTitle : (widget.trip == null ? widget.tripName : null));

  bool get _hasTrip => _chat.tripId != null || (widget.trip == null && widget.tripName != null);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    _chat = _state.chatFor(widget.trip?.id);
    if (_chat.tripTitle.isEmpty && widget.trip != null) _chat.tripTitle = widget.trip!.title;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(_scroll.position.maxScrollExtent, duration: AppMotion.base, curve: AppMotion.easeStandard);
    });
  }

  void _send([String? preset]) {
    final text = (preset ?? _input.text).trim();
    final pic = _picIndex;
    if ((text.isEmpty && pic == null) || _waiting || _left <= 0) return;
    setState(() {
      if (preset == null) _input.clear();
      _chat.messages.add(AssistantMessage.me(me: text, pic: pic == null ? null : AssistantData.photoPicks[pic].$1));
      _picIndex = null;
      _waiting = true;
    });
    _scrollToEnd();
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      final reply = pic != null
          ? AssistantData.photoReply(pic)
          : AssistantData.reply(text, trip: _tripTitle, plan: _planTrip);
      var say = reply.say;
      String? note = reply.note;
      if (note != null && _remember) {
        if (!_notes.contains(note)) _notes.add(note);
        say = L10n.askRememberOn;
        note = null;
      }
      setState(() {
        _chat.messages.add(AssistantMessage.la(
          say: say,
          ask: reply.ask,
          cards: reply.cards,
          proposal: reply.proposal,
          note: note,
          go: reply.go,
          cost: reply.cost,
          edit: reply.edit,
        ));
        _waiting = false;
        _left -= 1;
      });
      _scrollToEnd();
      _state.notifyChats();
    });
  }

  void _rememberNote(String note) {
    setState(() {
      _remember = true;
      if (!_notes.contains(note)) _notes.add(note);
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${L10n.askRememberToast}: $note')));
  }

  void _decide(AssistantMessage m, bool agree) {
    if (m.state != ProposalState.pending) return;
    if (!agree) {
      setState(() => m.state = ProposalState.no);
      return;
    }
    final edit = m.edit;
    final trip = _planTrip;
    if (edit != null && trip != null && !_state.applyPlanEdit(trip.id, edit)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(L10n.askApplyStale)));
      return;
    }
    setState(() => m.state = ProposalState.ok);
    _state.notifyChats();
  }

  void _viewPlan(AssistantMessage m) {
    final trip = _planTrip;
    if (trip == null) {
      widget.onViewPlan?.call();
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItineraryScreen(trip: trip)));
  }

  void _plan(String text) {
    final match = RegExp(r'^(.+?)\s+(\d+) ngày$').firstMatch(text.trim());
    final name = match?.group(1) ?? text;
    final days = match?.group(2) ?? '3';
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${L10n.askPlan}: $name · $days ngày')));
  }

  void _go(String? label) {
    final trip = _planTrip;
    if (trip != null && label == L10n.askTripCost) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItineraryScreen(trip: trip)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(label ?? L10n.askCost)));
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(4, top + 8, 8, 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.primaryContainer, AppColors.background],
                stops: const [0, 0.75],
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: L10n.askBack,
                  icon: const Icon(Icons.arrow_back),
                ),
                Expanded(child: _who()),
                IconButton(
                  onPressed: _openHistory,
                  tooltip: L10n.askHistory,
                  icon: const Icon(Icons.forum_outlined),
                ),
              ],
            ),
          ),
          Expanded(child: _chat.messages.isEmpty ? _empty() : _log()),
          if (_left > 0) _composer() else _outOfTurns(),
        ],
      ),
    );
  }

  Widget _who() {
    return InkWell(
      onTap: _openSettings,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: AppColors.primaryContainer, shape: BoxShape.circle),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: AppMascot(size: 32),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: Text(L10n.askTitle, style: AppTypography.titleSm, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      Icon(Icons.keyboard_arrow_down, size: 14, color: AppColors.textPrimary),
                    ],
                  ),
                  Text(
                    _left > 0 ? L10n.askLeft(_left) : L10n.askOut,
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty() {
    final starts = _hasTrip ? AssistantData.startsTrip : AssistantData.startsHome;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        children: [
          const SizedBox(height: 24),
          SizedBox(height: 220, child: AppMascot(size: 190)),
          const SizedBox(height: 10),
          Text(
            _hasTrip ? L10n.askHiTripFor(_tripTitle ?? '') : L10n.askHiHome,
            textAlign: TextAlign.center,
            style: AppTypography.headlineSm,
          ),
          const SizedBox(height: 24),
          for (final (label, photo) in starts) ...[
            _StartButton(
              label: label,
              icon: photo ? Icons.image_outlined : Icons.explore_outlined,
              onTap: photo ? _openPhotoSheet : () => _send(label),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _log() {
    final messages = _chat.messages;
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      itemCount: messages.length + (_waiting ? 1 : 0),
      itemBuilder: (_, i) {
        if (_waiting && i == messages.length) return _Typing(trip: _hasTrip);
        final m = messages[i];
        final last = i == messages.length - 1;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: m.isMe
              ? _MeBubble(m)
              : _LaBubble(
                  message: m,
                  last: last && !_waiting,
                  onAsk: _send,
                  onPlan: _plan,
                  onRemember: _rememberNote,
                  onGo: _go,
                  onDecide: (agree) => _decide(m, agree),
                  onView: () => _viewPlan(m),
                ),
        );
      },
    );
  }

  Widget _composer() {
    final pic = _picIndex;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pic != null)
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 10),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: PlaceImage(name: AssistantData.photoPicks[pic].$1, width: 84, height: 84),
                  ),
                  Positioned(
                    right: -10,
                    top: -10,
                    child: IconButton(
                      onPressed: () => setState(() => _picIndex = null),
                      tooltip: L10n.askDropPic,
                      visualDensity: VisualDensity.compact,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.textPrimary,
                        foregroundColor: AppColors.onPrimary,
                        minimumSize: const Size(32, 32),
                        padding: EdgeInsets.zero,
                      ),
                      icon: const Icon(Icons.close, size: 16),
                    ),
                  ),
                ],
              ),
            ),
          DecoratedBox(
            key: const ValueKey('askComposer'),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(30),
              boxShadow: AppShadows.card,
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _waiting ? null : _openPhotoSheet,
                    tooltip: L10n.askPic,
                    color: AppColors.primary,
                    constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
                    icon: const Icon(Icons.image_outlined),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: pic != null ? L10n.askHintPic : (_hasTrip ? L10n.askHintTrip : L10n.askHint),
                        hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _input,
                    builder: (_, value, _) {
                      final on = (value.text.trim().isNotEmpty || _picIndex != null) && !_waiting;
                      return IconButton.filled(
                        onPressed: on ? () => _send() : null,
                        tooltip: L10n.askSend,
                        style: IconButton.styleFrom(
                          backgroundColor: on ? AppColors.primary : AppColors.surfaceVariant,
                          foregroundColor: on ? AppColors.onPrimary : AppColors.textMuted,
                          minimumSize: const Size(AppSize.touchMin, AppSize.touchMin),
                        ),
                        icon: const Icon(Icons.send, size: 21),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _outOfTurns() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          SizedBox(width: 72, height: 72, child: AppMascot(size: 64, mood: MascotMood.sleep)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(L10n.askOutTitle, style: AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                Text(L10n.askOutBody, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openSettings() {
    showAppSheet<void>(
      context: context,
      child: StatefulBuilder(
        builder: (ctx, setSheet) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(L10n.askSettings, style: AppTypography.titleMd)),
                  IconButton(onPressed: () => Navigator.pop(ctx), tooltip: L10n.close, icon: const Icon(Icons.close)),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('$_left', style: AppTypography.display),
                        const SizedBox(width: 8),
                        Expanded(child: Text(L10n.askLeftOf(_left, AssistantData.maxTurns), style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _left / AssistantData.maxTurns,
                        minHeight: 8,
                        backgroundColor: AppColors.surfaceVariant,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _remember,
                      title: Text(L10n.askRememberTitle, style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
                      subtitle: Text(L10n.askRememberBody, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                      onChanged: (v) => setSheet(() => setState(() {
                            _remember = v;
                            if (!v) _notes.clear();
                          })),
                    ),
                    if (_remember)
                      if (_notes.isEmpty)
                        Text(L10n.askRememberEmpty, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary))
                      else
                        for (final n in _notes)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.only(left: 16),
                            constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Expanded(child: Text(n, style: AppTypography.body.copyWith(color: AppColors.textPrimary))),
                                IconButton(
                                  onPressed: () => setSheet(() => setState(() => _notes.remove(n))),
                                  tooltip: L10n.askForget(n),
                                  icon: const Icon(Icons.close),
                                ),
                              ],
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openHistory() {
    final state = _state;
    showAppSheet<void>(
      context: context,
      child: StatefulBuilder(
        builder: (ctx, setSheet) {
          final list = state.chats.where((c) => !c.isEmpty).toList().reversed.toList();
          return Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(L10n.askHistory, style: AppTypography.titleMd)),
                    IconButton(onPressed: () => Navigator.pop(ctx), tooltip: L10n.close, icon: const Icon(Icons.close)),
                  ],
                ),
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpace.s4),
                    child: Text(L10n.askHistoryEmpty, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 380),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final c in list)
                          Row(
                            key: ValueKey('chatRow${state.chats.indexOf(c)}'),
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    setState(() => _chat = c);
                                  },
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(minHeight: 72),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(color: AppColors.primaryContainer, shape: BoxShape.circle),
                                          child: Icon(
                                            c.tripId == null ? Icons.chat_bubble_outline : Icons.luggage_outlined,
                                            size: 20,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                                              Text(
                                                c.tripId == null ? L10n.askGeneral : '${L10n.askChatTrip} ${_titleOf(c)}',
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
                              ),
                              IconButton(
                                key: ValueKey('chatDelete${state.chats.indexOf(c)}'),
                                onPressed: () {
                                  state.chats.remove(c);
                                  if (identical(_chat, c)) _chat = state.chatFor(c.tripId);
                                  setSheet(() {});
                                  setState(() {});
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.askDeletedChat)));
                                },
                                tooltip: L10n.askDeleteChat,
                                icon: const Icon(Icons.delete_outline),
                                color: AppColors.textMuted,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    label: L10n.askNewChat,
                    icon: Icons.edit_outlined,
                    block: true,
                    onPressed: () {
                      Navigator.pop(ctx);
                      setState(() => _chat = state.newChat(_chat.tripId, tripTitle: _chat.tripTitle));
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _titleOf(AssistantChat c) {
    for (final t in _state.trips) {
      if (t.id == c.tripId) return t.title;
    }
    return c.tripTitle;
  }

  Future<void> _openPhotoSheet() async {
    if (_waiting) return;
    final picked = await showAppSheet<int>(
      context: context,
      child: Builder(
        builder: (ctx) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(L10n.askPicTitle, style: AppTypography.titleMd)),
                  IconButton(onPressed: () => Navigator.pop(ctx), tooltip: L10n.close, icon: const Icon(Icons.close)),
                ],
              ),
              Text(L10n.askPhotoHint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  _CameraTile(onTap: () => Navigator.pop(ctx, -1)),
                  for (var i = 0; i < AssistantData.photoPicks.length; i++)
                    InkWell(
                      key: ValueKey('photoPick$i'),
                      onTap: () => Navigator.pop(ctx, i),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: PlaceImage(name: AssistantData.photoPicks[i].$1),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    if (picked < 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.askCameraMock)));
      return;
    }
    setState(() => _picIndex = picked);
  }
}

class _CameraTile extends StatelessWidget {
  const _CameraTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: L10n.askCamera,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.photo_camera_outlined, color: AppColors.primary, size: 28),
              const SizedBox(height: 6),
              Text(L10n.askCamera, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartButton extends StatelessWidget {
  const _StartButton({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppShadows.card,
        ),
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 58),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Icon(icon, size: 22, color: AppColors.primary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.body.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MeBubble extends StatelessWidget {
  const _MeBubble(this.message);

  final AssistantMessage message;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final width = MediaQuery.sizeOf(context).width;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width * 0.68),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (message.pic != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: PlaceImage(name: message.pic!, width: 170, height: 116),
                  ),
                if ((message.me ?? '').isNotEmpty)
                  Container(
                    margin: message.pic == null ? EdgeInsets.zero : const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(22),
                        topRight: Radius.circular(22),
                        bottomLeft: Radius.circular(22),
                        bottomRight: Radius.circular(6),
                      ),
                    ),
                    child: Text(
                      message.me!,
                      style: AppTypography.body.copyWith(color: AppColors.onPrimary),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        MeAvatar(name: state.me.name, photo: state.me.photo, size: 28, showCamera: false),
      ],
    );
  }
}

class _LaBubble extends StatelessWidget {
  const _LaBubble({
    required this.message,
    required this.last,
    required this.onAsk,
    required this.onPlan,
    required this.onRemember,
    required this.onGo,
    required this.onDecide,
    required this.onView,
  });

  final AssistantMessage message;
  final bool last;
  final ValueChanged<String> onAsk;
  final ValueChanged<String> onPlan;
  final ValueChanged<String> onRemember;
  final ValueChanged<String?> onGo;
  final ValueChanged<bool> onDecide;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.88),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(22),
                topRight: Radius.circular(22),
                bottomLeft: Radius.circular(6),
                bottomRight: Radius.circular(22),
              ),
              boxShadow: AppShadows.card,
            ),
            child: Text(message.say!, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
          ),
          if (message.hasProposal) ...[
            const SizedBox(height: 12),
            _ProposalCard(message: message, onDecide: onDecide, onView: onView),
          ],
          if (message.cards.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 268,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: message.cards.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, i) {
                  final (name, photo, why) = message.cards[i];
                  return _PlaceCard(name: name, photo: photo, why: why, onPlan: () => onPlan('$name 3 ngày'));
                },
              ),
            ),
          ],
          if (message.go != null) ...[
            const SizedBox(height: 12),
            AppButton(
              label: message.go!,
              variant: AppButtonVariant.tonal,
              onPressed: () => onGo(message.go),
            ),
          ],
          if (message.note != null && last) ...[
            const SizedBox(height: 12),
            AppButton(
              label: L10n.askRemember,
              icon: Icons.psychology_outlined,
              variant: AppButtonVariant.tonal,
              onPressed: () => onRemember(message.note!),
            ),
          ],
          if (message.ask.isNotEmpty && last) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (label, _) in message.ask)
                  OutlinedButton(
                    onPressed: () => onAsk(label),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, AppSize.touchMin),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      side: BorderSide(color: AppColors.primary, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      foregroundColor: AppColors.primary,
                      textStyle: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600),
                    ),
                    child: Text(label),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.name, required this.photo, required this.why, required this.onPlan});

  final String name;
  final String photo;
  final String why;
  final VoidCallback onPlan;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 212,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: PlaceImage(name: photo, width: double.infinity, height: 132),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(name, style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 2, 8, 10),
              child: Text(why, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: onPlan,
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: Text(L10n.askPlan, maxLines: 1, overflow: TextOverflow.ellipsis),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.primaryContainer,
                foregroundColor: AppColors.onPrimaryContainer,
                minimumSize: const Size.fromHeight(AppSize.touchMin),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                textStyle: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProposalCard extends StatelessWidget {
  const _ProposalCard({required this.message, required this.onDecide, required this.onView});

  final AssistantMessage message;
  final ValueChanged<bool> onDecide;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final state = message.state;
    final title = switch (state) {
      ProposalState.ok => L10n.askChanged,
      ProposalState.no => L10n.askKeep,
      ProposalState.pending => L10n.askSuggest,
    };
    final border = switch (state) {
      ProposalState.ok => Border.all(color: AppColors.primary, width: 2),
      ProposalState.no => Border.all(color: AppColors.border, width: 2),
      ProposalState.pending => null,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: state == ProposalState.no ? AppOverlay.transparent : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: border,
        boxShadow: state == ProposalState.no ? null : AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (state == ProposalState.ok) ...[
                Icon(Icons.check_circle, size: 22, color: AppColors.primary),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.bodyLg.copyWith(
                    fontWeight: state == ProposalState.no ? FontWeight.w500 : FontWeight.w700,
                    color: state == ProposalState.no ? AppColors.textSecondary : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          if (state != ProposalState.no) ...[
            const SizedBox(height: 8),
            for (final (name, before, after) in message.proposal)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        if (before != null) ...[
                          Text(before, style: AppTypography.body.copyWith(color: AppColors.textMuted, decoration: TextDecoration.lineThrough)),
                          Icon(Icons.arrow_forward, size: 14, color: AppColors.textMuted),
                        ],
                        Text(after, style: AppTypography.body.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      ],
                    ),
                  ],
                ),
              ),
            if (message.cost != null)
              Text(
                message.cost == 0 ? '${L10n.askNoExtra} ${L10n.askEstimate}' : '${message.cost! < 0 ? 'Bớt' : 'Thêm'} ${money(message.cost!.abs())}, ${L10n.askEstimate}',
                style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
              )
            else
              Text(L10n.askTravelUnknown, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          ],
          if (state == ProposalState.pending)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: L10n.askHold,
                      variant: AppButtonVariant.tonal,
                      onPressed: () => onDecide(false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppButton(
                      label: L10n.askAgree,
                      onPressed: () => onDecide(true),
                    ),
                  ),
                ],
              ),
            )
          else if (state == ProposalState.ok)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: L10n.askViewPlan,
                  variant: AppButtonVariant.tonal,
                  onPressed: onView,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Typing extends StatelessWidget {
  const _Typing({required this.trip});

  final bool trip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          SizedBox(width: 64, height: 64, child: AppMascot(size: 56, mood: MascotMood.think)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              trip ? L10n.askThinkingTrip : L10n.askThinking,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
