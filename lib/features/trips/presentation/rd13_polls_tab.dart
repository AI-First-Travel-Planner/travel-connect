import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/rd13_data.dart';
import 'rd13_shell.dart';
import 'rd13_style.dart';

class Rd13PollsTab extends StatefulWidget {
  const Rd13PollsTab({super.key, required this.trip, required this.onChanged, this.embedded = false});

  final Trip trip;
  final VoidCallback onChanged;
  final bool embedded;

  @override
  State<Rd13PollsTab> createState() => _Rd13PollsTabState();
}

class _Rd13PollsTabState extends State<Rd13PollsTab> {
  final TextEditingController _question = TextEditingController();
  final TextEditingController _search = TextEditingController();

  int _kind = 0;
  final List<String> _options = [];

  @override
  void dispose() {
    _question.dispose();
    _search.dispose();
    super.dispose();
  }

  Rd13State get _state => Rd13Data.stateOf(widget.trip.id);

  void _refresh() {
    setState(widget.onChanged);
  }

  void _toast(String text) => Rd13Style.toast(context, text);

  void _castVote(int pollIndex, int option) {
    final poll = _state.polls[pollIndex];
    if (poll.winner != null) return;
    if (poll.votes[0] == option) {
      poll.votes.remove(0);
    } else {
      poll.votes[0] = option;
    }
    _refresh();
  }

  Future<void> _closePoll(int index) async {
    final poll = _state.polls[index];
    final leaders = poll.leading;
    if (leaders.length > 1) {
      await _openTie(index, leaders);
      return;
    }
    poll.winner = leaders.first;
    _state.log.insert(
      0,
      Rd13Log(
        memberIndex: 0,
        text: '${L10n.rd13ClosedPoll} ${poll.question}',
        at: Rd13Data.nowDayLabel(),
        hour: Rd13Data.nowTime(),
        target: 'polls',
      ),
    );
    _refresh();
    _toast(L10n.rd13PollClosed);
  }

