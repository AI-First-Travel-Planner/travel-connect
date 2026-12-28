import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../data/rd13_data.dart';
import 'rd13_style.dart';

class RdPollCard extends StatelessWidget {
  const RdPollCard({
    super.key,
    required this.poll,
    required this.state,
    required this.onVote,
    required this.onClose,
    required this.onPut,
    required this.alreadyInPlan,
    this.compact = false,
    this.margin = const EdgeInsets.only(bottom: AppSpace.s4),
  });

  final Rd13Poll poll;
  final Rd13State state;
  final ValueChanged<int> onVote;
  final VoidCallback onClose;
  final VoidCallback onPut;
  final bool alreadyInPlan;
  final bool compact;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final done = poll.winner != null;
    final all = state.linkedCount;
    final sum = poll.totalVotes;
    return Container(
      margin: margin,
      padding: compact
          ? const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s4, AppSpace.s3, AppSpace.s3)
          : const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, AppSpace.s4),
      decoration: Rd13Style.card(shadows: AppShadows.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1),
            child: Text(
              poll.question,
              style: (compact ? AppTypography.titleMd : AppTypography.titleLg)
                  .copyWith(color: AppColors.textPrimary),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: AppSpace.s1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1),
            child: Text(
              done
                  ? L10n.rd13PollClosed
                  : sum < all
                      ? '${L10n.rd13Voted} $sum/$all ${L10n.rd13People}'
                      : L10n.rd13AllVoted,
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: AppSpace.s3),
          for (var k = 0; k < poll.options.length; k++) ...[
            _RdPollOption(
              name: poll.options[k],
              count: poll.count(k),
              total: sum,
              isMine: poll.votes[0] == k,
              isWinner: done && poll.winner == k,
              enabled: !done,
              voters: poll.votes.entries
                  .where((e) => e.value == k)
                  .map((e) => state.memberName(e.key))
                  .toList(),
              compact: compact,
              onTap: () => onVote(k),
            ),
            if (k < poll.options.length - 1) const SizedBox(height: AppSpace.s2),
          ],
          const SizedBox(height: AppSpace.s3),
          if (!done)
            AppButton(
              label: L10n.rd13ClosePoll,
              variant: AppButtonVariant.tonal,
              block: true,
              onPressed: sum == 0 ? null : onClose,
            )
          else if (alreadyInPlan)
            Row(
              children: [
                Icon(Icons.check_circle_outline, color: AppColors.success),
                const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: Text(
                    L10n.rd13AlreadyInPlan,
                    style: AppTypography.body.copyWith(color: AppColors.success),
                  ),
                ),
              ],
            )
          else
            AppButton(label: L10n.rd13PutInPlan, block: true, onPressed: onPut),
        ],
      ),
    );
  }
}

class _RdPollOption extends StatelessWidget {
  const _RdPollOption({
    required this.name,
    required this.count,
    required this.total,
    required this.isMine,
    required this.isWinner,
    required this.enabled,
    required this.voters,
    required this.compact,
    required this.onTap,
  });

  final String name;
  final int count;
  final int total;
  final bool isMine;
  final bool isWinner;
  final bool enabled;
  final List<String> voters;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : count / total;
    final thumbSize = compact ? 50.0 : 64.0;
    return Semantics(
      button: true,
      selected: isMine,
      enabled: enabled,
      label: name,
      child: Material(
        color: isWinner ? AppColors.success.withValues(alpha: 0.14) : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.md + 4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md + 4),
          onTap: enabled ? onTap : null,
          child: Stack(
            children: [
              Positioned.fill(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: ratio,
                    child: ColoredBox(
                      color: isWinner
                          ? AppColors.success.withValues(alpha: 0.18)
                          : AppColors.primaryContainer,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s2, AppSpace.s2, AppSpace.s4, AppSpace.s2),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 80),
                  child: Row(
                    children: [
                      SizedBox(
                        width: thumbSize,
                        height: thumbSize,
                        child: Rd13Style.placeThumb(name, size: thumbSize),
                      ),
                      const SizedBox(width: AppSpace.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              name,
                              style: (compact ? AppTypography.bodyMd : AppTypography.bodyLg)
                                  .copyWith(color: AppColors.textPrimary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              isWinner ? L10n.rd13Chosen : (isMine ? L10n.rd13YourPick : ''),
                              style: AppTypography.bodySm.copyWith(
                                color: isWinner ? AppColors.success : AppColors.primary,
                              ),
                              maxLines: 1,
                            ),
                            if (voters.isNotEmpty)
                              Text(
                                voters.join(', '),
                                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpace.s2),
                      Text('$count', style: AppTypography.numeralMd.copyWith(color: AppColors.textPrimary)),
                    ],
                  ),
                ),
              ),
              if (isMine)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary, width: 2),
                      borderRadius: BorderRadius.circular(AppRadius.md + 4),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
