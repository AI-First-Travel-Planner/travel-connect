import 'dart:async';

import 'package:flutter/material.dart';

import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/theme/app_spacing.dart';
import 'package:travel_connect/core/design_system/tokens/app_typography.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/core/widgets/app_mascot.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mock_data.dart';
import 'package:travel_connect/features/itinerary/presentation/rd63/rd63_widgets.dart';
import 'package:travel_connect/features/itinerary/presentation/rd64/rd64_data.dart';
import 'package:travel_connect/features/itinerary/presentation/rd65/rd65_data.dart';

const double _rd65Transition = 1600;

class Rd65OpenArgs {
  const Rd65OpenArgs({
    required this.days,
    required this.city,
    required this.people,
    required this.stayIndex,
    this.budget,
    this.goal,
    this.onApplied,
  });

  final List<PlanDay> days;
  final String city;
  final int people;
  final int stayIndex;
  final int? budget;
  final Rd65Goal? goal;
  final ValueChanged<Rd65ApplyResult>? onApplied;
}

class Rd65ApplyResult {
  const Rd65ApplyResult({
    required this.days,
    required this.stayIndex,
    required this.goal,
  });

  final List<PlanDay> days;
  final int stayIndex;
  final Rd65Goal goal;
}

class Rd65Screen extends StatefulWidget {
  const Rd65Screen({super.key, required this.args});

  final Rd65OpenArgs args;

  static Future<void> openGoal(BuildContext context, {required Rd65OpenArgs args}) async {
    final goal = await showAppSheet<Rd65Goal>(
      context: context,
      child: const Rd65GoalSheet(),
    );
    if (goal == null || !context.mounted) return;
    await openResult(context, args: args, goal: goal);
  }

  static Future<void> openResult(
    BuildContext context, {
    required Rd65OpenArgs args,
    required Rd65Goal goal,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd65Screen(
          args: Rd65OpenArgs(
            days: args.days,
            city: args.city,
            people: args.people,
            stayIndex: args.stayIndex,
            budget: args.budget,
            goal: goal,
            onApplied: args.onApplied,
          ),
        ),
      ),
    );
  }

  @override
  State<Rd65Screen> createState() => _Rd65ScreenState();
}

class _Rd65ScreenState extends State<Rd65Screen> {
  Timer? _timer;
  late Rd65Goal _goal;
  late Rd65By _by;
  late bool _waiting;
  late Rd65Plan _plan;
  final Set<int> _off = <int>{};

