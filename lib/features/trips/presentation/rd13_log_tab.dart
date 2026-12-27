import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';

import '../data/rd13_data.dart';
import 'rd13_shell.dart';
import 'rd13_style.dart';

abstract final class Rd13Actions {
  static void goToTab(BuildContext context, String tab) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

class Rd13LogTab extends StatefulWidget {
  const Rd13LogTab({
    super.key,
    required this.trip,
    required this.onChanged,
    required this.onOpenTab,
    this.embedded = false,
  });

  final Trip trip;
  final VoidCallback onChanged;
  final ValueChanged<String> onOpenTab;
  final bool embedded;

  @override
  State<Rd13LogTab> createState() => _Rd13LogTabState();
}

class _Rd13LogTabState extends State<Rd13LogTab> {
  Rd13State get _state => Rd13Data.stateOf(widget.trip.id);

  void _refresh() {
    setState(widget.onChanged);
  }

  void _toast(String text) => Rd13Style.toast(context, text);

  void _resolveClash(int keep) {
    final state = _state;
    final clash = state.clash;
    if (clash == null || !widget.trip.hasPlan) return;
    final dayIndex = clash.day.clamp(0, widget.trip.days.length - 1);
    final stop = widget.trip.days[dayIndex].stops.where((s) => s.name == clash.stopName).firstOrNull;
    if (stop == null) {
      state.clash = null;
      _refresh();
      return;
    }
    if (keep == 1) stop.time = clash.time;
    state.clash = null;
    state.log.insert(
      0,
      Rd13Log(
        memberIndex: 0,
        text: keep == 0 ? '${L10n.rd13KeptMine} ${stop.name}' : '${L10n.rd13KeptTheirs} ${stop.name}',
        at: Rd13Data.nowDayLabel(),
        hour: Rd13Data.nowTime(),
        day: dayIndex,
      ),
    );
    _refresh();
    _toast(keep == 0 ? L10n.rd13KeptMine : L10n.rd13KeptTheirs);
  }

