import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../data/expense_models.dart';
import 'rd54_widgets.dart';

class Rd54CameraScreen extends StatelessWidget {
  const Rd54CameraScreen({super.key, required this.onSnap, required this.onPick, required this.onClose});

  final VoidCallback onSnap;
  final VoidCallback onPick;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.textPrimary,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: onClose,
                icon: Icon(Icons.close, color: AppColors.onPrimary),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s6, vertical: AppSpace.s2),
                child: Rd54Widgets.cameraFrame(
                  FittedBox(fit: BoxFit.scaleDown, child: Rd54Widgets.paper(Rd22Catalog.bills.first, large: true)),
                  scanning: false,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
              child: Text(
                L10n.rd54CameraHint,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(color: AppColors.onPrimary),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, 0, AppSpace.s5, AppSpace.s6),
              child: Row(
                children: [
                  IconButton(
                    onPressed: onPick,
                    icon: Icon(Icons.photo_library_outlined, color: AppColors.onPrimary),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: onSnap,
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.onPrimary,
                        border: Border.all(color: AppColors.textPrimary, width: 5),
                        boxShadow: [BoxShadow(color: AppColors.onPrimary.withValues(alpha: 0.6), blurRadius: 8)],
                      ),
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
