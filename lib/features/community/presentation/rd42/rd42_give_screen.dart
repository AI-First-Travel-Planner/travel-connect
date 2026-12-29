import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../itinerary/presentation/rd56/rd56_data.dart';
import '../../../itinerary/presentation/rd56/rd56_painter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/place_image.dart';
import '../../data/rd06_data.dart';
import '../../data/rd09_data.dart';
import '../../data/rd42_data.dart';
import '../rd06/rd06_screen.dart';
import '../rd06/rd06_widgets.dart';
import 'rd42_pin_screen.dart';
import 'rd42_given_screen.dart';
import 'rd42_sheets.dart';

class Rd42GiveScreen extends StatefulWidget {
  const Rd42GiveScreen({super.key, this.initialDraft, this.fromList = false});

  final Rd42Draft? initialDraft;
  final bool fromList;

  @override
  State<Rd42GiveScreen> createState() => _Rd42GiveScreenState();
}

class _Rd42GiveScreenState extends State<Rd42GiveScreen> {
  late final Rd42Draft _draft;
  late final TextEditingController _link;
  late final TextEditingController _name;
  late final TextEditingController _text;
  bool _checking = false;
  Rd56Camera? _pin;

  @override
  void initState() {
    super.initState();
    _draft = (widget.initialDraft ?? Rd42Store.draft).copy();
    final previous = _draft.pin;
    if (previous != null) {
      _pin = Rd56Camera(previous.$1, previous.$2, previous.$3);
    }
    _link = TextEditingController(text: _draft.link);
    _name = TextEditingController(text: _draft.name);
    _text = TextEditingController(text: _draft.text);
    _link.addListener(_syncLink);
    _name.addListener(_syncName);
    _text.addListener(_syncText);
  }

  @override
  void dispose() {
    _link.removeListener(_syncLink);
    _name.removeListener(_syncName);
    _text.removeListener(_syncText);
    _link.dispose();
    _name.dispose();
    _text.dispose();
    super.dispose();
  }

  void _syncLink() {
    _draft.link = _link.text;
  }

  void _syncName() {
    _draft.name = _name.text;
    if (mounted) setState(() {});
  }

  void _syncText() {
    _draft.text = _text.text;
  }

