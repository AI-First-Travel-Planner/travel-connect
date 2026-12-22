import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';

/// Người đã chặn (RD-47 e/f). Prototype: `SCREEN.blocked` của `man-47.js`.
class BlockedPeopleScreen extends StatelessWidget {
  const BlockedPeopleScreen({super.key});

  static String handle(String name) => '@${name.toLowerCase().replaceAll(' ', '')}';

  void _unblock(BuildContext context, String name) {
    final state = AppScope.of(context);
    state.unblock(name);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${L10n.privacyBlockedToast} $name'),
        action: SnackBarAction(label: L10n.undo, onPressed: () => state.block(name)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final people = state.blocked.toList();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(title: L10n.privacyBlockedTitle, onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: people.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppMascot(size: 132),
                          const SizedBox(height: 12),
                          Text(L10n.privacyBlockedNone, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                        ],
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: AppSpace.s6),
                      children: [
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (var i = 0; i < people.length; i++) ...[
                                if (i > 0) Divider(height: 1, thickness: 1, color: AppColors.border.withValues(alpha: 0.16)),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s1, AppSpace.s3, AppSpace.s1),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: AppRowLayout(
                                          title: Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 22,
                                                backgroundColor: AppColors.surfaceVariant,
                                                child: Text(
                                                  people[i].characters.first,
                                                  style: AppTypography.bodyMd.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: AppSpace.s3),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Text(people[i], style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                                                    Text(
                                                      handle(people[i]),
                                                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      AppButton(
                                        label: L10n.privacyUnblock,
                                        variant: AppButtonVariant.secondary,
                                        onPressed: () => _unblock(context, people[i]),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s3, AppSize.layoutGutter, 0),
                          child: Text(
                            L10n.privacyBlockedNote,
                            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
