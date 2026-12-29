import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/app_button.dart';
import '../../data/rd50_filters.dart';
import '../../data/rd50_models.dart';
import 'rd50_sheets.dart';
import 'rd50_widgets.dart';

class Rd50PhotoScreen extends StatefulWidget {
  const Rd50PhotoScreen({
    super.key,
    required this.shot,
    required this.placeName,
    required this.date,
    required this.onChanged,
    required this.onDelete,
  });

  final Rd50Photo shot;
  final String placeName;
  final String date;
  final VoidCallback onChanged;
  final VoidCallback onDelete;

  @override
  State<Rd50PhotoScreen> createState() => _Rd50PhotoScreenState();
}

class _Rd50PhotoScreenState extends State<Rd50PhotoScreen> {
  @override
  Widget build(BuildContext context) {
    final shot = widget.shot;
    final filter = shot.filter;
    final ratio = shot.ratio;
    final fxList = Rd50Filters.list;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.surface.withValues(alpha: 0),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: L10n.back,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          L10n.rd50EditPhotos,
          style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: L10n.rd50DeletePhoto,
            onPressed: widget.onDelete,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.s5),
                child: Center(
                  child: Container(
                    width: double.infinity,
                    height: 420,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: AppColors.surfaceVariant,
                    ),
                    child: Rd50PhotoView(
                      shot: shot,
                      placeName: widget.placeName,
                      date: widget.date,
                      full: true,
                      constrainFrame: false,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
              child: Wrap(
                spacing: AppSpace.s2,
                children: [
                  for (var r = 0; r < Rd50Data.ratios.length; r++)
                    Rd50Chip(
                      label: Rd50Data.ratios[r],
                      compact: true,
                      selected: ratio == r,
                      onPressed: () {
                        setState(() => shot.ratio = r);
                        widget.onChanged();
                      },
                    ),
                  Rd50Chip(
                    label: 'Lật ngang',
                    icon: Icons.flip,
                    compact: true,
                    selected: shot.mirror,
                    onPressed: () {
                      setState(() => shot.mirror = !shot.mirror);
                      widget.onChanged();
                    },
                  ),
                  Rd50Chip(
                    label: L10n.rd50FrameTitle,
                    icon: Icons.image_outlined,
                    compact: true,
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      backgroundColor: AppColors.surface.withValues(alpha: 0),
                      isScrollControlled: true,
                      builder: (_) => Rd50FrameSheet(
                        shot: shot,
                        placeName: widget.placeName,
                        date: widget.date,
                        onPick: (k) {
                          setState(() => shot.frame = k);
                          widget.onChanged();
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.s2),
            SizedBox(
              height: 56,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                itemCount: fxList.length,
                separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
                itemBuilder: (_, i) {
                  final f = fxList[i];
                  return Rd50Chip(
                    label: f.name,
                    compact: true,
                    selected: filter == f.index,
                    onPressed: () {
                      setState(() => shot.filter = f.index);
                      widget.onChanged();
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${widget.placeName} · ${widget.date}',
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AppButton(
                    label: L10n.done,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.s4),
          ],
        ),
      ),
    );
  }
}