  void _openLog(Rd13Log entry) {
    if (entry.target == 'polls') {
      widget.onOpenTab('polls');
      return;
    }
    if (entry.target == 'spend') {
      widget.onOpenTab('manage');
      return;
    }
    if (entry.day != null) {
      widget.onOpenTab('itinerary');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    Stop? clashStop;
    String? clashOther;
    if (state.clash != null && widget.trip.hasPlan) {
      final c = state.clash!;
      if (c.day < widget.trip.days.length) {
        clashStop = widget.trip.days[c.day].stops.where((s) => s.name == c.stopName).firstOrNull;
        clashOther = state.memberName(c.memberIndex);
      }
    }
    final grouped = <String, List<Rd13Log>>{};
    for (final entry in state.log) {
      grouped.putIfAbsent(entry.at, () => []).add(entry);
    }
    return Rd13ShellBody(
      embedded: widget.embedded,
      appBar: AppBar(
        leading: AppIconButton(icon: Icons.arrow_back, label: L10n.back, onPressed: () => Navigator.of(context).maybePop()),
        title: Text(widget.trip.title, style: AppTypography.titleLg, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s6),
        children: [
          if (clashStop != null && state.clash != null && clashOther != null) ...[
            _ClashCard(
              stop: clashStop,
              day: state.clash!.day,
              other: clashOther,
              otherTime: state.clash!.time,
              onKeep: _resolveClash,
            ),
            const SizedBox(height: AppSpace.s4),
          ],
          if (grouped.isEmpty && clashStop == null)
            Center(child: Rd13Style.emptyState(L10n.rd13NoActivity, L10n.rd13NoActivityHint))
          else
            for (final entry in grouped.entries) ...[
              Text(entry.key, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
              const SizedBox(height: AppSpace.s2),
              Container(
                margin: const EdgeInsets.only(bottom: AppSpace.s4),
                decoration: Rd13Style.card(shadows: AppShadows.card),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < entry.value.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      _LogRow(
                        entry: entry.value[i],
                        state: state,
                        onTap: () => _openLog(entry.value[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}

class _ClashCard extends StatelessWidget {
  const _ClashCard({
    required this.stop,
    required this.day,
    required this.other,
    required this.otherTime,
    required this.onKeep,
  });

  final Stop stop;
  final int day;
  final String other;
  final int otherTime;
  final ValueChanged<int> onKeep;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, AppSpace.s4),
      decoration: Rd13Style.card(color: AppColors.warningContainer),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(L10n.rd13ClashTitle, style: AppTypography.titleMd.copyWith(color: AppColors.onWarningContainer)),
          const SizedBox(height: AppSpace.s1),
          Text(
            '${stop.name}, ${L10n.rd13Day} ${day + 1}. ${L10n.rd13KeepWhich}',
            style: AppTypography.body.copyWith(color: AppColors.onWarningContainer),
          ),
          const SizedBox(height: AppSpace.s3),
          Row(
            children: [
              Expanded(
                child: _VersionButton(
                  label: L10n.rd13YourVersion,
                  time: clock(stop.time),
                  onTap: () => onKeep(0),
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: _VersionButton(
                  label: '${L10n.rd13Of} $other',
                  time: clock(otherTime),
                  onTap: () => onKeep(1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VersionButton extends StatelessWidget {
  const _VersionButton({required this.label, required this.time, required this.onTap});

  final String label;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(Rd13Style.radiusTile),
      child: InkWell(
        borderRadius: BorderRadius.circular(Rd13Style.radiusTile),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: AppSpace.s2),
              Text(time, style: AppTypography.numeralLg.copyWith(color: AppColors.textPrimary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({required this.entry, required this.state, required this.onTap});

  final Rd13Log entry;
  final Rd13State state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = state.memberName(entry.memberIndex);
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.surface.withValues(alpha: 0),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s2),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin + AppSpace.s4),
              child: Row(
                children: [
                  Rd13Style.avatar(name, index: entry.memberIndex, isSelf: entry.memberIndex == 0),
                  const SizedBox(width: AppSpace.s3),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        children: [
                          TextSpan(
                            text: name,
                            style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                          ),
                          TextSpan(text: ' ${entry.text}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s2),
                  Text(entry.hour, style: AppTypography.bodySm.copyWith(color: AppColors.textMuted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Rd13JoinScreen extends StatefulWidget {
  const Rd13JoinScreen({super.key});

  @override
  State<Rd13JoinScreen> createState() => _Rd13JoinScreenState();
}

class _Rd13JoinScreenState extends State<Rd13JoinScreen> {
  final TextEditingController _code = TextEditingController();

  String _error = '';

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _paste() {
    _code.text = 'NT8Q2M';
    setState(() => _error = '');
  }

  void _submit() {
    final code = _code.text.trim().toUpperCase();
    final owner = Rd13Data.joinCodes[code];
    final mine = Rd13Data.states.values.any((s) => s.codeFor('') == code);
    if (mine) {
      setState(() => _error = L10n.rd13JoinAlreadyIn);
      return;
    }
    if (owner == null) {
      setState(() => _error = L10n.rd13JoinInvalid);
      return;
    }
    if (Rd13Data.pendingJoinCodes.contains(code)) {
      setState(() => _error = '${L10n.rd13JoinPending} $owner.');
      return;
    }
    Rd13Data.pendingJoinCodes.add(code);
    Navigator.of(context).pop();
    Rd13Style.toast(context, '${L10n.rd13JoinSent} $owner');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: AppIconButton(icon: Icons.arrow_back, label: L10n.back, onPressed: () => Navigator.of(context).maybePop()),
        title: Text(L10n.rd13JoinTitle, style: AppTypography.titleLg),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Text(L10n.rd13JoinHint, style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: AppSpace.s5),
                Container(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s2, AppSpace.s2),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(Rd13Style.radiusCard),
                    boxShadow: AppShadows.card,
                    border: _error.isEmpty ? null : Border.all(color: AppColors.error, width: 2),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _code,
                          maxLength: 6,
                          autocorrect: false,
                          style: AppTypography.headlineXs.copyWith(
                            color: AppColors.textPrimary,
                            letterSpacing: 3,
                          ),
                          decoration: InputDecoration(
                            hintText: L10n.rd13CodePlaceholder,
                            hintStyle: AppTypography.label.copyWith(color: AppColors.textMuted),
                            counterText: '',
                            border: InputBorder.none,
                          ),
                          onChanged: (v) {
                            final clean = v.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
                            if (clean != v) _code.value = TextEditingValue(text: clean, selection: TextSelection.collapsed(offset: clean.length));
                            if (_error.isNotEmpty) {
                              setState(() => _error = '');
                            } else {
                              setState(() {});
                            }
                          },
                        ),
                      ),
                      AppIconButton(icon: Icons.content_paste_go_outlined, label: L10n.rd13PasteCode, onPressed: _paste),
                    ],
                  ),
                ),
                if (_error.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.s3),
                  Text(_error, style: AppTypography.bodySm.copyWith(color: AppColors.error)),
                ],
                if (Rd13Data.pendingJoinCodes.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.s5),
                  Text(L10n.rd13PendingRequests, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                  const SizedBox(height: AppSpace.s2),
                  for (final code in Rd13Data.pendingJoinCodes) ...[
                    _PendingJoinTile(
                      owner: Rd13Data.joinCodes[code] ?? '',
                      onCancel: () {
                        setState(() => Rd13Data.pendingJoinCodes.remove(code));
                      },
                    ),
                    const SizedBox(height: AppSpace.s2),
                  ],
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s5),
            child: AppButton(
              label: L10n.rd13SendRequest,
              onPressed: _code.text.trim().length == 6 ? _submit : null,
              block: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingJoinTile extends StatelessWidget {
  const _PendingJoinTile({required this.owner, required this.onCancel});

  final String owner;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Chuyến của $owner',
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Rd13Style.radiusCard),
        child: InkWell(
          borderRadius: BorderRadius.circular(Rd13Style.radiusCard),
          onTap: () async {
            final remove = await showAppSheet<bool>(
              context: context,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpace.s3),
                  Rd13Style.sheetHeader('${L10n.rd13TripOf} $owner', subtitle: L10n.rd13PendingHint, onClose: () => Navigator.pop(context)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s3, AppSpace.s5),
                    child: AppButton(
                      label: L10n.rd13WithdrawRequest,
                      variant: AppButtonVariant.text,
                      onPressed: () => Navigator.pop(context, true),
                      block: true,
                    ),
                  ),
                ],
              ),
            );
            if (remove == true && context.mounted) onCancel();
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s3),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Row(
                children: [
                  Rd13Style.avatar(owner, index: 1),
                  const SizedBox(width: AppSpace.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${L10n.rd13TripOf} $owner', style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                        Text('${L10n.rd13WaitingFor} $owner', style: AppTypography.bodySm.copyWith(color: AppColors.primary)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
