import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/rd11_data.dart';
import '../data/rd14_data.dart';
import 'rd14_post_screen.dart';
import 'rd14_style.dart';

abstract final class Rd14Flow {
  static void openShare({
    required BuildContext context,
    required Trip trip,
    VoidCallback? onChanged,
  }) {
    Rd14Data.stateOf(trip);
    Rd14Style.sheet(
      context: context,
      child: _ShareSheet(trip: trip, onChanged: onChanged),
    );
  }

  static void openWhat({
    required BuildContext context,
    required Trip trip,
    VoidCallback? onChanged,
  }) {
    Rd14Style.sheet(
      context: context,
      child: _WhatSheet(trip: trip, onChanged: onChanged),
    );
  }

  static Future<void> openPost({
    required BuildContext context,
    required Trip trip,
    VoidCallback? onChanged,
  }) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => Rd14PostScreen(trip: trip, onChanged: onChanged),
        ),
      );

  static void openPostMenu({
    required BuildContext context,
    required Trip trip,
    required Offset anchor,
    VoidCallback? onChanged,
  }) {
    Rd14Style.pillMenu(
      context: context,
      anchor: anchor,
      items: [
        (Icons.edit_outlined, L10n.rd14EditPost, () => openPost(context: context, trip: trip, onChanged: onChanged)),
        (Icons.visibility_outlined, L10n.rd14WhoCanSee, () => openShare(context: context, trip: trip, onChanged: onChanged)),
        (Icons.delete_outline, L10n.rd14RemovePost, () {
          final state = Rd14Data.stateOf(trip);
          state.see = TripPrivacy.link;
          trip.see = TripPrivacy.link;
          onChanged?.call();
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd14RemovedPost)));
        }),
      ],
    );
  }

  static void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.trip, this.onChanged});

  final Trip trip;
  final VoidCallback? onChanged;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  Trip get trip => widget.trip;

  @override
  Widget build(BuildContext context) {
    final state = Rd14Data.stateOf(trip);
    final can = trip.hasPlan;
    final see = state.see;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Rd14Style.sheetHeader(
          L10n.rd14ShareTitle,
          subtitle: L10n.rd14ShareHint,
          onClose: () => Navigator.pop(context),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s3, 0),
          child: Row(
            children: [
              for (final mode in TripPrivacy.values) ...[
                if (mode.index > 0) const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: _PrivacyOption(
                    icon: Rd14Data.privacyIcon(mode),
                    label: Rd14Data.privacyLabel(mode),
                    selected: mode == see,
                    enabled: can || mode == TripPrivacy.me,
                    onTap: () => _select(mode),
                  ),
                ),
              ],
            ],
          ),
        ),
        Rd14Style.note(can ? Rd14Data.privacyHint(see) : L10n.rd14NoPlanHint),
        if (see != TripPrivacy.me) ...[
          Rd14Style.row(
            title: L10n.rd14What,
            subtitle: Rd14Data.whatOf(state.show),
            onTap: () { final host = Navigator.of(context).context; Navigator.pop(context); Rd14Flow.openWhat(context: host, trip: trip, onChanged: widget.onChanged); },
          ),
          if (see == TripPrivacy.all)
            Rd14Style.row(
              title: L10n.rd14ViewPost,
              subtitle: L10n.rd14InExplore,
              onTap: () { final host = Navigator.of(context); final changed = widget.onChanged; host.pop(); host.push<void>(MaterialPageRoute<void>(builder: (_) => _PostView(trip: trip, onChanged: changed))); },
            ),
          Rd14Style.twoButtons(
            left: L10n.rd14CopyLink,
            leftIcon: Icons.copy,
            onLeft: () => Rd14Flow._toast(context, L10n.rd14LinkCopied),
            right: L10n.rd14SendLink,
            rightIcon: Icons.share_outlined,
            onRight: () => Rd14Flow._toast(context, L10n.rd14ShareOpen),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s3, AppSpace.s5),
            child: AppButton(
              label: L10n.rd14NewLink,
              variant: AppButtonVariant.text,
              block: true,
              onPressed: () {
                state.linkVersion++;
                widget.onChanged?.call();
                setState(() {});
                Rd14Flow._toast(context, L10n.rd14LinkOldInvalid);
              },
            ),
          ),
        ] else
          const SizedBox(height: AppSpace.s5),
      ],
    );
  }

  void _select(TripPrivacy next) {
    final state = Rd14Data.stateOf(trip);
    final was = state.see;
    if (next == was) return;
    if (next == TripPrivacy.all) {
      final host = Navigator.of(context).context; Navigator.pop(context); Rd14Flow.openPost(context: host, trip: trip, onChanged: widget.onChanged);
      return;
    }
    setState(() {
      state.see = next;
      trip.see = next;
      if (next == TripPrivacy.me) state.linkVersion++;
    });
    widget.onChanged?.call();
    final text = next == TripPrivacy.me
        ? L10n.rd14LinkDisabled
        : was == TripPrivacy.all
            ? L10n.rd14Unpublished
            : L10n.rd14LinkEnabled;
    Rd14Flow._toast(context, text);
  }
}

