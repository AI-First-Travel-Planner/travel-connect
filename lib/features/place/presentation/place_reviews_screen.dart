import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/saved/state/saved_controller.dart' show placeNotFoundCode;
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/place_review.dart';
import '../state/place_detail_controller.dart';
import '../state/place_review_controller.dart';
import '../state/place_review_list_controller.dart';
import 'rate_place_screen.dart';
import 'widgets/place_review_list.dart';
import 'widgets/place_review_section.dart';

/// Còn cách cuối danh sách dưới mức này thì tải trang sau (FR-T186-3).
const double _loadMoreExtent = 400;

/// Màn viết RD-06k: chấm lần đầu với [stars] sao, hoặc sửa [current].
void openRatePlace(
  BuildContext context, {
  required String placeId,
  required String placeName,
  required int stars,
  PlaceReview? current,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => RatePlaceScreen(placeId: placeId, placeName: placeName, stars: stars, current: current),
  ),
);

/// Màn "Đánh giá" của một nơi (TASK-186): tổng điểm, của mình, rồi của mọi người theo thứ tự máy chủ.
class PlaceReviewsScreen extends ConsumerStatefulWidget {
  const PlaceReviewsScreen({super.key, required this.placeId, required this.placeName});

  final String placeId;
  final String placeName;

  @override
  ConsumerState<PlaceReviewsScreen> createState() => _PlaceReviewsScreenState();
}

class _PlaceReviewsScreenState extends ConsumerState<PlaceReviewsScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Tải xong mà không thêm dòng nào thì số đo cuộn có thể không đổi và không có thông báo, nên tự kiểm lại.
  void _checkAfterLayout() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _scroll.hasClients) _loadIfNear(_scroll.position);
  });

  /// Trang sau vừa lỗi thì chờ người chạm Thử lại (§6 luật 4).
  bool _loadIfNear(ScrollMetrics metrics) {
    final provider = placeReviewListProvider(widget.placeId);
    if (ref.read(provider).list?.moreFailure == null && metrics.extentAfter < _loadMoreExtent) {
      ref.read(provider.notifier).loadMore();
    }
    return false;
  }

  /// Đọc lại cả danh sách, và điểm chung nếu đang thiếu (§4).
  void _retry() {
    ref.read(placeReviewListProvider(widget.placeId).notifier).reload();
    if (ref.read(placeReviewProvider(widget.placeId))?.overall == null) {
      ref.read(placeReviewProvider(widget.placeId).notifier).reread();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Không dùng `ref.listen`: lúc màn bị che nó vẫn chạy mà số đo cuộn thì cũ, thành tải nối đuôi tới hết danh sách.
    // `ref.watch` dừng khi bị che; hiện lại thì `TickerMode` đổi, dựng lại và kiểm bằng số đo mới.
    if (TickerMode.valuesOf(context).enabled) _checkAfterLayout();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: AppHeader(
                title: context.l10n.placeReviewsTitle,
                subtitle: widget.placeName,
                onBack: () => Navigator.of(context).maybePop(),
              ),
            ),
            Expanded(child: _content(context)),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final reviews = ref.watch(placeReviewProvider(widget.placeId));
    final state = ref.watch(placeReviewListProvider(widget.placeId));
    final interactions = ref.watch(communityInteractionsProvider);
    final utcNow = ref.watch(placeUtcNowProvider)();
    final list = state.list;
    final mine = reviews?.mine;
    final isWaiting = state.isReading || (list == null && state.failure == null);
    final rows = isWaiting || list == null
        ? const <PlaceReviewEntry>[]
        : visibleReviews(list.items, interactions, withMine: mine == null);

    if (!isWaiting && list != null && !list.hasMore && rows.isEmpty && mine == null) {
      return StateView.empty(message: context.l10n.placeReviewsEmpty);
    }

    final header = [
      if (reviews?.overall case PlaceReviewSummary(:final averageStars?, :final count)) ...[
        ReviewBlock(child: ReviewOverall(average: averageStars, count: count)),
        const ReviewBand(),
      ],
      if (mine != null) ...[
        ReviewBlock(
          title: context.l10n.placeReviewMine,
          child: MyReview(
            review: mine,
            utcNow: utcNow,
            onOpenAuthor: () =>
                ref.read(communityNavigatorProvider).openPerson(context, mine.author.accountId, isMe: true),
            onEdit: reviews!.isSending
                ? null
                : () => openRatePlace(
                    context,
                    placeId: widget.placeId,
                    placeName: widget.placeName,
                    stars: mine.stars,
                    current: mine,
                  ),
          ),
        ),
        const ReviewBand(),
      ],
    ];
    final footer = switch (state) {
      _ when isWaiting => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
      // Không đặt chiều cao cứng: chữ 130% hoặc có mã tham chiếu thì nút Thử lại sẽ khuất trong vùng cuộn của StateView.
      PlaceReviewListState(:final failure?) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 320),
        child: _failure(context, failure),
      ),
      PlaceReviewListState(list: PlaceReviewList(isLoadingMore: true)) => const Padding(
        padding: EdgeInsets.all(AppSpace.s4),
        child: Center(child: CircularProgressIndicator()),
      ),
      PlaceReviewListState(list: PlaceReviewList(:final moreFailure?)) => _MoreFailed(
        failure: moreFailure,
        onRetry: ref.read(placeReviewListProvider(widget.placeId).notifier).loadMore,
      ),
      _ => null,
    };

    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _loadIfNear(n.metrics),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => _loadIfNear(n.metrics),
        child: ListView.builder(
          controller: _scroll,
          padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + AppSpace.s4),
          itemCount: header.length + rows.length + (footer == null ? 0 : 1),
          itemBuilder: (context, index) {
            if (index < header.length) return header[index];
            final i = index - header.length;
            if (i >= rows.length) return footer!;
            return Padding(
              key: ValueKey(rows[i].id),
              padding: EdgeInsets.fromLTRB(AppSize.layoutGutter, i == 0 ? AppSpace.s4 : 0, AppSize.layoutGutter, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (i > 0) const ReviewDivider(),
                  PlaceReviewRow(entry: rows[i], utcNow: utcNow),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Nơi không còn thì hiện câu của máy chủ, như `_failure` của RD-06 (§7).
  Widget _failure(BuildContext context, Failure failure) {
    if (failure is ApiFailure && failure.code == placeNotFoundCode) {
      return StateView.empty(
        message: failure.displayMessage ?? context.l10n.stateErrorMessage,
        actionLabel: context.l10n.stateRetry,
        onAction: _retry,
      );
    }
    return StateView.failure(failure, onRetry: _retry);
  }
}

/// Trang sau đọc lỗi: các dòng đã có vẫn ở trên.
class _MoreFailed extends StatelessWidget {
  const _MoreFailed({required this.failure, required this.onRetry});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s2),
    child: Column(
      children: [
        Text(
          communityFailureText(context, failure),
          textAlign: TextAlign.center,
          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
        ),
        AppButton(label: context.l10n.stateRetry, variant: AppButtonVariant.text, onPressed: onRetry),
      ],
    ),
  );
}