  @override
  void initState() {
    super.initState();
    _goal = widget.args.goal ?? Rd65Goal.near;
    _by = Rd65By.min;
    _waiting = true;
    _plan = _calculate();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: _rd65Transition.toInt()), () {
      if (!mounted || !_waiting) return;
      setState(() {
        _waiting = false;
        _plan = _calculate();
      });
    });
  }

  Rd65Plan _calculate() => Rd65Data.make(
        days: widget.args.days,
        goal: _goal,
        by: _by,
        people: widget.args.people,
        city: widget.args.city,
        stayIndex: widget.args.stayIndex,
        budget: widget.args.budget,
      );

  List<int> get _on => [
        for (var i = 0; i < _plan.changes.length; i++)
          if (!_off.contains(i)) i,
      ];

  int _costOf(List<Rd65ChangeItem> items, {int? stayOverride}) {
    final stay = stayOverride ??
        (items.firstWhereOrNull((c) => c.icon == Icons.bed_outlined) != null
            ? _stayIndexOf(items)
            : widget.args.stayIndex);
    final out = _applyItems(items, stay);
    return Rd64Data.estimate(
      days: out,
      people: widget.args.people,
      city: widget.args.city,
      stayIndex: stay,
    ).total;
  }

  int _stayIndexOf(List<Rd65ChangeItem> items) {
    final bed = items.firstWhereOrNull((c) => c.icon == Icons.bed_outlined);
    if (bed == null) return widget.args.stayIndex;
    final opts = ItineraryMockData.bedOptions(widget.args.city);
    final idx = opts.indexWhere((o) => o.name == bed.to);
    return idx < 0 ? widget.args.stayIndex : idx;
  }

  List<PlanDay> _applyItems(List<Rd65ChangeItem> items, int stay) {
    return _applyChangeList(widget.args.days, items, stay, widget.args.city);
  }

  Future<void> _openGoalSheet() async {
    final goal = await showAppSheet<Rd65Goal>(
      context: context,
      child: const Rd65GoalSheet(),
    );
    if (goal == null || !mounted) return;
    setState(() {
      _goal = goal;
      _by = Rd65By.min;
      _off.clear();
      _waiting = true;
      _plan = _calculate();
    });
    _startTimer();
  }

  void _apply() {
    final items = _on.map((i) => _plan.changes[i]).toList();
    final stay = _stayIndexOf(items);
    final days = _applyItems(items, stay);
    widget.args.onApplied?.call(Rd65ApplyResult(
      days: days,
      stayIndex: stay,
      goal: _goal,
    ));
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(L10n.rd65Changed(Rd65Data.goalLabel(_goal).toLowerCase())),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = Rd65Data.goalLabel(_goal);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: L10n.back,
          onPressed: _waiting ? _cancel : () => Navigator.of(context).pop(),
        ),
        title: Text(title),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_goal == Rd65Goal.sort && !_waiting)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: _sortTabs(),
              ),
            Expanded(
              child: _waiting ? _waitingBody() : _resultBody(),
            ),
            if (!_waiting) _footer(),
          ],
        ),
      ),
    );
  }

  Widget _sortTabs() {
    return Row(
      children: [
        Expanded(
          child: _tab(Rd65By.min, L10n.rd65LessTime),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _tab(Rd65By.fee, L10n.rd65LessTravelFee),
        ),
      ],
    );
  }

  Widget _tab(Rd65By by, String label) {
    final selected = _by == by;
    return InkWell(
      onTap: selected
          ? null
          : () {
              setState(() {
                _by = by;
                _off.clear();
                _plan = _calculate();
              });
            },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryContainer : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: selected ? Border.all(color: AppColors.primary, width: 2) : null,
        ),
        child: Text(
          label,
          style: AppTypography.bodyMd.copyWith(
            color: selected ? AppColors.onPrimaryContainer : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _cancel() {
    Navigator.of(context).pop();
  }

  Widget _waitingBody() {
    return Stack(
      children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 132,
                  height: 132,
                  child: AppMascot(size: 132, mood: MascotMood.think),
                ),
                const SizedBox(height: 16),
                Text(
                  L10n.rd65Waiting,
                  style: AppTypography.subtitle.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  L10n.rd65WaitingHint,
                  style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.bottomCenter,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            color: AppColors.background,
            child: SizedBox(
              width: double.infinity,
              child: AppButton(
                label: L10n.rd65Cancel,
                variant: AppButtonVariant.text,
                block: true,
                onPressed: _cancel,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _resultBody() {
    if (!_plan.hasBetter) return _emptyBody();
    final sortedItems = [for (var i = 0; i < _plan.changes.length; i++)
      if (!_off.contains(i)) _plan.changes[i]];
    final costBefore = _costOf(const []);
    final costAfter = _costOf(sortedItems);
    final metrics = Rd65Data.sumMetrics(widget.args.days, _plan.km);
    final applied = _goal == Rd65Goal.cheap
        ? _applyItems(sortedItems, _stayIndexOf(_plan.changes))
        : widget.args.days;
    final afterMetrics = Rd65Data.sumMetrics(applied, _plan.km);
    final key = _goal == Rd65Goal.cheap ? 'all' : (_by == Rd65By.min ? 'min' : 'fee');
    final p = switch (key) {
      'all' => costBefore,
      'min' => metrics.$1,
      _ => metrics.$2,
    };
    final q = switch (key) {
      'all' => costAfter,
      'min' => afterMetrics.$1,
      _ => afterMetrics.$2,
    };
    final String label;
    final String Function(int) format;
    switch (key) {
      case 'all':
        label = L10n.rd65CostLabel;
        format = money;
      case 'min':
        label = L10n.rd65TimeLabel;
        format = Rd65Data.formatMinutes;
      default:
        label = L10n.rd65TravelFeeLabel;
        format = money;
    }
    final better = q < p;
    final budget = widget.args.budget;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      children: [
        _summaryCard(label, format, p, q, better, costBefore, costAfter,
            metrics, afterMetrics, budget),
        for (var i = 0; i < _plan.changes.length; i++)
          _changeCard(_plan.changes[i], i),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
          child: Text(
            '${_goal == Rd65Goal.cheap ? L10n.rd65NoteCheap : ''}'
            '${_plan.skips.map((s) => '${L10n.rd56Day(s.day + 1)} ${s.reason}. ').join('')}'
            '${L10n.rd65NoteEstimate}',
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(
    String label,
    String Function(int) format,
    int p,
    int q,
    bool better,
    int costBefore,
    int costAfter,
    (int, int) beforeMetrics,
    (int, int) afterMetrics,
    int? budget,
  ) {
    final max = p > q ? p : q;
    final key = _goal == Rd65Goal.cheap ? 'all' : (_by == Rd65By.min ? 'min' : 'fee');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(
            better ? L10n.rd65Save(format(p - q)) : L10n.rd65NoChange,
            style: AppTypography.headline.copyWith(
              color: better ? AppColors.success : AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 14),
          _bar(L10n.rd65Current, format(p), p, max, false),
          _bar(L10n.rd65After, format(q), q, max, true),
          if (key != 'all') ...[
            const SizedBox(height: 14),
            _sideLine(
              L10n.rd65CostLabel,
              costBefore,
              costAfter,
              money,
            ),
            if (key == 'fee') ...[
              const SizedBox(height: 6),
              _sideLine(
                L10n.rd65TimeLabel,
                beforeMetrics.$1,
                afterMetrics.$1,
                Rd65Data.formatMinutes,
              ),
            ],
          ],
          if (key == 'all' && budget != null) ...[
            const SizedBox(height: 14),
            Text(
              costAfter > budget
                  ? L10n.rd65StillOver(money(costAfter - budget))
                  : L10n.rd65WithinBudget,
              style: AppTypography.bodyMd.copyWith(
                color: costAfter > budget ? AppColors.warning : AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _bar(String label, String value, int amount, int max, bool isNew) {
    final ratio = max <= 0 ? 0.0 : (amount / max).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
              ),
              Text(
                value,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 12,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                return Stack(
                  children: [
                    Container(
                      width: w,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.border.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    Container(
                      width: w * ratio,
                      height: 12,
                      decoration: BoxDecoration(
                        color: isNew ? AppColors.success : AppColors.border,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _sideLine(String label, int before, int after, String Function(int) format) {
    final diff = after - before;
    final text = diff == 0
        ? L10n.rd65UnchangedSuffix
        : diff < 0
            ? L10n.rd65Decrease(format(diff.abs()))
            : L10n.rd65Increase(format(diff.abs()));
    return Text(
      '$label $text',
      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
    );
  }

  Widget _emptyBody() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 132,
              height: 132,
              child: AppMascot(size: 132, mood: MascotMood.think),
            ),
            const SizedBox(height: 16),
            Text(
              _plan.emptyTitle,
              style: AppTypography.subtitle.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _plan.emptyBody,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _changeCard(Rd65ChangeItem c, int index) {
    final on = !_off.contains(index);
    final head = _toggleHead(c, index, on);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: on ? AppColors.surface : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(24),
        boxShadow: on ? AppShadows.card : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          head,
          if (on && c.newDay != null && c.oldDay != null) _dayList(c),
        ],
      ),
    );
  }

  Widget _toggleHead(Rd65ChangeItem c, int index, bool on) {
    final by = _goal == Rd65Goal.sort ? _by : Rd65By.min;
    final format = by == Rd65By.fee ? money : Rd65Data.formatMinutes;
    final kind = by == Rd65By.min
        ? '${format(c.beforeMin ?? 0)} ${L10n.rd65ToShort} ${format(c.afterMin ?? 0)}'
        : '${format(c.beforeFee ?? 0)} ${L10n.rd65ToShort} ${format(c.afterFee ?? 0)}';
    int savedFor(int i) {
      if (_goal != Rd65Goal.cheap) return 0;
      var left = _costOf(const []);
      for (var k = 0; k <= i; k++) {
        if (_off.contains(k)) continue;
        final next = _costOf(_on.where((n) => n <= k).map((n) => _plan.changes[n]).toList());
        if (k == i) return left - next;
        left = next;
      }
      return 0;
    }
    final saved = on && !c.isDayChange && _goal == Rd65Goal.cheap ? savedFor(index) : 0;
    return InkWell(
      onTap: () => setState(() {
        if (on) {
          _off.add(index);
        } else {
          _off.remove(index);
        }
      }),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 76),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              if (c.icon != null) ...[
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on ? AppColors.primaryContainer : AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(c.icon, size: 24, color: on ? AppColors.primary : AppColors.textSecondary),
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      c.isDayChange ? L10n.rd56Day(c.day + 1) : (c.title ?? ''),
                      style: (c.isDayChange
                              ? AppTypography.bodyMd
                              : AppTypography.titleMd).copyWith(
                            color: c.icon != null
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            fontWeight: c.icon != null ? FontWeight.w500 : FontWeight.w400,
                          ),
                    ),
                    if (c.isDayChange)
                      Text(
                        kind,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      )
                    else ...[
                      Text(
                        c.from ?? '',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.textSecondary,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      Text(
                        c.to ?? '',
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (saved > 0)
                        Text(
                          L10n.rd65Save(money(saved)),
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? AppColors.primary : null,
                  border: Border.all(
                    color: on ? AppColors.primary : AppColors.border,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: on
                    ? Icon(Icons.check, size: 16, color: AppColors.onPrimary)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _dayList(Rd65ChangeItem c) {
    final old = c.oldDay!;
    final now = c.newDay!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        children: [
          for (var i = 0; i < now.length; i++) ...[
            _dayRow(i + 1, now[i], old),
            const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }

  Widget _dayRow(int order, Stop s, List<Stop> old) {
    final prev = old.firstWhere(
      (o) => o.id == s.id,
      orElse: () => s,
    );
    final moved = prev.time != s.time;
    final swapped = prev.name != s.name;
    final changed = moved || swapped;
    final note = moved
        ? L10n.rd65PreviouslyAt(Rd65Data.clock(prev.time))
        : swapped
            ? L10n.rd65ReplacedBy(prev.name)
            : '';
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: changed ? AppColors.primary : AppColors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$order',
              style: AppTypography.bodySm.copyWith(
                color: changed ? AppColors.onPrimary : AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: changed ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (note.isNotEmpty)
                  Text(
                    note,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            Rd65Data.clock(s.time),
            style: AppTypography.bodySm.copyWith(
              color: changed ? AppColors.textPrimary : AppColors.textSecondary,
              fontWeight: changed ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      color: AppColors.background,
      child: SizedBox(
        width: double.infinity,
        child: _plan.hasBetter
            ? AppButton(
                label: L10n.rd65Apply,
                variant: AppButtonVariant.primary,
                block: true,
                onPressed: _apply,
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    label: L10n.rd65OtherGoal,
                    variant: AppButtonVariant.tonal,
                    block: true,
                    onPressed: _waiting ? _cancel : _openGoalSheet,
                  ),
                  if (!_waiting)
                    TextButton(
                      onPressed: _cancel,
                      child: Text(L10n.back),
                    ),
                ],
              ),
      ),
    );
  }
}

class Rd65GoalSheet extends StatelessWidget {
  const Rd65GoalSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final goals = <(Rd65Goal, IconData, String, String)>[
      (Rd65Goal.near, Icons.route_outlined, L10n.rd65GoalNear, L10n.rd65GoalNearDesc),
      (Rd65Goal.cheap, Icons.monetization_on_outlined, L10n.rd65GoalCheap, L10n.rd65GoalCheapDesc),
      (Rd65Goal.sort, Icons.format_list_numbered_outlined, L10n.rd65GoalSort, L10n.rd65GoalSortDesc),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Rd63SheetHeader(title: L10n.rd65GoalTitle),
          const SizedBox(height: 14),
          for (final g in goals) ...[
            _goalTile(context, g),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _goalTile(
    BuildContext context,
    (Rd65Goal, IconData, String, String) g,
  ) {
    return InkWell(
      onTap: () {
        if (Navigator.of(context).canPop()) Navigator.of(context).pop(g.$1);
      },
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(g.$2, size: 24, color: AppColors.onPrimary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    g.$3,
                    style: AppTypography.titleSm.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w400,
                      height: 26 / 18,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    g.$4,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Icon(Icons.chevron_right, size: 16, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

extension _Rd65FirstWhereOrNull<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}

List<PlanDay> _applyChangeList(
  List<PlanDay> days,
  List<Rd65ChangeItem> changes,
  int stay,
  String city,
) {
  final out = days.map((d) => PlanDay(
        date: d.date,
        stops: d.stops.map((s) => s.clone()).toList(),
        moves: List.of(d.moves),
      )).toList();
  for (final c in changes) {
    if (c.day >= 0 && c.day < out.length && c.newDay != null) {
      final old = out[c.day];
      out[c.day] = PlanDay(
        date: old.date,
        stops: c.newDay!.map((s) => s.clone()).toList(),
        moves: List.of(old.moves),
      );
    }
  }
  return out;
}
