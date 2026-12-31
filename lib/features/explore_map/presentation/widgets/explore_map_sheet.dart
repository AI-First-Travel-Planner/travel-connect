import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/saved/state/saved_controller.dart';
import '../../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_mascot.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/explore_place.dart';
import '../../state/explore_map_controller.dart';
import 'explore_place_card.dart';

/// Kéo quá ngần này mới đổi nấc, để chạm lệch tay không làm tấm nhảy.
const double _dragThreshold = 24;
const double _railCardWidth = 168;

/// Nội dung bắt đầu ngay dưới tay nắm; vùng chạm 48dp của tay nắm đè lên mép trên nội dung (export RD-02).
const double _contentTop = 28;

/// Phần nội dung bị tay nắm đè: thẻ bấm được phải nằm dưới dải này (TASK-134 §4).
const double _handleOverlap = AppSize.touchMin - _contentTop;

const double _topCardIcon = 52;

/// Tấm dưới hai nấc. Kéo tay nắm lên hoặc chạm để mở rộng, kéo xuống hoặc chạm để thu.
class ExploreMapSheet extends StatefulWidget {
  const ExploreMapSheet({
    super.key,
    required this.collapsedHeight,
    required this.expandedHeight,
    required this.expanded,
    required this.onExpandedChanged,
    required this.child,
  });

  final double collapsedHeight;
  final double expandedHeight;
  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;
  final Widget child;

  @override
  State<ExploreMapSheet> createState() => _ExploreMapSheetState();
}

class _ExploreMapSheetState extends State<ExploreMapSheet> {
  /// Quãng ngón tay đã kéo lên; `null` là không kéo.
  double? _dragged;

  void _endDrag() {
    final dragged = _dragged ?? 0;
    setState(() => _dragged = null);
    if (dragged.abs() > _dragThreshold && (dragged > 0) != widget.expanded) widget.onExpandedChanged(!widget.expanded);
  }

