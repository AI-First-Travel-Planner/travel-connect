import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/format/date_time_format.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/comment_thread.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../state/post_controller.dart';
import 'post_sheets.dart';

/// Tấm "Thêm vào chuyến nào?" (RD-09g). [context] phải nằm dưới `ScaffoldMessenger` của màn gọi.
Future<void> showAddPlaceSheet(BuildContext context, WidgetRef ref, PostPlace place) async {
  final actions = ref.read(postActionsProvider);
  final navigator = ref.read(communityNavigatorProvider);
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  var plan = false;
  final trip = await showPostSheet<TripPick>(
    context,
    builder: (sheetContext) => _AddPlaceSheet(
      place: place,
      onPlan: () {
        plan = true;
        Navigator.of(sheetContext).pop();
      },
    ),
  );
  // Lớp điều hướng chưa có đường tới RD-01, mở danh sách chuyến.
  if (plan && context.mounted) await navigator.openMyTrips(context);
  if (trip == null || !messenger.mounted) return;
  showUndoSnack(
    messenger,
    text: l10n.postPlaceAdded(trip.title),
    undoLabel: l10n.communityUndo,
    onUndo: () async {
      final failure = await actions.removePlace(placeId: place.placeId, tripId: trip.tripId);
      if (failure != null && messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(communityFailureText(messenger.context, failure))));
      }
    },
  );
}

class _AddPlaceSheet extends ConsumerStatefulWidget {
  const _AddPlaceSheet({required this.place, required this.onPlan});

  final PostPlace place;
  final VoidCallback onPlan;

  @override
  ConsumerState<_AddPlaceSheet> createState() => _AddPlaceSheetState();
}

class _AddPlaceSheetState extends ConsumerState<_AddPlaceSheet> {
  bool _adding = false;

  Future<void> _pick(BuildContext context, TripPick trip) async {
    if (_adding) return;
    _adding = true;
    final failure =
        await ref.read(postActionsProvider).addPlace(placeId: widget.place.placeId, tripId: trip.tripId);
    _adding = false;
    if (!context.mounted) return;
    if (failure != null) {
      showCommunitySnack(context, communityFailureText(context, failure));
      return;
    }
    Navigator.of(context).pop(trip);
  }

  @override
  Widget build(BuildContext context) {
    final provider = tripsForPlaceProvider(widget.place.placeId);
    final trips = ref.watch(provider);
    return PostSheetFrame(
      builder: (context, maxHeight) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PostSheetHeader(title: context.l10n.postPickTripTitle, subtitle: widget.place.name),
              Flexible(
                child: trips.when(
                  skipLoadingOnReload: true,
                  loading: () => const StateView.loading(),
                  error: (error, _) => postSheetFailure(context, error, () => ref.invalidate(provider)),
                  data: (list) => SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: AppSpace.s4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: list.isEmpty
                          ? _noTrips(context)
                          : [for (final trip in list) _row(context, trip)],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _noTrips(BuildContext context) => [
        Padding(
          padding: const EdgeInsets.all(AppSpace.s4 + AppSpace.s1),
          child: Text(context.l10n.postNoTrips,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
          child: AppButton(
            label: context.l10n.postPlanWithAi,
            icon: AppIcons.sparkleFill,
            block: true,
            onPressed: widget.onPlan,
          ),
        ),
      ];

  Widget _row(BuildContext context, TripPick trip) {
    final added = trip.state == TripPickState.alreadyHasPlace;
    final subtitle = added ? context.l10n.postTripHasPlace : _dates(trip.startDate, trip.endDate);
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: !added,
        child: InkWell(
          onTap: added ? null : () => _pick(context, trip),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4 + AppSpace.s1, vertical: AppSpace.s3),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(trip.title,
                            style: AppTypography.titleMd
                                .copyWith(color: added ? AppColors.textMuted : AppColors.textPrimary)),
                        if (subtitle != null)
                          Text(subtitle, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  if (!added) Icon(AppIcons.caretRight, size: 20, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// "12/12 – 14/12/2026"; thiếu ngày thì không ghi.
  static String? _dates(String? start, String? end) {
    if (start == null) return null;
    final from = formatCalendarDate(start);
    if (end == null || end == start) return from;
    final to = formatCalendarDate(end);
    final sameYear = from.substring(6) == to.substring(6);
    return '${sameYear ? from.substring(0, 5) : from} – $to';
  }
}
