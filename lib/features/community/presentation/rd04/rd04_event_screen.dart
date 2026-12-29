import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/place_image.dart';
import '../../data/rd04_data.dart';

class Rd04EventScreen extends StatefulWidget {
  const Rd04EventScreen({
    super.key,
    required this.event,
    required this.state,
    this.onChanged,
  });

  final Rd04Event event;
  final Rd04State state;
  final VoidCallback? onChanged;

  @override
  State<Rd04EventScreen> createState() => _Rd04EventScreenState();
}

class _Rd04EventScreenState extends State<Rd04EventScreen> {
  void _refresh() {
    if (mounted) setState(() {});
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final saved = widget.state.savedEvents.contains(event.name);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: AppColors.background,
            surfaceTintColor: AppColors.surface.withValues(alpha: 0),
            leading: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              tooltip: L10n.back,
              icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
            ),
            actions: [
              IconButton(
                onPressed: () {
                  if (saved) {
                    widget.state.savedEvents.remove(event.name);
                  } else {
                    widget.state.savedEvents.add(event.name);
                  }
                  _refresh();
                },
                tooltip: saved ? L10n.rd04EventSaved : L10n.rd04EventSave,
                icon: Icon(
                  saved ? Icons.bookmark : Icons.bookmark_border,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PlacePhoto(name: event.photo),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: AppOverlay.photoScrim,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpace.s5,
                    bottom: AppSpace.s5,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width - AppSpace.s6 * 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            event.kind.toUpperCase(),
                            style: AppTypography.captionSm.copyWith(
                              color: AppColors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpace.s1),
                          Text(
                            event.name,
                            style: AppTypography.titleLg.copyWith(
                              color: AppColors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s4, AppSpace.s5, AppSpace.s6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    event.summary,
                    style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: AppSpace.s4),
                  _infoTile(Icons.schedule_outlined, event.whenLabel),
                  if (event.time != null)
                    _infoTile(Icons.access_time_outlined, '${clock(event.time!.$1)} – ${clock(event.time!.$2)}'),
                  _infoTile(
                    Icons.confirmation_number_outlined,
                    event.fee == null ? L10n.rd04EventFeeUnknown : L10n.rd04EventFee(event.fee!),
                  ),
                  _infoTile(Icons.location_on_outlined, '${event.place}, ${event.city}'),
                  if (event.tip.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.s4),
                    Text(
                      L10n.rd04EventTip,
                      style: AppTypography.titleSm.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpace.s1),
                    Text(
                      event.tip,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                  const SizedBox(height: AppSpace.s5),
                  AppButton(
                    label: L10n.rd04EventOpenMap,
                    variant: AppButtonVariant.secondary,
                    icon: Icons.map_outlined,
                    block: true,
                    onPressed: () => _showPending(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.primary),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Text(
                text,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      );

  void _showPending() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(L10n.rd04PendingRoute)),
    );
  }
}
