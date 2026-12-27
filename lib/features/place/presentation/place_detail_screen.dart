import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/place_detail.dart';
import '../state/place_detail_controller.dart';
import 'widgets/nearby_place_strip.dart';
import 'widgets/place_info_table.dart';

/// Cuộn qua tên lớn thì tên lên thanh trên (page spec RD-06 "Thanh trên").
const double _titleRevealOffset = 72;

/// RD-06 chi tiết địa điểm và nơi gần đó (TASK-114, F-58). Theo `rd-06-chi-tiet-dia-diem.md`.
/// Liên kết ra ngoài app, bản đồ nhỏ, lưu, thêm vào chuyến, chấm sao, check-in để phiếu sau (§1).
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

  /// Thử lại cả ba lời gọi (§6.6).
  void _retry() {
    ref.invalidate(placeDetailProvider(widget.placeId));
    ref.invalidate(placeNearbyProvider(_nearby(PlaceKind.attraction)));
    ref.invalidate(placeNearbyProvider(_nearby(PlaceKind.dining)));
  }

  void _openNearby(PlaceInfo place) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PlaceDetailScreen(placeId: place.id, initialName: place.name),
    ),
  );

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final show = n.metrics.pixels > _titleRevealOffset;
    if (show != _showTitle) setState(() => _showTitle = show);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Xem cả ba ngay từ đầu để chi tiết và hai dải nơi gần chạy cùng lúc (§6.7).
    final detail = ref.watch(placeDetailProvider(widget.placeId));
    final attractions = ref.watch(placeNearbyProvider(_nearby(PlaceKind.attraction)));
    final dining = ref.watch(placeNearbyProvider(_nearby(PlaceKind.dining)));
    final title = switch (detail) {
      AsyncData(:final value) => _showTitle ? value.place.name : '',
      _ => widget.initialName ?? '',
    };
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(title: title, onBack: () => Navigator.of(context).maybePop()),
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
  });

  final PlaceDetail detail;
  final DateTime utcNow;
  final AsyncValue<List<NearbyPlace>> attractions;
  final AsyncValue<List<NearbyPlace>> dining;
  final void Function(PlaceInfo place) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final place = detail.place;
    const gutter = EdgeInsets.symmetric(horizontal: AppSize.layoutGutter);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      children: [
        Padding(
          padding: gutter,
          child: _Heading(place: place),
        ),
        const SizedBox(height: AppSpace.s4),
        Padding(
          padding: gutter,
          child: _PhotoFrame(place: place),
        ),
        if (detail.introduction case final intro?) ...[
          const SizedBox(height: AppSpace.s4),
          Padding(
            padding: gutter,
            child: Text(intro, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
          ),
        ],
        const SizedBox(height: AppSpace.s3),
        Padding(
          padding: gutter,
          child: PlaceInfoTable(place: place, utcNow: utcNow, phone: detail.phone),
        ),
        const SizedBox(height: AppSpace.s2),
        _MapSection(coordinates: place.coordinates),
        NearbyPlaceStrip(title: l10n.placeDetailNearbyAttractions, places: attractions, onOpen: onOpen),
        NearbyPlaceStrip(title: l10n.placeDetailNearbyDining, places: dining, onOpen: onOpen),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.place});

  final PlaceInfo place;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final secondary = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    final rating = place.rating;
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
            if (rating != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(child: Icon(AppIcons.starFill, size: 18, color: AppColors.warning)),
                  const SizedBox(width: AppSpace.s1),
                  Text(formatRating(rating, place.ratingCount), style: secondary),
                ],
              )
            else
              Text(l10n.placeDetailRatingUnknown, style: secondary),
            AppStatusChip(label: placeKindLabel(l10n, place)),
          ],
        ),
      ],
    );
  }
}

/// Khung ảnh theo loại: contract chưa có ảnh (BLOCKERS B-06, §11 Q3). Chỉ trang trí, trình đọc bỏ qua.
class _PhotoFrame extends StatelessWidget {
  const _PhotoFrame({required this.place});

  final PlaceInfo place;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: DecoratedBox(
          decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.md)),
          child: Center(child: Icon(placeKindIcon(place), size: 48, color: AppColors.textMuted)),
        ),
      ),
    );
  }
}

/// Mục "Bản đồ" mở gập (FR-T114-4). Bản đồ nhỏ chờ phiếu dùng seam bản đồ `lib/core/map` (TASK-031); giờ hiện toạ độ (Sang chốt 26/12).
class _MapSection extends StatelessWidget {
  const _MapSection({required this.coordinates});

  final PlaceCoordinates? coordinates;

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
      ],
    );
  }
}
