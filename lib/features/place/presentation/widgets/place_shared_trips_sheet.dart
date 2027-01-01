import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/result/failure.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/state_view.dart';
import '../../state/place_shared_trips_controller.dart';

/// Còn cách cuối danh sách dưới mức này thì tải trang sau (TASK-185 §11 D2).
const double _loadMoreExtent = 400;

/// Dòng gạch chân "Có trong {n} lịch trình" ở đầu trang RD-06.
class PlaceSharedTripsLine extends StatelessWidget {
  const PlaceSharedTripsLine({super.key, required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.placeSharedTripsCount(count);
    return Semantics(
      container: true,
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Row(
            children: [
              Icon(AppIcons.path, size: 18, color: AppColors.primary),
              const SizedBox(width: AppSpace.s1),
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.label.copyWith(
                    color: AppColors.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              Icon(AppIcons.caretRight, size: 16, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tấm "Lịch trình công khai" (RD-06l). Trả về `id` của chuyến vừa chạm, `null` là đóng tấm.
Future<String?> showPlaceSharedTripsSheet(BuildContext context, String placeId) =>
    showAppSheet<String>(context: context, child: _PlaceSharedTripsSheet(placeId: placeId));

class _PlaceSharedTripsSheet extends ConsumerWidget {
  const _PlaceSharedTripsSheet({required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Đọc lại mà không còn chuyến nào thì tự đóng (§4).
    ref.listen(placeSharedTripsProvider(placeId), (_, next) {
      if (next.isReading || next.list?.total != 0) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      route.isCurrent ? Navigator.of(context).pop() : Navigator.of(context).removeRoute(route);
    });
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSpace.s2, AppSpace.s2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.placeSharedTripsTitle,
                        style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                    Text(
                      l10n.placeSharedTripsHint,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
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
        Flexible(child: _content(context, ref)),
      ],
    );
  }

  Widget _content(BuildContext context, WidgetRef ref) {
    final provider = placeSharedTripsProvider(placeId);
    final trips = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final bottom = MediaQuery.paddingOf(context).bottom + AppSpace.s4;
    if (trips.failure case final failure? when !trips.isReading) {
      // `StateView` chiếm hết chỗ được cho nên giới hạn chiều cao; chữ lớn thì cuộn bên trong.
      return Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: SizedBox(height: 320, child: StateView.failure(failure, onRetry: controller.reload)),
      );
    }
    final list = trips.list;
    if (trips.isReading || list == null) {
      return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
    }

    return _TripList(
      list: list,
      latest: () => ref.read(provider).list,
      onLoadMore: controller.loadMore,
      bottomPadding: bottom,
    );
  }
}

/// Danh sách các chuyến, tải tiếp khi còn cách cuối dưới [_loadMoreExtent].
class _TripList extends StatefulWidget {
  const _TripList({required this.list, required this.latest, required this.onLoadMore, required this.bottomPadding});

  final PlaceSharedTripList list;

  /// Trạng thái mới nhất, vì thông báo cuộn có thể tới trước khi danh sách dựng lại.
  final PlaceSharedTripList? Function() latest;
  final VoidCallback onLoadMore;
  final double bottomPadding;

  @override
  State<_TripList> createState() => _TripListState();
}

class _TripListState extends State<_TripList> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _checkAfterLayout();
  }

  @override
  void didUpdateWidget(_TripList old) {
    super.didUpdateWidget(old);
    // Tải xong mà không thêm dòng nào thì số đo cuộn có thể không đổi và không có thông báo, nên tự kiểm lại.
    if (!identical(old.list, widget.list)) _checkAfterLayout();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _checkAfterLayout() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _scroll.hasClients) _loadIfNear(_scroll.position);
  });

  /// Trang sau vừa lỗi thì chờ người chạm Thử lại (§6 luật 5).
  bool _loadIfNear(ScrollMetrics metrics) {
    if (widget.latest()?.moreFailure == null && metrics.extentAfter < _loadMoreExtent) widget.onLoadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.list;
    final hasFooter = list.isLoadingMore || list.moreFailure != null;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _loadIfNear(n.metrics),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => _loadIfNear(n.metrics),
        child: ListView.builder(
          controller: _scroll,
          shrinkWrap: true,
          padding: EdgeInsets.only(bottom: widget.bottomPadding),
          itemCount: list.items.length + (hasFooter ? 1 : 0),
          itemBuilder: (context, i) {
            if (i < list.items.length) {
              final trip = list.items[i];
              return _TripRow(key: ValueKey(trip.id), trip: trip, onTap: () => Navigator.of(context).pop(trip.id));
            }
            return switch (list.moreFailure) {
              final failure? => _MoreFailed(failure: failure, onRetry: widget.onLoadMore),
              null => const Padding(
                padding: EdgeInsets.all(AppSpace.s4),
                child: Center(child: CircularProgressIndicator()),
              ),
            };
          },
        ),
      ),
    );
  }
}

/// Khung biểu tượng thay ảnh vì `SharedTripSummary` không có ảnh (§11 A1), tên các điểm đến, người đăng và số ngày.
class _TripRow extends StatelessWidget {
  const _TripRow({super.key, required this.trip, required this.onTap});

  final SharedTripSummary trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s2),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: AppSize.touchMin,
                    height: AppSize.touchMin,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(AppIcons.path, color: AppColors.textMuted),
                  ),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.destinationNames.isEmpty ? l10n.notDetermined : trip.destinationNames.join(', '),
                        style: AppTypography.label.copyWith(color: AppColors.textPrimary),
                      ),
                      Text(
                        trip.isMine
                            ? l10n.placeSharedTripsMine
                            : '${trip.author.displayName} · ${l10n.postCardDays(trip.dayCount)}',
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                ExcludeSemantics(child: Icon(AppIcons.caretRight, size: 20, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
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
