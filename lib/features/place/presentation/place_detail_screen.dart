import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/links/external_link_opener.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/saved/state/saved_controller.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/place_detail.dart';
import '../domain/place_review.dart';
import '../state/place_detail_controller.dart';
import '../state/place_review_controller.dart';
import '../state/place_review_list_controller.dart';
import '../state/place_shared_trips_controller.dart';
import 'place_reviews_screen.dart';
import 'widgets/nearby_place_strip.dart';
import 'widgets/place_info_table.dart';
import 'widgets/place_photo_gallery.dart';
import 'widgets/place_review_list.dart';
import 'widgets/place_review_section.dart';
import 'widgets/place_shared_trips_sheet.dart';
import 'widgets/save_place_sheet.dart';

/// Cuộn qua tên lớn thì tên lên thanh trên (page spec RD-06 "Thanh trên").
const double _titleRevealOffset = 72;

/// RD-06 chi tiết địa điểm và nơi gần đó (TASK-114, F-58). Theo `rd-06-chi-tiet-dia-diem.md`.
/// Lưu nơi kèm ghi chú (RD-06h) và dấu trang trên thẻ nơi gần đó: TASK-148. Ảnh, ghi công ảnh, liên kết
/// ra ngoài app: TASK-138. Điểm của người dùng app, chấm sao: TASK-184. Lịch trình công khai có ghé nơi này
/// (RD-06l): TASK-185. Đánh giá của mọi người: TASK-186. Bản đồ nhỏ, thêm vào chuyến, check-in để phiếu sau (§1).
class PlaceDetailScreen extends ConsumerStatefulWidget {
  const PlaceDetailScreen({super.key, required this.placeId, this.initialName});

  final String placeId;

  /// Tên từ nơi mở, dùng làm tiêu đề lúc đang tải.
  final String? initialName;