  Future<void> _openTie(int index, List<int> leaders) async {
    final poll = _state.polls[index];
    final chosen = await showAppSheet<int>(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpace.s3),
          Rd13Style.sheetHeader(L10n.rd13TieTitle, subtitle: L10n.rd13TieHint, onClose: () => Navigator.pop(context)),
          SizedBox(
            height: 210,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s3, AppSpace.s4),
              scrollDirection: Axis.horizontal,
              itemCount: leaders.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s3),
              itemBuilder: (ctx, i) {
                final option = leaders[i];
                final name = poll.options[option];
                return Semantics(
                  button: true,
                  label: name,
                  child: Material(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(Rd13Style.radiusTile),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(Rd13Style.radiusTile),
                      onTap: () => Navigator.pop(ctx, option),
                      child: SizedBox(
                        width: 140,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 130,
                              width: double.infinity,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(Rd13Style.radiusTile),
                                child: Rd13Style.placeThumb(name, size: 130),
                              ),
                            ),
                            const SizedBox(height: AppSpace.s2),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
                              child: Text(
                                name,
                                 style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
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
    if (chosen == null || !context.mounted) return;
    poll.winner = chosen;
    _state.log.insert(
      0,
      Rd13Log(
        memberIndex: 0,
        text: '${L10n.rd13ClosedPoll} ${poll.question}',
        at: Rd13Data.nowDayLabel(),
        hour: Rd13Data.nowTime(),
        target: 'polls',
      ),
    );
    _refresh();
    _toast(L10n.rd13PollClosed);
  }

  void _putIntoPlan(int pollIndex) {
    final poll = _state.polls[pollIndex];
    if (poll.winner == null) return;
    final name = poll.options[poll.winner!];
    final trip = widget.trip;
    if (!trip.hasPlan) {
      _toast(L10n.rd13NoPlanYet);
      return;
    }
    final dayIndex = poll.day != null && poll.day! < trip.days.length
        ? poll.day!
        : (poll.day ?? 0).clamp(0, trip.days.length - 1);
    final day = trip.days[dayIndex];
    final kind = Rd13Data.kindIndexFor(name);
    if (kind == 2) {
      trip.stayIndex = dayIndex;
      for (var i = 0; i < trip.days.length; i++) {
        final existing = trip.days[i].stops.where((s) => s.kind == StopKind.bed).toList();
        if (existing.isEmpty) continue;
        for (final s in existing) {
          s.name = name;
          s.mine = true;
        }
      }
      _state.log.insert(
        0,
        Rd13Log(
          memberIndex: 0,
          text: '${L10n.rd13ChosenStay} $name',
          at: Rd13Data.nowDayLabel(),
          hour: Rd13Data.nowTime(),
        ),
      );
      _refresh();
      _toast('${L10n.rd13ChosenStay} $name');
      return;
    }
    final existing = day.stops.where((s) => s.name == name).toList();
    if (existing.isNotEmpty) {
      _toast('${L10n.rd13AlreadyOnDay} ${dayIndex + 1}');
      return;
    }
    final stopKind = kind == 1 ? StopKind.eat : StopKind.spot;
    final lastTime = day.stops.isEmpty ? 480 : day.stops.map((s) => s.time + s.length).reduce((a, b) => a > b ? a : b);
    final nextTime = (lastTime + 30).clamp(480, 1320);
    day.stops.add(
      Stop(
        id: DateTime.now().microsecondsSinceEpoch,
        name: name,
        time: nextTime,
        length: stopKind == StopKind.eat ? 60 : 90,
        kind: stopKind,
        address: '',
        mine: true,
      ),
    );
    _state.log.insert(
      0,
      Rd13Log(
        memberIndex: 0,
        text: '${L10n.rd13AddedToDay} ${dayIndex + 1}: $name',
        at: Rd13Data.nowDayLabel(),
        hour: Rd13Data.nowTime(),
        day: dayIndex,
      ),
    );
    _refresh();
    _toast('${L10n.rd13AddedToDay} ${dayIndex + 1}: $name');
  }

  void _newPoll() {
    _question.clear();
    _search.clear();
    _kind = 0;
    _options.clear();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (ctx, setSheet) {
            Widget buildBody() {
              final results = Rd13Data.placeOptionsFor(_state, _kind, _search.text);
              final typed = _search.text.trim();
              final hasTyped = typed.isNotEmpty && !results.any((x) => Rd13Data.matches(x.$1, typed));
              return ListView(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s5),
                children: [
                  if (_options.isNotEmpty) ...[
                    Wrap(
                      spacing: AppSpace.s2,
                      runSpacing: AppSpace.s2,
                      children: [
                        for (var i = 0; i < _options.length; i++)
                          Material(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(AppSpace.s4),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(AppSpace.s4),
                              onTap: () {
                                _options.removeAt(i);
                                setSheet(() {});
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(_options[i], style: AppTypography.bodySm.copyWith(color: AppColors.onPrimaryContainer)),
                                    const SizedBox(width: AppSpace.s1),
                                    Icon(Icons.close, size: 16, color: AppColors.onPrimaryContainer),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.s3),
                  ],
                  if (hasTyped)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.add_circle_outline, color: AppColors.primary),
                      title: Text('${L10n.rd13UseName} “$typed”', style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                      onTap: () {
                        if (_options.any((x) => x.toLowerCase() == typed.toLowerCase())) {
                          _toast(L10n.rd13OptionExists);
                          return;
                        }
                        if (_options.length >= 5) {
                          _toast(L10n.rd13MaxOptions);
                          return;
                        }
                        _options.add(typed);
                        _search.clear();
                        setSheet(() {});
                      },
                    ),
                  for (final option in results) ...[
                    _OptionRow(
                      name: option.$1,
                      selected: _options.contains(option.$1),
                      onTap: () {
                        if (_options.contains(option.$1)) {
                          _options.remove(option.$1);
                        } else {
                          if (_options.length >= 5) {
                            _toast(L10n.rd13MaxOptions);
                            return;
                          }
                          _options.add(option.$1);
                        }
                        setSheet(() {});
                      },
                    ),
                  ],
                ],
              );
            }

            return Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                leading: AppIconButton(icon: Icons.close, label: L10n.rd13Close, onPressed: () => Navigator.pop(ctx)),
                title: Text(L10n.rd13NewPoll, style: AppTypography.titleLg),
              ),
              body: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s2),
                    child: TextField(
                      controller: _question,
                      maxLength: 80,
                      style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: Rd13Data.questionHints[_kind],
                        hintStyle: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        counterText: '',
                      ),
                    ),
                  ),
                  SizedBox(
                    height: AppSize.touchMin,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                      scrollDirection: Axis.horizontal,
                      itemCount: 3,
                      separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
                      itemBuilder: (ctx, i) => AppChip(
                        label: switch (i) {
                          0 => L10n.rd13KindPlace,
                          1 => L10n.rd13KindFood,
                          _ => L10n.rd13KindStay,
                        },
                        selected: _kind == i,
                        onPressed: () {
                          _kind = i;
                          _search.clear();
                          setSheet(() {});
                        },
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s2),
                    child: TextField(
                      controller: _search,
                      maxLength: 60,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
                        hintText: L10n.rd13SearchPlaceHint,
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSpace.s4),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (_) => setSheet(() {}),
                    ),
                  ),
                  Expanded(child: buildBody()),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
                    child: AppButton(
                      label: _options.length < 2
                          ? L10n.rd13PickTwoPlaces
                          : '${L10n.rd13SendPoll} ${_options.length}',
                      onPressed: _options.length < 2 ? null : () => savePoll(ctx),
                      block: true,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void savePoll(BuildContext ctx) {
    if (_options.length < 2) return;
    final state = _state;
    final poll = Rd13Poll(
      question: _question.text.trim().isEmpty ? Rd13Data.questionHints[_kind] : _question.text.trim(),
      options: List.of(_options),
    );
    state.polls.insert(0, poll);
    state.log.insert(
      0,
      Rd13Log(
        memberIndex: 0,
        text: '${L10n.rd13CreatedPoll} ${poll.question}',
        at: Rd13Data.nowDayLabel(),
        hour: Rd13Data.nowTime(),
        target: 'polls',
      ),
    );
    Navigator.pop(ctx);
    _refresh();
    _toast(L10n.rd13PollSent);
  }

  bool _alreadyInPlan(Rd13Poll poll) {
    if (poll.winner == null || !widget.trip.hasPlan) return false;
    final name = poll.options[poll.winner!];
    final kind = Rd13Data.kindIndexFor(name);
    if (kind == 2) {
      return widget.trip.days.any((d) => d.stops.any((s) => s.kind == StopKind.bed && s.name == name));
    }
    return widget.trip.days.any((d) => d.stops.any((s) => s.name == name));
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    final polls = [
      ...state.polls.where((p) => p.winner == null),
      ...state.polls.where((p) => p.winner != null),
    ];
    return Rd13ShellBody(
      embedded: widget.embedded,
      appBar: AppBar(
        leading: AppIconButton(icon: Icons.arrow_back, label: L10n.back, onPressed: () => Navigator.of(context).maybePop()),
        title: Text(widget.trip.title, style: AppTypography.titleLg, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _newPoll,
        tooltip: L10n.rd13NewPoll,
        child: const Icon(Icons.add),
      ),
      child: polls.isEmpty
          ? Center(child: Rd13Style.emptyState(L10n.rd13NoPolls, L10n.rd13NoPollsHint))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s6 + 48),
              itemCount: polls.length,
              itemBuilder: (ctx, i) => _PollCard(
                poll: polls[i],
                state: state,
                onVote: (option) => _castVote(state.polls.indexOf(polls[i]), option),
                onClose: () => _closePoll(state.polls.indexOf(polls[i])),
                onPut: () => _putIntoPlan(state.polls.indexOf(polls[i])),
                alreadyInPlan: _alreadyInPlan(polls[i]),
              ),
            ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.name, required this.selected, required this.onTap});

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: Material(
        color: AppColors.surface.withValues(alpha: 0),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: AppSpace.s2),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 76),
              child: Row(
                children: [
                  SizedBox(width: 60, height: 60, child: Rd13Style.placeThumb(name, size: 60)),
                  const SizedBox(width: AppSpace.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                        Text(Rd13Data.kindLabelFor(name), style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Icon(
                    selected ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: selected ? AppColors.primary : AppColors.textMuted,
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

class _PollCard extends StatelessWidget {
  const _PollCard({
    required this.poll,
    required this.state,
    required this.onVote,
    required this.onClose,
    required this.onPut,
    required this.alreadyInPlan,
  });

  final Rd13Poll poll;
  final Rd13State state;
  final ValueChanged<int> onVote;
  final VoidCallback onClose;
  final VoidCallback onPut;
  final bool alreadyInPlan;

  @override
  Widget build(BuildContext context) {
    final done = poll.winner != null;
    final all = state.linkedCount;
    final sum = poll.totalVotes;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpace.s4),
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, AppSpace.s4),
      decoration: Rd13Style.card(shadows: AppShadows.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1),
            child: Text(poll.question, style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary)),
          ),
          const SizedBox(height: AppSpace.s1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1),
            child: Text(
              done
                  ? L10n.rd13PollClosed
                  : sum < all
                      ? '${L10n.rd13Voted} $sum/$all ${L10n.rd13People}'
                      : L10n.rd13AllVoted,
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: AppSpace.s3),
          for (var k = 0; k < poll.options.length; k++) ...[
            _PollOption(
              name: poll.options[k],
              count: poll.count(k),
              total: sum,
              isMine: poll.votes[0] == k,
              isWinner: done && poll.winner == k,
              enabled: !done,
              voters: poll.votes.entries
                  .where((e) => e.value == k)
                  .map((e) => state.memberName(e.key))
                  .toList(),
              onTap: () {
                onVote(k);
              },
            ),
            if (k < poll.options.length - 1) const SizedBox(height: AppSpace.s2),
          ],
          const SizedBox(height: AppSpace.s3),
          if (!done)
            AppButton(
              label: L10n.rd13ClosePoll,
              variant: AppButtonVariant.tonal,
              block: true,
              onPressed: sum == 0 ? null : onClose,
            )
          else if (alreadyInPlan)
            Row(
              children: [
                Icon(Icons.check_circle_outline, color: AppColors.success),
                const SizedBox(width: AppSpace.s2),
                Expanded(child: Text(L10n.rd13AlreadyInPlan, style: AppTypography.body.copyWith(color: AppColors.success))),
              ],
            )
          else
            AppButton(label: L10n.rd13PutInPlan, block: true, onPressed: onPut),
        ],
      ),
    );
  }
}

