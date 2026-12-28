import 'dart:async';
import 'dart:math' show max;

import 'package:flutter/material.dart';

import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/design_system/tokens/app_typography.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/features/itinerary/presentation/rd56/rd56_data.dart';
import 'package:travel_connect/features/itinerary/presentation/rd15/rd15_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/stop_detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/rd63/rd63_add_sheet.dart';
import 'package:travel_connect/features/itinerary/presentation/rd63/rd63_editor.dart';
import 'package:travel_connect/core/widgets/app_mascot.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/itinerary/data/rd66_data.dart';
import 'package:travel_connect/features/itinerary/presentation/rd56/rd56_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/rd66/rd66_sheets.dart';

class Rd66OpenArgs {
  const Rd66OpenArgs({
    required this.trip,
    this.dayIndex = 0,
    this.now,
    this.onChanged,
  });

  final Trip trip;
  final int dayIndex;
  final DateTime? now;
  final VoidCallback? onChanged;
}

class Rd66Screen extends StatefulWidget {
  const Rd66Screen({super.key, required this.args});

  final Rd66OpenArgs args;

  static Future<void> open(BuildContext context, Rd66OpenArgs args) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => Rd66Screen(args: args)),
    );
  }

  @override
  State<Rd66Screen> createState() => _Rd66ScreenState();
}

class _Rd66ScreenState extends State<Rd66Screen> {
  static final Map<String, bool> _background = {};

  late final Trip _trip;
  late final int _dayIndex;
  late final DateTime _now;
  late final int _nowMinutes;
  bool _located = false;
  int? _customTravelMinutes;
  LegMode _transport = LegMode.motorbike;
  final Set<int> _done = {};
  final Set<int> _keep = {};
  Timer? _toastTimer;
  String? _toast;
  VoidCallback? _toastUndo;

  String get _key => '${_trip.id}:$_dayIndex';
  List<Stop> get _stops => _dayIndex >= _trip.days.length
      ? const <Stop>[]
      : _trip.days[_dayIndex].stops;

