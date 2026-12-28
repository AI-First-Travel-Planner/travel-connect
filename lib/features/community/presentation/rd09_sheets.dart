import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/app_state.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../itinerary/presentation/rd63/rd63_editor.dart';
import '../data/rd03_data.dart';
import '../data/rd09_data.dart';
import 'rd09_style.dart';

class Rd09SendSheet extends StatefulWidget {
  const Rd09SendSheet({super.key, required this.postId});

  final String postId;

  @override
  State<Rd09SendSheet> createState() => _Rd09SendSheetState();
}

class _Rd09SendSheetState extends State<Rd09SendSheet> {
  final Set<int> _selected = {};

  List<_Recipient> _recipients(List<Trip> trips) {
    final groupTrips = trips.where((t) => (t.people ?? 1) > 1).toList().reversed.toList();
    final rows = <_Recipient>[];
    for (final t in groupTrips) {
      rows.add(_Recipient(
        title: t.title,
        subtitle: L10n.rd09GroupSize(t.people ?? 1),
        photo: t.planDestinations?.isNotEmpty == true ? PlaceImage.keyFor(t.planDestinations!.first.name) : 'danang',
        isTrip: true,
      ));
    }
    for (final name in Rd09Data.friends) {
      final author = Rd09Data.authors.values.firstWhere((a) => a.name == name);
      rows.add(_Recipient(
        title: name,
        subtitle: L10n.rd09Friend,
        author: author,
        isTrip: false,
      ));
    }
    return rows;
  }

  void _toggle(int i) {
    setState(() {
      if (!_selected.remove(i)) _selected.add(i);
    });
  }

  void _copyLink() {
    Clipboard.setData(ClipboardData(text: 'travelconnect://post/${widget.postId}'));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd09Copied)));
  }

  void _send(List<_Recipient> recipients) {
    final app = AppScope.read(context);
    for (final i in _selected) {
      final r = recipients[i];
      final chat = r.isTrip
          ? (app.trips.where((t) => t.title == r.title).firstOrNull == null
              ? null
              : Rd03Data.openGroup(app.trips.where((t) => t.title == r.title).first, app))
          : Rd03Data.openDirect(r.title, app);
      if (chat == null) continue;
      if (r.isTrip) {
        Rd03Data.sendSharedTrip(chat, chat.tripId.toString());
      } else {
        Rd03Data.sendPost(chat, widget.postId);
      }
    }
    final names = _selected.map((i) => recipients[i].title).toList();
    final count = names.length;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(count > 1 ? L10n.rd09SentCount(count) : L10n.rd09SentTo(names.first))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trips = AppScope.of(context).trips;
    final list = _recipients(trips);
    final count = _selected.length;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        boxShadow: AppShadows.sheet,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s4, AppSpace.s2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      L10n.rd09SendToTitle,
                      style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: L10n.close,
                    icon: Icon(Icons.close, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(left: AppSpace.s5, right: AppSpace.s4),
                child: Column(
                  children: [
                    for (var i = 0; i < list.length; i++)
                      _RecipientRow(
                        recipient: list[i],
                        checked: _selected.contains(i),
                        onTap: () => _toggle(i),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s4, AppSpace.s4),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: L10n.rd09CopyLink,
                      icon: Icons.copy,
                      variant: AppButtonVariant.tonal,
                      onPressed: _copyLink,
                    ),
                  ),
                  const SizedBox(width: AppSpace.s3),
                  Expanded(
                    child: AppButton(
                      label: count > 0 ? L10n.rd09SendCount(count) : L10n.rd09SendOther,
                      icon: count > 0 ? Icons.send : Icons.share,
                      onPressed: count > 0 ? () => _send(list) : _copyLink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Recipient {
  const _Recipient({
    required this.title,
    required this.subtitle,
    this.photo,
    this.author,
    required this.isTrip,
  });

  final String title;
  final String subtitle;
  final String? photo;
  final Rd09Author? author;
  final bool isTrip;
}

class _RecipientRow extends StatelessWidget {
  const _RecipientRow({required this.recipient, required this.checked, required this.onTap});

  final _Recipient recipient;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        checked: checked,
        label: recipient.title,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 68),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                child: Row(
                  children: [
                    ClipOval(
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: recipient.isTrip
                            ? PlacePhoto(name: recipient.photo ?? 'danang')
                            : Rd09Style.avatar(recipient.author!, size: 48),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            recipient.title,
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            recipient.subtitle,
                            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: checked ? AppColors.primary : AppOverlay.transparent,
                        shape: BoxShape.circle,
                        border: checked ? null : Border.all(color: AppColors.border, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: checked ? Icon(Icons.check, size: 16, color: AppColors.onPrimary) : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class Rd09AddTripSheet extends StatefulWidget {
  const Rd09AddTripSheet({super.key, required this.post});

  final Rd09Post post;

  @override
  State<Rd09AddTripSheet> createState() => _Rd09AddTripSheetState();
}

class _Rd09AddTripSheetState extends State<Rd09AddTripSheet> {
  @override
  Widget build(BuildContext context) {
    final trips = AppScope.of(context).trips.where((t) => !t.end.isBefore(DateTime.now())).toList().reversed.toList();
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        boxShadow: AppShadows.sheet,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s4, AppSpace.s2),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          L10n.rd09AddTripTitle,
                          style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: AppSpace.s1),
                        Text(
                          widget.post.place,
                          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: L10n.close,
                    icon: Icon(Icons.close, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            if (trips.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s4, AppSpace.s5),
                child: Column(
                  children: [
                    Text(
                      L10n.rd09NoUpcoming,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpace.s4),
                    AppButton(
                      label: L10n.rd09PlanAi,
                      icon: Icons.auto_awesome,
                      block: true,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              )
            else
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(left: AppSpace.s5, right: AppSpace.s4, bottom: AppSpace.s4),
                  child: Column(
                    children: [
                      for (final trip in trips)
                        _TripRow(
                          title: trip.title,
                          subtitle: L10n.homePlan,
                          hasPlace: trip.ideas.contains(widget.post.place) ||
                              trip.days.any((d) => d.stops.any((s) => s.name == widget.post.place)),
                          onTap: () {
                            final app = AppScope.of(context);
                            final editor = ItineraryEditor.fromTrip(trip, app.nextStopId);
                            editor.addIdea(widget.post.place);
                            app.syncItinerary(trip, editor);
                            final nav = Navigator.of(context);
                            nav.pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(L10n.rd09AddedTo(trip.title))),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TripRow extends StatelessWidget {
  const _TripRow({
    required this.title,
    required this.subtitle,
    required this.hasPlace,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool hasPlace;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: title,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: hasPlace ? null : onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 68),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            hasPlace ? L10n.rd09TripHasPlace : subtitle,
                            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      hasPlace ? Icons.check : Icons.chevron_right,
                      color: hasPlace ? AppColors.textMuted : AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
