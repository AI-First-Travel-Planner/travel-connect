import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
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

/// Lớp Đề xuất: "Sáng nay đi đâu?" và dải "Nổi bật quanh {thành phố}".
class ExploreRecommendedView extends StatelessWidget {
  const ExploreRecommendedView({
    super.key,
    required this.city,
    required this.content,
    required this.onLayer,
    required this.onPlace,
  });

  final String city;
  final ExploreLayerContent content;
  final ValueChanged<ExploreLayer> onLayer;
  final ValueChanged<ExplorePlace> onPlace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chips = [
      (AppIcons.coffee, l10n.exploreMapChipCoffee, ExploreLayer.dining),
      (AppIcons.forkKnife, l10n.exploreMapChipBreakfast, ExploreLayer.dining),
      (AppIcons.bank, l10n.exploreMapLayerAttractions, ExploreLayer.attractions),
    ];
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s4),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
          child: _Title(l10n.exploreMapMorning),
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
                    Expanded(child: _Title(l10n.exploreMapFeatured(city))),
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
                      child: ExplorePlaceCard(place: place, showAddress: false, onTap: () => onPlace(place)),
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

/// Lớp Tham quan, Ăn uống: tiêu đề và lưới hai cột. Hàng tự cao theo chữ để chữ 130% không tràn.
class ExplorePlaceGrid extends StatelessWidget {
  const ExplorePlaceGrid({super.key, required this.title, required this.places, required this.onPlace});

  final String title;
  final List<ExplorePlace> places;
  final ValueChanged<ExplorePlace> onPlace;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s4),
      itemCount: 1 + (places.length + 1) ~/ 2,
      itemBuilder: (context, i) {
        if (i == 0) return Padding(padding: const EdgeInsets.only(bottom: AppSpace.s3), child: _Title(title));
        final left = (i - 1) * 2;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.s3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _card(left)),
              const SizedBox(width: AppSpace.s3),
              Expanded(child: left + 1 < places.length ? _card(left + 1) : const SizedBox.shrink()),
            ],
          ),
        );
      },
    );
  }

  Widget _card(int i) => ExplorePlaceCard(place: places[i], onTap: () => onPlace(places[i]));
}

/// Lớp không có nơi nào ở thành phố đang xem (RD-02l).
class ExploreEmptyView extends StatelessWidget {
  const ExploreEmptyView({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(AppSpace.s5, 0, AppSpace.s5, AppSpace.s5),
    child: Column(
      children: [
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
          context.l10n.exploreMapEmptyBody,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
        ),
      ],
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
  );
}
