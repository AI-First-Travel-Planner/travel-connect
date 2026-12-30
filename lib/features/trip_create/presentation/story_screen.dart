import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/budget_sheet.dart';
import '../../itinerary_options/presentation/planning_screen.dart';
import 'trip_info_screen.dart';

/// Kể cho AI nghe (RD-31n): cùng các ô nhập với Trang chủ (câu kể, số ngày,
/// số người, ngân sách) rồi bắt đầu luồng lên lịch RD-61.
class StoryScreen extends StatefulWidget {
  const StoryScreen({super.key});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  final _text = TextEditingController();
  String _days = '';
  String _people = '';
  int? _budget;

  static const _pick = {
    'days': (L10n.homeDays, ['1 ngày', '2 ngày', '3 ngày', '4 ngày', '5 ngày', '1 tuần']),
    'people': (L10n.homePeople, ['Một mình', '2 người', 'Nhóm bạn', 'Cả nhà']),
  };

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  int? get _hintDays {
    if (_days.isEmpty) return null;
    if (_days == '1 tuần') return 7;
    return int.tryParse(_days.split(' ').first);
  }

  int? get _peopleCount {
    if (_people.isEmpty) return null;
    return switch (_people) {
      'Một mình' => 1,
      '2 người' => 2,
      'Nhóm bạn' => 4,
      _ => 5,
    };
  }

  Future<void> _pickOption(String key) async {
    final (title, values) = _pick[key]!;
    final current = key == 'days' ? _days : _people;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _ChoiceSheet(title: title, values: values, current: current),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      final value = chosen == current ? '' : chosen;
      if (key == 'days') _days = value;
      if (key == 'people') _people = value;
    });
  }

  Future<void> _pickBudget() async {
    final value = await showBudgetSheet(context, initial: _budget);
    if (value == null || !mounted) return;
    setState(() => _budget = value);
  }

  void _plan() {
    if (_text.text.trim().isEmpty) return;
    final state = AppScope.read(context);
    final running = state.running;
    if (running != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(L10n.planningOtherTrip)));
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanningScreen(draft: running.draft, existingJob: running)));
      return;
    }
    final draft = TripDraft.fromPrompt(
      prompt: _text.text.trim(),
      hintDays: _hintDays,
      people: _peopleCount,
      budget: _budget,
    );
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => TripInfoScreen(initialDraft: draft),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(L10n.tellAi, style: AppTypography.titleMd),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(L10n.homeComposerLabel, style: AppTypography.titleSm),
          const SizedBox(height: 8),
          TextField(
            controller: _text,
            minLines: 3,
            maxLines: 5,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: L10n.homeComposerHint,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip(label: _days.isEmpty ? L10n.homeDays : _days, on: _days.isNotEmpty, onTap: () => _pickOption('days')),
              _Chip(label: _people.isEmpty ? L10n.homePeople : _people, on: _people.isNotEmpty, onTap: () => _pickOption('people')),
              _Chip(label: _budget == null ? L10n.homeBudget : money(_budget!), on: _budget != null, onTap: _pickBudget),
            ],
          ),
          const SizedBox(height: 24),
          AppButton(
            label: L10n.homePlan,
            icon: Icons.auto_awesome,
            block: true,
            onPressed: _text.text.trim().isEmpty ? null : _plan,
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: on ? AppColors.primaryContainer : AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
          child: Text(
            label,
            style: AppTypography.bodySm.copyWith(
              fontWeight: FontWeight.w600,
              color: on ? AppColors.onPrimaryContainer : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceSheet extends StatelessWidget {
  const _ChoiceSheet({required this.title, required this.values, required this.current});

  final String title;
  final List<String> values;
  final String current;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: AppTypography.titleMd)),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: L10n.close,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final v in values)
                      ChoiceChip(
                        label: Text(v),
                        selected: v == current,
                        onSelected: (_) => Navigator.pop(context, v),
                        selectedColor: AppColors.surfaceVariant,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(color: v == current ? AppColors.primary : AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                      ),
                  ],
                ),
              ),
            ),
            SafeArea(top: false, child: const SizedBox(height: AppSpace.s4)),
          ],
        ),
      ),
    );
  }
}