  @override
  ConsumerState<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends ConsumerState<PlaceDetailScreen> {
  bool _showTitle = false;

  NearbyQuery _nearby(PlaceKind type) => (placeId: widget.placeId, type: type);

  /// Thử lại mọi lời gọi (§6.6).
  void _retry() {
    ref.invalidate(placeDetailProvider(widget.placeId));
    ref.invalidate(placeReviewProvider(widget.placeId));
    ref.invalidate(placeReviewListProvider(widget.placeId));
    ref.invalidate(placeSharedTripsProvider(widget.placeId));
    ref.invalidate(placeNearbyProvider(_nearby(PlaceKind.attraction)));
    ref.invalidate(placeNearbyProvider(_nearby(PlaceKind.dining)));
  }

  void _openNearby(PlaceInfo place) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PlaceDetailScreen(placeId: place.id, initialName: place.name),
    ),
  );

  /// Màn viết RD-06k: chấm lần đầu với [stars] sao, hoặc sửa [current].
  void _writeReview(PlaceInfo place, {required int stars, PlaceReview? current}) =>
      openRatePlace(context, placeId: place.id, placeName: place.name, stars: stars, current: current);

  void _openReviews(PlaceInfo place) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => PlaceReviewsScreen(placeId: place.id, placeName: place.name)),
  );

  /// Tấm RD-06l; chạm một chuyến thì tấm đóng rồi mở RD-10 (FR-T185-4).
  Future<void> _openSharedTrips() async {
    final tripId = await showPlaceSharedTripsSheet(context, widget.placeId);
    if (tripId != null && mounted) await ref.read(communityNavigatorProvider).openSharedTrip(context, tripId);
  }

  void _snack(String text, {VoidCallback? onUndo}) {
    if (mounted) showCommunitySnack(context, text, onUndo: onUndo);
  }

  /// Hoàn tác: lỗi thì báo, không thử lại.
  Future<void> _undo(Future<Failure?> action) async {
    final failure = await action;
    if (failure != null && mounted) _snack(communityFailureText(context, failure));
  }

  /// Tấm RD-06h (FR-T148-5). Báo và Hoàn tác ở đây vì tấm đã đóng.
  Future<void> _openSaveSheet(PlaceInfo place) async {
    final outcome = await showAppSheet<SavePlaceOutcome>(context: context, child: SavePlaceSheet(place: place));
    if (!mounted || outcome == null) return;
    final l10n = context.l10n;
    final notifier = ref.read(savedPlacesProvider.notifier);
    switch (outcome) {
      case PlaceSaved():
        _snack(l10n.placeSavedSnack, onUndo: () => _undo(notifier.remove(place.id)));
      case PlaceNoteUpdated():
        _snack(l10n.placeSavedSnack);
      case PlaceUnsaved(:final previousNote):
        _snack(l10n.savedRemoved, onUndo: () => _undo(notifier.save(savedPlaceOf(place), note: previousNote)));
    }
  }

  /// Dấu trang trên thẻ nơi gần đó (FR-T148-6): lưu không kèm ghi chú; Hoàn tác sau khi bỏ lưu gửi lại ghi chú cũ.
  Future<void> _toggleNearby(PlaceInfo place) async {
    final saved = ref.read(savedPlacesProvider).value;
    if (saved == null || saved.isBusy(place.id)) return;
    final existing = saved.of(place.id);
    final notifier = ref.read(savedPlacesProvider.notifier);
    final failure = existing == null ? await notifier.save(savedPlaceOf(place)) : await notifier.remove(place.id);
    if (!mounted) return;
    final l10n = context.l10n;
    if (failure != null) return _snack(communityFailureText(context, failure));
    if (existing == null) {
      _snack(l10n.placeSavedSnack, onUndo: () => _undo(notifier.remove(place.id)));
    } else {
      _snack(l10n.savedRemoved, onUndo: () => _undo(notifier.save(savedPlaceOf(place), note: existing.note)));
    }
  }

  /// Mở trang ngoài app; không được thì báo, trang giữ nguyên (AC-T138-7).
  Future<void> _openLink(Uri uri) async {
    final opened = await ref.read(externalLinkOpenerProvider).open(uri);
    if (!opened && mounted) _snack(context.l10n.placeDetailLinkFailed);
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final show = n.metrics.pixels > _titleRevealOffset;
    if (show != _showTitle) setState(() => _showTitle = show);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Xem hết ngay từ đầu để mọi lời gọi của trang chạy cùng lúc (§6.7).
    final detail = ref.watch(placeDetailProvider(widget.placeId));
    final attractions = ref.watch(placeNearbyProvider(_nearby(PlaceKind.attraction)));
    final dining = ref.watch(placeNearbyProvider(_nearby(PlaceKind.dining)));
    final reviews = ref.watch(placeReviewProvider(widget.placeId));
    final reviewList = ref.watch(placeReviewListProvider(widget.placeId).select((s) => s.list));
    final interactions = ref.watch(communityInteractionsProvider);
    final tripCount = ref.watch(placeSharedTripsProvider(widget.placeId).select((s) => s.list?.total ?? 0));
    // Tải danh sách đã lưu dùng chung ngay khi mở, để nút lưu và dấu trang biết trạng thái (FR-T148-1).
    final saved = ref.watch(savedPlacesProvider);
    final navigator = ref.watch(communityNavigatorProvider);
    final title = switch (detail) {
      AsyncData(:final value) => _showTitle ? value.place.name : '',
      _ => widget.initialName ?? '',
    };
    return Scaffold(
      backgroundColor: AppColors.background,
      // Nút "+" chỉ hiện khi chi tiết nơi đã tải xong (TASK-148 §4).
      floatingActionButton: switch (detail) {
        // Nhãn cho trình đọc theo chữ page spec; không dùng tooltip để không hiện chữ nổi khi giữ lâu.
        AsyncData(:final value) => Semantics(
          label: context.l10n.placeSaveFab,
          button: true,
          excludeSemantics: true,
          onTap: () => _openSaveSheet(value.place),
          child: FloatingActionButton(
            heroTag: null,
            onPressed: () => _openSaveSheet(value.place),
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            shape: const CircleBorder(),
            child: const Icon(AppIcons.plus, size: 28),
          ),
        ),
        _ => null,
      },
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(
              title: title,
              onBack: () => Navigator.of(context).maybePop(),
              trailing: switch (detail) {
                AsyncData(value: PlaceDetail(:final place)) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (navigator.canOpenTripChat(context))
                      IconButton(
                        tooltip: context.l10n.communitySend,
                        icon: Icon(
                          AppIcons.paperPlaneTilt,
                          color: AppColors.textPrimary,
                          semanticLabel: context.l10n.communitySend,
                        ),
                        onPressed: () => navigator.openSendPlace(context, savedPlaceOf(place)),
                      ),
                    if (place.coordinates case final coordinates?)
                      IconButton(
                        tooltip: context.l10n.placeDetailDirectionsGoogle,
                        icon: Icon(
                          AppIcons.navigationArrow,
                          color: AppColors.textPrimary,
                          semanticLabel: context.l10n.placeDetailDirectionsGoogle,
                        ),
                        onPressed: () => _openLink(_directionsTo(coordinates)),
                      ),
                  ],
                ),
                _ => null,
              },
            ),
            Expanded(
              child: switch (detail) {
                AsyncData(:final value) => NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: _Body(
                    detail: value,
                    utcNow: ref.watch(placeUtcNowProvider)(),
                    attractions: attractions,
                    dining: dining,
                    onOpen: _openNearby,
                    saved: saved,
                    onToggleSave: _toggleNearby,
                    onOpenLink: _openLink,
                    reviews: reviews,
                    others: visibleReviews(reviewList?.items ?? const [], interactions, withMine: false),
                    reviewTotal: reviewList?.total ?? 0,
                    onOpenReviews: () => _openReviews(value.place),
                    onOpenMine: (mine) => ref
                        .read(communityNavigatorProvider)
                        .openPerson(context, mine.author.accountId, isMe: true),
                    tripCount: tripCount,
                    onOpenTrips: _openSharedTrips,
                    onRate: (stars) => _writeReview(value.place, stars: stars),
                    onEditReview: (review) => _writeReview(value.place, stars: review.stars, current: review),
                  ),
                ),
                // Bấm Thử lại thì Riverpod giữ lỗi cũ kèm `isLoading`: phải hiện đang tải, không hiện lại lỗi.
                AsyncError(:final error) when !detail.isLoading => _failure(context, error),
                _ => const StateView.loading(),
              },
            ),
          ],
        ),
      ),
    );
  }

  /// `PLACE_NOT_FOUND` hiện câu của máy chủ (AC-T114-6); lỗi khác theo StateView chung.
  Widget _failure(BuildContext context, Object error) {
    if (error is ApiFailure && error.code == 'PLACE_NOT_FOUND') {
      return StateView.empty(
        message: error.displayMessage ?? context.l10n.stateErrorMessage,
        actionLabel: context.l10n.stateRetry,
        onAction: _retry,
      );
    }
    return StateView.failure(error, onRetry: _retry);
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.detail,
    required this.utcNow,
    required this.attractions,
    required this.dining,
    required this.onOpen,
    required this.saved,
    required this.onToggleSave,
    required this.onOpenLink,
    required this.reviews,
    required this.others,
    required this.reviewTotal,
    required this.onOpenReviews,
    required this.onOpenMine,
    required this.tripCount,
    required this.onOpenTrips,
    required this.onRate,
    required this.onEditReview,
  });

  final PlaceDetail detail;
  final DateTime utcNow;
  final AsyncValue<List<NearbyPlace>> attractions;
  final AsyncValue<List<NearbyPlace>> dining;
  final void Function(PlaceInfo place) onOpen;
  final AsyncValue<SavedPlaces> saved;
  final void Function(PlaceInfo place) onToggleSave;
  final void Function(Uri uri) onOpenLink;

  /// `null` khi chưa biết điểm: ẩn dòng điểm và khối đánh giá (AC-T184-8).
  final PlaceReviews? reviews;

  /// Đánh giá của người khác, mới trước; rỗng thì không có khối "Đánh giá" (AC-T186-3).
  final List<PlaceReviewEntry> others;
  final int reviewTotal;
  final VoidCallback onOpenReviews;
  final ValueChanged<PlaceReview> onOpenMine;

  /// Số lịch trình công khai có ghé nơi này; 0 là không có, đang tải hoặc lỗi: ẩn dòng (AC-T185-2).
  final int tripCount;
  final VoidCallback onOpenTrips;
  final ValueChanged<int> onRate;
  final ValueChanged<PlaceReview> onEditReview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final place = detail.place;
    const gutter = EdgeInsets.symmetric(horizontal: AppSize.layoutGutter);
    return ListView(
      // Chừa chỗ cho nút "+" nổi để không che dòng cuối.
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        Padding(
          padding: gutter,
          child: _Heading(place: place, overall: reviews?.overall, tripCount: tripCount, onOpenTrips: onOpenTrips),
        ),
        const SizedBox(height: AppSpace.s4),
        Padding(
          padding: gutter,
          child: PlacePhotoGallery(place: place, photos: detail.photos, onOpenLink: onOpenLink),
        ),
        if (detail.introduction case final intro?) ...[
          const SizedBox(height: AppSpace.s4),
          Padding(
            padding: gutter,
            child: Text(intro, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
          ),
          if (detail.introductionSourceUrl case final source?)
            Padding(
              padding: gutter,
              child: PlaceLinkRow(
                onTap: () => onOpenLink(source),
                child: Text(
                  l10n.placeDetailIntroductionSource,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ),
        ],
        const SizedBox(height: AppSpace.s3),
        Padding(
          padding: gutter,
          child: PlaceInfoTable(place: place, utcNow: utcNow, phone: detail.phone),
        ),
        const SizedBox(height: AppSpace.s2),
        _MapSection(coordinates: place.coordinates, onOpenLink: onOpenLink),
        if (place.providerUrl case final provider?)
          Padding(
            padding: gutter,
            child: PlaceLinkRow(
              onTap: () => onOpenLink(provider),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.placeDetailProvider, style: AppTypography.label.copyWith(color: AppColors.textPrimary)),
                  Text(
                    l10n.placeDetailProviderNote,
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        if (reviews case final reviews?)
          PlaceReviewSection(
            reviews: reviews,
            utcNow: utcNow,
            onRate: onRate,
            onEdit: onEditReview,
            onOpenMine: onOpenMine,
          )
        else if (others.isNotEmpty)
          const ReviewBand(),
        if (others.isNotEmpty)
          PlaceReviewPreview(others: others, total: reviewTotal, utcNow: utcNow, onShowAll: onOpenReviews),
        NearbyPlaceStrip(
          title: l10n.placeDetailNearbyAttractions,
          places: attractions,
          onOpen: onOpen,
          saved: saved,
          onToggleSave: onToggleSave,
        ),
        NearbyPlaceStrip(
          title: l10n.placeDetailNearbyDining,
          places: dining,
          onOpen: onOpen,
          saved: saved,
          onToggleSave: onToggleSave,
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({
    required this.place,
    required this.overall,
    required this.tripCount,
    required this.onOpenTrips,
  });

  final PlaceInfo place;

  /// Điểm của người dùng app, không phải `Place.rating` (TASK-184 D1). `null` là chưa biết: không có dòng điểm.
  final PlaceReviewSummary? overall;
  final int tripCount;
  final VoidCallback onOpenTrips;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final secondary = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    final average = overall?.averageStars;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(place.name, style: AppTypography.headlineSm.copyWith(color: AppColors.textPrimary)),
        const SizedBox(height: AppSpace.s2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: Icon(AppIcons.mapPin, size: 18, color: AppColors.textSecondary)),
            const SizedBox(width: AppSpace.s1),
            Expanded(child: Text(place.address ?? l10n.placeDetailAddressUnknown, style: secondary)),
          ],
        ),
        const SizedBox(height: AppSpace.s1),
        Wrap(
          spacing: AppSpace.s2,
          runSpacing: AppSpace.s1,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (average != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(child: Icon(AppIcons.starFill, size: 18, color: AppColors.warning)),
                  const SizedBox(width: AppSpace.s1),
                  Text(formatRating(average, overall?.count), style: secondary),
                ],
              )
            else if (overall?.count == 0)
              Text(l10n.placeDetailRatingUnknown, style: secondary),
            AppStatusChip(label: placeKindLabel(l10n, place)),
          ],
        ),
        if (tripCount > 0) PlaceSharedTripsLine(count: tripCount, onTap: onOpenTrips),
      ],
    );
  }
}

