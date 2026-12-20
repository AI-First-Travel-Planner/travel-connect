import 'package:flutter/material.dart';

import '../../core/l10n/l10n_context.dart';
import '../../core/design_system/tokens/app_colors.dart';
import '../../core/design_system/tokens/app_dimens.dart';
import '../../core/design_system/tokens/app_typography.dart';

/// Màn chưa xây trong UI v2: ghi mã màn RD và việc cần làm tiếp theo.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.code, required this.title, this.note});

  final String code;
  final String title;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.construction_outlined, size: 56, color: AppColors.textSecondary),
              const SizedBox(height: AppSpace.s4),
              Text('$code · $title', style: AppTypography.titleMd, textAlign: TextAlign.center),
              const SizedBox(height: AppSpace.s2),
              Text(context.l10n.notBuilt, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              if (note != null) ...[
                const SizedBox(height: AppSpace.s2),
                Text(note!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
