import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../expenses/data/expense_models.dart';
import '../../data/rd50_models.dart';
import 'rd50_place_screen.dart';
import 'rd50_sheets.dart';
import 'rd50_widgets.dart';

class Rd50RichEditor extends StatefulWidget {
  const Rd50RichEditor({
    super.key,
    required this.text,
    required this.onChanged,
  });

  final Rd50RichText text;
  final ValueChanged<Rd50RichText> onChanged;

  @override
  State<Rd50RichEditor> createState() => _Rd50RichEditorState();
}

class _Rd50RichEditorState extends State<Rd50RichEditor> {
  late final TextEditingController _controller;
  bool _bold = false;
  bool _italic = false;
  bool _bullet = false;
  bool _ignore = false;

  @override
  void initState() {
    super.initState();
    if (widget.text.spans.isNotEmpty) {
      final initial = widget.text.spans.first;
      _bold = initial.bold;
      _italic = initial.italic;
      _bullet = initial.bullet;
    }
    _controller = TextEditingController();
    for (var i = 0; i < widget.text.spans.length; i++) {
      if (i > 0) _controller.text += '\n';
      _controller.text += widget.text.spans[i].text;
    }
    _controller.addListener(_onText);
  }

  void _emit() {
    _ignore = true;
    widget.onChanged(Rd50RichText(
      [
        Rd50Span(
          _controller.text,
          bold: _bold,
          italic: _italic,
          bullet: _bullet,
        ),
      ],
      _controller.text,
    ));
    _ignore = false;
  }

  void _onText() {
    if (_ignore) return;
    _emit();
  }

  @override
  void dispose() {
    _controller.removeListener(_onText);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            minLines: 4,
            maxLines: 12,
            style: AppTypography.body.copyWith(
              color: AppColors.textPrimary,
              fontWeight: _bold ? FontWeight.w700 : FontWeight.w400,
              fontStyle: _italic ? FontStyle.italic : FontStyle.normal,
            ),
            decoration: InputDecoration(
              hintText: L10n.rd50FeelingsHint,
              hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(AppSpace.s4),
            ),
          ),
          const SizedBox(height: AppSpace.s2),
          Row(
            children: [
              _FormatButton(
                icon: Icons.format_bold,
                label: L10n.rd50Bold,
                selected: _bold,
                onTap: () {
                  setState(() => _bold = !_bold);
                  _emit();
                },
              ),
              _FormatButton(
                icon: Icons.format_italic,
                label: L10n.rd50Italic,
                selected: _italic,
                onTap: () {
                  setState(() => _italic = !_italic);
                  _emit();
                },
              ),
              _FormatButton(
                icon: Icons.format_list_bulleted,
                label: L10n.rd50Bullets,
                selected: _bullet,
                onTap: () {
                  setState(() => _bullet = !_bullet);
                  _emit();
                },
              ),
              _FormatButton(
                icon: Icons.format_list_numbered,
                label: L10n.rd50Bullets,
                selected: false,
                onTap: () {
                  final next = _controller.text.isEmpty
                      ? '1. '
                      : '${_controller.text}${_controller.text.endsWith('\n') ? '' : '\n'}1. ';
                  _controller.text = next;
                  _controller.selection = TextSelection.collapsed(offset: next.length);
                },
              ),
            ],
          ),
        ],
      );
}

class _FormatButton extends StatelessWidget {
  const _FormatButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
        icon: Icon(
          icon,
          color: selected ? AppColors.primary : AppColors.textSecondary,
          size: 20,
        ),
        tooltip: label,
        onPressed: onTap,
      );
}

class Rd50WriteScreen extends StatefulWidget {
  const Rd50WriteScreen({
    super.key,
    required this.draft,
    required this.initialSignature,
    required this.trips,
    required this.onChanged,
    required this.onPublish,
    required this.onDiscard,
    required this.onEditPhoto,
  });

  final Rd50Draft draft;
  final String initialSignature;
  final List<Trip> trips;
  final ValueChanged<VoidCallback> onChanged;
  final ValueChanged<Rd50Draft> onPublish;
  final VoidCallback onDiscard;
  final ValueChanged<int?> onEditPhoto;

  @override
  State<Rd50WriteScreen> createState() => _Rd50WriteScreenState();
}

class _Rd50WriteScreenState extends State<Rd50WriteScreen> {
  final _photos = ScrollController();


  Trip? get _trip {
    final id = widget.draft.tripId;
    if (id == null) return null;
    for (final t in widget.trips) {
      if (t.id == id) return t;
    }
    return null;
  }

  void _update(VoidCallback fn) {
    widget.onChanged(fn);
    if (mounted) setState(() {});
  }

