import 'package:flutter/material.dart';

import '../../../app/app_state.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../../core/widgets/time_wheel.dart';
import '../../expenses/data/expense_models.dart';
import '../../expenses/presentation/rd22/rd22_expense_screen.dart';
import '../../community/data/rd50_models.dart';
import '../../community/presentation/rd50/rd50_flow.dart';
import '../data/itinerary_mock_data.dart';
import 'rd63/rd63_editor.dart';
import 'rd63/rd63_edit_sheets.dart';
import 'rd63/rd63_widgets.dart';
import 'rd57/rd57_overlays.dart';
import 'rd19/rd19_data.dart';
import 'rd19/rd19_flow.dart';
import 'rd19/rd19_tour_detail.dart';
import 'rd56/rd56_screen.dart';


class StopDetailScreen extends StatefulWidget {
  const StopDetailScreen({
    super.key,
    required this.trip,
    required this.dayIndex,
    required this.stopId,
    this.preview = false,
  });
  final Trip trip;
  final int dayIndex;
  final int stopId;
  final bool preview;
  @override
  State<StopDetailScreen> createState() => _StopDetailScreenState();
}

class _StopDetailScreenState extends State<StopDetailScreen> {
  late ItineraryEditor _editor;
  late int _stopId;
  final _scroll = ScrollController();
  final _note = TextEditingController();
  Stop? _stop;
  List<PlanDay> get _days => _editor.days;
  Stop? get _current {
    for (final d in _days) {
      for (final s in d.stops) {
        if (s.id == _stopId) return s;
      }
    }
    return null;
  }
  String get _city => _editor.city;
  @override
  void initState() {
    super.initState();
    _stopId = widget.stopId;
    _editor = widget.preview
        ? ItineraryEditor.fromOption(
            PlanOption(
              name: widget.trip.planName ?? '',
              summary: '',
              estimatedCost: 0,
              who: '',
              days: widget.trip.days,
              overBudget: false,
              missing: const [],
              ideas: widget.trip.ideas,
              spare: widget.trip.spare,
              desc: widget.trip.desc,
              stayIndex: widget.trip.stayIndex,
            ),
            _cityOf(widget.trip),
            AppScope.read(context).nextStopId,
          )
        : ItineraryEditor.fromTrip(widget.trip, AppScope.read(context).nextStopId);
    _stop = _current;
    _note.text = _stop?.note ?? '';
  }
  static String _cityOf(Trip trip) =>
      trip.destinations.isEmpty ? L10n.tripNewShort : trip.destinations.first.name;
  @override
  void dispose() {
    _scroll.dispose();
    _note.dispose();
    super.dispose();
  }
  void _commit(VoidCallback change, {bool syncAppState = true}) {
    if (!mounted) return;
    setState(change);
    _stop = _current;
    if (!widget.preview && syncAppState) {
      AppScope.read(context).syncItinerary(widget.trip, _editor);
    }
  }
  void _toast(String message, [VoidCallback? undo]) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(message),
        action: undo == null ? null : SnackBarAction(label: L10n.undo, onPressed: undo),
      ));
  }
  void _openCheckin({bool album = false}) {
    final stop = _stop;
    final place = Rd50Data.placeNamed(stop?.name ?? '') ??
        Rd50Place(
          name: stop?.name ?? '',
          address: stop?.address ?? '',
          lat: Rd50Data.here.lat,
          lng: Rd50Data.here.lng,
        );
    Rd50Flow.open(
      context,
      args: Rd50Args(
        place: place,
        tripId: widget.trip.id,
        openAlbum: album,
      ),
      trips: [widget.trip, ...AppScope.read(context).trips],
    );
  }

  void _pop() {
    final s = _stop;
    if (s != null && !widget.preview) s.note = _note.text.isEmpty ? null : _note.text;
    Navigator.of(context).maybePop();
  }
  int? _freeTime(Stop s, List<Stop> day) {
    for (var k = 15; k < 1440; k += 15) {
      for (final candidate in [s.time + k, s.time - k]) {
        if (candidate < 0 || candidate + s.length > 1425) continue;
        final probe = s.clone()..time = candidate;
        final warnings = _editor.warnings(probe, day);
        if (!warnings.any((w) => !w.startsWith('Chưa'))) return candidate;
      }
    }
    return null;
  }
  void _placeAtTime(Stop s, int time) {
    final fromDay = _dayOf(s.id);
    final previous = [for (final d in _days) [for (final x in d.stops) x.clone()]];
    final at = time.clamp(0, 1425 - s.length);
    _commit(() {
      s
        ..time = at
        ..mine = true;
      _editor.removeStop(s, fromDay);
      _editor.insertSorted(_editor.dayAt(_dayOf(s.id)), s);
    });
    _toast('${L10n.startTime}: ${clock(s.time)}', () => _commit(() {
      for (var d = 0; d < _days.length; d++) {
        _days[d].stops
          ..clear()
          ..addAll(previous[d]);
      }
    }, syncAppState: false));
  }
  int _dayOf(int id) {
    for (var d = 0; d < _days.length; d++) {
      if (_days[d].stops.any((x) => x.id == id)) return d;
    }
    return widget.dayIndex.clamp(0, _days.length - 1);
  }
  void _setLength(Stop s, int minutes) {
    _commit(() {
      s
        ..length = minutes
        ..mine = true
        ..time = s.time.clamp(0, 1425 - minutes);
    });
  }
  void _moveDay(Stop s, int to) {
    final from = _dayOf(s.id);
    final previous = [for (final d in _days) [for (final x in d.stops) x.clone()]];
    _commit(() => _editor.moveStopToDay(s, from, to));
    _toast(L10n.movedToDay(to + 1), () => _commit(() {
      for (var d = 0; d < _days.length; d++) {
        _days[d].stops
          ..clear()
          ..addAll(previous[d]);
      }
    }, syncAppState: false));
  }
  void _shift(Stop s, int by) {
    final day = _editor.dayAt(_dayOf(s.id)).stops;
    final i = day.indexOf(s);
    final target = i + by;
    if (i < 0 || target < 0 || target >= day.length) return;
    final old = List<Stop>.of(day);
    _commit(() {
      day.removeAt(i);
      day.insert(target, s);
    });
    _toast(L10n.orderChanged, () => _commit(() => _editor.restoreOrder(_dayOf(s.id), old)));
  }
  void _moveToSpare(Stop s) {
    final from = _dayOf(s.id);
    final at = _editor.dayAt(from).stops.indexOf(s);
    final name = s.name;
    _commit(() {
      _editor.removeStop(s, from);
      _editor.addSpare(name);
    });
    Navigator.of(context).maybePop();
    _toast(L10n.movedToSpare, () => _commit(() {
      _editor.spare.remove(name);
      _editor.dayAt(from).stops.insert(at.clamp(0, _editor.dayAt(from).stops.length), s);
    }));
  }
  Future<void> _confirmDelete(Stop s) async {
    final ok = await Rd63Sheets.confirmDeleteStop(context, s.name);
    if (ok != true || !mounted) return;
    final from = _dayOf(s.id);
    final at = _editor.dayAt(from).stops.indexOf(s);
    _commit(() => _editor.removeStop(s, from));
    Navigator.of(context).maybePop();
    _toast(L10n.delete, () => _commit(() => _editor.dayAt(from).stops.insert(at, s)));
  }
  void _openMenu(Stop s) {
    final day = _editor.dayAt(_dayOf(s.id)).stops;
    final i = day.indexOf(s);
    Rd57Overlays.menu(
      context,
      canMoveUp: i > 0,
      canMoveDown: i < day.length - 1,
      onMoveUp: () => _shift(s, -1),
      onMoveDown: () => _shift(s, 1),
      onSpare: () => _moveToSpare(s),
      onDelete: () => _confirmDelete(s),
    );
  }
  Future<void> _pickDay(Stop s) async {
    await Rd57Overlays.days(
      context,
      days: _days,
      current: _dayOf(s.id),
      dayLine: (i) => '${_days[i].stops.length} ${L10n.activities}',
      onSelected: (to) => _moveDay(s, to),
    );
  }
  Future<void> _pickTime(Stop s) async {
    final picked = await showTimeWheel(context, initial: s.time);
    if (picked == null || picked < 0 || !mounted) return;
    _placeAtTime(s, picked.clamp(0, 1425 - s.length));
  }
  Future<void> _pickLength(Stop s) async {
    await Rd57Overlays.lengths(
      context,
      current: s.length,
      onSelected: (m) => _setLength(s, m),
    );
  }
  Future<void> _pickLeg(Stop s) async {
    final from = _dayOf(s.id);
    final day = _editor.dayAt(from).stops;
    final i = day.indexOf(s);
    if (i <= 0) return;
    final previous = day[i - 1];
    Rd63EditSheets.legModes(
      context,
      from: previous,
      to: s,
      km: _editor.kmOf(previous, s),
      onSelected: (mode) => _commit(() => previous.leg = mode),
    );
  }
  Future<void> _openPlace(Stop s, String? photo) async {
    final tour = Rd19Data.tour(s.name);
    if (tour != null) {
      final result = await showRd19TourSheet(
        context,
        tour: tour,
        city: Rd19Data.cityOf(s.name),
        dayIndex: widget.dayIndex,
      );
      if (!mounted || result == null) return;
      if (result.kind == Rd19ResultKind.provider) _toast(L10n.providerLinkPending);
      return;
    }
    if (photo != null && ItineraryMockData.hasProviderPage(s.name)) {
      _toast(L10n.providerLinkPending);
      return;
    }
    if (s.mine) {
      _toast(L10n.placeDetailPending);
      return;
    }
    _swapEatery(s);
  }
  Future<void> _directions(Stop s) async {
    final navigator = Navigator.of(context);
    while (navigator.canPop()) {
      final popped = await navigator.maybePop();
      if (!popped) break;
    }
    if (!mounted) return;
    Rd56Screen.open(
      context,
      args: Rd56OpenArgs(
        trip: widget.trip,
        dayIndex: widget.dayIndex,
        stopId: s.id,
      ),
    );
  }
  Future<void> _addMemo(Stop s) async {
    final text = await Rd57Overlays.memo(context);
    if (text == null || text.isEmpty || !mounted) return;
    _commit(() => s.memos = [...s.memos, text]);
    _toast(L10n.memoSaved);
  }
  Future<void> _setBudget(Stop s) async {
    final amount = await Rd57Overlays.budget(context, current: s.budget);
    if (amount == null || !mounted) return;
    _commit(() => s.budget = amount);
    _toast(L10n.budgetSaved);
  }
  void _swapEatery(Stop s) {
    final options = ItineraryMockData.eatOptions(_city);
    final selected = options.indexWhere((o) => o.name == s.name);
    Rd63EditSheets.swapPlace(
      context,
      city: _city,
      isEat: true,
      selected: selected < 0 ? 0 : selected,
      onSelected: (i) {
        final opt = options[i];
        _commit(() {
          s
            ..name = opt.name
            ..address = ItineraryMockData.addressOf(opt.name, _city)
            ..mine = true;
        });
      },
    );
  }
  Future<void> _backupOptions(Stop s) async {
    final used = {
      ..._days.expand((d) => d.stops.map((x) => x.name)),
      ...s.backups,
    };
    final options = ItineraryMockData.backupOptions(
      _city,
      isEatery: s.kind == StopKind.eat,
      used: used,
    );
    await Rd57Overlays.backups(
      context,
      options: options,
      onSelected: (name) => _commit(() => s.backups = [...s.backups, name]),
    );
  }
  void _useBackup(Stop s, int index) {
    final previous = s.clone()..backups = List.of(s.backups);
    final name = s.backups[index];
    _commit(() {
      s
        ..name = name
        ..address = ItineraryMockData.addressOf(name, _city)
        ..openHours = ItineraryMockData.openHoursOf(name)
        ..entryFee = null
        ..budget = null
        ..backups = [
          for (var i = 0; i < s.backups.length; i++)
            i == index ? previous.name : s.backups[i],
        ];
    });
    _toast('${L10n.swappedTo} $name', () => _commit(() {
      s
        ..name = previous.name
        ..address = previous.address
        ..openHours = previous.openHours
        ..entryFee = previous.entryFee
        ..budget = previous.budget
        ..backups = previous.backups;
    }));
  }
  Future<void> _addExpense(Stop s) async {
    final dayIndex = _dayOf(s.id);
    final category = switch (s.kind) {
      StopKind.eat => 0,
      StopKind.bed => 2,
      StopKind.move => 1,
      StopKind.spot => 3,
    };
    await Rd22ExpenseScreen.open(
      context,
      Rd22ExpenseArgs(
        trip: widget.trip,
        day: dayIndex,
        stopId: s.id,
        placeName: s.name,
        category: category,
        onSaved: () {
          if (!mounted) return;
          _commit(() {});
        },
      ),
    );
  }
  Future<void> _editStopExpense(Stop s, int index) async {
    final e = s.expenses[index];
    Rd22Repository.syncFromStops(widget.trip);
    final stored = Rd22Repository.expensesOf(widget.trip.id);
    final found = stored.indexWhere((x) =>
        x.stopId == s.id && x.amount == e.amount && x.note == e.note);
    if (found >= 0) {
      await Rd22ExpenseScreen.open(
        context,
        Rd22ExpenseArgs(
          trip: widget.trip,
          draft: stored[found].copy(),
          expenseIndex: found,
          originalExpense: e,
          day: e.dayIndex ?? _dayOf(s.id),
          stopId: s.id,
          placeName: s.name,
          category: e.category,
          onSaved: () {
            if (!mounted) return;
            _commit(() {});
          },
          onDeleted: () {
            if (!mounted) return;
            _commit(() {});
          },
        ),
      );
      return;
    }
    final item = await Rd57Overlays.expense(
      context,
      dayIndex: _dayOf(s.id),
      placeName: s.name,
      initialCategory: e.category,
    );
    if (item == null || !mounted) return;
    _commit(() => s.expenses[index] = item);
  }
  @override
  Widget build(BuildContext context) {
    final s = _stop;
    if (s == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text(L10n.notDetermined)),
        body: const Center(child: Icon(Icons.place_outlined)),
      );
    }
    final dayIndex = _dayOf(s.id);
    final day = _editor.dayAt(dayIndex).stops;
    final index = day.indexOf(s);
    final previous = index > 0 ? day[index - 1] : null;
    final leg = previous?.leg;
    final warnings = _editor.warnings(s, day);
    final realWarnings = warnings.where((w) => !w.startsWith('Chưa')).toList();
    final suggested = realWarnings.isEmpty ? null : _freeTime(s, day);
    final rating = ItineraryMockData.ratingOf(s.name);
    final photo = ItineraryEditor.photoOf(s.name);
    final planned = s.budget ?? ItineraryMockData.tourPriceOf(s.name) ?? s.entryFee;
    final spent = s.expenses.fold<int>(0, (t, x) => t + x.amount);
    final open = s.openHours;
    final weekday = weekdayShortSunFirst(_editor.dayAt(dayIndex).date);
    final showProvider = rating != null && ItineraryMockData.hasProviderPage(s.name);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 8, 0),
              child: Row(
                children: [
                  AppIconButton(icon: Icons.arrow_back, label: L10n.back, onPressed: _pop),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      s.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMd,
                    ),
                  ),
                  AppIconButton(
                    icon: Icons.more_horiz,
                    label: L10n.activityOptions,
                    onPressed: () => _openMenu(s),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                key: const ValueKey('rd57Scroll'),
                controller: _scroll,
                padding: const EdgeInsets.only(bottom: 40),
                children: [
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s1),
                      children: [
                        _chip(
                          key: const ValueKey('rd57DayChip'),
                          icon: Icons.calendar_today_outlined,
                          label: _dayName(dayIndex),
                          trailing: Icons.keyboard_arrow_down,
                          onTap: () => _pickDay(s),
                        ),
                        const SizedBox(width: AppSpace.s2),
                        _chip(
                          key: const ValueKey('rd57TimeChip'),
                          icon: Icons.access_time,
                          label: clock(s.time),
                          onTap: () => _pickTime(s),
                        ),
                        const SizedBox(width: AppSpace.s2),
                        _chip(
                          key: const ValueKey('rd57LengthChip'),
                          icon: Icons.hourglass_empty,
                          label: long(s.length),
                          onTap: () => _pickLength(s),
                        ),
                        if (previous != null) ...[
                          const SizedBox(width: AppSpace.s2),
                          _chip(
                            key: const ValueKey('rd57LegChip'),
                            icon: leg == null ? Icons.directions_car_outlined : ItineraryMockData.legIcon(leg),
                            label: leg == null ? L10n.chooseLeg : ItineraryMockData.legLabel(leg),
                            trailing: Icons.keyboard_arrow_down,
                            onTap: () => _pickLeg(s),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                    child: Container(
                      key: const ValueKey('rd57PlaceCard'),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: AppShadows.card,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _openPlace(s, photo),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 72,
                                          height: 72,
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(16),
                                            child: photo != null
                                                ? PlaceImage(name: photo, width: 72, height: 72)
                                                : Container(
                                                    color: AppColors.primaryContainer,
                                                    child: Center(
                                                      child: Icon(
                                                        ItineraryMockData.kindIcon(s.kind),
                                                        size: 32,
                                                        color: AppColors.primary,
                                                      ),
                                                    ),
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
                                                s.name,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                fullAddress(s.address),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                              ),
                                              const SizedBox(height: 4),
                                              if (rating != null)
                                                Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(Icons.star, size: 15, color: AppColors.warning),
                                                    const SizedBox(width: 2),
                                                    Text('${rating.$1}', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                                                    const SizedBox(width: 2),
                                                    Flexible(child: Text('(${rating.$2})', style: AppTypography.caption.copyWith(color: AppColors.textSecondary))),
                                                  ],
                                                )
                                              else
                                                Text(L10n.ratingUnknown, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (s.kind == StopKind.eat)
                                  Semantics(
                                    button: true,
                                    label: L10n.changeEatery,
                                    child: IconButton(
                                      onPressed: () => _swapEatery(s),
                                      icon: Icon(Icons.swap_horiz, size: 18, color: AppColors.primary),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s3),
                            child: Row(
                              children: [
                                Icon(Icons.access_time, size: 19, color: AppColors.textSecondary),
                                const SizedBox(width: AppSpace.s2 + 2),
                                Expanded(
                                  child: Text(
                                    open == null ? L10n.noOpenHours : '${L10n.openHours} · $weekday',
                                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                                  ),
                                ),
                                if (open != null)
                                  Text('${clock(open.$1)}–${clock(open.$2)}', style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (warnings.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, 0),
                      child: Container(
                        key: const ValueKey('rd57Warning'),
                        padding: const EdgeInsets.fromLTRB(14, AppSpace.s2 + 2, AppSpace.s2 + 2, AppSpace.s2 + 2),
                        decoration: BoxDecoration(
                          color: AppColors.warningContainer,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Expanded(child: Rd63WarningBox(warnings: warnings)),
                            if (suggested != null) ...[
                              const SizedBox(width: AppSpace.s2),
                              AppButton(
                                key: const ValueKey('rd57SuggestTime'),
                                label: L10n.changeTo(clock(suggested)),
                                variant: AppButtonVariant.tonal,
                                onPressed: () => _placeAtTime(s, suggested),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, 0),
                    child: Row(
                      children: [
                        Expanded(child: _tool(Icons.navigation_outlined, L10n.directions, () => _directions(s), key: const ValueKey('rd57ToolDirections'))),
                        const SizedBox(width: AppSpace.s2),
                        Expanded(child: _tool(Icons.sticky_note_2_outlined, L10n.notes, () => _addMemo(s), key: const ValueKey('rd57ToolMemo'))),
                        const SizedBox(width: AppSpace.s2),
                        Expanded(child: _tool(Icons.account_balance_wallet_outlined, L10n.expense, () => _addExpense(s), key: const ValueKey('rd57ToolExpense'))),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(40, 30, 40, 4),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Semantics(
                              button: true,
                              label: L10n.chooseExistingPhoto,
                              child: IconButton.filledTonal(
                                key: const ValueKey('rd57Album'),
                                onPressed: () => _openCheckin(album: true),
                                icon: const Icon(Icons.photo_library_outlined),
                                iconSize: 24,
                              ),
                            ),
                            const SizedBox(width: 20),
                            Semantics(
                              button: true,
                              label: L10n.takeCheckinPhoto,
                              child: SizedBox(
                                width: 80,
                                height: 80,
                                child: FloatingActionButton(
                                  key: const ValueKey('rd57Camera'),
                                  heroTag: 'rd57Camera',
                                  onPressed: () => _openCheckin(),
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.onPrimary,
                                  shape: const CircleBorder(),
                                  child: const Icon(Icons.camera_alt, size: 34),
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            const SizedBox(width: 48),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(L10n.checkinHere, style: AppTypography.titleSm, textAlign: TextAlign.center),
                        const SizedBox(height: 4),
                        Text(
                          L10n.checkinHereBody,
                          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, 26, AppSpace.s4, 0),
                    child: Text(L10n.description, style: AppTypography.titleSm),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, 0),
                    child: TextField(
                      key: const ValueKey('rd57Description'),
                      controller: _note,
                      minLines: 2,
                      maxLines: 4,
                      onChanged: (v) => s.note = v.isEmpty ? null : v,
                      decoration: InputDecoration(
                        hintText: L10n.descriptionHint,
                        hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      style: AppTypography.body,
                    ),
                  ),
                  for (var i = 0; i < s.backups.length; i++)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 6, AppSpace.s4, 0),
                      child: Container(
                        key: ValueKey('rd57Backup$i'),
                        padding: const EdgeInsets.fromLTRB(AppSpace.s4, 10, 4, 10),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: AppShadows.card,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(L10n.spare, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                                  Text(s.backups[i], maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                                ],
                              ),
                            ),
                            AppButton(
                              label: L10n.changeToShort,
                              variant: AppButtonVariant.tonal,
                              onPressed: () => _useBackup(s, i),
                            ),
                            Semantics(
                              button: true,
                              label: '${L10n.remove} ${s.backups[i]}',
                              child: IconButton(
                                onPressed: () => _commit(() => s.backups = [
                                  for (var j = 0; j < s.backups.length; j++)
                                    if (j != i) s.backups[j],
                                ]),
                                icon: Icon(Icons.close, size: 18, color: AppColors.textMuted),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, 8, AppSpace.s4, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AppChip(
                        key: const ValueKey('rd57AddBackup'),
                        icon: Icons.add,
                        label: L10n.addBackup,
                        selected: false,
                        onPressed: () => _backupOptions(s),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, 20, AppSpace.s4, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(L10n.pin, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                              const SizedBox(height: 2),
                              Text(L10n.pinBody, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        Switch(
                          key: const ValueKey('rd57Pin'),
                          value: s.pinned,
                          onChanged: (_) => _commit(() => s.pinned = !s.pinned),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, 20, AppSpace.s4, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: '${L10n.planned}\n', style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                                TextSpan(text: planned == null ? L10n.notDetermined : money(planned), style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                                TextSpan(text: '\n${L10n.spent}\n', style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                                TextSpan(text: money(spent), style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                              ],
                            ),
                          ),
                        ),
                        AppButton(
                          key: const ValueKey('rd57Budget'),
                          label: s.budget == null ? L10n.setBudget : L10n.editBudget,
                          variant: AppButtonVariant.tonal,
                          onPressed: () => _setBudget(s),
                        ),
                      ],
                    ),
                  ),
                  _section(L10n.notes),
                  if (s.memos.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s3, 0),
                      child: Text(L10n.noMemo, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                    )
                  else
                    for (var i = 0; i < s.memos.length; i++)
                      _line(
                        key: ValueKey('rd57Memo$i'),
                        text: s.memos[i],
                        onRemove: () => _commit(() => s.memos = [
                          for (var j = 0; j < s.memos.length; j++)
                            if (j != i) s.memos[j],
                        ]),
                      ),
                  _section(L10n.expense),
                  if (s.expenses.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s3, 0),
                      child: Text(L10n.noExpense, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                    )
                  else
                    for (var i = 0; i < s.expenses.length; i++)
                      _line(
                        key: ValueKey('rd57Expense$i'),
                        text: s.expenses[i].note.isEmpty ? L10n.expense : s.expenses[i].note,
                        amount: s.expenses[i].amount,
                        onRemove: () => _editStopExpense(s, i),
                      ),
                  if (showProvider) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 28, AppSpace.s4, 0),
                      child: InkWell(
                        onTap: () => _toast(L10n.providerLinkPending),
                        child: Container(
                        key: const ValueKey('rd57ProviderLink'),
                        padding: const EdgeInsets.all(AppSpace.s4),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: AppShadows.card,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(L10n.viewProvider, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                                  Text(L10n.noBooking, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  String _dayName(int i) {
    final date = _days[i].date;
    return '${date.day} ${monthName(date)}';
  }
  Widget _chip({
    Key? key,
    required IconData icon,
    required String label,
    IconData? trailing,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        key: key,
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        elevation: AppElevation.card,
        shadowColor: AppColors.textPrimary.withValues(alpha: 0.1),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: AppSpace.s2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 19, color: AppColors.primary),
                  const SizedBox(width: AppSpace.s2),
                  Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
                  if (trailing != null) ...[
                    const SizedBox(width: 2),
                    Icon(trailing, size: 14, color: AppColors.textMuted),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
    Widget _tool(IconData icon, String label, VoidCallback onTap, {Key? key}) {
      return Semantics(
        key: key,
        button: true,
        label: label,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        elevation: AppElevation.card,
        shadowColor: AppColors.textPrimary.withValues(alpha: 0.1),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 68),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: AppColors.primary),
                const SizedBox(height: 4),
                Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 26, AppSpace.s4, 4),
      child: Text(title, style: AppTypography.titleSm),
    );
  }
  Widget _line({
    Key? key,
    required String text,
    int? amount,
    required VoidCallback onRemove,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, 4, 0),
      child: ConstrainedBox(
        key: key,
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
              ),
            ),
            if (amount != null)
              Padding(
                padding: const EdgeInsets.only(left: AppSpace.s3),
                child: Text(money(amount), style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              ),
            Semantics(
              button: true,
              label: '${L10n.remove} $text',
              child: IconButton(
                onPressed: onRemove,
                icon: Icon(Icons.close, size: 18, color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
