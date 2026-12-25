import 'dart:math';

import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_dimens.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../format/date_time_format.dart';
import '../../../l10n/l10n_context.dart';
import '../../../theme/app_spacing.dart';
import '../../../utils/format.dart';
import '../../../widgets/app_widgets.dart';
import '../domain/cost_estimate.dart';

const double _barHeight = 14;
const double _markerOverhang = 5;
const double _markerWidth = 3;
const double _segmentGap = 2;
const double _groupIconBox = 46;

/// Màu nhóm lấy từ bảng màu ngày theo thứ tự nhóm; luôn đi kèm icon và tên.
Color _groupColor(CostCategory category) => AppColors.mapDay[category.index];

/// Thân màn RD-64: khối tổng, dòng tạm tính, các nhóm, chân trang.
class CostEstimateView extends StatefulWidget {
  const CostEstimateView({super.key, required this.estimate, required this.dayCount, this.onEditTrip, this.banner});

  final CostEstimate estimate;
  final int dayCount;

  /// Mở nơi sửa ngân sách, số người. `null` là chỉ xem: không có nút bút, "Tạm tính 1 người" chỉ là nhãn.
  final VoidCallback? onEditTrip;

  /// Banner trên khối tổng, vd báo số có thể đã cũ.
  final Widget? banner;

  @override
  State<CostEstimateView> createState() => _CostEstimateViewState();
}

class _CostEstimateViewState extends State<CostEstimateView> {
  CostCategory? _open;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cost = widget.estimate;
    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, AppSpace.s5),
        children: [
          if (widget.banner != null) ...[widget.banner!, const SizedBox(height: AppSpace.s3)],
          _SummaryCard(cost: cost, dayCount: widget.dayCount, onEdit: widget.onEditTrip),
          if (cost.isTravelerCountAssumed) ...[
            const SizedBox(height: AppSpace.s3),
            _AssumedTraveler(onTap: widget.onEditTrip),
          ],
          const SizedBox(height: AppSpace.s4),
          for (final group in cost.groups)
            if (group.status != CostStatus.notApplicable)
              _GroupRow(
                group: group,
                open: _open == group.category,
                onToggle: () => setState(() => _open = _open == group.category ? null : group.category),
              ),
          const SizedBox(height: AppSpace.s4),
          Text(l10n.costFootnote, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.cost, required this.dayCount, required this.onEdit});

  final CostEstimate cost;
  final int dayCount;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final secondary = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    final over = cost.isOverBudget;
    final tone = over ? AppColors.warning : AppColors.success;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, AppSpace.s3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpace.s2,
            runSpacing: AppSpace.s1,
            children: [
              Text(l10n.costPeopleDays(cost.travelerCountUsed, dayCount), style: secondary),
              if (cost.isIncomplete) const _IncompleteTag(),
            ],
          ),
          const SizedBox(height: AppSpace.s1),
          Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(money(cost.totalVnd), style: AppTypography.display.copyWith(color: AppColors.textPrimary)),
            ),
          ),
          if (cost.excludesIntercityTransport) Text(l10n.costNoIntercity, style: secondary),
          const SizedBox(height: AppSpace.s3),
          ExcludeSemantics(child: _CostBar(cost: cost)),
          const SizedBox(height: AppSpace.s2),
          Row(
            children: [
              Icon(over ? Icons.error : Icons.check_circle, size: AppMetrics.icon, color: tone),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      over
                          ? l10n.costOverBudget(money(cost.overBudgetVnd))
                          : cost.excludesIntercityTransport
                          ? l10n.costKnownPartWithinBudget
                          : l10n.costWithinBudget,
                      style: AppTypography.titleMd.copyWith(color: tone),
                    ),
                    Text(
                      over
                          ? l10n.costBudget(money(cost.budgetVnd))
                          : l10n.costRemaining(money(cost.budgetVnd - cost.totalVnd)),
                      style: secondary,
                    ),
                    if (cost.excludesIntercityTransport) Text(l10n.costNoIntercity, style: secondary),
                  ],
                ),
              ),
              if (onEdit != null)
                // Tách khỏi các dòng chữ của khối để trình đọc màn hình đọc riêng nút.
                Semantics(
                  container: true,
                  child: AppIconButton(icon: Icons.edit_outlined, label: l10n.costEditBudget, onPressed: onEdit),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IncompleteTag extends StatelessWidget {
  const _IncompleteTag();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: AppSpace.s1),
    decoration: BoxDecoration(
      color: AppColors.warningContainer,
      borderRadius: BorderRadius.circular(AppMetrics.pill),
    ),
    child: Text(
      context.l10n.costIncomplete,
      style: AppTypography.caption.copyWith(color: AppColors.onWarningContainer, fontWeight: FontWeight.w600),
    ),
  );
}

/// Trong ngân sách: cả thanh là ngân sách, phần còn lại để trống. Vượt: cả thanh là tổng, có vạch ở mức ngân sách.
class _CostBar extends StatelessWidget {
  const _CostBar({required this.cost});

  final CostEstimate cost;

