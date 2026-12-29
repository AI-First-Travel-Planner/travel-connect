import 'package:flutter/material.dart';

import '../../../../app/app_state.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../data/rd04_data.dart';
import '../../data/rd08_data.dart';
import '../../data/rd25_data.dart';
import '../rd08_profile_screen.dart';
import '../rd09_style.dart';

Future<Trip?> showRd25ToTripSheet(BuildContext context, {required Rd04Event event}) {
  return showAppSheet<Trip>(
    context: context,
    child: Rd25ToTripSheet(event: event),
  );
}

class Rd25ToTripSheet extends StatelessWidget {
  const Rd25ToTripSheet({super.key, required this.event});

  final Rd04Event event;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.read(context);
    final trips = Rd25Data.tripsOf(app);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Rd09Style.sheetHeader(
              L10n.rd25WhichTrip,
              subtitle: event.name,
              onClose: () => Navigator.of(context).pop(),
            ),
            if (trips.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s5),
                child: Text(
                  L10n.rd25NoTrip,
                  style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                ),
              )
            else
              for (final trip in trips) _tripTile(context, trip),
          ],
        ),
      ),
    );
  }

  Widget _tripTile(BuildContext context, Trip trip) {
    final fit = Rd25Data.fitInTrip(event, trip);
    final inDay = Rd25Data.inTripDay(trip, event);
    final inIdeas = Rd25Data.inTripIdeas(trip, event);
    final unknown = Rd25Data.nextInDays(event) == null;
    final canAdd = fit >= 0 && inDay < 0 && !inIdeas;
    final String note;
    if (inDay >= 0) {
      note = '${L10n.rd25InTrip} · ${L10n.addedToDay(inDay + 1)}';
    } else if (inIdeas) {
      note = L10n.rd25InTrip;
    } else if (fit < 0) {
      note = L10n.rd25NotInDays;
    } else if (unknown) {
      note = L10n.rd25DateUnknownChoose;
    } else {
      note = '${L10n.rd25Time}: ${Rd25Data.whenOf(event)}';
    }
    final places = trip.destinations.map((d) => d.name).join(', ');
    final range = '${Rd25Data.fullDate(trip.start)} – ${Rd25Data.fullDate(trip.end)}';
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s3),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: canAdd ? () => Navigator.of(context).pop(trip) : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin),
            padding: const EdgeInsets.all(AppSpace.s4),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.surfaceVariant),
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.title,
                        style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpace.s1),
                      Text(
                        places.isEmpty ? range : '$places · $range',
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpace.s1),
                      Text(
                        note,
                        style: AppTypography.bodySm.copyWith(
                          color: canAdd ? AppColors.primary : AppColors.textSecondary,
                          fontWeight: canAdd ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s3),
                Icon(
                  inDay >= 0 || inIdeas
                      ? Icons.check_circle_outline
                      : canAdd
                          ? Icons.arrow_forward_ios
                          : Icons.event_busy_outlined,
                  color: canAdd ? AppColors.primary : AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showRd25WhoSheet(BuildContext context, {required Rd04Event event}) {
  return showAppSheet<void>(
    context: context,
    child: Rd25WhoSheet(event: event),
  );
}

class Rd25WhoSheet extends StatefulWidget {
  const Rd25WhoSheet({super.key, required this.event});

  final Rd04Event event;

  @override
  State<Rd25WhoSheet> createState() => _Rd25WhoSheetState();
}

class _Rd25WhoSheetState extends State<Rd25WhoSheet> {
  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final pals = Rd25Data.palsOf(event, Rd08Data.blocked);
    final joined = Rd25Data.isJoined(event);
    final names = <String>[if (joined) L10n.rd25You, ...pals];
    final rest = Rd25Data.attendeeCount(event) - names.length;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Rd09Style.sheetHeader(
              L10n.rd25Who,
              subtitle: L10n.rd25People(Rd25Data.attendeeCount(event)),
              onClose: () => Navigator.of(context).pop(),
            ),
            if (names.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s5),
                child: Text(
                  L10n.rd25NoAttendee,
                  style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                ),
              )
            else
              for (final name in names) _personRow(name),
            if (rest > 0) ...[
              const SizedBox(height: AppSpace.s3),
              Text(
                L10n.rd25RestUnnamed(rest, names.isNotEmpty),
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _personRow(String name) {
    final isYou = name == L10n.rd25You;
    final following = !isYou && Rd08Data.isFollowing(name);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
      child: Row(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            onTap: isYou ? null : () => _openProfile(name),
            child: InitialsAvatar(name: name, size: 48),
          ),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: InkWell(
              onTap: isYou ? null : () => _openProfile(name),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    name,
                    style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.s3),
          if (isYou)
            Text(
              L10n.rd25You,
              style: AppTypography.label.copyWith(color: AppColors.textSecondary),
            )
          else
            AppButton(
              label: following ? L10n.rd25Following : L10n.rd25Follow,
              variant: following ? AppButtonVariant.secondary : AppButtonVariant.tonal,
              onPressed: () {
                Rd08Data.setFollowing(name, !following);
                if (mounted) setState(() {});
              },
            ),
        ],
      ),
    );
  }

  Future<void> _openProfile(String name) async {
    await Rd08Flow.open(context: context, name: name, onChanged: () {
      if (mounted) setState(() {});
    });
    if (mounted) setState(() {});
  }
}
