import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart' show AppMetrics, AppShadows;
import 'message_menu.dart' show BubbleAnchor;

/// Bề ngang tối đa của bong bóng, theo prototype (`.ms03`).
const double _maxWidth = 282;

/// Tin đang gửi mờ đi.
const double _sendingOpacity = 0.6;

/// Độ đậm của dòng trích so với chữ của bong bóng; thấp hơn thì chữ trắng trên nền `primary` không đủ tương phản 4,5.
const double _quoteAlpha = 0.85;

/// Bong bóng một tin (RD-03g): của mình bên phải, của người kia bên trái.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.lines,
    required this.semanticsLabel,
    required this.mine,
    this.lastOfRun = true,
    this.recalled = false,
    this.sending = false,
    this.announce = false,
    this.quote,
    this.hearts = 0,
    this.anchor,
    this.onOpenMenu,
  });

  /// Từng đoạn chữ, hiện nguyên văn.
  final List<String> lines;

  /// Cả câu trình đọc màn hình đọc, gồm người gửi và giờ.
  final String semanticsLabel;
  final bool mine;

  /// Tin cuối của một loạt có góc nhỏ phía người gửi.
  final bool lastOfRun;
  final bool recalled;

  /// Đang chờ máy chủ nhận hoặc thu hồi.
  final bool sending;

  /// Tin vừa tới: trình đọc màn hình đọc lên.
  final bool announce;

  /// Dòng trích tin được trả lời.
  final String? quote;
  final int hearts;

  /// Chỗ để menu bám theo.
  final BubbleAnchor? anchor;

  /// `null` là tin không có menu.
  final VoidCallback? onOpenMenu;

  BorderRadius get borderRadius {
    const round = Radius.circular(AppRadius.md);
    final tail = lastOfRun ? const Radius.circular(AppRadius.sm / 2) : round;
    return BorderRadius.only(
      topLeft: round,
      topRight: round,
      bottomLeft: mine ? round : tail,
      bottomRight: mine ? tail : round,
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = recalled ? AppColors.textMuted : (mine ? AppColors.onPrimary : AppColors.textPrimary);
    final style = (recalled ? AppTypography.bodyMd : AppTypography.body).copyWith(color: color);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Semantics(
        container: true,
        liveRegion: announce,
        label: semanticsLabel,
        button: onOpenMenu == null ? null : true,
        onTap: onOpenMenu,
        onTapHint: onOpenMenu == null ? null : context.l10n.chatMessageHint,
        excludeSemantics: true,
        child: Opacity(
          opacity: sending ? _sendingOpacity : 1,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Builder(
                builder: (context) {
                  anchor?.attach(context);
                  return GestureDetector(
                    onTap: onOpenMenu,
                    child: Container(
                      // Tin một chữ cũng đủ vùng chạm.
                      constraints: const BoxConstraints(
                        minWidth: AppSize.touchMin,
                        minHeight: AppSize.touchMin,
                        maxWidth: _maxWidth,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
                      decoration: recalled
                          ? BoxDecoration(
                              border: Border.all(color: AppColors.border, width: 1.5),
                              borderRadius: borderRadius,
                            )
                          : BoxDecoration(
                              color: mine ? AppColors.primary : AppColors.surface,
                              borderRadius: borderRadius,
                              boxShadow: mine ? null : AppShadows.card,
                            ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (quote case final quote?) _Quote(text: quote, color: color.withValues(alpha: _quoteAlpha)),
                          for (final line in lines) Text(line, style: style),
                        ],
                      ),
                    ),
                  );
                },
              ),
              // Lấn xuống khoảng trống giữa hai tin nên chiều cao của dòng không đổi.
              if (hearts > 0) Positioned(right: AppSpace.s2, bottom: -AppSpace.s2, child: _Hearts(count: hearts)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Quote extends StatelessWidget {
  const _Quote({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: AppSpace.s1),
        padding: const EdgeInsets.only(left: AppSpace.s2),
        decoration: BoxDecoration(border: Border(left: BorderSide(color: color, width: 3))),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySm.copyWith(color: color),
        ),
      );
}

/// Viên tim ở góc bong bóng, không bấm được. Một tim thì không có số.
class _Hearts extends StatelessWidget {
  const _Hearts({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppMetrics.pill),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.heartFill, size: 16, color: AppColors.error),
              if (count > 1) ...[
                const SizedBox(width: AppSpace.s1),
                Text(
                  '$count',
                  style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w700),
                ),
              ],
            ],
          ),
        ),
      );
}

/// Dòng dưới một tin trên máy: đang gửi, hoặc chưa gửi được kèm lý do và "Gửi lại".
class PendingStatus extends StatelessWidget {
  const PendingStatus({super.key, required this.sending, this.reason, this.onResend});

  final bool sending;

  /// Câu của máy chủ, nếu có.
  final String? reason;
  final VoidCallback? onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (sending) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpace.s1),
        child: Align(
          alignment: Alignment.centerRight,
          child: Text(l10n.chatSending, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ),
      );
    }
    final style = AppTypography.caption.copyWith(color: AppColors.error);
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const SizedBox(height: AppSpace.s1),
            Semantics(
              container: true,
              liveRegion: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(child: Icon(AppIcons.warning, size: 18, color: AppColors.error)),
                  const SizedBox(width: AppSpace.s1),
                  Flexible(
                    child: Text(
                      reason == null ? l10n.chatSendFailed : l10n.chatSendFailedReason(reason!),
                      style: style,
                    ),
                  ),
                ],
              ),
            ),
            if (onResend != null)
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(AppSize.touchMin, AppSize.touchMin)),
                onPressed: onResend,
                child: Text(l10n.chatResend),
              ),
          ],
        ),
      ),
    );
  }
}
