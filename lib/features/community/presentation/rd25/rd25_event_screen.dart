import 'package:flutter/material.dart';

import '../../../../app/app_state.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/models/models.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../../core/widgets/place_image.dart';
import '../../../itinerary/presentation/rd63/rd63_add_sheet.dart';
import '../../../itinerary/presentation/rd63/rd63_editor.dart';
import '../../data/rd04_data.dart';
import '../../data/rd06_data.dart';
import '../../data/rd08_data.dart';
import '../../data/rd25_data.dart';
import '../../data/rd50_models.dart';
import '../rd06/rd06_screen.dart';
import '../rd06/rd06_widgets.dart';
import '../rd09_comments_sheet.dart';
import '../rd50/rd50_flow.dart';
import 'rd25_sheets.dart';

class Rd25EventScreen extends StatefulWidget {
  const Rd25EventScreen({super.key, required this.event, this.onChanged});

  final Rd04Event event;
  final VoidCallback? onChanged;

  @override
  State<Rd25EventScreen> createState() => _Rd25EventScreenState();
}

class _Rd25EventScreenState extends State<Rd25EventScreen> {
  final ScrollController _scroll = ScrollController();
  final PageController _page = PageController();
  int _photo = 0;
  bool _past = false;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _page.dispose();
    super.dispose();
  }

  void _onScroll() {
    final past = _scroll.offset > 300;
    if (past != _past && mounted) setState(() => _past = past);
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {});
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final extra = Rd25Data.extraOf(event);
    final photos = extra.photos.isEmpty ? [event.photo] : extra.photos;
    final joined = Rd25Data.isJoined(event);
    final tag = Rd25Data.tagOf(event);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppOverlay.transparent,
        elevation: 0,
        scrolledUnderElevation: _past ? 1 : 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: L10n.back,
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: _past ? Text(event.name,
          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
          maxLines: 1, overflow: TextOverflow.ellipsis) : null,
        actions: [
          IconButton(
            onPressed: _share,
            tooltip: L10n.rd25Share,
            icon: Icon(Icons.send_outlined, color: AppColors.textPrimary),
          ),
        ],
      ),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: SizedBox(
              height: 236,
              child: PageView.builder(
                controller: _page,
                itemCount: photos.length,
                onPageChanged: (i) => setState(() => _photo = i),
                itemBuilder: (_, i) => PlacePhoto(name: photos[i]),
              ),
            ),
          ),
          if (photos.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  for (var i = 0; i < photos.length; i++)
                    AnimatedContainer(
                      duration: AppMotion.fast,
                      height: 7,
                      width: i == _photo ? 18 : 7,
                      decoration: BoxDecoration(
                        color: i == _photo ? AppColors.primary : AppColors.border,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                    ),
                ],
              ),
            )
          else
            const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(event.name, style: AppTypography.headlineSm.copyWith(
                  color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSpace.s3),
                Wrap(
                  spacing: AppSpace.s2,
                  runSpacing: AppSpace.s2,
                  children: [
                    _chip(event.kind, ''),
                    _chip(tag.label, tag.status),
                  ],
                ),
                const SizedBox(height: 20),
                _actions(),
                const SizedBox(height: 22),
                Text(event.summary, style: AppTypography.body.copyWith(
                  height: 25 / 16, color: AppColors.textSecondary)),
                const SizedBox(height: 26),
                  _sectionTitle(L10n.rd25Time),
                  _infoTile(Icons.schedule_outlined, Rd25Data.whenOf(event)),
                  _infoTile(Icons.access_time_outlined, Rd25Data.hourOf(event)),
                  if (extra.repeat.isNotEmpty)
                    _infoTile(Icons.repeat_outlined, extra.repeat),
                  if (extra.lunar != null && extra.lunar!.isNotEmpty)
                    _infoTile(Icons.nightlight_outlined, extra.lunar!),
                  if (Rd25Data.nextInDays(event) == null)
                    _infoTile(
                        Icons.help_outline, L10n.rd25CheckOrganizer),
                  if (event.tip.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.s3),
                    _infoTile(Icons.info_outline, event.tip),
                  ],
                  const SizedBox(height: AppSpace.s4),
                  _sectionTitle(L10n.rd25Place),
                  Material(
                    color: AppOverlay.transparent,
                    child: InkWell(
                      onTap: _openVenue,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                        padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                        child: Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 24, color: AppColors.primary),
                            const SizedBox(width: AppSpace.s3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    event.place,
                                    style: AppTypography.bodyMd.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    Rd25Data.addressOf(event),
                                    style: AppTypography.bodySm.copyWith(
                                        color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: AppColors.textSecondary),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Rd06MiniMap(
                    name: event.place,
                    city: event.city,
                    onDirections: _openVenue,
                  ),
                  const SizedBox(height: AppSpace.s4),
                  _sectionTitle(L10n.rd25Ticket),
                  _infoTile(
                    Icons.confirmation_number_outlined,
                    event.fee == null
                        ? '${L10n.rd25TicketUnknown} · ${L10n.rd25TicketUnknownSub}'
                        : Rd25Data.feeOf(event),
                  ),
                  const SizedBox(height: AppSpace.s4),
                  _sectionTitle(L10n.rd25Intro),
                  if (extra.texts.isNotEmpty)
                    Text(
                      _expanded || extra.texts.length == 1
                          ? extra.texts.join('\n\n')
                          : extra.texts.first,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                    )
                  else
                    Text(
                      event.summary,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                    ),
                  if (extra.texts.length > 1)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AppButton(
                        label: _expanded ? L10n.rd25Collapse : L10n.rd25SeeMore,
                        variant: AppButtonVariant.text,
                        icon: _expanded ? Icons.expand_less : Icons.expand_more,
                        onPressed: () => setState(() => _expanded = !_expanded),
                      ),
                    ),
                  const SizedBox(height: AppSpace.s4),
                  _sectionTitle(L10n.rd25Who),
                  _whoRow(),
                  const SizedBox(height: AppSpace.s4),
                  Text(
                    L10n.rd25UpdateNote,
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: _bottomBar(joined),
    );
  }

  Widget _chip(String label, String status) {
    final (bg, fg, icon) = switch (status) {
      'on' => (AppColors.success.withValues(alpha: 0.12), AppColors.success, Icons.circle),
      'to' => (AppColors.primaryContainer, AppColors.onPrimaryContainer, Icons.schedule),
      'no' => (AppColors.warningContainer, AppColors.onWarningContainer, Icons.info_outline),
      _ => (AppColors.surfaceVariant, AppColors.textPrimary, Icons.tag),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: fg, size: status == 'on' ? 10 : 17),
        const SizedBox(width: 6),
        Flexible(child: Text(label, style: AppTypography.label.copyWith(
          color: fg, fontWeight: FontWeight.w600))),
      ]),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.s2),
        child: Text(
          text,
          style: AppTypography.titleSm.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  Widget _infoTile(IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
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

  Widget _actions() {
    final event = widget.event;
    final saved = Rd25Data.isSaved(event);
    final inTrip = AppScope.read(context).trips.any(
          (t) => Rd25Data.inTripDay(t, event) >= 0 || Rd25Data.inTripIdeas(t, event),
        );
    return Row(
      children: [
        Expanded(
          child: _actionButton(
            icon: saved ? Icons.bookmark : Icons.bookmark_border,
            label: saved ? L10n.rd25Saved : L10n.rd25Save,
            onTap: _toggleSaved,
          ),
        ),
        Expanded(
          child: _actionButton(
            icon: inTrip ? Icons.check_circle_outline : Icons.add_location_alt_outlined,
            label: inTrip ? L10n.rd25InTrip : L10n.rd25AddToTrip,
            onTap: _openToTrip,
          ),
        ),
        Expanded(
          child: _actionButton(
            icon: Icons.directions_outlined,
            label: L10n.rd25Directions,
            onTap: _openVenue,
          ),
        ),
      ],
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) =>
      Material(
        color: AppOverlay.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1, vertical: AppSpace.s2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 58,
                    width: 58,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.card,
                    ),
                    child: Icon(icon, color: AppColors.primary),
                  ),
                  const SizedBox(height: AppSpace.s1),
                  Text(
                    label,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _whoRow() {
    final event = widget.event;
    final pals = [
      if (Rd25Data.isJoined(event)) L10n.rd25You,
      ...Rd25Data.palsOf(event, Rd08Data.blocked),
    ];
    final count = Rd25Data.attendeeCount(event);
    if (count <= 0) {
      return Text(L10n.rd25NoAttendee,
        style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary));
    }
    final faces = pals.take(3).toList();
    final names = pals.take(2).join(', ');
    return Material(
      color: AppOverlay.transparent,
      child: InkWell(
        onTap: () => showRd25WhoSheet(context, event: event),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
          child: Row(children: [
            if (faces.isNotEmpty) ...[
              SizedBox(
                height: 40,
                width: 40.0 + (faces.length - 1) * 28.0,
                child: Stack(children: [
                  for (var i = 0; i < faces.length; i++)
                    Positioned(left: i * 28.0, top: 0,
                      child: InitialsAvatar(name: faces[i], size: 40)),
                ]),
              ),
              const SizedBox(width: AppSpace.s3),
            ],
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(L10n.rd25People(count), style: AppTypography.titleMd.copyWith(
                  color: AppColors.textPrimary)),
                if (names.isNotEmpty)
                  Text(count > pals.take(2).length ? '$names${L10n.rd25AndOthers}' : names,
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              ],
            )),
            Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ]),
        ),
      ),
    );
  }

  Widget _bottomBar(bool joined) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.surfaceVariant)),
        ),
        padding: EdgeInsets.fromLTRB(
          AppSpace.s4,
          AppSpace.s3,
          AppSpace.s4,
          AppSpace.s3 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Row(
          children: [
            Expanded(
              child: AppButton(
                label: joined ? L10n.rd25Joining : L10n.rd25Join,
                icon: joined ? Icons.check : Icons.person_add_alt,
                variant: AppButtonVariant.tonal,
                block: true,
                onPressed: _toggleJoined,
              ),
            ),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: AppButton(
                label: L10n.rd25CheckIn,
                icon: Icons.camera_alt_outlined,
                variant: AppButtonVariant.primary,
                block: true,
                onPressed: _checkIn,
              ),
            ),
          ],
        ),
      );

  void _toast(String message, {VoidCallback? onUndo}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: onUndo == null
            ? null
            : SnackBarAction(label: L10n.rd25Undo, onPressed: onUndo),
      ),
    );
  }

  void _toggleSaved() {
    final app = AppScope.read(context);
    final value = Rd25Data.toggleSaved(app, widget.event);
    _refresh();
    _toast(value ? L10n.rd25SavedToast : L10n.rd25UnsavedToast);
  }

  void _toggleJoined() {
    final app = AppScope.read(context);
    final event = widget.event;
    final value = Rd25Data.toggleJoined(app, event);
    _refresh();
    _toast(
      value ? L10n.rd25JoinedToast : L10n.rd25UnjoinedToast,
      onUndo: () {
        if (Rd25Data.isJoined(event) != value) return;
        Rd25Data.toggleJoined(app, event);
        _refresh();
      },
    );
  }

  void _share() {
    Rd09FlowExtra.openSend(context: context, postId: widget.event.name);
  }

  void _openVenue() {
    rd06OpenPlace(context, widget.event.place, city: widget.event.city);
  }

  Future<void> _checkIn() async {
    final event = widget.event;
    final geo = Rd06Data.geo[Rd06Data.cleanName(event.place)];
    final place = Rd50Place(
      name: event.place,
      address: Rd25Data.addressOf(event),
      lat: geo?.lat,
      lng: geo?.lng,
      photo: event.photo,
    );
    await Rd50Flow.open(context, args: Rd50Args(place: place));
    if (mounted) _refresh();
  }

  Future<void> _openToTrip() async {
    final trip = await showRd25ToTripSheet(context, event: widget.event);
    if (trip == null || !mounted) return;
    await _addToTrip(trip);
  }

  Future<void> _addToTrip(Trip trip) async {
    final event = widget.event;
    final app = AppScope.read(context);
    final fit = Rd25Data.fitInTrip(event, trip);
    final day = fit < 0 ? 0 : fit;
    final editor = ItineraryEditor.fromTrip(trip, app.nextStopId);
    final put = Rd25Data.putOf(event);
    final last = editor.dayAt(day).stops.isEmpty ? null : editor.dayAt(day).stops.last;
    final start = put.start ??
        (last == null ? 540 : (last.time + last.length + 30).clamp(0, 1320));
    final result = await showRd63AddSheet(
      context,
      editor: editor,
      args: Rd63AddArgs(
        name: event.name,
        photo: event.photo,
        duration: put.duration,
      ),
      dayIndex: day,
      startMinutes: start,
    );
    if (result == null || !mounted) return;
    if (result.mode == 1) {
      editor.addIdea(result.args.name);
      app.syncItinerary(trip, editor);
      _refresh();
      _toast(L10n.keptIdea);
      return;
    }
    if (result.mode == 2) {
      editor.addSpare(result.args.name);
      app.syncItinerary(trip, editor);
      _refresh();
      _toast(L10n.keptIdea);
      return;
    }
    final kind = result.args.kind == StopKind.eat || result.placeType == 0
        ? StopKind.eat
        : ItineraryEditor.kindOfType(result.placeType);
    final note = put.note.isNotEmpty
        ? put.note
        : (result.note.isEmpty ? null : result.note);
    final stop = Stop(
      id: editor.allocateId(),
      name: event.name,
      time: result.time,
      length: result.length,
      kind: kind,
      address: Rd25Data.addressOf(event),
      mine: true,
      note: note,
      type: result.placeType,
      openHours: put.openHours,
    );
    editor.addStop(stop, result.dayIndex);
    app.syncItinerary(trip, editor);
    _refresh();
    _toast(L10n.addedToDay(result.dayIndex + 1));
  }
}
