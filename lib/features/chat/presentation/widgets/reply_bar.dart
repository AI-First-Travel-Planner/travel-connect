import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/app_widgets.dart';

/// Thanh trên ô nhập khi đang trả lời một tin (RD-03i).
class ReplyBar extends StatelessWidget {
  const ReplyBar({super.key, required this.name, required this.text, required this.onStop});

  /// Người gửi tin được trả lời.
  final String name;

  /// Nội dung tin được trả lời.
  final String text;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(left: AppSize.layoutGutter, right: AppSpace.s3, top: AppSpace.s1),
      child: Container(
        padding: const EdgeInsets.only(left: AppSpace.s3),
        decoration: BoxDecoration(border: Border(left: BorderSide(color: AppColors.primary, width: 3))),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                container: true,
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.commentReplyingTo(name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            AppIconButton(icon: AppIcons.x, label: l10n.commentStopReply, onPressed: onStop),
          ],
        ),
      ),
    );
  }
}
