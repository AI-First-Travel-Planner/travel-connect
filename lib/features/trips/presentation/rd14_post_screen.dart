import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../data/rd11_data.dart';
import '../data/rd14_data.dart';
import 'rd14_style.dart';

class _PostState extends State<Rd14PostScreen> {
  late final TextEditingController _story = TextEditingController(text: widget.trip.desc);
  late final Rd14Show _show;
  late bool _edit;

  @override
  void initState() {
    super.initState();
    final state = Rd14Data.stateOf(widget.trip);
    _show = state.show.copy();
    _edit = state.see == TripPrivacy.all;
  }

  @override
  void dispose() {
    _story.dispose();
    super.dispose();
  }

  void _toggle(String key) {
    setState(() {
      switch (key) {
        case L10n.rd14WhenGo:
          _show.at = !_show.at;
        case L10n.rd14Cost:
          _show.cost = !_show.cost;
        case L10n.rd14MemoryPhotos:
          _show.pic = !_show.pic;
      }
    });
  }

  void _save() {
    final state = Rd14Data.stateOf(widget.trip);
    state
      ..see = TripPrivacy.all
      ..show = _show.copy()
      ..story = _story.text.trim();
    widget.trip
      ..see = TripPrivacy.all
      ..desc = state.story;
    widget.onChanged?.call();
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_edit ? L10n.rd14Saved : L10n.rd14Posted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final photos = Rd14Data.picsOf(trip, _show);
    final gone = Rd14Data.isGone(trip);
    final memories = Rd11Data.memoriesOf(trip.id).length;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: AppIconButton(
          icon: Icons.close,
          label: L10n.rd13Close,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          _edit ? L10n.rd14EditTitle : L10n.rd14PostTitle,
          style: AppTypography.titleLg,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpace.s4),
              children: [
                Stack(
                  alignment: Alignment.bottomLeft,
                  children: [
                    SizedBox(
                      height: 300,
                      child: PageView(
                        children: [
                          for (final photo in photos)
                            PlaceImage(name: photo, height: 300, width: double.infinity),
                        ],
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: AppOverlay.scrim,
                          stops: [0, 0.6, 1],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.s5, 0, AppSpace.s3, AppSpace.s3),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            Rd14Data.cityOf(trip),
                            style: AppTypography.titleCard.copyWith(color: AppColors.onPrimary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpace.s1),
                          Text(
                            Rd14Data.lineOf(trip, _show),
                            style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (photos.length > 1)
                      Positioned(
                        right: AppSpace.s4,
                        bottom: AppSpace.s4,
                        child: Row(
                          children: [
                            for (var i = 0; i < photos.length; i++)
                              Container(
                                width: 7,
                                height: 7,
                                margin: const EdgeInsets.only(left: AppSpace.s1),
                                decoration: BoxDecoration(
                                  color: AppColors.onPrimary.withValues(alpha: i == 0 ? 1 : 0.5),
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, 0),
                  child: TextField(
                    controller: _story,
                    maxLength: 300,
                    maxLines: 3,
                    minLines: 2,
                    buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
                    style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: L10n.rd14StoryHint,
                      hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg + 4),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s5, AppSpace.s5, AppSpace.s2),
                  child: Text(
                    L10n.rd14WhatTitle,
                    style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
                  child: Rd14Style.toggleList(
                    items: [
                      (L10n.rd14WhenGo, L10n.rd14WhenGo, gone ? Rd14Data.whenOf(trip) : L10n.rd14WhenGoSoon, _show.at),
                      (L10n.rd14Cost, L10n.rd14Cost, Rd14Data.costOf(trip), _show.cost),
                      if (memories > 0)
                        (L10n.rd14MemoryPhotos, L10n.rd14MemoryPhotos, '$memories ${L10n.rd14PhotosCount}', _show.pic),
                    ],
                    onChanged: _toggle,
                  ),
                ),
                Rd14Style.note(L10n.rd14HiddenNote),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s5),
            color: AppColors.background,
            child: AppButton(
              label: _edit ? L10n.rd14Save : L10n.rd14Post,
              block: true,
              onPressed: _save,
            ),
          ),
        ],
      ),
    );
  }
}

class Rd14PostScreen extends StatefulWidget {
  const Rd14PostScreen({super.key, required this.trip, this.onChanged});

  final Trip trip;
  final VoidCallback? onChanged;

  @override
  State<Rd14PostScreen> createState() => _PostState();
}

class Rd14PostPreview extends StatelessWidget {
  const Rd14PostPreview({
    super.key,
    required this.trip,
    required this.onMenu,
  });

  final Trip trip;
  final ValueChanged<Offset> onMenu;

  @override
  Widget build(BuildContext context) {
    final state = Rd14Data.stateOf(trip);
    final photos = Rd14Data.picsOf(trip, state.show);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s1, AppSpace.s2),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.person, color: AppColors.onPrimary),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(L10n.rd14You, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                      Text(
                        '${L10n.shareTrip} · ${L10n.rd14JustNow}',
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  label: L10n.rd14EditPost,
                  child: Builder(
                    builder: (btnCtx) => IconButton(
                      icon: const Icon(Icons.more_horiz, size: 20),
                      color: AppColors.textPrimary,
                      onPressed: () => onMenu(Rd14Style.anchorOf(btnCtx)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (photos.isNotEmpty)
            Stack(
              alignment: Alignment.bottomLeft,
              children: [
                SizedBox(
                  height: 260,
                  child: PageView(
                    children: [for (final photo in photos) PlaceImage(name: photo)],
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: AppOverlay.scrim,
                      stops: [0, 0.6, 1],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s5, AppSpace.s3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        Rd14Data.cityOf(trip),
                        style: AppTypography.titleCard.copyWith(color: AppColors.onPrimary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpace.s1),
                      Text(
                        Rd14Data.lineOf(trip, state.show),
                        style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (photos.length > 1)
                  Positioned(
                    right: AppSpace.s4,
                    bottom: AppSpace.s4,
                    child: Row(
                      children: [
                        for (var i = 0; i < photos.length; i++)
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.only(left: AppSpace.s1),
                            decoration: BoxDecoration(
                              color: AppColors.onPrimary.withValues(alpha: i == 0 ? 1 : 0.5),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          if (state.story.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s4),
              child: Text(
                state.story,
                style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}
