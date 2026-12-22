import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../data/assistant_data.dart';

/// Trợ lý La Cà (RD-28): khung trò chuyện với câu trả lời minh hoạ cục bộ.
/// Không gọi mạng, không sửa lịch trình thật; chat chỉnh sửa là Giai đoạn 2.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key, this.tripName, this.tripCode});

  final String? tripName;
  final String? tripCode;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <AssistantMessage>[];
  int _left = AssistantData.maxTurns;
  bool _waiting = false;
  bool _remember = false;
  final _notes = <String>[];
  Timer? _timer;

  bool get _hasTrip => widget.tripName != null;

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
    if (text.isEmpty || _waiting || _left <= 0) return;
    setState(() {
      _input.clear();
      _messages.add(AssistantMessage.me(me: text));
      _waiting = true;
    });
    _scrollToEnd();
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      final reply = AssistantData.reply(text, trip: _hasTrip ? widget.tripName : null);
      setState(() {
        _messages.add(AssistantMessage.la(
          say: reply.say,
          ask: reply.ask,
          cards: reply.cards,
          note: reply.note,
          go: reply.go,
        ));
        _waiting = false;
        _left -= 1;
      });
      _scrollToEnd();
    });
  }

  void _sendPhoto() {
    if (_waiting || _left <= 0) return;
    final pick = AssistantData.photoPicks[_messages.length % AssistantData.photoPicks.length];
    setState(() {
      _messages.add(AssistantMessage.me(me: '', pic: pick.$1));
      _waiting = true;
    });
    _scrollToEnd();
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      final reply = AssistantData.photoReply(AssistantData.photoPicks.indexOf(pick));
      setState(() {
        _messages.add(AssistantMessage.la(say: reply.say, ask: reply.ask, cards: reply.cards));
        _waiting = false;
        _left -= 1;
      });
      _scrollToEnd();
    });
  }

  void _rememberNote(String note) {
    setState(() {
      _remember = true;
      if (!_notes.contains(note)) _notes.add(note);
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${L10n.askRememberToast}: $note')));
  }

  void _plan(String text) {
    final days = RegExp(r'(\d+) ngày').firstMatch(text)?.group(1);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${L10n.homePlan}: $text${days == null ? '' : ' · $days ngày'}'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: L10n.askBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: InkWell(
          onTap: _openSettings,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: 36, height: 36, child: AppMascot(size: 30)),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(L10n.askTitle, style: AppTypography.titleMd),
                      Text(
                        _left > 0 ? L10n.askLeft(_left) : L10n.askOut,
                        style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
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
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _messages.isEmpty ? _empty() : _log(),
            ),
            if (_left > 0) _composer() else _outOfTurns(),
          ],
        ),
      ),
    );
  }

  Widget _empty() {
    final starts = _hasTrip ? AssistantData.startsTrip : AssistantData.startsHome;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 140, child: AppMascot(size: 120)),
          Text(
            _hasTrip ? L10n.askHiTripFor(widget.tripName!) : L10n.askHiHome,
            style: AppTypography.headlineSm,
          ),
          const SizedBox(height: 12),
          for (final (label, photo) in starts) ...[
            _StartButton(
              label: label,
              icon: photo ? Icons.image_outlined : Icons.chat_bubble_outline,
              onTap: photo ? _sendPhoto : () => _send(label),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _log() {
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: _messages.length + (_waiting ? 1 : 0),
      itemBuilder: (_, i) {
        if (_waiting && i == _messages.length) return const _Typing();
        final m = _messages[i];
        final last = i == _messages.length - 1;
        return m.isMe ? _MeBubble(m) : _LaBubble(message: m, last: last && !_waiting, onAsk: _send, onPlan: _plan, onRemember: _rememberNote, onGo: _go);
      },
    );
  }

  void _go(String? label) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(label ?? L10n.askCost)));
  }

  Widget _composer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: _waiting ? null : _sendPhoto,
            tooltip: L10n.askPic,
            constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
            icon: const Icon(Icons.image_outlined),
          ),
          Expanded(
            child: TextField(
              controller: _input,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(
                hintText: _hasTrip ? L10n.askHintTrip : L10n.askHint,
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppMetrics.pill),
                  borderSide: BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _input,
            builder: (_, value, _) => IconButton.filled(
              onPressed: value.text.trim().isEmpty || _waiting ? null : () => _send(),
              tooltip: L10n.askSend,
              constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
              icon: const Icon(Icons.send),
            ),
          ),
        ],
      ),
    );
  }

  Widget _outOfTurns() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          SizedBox(width: 56, height: 56, child: AppMascot(size: 44, mood: MascotMood.sleep)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(L10n.askOutTitle, style: AppTypography.titleMd),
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
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(L10n.askTitle, style: AppTypography.titleMd)),
                  IconButton(onPressed: () => Navigator.pop(ctx), tooltip: L10n.close, icon: const Icon(Icons.close)),
                ],
              ),
              Text('$_left / ${AssistantData.maxTurns}', style: AppTypography.titleLg),
              Text(L10n.askLeft(_left), style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _remember,
                title: Text(L10n.askRemember, style: AppTypography.body),
                onChanged: (v) => setSheet(() => setState(() {
                      _remember = v;
                      if (!v) _notes.clear();
                    })),
              ),
              for (final n in _notes) ListTile(contentPadding: EdgeInsets.zero, title: Text(n)),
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
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Align(alignment: Alignment.centerLeft, child: Text(label)),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSize.touchMin),
          alignment: Alignment.centerLeft,
          side: BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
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
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: const BoxConstraints(maxWidth: 300),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (message.pic != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: PlaceImage(name: message.pic!, width: 180, height: 120),
              ),
            if ((message.me ?? '').isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(message.me!, style: AppTypography.body.copyWith(color: AppColors.onPrimary)),
              ),
          ],
        ),
      ),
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
  });

  final AssistantMessage message;
  final bool last;
  final ValueChanged<String> onAsk;
  final ValueChanged<String> onPlan;
  final ValueChanged<String> onRemember;
  final ValueChanged<String?> onGo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 32, height: 32, child: AppMascot(size: 26)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(message.say!, style: AppTypography.body),
                ),
                if (message.cards.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 200,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: message.cards.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final (name, photo, why) = message.cards[i];
                        return Container(
                          width: 160,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                child: PlaceImage(name: photo, height: 80, width: double.infinity),
                              ),
                              const SizedBox(height: 4),
                              Text(name, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                              Expanded(
                                child: Text(why, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                              ),
                              SizedBox(
                                width: double.infinity,
                                child: TextButton(
                                  onPressed: () => onPlan('$name 3 ngày'),
                                  style: TextButton.styleFrom(
                                    backgroundColor: AppColors.surfaceVariant,
                                    minimumSize: const Size.fromHeight(AppSize.touchMin),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                                  ),
                                  child: Text('${L10n.askPlan} $name', maxLines: 1, overflow: TextOverflow.ellipsis),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
                if (message.go != null) ...[
                  const SizedBox(height: 8),
                  AppButton(
                    label: message.go!,
                    variant: AppButtonVariant.tonal,
                    onPressed: () => onGo(message.go),
                  ),
                ],
                if (message.note != null && last) ...[
                  const SizedBox(height: 8),
                  AppButton(
                    label: L10n.askRemember,
                    icon: Icons.psychology_outlined,
                    variant: AppButtonVariant.tonal,
                    onPressed: () => onRemember(message.note!),
                  ),
                ],
                if (message.ask.isNotEmpty && last) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (label, _) in message.ask)
                        ActionChip(
                          label: Text(label),
                          onPressed: () => onAsk(label),
                          backgroundColor: AppColors.surface,
                          side: BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Typing extends StatelessWidget {
  const _Typing();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(width: 32, height: 32, child: AppMascot(size: 26, mood: MascotMood.think)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              '•••',
              style: AppTypography.body.copyWith(color: AppColors.textSecondary, letterSpacing: 2),
            ),
          ),
        ],
      ),
    );
  }
}
