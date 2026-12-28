import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../../features/itinerary_options/presentation/options_screen.dart';
import '../data/rd10_data.dart';
import '../data/rd10_logic.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/models/models.dart';

class Rd10TuneScreen extends StatefulWidget {
  const Rd10TuneScreen({
    super.key,
    required this.sourceId,
    required this.initialDays,
    required this.initialBudget,
  });

  final String sourceId;
  final int initialDays;
  final int initialBudget;

  @override
  State<Rd10TuneScreen> createState() => _Rd10TuneScreenState();
}

class _Rd10TuneScreenState extends State<Rd10TuneScreen> {
  late int _days;
  late String _group;
  late int _budget;
  final _wishes = <int>{};
  late final TextEditingController _money;
  late final TextEditingController _more;

  Rd10SharedTrip get _trip => Rd10Data.list[widget.sourceId]!;

  @override
  void initState() {
    super.initState();
    _days = widget.initialDays.clamp(1, 14);
    _group = Rd10Logic.defaultGroupName(_trip);
    _budget = widget.initialBudget;
    _money = TextEditingController(
      text: _budget > 0 ? _budget.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.') : '',
    );
    _more = TextEditingController();
  }

  @override
  void dispose() {
    _money.dispose();
    _more.dispose();
    super.dispose();
  }

  void _stepDay(int delta) {
    setState(() => _days = (_days + delta).clamp(1, 14));
  }

  void _moneyChanged(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final value = digits.isEmpty ? 0 : int.parse(digits) > 999999999 ? 999999999 : int.parse(digits);
    final formatted = value == 0
        ? ''
        : value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');
    if (_money.text != formatted) {
      _money.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    setState(() => _budget = value);
  }

  void _submit() {
    final state = AppScope.read(context);
    if (state.running != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.planningOtherTrip)));

      return;
    }
    final tune = Rd10Tune(
      sourceId: widget.sourceId,
      days: _days,
      group: _group,
      budget: _budget,
      wishes: Set.of(_wishes),
      more: _more.text.trim(),
    );
    final options = Rd10Logic.options(tune, nextStopId: state.nextStopId + 500);
    final draft = TripDraft(
      destinations: [Destination(name: _trip.city, province: '')],
      start: _trip.start ?? DateTime(2026, 11, 9),
      end: (_trip.start ?? DateTime(2026, 11, 9)).add(Duration(days: _days - 1)),
      people: tune.people,
      budget: _budget > 0 ? _budget : null,
      hintDays: _days,
    );
    final trip = state.addTrip(draft)
      ..planName = _trip.title
      ..planDestinations = [Destination(name: _trip.city, province: '')];
    final job = PlanningJob(draft: draft, trip: trip)
      ..options = [
        for (final option in options)
          PlanOption(
            name: option.name,
            summary: option.warning,
            estimatedCost: option.cost,
            who: tune.people > 1 ? 'cho ${tune.people} người' : '',
            days: option.trip.days,
            overBudget: option.budgetOver > 0,
            missing: const [],
          ),
      ]
      ..done = true
      ..wishes = [
        for (final i in _wishes) Rd10Data.wishes[i],
        if (_more.text.trim().isNotEmpty) _more.text.trim(),
      ];
    state
      ..running = null
      ..results = job
      ..refresh();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => OptionsScreen(job: job)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          surfaceTintColor: AppOverlay.transparent,
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            tooltip: L10n.close,
            icon: Icon(Icons.close, color: AppColors.textPrimary),
          ),
          title: Text(
            L10n.rd10TuneTitle,
            style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s5),
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: PlaceImage(name: _trip.pics.first, width: 72, height: 72, borderRadius: 20),
                        ),
                        const SizedBox(width: AppSpace.s4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _trip.title,
                                style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${L10n.rd10OfAuthor} ${_trip.author}',
                                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.s6),
                    _heading(L10n.rd10HowManyDays),
                    Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: AppShadows.card,
                      ),
                      child: Row(
                        children: [
                          Semantics(
                            button: true,
                            label: L10n.rd10LessDay,
                            child: IconButton(
                              onPressed: _days > 1 ? () => _stepDay(-1) : null,
                              icon: CircleAvatar(
                                backgroundColor: AppColors.primaryContainer,
                                child: Icon(Icons.remove, color: AppColors.primary),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '$_days ${L10n.rd10Days}',
                              textAlign: TextAlign.center,
                              style: AppTypography.titleSm.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: L10n.rd10MoreDay,
                            child: IconButton(
                              onPressed: _days < 14 ? () => _stepDay(1) : null,
                              icon: CircleAvatar(
                                backgroundColor: AppColors.primaryContainer,
                                child: Icon(Icons.add, color: AppColors.primary),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _heading(L10n.rd10WhoWith),
                    Wrap(
                      spacing: AppSpace.s2,
                      runSpacing: AppSpace.s2,
                      children: [
                        for (final choice in Rd10Data.groupChoices)
                          _Chip(
                            label: choice,
                            selected: _group == choice,
                            onTap: () => setState(() => _group = choice),
                          ),
                      ],
                    ),
                    _heading(L10n.rd10Budget),
                    Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: AppShadows.card,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _money,
                              keyboardType: TextInputType.number,
                              onChanged: _moneyChanged,
                              style: AppTypography.subtitle.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: InputDecoration(
                                hintText: L10n.rd10Optional,
                                hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          Text(
                            '₫',
                            style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    _heading(L10n.rd10ChangeWhat),
                    Wrap(
                      spacing: AppSpace.s2,
                      runSpacing: AppSpace.s2,
                      children: [
                        for (var i = 0; i < Rd10Data.wishes.length; i++)
                          _Chip(
                            label: Rd10Data.wishes[i],
                            selected: _wishes.contains(i),
                            onTap: () => setState(() {
                              if (!_wishes.remove(i)) _wishes.add(i);
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.s3),
                    TextField(
                      controller: _more,
                      maxLength: 300,
                      maxLines: 3,
                      style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: L10n.rd10TellAi,
                        hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                        filled: true,
                        fillColor: AppColors.surface,
                        border: InputBorder.none,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: AppColors.primary, width: 2),
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s3),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s5),
                color: AppColors.background,
                child: AppButton(
                  label: L10n.rd10PlanWithAi,
                  icon: Icons.auto_awesome,
                  variant: AppButtonVariant.primary,
                  onPressed: _submit,
                  block: true,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(0, AppSpace.s5, 0, AppSpace.s2),
        child: Text(
          text,
          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
      );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: selected ? AppColors.primaryContainer : AppColors.surfaceVariant,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            side: selected ? BorderSide(color: AppColors.primary, width: 2) : BorderSide.none,
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin, minWidth: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                child: Center(
                  child: Text(
                    label,
                    style: AppTypography.bodyMd.copyWith(
                      color: selected ? AppColors.primary : AppColors.textSecondary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
