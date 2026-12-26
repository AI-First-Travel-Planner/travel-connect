import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/app_mascot.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/place_image.dart';
import 'rd18_data.dart';

enum Rd18ResultKind { place, tour, bed, manual }

class Rd18Result {
  const Rd18Result({
    required this.kind,
    required this.name,
    this.entry,
    this.bedIndex,
    this.manualName,
    this.at,
    this.recentQuery,
  });

  final Rd18ResultKind kind;
  final String name;
  final Add18Entry? entry;
  final int? bedIndex;
  final String? manualName;
  final (int, int)? at;
  final String? recentQuery;
}

class Rd18State {
  const Rd18State({
    this.kind = 0,
    this.query = '',
    this.manualName = '',
    this.at,
    this.recent = const [],
  });

  final int kind;
  final String query;
  final String manualName;
  final (int, int)? at;
  final List<String> recent;

  Rd18State copyWith({
    int? kind,
    String? query,
    String? manualName,
    (int, int)? at,
    bool clearAt = false,
    List<String>? recent,
  }) {
    return Rd18State(
      kind: kind ?? this.kind,
      query: query ?? this.query,
      manualName: manualName ?? this.manualName,
      at: clearAt ? null : (at ?? this.at),
      recent: recent ?? this.recent,
    );
  }
}

class Rd18Flow extends StatefulWidget {
  const Rd18Flow({
    super.key,
    required this.city,
    required this.dayIndex,
    required this.ideas,
    required this.inDayNames,
    required this.stayName,
    required this.initialKind,
    this.initialState,
    this.onPlace,
    this.onTour,
    this.onBed,
    this.onManual,
  });

  final String city;
  final int dayIndex;
  final List<String> ideas;
  final Set<String> inDayNames;
  final String stayName;
  final int initialKind;
  final Rd18State? initialState;
  final ValueChanged<Rd18Result>? onPlace;
  final ValueChanged<Rd18Result>? onTour;
  final ValueChanged<Rd18Result>? onBed;
  final ValueChanged<Rd18Result>? onManual;

  @override
  State<Rd18Flow> createState() => Rd18FlowState();
}

class Rd18FlowState extends State<Rd18Flow> {
  late Rd18State _state = widget.initialState ?? Rd18State(kind: widget.initialKind);
  late final TextEditingController _queryController;
  late final TextEditingController _manualController;
  bool _pinScreen = false;
  bool _manualOpen = false;
  (int, int) _pinAt = (980, 1180);
  double _panX = 0;
  double _panY = 0;
  double _pinScale = 0.8;