  @override
  void initState() {
    super.initState();
    _trip = widget.args.trip;
    _dayIndex = widget.args.dayIndex.clamp(0, max(0, _trip.days.length - 1));
    _now = widget.args.now ?? DateTime.now();
    _nowMinutes = _now.hour * 60 + _now.minute;
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _toastMessage(String message, [VoidCallback? undo]) {
    _toastTimer?.cancel();
    setState(() {
      _toast = message;
      _toastUndo = undo;
    });
    _toastTimer = Timer(Duration(seconds: undo == null ? 3 : 5), () {
      if (!mounted) return;
      setState(() {
        _toast = null;
        _toastUndo = null;
      });
    });
  }

  void _commit() {
    setState(() {});
    widget.args.onChanged?.call();
  }

  Future<T?> _openSheet<T>(Widget sheet) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface.withValues(alpha: 0),
      builder: (_) => SingleChildScrollView(child: sheet),
    );
  }

  Future<void> _openLocationDialog() {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        icon: Icon(Icons.my_location, size: 30, color: AppColors.primary),
        title: Text(L10n.rd66LocationDialogTitle, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
        content: Text(L10n.rd66LocationQuestion, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
        contentPadding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s2),
        actionsPadding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s4),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppButton(
                label: L10n.rd66LocationWhileUsing,
                variant: AppButtonVariant.primary,
                block: true,
                onPressed: () {
                  Navigator.pop(ctx);
                  _setLocation(true);
                },
              ),
              const SizedBox(height: AppSpace.s2),
              AppButton(
                label: L10n.rd66LocationOnce,
                variant: AppButtonVariant.tonal,
                block: true,
                onPressed: () {
                  Navigator.pop(ctx);
                  _setLocation(true);
                },
              ),
              const SizedBox(height: AppSpace.s2),
              AppButton(
                label: L10n.rd66LocationDeny,
                variant: AppButtonVariant.text,
                block: true,
                onPressed: () {
                  Navigator.pop(ctx);
                  _setLocation(false);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _setLocation(bool granted) {
    setState(() => _located = granted);
    _toastMessage(granted ? L10n.rd66ToastAllow : L10n.rd66ToastDeny);
  }

  Future<void> _openTransport() async {
    final chosen = await _openSheet<int>(
      Rd66ChoiceSheet<int>(
        title: L10n.rd66ChooseTransport,
        options: [
          for (final mode in LegMode.cityOrder)
            Rd66Choice(
              value: mode.index,
              title: Rd56Data.legModeLabel(mode),
              icon: _modeIcon(mode),
              selected: _transport == mode,
            ),
        ],
      ),
    );
    if (!mounted || chosen == null) return;
    setState(() => _transport = LegMode.values[chosen]);
  }

  Future<void> _markArrived(Stop stop) async {
    final wasCustom = _customTravelMinutes;
    setState(() {
      _done.add(stop.id);
      _customTravelMinutes = null;
    });
    _toastMessage(L10n.rd66ToastArrived(stop.name), () {
      if (!mounted) return;
      setState(() {
        _done.remove(stop.id);
        _customTravelMinutes = wasCustom;
      });
    });
  }

  Future<void> _openLateAdjust(Rd66NextInfo info) async {
    final option = await _openSheet<Rd66LateAction>(Rd66LateSheet(info: info, nowMinutes: _nowMinutes));
    if (!mounted || option == null) return;
    switch (option) {
      case Rd66LateAction.shift:
        final snapshot = Rd66DaySnapshot(_stops)..capture();
        final changes = Rd66Logic.shiftPlan(info, _nowMinutes);
        if (changes.isEmpty) return;
        setState(() {
          for (final c in changes) {
            final s = c.stop;
            final idx = _stops.indexWhere((x) => x.id == s.id);
            if (idx >= 0) {
              _stops[idx].time = c.time;
              _stops[idx].mine = true;
            }
          }
          _customTravelMinutes = null;
        });
        _commit();
        _toastMessage(
          L10n.rd66ToastShifted(changes.first.stop.name, clock(changes.first.time)),
          () {
            if (!mounted) return;
            snapshot.restore();
            _commit();
            setState(() {});
          },
        );
      case Rd66LateAction.skip:
        if (info.index >= info.dayStops.length - 1) return;
        final snapshot = Rd66DaySnapshot(_stops)..capture();
        final removed = info.stop!;
        final spare = _trip.spare;
        spare.add(removed.name);
        setState(() {
          if (info.index > 0) _stops[info.index - 1].leg = null;
          _stops.removeWhere((s) => s.id == removed.id);
          _customTravelMinutes = null;
        });
        _commit();
        _toastMessage(L10n.rd66ToastSkipped(removed.name), () {
          if (!mounted) return;
          spare.remove(removed.name);
          snapshot.restore();
          _commit();
          setState(() {});
        });
      case Rd66LateAction.keep:
        return;
    }
  }

  Future<void> _openRainAdjust(Rd66RainRisk risk) async {
    final result = await _openSheet<Rd66RainResult>(Rd66RainSheet(risk: risk, trip: _trip, dayIndex: _dayIndex));
    if (!mounted || result == null) return;
    if (risk.dayIndex >= _trip.days.length) return;
    final stops = _trip.days[risk.dayIndex].stops;
    switch (result.action) {
      case Rd66RainAction.swap:
        final snapshot = Rd66DaySnapshot(stops)..capture();
        final target = result.target;
        if (target == null) return;
        final rainStop = risk.stop;
        setState(() {
          final previousTime = rainStop.time;
          rainStop.time = target.time;
          target.time = previousTime;
          rainStop.mine = true;
          target.mine = true;
          stops.sort((a, b) => a.time.compareTo(b.time));
          for (final s in stops) {
            s.leg = null;
          }
        });
        _commit();
        _toastMessage(
          L10n.rd66ToastSwapped(rainStop.name, clock(rainStop.time)),
          () {
            if (!mounted) return;
            snapshot.restore();
            _commit();
            setState(() {});
          },
        );
      case Rd66RainAction.replace:
        final snapshot = Rd66DaySnapshot(stops)..capture();
        final indoor = result.indoor;
        if (indoor == null) return;
        final rainStop = risk.stop;
        final index = stops.indexWhere((s) => s.id == rainStop.id);
        if (index < 0) return;
        final replacement = Stop(
          id: AppScope.read(context).nextStopId++,
          name: indoor.name,
          time: rainStop.time,
          length: indoor.length,
          kind: StopKind.spot,
          address: indoor.address,
          mine: true,
          type: 3,
          openHours: (indoor.open, indoor.close),
        );
        final spare = _trip.spare;
        spare.add(rainStop.name);
        setState(() {
          stops[index] = replacement;
          if (index > 0) stops[index - 1].leg = null;
        });
        _commit();
        _toastMessage(L10n.rd66ToastReplaced(indoor.name), () {
          if (!mounted) return;
          spare.remove(rainStop.name);
          snapshot.restore();
          _commit();
          setState(() {});
        });
      case Rd66RainAction.keep:
        setState(() => _keep.add(risk.stop.id));
        _toastMessage(L10n.rd66ToastKeep, () {
          if (!mounted) return;
          setState(() => _keep.remove(risk.stop.id));
        });
    }
  }

  Future<void> _showTripPage(Widget page) async {
    _toastTimer?.cancel();
    setState(() {
      _toast = null;
      _toastUndo = null;
    });
    await Navigator.of(context).push<void>(MaterialPageRoute<void>(builder: (_) => page));
    if (mounted) setState(() {});
  }

  void _details(Stop stop) {
    _showTripPage(StopDetailScreen(trip: _trip, dayIndex: _dayIndex, stopId: stop.id));
  }

  Future<void> _addNearby(Rd66NearbyPlace place) async {
    if (_dayIndex >= _trip.days.length) return;
    final app = AppScope.read(context);
    final editor = ItineraryEditor.fromTrip(_trip, app.nextStopId);
    final result = await showRd63AddSheet(
      context,
      editor: editor,
      args: Rd63AddArgs(name: place.name, photo: place.photo),
      dayIndex: _dayIndex,
      startMinutes: Rd66Data.ceilToFive(_nowMinutes).clamp(0, 1435),
    );
    if (!mounted || result == null) return;
    if (result.mode == 1) {
      editor.addIdea(place.name);
    } else if (result.mode == 2) {
      editor.addSpare(place.name);
    } else {
      editor.addStop(Stop(
        id: app.nextStopId++,
        name: place.name,
        time: result.time,
        length: result.length,
        kind: ItineraryEditor.kindOfType(result.placeType),
        address: place.address,
        mine: true,
        note: result.note,
        type: result.placeType,
      ), result.dayIndex);
    }
    _commit();
    _toastMessage(switch (result.mode) {
      1 => L10n.keptIdea,
      2 => L10n.keptSpare,
      _ => L10n.addedToDay(result.dayIndex + 1),
    });
  }

  Future<void> _openMap(Stop? stop) async {
    await Rd66MapLauncher.open(context, trip: _trip, dayIndex: _dayIndex, stopId: stop?.id);
  }

  IconData _modeIcon(LegMode mode) => switch (mode) {
        LegMode.walk => Icons.directions_walk,
        LegMode.motorbike => Icons.two_wheeler,
        LegMode.car => Icons.directions_car,
        LegMode.taxi => Icons.local_taxi,
        LegMode.coach => Icons.directions_bus,
        LegMode.train => Icons.train,
        LegMode.boat => Icons.directions_boat,
        LegMode.plane => Icons.flight,
      };

  @override
  Widget build(BuildContext context) {
    final info = Rd66Logic.nextOf(
      dayStops: _stops,
      nowMinutes: _nowMinutes,
      located: _located,
      customTravelMinutes: _customTravelMinutes,
      done: _done,
    );
    final risk = info.stop == null
        ? null
        : Rd66Data.rainRisk(_trip, _dayIndex, _nowMinutes, _done, _keep);
    final nearby = _located
        ? Rd66Logic.nearbyPlaces(
            _trip,
            _trip.days.expand((d) => d.stops).toList(),
            _transport,
          )
        : const <Rd66NearbyPlace>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: AppIconButton(
          icon: Icons.arrow_back,
          label: L10n.rd66Back,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(L10n.rd66Title, style: AppTypography.titleLg),
        actions: [
          AppIconButton(
            icon: Icons.calendar_today_outlined,
            label: L10n.rd66SeeItinerary,
            onPressed: () => _showTripPage(ItineraryScreen(trip: _trip)),
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(0, AppSpace.s2, 0, AppSpace.s6),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s1),
                child: Text(
                  L10n.rd66HeaderSub(
                    Rd66Data.cityOf(_trip),
                    _dayIndex + 1,
                    _trip.days.length,
                  ),
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
              ),
              if (info.stop != null)
                _NextStopCard(
                  info: info,
                  trip: _trip,
                  dayIndex: _dayIndex,
                  onDetails: () => _details(info.stop!),
                  onArrived: () => _markArrived(info.stop!),
                  onAdjust: () => _openLateAdjust(info),
                  onDirections: () => _openMap(info.stop),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, AppSpace.s4),
                  child: _DayDoneCard(
                    trip: _trip,
                    dayIndex: _dayIndex,
                    onNext: () => Rd15Screen.open(context, Rd15OpenArgs(trip: _trip)),
                  ),
                ),
              if (!_located && info.stop != null)
                _InfoCard(
                  icon: Icons.my_location,
                  title: L10n.rd66LocationTitle,
                  body: L10n.rd66LocationBody,
                  button: AppButton(
                    label: L10n.rd66AllowLocation,
                    variant: AppButtonVariant.tonal,
                    onPressed: _openLocationDialog,
                  ),
                ),
              if (risk != null)
                _InfoCard(
                  icon: Icons.umbrella_outlined,
                  title: L10n.rd66RainMay(risk.when),
                  body: L10n.rd66RainBody(
                    risk.stop.name,
                    risk.percent,
                    '${clock(risk.stop.time)}–${clock(risk.stop.time + risk.stop.length)}',
                  ),
                  button: AppButton(
                    label: L10n.rd66SeeOptions,
                    onPressed: () => _openRainAdjust(risk),
                  ),
                ),
              if (info.index + 1 < info.dayStops.length) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s5, AppSpace.s4, AppSpace.s2),
                  child: Text(
                    L10n.rd66AfterThat,
                    style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                  ),
                ),
                for (final stop in info.dayStops.skip(info.index + 1))
                  _LaterRow(
                    stop: stop,
                    onTap: () => _details(stop),
                  ),
              ],
              _WeatherSection(
                trip: _trip,
                nowMinutes: _nowMinutes,
                onRetry: () => _toastMessage(L10n.rd66ToastNoForecast),
              ),
              if (nearby.isNotEmpty) ...[
                AppSection(
                  title: L10n.rd66NearYou,
                  sub: L10n.rd66FastestFirst,
                  action: AppChip(
                    label: Rd56Data.legModeLabel(_transport),
                    icon: _modeIcon(_transport),
                    selected: false,
                    onPressed: _openTransport,
                  ),
                ),
                SizedBox(
                  height: 208,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                    scrollDirection: Axis.horizontal,
                    itemCount: nearby.length,
                    separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s3),
                    itemBuilder: (_, i) => _NearbyCard(
                      place: nearby[i],
                      minutes: Rd66Data.minutesFromLeg(_transport, '${nearby[i].km} km'),
                      onAdd: () => _addNearby(nearby[i]),
                    ),
                  ),
                ),
              ],
              if (_located)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, 0),
                  child: AppSwitchRow(
                    title: L10n.rd66BackgroundTitle,
                    subtitle: L10n.rd66BackgroundBody,
                    value: _background[_key] ?? false,
                    onChanged: (v) {
                      setState(() => _background[_key] = v);
                      _toastMessage(v ? L10n.rd66ToastBackgroundOn : L10n.rd66ToastBackgroundOff);
                    },
                  ),
                ),
            ],
          ),
          if (_toast != null)
            Positioned(
              left: AppSpace.s4,
              right: AppSpace.s4,
              bottom: AppSpace.s4,
              child: _ToastBar(message: _toast!, undo: _toastUndo, onUndo: () {
                final undo = _toastUndo;
                setState(() {
                  _toast = null;
                  _toastUndo = null;
                });
                undo?.call();
              }),
            ),
        ],
      ),
    );
  }
}

