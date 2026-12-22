import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../itinerary/presentation/detail_screen.dart';
import '../data/mock_planner.dart';
import 'planning_screen.dart';

/// So sánh 3 phương án (RD-62): ba phương án trên cùng một màn, theo đúng thứ
/// tự máy chủ trả về. Chạm để mở, hai cái còn lại vẫn thấy tên và chi phí.
class OptionsScreen extends StatefulWidget {
  const OptionsScreen({super.key, required this.job});

  final PlanningJob job;

  @override
  State<OptionsScreen> createState() => _OptionsScreenState();
}

class _OptionsScreenState extends State<OptionsScreen> {
  int _selected = 0;

  PlanningJob get _job => widget.job;

  void _confirm(int index) {
    showAppDialog(
      context: context,
      title: '${L10n.optionsPickTitle} “${_job.options[index].name}”?',
      message: L10n.optionsPickBody,
      cancel: L10n.optionsReview,
      confirm: L10n.optionsChoose,
    ).then((ok) {
      if (ok != true || !mounted) return;
      AppScope.read(context).savePlan(_job.trip, _job.options[index]);
      Navigator.of(context).popUntil((r) => r.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.optionsSaved)));
    });
  }

  void _openDetail(int index) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => DetailScreen(job: _job, optionIndex: index),
    ));
  }

  void _redo() {
    final state = AppScope.read(context);
    if (state.running != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.planningOtherTrip)));
      return;
    }
    _showWishSheet();
  }

  String _redoNote() {
    final pinned = _job.trip.days.expand((d) => d.stops).where((s) => s.pinned).map((s) => s.name).toList();
    final keep = pinned.isEmpty
        ? ''
        : '${L10n.optionsRedoKeep} ${pinned.take(2).join(', ')}${pinned.length > 2 ? ' và ${pinned.length - 2} nơi khác' : ''}. ';
    return keep + (_job.trip.hasPlan ? L10n.optionsRedoCurrent : L10n.optionsRedoReplace);
  }

  Future<void> _showWishSheet() async {
    final wishes = <String>{};
    final controller = TextEditingController();
    final result = await showAppSheet<List<String>>(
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
                  Expanded(child: Text(L10n.optionsWishTitle, style: AppTypography.titleMd)),
                  IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final w in MockPlanner.wishes)
                    AppChip(
                      label: w,
                      selected: wishes.contains(w),
                      onPressed: () => setSheet(() => wishes.contains(w) ? wishes.remove(w) : wishes.add(w)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: L10n.optionsWishHint,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _redoNote(),
                style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: L10n.redo,
                icon: Icons.auto_awesome,
                block: true,
                onPressed: () => Navigator.pop(ctx, [...wishes, if (controller.text.trim().isNotEmpty) controller.text.trim()]),
              ),
            ],
          ),
        ),
      ),
    );
    controller.dispose();
    if (result == null || !mounted) return;
    _job
      ..round += 1
      ..wishes = result;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => PlanningScreen(draft: _job.draft, existingJob: _restartJob()),
    ));
  }

  /// Lượt mới dùng chung chuyến đã tạo, chạy lại màn chờ rồi cập nhật chính job này.
  PlanningJob _restartJob() {
    final state = AppScope.read(context);
    _job
      ..done = false
      ..options = const [];
    state
      ..running = _job
      ..results = null;
    return _job;
  }

  Future<void> _flag(int index) async {
    final sent = await showAppSheet<bool>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(L10n.optionsFlag, style: AppTypography.titleMd)),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            Text(L10n.optionsFlagBody, style: AppTypography.bodySm),
            const SizedBox(height: 12),
            const TextField(
              minLines: 3,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: L10n.optionsFlagReason,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            AppButton(label: L10n.optionsFlagSend, block: true, onPressed: () => Navigator.pop(context, true)),
          ],
        ),
      ),
    );
    if (sent == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.optionsFlagSent)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = _job.options;
    final city = _job.trip.title;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(L10n.optionsQuestion, style: AppTypography.headlineSm),
            Text('${L10n.optionsSub} $city', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            tooltip: 'Đóng, về Trang chủ',
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          for (var i = 0; i < options.length; i++) ...[
            _OptionCard(
              option: options[i],
              index: i,
              budget: _job.trip.budget,
              open: i == _selected,
              onOpen: () => i == _selected ? _openDetail(i) : setState(() => _selected = i),
              onChoose: () => _confirm(i),
              onView: () => _openDetail(i),
              onFlag: () => _flag(i),
              onAlternative: (name) {
                final k = options.indexWhere((o) => o.name == name);
                if (k >= 0) setState(() => _selected = k);
              },
            ),
            const SizedBox(height: 12),
          ],
          Center(
            child: TextButton.icon(
              onPressed: _redo,
              icon: const Icon(Icons.auto_awesome),
              label: const Text(L10n.optionsRedo),
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    required this.index,
    required this.budget,
    required this.open,
    required this.onOpen,
    required this.onChoose,
    required this.onView,
    required this.onFlag,
    required this.onAlternative,
  });

  final PlanOption option;
  final int index;
  final int? budget;

  int? get overBy {
    final b = budget;
    if (b == null || option.estimatedCost <= b) return null;
    return option.estimatedCost - b;
  }

  String _issueText(PlanIssue issue) => switch (issue.kind) {
        PlanIssueKind.overBudget => '${L10n.optionsOverBudget} ${money(issue.amount ?? 0)}',
        PlanIssueKind.clash => '${L10n.issueClash}: ${issue.place}',
        PlanIssueKind.outsideHours => '${L10n.issueOutside}: ${issue.place}',
        PlanIssueKind.missingInfo => L10n.issueMissing,
      };

  List<String> get problems => [
        for (final issue in option.issues) _issueText(issue),
        if (overBy != null && !option.issues.any((x) => x.kind == PlanIssueKind.overBudget))
          '${L10n.optionsOverBudget} ${money(overBy!)}',
      ];

  final bool open;
  final VoidCallback onOpen;
  final VoidCallback onChoose;
  final VoidCallback onView;
  final VoidCallback onFlag;
  final ValueChanged<String> onAlternative;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.slow,
      curve: AppMotion.easeStandard,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.card,
        border: open ? Border.all(color: AppColors.primary, width: 2) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              InkWell(
                onTap: onOpen,
                child: Container(
                  constraints: BoxConstraints(minHeight: open ? 140 : 104),
                  padding: const EdgeInsets.fromLTRB(16, 16, 56, 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.surfaceVariant, AppColors.surface],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(option.name, style: AppTypography.titleLg),
                      const SizedBox(height: 2),
                      Text(
                        '${L10n.optionsEstimate} ${money(option.estimatedCost)} ${option.who}'.trim(),
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 4,
                top: 4,
                child: IconButton(
                  onPressed: onFlag,
                  tooltip: 'Báo phương án không phù hợp',
                  icon: Icon(Icons.flag_outlined, size: 20, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var k = 0; k < option.preview.length; k++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ngày ${k + 1}', style: AppTypography.captionSm.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(option.preview[k], style: AppTypography.bodySm)),
                        ],
                      ),
                    ),
                  for (final problem in problems)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.warning),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              problem,
                              style: AppTypography.captionSm.copyWith(color: AppColors.warning, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (option.alternative != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${L10n.issueAlternative}: ${option.alternative}',
                            style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => onAlternative(option.alternative!),
                              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                              child: const Text(L10n.issueSwitch),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (option.days.length > 3 || option.missing.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        [
                          if (option.days.length > 3) 'Còn ${option.days.length - 3} ngày nữa',
                          if (option.missing.isNotEmpty) '${L10n.optionsMissing} ${option.missing.join(', ')}',
                        ].join('. '),
                        style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: L10n.optionsViewDay,
                          variant: AppButtonVariant.tonal,
                          onPressed: onView,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppButton(label: L10n.optionsChoose, onPressed: onChoose),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
