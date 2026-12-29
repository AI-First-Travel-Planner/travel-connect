import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../app/app_state.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../expenses/data/expense_models.dart';
import '../../expenses/presentation/rd22/rd22_expense_screen.dart';
import '../../expenses/presentation/rd54/rd54_flow.dart';
import '../../community/presentation/rd50/rd50_flow.dart';
import '../data/itinerary_mock_data.dart';
import 'rd18/rd18_add_sheet.dart';
import 'rd18/rd18_flow.dart';
import 'rd19/rd19_data.dart';
import 'rd19/rd19_flow.dart';
import 'rd19/rd19_tour_detail.dart';
import 'rd63/rd63_editor.dart';
import 'rd63/rd63_add_sheet.dart';
import 'rd63/rd63_cover.dart';
import 'rd63/rd63_edit_sheets.dart';
import 'rd63/rd63_fab_menu.dart';
import 'rd63/rd63_sections.dart';
import 'rd63/rd63_stop_row.dart';
import 'rd63/rd63_widgets.dart';
import 'rd58/rd58_flow.dart';
import 'rd58/rd58_overlays.dart';
import 'rd56/rd56_screen.dart';
import 'rd64/rd64_screen.dart';
import 'rd65/rd65_screen.dart';
import 'stop_detail_screen.dart';
class DayPlanView extends StatefulWidget {
  const DayPlanView({
    super.key,
    required this.days,
    required this.city,
    required this.planName,
    required this.start,
    required this.people,
    required this.saved,
    this.onTabs,
    this.expenseTrip,
    this.coverKey,
    this.onChoose,
    this.onRedo,
    this.onAssistant,
    this.mismatch = false,
    this.bleed = false,
    this.onBack,
    this.onBarAction,
    this.editor,
    this.onEditorChanged,
    this.onOptimize,
    this.originLabel,
    this.onOrigin,
  });

  final Trip? expenseTrip;
  final List<PlanDay> days;
  final String city;
  final String planName;
  final DateTime start;
  final int people;
  final bool saved;
  final ValueChanged<String>? onTabs;
  final String? coverKey;
  final VoidCallback? onChoose;
  final VoidCallback? onRedo;
  final void Function(ItineraryEditor editor, List<PlanDay> days)? onEditorChanged;

  final bool bleed;
  final VoidCallback? onBack;
  final ValueChanged<String>? onBarAction;
  final VoidCallback? onAssistant;

  final bool mismatch;
  final ItineraryEditor? editor;
  final VoidCallback? onOptimize;
  final String? originLabel;
  final VoidCallback? onOrigin;

  @override
  State<DayPlanView> createState() => DayPlanViewState();
}

