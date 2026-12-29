import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart' show dateRange;
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/place_image.dart';
import '../../data/rd06_data.dart';
import '../rd09_style.dart';
import 'rd06_widgets.dart';

Widget rd06SheetFrame({required BuildContext context, required Widget child}) => Material(
      color: AppColors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: AppSpace.s4),
            child: child,
          ),
        ),
      ),
    );

Widget rd06SheetRow({
  required IconData icon,
  required String title,
  String? subtitle,
  bool trailingCheck = false,
  bool trailingWarning = false,
  required VoidCallback onTap,
}) => Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
            child: Row(
              children: [
                Icon(icon, size: 24, color: AppColors.primary),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      if (subtitle != null && subtitle.isNotEmpty) ...[
                        const SizedBox(height: AppSpace.s1),
                        Text(
                          subtitle,
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailingCheck)
                  Icon(Icons.check, size: 20, color: AppColors.primary)
                else if (trailingWarning)
                  Icon(Icons.warning_amber_rounded, size: 20, color: AppColors.warning)
                else
                  Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );

class Rd06SaveSheet extends StatefulWidget {
  const Rd06SaveSheet({
    super.key,
    required this.name,
    required this.address,
    required this.photo,
    required this.kind,
    required this.initialSaved,
    required this.initialNote,
    required this.onNoteChanged,
  });

  final String name;
  final String address;
  final String? photo;
  final int kind;
  final bool initialSaved;
  final String initialNote;
  final ValueChanged<String> onNoteChanged;

  @override
  State<Rd06SaveSheet> createState() => _Rd06SaveSheetState();
}

class _Rd06SaveSheetState extends State<Rd06SaveSheet> {
  late final TextEditingController _note = TextEditingController(text: widget.initialNote);
  late final bool _saved = widget.initialSaved;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _saveNote() => widget.onNoteChanged(_note.text);

  @override
  Widget build(BuildContext context) {
    return rd06SheetFrame(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Rd09Style.sheetHeader(
            L10n.rd06SaveOrAdd,
            onClose: () => Navigator.of(context).pop(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: SizedBox(
                        width: 64,
                        height: 64,
                        child: widget.photo == null || widget.photo!.isEmpty
                            ? Container(
                                color: AppColors.primaryContainer,
                                alignment: Alignment.center,
                                child: Icon(rd06KindIcon(widget.kind), size: 28, color: AppColors.primary),
                              )
                            : PlacePhoto(name: widget.photo!),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.name,
                            style: AppTypography.bodyLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpace.s1),
                          Text(
                            widget.address,
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.s3),
                Semantics(
                  label: L10n.rd06NoteLabel,
                  child: TextField(
                    controller: _note,
                    minLines: 2,
                    maxLines: 3,
                    maxLength: 300,
                    onChanged: widget.onNoteChanged,
                    style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: AppColors.surfaceVariant,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        borderSide: BorderSide.none,
                      ),
                      hintText: L10n.rd06NoteHint,
                      hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                      contentPadding: const EdgeInsets.all(AppSpace.s4),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.s2),
                rd06SheetRow(
                  icon: Icons.card_travel_outlined,
                  title: L10n.rd06AddToTrip,
                  subtitle: L10n.rd06AddToTripSub,
                  onTap: () {
                    _saveNote();
                    Navigator.of(context).pop('add');
                  },
                ),
                rd06SheetRow(
                  icon: _saved ? Icons.bookmark : Icons.bookmark_border,
                  title: _saved ? L10n.rd06Saved : L10n.rd06SavePlace,
                  subtitle: _saved ? L10n.rd06SavedUnsaveSub : L10n.rd06SaveSub,
                  onTap: () {
                    _saveNote();
                    Navigator.of(context).pop(_saved ? 'unsaved' : 'saved');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Rd06AddTripSheet extends StatelessWidget {
  const Rd06AddTripSheet({
    super.key,
    required this.name,
    required this.trips,
    required this.statusOf,
    required this.farOf,
    required this.onPick,
    required this.onAiPlan,
  });

  final String name;
  final List<Trip> trips;
  final String Function(Trip trip) statusOf;
  final String Function(Trip trip) farOf;
  final void Function(BuildContext sheetContext, Trip trip) onPick;
  final VoidCallback onAiPlan;

  @override
  Widget build(BuildContext context) {
    return rd06SheetFrame(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Rd09Style.sheetHeader(
            L10n.rd06WhichTrip,
            subtitle: name,
            onClose: () => Navigator.of(context).pop(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
            child: trips.isEmpty
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        L10n.rd06NoTrip,
                        style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppSpace.s4),
                      AppButton(
                        label: L10n.rd06AiPlan,
                        icon: Icons.auto_awesome_outlined,
                        block: true,
                        onPressed: onAiPlan,
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final trip in trips)
                        rd06SheetRow(
                          icon: Icons.card_travel_outlined,
                          title: trip.title,
                          subtitle: [
                            if (statusOf(trip).isNotEmpty) statusOf(trip),
                            if (statusOf(trip).isEmpty) dateRange(trip.start, trip.end),
                            if (statusOf(trip).isEmpty && farOf(trip).isNotEmpty) farOf(trip),
                          ].join('\n'),
                          trailingCheck: statusOf(trip).isNotEmpty,
                          onTap: () => onPick(context, trip),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class Rd06RateSheet extends StatefulWidget {
  const Rd06RateSheet({
    super.key,
    required this.name,
    required this.initialValue,
    required this.initialText,
    required this.hasExisting,
  });

  final String name;
  final int initialValue;
  final String initialText;
  final bool hasExisting;

  @override
  State<Rd06RateSheet> createState() => _Rd06RateSheetState();
}

class _Rd06RateSheetState extends State<Rd06RateSheet> {
  late int _value = widget.initialValue;
  late final TextEditingController _text = TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return rd06SheetFrame(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Rd09Style.sheetHeader(
            L10n.rd06RateTitle,
            subtitle: widget.name,
            onClose: () => Navigator.of(context).pop(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  label: L10n.rd06Stars,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Rd06StarPicker(
                        value: _value,
                        onSelect: (v) => setState(() => _value = v),
                      ),
                      if (_value > 0) ...[
                        const SizedBox(height: AppSpace.s2),
                        Text(
                          L10n.rd06Feels[_value - 1],
                          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.s4),
                Semantics(
                  label: L10n.rd06RateLabel,
                  child: TextField(
                    controller: _text,
                    minLines: 3,
                    maxLines: 5,
                    maxLength: 500,
                    style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: AppColors.surfaceVariant,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        borderSide: BorderSide.none,
                      ),
                      hintText: L10n.rd06RateHint,
                      hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                      contentPadding: const EdgeInsets.all(AppSpace.s4),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.s4),
                AppButton(
                  label: widget.hasExisting ? L10n.rd06SaveRating : L10n.rd06SendRating,
                  block: true,
                  onPressed: _value == 0
                      ? null
                      : () => Navigator.of(context).pop(
                            Rd06MyRating(value: _value, text: _text.text.trim()),
                          ),
                ),
                if (widget.hasExisting) ...[
                  const SizedBox(height: AppSpace.s2),
                  AppButton(
                    label: L10n.rd06DeleteRating,
                    variant: AppButtonVariant.destructive,
                    block: true,
                    onPressed: () => Navigator.of(context).pop(
                      const Rd06MyRating(value: 0, text: ''),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Rd06PublicTripsSheet extends StatelessWidget {
  const Rd06PublicTripsSheet({
    super.key,
    required this.trips,
    required this.onOpen,
  });

  final List<Rd06PublicTrip> trips;
  final void Function(String id, bool isMine) onOpen;

  @override
  Widget build(BuildContext context) {
    return rd06SheetFrame(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Rd09Style.sheetHeader(
            L10n.rd06TripsTitle,
            subtitle: L10n.rd06TripsSub,
            onClose: () => Navigator.of(context).pop(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final trip in trips)
                  Material(
                    color: AppColors.surface,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                        onOpen(trip.id, trip.isMine);
                      },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(AppRadius.lg),
                                child: SizedBox(
                                  width: 56,
                                  height: 56,
                                  child: trip.photo.isEmpty
                                      ? Container(
                                          color: AppColors.primaryContainer,
                                          alignment: Alignment.center,
                                          child: Icon(Icons.map_outlined, color: AppColors.primary),
                                        )
                                      : PlacePhoto(name: trip.photo),
                                ),
                              ),
                              const SizedBox(width: AppSpace.s3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      trip.title,
                                      style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: AppSpace.s1),
                                    Text(
                                      trip.sub,
                                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Rd06GoneSheet extends StatelessWidget {
  const Rd06GoneSheet({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return rd06SheetFrame(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Rd09Style.sheetHeader(
            L10n.rd06ReportTitle,
            subtitle: name,
            onClose: () => Navigator.of(context).pop(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < L10n.rd06GoneReasons.length; i++)
                  rd06SheetRow(
                    icon: Icons.warning_amber_rounded,
                    title: L10n.rd06GoneReasons[i],
                    onTap: () => Navigator.of(context).pop(i),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Rd06FixSheet extends StatefulWidget {
  const Rd06FixSheet({super.key, required this.name, this.initialField = 2});

  final String name;
  final int initialField;

  @override
  State<Rd06FixSheet> createState() => _Rd06FixSheetState();
}

class _Rd06FixSheetState extends State<Rd06FixSheet> {
  late int _field = widget.initialField.clamp(0, L10n.rd06FixFields.length - 1);
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return rd06SheetFrame(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Rd09Style.sheetHeader(
            L10n.rd06SuggestEdit,
            subtitle: widget.name,
            onClose: () => Navigator.of(context).pop(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: AppSpace.s2,
                  runSpacing: AppSpace.s2,
                  children: [
                    for (var i = 0; i < L10n.rd06FixFields.length; i++)
                      Material(
                        color: i == _field ? AppColors.primaryContainer : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => setState(() => _field = i),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                              child: Center(
                                child: Text(
                                  L10n.rd06FixFields[i],
                                  style: AppTypography.label.copyWith(
                                    color: i == _field ? AppColors.onPrimaryContainer : AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.s4),
                TextField(
                  controller: _text,
                  minLines: 3,
                  maxLines: 5,
                  maxLength: 500,
                  style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: AppColors.surfaceVariant,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      borderSide: BorderSide.none,
                    ),
                    hintText: '${L10n.rd06FixFields[_field]} ${L10n.rd06EditHintSuffix}',
                    hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                    contentPadding: const EdgeInsets.all(AppSpace.s4),
                  ),
                ),
                const SizedBox(height: AppSpace.s4),
                AppButton(
                  label: L10n.rd06SendSuggestion,
                  block: true,
                  onPressed: () => Navigator.of(context).pop((_field, _text.text.trim())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Rd06MenuSheet extends StatelessWidget {
  const Rd06MenuSheet({super.key, required this.reported});

  final bool reported;

  @override
  Widget build(BuildContext context) {
    return rd06SheetFrame(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Rd09Style.sheetHeader(
            L10n.rd06Options,
            onClose: () => Navigator.of(context).pop(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                rd06SheetRow(
                  icon: Icons.edit_outlined,
                  title: L10n.rd06SuggestEdit,
                  onTap: () => Navigator.of(context).pop('fix'),
                ),
                rd06SheetRow(
                  icon: Icons.warning_amber_rounded,
                  title: L10n.rd06ReportClosed,
                  trailingWarning: reported,
                  onTap: () => Navigator.of(context).pop('gone'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