  @override
  Widget build(BuildContext context) {
    final dragged = _dragged;
    final rest = widget.expanded ? widget.expandedHeight : widget.collapsedHeight;
    final height = (rest + (dragged ?? 0)).clamp(widget.collapsedHeight, widget.expandedHeight);
    final animate = dragged == null && !MediaQuery.disableAnimationsOf(context);
    return Material(
      color: AppColors.surface,
      elevation: AppElevation.sheet,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      clipBehavior: Clip.antiAlias,
      child: AnimatedContainer(
        duration: animate ? AppMotion.base : Duration.zero,
        curve: AppMotion.easeStandard,
        height: height,
        child: Stack(
          children: [
            Positioned.fill(top: _contentTop, child: SafeArea(top: false, child: widget.child)),
            Semantics(
              button: true,
              label: widget.expanded ? context.l10n.exploreMapCollapse : context.l10n.exploreMapExpand,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.onExpandedChanged(!widget.expanded),
                onVerticalDragStart: (_) => setState(() => _dragged = 0),
                onVerticalDragUpdate: (d) => setState(() => _dragged = (_dragged ?? 0) - d.delta.dy),
                onVerticalDragEnd: (_) => _endDrag(),
                onVerticalDragCancel: () => setState(() => _dragged = null),
                child: SizedBox(
                  height: AppSize.touchMin,
                  width: double.infinity,
                  child: Align(
                    alignment: const Alignment(0, -0.5),
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(AppMetrics.pill),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lớp Đề xuất: thẻ "Đang đi" hoặc thẻ lên lịch với AI, "Sáng nay đi đâu?" và dải "Nổi bật quanh {thành phố}".
class ExploreRecommendedView extends StatelessWidget {
  const ExploreRecommendedView({
    super.key,
    required this.city,
    required this.trip,
    required this.content,
    required this.hasEvents,
    required this.saved,
    required this.onLayer,
    required this.onPlace,
    required this.onToggleSave,
    required this.onTrip,
    required this.onPlan,
  });

  final String city;

  /// Chuyến đang đi ở thành phố này; `null` thì hiện thẻ lên lịch với AI.
  final TripSummary? trip;
  final ExploreLayerContent content;

  /// Bản chạy có lớp Sự kiện thì mới có chip sang lớp đó.
  final bool hasEvents;
  final SavedPlaces? saved;
  final ValueChanged<ExplorePlace> onToggleSave;
  final ValueChanged<TripSummary> onTrip;
  final VoidCallback onPlan;
  final ValueChanged<ExploreLayer> onLayer;
  final ValueChanged<ExplorePlace> onPlace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chips = [
      (AppIcons.coffee, l10n.exploreMapChipCoffee, ExploreLayer.dining),
      (AppIcons.forkKnife, l10n.exploreMapChipBreakfast, ExploreLayer.dining),
      (AppIcons.bank, l10n.exploreMapLayerAttractions, ExploreLayer.attractions),
      if (hasEvents) (AppIcons.confetti, l10n.exploreMapLayerEvents, ExploreLayer.events),
    ];
    return ListView(
      padding: const EdgeInsets.only(top: _handleOverlap, bottom: AppSpace.s4),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s4),
          child: switch (trip) {
            final trip? => _TopCard.trip(
              city: city,
              dates: _tripDates(trip) ?? l10n.notDetermined,
              onTap: () => onTrip(trip),
            ),
            null => _TopCard.plan(city: city, onTap: onPlan),
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
          child: ExploreSheetTitle(l10n.exploreMapMorning),
        ),
        const SizedBox(height: AppSpace.s2),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
          child: Row(
            children: [
              for (final (icon, label, layer) in chips)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpace.s2),
                  child: AppChip(label: label, icon: icon, selected: false, onPressed: () => onLayer(layer)),
                ),
            ],
          ),
        ),
        if (content.cards.isNotEmpty) ...[
          const SizedBox(height: AppSpace.s3),
          Semantics(
            button: true,
            child: InkWell(
              onTap: () => onLayer(ExploreLayer.attractions),
              child: Container(
                constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
                child: Row(
                  children: [
                    Expanded(child: ExploreSheetTitle(l10n.exploreMapFeatured(city))),
                    Icon(AppIcons.arrowRight, size: AppMetrics.icon, color: AppColors.textPrimary),
                  ],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final place in content.cards)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpace.s3),
                    child: SizedBox(
                      width: _railCardWidth,
                      child: ExplorePlaceCard(
                        place: place,
                        showAddress: false,
                        onTap: () => onPlace(place),
                        saved: saved,
                        onToggleSave: onToggleSave,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Lớp Tham quan, Ăn uống: tiêu đề và lưới thẻ nơi.
class ExplorePlaceGrid extends StatelessWidget {
  const ExplorePlaceGrid({
    super.key,
    required this.title,
    required this.places,
    required this.saved,
    required this.onPlace,
    required this.onToggleSave,
  });

  final String title;
  final List<ExplorePlace> places;
  final SavedPlaces? saved;
  final ValueChanged<ExplorePlace> onPlace;
  final ValueChanged<ExplorePlace> onToggleSave;

  @override
  Widget build(BuildContext context) => ExploreCardGrid(
    title: title,
    count: places.length,
    card: (i) => ExplorePlaceCard(
      place: places[i],
      onTap: () => onPlace(places[i]),
      saved: saved,
      onToggleSave: onToggleSave,
    ),
  );
}

/// Tiêu đề và lưới hai cột của một lớp. Hàng tự cao theo chữ để chữ 130% không tràn.
class ExploreCardGrid extends StatelessWidget {
  const ExploreCardGrid({super.key, required this.title, required this.count, required this.card, this.footer});

  final String title;
  final int count;
  final Widget Function(int index) card;

  /// Cuối lưới, chỉ dựng khi cuộn gần tới.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final rows = (count + 1) ~/ 2;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s4),
      itemCount: 1 + rows + (footer == null ? 0 : 1),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(padding: const EdgeInsets.only(bottom: AppSpace.s3), child: ExploreSheetTitle(title));
        }
        if (i > rows) return footer!;
        final left = (i - 1) * 2;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.s3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: card(left)),
              const SizedBox(width: AppSpace.s3),
              Expanded(child: left + 1 < count ? card(left + 1) : const SizedBox.shrink()),
            ],
          ),
        );
      },
    );
  }
}

/// Lớp không có gì ở thành phố đang xem: lời mời lên lịch với AI (RD-02l), riêng lớp Bạn bè là "Tìm bạn bè" (RD-02b).
class ExploreEmptyView extends StatelessWidget {
  const ExploreEmptyView({super.key, required this.title, required VoidCallback onPlan, this.heading})
    : body = null,
      _onPressed = onPlan;

  const ExploreEmptyView.friends({
    super.key,
    required this.title,
    required String this.body,
    required VoidCallback onFind,
    this.heading,
  }) : _onPressed = onFind;

  /// Tiêu đề của lớp, ở đầu tấm.
  final String? heading;
  final String title;

  /// `null` thì là câu mời kể cho AI, đi cùng nút lên lịch.
  final String? body;
  final VoidCallback _onPressed;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(AppSpace.s5, 0, AppSpace.s5, AppSpace.s5),
    child: Column(
      children: [
        if (heading case final heading?)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.s2),
            child: SizedBox(width: double.infinity, child: ExploreSheetTitle(heading)),
          ),
        const ExcludeSemantics(child: AppMascot(size: 112, mood: MascotMood.hi)),
        const SizedBox(height: AppSpace.s3),
        Semantics(
          liveRegion: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
          ),
        ),
        const SizedBox(height: AppSpace.s2),
        Text(
          body ?? context.l10n.exploreMapEmptyBody,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpace.s4),
        if (body == null)
          AppButton(
            label: context.l10n.exploreMapPlanAction,
            icon: AppIcons.sparkle,
            variant: AppButtonVariant.tonal,
            onPressed: _onPressed,
          )
        else
          AppButton(label: context.l10n.exploreMapFriendsFind, icon: AppIcons.userPlus, onPressed: _onPressed),
      ],
    ),
  );
}

