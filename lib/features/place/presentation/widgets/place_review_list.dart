import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/community_sheets.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/shared/community/state/community_interactions.dart';
import '../../../../core/shared/community/state/community_providers.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/place_review.dart';
import 'place_review_section.dart';

/// Số đánh giá hiện ngay trên trang (FR-T186-2).
const int _previewCount = 3;
const int _clampedLines = 3;

/// Đánh giá còn được hiện: bỏ ngay người vừa chặn, không chờ đọc lại (§6 luật 9). [withMine] `false` khi đánh giá của
/// mình đã có khối riêng.
List<PlaceReviewEntry> visibleReviews(
  List<PlaceReviewEntry> items,
  CommunityInteractions interactions, {
  required bool withMine,
}) => [
  for (final entry in items)
    if (entry.isMine ? withMine : !interactions.isBlocked(entry.review.author.accountId)) entry,
];

/// Khối "Đánh giá" trên RD-06: ba cái mới nhất của người khác. Không có ai thì nơi gọi không dựng khối này.
class PlaceReviewPreview extends StatelessWidget {
  const PlaceReviewPreview({
    super.key,
    required this.others,
    required this.total,
    required this.utcNow,
    required this.onShowAll,
  });

  final List<PlaceReviewEntry> others;

  /// `pagination.total`, tính cả đánh giá của mình.
  final int total;
  final DateTime utcNow;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = others.take(_previewCount).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReviewBlock(
          title: l10n.placeReviewsTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, entry) in shown.indexed) ...[
                if (i > 0) const ReviewDivider(),
                PlaceReviewRow(key: ValueKey(entry.id), entry: entry, utcNow: utcNow),
              ],
              if (others.length > _previewCount) ...[
                const SizedBox(height: AppSpace.s3),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size.fromHeight(AppSize.touchMin),
                    side: BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                  ),
                  onPressed: onShowAll,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          l10n.placeReviewsMore(total),
                          textAlign: TextAlign.center,
                          style: AppTypography.label,
                        ),
                      ),
                      const SizedBox(width: AppSpace.s2),
                      const ExcludeSemantics(child: Icon(AppIcons.caretRight, size: 20)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const ReviewBand(),
      ],
    );
  }
}

/// Đường ngăn giữa hai đánh giá.
class ReviewDivider extends StatelessWidget {
  const ReviewDivider({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
    child: ColoredBox(color: AppColors.border, child: const SizedBox(height: 1)),
  );
}

/// Một đánh giá trong danh sách. Của mình thì không có ba chấm và chạm tên mở Trang cá nhân.
class PlaceReviewRow extends ConsumerWidget {
  const PlaceReviewRow({super.key, required this.entry, required this.utcNow});

  final PlaceReviewEntry entry;
  final DateTime utcNow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final review = entry.review;
    final author = review.author;
    return ReviewTile(
      review: review,
      utcNow: utcNow,
      onOpenAuthor: () =>
          ref.read(communityNavigatorProvider).openPerson(context, author.accountId, isMe: entry.isMine),
      trailing: entry.isMine
          ? null
          : AppIconButton(
              icon: AppIcons.dotsThree,
              label: context.l10n.placeReviewOptions(author.displayName),
              onPressed: () => _openOptions(context, ref, author),
            ),
      content: switch (review.content) {
        final content? => _ClampedText(content),
        null => null,
      },
    );
  }

  /// Dòng này có thể đã rời cây khi tấm đóng hoặc báo cáo xong (danh sách đọc lại), nên mọi thứ cần sau đó lấy trước.
  static Future<void> _openOptions(BuildContext context, WidgetRef ref, AuthorRef author) async {
    final host = Navigator.of(context).context;
    final root = rootMessengerOf(context);
    final route = ModalRoute.of(context)!;
    final l10n = context.l10n;
    final navigator = ref.read(communityNavigatorProvider);
    final interactions = ref.read(communityInteractionsProvider.notifier);

    final option = await showAppSheet<_Option>(context: context, child: _OptionsSheet(name: author.displayName));
    if (option == null || !host.mounted || !route.isActive) return;
    if (option == _Option.view) return navigator.openPerson(host, author.accountId);

    final reason = await showReportSheet(
      host,
      title: l10n.personReportTitle(author.displayName),
      subtitle: l10n.personReportSubtitle,
    );
    if (reason == null) return;
    final sameSession = interactions.sessionGuard();
    final failure = await interactions.report(ReportTarget.account, author.accountId, reason);
    if (failure != null) return showCommunityFailure(root, failure);
    // Rời màn rồi thì không báo đã gửi, như trang người khác (RD-08).
    if (host.mounted && route.isActive && sameSession()) showCommunitySnack(host, l10n.communityReportSent);
  }
}

enum _Option { view, report }

/// Tấm ba chấm. Không dùng `CommunitySheet` vì export không có câu phụ và mỗi dòng có icon (§4).
class _OptionsSheet extends StatelessWidget {
  const _OptionsSheet({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: AppSpace.s2, bottom: AppSpace.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: AppSize.layoutGutter, right: AppSpace.s2),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.placeReviewOptionsTitle(name),
                        style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                  ),
                  Semantics(
                    container: true,
                    child: AppIconButton(
                      icon: AppIcons.x,
                      label: l10n.communityClose,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
            _OptionRow(
              icon: AppIcons.navMe,
              label: l10n.placeReviewViewAuthor(name),
              onTap: () => Navigator.of(context).pop(_Option.view),
            ),
            _OptionRow(
              icon: AppIcons.flag,
              label: l10n.placeReviewReportAuthor(name),
              onTap: () => Navigator.of(context).pop(_Option.report),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s2),
            child: Row(
              children: [
                ExcludeSemantics(child: Icon(icon, color: AppColors.textSecondary)),
                const SizedBox(width: AppSpace.s3),
                Expanded(child: Text(label, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary))),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Lời đánh giá, dài hơn ba dòng thì cắt và có "Xem thêm" (AC-T186-8). Đã mở thì giữ mở khi cuộn qua lại.
class _ClampedText extends StatefulWidget {
  const _ClampedText(this.text);

  final String text;

  @override
  State<_ClampedText> createState() => _ClampedTextState();
}

class _ClampedTextState extends State<_ClampedText> with AutomaticKeepAliveClientMixin {
  bool _expanded = false;

  @override
  bool get wantKeepAlive => _expanded;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final style = AppTypography.bodyMd.copyWith(color: AppColors.textPrimary);
    if (_expanded) return Text(widget.text, style: style);
    return LayoutBuilder(
      builder: (context, constraints) {
        // `Text` tự đổi sang chữ đậm khi máy bật; đo bằng kiểu khác thì lời bị cắt mà không có "Xem thêm".
        final bold = MediaQuery.boldTextOf(context) ? const TextStyle(fontWeight: FontWeight.bold) : null;
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: DefaultTextStyle.of(context).style.merge(style).merge(bold)),
          maxLines: _clampedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.maybeLocaleOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final isLong = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.text, maxLines: _clampedLines, overflow: TextOverflow.ellipsis, style: style),
            if (isLong)
              Semantics(
                container: true,
                button: true,
                child: InkWell(
                  onTap: () {
                    setState(() => _expanded = true);
                    updateKeepAlive();
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppSize.touchMin, minWidth: AppSize.touchMin),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(
                        context.l10n.placeReviewExpand,
                        style: AppTypography.label.copyWith(color: AppColors.primary),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