class _PollOption extends StatelessWidget {
  const _PollOption({
    required this.name,
    required this.count,
    required this.total,
    required this.isMine,
    required this.isWinner,
    required this.enabled,
    required this.voters,
    required this.onTap,
  });

  final String name;
  final int count;
  final int total;
  final bool isMine;
  final bool isWinner;
  final bool enabled;
  final List<String> voters;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : count / total;
    return Semantics(
      button: true,
      selected: isMine,
      enabled: enabled,
      label: name,
      child: Material(
        color: isWinner ? AppColors.success.withValues(alpha: 0.14) : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.md + 4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md + 4),
          onTap: enabled ? onTap : null,
          child: Stack(
            children: [
              Positioned.fill(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: ratio,
                    child: ColoredBox(
                      color: isWinner ? AppColors.success.withValues(alpha: 0.18) : AppColors.primaryContainer,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s2, AppSpace.s2, AppSpace.s4, AppSpace.s2),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 80),
                  child: Row(
                    children: [
                      SizedBox(width: 64, height: 64, child: Rd13Style.placeThumb(name, size: 64)),
                      const SizedBox(width: AppSpace.s3),
                      Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      style: AppTypography.bodyLg.copyWith(color: AppColors.textPrimary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                            Text(
                              isWinner ? L10n.rd13Chosen : (isMine ? L10n.rd13YourPick : ''),
                              style: AppTypography.bodySm.copyWith(
                                color: isWinner ? AppColors.success : AppColors.primary,
                              ),
                              maxLines: 1,
                            ),
                            if (voters.isNotEmpty)
                              Text(
                                voters.join(', '),
                                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpace.s2),
                      Text(
                        '$count',
                        style: AppTypography.numeralMd.copyWith(color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
              ),
              if (isMine)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary, width: 2),
                      borderRadius: BorderRadius.circular(AppRadius.md + 4),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