  @override
  Widget build(BuildContext context) {
    final editing = _draft.editing;
    final ok = Rd42Data.ok42(_draft) && !_checking;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.surface.withValues(alpha: 0),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: L10n.back,
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: Text(
          editing ? L10n.rd42EditTitle : L10n.rd42Title,
          style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                if (!editing) _intro(),
                const SizedBox(height: AppSpace.s5),
                _fieldLabel(L10n.rd42LinkLabel),
                _linkField(),
                const SizedBox(height: AppSpace.s3),
                _linkActions(),
                _linkStatus(),
                const SizedBox(height: AppSpace.s5),
                _fieldLabel(L10n.rd42NameLabel),
                _nameField(),
                const SizedBox(height: AppSpace.s5),
                _kindSection(),
                const SizedBox(height: AppSpace.s5),
                _reviewSection(),
                const SizedBox(height: AppSpace.s2),
                _starsSection(),
                const SizedBox(height: AppSpace.s5),
                _photosSection(),
                const SizedBox(height: AppSpace.s3),
                Text(
                  L10n.rd42PhotosNote,
                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          _submitBar(ok, editing),
        ],
      ),
    );
  }

  Widget _intro() => Container(
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
    decoration: BoxDecoration(
      color: AppColors.primaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(L10n.rd42IntroBold, style: AppTypography.body.copyWith(
          color: AppColors.onPrimaryContainer, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        for (final (icon, label) in [
          (Icons.link, L10n.rd42Intro1),
          (Icons.edit_outlined, L10n.rd42Intro2),
          (Icons.verified_outlined, L10n.rd42Intro3),
        ])
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(children: [
              Icon(icon, size: 22, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(label,
                style: AppTypography.bodyMd.copyWith(color: AppColors.onPrimaryContainer))),
            ]),
          ),
      ],
    ),
  );

  Widget _fieldLabel(String text, [String? extra]) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
    child: Wrap(spacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
      Text(text, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
      if (extra != null)
        Text(extra, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
    ]),
  );

  Widget _field(Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      boxShadow: AppShadows.card,
    ),
    child: child,
  );

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
    counterText: '',
    isDense: true,
    filled: true,
    fillColor: AppColors.surface,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: AppColors.primary, width: 2)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );

  Widget _linkField() => _field(TextField(
    controller: _link,
    maxLength: 400,
    keyboardType: TextInputType.url,
    textInputAction: TextInputAction.done,
    style: AppTypography.body.copyWith(color: AppColors.textPrimary),
    decoration: _decoration(L10n.rd42LinkHint).copyWith(
      prefixIcon: Icon(Icons.link, size: 20, color: AppColors.textSecondary),
      suffixIcon: Padding(
        padding: const EdgeInsets.only(right: 6),
        child: TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: _checking ? null : _paste,
          child: Text(L10n.rd42Paste, style: AppTypography.label),
        ),
      ),
    ),
    onChanged: (_) => setState(() {
      _draft.status = Rd42LinkStatus.none;
      _draft.place = null;
      _checking = false;
    }),
  ));

  Widget _nameField() => _field(TextField(
    controller: _name,
    maxLength: 80,
    textInputAction: TextInputAction.next,
    style: AppTypography.body.copyWith(color: AppColors.textPrimary),
    decoration: _decoration(L10n.rd42NameHint),
  ));

  Widget _linkActions() => Row(children: [
    Expanded(child: AppButton(
      label: L10n.rd42Check,
      icon: Icons.search,
      variant: AppButtonVariant.tonal,
      block: true,
      onPressed: _checking || _link.text.trim().isEmpty ? null : _checkLink,
    )),
    const SizedBox(width: 4),
    Expanded(child: AppButton(
      label: L10n.rd42PinMap,
      icon: Icons.add_location_alt_outlined,
      variant: AppButtonVariant.text,
      block: true,
      onPressed: _checking ? null : _pinOnMap,
    )),
  ]);

  Widget _linkStatus() {
    final status = _draft.status;
    if (_checking) {
      return _statusRow(Icons.hourglass_top, L10n.rd42Checking, AppColors.textSecondary);
    }
    return switch (status) {
      Rd42LinkStatus.bad => _statusRow(Icons.error_outline, L10n.rd42BadLink, AppColors.error),
      Rd42LinkStatus.sent =>
        _statusRow(Icons.schedule_outlined, L10n.rd42SentWait(_draft.place?.name ?? _draft.name), AppColors.textSecondary),
      Rd42LinkStatus.has => _existingCard(),
      Rd42LinkStatus.ok => _foundCard(),
      Rd42LinkStatus.pin => _foundCard(),
      Rd42LinkStatus.none || Rd42LinkStatus.running => const SizedBox.shrink(),
    };
  }

  Widget _statusRow(IconData icon, String text, Color color) => Padding(
        padding: const EdgeInsets.only(top: AppSpace.s3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: AppSpace.s2),
            Expanded(
              child: Text(
                text,
                style: AppTypography.bodySm.copyWith(color: color),
              ),
            ),
          ],
        ),
      );

  Widget _foundCard() {
    final place = _draft.place;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _statusRow(
            Icons.check_circle_outline,
            _draft.status == Rd42LinkStatus.pin ? L10n.rd42Pinned
                : place != null && place.name.isEmpty ? L10n.rd42LinkOkNoName : L10n.rd42Found,
            AppColors.success,
          ),
          if (place != null) ...[
            const SizedBox(height: AppSpace.s3),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: SizedBox(height: 168, child: LayoutBuilder(builder: (_, bounds) {
                final base = Rd56MapBase.plain;
                final anchor = base.spinXY(1080, 1110);
                final pin = _draft.status == Rd42LinkStatus.pin ? _pin : null;
                final camera = pin == null
                    ? Rd56Camera(bounds.maxWidth / 2 - anchor.dx, 84 - anchor.dy, 1)
                    : Rd56Camera(bounds.maxWidth / 2 + pin.x, 84 + pin.y, pin.z);
                return Stack(fit: StackFit.expand, children: [
                  CustomPaint(painter: Rd56Painter(base: base, camera: camera,
                    routes: const [], showSmallRoads: true, isSea: false)),
                  Rd56MapLabels(base: base, camera: camera),
                  Center(child: Icon(Icons.location_on, size: 36, color: AppColors.primary)),
                ]);
              })),
            ),
            if (place.address != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.s2),
                child: Text(place.address!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.s2),
                child: Text(L10n.rd42AddressUnknown, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              ),
          ],
        ],
      ),
    );
  }

  Widget _existingCard() {
    final place = _draft.place;
    final name = place?.name ?? _draft.name;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _statusRow(Icons.info_outline, L10n.rd42Has, AppColors.primary),
          const SizedBox(height: AppSpace.s2),
          Text(
            L10n.rd42HasHint,
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpace.s3),
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => rd06OpenPlace(context, name),
              child: Container(
                constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                padding: const EdgeInsets.all(AppSpace.s3),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.surfaceVariant),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: SizedBox(
                        width: 64,
                        height: 64,
                        child: PlaceImage(name: name),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (place?.address != null)
                            Text(
                              place!.address!,
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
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
        ],
      ),
    );
  }

  Widget _kindSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _fieldLabel(L10n.rd42KindLabel, L10n.rd42Optional),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(spacing: 8, children: [
          for (var i = 0; i < Rd06Data.kinds.length; i++)
            _choiceChip(i),
        ]),
      ),
    ],
  );

  Widget _choiceChip(int i) {
    final selected = _draft.kind == i;
    final color = selected ? AppColors.primary : AppColors.textPrimary;
    return Material(
      color: selected ? AppColors.primaryContainer : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _draft.kind = selected ? null : i),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(spacing: 8, children: [
              Icon(rd06KindIcon(i), size: 18, color: color),
              Text(Rd06Data.kinds[i].$2, style: AppTypography.label.copyWith(color: color)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _starsSection() {
    final marks = Rd42Data.visibleMarks(_draft.kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final k in marks) _starRow(k),
      ],
    );
  }

  Widget _starRow(int k) {
    final value = k < _draft.scores.length ? _draft.scores[k] : 0;
    final label = Row(children: [
      Icon(const [Icons.restaurant_outlined, Icons.sell_outlined,
        Icons.chair_outlined, Icons.room_service_outlined][k],
        size: 18, color: AppColors.primary),
      const SizedBox(width: 6),
      Flexible(child: Text(Rd09Data.marks[k],
        style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary))),
    ]);
    final stars = Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 1; i <= 5; i++)
        SizedBox.square(
          dimension: 48,
          child: IconButton(
            tooltip: L10n.rd06StarCount(i),
            onPressed: () => setState(() {
              while (_draft.scores.length <= k) {
                _draft.scores.add(0);
              }
              _draft.scores[k] = _draft.scores[k] == i ? 0 : i;
            }),
            icon: Icon(i <= value ? Icons.star_rounded : Icons.star_border_rounded,
              color: i <= value ? AppColors.warning : AppColors.textSecondary),
          ),
        ),
    ]);
    return LayoutBuilder(builder: (context, bounds) {
      if (bounds.maxWidth < 240 + 26 + MediaQuery.textScalerOf(context).scale(69)) {
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          label, Align(alignment: Alignment.centerRight, child: stars),
        ]);
      }
      return Row(children: [Expanded(child: label), stars]);
    });
  }

  Widget _reviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _fieldLabel(L10n.rd42ReviewLabel, L10n.rd42Optional),
        _field(TextField(
          controller: _text,
          maxLines: 4,
          maxLength: 1000,
          textInputAction: TextInputAction.newline,
          style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
          decoration: _decoration(L10n.rd42ReviewHint),
        )),
      ],
    );
  }

  Widget _photosSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _fieldLabel(L10n.rd42PhotosLabel, L10n.rd42MaxPhotos),
        Wrap(
          spacing: AppSpace.s2,
          runSpacing: AppSpace.s2,
          children: [
            for (var i = 0; i < _draft.photos.length; i++) _photoTile(i),
            if (_draft.photos.length < 3)
              Material(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _pickPhotos,
                  child: SizedBox(
                    width: 96,
                    height: 96,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, color: AppColors.primary),
                        const SizedBox(height: AppSpace.s1),
                        Text(
                          L10n.rd42AddPhoto,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _photoTile(int index) {
    final key = _draft.photos[index];
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: SizedBox(
            width: 96,
            height: 96,
            child: PlacePhoto(name: key),
          ),
        ),
        Positioned(
          right: AppSpace.s1,
          top: AppSpace.s1,
          child: Material(
            color: AppColors.surface,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: IconButton(
              tooltip: L10n.rd42RemovePhoto(index + 1),
              icon: Icon(Icons.close, size: 18, color: AppColors.textPrimary),
              onPressed: () => setState(() => _draft.photos.removeAt(index)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _submitBar(bool ok, bool editing) {
    return Container(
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
      child: AppButton(
        label: editing ? L10n.rd42SaveChanges : L10n.rd42Submit,
        block: true,
        onPressed: ok ? _submit : null,
      ),
    );
  }

  Future<void> _paste() async {
    ClipboardData? data;
    try {
      data = await Clipboard.getData(Clipboard.kTextPlain);
    } on Object catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(L10n.rd42Intro1)),
        );
      }
      return;
    }
    if (!mounted) return;
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) return;
    _link.text = text.characters.take(400).toString();
    setState(() => _draft.status = Rd42LinkStatus.none);
    await _checkLink();
  }

  Future<void> _checkLink() async {
    _draft.link = _link.text;
    if (_draft.link.trim().isEmpty) return;
    setState(() {
      _checking = true;
      _draft.status = Rd42LinkStatus.running;
    });
    final pending = _draft.link;
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted || !_checking || pending != _draft.link) return;
    final result = Rd42Data.check42(_draft);
    setState(() {
      _checking = false;
      _draft.status = result.status;
      _draft.place = result.place;
      final place = result.place;
      if (place != null && result.status == Rd42LinkStatus.ok) {
        if (place.name.isNotEmpty && _name.text.trim().isEmpty) {
          _name.text = place.name;
          _draft.name = place.name;
        }
        _draft.kind ??= place.kind;
      }
    });
  }

  Future<void> _pinOnMap() async {
    final camera = await openRd42Pin(context);
    if (camera == null || !mounted) return;
    setState(() {
      _pin = camera;
      _link.clear();
      _draft.status = Rd42LinkStatus.pin;
      _draft.place = Rd42LinkPlace(_draft.name.trim(), kind: _draft.kind);
    });
  }

  Future<void> _pickPhotos() async {
    final picked = await showRd42RollSheet(context, remain: 3 - _draft.photos.length);
    if (picked == null || !mounted) return;
    setState(() {
      for (final key in picked) {
        if (!_draft.photos.contains(key) && _draft.photos.length < 3) {
          _draft.photos.add(key);
        }
      }
    });
  }

  void _submit() {
    if (!Rd42Data.ok42(_draft)) return;
    _draft.link = _link.text.trim();
    final pin = _pin;
    _draft.pin = _draft.status == Rd42LinkStatus.pin && pin != null
        ? (pin.x, pin.y, pin.z) : null;
    _draft.name = _name.text.trim();
    _draft.text = _text.text;
    if (_draft.editing) {
      Rd42Store.applyEdit(_draft);
    } else {
      Rd42Store.addEntry(_draft);
      Rd42Store.draft = Rd42Draft();
      Rd42Store.tab = 0;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(_draft.editing ? L10n.rd42SavedToast : L10n.rd42SentToast)),
    );
    if (widget.fromList || _draft.editing) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(builder: (_) => const Rd42GivenScreen()),
      );
    }
  }
}
