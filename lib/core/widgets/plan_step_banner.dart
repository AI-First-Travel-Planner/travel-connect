import '../design_system/tokens/app_dimens.dart';
import 'package:flutter/material.dart';

import '../../core/design_system/tokens/app_colors.dart';
import '../../core/design_system/tokens/app_typography.dart';
import '../../core/l10n/strings.dart';

class PlanStepBanner extends StatelessWidget {
  const PlanStepBanner({super.key, required this.step, required this.title});

  final int step;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, AppSpace.s2, 16, 0),
        child: Row(
          children: [
            Icon(Icons.auto_awesome, size: 18, color: AppColors.primary),
            const SizedBox(width: AppSpace.s2),
            Expanded(
              child: Text(
                '${L10n.planStep(step)} · $title',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySm.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
}
