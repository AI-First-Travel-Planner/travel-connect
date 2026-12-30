import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../itinerary/presentation/detail_screen.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../data/option_photos.dart';

/// Thẻ lớn "Bạn thích lịch nào?" ở Trang chủ (RD-01): chờ chọn phương án cho
/// job đã xong. Đóng thẻ chỉ ẩn, không xoá job.
class PendingOptionsCard extends StatefulWidget {
  const PendingOptionsCard({
    super.key,
    required this.job,
    required this.onDismiss,
    required this.onRedo,
  });

  final PlanningJob job;
  final VoidCallback onDismiss;
  final VoidCallback onRedo;

  @override
  State<PendingOptionsCard> createState() => _PendingOptionsCardState();
}

class _PendingOptionsCardState extends State<PendingOptionsCard> {
  int _index = 0;

  PlanningJob get _job => widget.job;

  String? get _city => _job.trip.destinations.isEmpty ? null : _job.trip.destinations.first.name;

  void _choose() {
    final option = _job.options[_index];
    showAppDialog(
      context: context,
      title: '${L10n.optionsPickTitle} “${option.name}”?',
      message: L10n.optionsPickBody,
      cancel: L10n.optionsReview,
      confirm: L10n.optionsChoose,
    ).then((ok) {
      if (ok != true || !mounted) return;
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      final trip = _job.trip;
      AppScope.read(context).savePlan(trip, option);
      widget.onDismiss();
      navigator.popUntil((r) => r.isFirst);
      navigator.push(MaterialPageRoute(builder: (_) => ItineraryScreen(trip: trip)));
      messenger.showSnackBar(const SnackBar(content: Text(L10n.optionsSaved)));
    });
  }

  void _view() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => DetailScreen(job: _job, optionIndex: _index),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final options = _job.options;
    if (options.isEmpty) return const SizedBox.shrink();
    final index = _index.clamp(0, options.length - 1);
    final option = options[index];
    final photos = OptionPhotos.pick(options, _city);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.card,
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(L10n.optionsQuestion, style: AppTypography.titleMd),
                        const SizedBox(height: 2),
                        Text(
                          L10n.optionsFor(options.length, _city ?? L10n.tripNewShort),
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onDismiss,
                    tooltip: L10n.close,
                    constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: PlaceImage(
                  name: photos[index % photos.length],
                  height: 120,
                  width: double.infinity,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: AppSize.touchMin,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: options.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => ChoiceChip(
                    label: Text(options[i].name),
                    selected: i == index,
                    onSelected: (_) => setState(() => _index = i),
                    selectedColor: AppColors.primaryContainer,
                    backgroundColor: AppColors.surfaceVariant,
                    labelStyle: AppTypography.bodySm.copyWith(
                      fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                      color: i == index ? AppColors.onPrimaryContainer : AppColors.textSecondary,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${L10n.optionsEstimate} ${money(option.estimatedCost)} ${option.who}'.trim(),
                style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                L10n.daysAndStops(option.days.length, option.activityCount),
                style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: L10n.optionsViewDay,
                      variant: AppButtonVariant.tonal,
                      onPressed: _view,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: AppButton(label: L10n.optionsChoose, onPressed: _choose)),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: widget.onRedo,
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: const Text(L10n.optionsRedo),
                  style: TextButton.styleFrom(minimumSize: const Size(48, AppSize.touchMin)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