  List<Add18Entry> get _entries => Rd18Data.entries(widget.city, stayIndex: 0);

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(text: _state.query);
    _manualController = TextEditingController(text: _state.manualName);
  }

  @override
  void dispose() {
    _queryController.dispose();
    _manualController.dispose();
    super.dispose();
  }

  void _update(Rd18State next) => setState(() => _state = next);

  void _setQuery(String v) {
    if (_state.query != v) {
      _update(_state.copyWith(query: v));
    }
  }

  void _setManualName(String v) {
    if (_state.manualName != v) {
      _manualController.value = TextEditingValue(
        text: v,
        selection: TextSelection.collapsed(offset: v.length),
      );
      _update(_state.copyWith(manualName: v));
    }
  }

  void _clearQuery() {
    _queryController.clear();
    _update(_state.copyWith(query: ''));
  }

  void _remember(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    final next = [q, ..._state.recent.where((o) => o != q)].take(4).toList();
    _update(_state.copyWith(recent: next));
  }

  void _pick(Add18Entry entry) {
    _remember(_state.query);
    if (entry.isTour) {
      Navigator.pop(context, Rd18Result(
        kind: Rd18ResultKind.tour,
        name: entry.name,
        entry: entry,
      ));
      return;
    }
    if (entry.isBed) {
      Navigator.pop(context, Rd18Result(
        kind: Rd18ResultKind.bed,
        name: entry.name,
        entry: entry,
        bedIndex: entry.bedIndex,
      ));
      return;
    }
    Navigator.pop(context, Rd18Result(
      kind: Rd18ResultKind.place,
      name: entry.name,
      entry: entry,
    ));
  }

  void _openManual() {
    final q = _state.query.trim();
    final known = Rd18Data.search(_entries, q).isNotEmpty;
    final name = q.isNotEmpty && !known ? q : _state.manualName;
    if (name != _state.manualName) {
      _setManualName(name);
    }
    setState(() => _manualOpen = true);
  }

  void _submitManual() {
    final name = _state.manualName.trim();
    if (name.isEmpty) return;
    _remember(_state.query);
    Navigator.pop(context, Rd18Result(
      kind: Rd18ResultKind.manual,
      name: name,
      manualName: name,
      at: _state.at,
    ));
  }

  void _openPin() {
    final at = _state.at ?? (980, 1180);
    _pinAt = at;
    _panX = 0;
    _panY = 0;
    _pinScale = 0.8;
    setState(() => _pinScreen = true);
  }

  void _setPin() {
    _update(_state.copyWith(at: _pinAt));
    setState(() => _pinScreen = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_pinScreen) return _buildPinScreen(context);
    if (_manualOpen || _state.manualName.isNotEmpty || _state.at != null) {
      return _buildManualScreen(context, hasName: _state.manualName.isNotEmpty);
    }
    return _buildSearchScreen(context);
  }

  Widget _header(String title) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: AppSpace.s1),
              Text('${L10n.add18SubtitleDay} ${widget.dayIndex + 1}',
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.s2),
        Semantics(
          button: true,
          label: L10n.close,
          child: Material(
            color: AppOverlay.transparent,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: const SizedBox(
                width: AppSize.touchMin,
                height: AppSize.touchMin,
                child: Icon(Icons.close, size: 22),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchScreen(BuildContext context) {
    final city = Rd18Data.cityOf(widget.city);
    final all = _entries;
    final q = _state.query.trim();
    final results = q.isEmpty ? all.where((e) => e.category == _state.kind).toList() : Rd18Data.search(all, q);
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _header('${L10n.add18Headings[_state.kind]} ${L10n.add18At} $city'),
          const SizedBox(height: AppSpace.s3),
          Container(
            constraints: const BoxConstraints(minHeight: 54),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            padding: const EdgeInsets.only(left: AppSpace.s4, right: AppSpace.s1),
            child: Row(
              children: [
                Icon(Icons.search, color: AppColors.textSecondary, size: 22),
                const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: TextField(
                    key: const ValueKey('add18Query'),
                    controller: _queryController,
                    autofocus: false,
                    onChanged: _setQuery,
                    style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: L10n.add18SearchHint,
                      hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                if (_state.query.isNotEmpty)
                  Semantics(
                    button: true,
                    label: L10n.add18ClearSearch,
                    child: IconButton(
                      onPressed: _clearQuery,
                      icon: const Icon(Icons.close, size: 18),
                      color: AppColors.textSecondary,
                      constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s2),
          Flexible(
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpace.s2),
              children: [
                if (q.isEmpty) ...[
                  SizedBox(
                    height: AppSize.touchMin,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: L10n.add18Kinds.length,
                      separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s1),
                      itemBuilder: (_, i) => _chip(
                        label: L10n.add18Kinds[i],
                        selected: i == _state.kind,
                        onTap: () => _update(_state.copyWith(kind: i)),
                      ),
                    ),
                  ),
                  if (_state.recent.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.s3),
                    Row(
                      children: [
                        Expanded(child: _heading(L10n.add18Recent)),
                        TextButton(
                          onPressed: () => _update(_state.copyWith(recent: const [])),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            minimumSize: const Size(0, AppSize.touchMin),
                            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
                            textStyle: AppTypography.bodySm,
                          ),
                          child: Text(L10n.add18WipeRecent),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: AppSize.touchMin,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _state.recent.length,
                        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
                        itemBuilder: (_, i) => _chip(
                          label: _state.recent[i],
                          selected: false,
                          icon: Icons.schedule,
                          onTap: () { _queryController.value = TextEditingValue(text: _state.recent[i], selection: TextSelection.collapsed(offset: _state.recent[i].length)); _setQuery(_state.recent[i]); },
                        ),
                      ),
                    ),
                  ],
                  if (widget.ideas.isNotEmpty && _state.kind < 2) ...[
                    _heading(L10n.add18Unscheduled),
                    for (var i = 0; i < widget.ideas.length; i++)
                      _ideaRow(widget.ideas[i]),
                  ],
                  _heading(L10n.add18Suggested[_state.kind]),
                ],
                if (q.isEmpty && results.isEmpty)
                  _emptyState(L10n.add18NoData(city))
                else if (q.isNotEmpty && results.isEmpty)
                  _emptyState(L10n.add18NoResult(city))
                else
                  for (final e in results) _entryRow(e, city),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s2),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: L10n.add18PinLocation,
                  icon: Icons.add_location_alt_outlined,
                  variant: AppButtonVariant.secondary,
                  onPressed: _openPin,
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: AppButton(
                  label: L10n.add18Manual,
                  icon: Icons.edit_note,
                  variant: AppButtonVariant.secondary,
                  onPressed: _openManual,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyState(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s5, horizontal: AppSpace.s2),
      child: Column(
        children: [
          AppMascot(size: 92, mood: MascotMood.oops),
          const SizedBox(height: AppSpace.s3),
          Text(text, textAlign: TextAlign.center, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: AppSpace.s3, bottom: AppSpace.s1),
        child: Text(text, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
      );

  Widget _chip({required String label, required bool selected, IconData? icon, required VoidCallback onTap}) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surfaceVariant,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: selected ? AppColors.onPrimary : AppColors.textSecondary),
                    const SizedBox(width: AppSpace.s1),
                  ],
                  Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(
                        fontWeight: FontWeight.w600,
                        color: selected ? AppColors.onPrimary : AppColors.textSecondary,
                      )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ideaRow(String name) {
    return Semantics(
      button: true,
      child: Material(
        color: AppOverlay.transparent,
        child: InkWell(
          onTap: () {
            final idx = widget.ideas.indexOf(name);
            if (idx < 0) return;
            Navigator.pop(context, Rd18Result(kind: Rd18ResultKind.place, name: name));
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1, vertical: AppSpace.s2),
            child: Row(
              children: [
                _thumb(icon: Icons.hourglass_empty),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      const SizedBox(height: AppSpace.s1),
                      Text(L10n.add18UnscheduledHint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.textMuted, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _thumb({String? photo, required IconData icon}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: SizedBox(
        width: 76,
        height: 76,
        child: photo != null
            ? PlaceImage(name: photo, width: 76, height: 76)
            : Container(
                color: AppColors.primaryContainer,
                child: Center(child: Icon(icon, color: AppColors.primary, size: 28)),
              ),
      ),
    );
  }

  Widget _entryRow(Add18Entry e, String city) {
    final isBed = e.isBed;
    final currentBed = isBed && e.name == widget.stayName;
    final inDay = !isBed && widget.inDayNames.contains(e.name);
    final icon = switch (e.category) {
      1 => Icons.restaurant,
      2 => Icons.bed_outlined,
      3 => Icons.attractions_outlined,
      _ => Icons.place_outlined,
    };
    return Opacity(
      opacity: currentBed ? 0.6 : 1,
      child: Semantics(
        button: !currentBed,
        child: Material(
          color: currentBed ? AppColors.primaryContainer : AppOverlay.transparent,
          child: InkWell(
            onTap: currentBed ? null : () => _pick(e),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1, vertical: AppSpace.s2),
              child: Row(
                children: [
                  _thumb(photo: e.photo, icon: icon),
                  const SizedBox(width: AppSpace.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        if (!e.isTour) ...[
                          const SizedBox(height: AppSpace.s1),
                          Text(e.subtitle(city), maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                        ],
                        if (e.rating != null || e.distance.isNotEmpty) ...[
                          const SizedBox(height: AppSpace.s1),
                          Wrap(
                            spacing: AppSpace.s2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (e.rating != null)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.star_rounded, size: 15, color: AppColors.warning),
                                    const SizedBox(width: AppSpace.s1),
                                    Text('${e.rating!.$1}', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                                  ],
                                ),
                              if (e.distance.isNotEmpty)
                                Text(e.distance, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpace.s1),
                        Text(e.statusLine(), style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                        if (e.lengthLine() != null || inDay || currentBed) ...[
                          const SizedBox(height: AppSpace.s1),
                          if (e.lengthLine() != null)
                            Text(e.lengthLine()!, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                          if (inDay)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check, size: 15, color: AppColors.primary),
                                const SizedBox(width: AppSpace.s1),
                                Text(L10n.add18InDay(widget.dayIndex + 1), style: AppTypography.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          if (currentBed)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check, size: 15, color: AppColors.primary),
                                const SizedBox(width: AppSpace.s1),
                                Text(L10n.add18CurrentChoice, style: AppTypography.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
                              ],
                            ),
                        ],
                      ],
                    ),
                  ),
                  if (!currentBed)
                    Icon(Icons.chevron_right, color: AppColors.textMuted, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildManualScreen(BuildContext context, {required bool hasName}) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(L10n.add18Manual),
          TextButton.icon(
            onPressed: () {
              _setManualName('');
              _update(_state.copyWith(clearAt: true));
              setState(() => _manualOpen = false);
            },
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text(L10n.add18BackToSearch),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: const Size(0, AppSize.touchMin),
              textStyle: AppTypography.bodySm,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _heading(L10n.add18ActivityName),
                  TextField(
                    controller: _manualController,
                    onChanged: _setManualName,
                    maxLength: 60,
                    style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: L10n.add18ActivityHint,
                      hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                      filled: true,
                      fillColor: AppColors.surfaceVariant,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
                    ),
                  ),
                  SizedBox(
                    height: AppSize.touchMin,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: L10n.add18QuickNames.length,
                      separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
                      itemBuilder: (_, i) => _chip(
                        label: L10n.add18QuickNames[i],
                        selected: false,
                        onTap: () => _setManualName(L10n.add18QuickNames[i]),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s5),
                  Material(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      onTap: _openPin,
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpace.s3),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(_state.at == null ? Icons.add_location_alt_outlined : Icons.check, color: AppColors.primary),
                            ),
                            const SizedBox(width: AppSpace.s3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_state.at == null ? L10n.add18PinTitle : L10n.add18PinPicked,
                                      style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                                  const SizedBox(height: AppSpace.s1),
                                  Text(_state.at == null ? L10n.add18PinHint : L10n.add18PinRepick,
                                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: AppColors.textMuted, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s3),
          AppButton(
            label: L10n.add18ChooseDateAndTime,
            block: true,
            onPressed: hasName ? _submitManual : null,
          ),
        ],
      ),
    );
  }

  Widget _buildPinScreen(BuildContext context) {
    final base = Rd18Data.mapBaseOf(widget.city);
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onScaleStart: (_) {},
              onScaleUpdate: (d) => setState(() {
                _panX += d.focalPointDelta.dx;
                _panY += d.focalPointDelta.dy;
                _pinScale = (_pinScale * d.scale).clamp(0.12, 2.4);
              }),
              onScaleEnd: (_) {},
              child: _PinMap(base: base, panX: _panX, panY: _panY, scale: _pinScale),
            ),
          ),
          Center(
            child: IgnorePointer(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on, color: AppColors.primary, size: 56),
                  Container(width: 14, height: 8, decoration: BoxDecoration(color: AppColors.textSecondary.withValues(alpha: 0.35), shape: BoxShape.circle)),
                ],
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + AppSpace.s3,
            left: AppSpace.s2,
            right: AppSpace.s2,
            child: Row(
              children: [
                Semantics(
                  button: true,
                  label: L10n.add18BackToSearch,
                  child: Material(
                    color: AppColors.surface,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    elevation: AppElevation.card,
                    child: InkWell(
                      onTap: () => setState(() => _pinScreen = false),
                      child: const SizedBox(width: AppSize.touchMin, height: AppSize.touchMin, child: Icon(Icons.arrow_back)),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: Container(
                    height: AppSize.touchMin,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(Rd18Data.cityOf(widget.city), style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s5, AppSpace.s5, AppSpace.s5),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(L10n.add18DragMap, textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: AppSpace.s3),
                    AppButton(
                      label: L10n.add18PinHere,
                      block: true,
                      onPressed: _setPin,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PinMap extends StatelessWidget {
  const _PinMap({required this.base, required this.panX, required this.panY, required this.scale});

  final Add18MapBase base;
  final double panX;
  final double panY;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final small = [
      for (final h in base.horizontal) 'M${h.$1} ${h.$2}H${h.$3}',
      for (final v in base.vertical) 'M${v.$1} ${v.$2}V${v.$3}',
    ].join('');
    final bg = base.sea == '' ? AppColors.surfaceVariant : AppColors.surface;
    return Transform(
      transform: Matrix4.translationValues(panX, panY, 0)..scaleByDouble(scale, scale, scale, 1),
      child: CustomPaint(
        painter: _MapPainter(base: base, small: small, background: bg),
        size: Size.infinite,
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({required this.base, required this.small, required this.background});

  final Add18MapBase base;
  final String small;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final scale = size.width / 360;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.rotate(base.turn * 3.141592653589793 / 180);
    canvas.translate(-980, -1180);
    void drawRoad(String d, Color color, {double width = 0}) {
      if (d.isEmpty || width == 0) return;
      canvas.drawPath(_parsePath(d), Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round);
    }
    if (base.land != null) {
      final landPaint = Paint()
        ..color = AppColors.surfaceVariant
        ..style = PaintingStyle.fill;
      canvas.drawPath(_parsePath(base.land!), landPaint);
    }
    if (base.green != null) {
      canvas.drawPath(_parsePath(base.green!), Paint()..color = AppColors.primaryContainer);
    }
    for (final r in base.river) {
      drawRoad(r, AppColors.primaryContainer, width: 84);
    }
    if (base.sea != null && base.sea!.isNotEmpty) {
      canvas.drawPath(_parsePath(base.sea!), Paint()..color = AppColors.primaryContainer);
    }
    drawRoad(small, AppColors.surfaceVariant, width: 5);
    drawRoad(base.main, AppColors.surfaceVariant, width: 8);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) =>
      old.base != base || old.small != small || old.background != background;
}

Path _parsePath(String d) {
  final path = Path();
  final tokens = RegExp(r'[A-Za-z]|-?\d+(?:\.\d+)?').allMatches(d).map((m) => m.group(0)!).toList();
  var i = 0;
  var x = 0.0;
  var y = 0.0;
  var lastControl = Offset.zero;
  var lastCmd = '';
  double num() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    final cmd = tokens[i++];
    switch (cmd) {
      case 'M':
        x = num();
        y = num();
        path.moveTo(x, y);
        lastControl = Offset(x, y);
      case 'L':
        x = num();
        y = num();
        path.lineTo(x, y);
        lastControl = Offset(x, y);
      case 'H':
        x = num();
        path.lineTo(x, y);
        lastControl = Offset(x, y);
      case 'V':
        y = num();
        path.lineTo(x, y);
        lastControl = Offset(x, y);
      case 'C':
        final x1 = num(), y1 = num(), x2 = num(), y2 = num(), nx = num(), ny = num();
        path.cubicTo(x1, y1, x2, y2, nx, ny);
        lastControl = Offset(x2, y2);
        x = nx;
        y = ny;
      case 'S':
        final x2 = num(), y2 = num(), nx = num(), ny = num();
        final mirror = lastCmd == 'C' || lastCmd == 'S'
            ? Offset(2 * x - lastControl.dx, 2 * y - lastControl.dy)
            : Offset(x, y);
        path.cubicTo(mirror.dx, mirror.dy, x2, y2, nx, ny);
        lastControl = Offset(x2, y2);
        x = nx;
        y = ny;
      case 'Z':
        path.close();
        lastControl = Offset(x, y);
    }
    lastCmd = cmd;
  }
  return path;
}