  @override
  Widget build(BuildContext context) {
    final parts = [
      for (final g in cost.groups)
        if (g.status != CostStatus.notApplicable && (g.amountVnd ?? 0) > 0) (g.category, g.amountVnd!),
    ];
    final used = parts.fold(0, (sum, p) => sum + p.$2);
    // `max` giữ bố cục đúng khi tổng các nhóm lệch với tổng máy chủ trả.
    final full = max(used, cost.isOverBudget ? cost.totalVnd : cost.budgetVnd);
    return SizedBox(
      height: _barHeight + _markerOverhang * 2,
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          alignment: Alignment.centerLeft,
          children: [
            ClipRRect(
              key: const Key('cost-bar'),
              borderRadius: BorderRadius.circular(AppMetrics.pill),
              child: ColoredBox(
                color: AppColors.surfaceVariant,
                child: SizedBox(
                  height: _barHeight,
                  width: box.maxWidth,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, (category, amount)) in parts.indexed)
                        Expanded(
                          key: ValueKey('cost-bar-${category.name}'),
                          flex: amount,
                          child: Padding(
                            // Khe chỉ nằm giữa hai nhóm.
                            padding: EdgeInsets.only(left: i == 0 ? 0 : _segmentGap),
                            child: ColoredBox(color: _groupColor(category)),
                          ),
                        ),
                      if (full > used) Spacer(flex: full - used),
                    ],
                  ),
                ),
              ),
            ),
            if (cost.isOverBudget && full > 0)
              Positioned(
                key: const Key('cost-bar-budget'),
                left: (box.maxWidth * cost.budgetVnd / full).clamp(0, box.maxWidth - _markerWidth),
                top: 0,
                bottom: 0,
                width: _markerWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary,
                    borderRadius: BorderRadius.circular(AppMetrics.pill),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AssumedTraveler extends StatelessWidget {
  const _AssumedTraveler({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = AppColors.onWarningContainer;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: Material(
          color: AppColors.warningContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppMetrics.field),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
                child: Row(
                  children: [
                    Icon(Icons.group_outlined, size: AppMetrics.icon, color: color),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.costAssumedOneTraveler, style: AppTypography.titleMd.copyWith(color: color)),
                          if (onTap != null)
                            Text(l10n.costEnterTravelers, style: AppTypography.bodySm.copyWith(color: color)),
                        ],
                      ),
                    ),
                    if (onTap != null) Icon(Icons.chevron_right, size: AppMetrics.icon, color: color),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupRow extends StatelessWidget {
  const _GroupRow({required this.group, required this.open, required this.onToggle});

  final CostGroup group;
  final bool open;
  final VoidCallback onToggle;

  /// Cách tính và nguồn của nhóm. Rỗng thì nhóm không mở được.
  List<String> _details(BuildContext context) {
    final l10n = context.l10n;
    return [
      if (group.basedOnTopChoice) l10n.costBasedOnTopChoice,
      if (group.category == CostCategory.transport) l10n.costTransportNote,
      if (group.category == CostCategory.contingency) l10n.costContingencyNote,
      for (final s in group.sources)
        if (s.updatedAt case final at?)
          l10n.costSourceUpdated(s.name, formatCalendarDate(at.toLocal().toIso8601String().substring(0, 10)))
        else
          l10n.costSource(s.name),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final details = _details(context);
    final canOpen = details.isNotEmpty;
    final expanded = canOpen && open;
    final amount = group.status == CostStatus.unknown ? null : group.amountVnd;
    final (name, icon) = switch (group.category) {
      CostCategory.transport => (l10n.costGroupTransport, Icons.directions_bus_outlined),
      CostCategory.lodging => (l10n.costGroupLodging, Icons.bed_outlined),
      CostCategory.dining => (l10n.costGroupDining, Icons.restaurant),
      CostCategory.attractionTickets => (l10n.costGroupTickets, Icons.confirmation_number_outlined),
      CostCategory.parking => (l10n.costGroupParking, Icons.two_wheeler),
      CostCategory.contingency => (l10n.costGroupContingency, Icons.verified_user_outlined),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Semantics(
            button: canOpen,
            expanded: canOpen ? expanded : null,
            child: InkWell(
              onTap: canOpen ? onToggle : null,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1, vertical: AppSpace.s3),
                child: Row(
                  children: [
                    Container(
                      width: _groupIconBox,
                      height: _groupIconBox,
                      decoration: BoxDecoration(
                        color: _groupColor(group.category),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Icon(icon, size: AppMetrics.icon, color: AppColors.surface),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      // Cỡ chữ lớn hay số dài thì số tiền xuống dòng dưới tên, không tràn.
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpace.s2,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                              if (group.status == CostStatus.partial && amount != null)
                                Text(l10n.costPartial, style: AppTypography.caption.copyWith(color: AppColors.warning)),
                            ],
                          ),
                          Text(
                            amount == null ? l10n.costNotIncluded : money(amount),
                            style: amount == null
                                ? AppTypography.body.copyWith(color: AppColors.textSecondary)
                                : AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.s2),
                    if (canOpen)
                      Icon(
                        expanded ? Icons.expand_less : Icons.expand_more,
                        size: AppMetrics.icon,
                        color: AppColors.textSecondary,
                      )
                    else
                      const SizedBox(width: AppMetrics.icon),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.s1 + _groupIconBox + AppSpace.s3,
              AppSpace.s1,
              AppSpace.s6,
              AppSpace.s3,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in details)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.s2),
                    child: Text(line, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Khung xương của RD-64: khối tổng và các dòng nhóm.
class CostEstimateSkeleton extends StatelessWidget {
  const CostEstimateSkeleton({super.key});

  static const double _cardHeight = 190;

  @override
  Widget build(BuildContext context) {
    Widget block({double? width, required double height, required double radius}) => SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(radius)),
      ),
    );
    return Semantics(
      label: context.l10n.stateLoading,
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.all(AppSize.layoutGutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            block(height: _cardHeight, radius: AppRadius.lg),
            const SizedBox(height: AppSpace.s4),
            for (var i = 0; i < CostCategory.values.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                child: Row(
                  children: [
                    block(width: _groupIconBox, height: _groupIconBox, radius: AppRadius.md),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(child: block(height: AppSpace.s4, radius: AppRadius.sm)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
