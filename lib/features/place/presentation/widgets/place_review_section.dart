import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/place_review.dart';
import '../../state/place_review_controller.dart';

/// Thời gian viết, làm tròn xuống (TASK-184 §6 luật 9). Giờ máy chậm hơn máy chủ thì coi như vừa viết.
String reviewTimeLabel(AppLocalizations l10n, DateTime now, DateTime createdAt) {
  final ago = now.difference(createdAt);
  if (ago.inMinutes < 1) return l10n.placeReviewJustNow;
  if (ago.inHours < 1) return l10n.placeReviewMinutesAgo(ago.inMinutes);
  if (ago.inDays < 1) return l10n.placeReviewHoursAgo(ago.inHours);
  if (ago.inDays < 7) return l10n.placeReviewDaysAgo(ago.inDays);
  if (ago.inDays < 30) return l10n.placeReviewWeeksAgo(ago.inDays ~/ 7);
  if (ago.inDays < 365) return l10n.placeReviewMonthsAgo(ago.inDays ~/ 30);
  return l10n.placeReviewYearsAgo(ago.inDays ~/ 365);
}

/// Phần đánh giá trên RD-06: tổng điểm, rồi lời mời chấm hoặc đánh giá của mình (FR-T184-3).
class PlaceReviewSection extends StatelessWidget {
  const PlaceReviewSection({
    super.key,
    required this.reviews,
    required this.utcNow,
    required this.onRate,
    required this.onEdit,
    required this.onOpenMine,
  });

  final PlaceReviews reviews;
  final DateTime utcNow;
  final ValueChanged<int> onRate;
  final ValueChanged<PlaceReview> onEdit;

  /// Chạm tên mình: mở Trang cá nhân (TASK-186 FR-T186-4).
  final ValueChanged<PlaceReview> onOpenMine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final overall = reviews.overall;
    final average = overall?.averageStars;
    final mine = reviews.mine;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ReviewBand(),
        if (overall != null && average != null) ...[
          ReviewBlock(title: l10n.placeReviewOverall, child: ReviewOverall(average: average, count: overall.count)),
          const ReviewBand(),
        ],
        if (mine == null)
          ReviewBlock(
            title: l10n.placeReviewInvite,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.placeReviewInviteHint,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpace.s2),
                ReviewStarPicker(value: null, spread: true, onChanged: reviews.isSending ? null : onRate),
              ],
            ),
          )
        else
          ReviewBlock(
            title: l10n.placeReviewMine,
            child: MyReview(
              review: mine,
              utcNow: utcNow,
              onOpenAuthor: () => onOpenMine(mine),
              onEdit: reviews.isSending ? null : () => onEdit(mine),
            ),
          ),
        const ReviewBand(),
      ],
    );
  }
}

/// Dải ngăn giữa các khối đánh giá.
class ReviewBand extends StatelessWidget {
  const ReviewBand({super.key});

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: AppColors.surfaceVariant, child: const SizedBox(height: AppSpace.s2));
}

/// Một khối đánh giá, có thể không có tiêu đề.
class ReviewBlock extends StatelessWidget {
  const ReviewBlock({super.key, this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    // Không tách thì tiêu đề và chữ của mọi đánh giá trong khối gộp thành một câu dài.
    container: true,
    explicitChildNodes: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title case final title?) ...[
            Semantics(
              header: true,
              child: Text(title, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
            ),
            const SizedBox(height: AppSpace.s1),
          ],
          child,
        ],
      ),
    ),
  );
}

/// Điểm trung bình chữ lớn, hàng sao, số lượt.
class ReviewOverall extends StatelessWidget {
  const ReviewOverall({super.key, required this.average, required this.count});

  final double average;
  final int count;

