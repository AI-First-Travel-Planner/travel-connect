import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/presentation/trip_photo.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../state/shared_trip_controller.dart';
import 'use_trip_sheets.dart';

/// Nhờ AI chỉnh (RD-10h): mở ra đã chọn sẵn theo chuyến gốc, chỉ đổi điều khác mình.
class AdjustTripScreen extends ConsumerStatefulWidget {
  const AdjustTripScreen({super.key, required this.trip});

  final SharedTripSummary trip;

  @override
  ConsumerState<AdjustTripScreen> createState() => _AdjustTripScreenState();
}

class _AdjustTripScreenState extends ConsumerState<AdjustTripScreen> {
  late int _days = widget.trip.dayCount.clamp(adjustMinDays, adjustMaxDays);
  late AdjustCompanions _companions = companionsFor(widget.trip.travelerCount);
  final _wishes = <AdjustWish>{};
  final _budget = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _budget.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final result = await ref.read(adjustTripControllerProvider(widget.trip.id).notifier).submit(
          dayCount: _days,
          companions: _companions,
          budgetVnd: digitsValue(_budget.text),
          wishes: _wishes,
          note: _note.text,
        );
    if (!mounted || result == null) return;
    switch (result) {
      case Ok():
        // Chuyến đang lên lịch hiện ở danh sách chuyến; lớp điều hướng chưa có đường tới màn chờ RD-61.
        await ref.read(communityNavigatorProvider).openMyTrips(context);
      case Err(:final failure):
        showCommunitySnack(context, communityFailureText(context, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = ref.watch(adjustTripControllerProvider(widget.trip.id));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpace.s2),
              child: Row(
                children: [
                  AppIconButton(
                    icon: AppIcons.x,
                    label: l10n.sharedTripClose,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: AppSpace.s2),
                  Expanded(
                    child: Semantics(header: true, child: Text(l10n.adjustTripTitle, style: AppTypography.titleSm)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, AppSpace.s1, 20, AppSpace.s5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _origin(context),
                    _heading(l10n.adjustTripDaysQuestion),
                    _stepper(context),
                    _heading(l10n.adjustTripCompanionsQuestion),
                    Wrap(
                      spacing: AppSpace.s2,
                      runSpacing: AppSpace.s2,
                      children: [
                        for (final c in AdjustCompanions.values)
                          AppChip(
                            label: switch (c) {
                              AdjustCompanions.solo => l10n.adjustTripSolo,
                              AdjustCompanions.couple => l10n.adjustTripCouple,
                              AdjustCompanions.friends => l10n.adjustTripFriends,
                              AdjustCompanions.family => l10n.adjustTripFamily,
                            },
                            selected: _companions == c,
                            onPressed: () => setState(() => _companions = c),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.s5),
                    NumberInput(
                      label: l10n.sharedTripBudget,
                      fieldKey: const Key('adjustTripBudgetField'),
                      controller: _budget,
                      hint: l10n.sharedTripOptional,
                      money: true,
                    ),
                    _heading(l10n.adjustTripWishQuestion),
                    Wrap(
                      spacing: AppSpace.s2,
                      runSpacing: AppSpace.s2,
                      children: [
                        for (final w in AdjustWish.values)
                          AppChip(
                            label: switch (w) {
                              AdjustWish.relaxed => l10n.adjustTripWishRelaxed,
                              AdjustWish.cheaper => l10n.adjustTripWishCheaper,
                              AdjustWish.food => l10n.adjustTripWishFood,
                              AdjustWish.lessTravel => l10n.adjustTripWishLessTravel,
                            },
                            selected: _wishes.contains(w),
                            onPressed: () => setState(() => _wishes.contains(w) ? _wishes.remove(w) : _wishes.add(w)),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.s3),
                    TextField(
                      key: const Key('adjustTripNoteField'),
                      controller: _note,
                      minLines: 2,
                      maxLines: 4,
                      inputFormatters: [LengthLimitingTextInputFormatter(300)],
                      style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: l10n.adjustTripNote,
                        filled: true,
                        fillColor: AppColors.surface,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          borderSide: BorderSide(color: AppColors.primary, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s4),
          child: AppButton(
            label: l10n.adjustTripSubmit,
            icon: AppIcons.sparkleFill,
            block: true,
            busy: busy,
            onPressed: _submit,
          ),
        ),
      ),
    );
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: AppSpace.s5, bottom: AppSpace.s3),
        child: Semantics(
          header: true,
          child: Text(text, style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700)),
        ),
      );

  Widget _origin(BuildContext context) {
    final trip = widget.trip;
    return Row(
      children: [
        TripCover(
          trip: trip,
          size: const Size.square(72),
          radius: AppRadius.lg,
          isInfoButton: true,
          builder: (_, cover) => cover == null
              ? const SizedBox.shrink()
              : Padding(padding: const EdgeInsets.only(right: AppSpace.s3), child: cover),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(trip.title, style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700)),
              Text(
                context.l10n.adjustTripFrom(trip.author.displayName),
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stepper(BuildContext context) {
    final l10n = context.l10n;
    Widget button(IconData icon, String label, int step, bool enabled) => DecoratedBox(
          decoration: BoxDecoration(color: AppColors.primaryContainer, shape: BoxShape.circle),
          child: AppIconButton(
            icon: icon,
            label: label,
            onPressed: enabled ? () => setState(() => _days += step) : null,
          ),
        );
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          button(AppIcons.minus, l10n.adjustTripLessDays, -1, _days > adjustMinDays),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(l10n.adjustTripDayCount(_days), textAlign: TextAlign.center, style: AppTypography.titleSm),
            ),
          ),
          button(AppIcons.plus, l10n.adjustTripMoreDays, 1, _days < adjustMaxDays),
        ],
      ),
    );
  }
}
