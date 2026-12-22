import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';

/// Tấm chọn ai xem được một chuyến (`SEE14` của prototype, RD-14).
class PrivacySheet extends StatelessWidget {
  const PrivacySheet({super.key, required this.current, required this.city, required this.onPick});

  final TripPrivacy current;
  final String city;
  final ValueChanged<TripPrivacy> onPick;

  @override
  Widget build(BuildContext context) {
    final options = [
      (TripPrivacy.me, Icons.lock_outline, L10n.mePrivate, L10n.mePrivacyMeHint),
      (TripPrivacy.link, Icons.link, L10n.meLinkOnly, L10n.mePrivacyLinkHint),
      (TripPrivacy.all, Icons.public, L10n.mePublic, L10n.mePrivacyAllHint),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, AppSpace.s2, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(L10n.meWhoSees(city), style: AppTypography.titleMd)),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: AppSpace.s2),
          for (final (value, icon, title, hint) in options)
            Semantics(
              selected: value == current,
              button: true,
              child: InkWell(
                onTap: () {
                  onPick(value);
                  Navigator.pop(context);
                },
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle),
                        child: Icon(icon, color: AppColors.primary),
                      ),
                      const SizedBox(width: AppSpace.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(title, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
                            Text(hint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      if (value == current)
                        Icon(Icons.check_circle, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
