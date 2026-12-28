import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/shared/community/state/community_interactions.dart';
import '../../../../core/shared/community/state/community_providers.dart';
import '../../../../core/shared/saved/domain/saved_models.dart';
import '../../../../core/shared/saved/state/saved_controller.dart';
import '../../../../core/widgets/app_mascot.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/state_view.dart';

/// Còn cách cuối lưới chừng này thì tải trang lịch trình kế (FR-T148-3).
const double _loadMoreExtent = 400;

/// Đã lưu (`SCREEN.saved`, RD-36m, 36n; TASK-148): địa điểm và lịch trình đọc `GET community/me/saved`. Bài viết,
/// Sự kiện chưa có trong contract v0.1: giữ thẻ, luôn rỗng (Sang chốt 28/12, §11 D2).
class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  int _tab = 0;

  static const _empty = [
    (L10n.savedEmptyPlace, L10n.savedEmptyPlaceHint),
    (L10n.savedEmptyPost, L10n.savedEmptyPostHint),
    (L10n.savedEmptyPlan, L10n.savedEmptyPlanHint),
    (L10n.savedEmptyEvent, L10n.savedEmptyEventHint),
  ];

  void _snack(String text, {VoidCallback? onUndo}) {
    if (mounted) showCommunitySnack(context, text, onUndo: onUndo);
  }

  /// Bỏ lưu nơi; Hoàn tác gửi lại ghi chú cũ (AC-T148-2).
  Future<void> _removePlace(SavedPlace place) async {
    final notifier = ref.read(savedPlacesProvider.notifier);
    final failure = await notifier.remove(place.id);
    if (!mounted) return;
    if (failure != null) return _snack(communityFailureText(context, failure));
    _snack(context.l10n.savedRemoved, onUndo: () async {
      final undo = await notifier.save(place, note: place.note);
      if (undo != null && mounted) _snack(communityFailureText(context, undo));
    });
  }

  /// Bỏ lưu chuyến qua `toggleSave` của TASK-109, để bảng tin và RD-09 đổi theo.
  Future<void> _removeTrip(SharedTripPost post) async {
    final interactions = ref.read(communityInteractionsProvider.notifier);
    final failure = await interactions.toggleSave(post);
    if (!mounted) return;
    if (failure != null) return _snack(communityFailureText(context, failure));
    _snack(context.l10n.savedRemoved, onUndo: () async {
      final undo = await interactions.toggleSave(post);
      if (undo != null && mounted) _snack(communityFailureText(context, undo));
    });
  }

  @override
  Widget build(BuildContext context) {
    final places = ref.watch(savedPlacesProvider);
    final trips = ref.watch(savedTripsProvider);
    final interactions = ref.watch(communityInteractionsProvider);
    final labels = [L10n.savedPlaces, L10n.savedPosts, L10n.savedPlans, L10n.savedEvents];
    final counts = [
      places.value?.items.length ?? 0,
      0,
      switch (trips.value) {
        final t? => t.total - t.items.where((s) => !interactions.isSaved(s.post)).length,
        null => 0,
      },
      0,
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(title: L10n.savedTitle, onBack: () => Navigator.of(context).pop()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (var i = 0; i < labels.length; i++)
                    Expanded(
                      child: Semantics(
                        selected: i == _tab,
                        button: true,
                        child: InkWell(
                          onTap: () => setState(() => _tab = i),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 48),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border: i == _tab
                                  ? Border(bottom: BorderSide(color: AppColors.textPrimary, width: 3))
                                  : null,
                            ),
                            child: Text(
                              counts[i] > 0 ? '${labels[i]} ${counts[i]}' : labels[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySm.copyWith(
                                fontWeight: FontWeight.w700,
                                color: i == _tab ? AppColors.textPrimary : AppColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: switch (_tab) {
                0 => _placesTab(places),
                2 => _tripsTab(trips, interactions),
                _ => _emptyOf(_tab),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyOf(int tab) => _Empty(
        title: _empty[tab].$1,
        body: _empty[tab].$2,
        onTap: () => ref.read(communityNavigatorProvider).openExplore(context),
      );

  Widget _placesTab(AsyncValue<SavedPlaces> places) => switch (places) {
        AsyncData(:final value) when value.items.isEmpty => _emptyOf(0),
        AsyncData(:final value) => ListView.separated(
            padding: const EdgeInsets.fromLTRB(8, AppSpace.s2, 8, AppSpace.s5),
            itemCount: value.items.length,
            separatorBuilder: (_, _) => const Divider(height: 1, indent: 20, endIndent: 20),
            itemBuilder: (_, i) {
              final place = value.items[i];
              return _PlaceRow(
                place: place,
                onOpen: () =>
                    ref.read(communityNavigatorProvider).openPlace(context, placeId: place.id, name: place.name),
                // Nơi đang có lệnh chạy (Hoàn tác đang gửi) thì khoá, khỏi báo "Đã bỏ lưu" khi không bỏ gì.
                onRemove: value.isBusy(place.id) ? null : () => _removePlace(place),
              );
            },
          ),
        // Bấm Thử lại thì Riverpod giữ lỗi cũ kèm `isLoading`: phải hiện đang tải, không hiện lại lỗi.
        AsyncError(:final error) when !places.isLoading =>
          StateView.failure(error, onRetry: () => ref.invalidate(savedPlacesProvider)),
        _ => const StateView.loading(),
      };

  Widget _tripsTab(AsyncValue<SavedTrips> trips, CommunityInteractions interactions) => switch (trips) {
        AsyncData(:final value) => _tripGrid(value, [
            for (final t in value.items)
              if (interactions.isSaved(t.post)) t,
          ]),
        AsyncError(:final error) when !trips.isLoading =>
          StateView.failure(error, onRetry: () => ref.invalidate(savedTripsProvider)),
        _ => const StateView.loading(),
      };

  Widget _tripGrid(SavedTrips trips, List<SavedTrip> visible) {
    if (visible.isEmpty && !trips.hasMore) return _emptyOf(2);
    final notifier = ref.read(savedTripsProvider.notifier);
    bool near(ScrollMetrics m) {
      // Trang sau vừa lỗi thì chờ người chạm Thử lại, không tự gọi lại theo lần cuộn kế. Đọc trạng thái mới nhất, vì
      // thông báo cuộn có thể tới trước khi lưới dựng lại.
      final latest = ref.read(savedTripsProvider).value;
      if (latest?.moreFailure == null && m.extentAfter < _loadMoreExtent) notifier.loadMore();
      return false;
    }

    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => near(n.metrics),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => near(n.metrics),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, AppSpace.s2, 16, AppSpace.s3),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemCount: visible.length,
                itemBuilder: (_, i) {
                  final post = visible[i].post;
                  return _TripTile(
                    post: post,
                    onOpen: () => ref.read(communityNavigatorProvider).openSharedTrip(context, post.id),
                    onRemove: () => _removeTrip(post),
                  );
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.s5),
                child: Center(
                  child: switch (trips) {
                    SavedTrips(isLoadingMore: true) => const Padding(
                        padding: EdgeInsets.all(AppSpace.s3),
                        child: CircularProgressIndicator(),
                      ),
                    SavedTrips(:final moreFailure?) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            communityFailureText(context, moreFailure),
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                          ),
                          AppButton(
                            label: context.l10n.stateRetry,
                            variant: AppButtonVariant.text,
                            onPressed: notifier.loadMore,
                          ),
                        ],
                      ),
                    _ => const SizedBox.shrink(),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Icon theo loại nơi, như khung ảnh RD-06 (`placeKindIcon` của feature `place`); ảnh nơi chờ TASK-138, 146.
IconData _placeIcon(SavedPlace place) => switch (place.type) {
      'lodging' => AppIcons.bed,
      'dining' => switch (place.diningCategory) {
          'cafe' => AppIcons.coffee,
          'street_food' => AppIcons.bowlSteam,
          'seafood' => AppIcons.fishSimple,
          'dessert_drinks' => AppIcons.iceCream,
          'bar' => AppIcons.beerStein,
          _ => AppIcons.forkKnife,
        },
      _ => switch (place.category) {
          'beach' => AppIcons.umbrella,
          'temple_church' => AppIcons.church,
          'park_nature' => AppIcons.tree,
          'market_shopping' => AppIcons.shoppingBag,
          'entertainment' => AppIcons.maskHappy,
          _ => AppIcons.bank,
        },
    };

/// Một địa điểm đã lưu (`.pl36`): khung icon, tên, địa chỉ, ghi chú lúc lưu.
class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.place, required this.onOpen, required this.onRemove});

  final SavedPlace place;
  final VoidCallback onOpen;

  /// `null` khi nơi đang có lệnh chạy.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, AppSpace.s2, 0, AppSpace.s2),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: SizedBox(
                        width: 84,
                        height: 84,
                        child: ColoredBox(
                          color: AppColors.surfaceVariant,
                          child: Icon(_placeIcon(place), color: AppColors.textMuted),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(place.name, style: AppTypography.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(place.address ?? L10n.meSavedAddressUnknown,
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                        if (place.note case final note?)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(note, style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AppIconButton(
          icon: AppIcons.bookmarkSimpleFill,
          label: context.l10n.savedRemoveSemantics(place.name),
          onPressed: onRemove,
        ),
      ],
    );
  }
}

/// Lịch trình đã lưu (`.gr36`): tên điểm đến, người đăng. `SharedTripSummary` chưa có ảnh (§11 A5): khung trống.
class _TripTile extends StatelessWidget {
  const _TripTile({required this.post, required this.onOpen, required this.onRemove});

  final SharedTripPost post;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final destinations = post.trip.destinationNames.join(', ');
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Material(
            color: AppColors.surfaceVariant,
            child: InkWell(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 52, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        destinations,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      ),
                    ),
                    Text(
                      post.author.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: AppIconButton(
              icon: AppIcons.bookmarkSimpleFill,
              label: context.l10n.savedRemoveSemantics(destinations),
              onPressed: onRemove,
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.title, required this.body, required this.onTap});

  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, AppSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppMascot(size: 96),
            const SizedBox(height: AppSpace.s3),
            Text(title, textAlign: TextAlign.center, style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpace.s1),
            Text(body, textAlign: TextAlign.center, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpace.s3),
            AppButton(label: L10n.savedOpenExplore, icon: Icons.explore_outlined, onPressed: onTap),
          ],
        ),
      ),
    );
  }
}