/// Chỉ đường tới nơi bằng Maps URLs của Google, không gửi vị trí người dùng (TASK-138 §6.3).
Uri _directionsTo(PlaceCoordinates c) =>
    Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': '${c.lat},${c.lng}'});

/// Mục "Bản đồ" mở gập (FR-T114-4). Bản đồ nhỏ chờ phiếu dùng seam bản đồ `lib/core/map` (TASK-031); giờ hiện toạ độ (Sang chốt 26/12).
class _MapSection extends StatelessWidget {
  const _MapSection({required this.coordinates, required this.onOpenLink});

  final PlaceCoordinates? coordinates;
  final void Function(Uri uri) onOpenLink;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = coordinates;
    // Bỏ đường kẻ trên dưới mặc định của ExpansionTile bằng viền rỗng, không dùng màu cứng.
    return ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
      childrenPadding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s3),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      leading: Icon(AppIcons.mapTrifold, color: AppColors.textSecondary),
      title: Text(l10n.placeDetailMap, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
      children: [
        Text(
          c == null ? l10n.placeDetailNoCoordinates : '${c.lat.toStringAsFixed(4)}, ${c.lng.toStringAsFixed(4)}',
          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
        ),
        if (c != null) ...[
          const SizedBox(height: AppSpace.s2),
          FilledButton.tonalIcon(
            onPressed: () => onOpenLink(_directionsTo(c)),
            icon: const Icon(AppIcons.navigationArrow, size: 20),
            label: Text(l10n.placeDetailDirections),
          ),
        ],
      ],
    );
  }
}