abstract final class Rd66MapLauncher {
  static Future<void> open(
    BuildContext context, {
    required Trip trip,
    required int dayIndex,
    int? stopId,
  }) async {
    await Rd56Screen.open(
      context,
      args: Rd56OpenArgs(trip: trip, dayIndex: dayIndex, stopId: stopId),
    );
  }
}

class _NextStopCard extends StatelessWidget {
  const _NextStopCard({
    required this.info,
    required this.trip,
    required this.dayIndex,
    required this.onDetails,
    required this.onArrived,
    required this.onAdjust,
    required this.onDirections,
  });

  final Rd66NextInfo info;
  final Trip trip;
  final int dayIndex;
  final VoidCallback onDetails;
  final VoidCallback onArrived;
  final VoidCallback onAdjust;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final stop = info.stop!;
    final isLate = info.late > 0;
    final accent = isLate ? AppColors.warning : AppColors.primary;
    final minutes = info.travelMinutes > 0 ? long(info.travelMinutes) : L10n.rd66UnknownDuration;
    final address = stop.address.isEmpty ? L10n.rd66AddressFallback : fullAddress(stop.address);
    final status = isLate
        ? L10n.rd66MayBeLate(long(info.late))
        : L10n.rd66NextIn(long(max(0, info.waitMinutes)));
    final guidance = isLate
        ? L10n.rd66GoNowArrive(clock(info.arrival))
        : info.travelMinutes > 0 && info.fromName != null
            ? L10n.rd66ShouldLeave(info.fromName!, clock(info.leaveAt))
            : L10n.rd66LeaveUnknown;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        boxShadow: [BoxShadow(color: AppColors.border.withValues(alpha: 0.12), blurRadius: 14, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 170,
            child: PlaceImage(name: Rd66Logic.photoKeyFor(stop, trip)),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.s5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(isLate ? Icons.warning_amber_rounded : Icons.schedule, size: 20, color: accent),
                    const SizedBox(width: AppSpace.s2),
                    Expanded(
                      child: Text(
                        status,
                        style: (isLate ? AppTypography.bodyLg : AppTypography.bodyMd).copyWith(
                          color: accent,
                          fontWeight: isLate ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.s2),
                InkWell(
                  onTap: onDetails,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        clock(stop.time),
                        style: AppTypography.display.copyWith(color: AppColors.textPrimary),
                      ),
                      const SizedBox(width: 0, height: AppSpace.s1),
                      Text(
                        stop.name,
                        style: AppTypography.titleXl.copyWith(color: AppColors.textPrimary),
                      ),
                      Text(
                        address,
                        style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.s5),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isLate ? AppColors.warningContainer : AppColors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.my_location, size: 20, color: accent),
                      ),
                      const SizedBox(width: AppSpace.s2),
                      Expanded(
                        child: Container(
                          height: 3,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(_iconOf(info.mode), size: 20, color: accent),
                          const SizedBox(width: AppSpace.s1),
                          Text(
                            minutes,
                            style: AppTypography.subtitle.copyWith(color: accent, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(width: AppSpace.s2),
                      Expanded(
                        child: Container(
                          height: 3,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isLate ? AppColors.warningContainer : AppColors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.location_on, size: 20, color: accent),
                      ),
                    ],
                  ),
                ),
                Text.rich(
                  TextSpan(
                    style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                    children: _guidanceSpans(guidance, accent),
                  ),
                ),
                const SizedBox(height: AppSpace.s5 - 4),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: isLate ? L10n.rd66AdjustSchedule : L10n.rd66Arrived,
                        variant: AppButtonVariant.tonal,
                        onPressed: isLate ? onAdjust : onArrived,
                      ),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: AppButton(
                        label: L10n.rd66Directions,
                        icon: Icons.navigation,
                        onPressed: onDirections,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<TextSpan> _guidanceSpans(String text, Color color) {
    final bold = info.late > 0
        ? clock(info.arrival)
        : info.travelMinutes > 0
            ? clock(info.leaveAt)
            : '';
    if (bold.isEmpty || !text.contains(bold)) return [TextSpan(text: text)];
    final idx = text.indexOf(bold);
    return [
      TextSpan(text: text.substring(0, idx)),
      TextSpan(
        text: bold,
        style: AppTypography.bodyMd.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      TextSpan(text: text.substring(idx + bold.length)),
    ];
  }

  IconData _iconOf(LegMode mode) => switch (mode) {
        LegMode.walk => Icons.directions_walk,
        LegMode.motorbike => Icons.two_wheeler,
        LegMode.car => Icons.directions_car,
        LegMode.taxi => Icons.local_taxi,
        LegMode.coach => Icons.directions_bus,
        LegMode.train => Icons.train,
        LegMode.boat => Icons.directions_boat,
        LegMode.plane => Icons.flight,
      };
}

class _DayDoneCard extends StatelessWidget {
  const _DayDoneCard({required this.trip, required this.dayIndex, required this.onNext});

  final Trip trip;
  final int dayIndex;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final tomorrow = dayIndex + 1 < trip.days.length ? trip.days[dayIndex + 1].stops.firstOrNull : null;
    final body = tomorrow == null
        ? L10n.rd66TripEnded
        : L10n.rd66TomorrowStart(clock(tomorrow.time), tomorrow.name);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
      padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s6, AppSpace.s5, AppSpace.s5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        boxShadow: [BoxShadow(color: AppColors.border.withValues(alpha: 0.12), blurRadius: 14, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          AppMascot(size: 120, mood: MascotMood.happy),
          const SizedBox(height: AppSpace.s3),
          Text(L10n.rd66DayDone, style: AppTypography.titleXl.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppSpace.s2),
          Text(body, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
          const SizedBox(height: AppSpace.s5),
          AppButton(label: L10n.rd11Recap, onPressed: onNext),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.body, required this.button});

  final IconData icon;
  final String title;
  final String body;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, 0),
      padding: const EdgeInsets.all(AppSpace.s5),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppSize.touchMin,
            height: AppSize.touchMin,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
            child: Icon(icon, size: 26, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpace.s3 + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.titleSm.copyWith(color: AppColors.onPrimaryContainer)),
                const SizedBox(height: AppSpace.s1),
                Text(body, style: AppTypography.bodyMd.copyWith(color: AppColors.onPrimaryContainer)),
                const SizedBox(height: AppSpace.s3),
                button,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LaterRow extends StatelessWidget {
  const _LaterRow({required this.stop, required this.onTap});

  final Stop stop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s4, AppSpace.s2),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Row(
            children: [
              SizedBox(
                width: AppSize.touchMin,
                child: Text(clock(stop.time), style: AppTypography.bodyLg.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(stop.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodyLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                    Text(stop.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeatherSection extends StatelessWidget {
  const _WeatherSection({required this.trip, required this.nowMinutes, required this.onRetry});

  final Trip trip;
  final int nowMinutes;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final forecast = Rd66Data.forecastOf(trip);
    final hour = nowMinutes ~/ 60;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSection(
          title: L10n.rd66WeatherTitle,
          sub: forecast == null ? null : L10n.rd66WeatherSub(forecast.area, clock(hour * 60)),
        ),
        if (forecast == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            child: Row(
              children: [
                Expanded(child: Text(L10n.rd66NoForecast(Rd66Data.cityOf(trip)), style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary))),
                AppButton(label: L10n.retry, variant: AppButtonVariant.tonal, onPressed: onRetry),
              ],
            ),
          )
        else
          SizedBox(
            height: 132,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
              scrollDirection: Axis.horizontal,
              itemCount: forecast.days.first.where((f) => f.hour >= hour).length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
              itemBuilder: (_, i) {
                final f = forecast.days.first.where((x) => x.hour >= hour).elementAt(i);
                final wet = f.rain >= Rd66Data.rainPercent;
                return Container(
                  width: 76,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: AppSpace.s3),
                  decoration: BoxDecoration(
                    color: wet ? AppColors.primaryContainer : AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        f.hour == hour ? L10n.rd66NowHour : L10n.rd66Hour(f.hour),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      ),
                      Icon(f.icon, size: 30, color: wet ? AppColors.primary : AppColors.warning),
                      Text('${f.temperature}°C', style: AppTypography.bodyLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.umbrella_outlined, size: 14, color: wet ? AppColors.onPrimaryContainer : AppColors.textSecondary),
                          const SizedBox(width: 2),
                          Text('${f.rain}%', style: AppTypography.caption.copyWith(color: wet ? AppColors.onPrimaryContainer : AppColors.textSecondary, fontWeight: wet ? FontWeight.w700 : FontWeight.w400)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _NearbyCard extends StatelessWidget {
  const _NearbyCard({required this.place, required this.minutes, required this.onAdd});

  final Rd66NearbyPlace place;
  final int minutes;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Stack(
        children: [
          InkWell(
            onTap: onAdd,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: SizedBox(height: 106, width: 150, child: PlaceImage(name: place.photo)),
                ),
                const SizedBox(height: AppSpace.s2),
                Text(place.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                Text('${place.rating} (${place.reviews}) · ${long(minutes)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                Text(fullAddress(place.address), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
              ],
            ),
          ),
          Positioned(
            right: -4,
            top: -4,
            child: SizedBox(
              width: AppSize.touchMin,
              height: AppSize.touchMin,
              child: AppIconButton(icon: Icons.add, label: L10n.rd66AddToToday(place.name), filled: true, onPressed: onAdd),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToastBar extends StatelessWidget {
  const _ToastBar({required this.message, this.undo, required this.onUndo});

  final String message;
  final VoidCallback? undo;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s2, AppSpace.s3),
      decoration: BoxDecoration(
        color: AppColors.textPrimary,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Expanded(child: Text(message, style: AppTypography.bodySm.copyWith(color: AppColors.surface))),
          if (undo != null) ...[
            const SizedBox(width: AppSpace.s2),
            TextButton(onPressed: onUndo, child: Text(L10n.rd66Undo, style: AppTypography.label.copyWith(color: AppColors.primaryContainer))),
          ],
        ],
      ),
    );
  }
}
