import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/place_image.dart';
import '../../data/expense_models.dart';

abstract final class Rd54Widgets {
  static Widget paper(Rd54Bill bill, {bool large = false}) {
    final scale = large ? 1.0 : 0.9;
    return Transform.rotate(
      angle: -math.pi / 90,
      child: Container(
        width: (15 * 15 * scale).toDouble(),
        padding: EdgeInsets.all(14 * scale),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          boxShadow: AppShadows.dialog,
        ),
        child: DefaultTextStyle.merge(
          style: AppTypography.paper.copyWith(color: AppColors.textPrimary),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                bill.seller,
                textAlign: TextAlign.center,
                style: AppTypography.paperTitle.copyWith(color: AppColors.textPrimary),
              ),
              Text(
                dayMonthYear(bill.date),
                textAlign: TextAlign.center,
                style: AppTypography.paperHead.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpace.s2),
              for (final line in bill.lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(line.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: AppSpace.s2),
                      Text(line.amount == null ? '______' : money(line.amount!)),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpace.s2),
              Container(
                padding: const EdgeInsets.only(top: AppSpace.s2),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border, width: 1)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(L10n.rd54Total, style: AppTypography.paperSummary.copyWith(color: AppColors.textPrimary)),
                    Text(
                      bill.amount == null ? '______' : money(bill.amount!),
                      style: AppTypography.paperSummary.copyWith(color: AppColors.textPrimary),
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

  static Widget receiptThumb(int image, {double height = 132, bool large = false}) {
    final key = Rd22Catalog.photoKey(image);
    final index = image - 1;
    final bill = index >= 0 && index < Rd22Catalog.bills.length && Rd22Catalog.shots[index] is int
        ? Rd22Catalog.bills[Rd22Catalog.shots[index] as int]
        : null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(large ? AppRadius.card : AppRadius.lg),
      child: Container(
        width: double.infinity,
        height: height,
        alignment: Alignment.center,
        color: AppColors.surfaceVariant,
        child: bill != null
            ? FittedBox(
                fit: BoxFit.scaleDown,
                child: paper(bill, large: large),
              )
            : PlaceImage(name: key, width: double.infinity, height: height),
      ),
    );
  }

  static Widget cameraFrame(Widget child, {required bool scanning}) {
    return Stack(
      alignment: Alignment.center,
      children: [
        child,
        if (scanning)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Container(
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.warning,
                boxShadow: [BoxShadow(color: AppColors.warning.withValues(alpha: 0.4), blurRadius: 24)],
              ),
            ),
          ),
        Positioned(left: 0, top: 0, child: _Corner(top: true, left: true)),
        Positioned(right: 0, top: 0, child: _Corner(top: true, left: false)),
        Positioned(right: 0, bottom: 0, child: _Corner(top: false, left: false)),
        Positioned(left: 0, bottom: 0, child: _Corner(top: false, left: true)),
      ],
    );
  }

  static Widget noteBanner({
    required Rd22Draft draft,
    required VoidCallback onUseAmount,
  }) {
    final scan = draft.scan;
    if (scan == null) return const SizedBox.shrink();
    final alt = scan.amount != null && draft.amount != scan.amount;
    final ask = scan.amount == null && draft.amount == 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s3),
      child: Container(
        padding: const EdgeInsets.all(AppSpace.s3),
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(ask ? Icons.warning_amber_rounded : Icons.auto_awesome, color: AppColors.onPrimaryContainer),
                const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ask
                            ? L10n.rd54NoAmount
                            : alt
                                ? L10n.rd54BillAmount(money(scan.amount!))
                                : L10n.rd54Filled,
                        style: AppTypography.bodyMd.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.onPrimaryContainer,
                        ),
                      ),
                      Text(
                        ask
                            ? L10n.rd54NoAmountBody
                            : alt
                                ? L10n.rd54DifferentBody
                                : L10n.rd54FilledBody,
                        style: AppTypography.bodySm.copyWith(color: AppColors.onPrimaryContainer),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (alt) ...[
              const SizedBox(height: AppSpace.s2),
              AppButton(
                label: L10n.rd54UseBillAmount,
                variant: AppButtonVariant.secondary,
                block: true,
                onPressed: onUseAmount,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  const _Corner({required this.top, required this.left});

  final bool top;
  final bool left;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        border: Border(
          top: top ? BorderSide(color: AppColors.onPrimary, width: 4) : BorderSide.none,
          bottom: !top ? BorderSide(color: AppColors.onPrimary, width: 4) : BorderSide.none,
          left: left ? BorderSide(color: AppColors.onPrimary, width: 4) : BorderSide.none,
          right: !left ? BorderSide(color: AppColors.onPrimary, width: 4) : BorderSide.none,
        ),
        borderRadius: BorderRadius.only(
          topLeft: top && left ? const Radius.circular(14) : Radius.zero,
          topRight: top && !left ? const Radius.circular(14) : Radius.zero,
          bottomRight: !top && !left ? const Radius.circular(14) : Radius.zero,
          bottomLeft: !top && left ? const Radius.circular(14) : Radius.zero,
        ),
      ),
    );
  }
}