  Future<void> _confirmLeave() async {
    final c = widget.draft;
    if (c.signature() == widget.initialSignature) {
      widget.onDiscard();
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          c.id == null ? L10n.rd50LeaveNewTitle : L10n.rd50LeaveEditTitle,
          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
        ),
        content: Text(
          L10n.rd50LeaveBody,
          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(L10n.rd50Stay),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(L10n.rd50Discard),
          ),
        ],
      ),
    );
    if (mounted && leave == true) widget.onDiscard();
  }

  Future<void> _openPlace() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd50PlaceScreen(
          draft: widget.draft,
          onChanged: widget.onChanged,
          onFinish: () => Navigator.of(context).pop(),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openCost() async {
    final c = widget.draft;
    final trip = _trip;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface.withValues(alpha: 0),
      builder: (_) => Rd50CostSheet(
        cost: c.cost,
        hasTrip: trip != null,
        tripTitle: trip == null ? '' : trip.planName ?? trip.destinations.map((d) => d.name).join(', '),
        memberCount: trip == null ? 1 : Rd22Repository.membersOf(trip.id).length,
        onSave: (cost) {
          _update(() => c.cost = cost);
          Navigator.of(context).pop();
        },
        onRemove: () {
          _update(() => c.cost = null);
          Navigator.of(context).pop();
        },
      ),
    );
  }

  Future<void> _openDay() async {
    final offset = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.surface.withValues(alpha: 0),
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => Rd50Sheet(
        title: L10n.rd50DayTitle,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (var d = 0; d < 7; d++)
              Rd50OptionRow(
                label: Rd50Data.dayLabel(d),
                subtitle: Rd50Data.daySubLabel(d),
                selected: widget.draft.dayOffset == d,
                onTap: () => Navigator.of(context).pop(d),
              ),
          ],
        ),
      ),
    );
    if (mounted && offset != null) _update(() => widget.draft.dayOffset = offset);
  }

  Future<void> _openTrip() async {
    final selection = await showModalBottomSheet<({int? id})>(
      context: context,
      backgroundColor: AppColors.surface.withValues(alpha: 0),
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => Rd50Sheet(
        title: L10n.rd50DayPickerTitle,
        subtitle: L10n.rd50DayPickerSub,
        child: ListView(
          shrinkWrap: true,
          children: [
            Rd50OptionRow(
              label: L10n.rd50NoTrip,
              selected: widget.draft.tripId == null,
              onTap: () => Navigator.of(context).pop((id: null,)),
            ),
            for (final t in widget.trips.reversed)
              Rd50OptionRow(
                label: t.planName ?? 'Chuyến đi',
                subtitle: '${dayMonth(t.start)} – ${dayMonth(t.end)}',
                selected: widget.draft.tripId == t.id,
                onTap: () => Navigator.of(context).pop((id: t.id,)),
              ),
          ],
        ),
      ),
    );
    if (!mounted || selection == null) return;
    final id = selection.id;
    if (id != widget.draft.tripId) {
      _update(() {
        widget.draft.tripId = id;
        widget.draft.tripAuto = false;
      });
    }
  }

  Future<void> _openSee() async {
    final see = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface.withValues(alpha: 0),
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => Rd50Sheet(
        title: L10n.rd50SeeTitle,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in Rd50Data.seeOptions)
              Rd50OptionRow(
                label: option.$2,
                subtitle: option.$3,
                selected: widget.draft.see == option.$1,
                onTap: () => Navigator.of(context).pop(option.$1),
              ),
          ],
        ),
      ),
    );
    if (mounted && see != null) _update(() => widget.draft.see = see);
  }

  void _setStar(int mark, int star) => _update(() {
        widget.draft.scores[mark] = widget.draft.scores[mark] == star ? 0 : star;
      });

  @override
  void dispose() {
    _photos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.draft;
    final place = c.place;
    final verified = Rd50Data.isVerified(c);
    final date = Rd50Data.dayLabel(c.dayOffset);
    final see = Rd50Data.seeOptions.firstWhere(
      (x) => x.$1 == c.see,
      orElse: () => Rd50Data.seeOptions.first,
    );
    final trip = _trip;
    final submitLabel = c.id != null
        ? L10n.rd50SavePost
        : (c.see == 'me' ? L10n.rd50SaveCheckin : L10n.rd50Publish);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.surface.withValues(alpha: 0),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: L10n.back,
          onPressed: _confirmLeave,
        ),
        title: Text(
          c.id == null ? L10n.rd50WriteTitle : L10n.rd50EditTitle,
          style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpace.s5),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s2),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: SizedBox(
                            width: 42,
                            height: 42,
                            child: place?.photo == null
                                ? ColoredBox(
                                    color: AppColors.primaryContainer,
                                    child: Icon(Icons.place_outlined, color: AppColors.primary),
                                  )
                                : Rd50PhotoView(
                                    shot: Rd50Photo(photo: place!.photo!),
                                    showTag: false,
                                    compact: true,
                                  ),
                          ),
                        ),
                        const SizedBox(width: AppSpace.s3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                place?.name ?? 'Chưa có nơi',
                                style: AppTypography.body.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                place == null ? '' : Rd50Data.addressOf(place),
                                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        AppButton(
                          label: L10n.rd50ChangePlace,
                          variant: AppButtonVariant.secondary,
                          onPressed: _openPlace,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                    child: verified
                        ? Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                size: 18,
                                color: AppColors.success,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                L10n.rd50HereNow,
                                style: AppTypography.bodyMd.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.my_location,
                                size: 18,
                                color: AppColors.warning,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _unverifiedText(c),
                                  style: AppTypography.bodyMd.copyWith(color: AppColors.warning),
                                ),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: AppSpace.s3),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: ListView.separated(
                              controller: _photos,
                              scrollDirection: Axis.horizontal,
                              itemCount: c.photos.length,
                              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
                              itemBuilder: (_, i) => InkWell(
                                onTap: () => widget.onEditPhoto(i),
                                child: Rd50Thumb(shot: c.photos[i], size: 52),
                              ),
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => widget.onEditPhoto(null),
                          icon: const Icon(Icons.edit_outlined),
                          label: Text(L10n.rd50EditPhotos),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, 0),
                    child: Rd50RichEditor(
                      key: ValueKey('editor-${c.id ?? 'new'}'),
                      text: c.text,
                      onChanged: (text) => _update(() => c.text = text),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s3),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                    child: Text(
                      L10n.rd50RateTitle,
                      style: AppTypography.titleMd.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s1, AppSpace.s3, 0),
                    child: Column(
                      children: [
                        for (var mark = 0; mark < Rd50Data.marks.length; mark++)
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Icon(
                                      Rd50Data.markIcons[mark],
                                      size: 18,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: AppSpace.s2),
                                    Flexible(
                                      child: Text(
                                        Rd50Data.marks[mark],
                                        style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              for (var star = 1; star <= 5; star++)
                                Semantics(
                                  button: true,
                                  selected: c.scores[mark] == star,
                                  label: '${Rd50Data.marks[mark]} $star ${L10n.rd50Stars}',
                                  child: IconButton(
                                    icon: Icon(
                                      star <= c.scores[mark] ? Icons.star_rounded : Icons.star_border_rounded,
                                      size: 26,
                                      color: star <= c.scores[mark]
                                          ? AppColors.warning
                                          : AppColors.textMuted,
                                    ),
                                    onPressed: () => _setStar(mark, star),
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.s3),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                    child: Wrap(
                      spacing: AppSpace.s2,
                      runSpacing: AppSpace.s2,
                      children: [
                        Rd50Chip(
                          label: date,
                          icon: Icons.calendar_today_outlined,
                          compact: true,
                          onPressed: _openDay,
                        ),
                        if (c.cost != null && c.cost!.showInPost)
                          Rd50Chip(
                            label: L10n.rd50SpentLabel(money(c.cost!.amount)),
                            icon: Icons.payments_outlined,
                            compact: true,
                            onPressed: _openCost,
                          )
                        else
                          Rd50Chip(
                            label: L10n.rd50RecordCost,
                            icon: Icons.add_circle_outline,
                            compact: true,
                            onPressed: _openCost,
                          ),
                        Rd50Chip(
                          label: trip == null ? L10n.rd50NoTrip : (trip.planName ?? 'Chuyến đi'),
                          icon: Icons.luggage_outlined,
                          compact: true,
                          onPressed: _openTrip,
                        ),
                        Rd50Chip(
                          label: see.$2,
                          icon: see.$4,
                          compact: true,
                          onPressed: _openSee,
                        ),
                      ],
                    ),
                  ),
                  if (!verified)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, 0),
                      child: Text(
                        L10n.rd50Unverified,
                        style: AppTypography.caption.copyWith(color: AppColors.warning),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s4),
              child: AppButton(
                label: submitLabel,
                block: true,
                onPressed: place == null || c.photos.isEmpty ? null : () => widget.onPublish(c),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _unverifiedText(Rd50Draft c) {
    final place = c.place;
    if (place == null || place.lat == null || place.lng == null) return L10n.rd50NoCoordinates;
    final d = Rd50Data.distanceOf(place);
    if (d != null && d >= 1) return L10n.rd50DistanceFromHere(Rd50Data.kmText(d));
    return L10n.rd50PastDay;
  }
}
