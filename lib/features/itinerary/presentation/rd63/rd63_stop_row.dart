import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/place_image.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/utils/format.dart';
import '../../data/itinerary_mock_data.dart';
import 'rd63_editor.dart';
import 'rd63_widgets.dart';

/// Một dòng điểm dừng: cột giờ/chặng trái (52dp) + thẻ phải, kéo thả đổi thứ tự.
class Rd63StopRow extends StatelessWidget {
  const Rd63StopRow({
    super.key,
    required this.stop,
    required this.warnings,
    required this.timeToNext,
    required this.legMode,
    required this.onTap,
    required this.onLongPress,
    required this.onDragStart,
    required this.onLegTap,
    required this.onSwap,
  });

  final Stop stop;
  final List<String> warnings;
  final int? timeToNext;
  final LegMode? legMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onDragStart;
  final VoidCallback? onLegTap;
  final VoidCallback? onSwap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            key: const ValueKey('axis63'),
            width: 52,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(clock(stop.time), style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                ),
                if (timeToNext != null)
                  Semantics(
                    button: onLegTap != null,
                    label: legMode == null
                        ? '${L10n.legUnknown}. $timeToNext ${L10n.minutesShort}. ${L10n.changeLeg}'
                        : '${ItineraryMockData.legLabel(legMode!)}. $timeToNext ${L10n.minutesShort}. ${L10n.changeLeg}',
                    child: InkWell(
                      onTap: onLegTap,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 52, minHeight: AppSize.touchMin),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(ItineraryMockData.legIcon(legMode), size: 18, color: AppColors.primary),
                            Text('$timeToNext ${L10n.minutesShort}', style: AppTypography.micro.copyWith(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              key: const ValueKey('stopCard63'),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppShadows.card,
              ),
              clipBehavior: Clip.antiAlias,
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: onTap,
                      onLongPress: onLongPress,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 0, 12),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 48,
                              height: 48,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: _thumb(stop),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          stop.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                                        ),
                                      ),
                                      if (stop.pinned) ...[
                                        const SizedBox(width: 6),
                                        Icon(Icons.push_pin, size: 15, color: AppColors.primary),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(fullAddress(stop.address), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                                  if (warnings.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Rd63WarningBox(warnings: warnings),
                                  ],
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '${clock(stop.time)} – ${clock(stop.time + stop.length)} · ${long(stop.length)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.captionSm.copyWith(color: AppColors.textMuted),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (onSwap != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: Semantics(
                        button: true,
                        label: L10n.changeEatery,
                        child: IconButton(
                          onPressed: onSwap,
                          icon: Icon(Icons.swap_horiz, size: 18, color: AppColors.textMuted),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _thumb(Stop stop) {
    final photo = ItineraryEditor.photoOf(stop.name);
    if (photo != null) {
      return PlaceImage(name: photo, width: 48, height: 48);
    }
    return Container(
      width: 48,
      height: 48,
      color: AppColors.primaryContainer,
      child: Icon(ItineraryMockData.kindIcon(stop.kind), color: AppColors.primary),
    );
  }

  static double rowHeightFor(Stop stop, int warnings) {
    final lines = warnings > 0 ? 2 : 0;
    return 84 + lines * 24;
  }
}