  @override
  Widget build(BuildContext context) {
    final score = average.toStringAsFixed(1);
    return Row(
      children: [
        // Hàng sao bên cạnh đã đọc điểm, không đọc hai lần.
        ExcludeSemantics(
          child: Text(score, style: AppTypography.numeral.copyWith(color: AppColors.textPrimary)),
        ),
        const SizedBox(width: AppSpace.s4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReviewStars(value: average, label: score, size: 20),
              const SizedBox(height: AppSpace.s1),
              Text(
                context.l10n.placeReviewCount(count),
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Đánh giá của bạn": như một đánh giá thường, thêm nút sửa.
class MyReview extends StatelessWidget {
  const MyReview({
    super.key,
    required this.review,
    required this.utcNow,
    required this.onOpenAuthor,
    required this.onEdit,
  });

  final PlaceReview review;
  final DateTime utcNow;
  final VoidCallback onOpenAuthor;

  /// `null` là khoá.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) => ReviewTile(
    review: review,
    utcNow: utcNow,
    onOpenAuthor: onOpenAuthor,
    trailing: AppIconButton(icon: AppIcons.notePencil, label: context.l10n.placeReviewEdit, onPressed: onEdit),
    content: switch (review.content) {
      final content? => Text(content, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
      null => null,
    },
  );
}

/// Một đánh giá: ảnh và tên (chạm mở trang người viết), nút bên phải, số sao, thời gian viết, lời nếu có.
class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.review,
    required this.utcNow,
    required this.onOpenAuthor,
    this.trailing,
    this.content,
  });

  final PlaceReview review;
  final DateTime utcNow;
  final VoidCallback onOpenAuthor;
  final Widget? trailing;
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final author = review.author;
    return Semantics(
      // Tên, số sao, thời gian, lời đọc lần lượt trong cùng một đánh giá, không lẫn sang người khác.
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  button: true,
                  label: author.displayName,
                  excludeSemantics: true,
                  onTap: onOpenAuthor,
                  child: InkWell(
                    onTap: onOpenAuthor,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                      child: Row(
                        children: [
                          CommunityAvatar(name: author.displayName, photo: author.avatar),
                          const SizedBox(width: AppSpace.s3),
                          Expanded(
                            child: Text(
                              author.displayName,
                              style: AppTypography.label.copyWith(color: AppColors.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Không tách thì nút gộp với tên, sao, lời thành một nút lớn cho trình đọc màn hình.
              if (trailing case final trailing?) Semantics(container: true, child: trailing),
            ],
          ),
          const SizedBox(height: AppSpace.s1),
          Wrap(
            spacing: AppSpace.s2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ReviewStars(value: review.stars.toDouble(), label: '${review.stars}'),
              Text(
                reviewTimeLabel(l10n, utcNow, review.createdAt),
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          if (content case final content?) ...[const SizedBox(height: AppSpace.s1), content],
        ],
      ),
    );
  }
}

/// Hàng năm sao chỉ để xem, tô theo điểm lẻ: 4.3 tô 86%. Trình đọc màn hình nghe "[label] sao".
class ReviewStars extends StatelessWidget {
  const ReviewStars({super.key, required this.value, required this.label, this.size = 16});

  final double value;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    Widget row(Color color) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (var i = 0; i < 5; i++) Icon(AppIcons.starFill, size: size, color: color)],
    );
    return Semantics(
      // Đứng riêng, không gộp vào chữ xung quanh.
      container: true,
      label: context.l10n.placeReviewStars(label),
      excludeSemantics: true,
      child: Stack(
        children: [
          row(AppColors.border),
          ClipRect(
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: (value / 5).clamp(0, 1),
              child: row(AppColors.warning),
            ),
          ),
        ],
      ),
    );
  }
}

/// Năm sao để chấm, mỗi sao một nút (`RatingInput` ở MASTER §4). [onChanged] `null` là khoá.
class ReviewStarPicker extends StatelessWidget {
  const ReviewStarPicker({super.key, required this.value, required this.onChanged, this.spread = false});

  final int? value;
  final ValueChanged<int>? onChanged;

  /// Trải hết bề ngang thay vì gom ở giữa.
  final bool spread;

  @override
  Widget build(BuildContext context) {
    final chosen = value ?? 0;
    final change = onChanged;
    return Row(
      mainAxisAlignment: spread ? MainAxisAlignment.spaceAround : MainAxisAlignment.center,
      children: [
        for (var n = 1; n <= 5; n++)
          Semantics(
            container: true,
            button: true,
            enabled: change != null,
            selected: n == chosen,
            label: context.l10n.placeReviewStars('$n'),
            excludeSemantics: true,
            onTap: change == null ? null : () => change(n),
            child: InkResponse(
              onTap: change == null ? null : () => change(n),
              radius: AppSize.touchMin / 2,
              child: SizedBox(
                width: 56,
                height: AppSize.touchMin,
                child: Icon(
                  n <= chosen ? AppIcons.starFill : AppIcons.star,
                  size: 32,
                  color: n <= chosen ? AppColors.warning : AppColors.textSecondary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