class _PrivacyOption extends StatelessWidget {
  const _PrivacyOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        enabled: enabled,
        label: label,
        child: Material(
          color: selected ? AppColors.primaryContainer : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              constraints: const BoxConstraints(minHeight: 92),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1, vertical: AppSpace.s2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.surfaceVariant,
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 26,
                    color: !enabled
                        ? AppColors.textMuted
                        : selected
                            ? AppColors.onPrimaryContainer
                            : AppColors.primary,
                  ),
                  const SizedBox(height: AppSpace.s2),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: AppTypography.option.copyWith(
                          color: !enabled
                              ? AppColors.textMuted
                              : selected
                                  ? AppColors.onPrimaryContainer
                                  : AppColors.textPrimary,
                        ),
                        maxLines: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _WhatSheet extends StatefulWidget {
  const _WhatSheet({required this.trip, this.onChanged});

  final Trip trip;
  final VoidCallback? onChanged;

  @override
  State<_WhatSheet> createState() => _WhatSheetState();
}

class _WhatSheetState extends State<_WhatSheet> {
  void _back() {
    final host = Navigator.of(context).context;
    final trip = widget.trip;
    final changed = widget.onChanged;
    Navigator.pop(context);
    Rd14Flow.openShare(context: host, trip: trip, onChanged: changed);
  }

  @override
  Widget build(BuildContext context) {
    final state = Rd14Data.stateOf(widget.trip);
    final show = state.show;
    final gone = Rd14Data.isGone(widget.trip);
    final memories = Rd11Data.memoriesOf(widget.trip.id).length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Rd14Style.sheetHeader(
          L10n.rd14WhatTitle,
          subtitle: L10n.rd14ScheduleAlways,
          onClose: _back,
        ),
        Padding(
          padding: EdgeInsets.zero,
          child: Rd14Style.toggleList(
            items: [
              (L10n.rd14WhenGo, L10n.rd14WhenGo, gone ? Rd14Data.whenOf(widget.trip) : L10n.rd14WhenGoSoon, show.at),
              (L10n.rd14Cost, L10n.rd14Cost, Rd14Data.costOf(widget.trip), show.cost),
              if (memories > 0)
                (L10n.rd14MemoryPhotos, L10n.rd14MemoryPhotos, '$memories ${L10n.rd14PhotosCount}', show.pic),
            ],
            onChanged: (key) {
              setState(() {
                switch (key) {
                  case L10n.rd14WhenGo:
                    show.at = !show.at;
                  case L10n.rd14Cost:
                    show.cost = !show.cost;
                  case L10n.rd14MemoryPhotos:
                    show.pic = !show.pic;
                }
              });
              widget.onChanged?.call();
            },
          ),
        ),
        Rd14Style.note(L10n.rd14HiddenNote),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s3, AppSpace.s5),
          child: AppButton(
            label: L10n.rd14Done,
            block: true,
            onPressed: _back,
          ),
        ),
      ],
    );
  }
}

class _PostView extends StatefulWidget {
  const _PostView({required this.trip, this.onChanged});

  final Trip trip;
  final VoidCallback? onChanged;

  @override
  State<_PostView> createState() => _PostViewState();
}

class _PostViewState extends State<_PostView> {
  void _refresh() {
    widget.onChanged?.call();
    if (!mounted) return;
    setState(() {});
    final gone = Rd14Data.stateOf(widget.trip).see != TripPrivacy.all;
    if (gone && (ModalRoute.of(context)?.isCurrent ?? false)) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text(L10n.rd14ViewPost, style: AppTypography.titleLg)),
        body: ListView(
          padding: const EdgeInsets.all(AppSpace.s4),
          children: [
            Rd14PostPreview(
              trip: widget.trip,
              onMenu: (anchor) => Rd14Flow.openPostMenu(
                context: context,
                trip: widget.trip,
                anchor: anchor,
                onChanged: _refresh,
              ),
            ),
          ],
        ),
      );
}