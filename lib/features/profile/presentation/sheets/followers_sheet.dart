import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/me_profile.dart';
import '../../../../core/widgets/app_widgets.dart';

/// Tấm người theo dõi / đang theo dõi (`OVER.fans36`).
class FollowersSheet extends StatelessWidget {
  const FollowersSheet({super.key, required this.following, required this.profile, required this.onToggle});

  final bool following;
  final MeProfile profile;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final names = following ? profile.following.toList() : profile.followers;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, AppSpace.s2, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  following ? L10n.meFollowingTitle : L10n.meFollowersTitle,
                  style: AppTypography.titleMd,
                ),
              ),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          if (names.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s2),
              child: Text(
                following ? L10n.meNoFollowing : L10n.meNoFollowers,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: names.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final name = names[i];
                  final on = profile.following.contains(name);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.surfaceVariant,
                          child: Text(
                            initials(name),
                            style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                        ),
                        const SizedBox(width: AppSpace.s3),
                        Expanded(child: Text(name, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600))),
                        AppButton(
                          label: on ? L10n.meFollowingLabel : (following ? L10n.meFollow : L10n.meFollowAgain),
                          variant: on ? AppButtonVariant.tonal : AppButtonVariant.primary,
                          onPressed: () => onToggle(name),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  /// Chữ đầu của hai từ cuối trong tên.
  static String initials(String name) =>
      name.trim().split(RegExp(r'\s+')).map((w) => w.characters.first.toUpperCase()).join();
}