class DayPlanViewState extends State<DayPlanView>
    with SingleTickerProviderStateMixin {
  int _day = 0;
  bool _past = false;
  bool _fabOpen = false;
  bool _hint = false;
  bool _hintScheduled = false;
  bool _dragging = false;
  Timer? _hintTimer;

  late ItineraryEditor _editor;
  Rd18State _addState = const Rd18State();
  final _dayRail = ScrollController();
  final _scroll = ScrollController();
  final _dayKeys = <GlobalKey>[];
  Offset? _dragSpot;

  static const double _assistSize = 48;
  static const double _fabSize = 56;
  static const double _mascotBase = 48;

  @override
  void initState() {
    super.initState();
    _editor = widget.editor ?? ItineraryEditor(
      days: widget.days,
      city: widget.city,
      nextStopId: 1000,
    );
    _dayKeys.addAll(List.generate(widget.days.length, (_) => GlobalKey()));
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeHint());
  }

  @override
  void didUpdateWidget(covariant DayPlanView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.editor != null && !identical(widget.editor, oldWidget.editor)) {
      _editor = widget.editor!;
    }
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _dayRail.dispose();
    _scroll.dispose();
    super.dispose();
  }

  GlobalKey _dayKey(int i) {
    while (_dayKeys.length <= i) {
      _dayKeys.add(GlobalKey());
    }
    return _dayKeys[i];
  }

  List<PlanDay> get _days => _editor.days;
  PlanDay get _current => _editor.dayAt(_day);

  void _commit(VoidCallback change) {
    setState(change);
    widget.onEditorChanged?.call(_editor, _days);
  }

  void _selectDay(int i) {
    setState(() => _day = i.clamp(0, _days.length - 1));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _dayKey(i).currentContext;
      if (ctx == null || !mounted) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.5,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  void _maybeHint() {
    if (!mounted || _hintScheduled || widget.onAssistant == null) return;
    final state = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
    if (state == null || state.assistantHintShown) return;
    _hintScheduled = true;
    state.assistantHintShown = true;
    setState(() => _hint = true);
    _hintTimer = Timer(const Duration(seconds: 4), _hideHint);
  }

  void _hideHint() {
    _hintTimer?.cancel();
    _hintTimer = null;
    if (!mounted || !_hint) return;
    setState(() => _hint = false);
  }

  String _dayName(int i) {
    final date = _days[i].date;
    return widget.saved ? '${date.day} ${monthName(date)}' : '${L10n.dayN} ${i + 1}';
  }

  String _dayLine(int i) => '${_days[i].stops.length} ${L10n.activities}';

  double _fabBottom() => widget.saved ? AppSpace.s5 : 100;

  Offset _defaultAssist(Size area, double fabBottom) => Offset(
        area.width - AppSpace.s4 - _fabSize / 2,
        area.height - fabBottom - _fabSize - AppSpace.s3 - _assistSize / 2,
      );

  Offset _clampAssist(Offset center, Size area, double fabBottom) {
    final media = MediaQuery.of(context);
    final minX = AppSpace.s4 + _assistSize / 2;
    final maxX = area.width - AppSpace.s4 - _assistSize / 2;
    final minY = media.padding.top + AppSize.touchMin + AppSpace.s2 + _assistSize / 2;
    final maxY = area.height - media.padding.bottom - media.viewInsets.bottom - AppSpace.s5 - _assistSize / 2;
    var dx = center.dx.clamp(minX, math.max(minX, maxX)).toDouble();
    var dy = center.dy.clamp(minY, math.max(minY, maxY)).toDouble();
    final fab = Rect.fromLTWH(area.width - AppSpace.s4 - _fabSize, area.height - fabBottom - _fabSize, _fabSize, _fabSize).inflate(AppSpace.s2);
    if (fab.overlaps(Rect.fromCircle(center: Offset(dx, dy), radius: _assistSize / 2))) {
      dy = math.max(minY, fab.top - _assistSize / 2).toDouble();
    }
    return Offset(dx, dy);
  }

  void _snapAssist(Size area, double fabBottom) {
    final spot = _dragSpot;
    if (spot == null) return;
    final app = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
    final right = area.width - AppSpace.s4 - _assistSize / 2;
    final left = AppSpace.s4 + _assistSize / 2;
    final snapped = Offset(spot.dx < area.width / 2 ? left : right, spot.dy);
    app?.keepAssistantSpot(Offset(snapped.dx / area.width, snapped.dy / area.height));
    setState(() {
      _dragSpot = snapped;
      _dragging = false;
    });
  }

  void _flipAssist(Size area, double fabBottom) {
    final app = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
    final base = _dragSpot ?? _defaultAssist(area, fabBottom);
    final right = area.width - AppSpace.s4 - _assistSize / 2;
    final left = AppSpace.s4 + _assistSize / 2;
    final next = Offset(base.dx < area.width / 2 ? right : left, base.dy);
    app?.keepAssistantSpot(Offset(next.dx / area.width, next.dy / area.height));
    setState(() => _dragSpot = next);
  }

  Widget _assistantLayer(double fabBottom) {
    final app = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
    final savedSpot = app?.assistantButtonSpot;
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, box) {
          final area = box.biggest;
          final base = _dragSpot ??
              (savedSpot == null ? _defaultAssist(area, fabBottom) : Offset(savedSpot.dx * area.width, savedSpot.dy * area.height));
          final center = _clampAssist(base, area, fabBottom);
          final rightSide = center.dx > area.width / 2;
          final bubbleWidth = math.min(220.0, area.width - AppSpace.s6);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedPositioned(
                duration: _dragging ? Duration.zero : const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                left: center.dx - _assistSize / 2,
                top: center.dy - _assistSize / 2,
                child: _assistantButton(area, fabBottom),
              ),
              if (_hint)
                AnimatedPositioned(
                  duration: _dragging ? Duration.zero : const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  bottom: (area.height - (center.dy - _assistSize / 2) + AppSpace.s2)
                      .clamp(AppSpace.s2, math.max(AppSpace.s2, area.height - MediaQuery.paddingOf(context).top - AppSize.touchMin - 140))
                      .toDouble(),
                  left: rightSide ? null : AppSpace.s4,
                  right: rightSide ? AppSpace.s4 : null,
                  child: _hintBubble(bubbleWidth, rightSide),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _assistantButton(Size area, double fabBottom) {
    final border = BorderSide(color: AppColors.primary, width: 2);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _hideHint();
        widget.onAssistant!();
      },
      onPanStart: (_) {
        _hideHint();
        setState(() {
          _dragging = true;
          _dragSpot ??= _defaultAssist(area, fabBottom);
        });
      },
      onPanUpdate: (d) {
        setState(() {
          _dragSpot = _clampAssist(_dragSpot! + d.delta, area, fabBottom);
        });
      },
      onPanEnd: (_) => _snapAssist(area, fabBottom),
      child: Semantics(
        button: true,
        label: L10n.askEditPlan,
        customSemanticsActions: {
          CustomSemanticsAction(label: L10n.assistantResetSpot): () => _flipAssist(area, fabBottom),
        },
        child: SizedBox(
          key: const ValueKey('assistantFab63'),
          width: _assistSize,
          height: _assistSize,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                key: const ValueKey('assistantMascot63'),
                color: AppColors.surface,
                shape: CircleBorder(side: border),
                elevation: AppElevation.dialog,
                shadowColor: AppColors.textPrimary.withValues(alpha: 0.26),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  width: _assistSize,
                  height: _assistSize,
                  child: ClipOval(
                    child: RepaintBoundary(
                      key: const ValueKey('assistantFace63'),
                      child: ColoredBox(
                        color: AppColors.primaryContainer,
                        child: Transform.scale(
                          key: const ValueKey('assistantZoom63'),
                          scale: 1.1,
                          alignment: Alignment.topCenter,
                          child: const AppMascot(size: _mascotBase),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  key: const ValueKey('assistantBadge63'),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 1.5),
                  ),
                  child: Icon(Icons.auto_awesome, size: 12, color: AppColors.onPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hintBubble(double maxWidth, bool rightSide) => ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          crossAxisAlignment: rightSide ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              key: const ValueKey('assistantHint63'),
              onTap: () {
                _hideHint();
                widget.onAssistant!();
              },
              child: TapRegion(
                onTapOutside: (_) => _hideHint(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppShadows.card,
                  ),
                  child: Text(L10n.assistantHint, style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary)),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: rightSide ? 0 : AppSpace.s5, right: rightSide ? AppSpace.s5 : 0),
              child: CustomPaint(size: const Size(12, 6), painter: _BubbleTail(color: AppColors.surface)),
            ),
          ],
        ),
      );

  void _undoToast(String message, VoidCallback undo) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        action: SnackBarAction(label: L10n.undo, onPressed: undo),
      ));
  }

  Future<void> _editStop(Stop s) async {
    if (!widget.saved) {
      Rd63EditSheets.editStop(
        context,
        editor: _editor,
        stop: s,
        dayIndex: _day,
        warningsOf: (x) => _editor.warnings(x, _editor.dayAt(_day).stops),
        commit: _commit,
        onDeleted: () => _confirmDeleteStop(s, _day),
      );
      return;
    }
    final app = AppScope.read(context);
    final trip = app.trips.where((t) => identical(t.days, _days)).firstOrNull ?? app.trips.firstOrNull;
    if (trip == null) return;
    final scrollOffset = _scroll.hasClients ? _scroll.offset : 0.0;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StopDetailScreen(
          trip: trip,
          dayIndex: _day,
          stopId: s.id,
        ),
      ),
    );
    if (!mounted) return;
    if (_scroll.hasClients) {
      _scroll.jumpTo(scrollOffset.clamp(0.0, _scroll.position.maxScrollExtent));
    }
    setState(() {});
  }

  Trip? _currentTrip() {
    for (final t in AppScope.read(context).trips) {
      if (identical(t.days, _days)) return t;
    }
    return AppScope.read(context).trips.firstOrNull;
  }

  Future<void> _openRd56({int? stopId, int? dayIndex}) async {
    final trip = _currentTrip();
    if (trip == null) return;
    final navigator = Navigator.of(context);
    while (navigator.canPop()) {
      final popped = await navigator.maybePop();
      if (!popped) break;
    }
    if (!mounted) return;
    Rd56Screen.open(
      context,
      args: Rd56OpenArgs(
        trip: trip,
        dayIndex: dayIndex ?? _day,
        stopId: stopId,
      ),
      onSeeStop: (id, day) => _openStopById(id, day),
    );
  }

  void _openRd64() {
    final trip = _currentTrip();
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
    if (!mounted) return;
    Rd64Screen.open(
      context,
      args: Rd64OpenArgs(
        trip: trip ?? Trip(
          id: -1,
          destinations: const [],
          start: widget.start,
          end: widget.start,
        ),
        days: _days,
        people: widget.people,
        city: _editor.city,
        stayIndex: _editor.stayIndex,
        onBudgetChanged: trip == null ? null : (v) => setState(() => trip.budget = v),
        onPeopleChanged: trip == null ? null : (v) => setState(() => trip.people = v),
      ),
    );
  }

  void _openRd65() {
    final trip = _currentTrip();
    Rd65Screen.openGoal(
      context,
      args: Rd65OpenArgs(
        days: _days,
        city: _editor.city,
        people: widget.people,
        stayIndex: _editor.stayIndex,
        budget: trip?.budget,
        onApplied: (result) {
          setState(() {
            for (var i = 0; i < _days.length && i < result.days.length; i++) {
              _days[i].stops
                ..clear()
                ..addAll(result.days[i].stops);
              _days[i].moves
                ..clear()
                ..addAll(result.days[i].moves);
            }
            _editor.stayIndex = result.stayIndex;
          });
        },
      ),
    );
  }
  Future<void> _openStopById(int stopId, int dayIndex) async {
    final trip = _currentTrip();
    if (trip == null) return;
    final scrollOffset = _scroll.hasClients ? _scroll.offset : 0.0;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StopDetailScreen(
          trip: trip,
          dayIndex: dayIndex,
          stopId: stopId,
        ),
      ),
    );
    if (!mounted) return;
    if (_scroll.hasClients) {
      _scroll.jumpTo(scrollOffset.clamp(0.0, _scroll.position.maxScrollExtent));
    }
    setState(() {});
  }

  void _confirmDeleteStop(Stop s, int dayIndex) async {
    final ok = await Rd63Sheets.confirmDeleteStop(context, s.name);
    if (ok != true || !mounted) return;
    final old = _editor.dayAt(dayIndex).stops;
    final at = old.indexOf(s);
    if (at < 0) return;
    _commit(() => old.removeAt(at));
    if (mounted) Navigator.of(context).pop();
    _undoToast(L10n.delete, () => _commit(() => old.insert(at, s)));
  }

  void _holdStop(Stop s) {
    Rd63EditSheets.holdStop(
      context,
      stop: s,
      dayIndex: _day,
      canMove: _days.length > 1,
      onDirections: () {
        Navigator.pop(context);
        _openRd56(stopId: s.id, dayIndex: _day);
      },
      onMoveDay: () => _moveStopSheet(s),
      onPin: () {
        _commit(() => s.pinned = !s.pinned);
        Navigator.pop(context);
      },
      onDelete: () => _confirmDeleteStop(s, _day),
    );
  }

  void _moveStopSheet(Stop s) {
    Rd63EditSheets.moveStopToDay(
      context,
      editor: _editor,
      stop: s,
      fromDay: _day,
      dayLine: _dayLine,
      onMoved: (to) {
        final from = _day;
        _commit(() => _editor.moveStopToDay(s, from, to));
        _undoToast(L10n.movedToDay(to + 1), () => _commit(() => _editor.moveStopToDay(s, to, from)));
        _selectDay(to);
      },
    );
  }

  void _editLeg(Stop from, Stop to) {
    Rd63EditSheets.legModes(
      context,
      from: from,
      to: to,
      km: _editor.kmOf(from, to),
      onSelected: (mode) => _commit(() => from.leg = mode),
      onSeeDetails: () => Rd58Flow(
        context,
        _editor,
        _day,
        AppScope.read(context).nextStopId,
      ).showLeg(from, to, onDirections: () {
        Navigator.pop(context);
        _openRd56(stopId: from.id, dayIndex: _day);
      }),
    );
  }

  void _addMove() {
    final stops = _current.stops;
    final start = stops.isEmpty ? 480 : (stops.last.time + stops.last.length).clamp(0, 1320);
    Rd58Flow(
      context,
      _editor,
      _day,
      AppScope.read(context).nextStopId,
    ).addMove(start: start);
  }

  void _editMove(TripMove move) {
    Rd58Flow(
      context,
      _editor,
      _day,
      AppScope.read(context).nextStopId,
    ).editMove(move);
  }

  void _swapEatery(Stop s) {
    final options = ItineraryMockData.eatOptions(_editor.city);
    final selected = options.indexWhere((o) => o.name == s.name);
    Rd63EditSheets.swapPlace(
      context,
      city: _editor.city,
      isEat: true,
      selected: selected < 0 ? 0 : selected,
      onSelected: (i) {
        final option = options[i];
        _commit(() {
          s
            ..name = option.name
            ..address = ItineraryMockData.addressOf(option.name, _editor.city)
            ..mine = true;
        });
      },
    );
  }

  void _swapStay() {
    final options = ItineraryMockData.bedOptions(_editor.city);
    Rd63EditSheets.swapPlace(
      context,
      city: _editor.city,
      isEat: false,
      selected: _editor.stayIndex.clamp(0, options.length - 1),
      onSelected: (i) => _commit(() => _editor.stayIndex = i),
    );
  }

  void _addDayAt(int index) {
    if (_days.length >= ItineraryEditor.maxDays) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.max14Days)));
      return;
    }
    final date = widget.start.add(Duration(days: index));
    _commit(() {
      for (var i = 0; i < _days.length; i++) {
        if (!_days[i].date.isBefore(date)) {
          _days[i] = PlanDay(date: date.add(Duration(days: _days.length - i)), stops: _days[i].stops);
        }
      }
      _days.insert(index, PlanDay(date: date, stops: []));
      _day = index;
    });
  }

  void _removeDay(int index) {
    if (_days.length < 2) return;
    _commit(() {
      _days.removeAt(index);
      _day = (_day - 1).clamp(0, _days.length - 1);
    });
  }

  void _shiftDay(int from, int to) {
    if (from == to || to < 0 || to >= _days.length) return;
    _commit(() {
      final x = _days.removeAt(from);
      _days.insert(to, x);
      _day = to;
    });
  }

  void _dayMenu() {
    Rd63EditSheets.dayMenu(
      context,
      dayIndex: _day,
      dayCount: _days.length,
      onBefore: () {
        Navigator.pop(context);
        _addDayAt(_day);
      },
      onAfter: () {
        Navigator.pop(context);
        _addDayAt(_day + 1);
      },
      onMoveTo: () {
        Navigator.pop(context);
        Rd63EditSheets.moveDay(
          context,
          editor: _editor,
          dayIndex: _day,
          dayLine: _dayLine,
          onMoved: (to) => _shiftDay(_day, to),
        );
      },
      onSort: () {
        Navigator.pop(context);
        _sortDaysSheet();
      },
      onDelete: () async {
        Navigator.pop(context);
        final ok = await Rd63Sheets.confirmDeleteDay(context, _dayName(_day), _current.stops.length);
        if (ok == true && mounted) _removeDay(_day);
      },
    );
  }

  void _sortDaysSheet() {
    Rd63EditSheets.sortDays(
      context,
      editor: _editor,
      dayIndex: _day,
      dayLine: _dayLine,
      onMoved: (i, to) => _commit(() {
        final x = _days.removeAt(i);
        _days.insert(to, x);
        if (_day == i) _day = to;
      }),
      onAddFirst: () => _addDayAt(0),
      onAddLast: () => _addDayAt(_days.length),
    );
  }

  void _tripMenu() {
    showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s2, AppSpace.s3, AppSpace.s3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Rd63PopAction(icon: Icons.payments_outlined, label: L10n.estimateCost, onTap: _openRd64),
            Rd63PopAction(icon: Icons.share_outlined, label: L10n.shareTrip, onTap: () {
              Navigator.pop(context);
              widget.onBarAction?.call('share');
            }),
            Rd63PopAction(icon: Icons.group_outlined, label: L10n.members, onTap: () {
              Navigator.pop(context);
              widget.onBarAction?.call('members');
            }),
            Rd63PopAction(icon: Icons.tune, label: L10n.infoTripInfo, onTap: () {
              Navigator.pop(context);
              widget.onBarAction?.call('manage');
            }),
          ],
        ),
      ),
    );
  }

  void _openFabMenu() {
    setState(() => _fabOpen = true);
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: AppOverlay.transparent,
      pageBuilder: (_, _, _) => Rd63FabMenu(
        saved: widget.saved,
        onClose: () => Navigator.pop(context),
        onPick: _fabPick,
      ),
    ).whenComplete(() {
      if (mounted) setState(() => _fabOpen = false);
    });
  }

  Future<void> _fabPick(String action) async {
    if (action == 'tours19' || action == 'add18_3') {
      _openRd19Tours();
      return;
    }
    if (action.startsWith('add18_')) {
      _openRd18(int.parse(action.substring(6)));
      return;
    }
    switch (action) {
      case 'leg':
        _addMove();
      case 'pay':
        await _openExpenseForm();
      case 'bill':
        await _openReceiptScan();
      case 'checkin':
        await Rd50Flow.open(context, trips: AppScope.read(context).trips);
    }
  }

  Future<void> _openExpenseForm() async {
    final trip = widget.expenseTrip;
    if (trip == null) return;
    await Rd22ExpenseScreen.open(
      context,
      Rd22ExpenseArgs(
        trip: trip,
        day: _day,
      ),
    );
  }

  Future<void> _openReceiptScan() async {
    final trip = widget.expenseTrip;
    if (trip == null) return;
    final picked = await Rd54Flow.pick(context, read: true);
    if (!mounted || picked == null) return;
    Rd22Repository.syncFromStops(trip);
    final draft = Rd22Draft(
      image: picked.image,
      shared: Rd22Repository.membersOf(trip.id).asMap().keys.toList(),
      day: _day,
    );
    Rd54Fill.apply(
      draft: draft,
      trip: trip,
      image: picked.image,
    );
    if (!mounted) return;
    await Rd22ExpenseScreen.open(
      context,
      Rd22ExpenseArgs(
        trip: trip,
        draft: draft,
        day: _day,
      ),
    );
  }

  Future<void> _openRd18(int kind, {Rd18State? state, int? initialDay, int? initialTime}) async {
    final day = initialDay ?? _day;
    final last = _editor.dayAt(day).stops.isEmpty ? null : _editor.dayAt(day).stops.last;
    final time = initialTime ?? (last == null ? 540 : (last.time + last.length + 30).clamp(0, 1320));
    final inDay = <String>{
      for (final d in _editor.days)
        for (final s in d.stops) s.name,
    };
    final options = ItineraryMockData.bedOptions(_editor.city);
    final stayName = _editor.stayIndex < options.length ? options[_editor.stayIndex].name : '';
    final result = await showAppSheet<Rd18Result>(
      context: context,
      child: Rd18Flow(
        city: _editor.city,
        dayIndex: day,
        ideas: _editor.ideas,
        inDayNames: inDay,
        stayName: stayName,
        initialKind: kind,
        initialState: state ?? _addState.copyWith(kind: kind),
      ),
    );
    if (result == null || !mounted) return;
    if (result.recentQuery != null) {
      final old = _addState.recent.where((o) => o != result.recentQuery).toList();
      _addState = _addState.copyWith(recent: [result.recentQuery!, ...old].take(4).toList());
    }
    final entry = result.entry;
    switch (result.kind) {
      case Rd18ResultKind.bed:
        if (result.bedIndex != null) _commit(() => _editor.stayIndex = result.bedIndex!);
      case Rd18ResultKind.tour:
        await _openRd19Tour(result.name);
      case Rd18ResultKind.place:
        await _commitRd18Add(Rd18AddArgs(
          name: result.name,
          dayIndex: day,
          startMinutes: time,
          open: entry?.open,
          length: entry?.length,
          placeType: entry?.type ?? 3,
        ));
      case Rd18ResultKind.manual:
        await _commitRd18Add(Rd18AddArgs(
          name: result.name,
          dayIndex: day,
          startMinutes: time,
          at: result.at,
        ));
    }
  }
  Future<void> _openRd19Tours() async {
    final inTrip = _inTripNames();
    final result = await showRd19ToursSheet(
      context,
      city: _editor.city,
      inTripNames: inTrip,
      dayOf: (name) => _dayOf(name),
    );
    if (result == null || !mounted) return;
    await _handleRd19Result(result);
  }

  Future<void> _openRd19Tour(String name) async {
    final tour = Rd19Data.tour(name);
    if (tour == null) return;
    final inTrip = _inTripNames();
    final result = await showRd19TourSheet(
      context,
      tour: tour,
      city: Rd19Data.cityOf(name).isEmpty ? _editor.city : Rd19Data.cityOf(name),
      dayIndex: inTrip.contains(name) ? _dayOf(name) : null,
    );
    if (result == null || !mounted) return;
    await _handleRd19Result(result);
  }

  Set<String> _inTripNames() => {
        for (final d in _editor.days)
          for (final s in d.stops) s.name,
      };

  int _dayOf(String name) => _editor.days.indexWhere(
        (d) => d.stops.any((s) => s.name == name),
      );

  Future<void> _handleRd19Result(Rd19Result result) async {
    switch (result.kind) {
      case Rd19ResultKind.addToCalendar:
        final tour = result.tour;
        await _commitRd18Add(Rd18AddArgs(
          name: tour.name,
          city: Rd19Data.cityOf(tour.name),
          dayIndex: _day,
          startMinutes: _nextStart(_day),
          length: tour.lengthMinutes,
          placeType: 7,
        ));
      case Rd19ResultKind.viewInCalendar:
        if (result.dayIndex != null) _selectDay(result.dayIndex!);
      case Rd19ResultKind.provider:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(L10n.providerLinkPending)),
        );
    }
  }

  int _nextStart(int day) {
    final last = _editor.dayAt(day).stops.isEmpty ? null : _editor.dayAt(day).stops.last;
    return last == null ? 540 : (last.time + last.length + 30).clamp(0, 1320);
  }

  Future<void> _commitRd18Add(Rd18AddArgs args) async {
    final result = await showRd18AddSheet(context, editor: _editor, args: args);
    if (result == null || !mounted) return;
    _commit(() {
      if (result.mode == 1) {
        _editor.addIdea(result.name);
        return;
      }
      if (result.mode == 2) {
        _editor.addSpare(result.name);
        return;
      }
      final stop = Stop(
        id: _editor.allocateId(),
        name: result.name,
        time: result.time,
        length: result.length,
        kind: ItineraryEditor.kindOfType(result.placeType),
        address: ItineraryMockData.addressOf(result.name, _editor.city),
        mine: true,
        note: result.note.isEmpty ? null : result.note,
        type: result.placeType,
        openHours: ItineraryMockData.openHoursOf(result.name),
      );
      _editor.addStop(stop, result.dayIndex);
      _day = result.dayIndex;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(switch (result.mode) {
        1 => L10n.keptIdea,
        2 => L10n.keptSpare,
        _ => L10n.addedToDay(result.dayIndex + 1),
      }),
    ));
  }

  Future<void> _openAddSheet(Rd63AddArgs args, {int? initialDay, int? initialTime}) async {
    final day = initialDay ?? _day;
    final last = _editor.dayAt(day).stops.isEmpty ? null : _editor.dayAt(day).stops.last;
    final time = initialTime ?? (last == null ? 540 : (last.time + last.length + 30).clamp(0, 1320));
    final result = await showRd63AddSheet(
      context,
      editor: _editor,
      args: args,
      dayIndex: day,
      startMinutes: time,
    );
    if (result == null || !mounted) return;
    _commit(() {
      if (result.args.ideaIndex != null) _editor.removeIdeaAt(result.args.ideaIndex!);
      if (result.args.spareIndex != null) _editor.removeSpareAt(result.args.spareIndex!);
      if (result.mode == 1) {
        _editor.addIdea(result.args.name);
        return;
      }
      if (result.mode == 2) {
        _editor.addSpare(result.args.name);
        return;
      }
      final kind = result.args.kind == StopKind.eat || result.placeType == 0 ? StopKind.eat : ItineraryEditor.kindOfType(result.placeType);
      final stop = Stop(
        id: _editor.allocateId(),
        name: result.note.isNotEmpty ? result.note : result.args.name,
        time: result.time,
        length: result.length,
        kind: kind,
        address: ItineraryMockData.addressOf(result.args.name, _editor.city),
        mine: true,
        note: result.args.name != 'Địa điểm mới' && result.note.isNotEmpty ? null : result.note,
        type: result.placeType,
      );
      _editor.addStop(stop, result.dayIndex);
      _day = result.dayIndex;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(switch (result.mode) {
        1 => L10n.keptIdea,
        2 => L10n.keptSpare,
        _ => L10n.addedToDay(result.dayIndex + 1),
      }),
    ));
  }

  void _onSuggestion(Rd63Suggestion s) {
    if (s.group == 'tour') {
      _openRd19Tour(s.name);
      return;
    }
    final type = switch (s.group) {
      'eats' => 1,
      'hot' when s.name.contains('Mỹ Khê') || s.name.contains('Bãi Sau') => 0,
      _ => 3,
    };
    _openRd18(type, state: _addState.copyWith(kind: type, query: s.name));
  }

  @override
  Widget build(BuildContext context) {
    final day = _current;
    final cover = widget.coverKey ?? PlaceImage.keyFor(widget.city);
    final end = _days.last.date;
    final fabBottom = _fabBottom();
    final saved = widget.saved;
    return Column(
      children: [
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (_hint) _hideHint();
              final past = n.metrics.pixels > 96;
              if (past != _past && n.depth == 0) {
                setState(() => _past = past);
              }
              return false;
            },
            child: Stack(
              children: [
                CustomScrollView(
                  key: const ValueKey('mainScroll63'),
                  controller: _scroll,
                  slivers: [
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: Rd63CoverDelegate(
                        top: MediaQuery.paddingOf(context).top,
                        builder: (height, collapse) => Rd63Cover(
                          city: widget.city,
                          planName: widget.planName,
                          cover: cover,
                          saved: saved,
                          range: saved ? dateRange(widget.start, end) : '${_days.length} ${L10n.dayN}',
                          people: widget.people,
                          activities: _days.fold(0, (t, d) => t + d.stops.length),
                          height: height,
                          collapse: collapse,
                          onBack: widget.onBack ?? () => Navigator.of(context).maybePop(),
                          onMap: () => _openRd56(),
                          onMenu: _tripMenu,
                          onTab: saved ? widget.onTabs : null,
                          onAssistant: null,
                        ),
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildListDelegate([
                        if (widget.originLabel != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 0),
                            child: InkWell(
                              onTap: widget.onOrigin,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.link_outlined, size: 18, color: AppColors.primary),
                                    const SizedBox(width: AppSpace.s2),
                                    Expanded(
                                      child: Text(
                                        widget.originLabel!,
                                        style: AppTypography.bodySm.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (saved && widget.mismatch) _MismatchBanner(onRedo: widget.onRedo),
                        if (saved)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 0),
                            child: TextField(
                              controller: TextEditingController(text: _editor.desc),
                              onChanged: (v) => _editor.desc = v,
                              style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                              decoration: InputDecoration(
                                hintText: 'Thêm mô tả',
                                hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
                                isDense: true,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                              ),
                            ),
                          ),
                        SizedBox(
                          height: 56,
                          child: ListView(
                            controller: _dayRail,
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                            children: [
                              for (var i = 0; i < _days.length; i++) ...[
                                Padding(
                                  key: _dayKey(i),
                                  padding: const EdgeInsets.only(right: AppSpace.s2),
                                  child: ChoiceChip(
                                    key: ValueKey('dayChip$i'),
                                    label: Text(_dayName(i)),
                                    selected: i == _day,
                                    onSelected: (_) => _selectDay(i),
                                    selectedColor: AppColors.primary,
                                    backgroundColor: AppColors.surfaceVariant,
                                    labelStyle: AppTypography.bodySm.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: i == _day ? AppColors.onPrimary : AppColors.textSecondary,
                                    ),
                                    side: BorderSide.none,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
                                  ),
                                ),
                                if (i == _day)
                                  Padding(
                                    padding: const EdgeInsets.only(right: AppSpace.s2),
                                    child: Semantics(
                                      button: true,
                                      label: '${L10n.dayMenuShort} ${_dayName(_day)}',
                                      child: IconButton(
                                        key: const ValueKey('dayMenu63'),
                                        onPressed: _dayMenu,
                                        icon: const Icon(Icons.more_vert),
                                      ),
                                    ),
                                  ),
                              ],
                              Padding(
                                padding: const EdgeInsets.only(right: AppSpace.s2),
                                child: ActionChip(
                                  avatar: const Icon(Icons.add, size: 18),
                                  label: const Text(L10n.addDay),
                                  onPressed: () => _addDayAt(_day + 1),
                                  backgroundColor: AppColors.surfaceVariant,
                                  side: BorderSide.none,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        for (final m in day.moves)
                          Rd58Overlays.moveRow(
                            m,
                            dayIndex: _day,
                            stops: day.stops,
                            onTap: () => _editMove(m),
                          ),
                        if (day.stops.isEmpty)
                          Rd63EmptyDay(
                            saved: saved,
                            dayIndex: _day,
                            onMascot: _openFabMenu,
                            onAdd: _openFabMenu,
                            onRemove: () => _removeDay(_day),
                            canRemove: _days.length > 1,
                          )
                        else
                          ReorderableListView.builder(
                            key: const ValueKey('stops63'),
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: day.stops.length,
                            onReorderItem: (from, to) {
                              if (from == to) return;
                              final previous = List<Stop>.of(day.stops);
                              _commit(() {
                                final moved = day.stops.removeAt(from);
                                day.stops.insert(to, moved);
                              });
                              _undoToast(
                                L10n.orderChanged,
                                () => _commit(() => _editor.restoreOrder(_day, previous)),
                              );
                            },
                            itemBuilder: (_, i) => _reorderableStop(day.stops[i], i, _day),
                          ),
                        _nightCard(),
                        if (!saved && _days.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, 0),
                            child: Row(
                              children: [
                                if (_day < _days.length - 1)
                                  Expanded(
                                    child: AppButton(
                                      label: L10n.optimize,
                                      icon: Icons.route,
                                      variant: AppButtonVariant.tonal,
                                      onPressed: widget.onOptimize ?? _openRd65,
                                    ),
                                  ),
                                if (_day < _days.length - 1) const SizedBox(width: AppSpace.s2),
                                Expanded(
                                  child: AppButton(
                                    label: L10n.redo,
                                    icon: Icons.auto_awesome,
                                    variant: AppButtonVariant.tonal,
                                    onPressed: widget.onRedo ?? () => Navigator.of(context).pop('redo'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Rd63Sections(
                          editor: _editor,
                          dayIndex: _day,
          onPutIdea: (i) {
            _openRd18(0, state: _addState.copyWith(), initialDay: _day);
          },
          onUseSpare: (i) {
            final name = _editor.spare[i];
            _openAddSheet(Rd63AddArgs(name: name, photo: ItineraryEditor.photoOf(name), spareIndex: i));
          },
                          onAddSuggestion: _onSuggestion,
                          onOpenTour: _openRd19Tour,
                          onSeeAll: (label) {
                            if (label == L10n.toursSeeAll || label == L10n.toursAround) {
                              _openRd19Tours();
                              return;
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('$label: màn danh sách sẽ làm ở bước sau.')),
                            );
                          },
                        ),
                        const SizedBox(height: 160),
                      ]),
                    ),
                  ],
                ),
                if (!_fabOpen)
                  Positioned(
                    right: AppSpace.s4,
                    bottom: fabBottom,
                    child: Semantics(
                      button: true,
                      label: '${L10n.addActivity} ${_day + 1}',
                      child: FloatingActionButton(
                        key: const ValueKey('fab63'),
                        onPressed: _openFabMenu,
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        elevation: AppElevation.dialog,
                        shape: const CircleBorder(),
                        child: const Icon(Icons.add_rounded, size: 24),
                      ),
                    ),
                  ),
                if (widget.onAssistant != null && !_fabOpen) _assistantLayer(fabBottom),
              ],
            ),
          ),
        ),
        if (!saved)
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s3),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: AppShadows.sheet,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: L10n.redo,
                      icon: Icons.auto_awesome,
                      variant: AppButtonVariant.tonal,
                      onPressed: widget.onRedo ?? () => Navigator.of(context).pop('redo'),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s2),
                  Expanded(
                    child: AppButton(
                      label: L10n.chooseThisPlan,
                      onPressed: widget.onChoose ?? () => Navigator.of(context).pop('choose'),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _reorderableStop(Stop s, int i, int dayIndex) {
    final warn = _editor.warnings(s, _current.stops);
    return KeyedSubtree(
      key: ValueKey('reorder63-${s.id}'),
      child: Rd63StopRow(
        stop: s,
        warnings: warn,
        timeToNext: i < _current.stops.length - 1 ? (_editor.legMinutes(s, _current.stops[i + 1]) > 0 ? _editor.legMinutes(s, _current.stops[i + 1]) : null) : null,
        legMode: s.leg,
        onTap: () => _editStop(s),
        onLongPress: () => _holdStop(s),
        onDragStart: () {},
        onLegTap: i < _current.stops.length - 1 ? () => _editLeg(s, _current.stops[i + 1]) : null,
        onSwap: s.kind == StopKind.eat ? () => _swapEatery(s) : null,
      ),
    );
  }

  Widget _nightCard() {
    final options = ItineraryMockData.bedOptions(_editor.city);
    final bed = options[_editor.stayIndex.clamp(0, options.length - 1)];
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, AppSpace.s4, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: 52,
            child: Padding(padding: EdgeInsets.only(top: 20), child: Text(L10n.night, style: AppTypography.captionSm)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              key: const ValueKey('night63'),
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, 12, 15, 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppShadows.card,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: PlaceImage(name: bed.photo, width: 48, height: 48),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(bed.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        Text(fullAddress(ItineraryMockData.addressOf(bed.name, _editor.city)), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: L10n.changeStay,
                    child: IconButton(
                      onPressed: _swapStay,
                      icon: Icon(Icons.swap_horiz, size: 18, color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BubbleTail extends CustomPainter {
  const _BubbleTail({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BubbleTail oldDelegate) => oldDelegate.color != color;
}

class _MismatchBanner extends StatelessWidget {
  const _MismatchBanner({this.onRedo});

  final VoidCallback? onRedo;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, 0),
      padding: const EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.warning_amber_rounded, size: 22, color: AppColors.warning),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(L10n.itineraryMismatch, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text(L10n.itineraryMismatchBody, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
          AppButton(label: L10n.redo, icon: Icons.auto_awesome, variant: AppButtonVariant.tonal, block: true, onPressed: onRedo),
        ],
      ),
    );
  }
}