/// "28/12 – 31/12/2026"; `null` khi chuyến thiếu ngày.
String? _tripDates(TripSummary trip) {
  final start = DateTime.tryParse(trip.startDate ?? '');
  final end = DateTime.tryParse(trip.endDate ?? '');
  return start == null || end == null ? null : dateRange(start, end);
}

/// Thẻ đầu lớp Đề xuất (export RD-02): chuyến đang đi, hoặc lời mời lên lịch với AI.
class _TopCard extends StatelessWidget {
  const _TopCard.trip({required this.city, required String this.dates, required this.onTap});
  const _TopCard.plan({required this.city, required this.onTap}) : dates = null;

  final String city;

  /// Khoảng ngày của chuyến đang đi; `null` là thẻ lên lịch.
  final String? dates;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = this.dates;
    final ongoing = dates != null;
    return Semantics(
      button: true,
      child: Material(
        key: const ValueKey('explore-top-card'),
        // Nền `color.ai-container` của MASTER §3: màu AI pha loãng trên nền tấm, đổi theo sáng, tối.
        color: ongoing
            ? AppColors.primaryContainer
            : Color.alphaBlend(AppColors.ai.withValues(alpha: 0.25), AppColors.surface),
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.s3),
            child: Row(
              children: [
                Container(
                  width: _topCardIcon,
                  height: _topCardIcon,
                  decoration: BoxDecoration(
                    color: ongoing ? AppColors.primary : AppColors.ai,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    ongoing ? AppIcons.suitcase : AppIcons.sparkleFill,
                    size: 24,
                    color: ongoing ? AppColors.onPrimary : AppOverlay.photoInk,
                  ),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (ongoing)
                        Text(
                          l10n.exploreMapOngoing,
                          style: AppTypography.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                        ),
                      Text(
                        ongoing ? city : l10n.exploreMapPlanTitle(city),
                        style: AppTypography.label.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        dates ?? l10n.exploreMapPlanBody,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                Icon(AppIcons.caretRight, size: 18, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ExploreSheetTitle extends StatelessWidget {
  const ExploreSheetTitle(this.text, {super.key, this.note});

  final String text;

  /// Chữ nhỏ cạnh tiêu đề, vd "2 sự kiện".
  final String? note;

  @override
  Widget build(BuildContext context) {
    final title = Semantics(
      header: true,
      child: Text(text, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
    );
    final note = this.note;
    if (note == null) return title;
    return Wrap(
      spacing: AppSpace.s2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [title, Text(note, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary))],
    );
  }
}
