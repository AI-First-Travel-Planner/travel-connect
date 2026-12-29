import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/app_state.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/format.dart' show clock, long, money;
import '../../../../core/widgets/app_widgets.dart';
import '../../../itinerary/data/itinerary_mock_data.dart';
import '../../../itinerary/presentation/rd19/rd19_data.dart';
import '../../../itinerary/presentation/rd19/rd19_tour_detail.dart';
import '../../data/rd04_data.dart';
import '../../data/rd06_data.dart';
import '../../data/rd09_data.dart';
import '../../data/rd42_data.dart';
import '../../data/rd50_models.dart';
import '../rd04/rd04_event_screen.dart';
import '../rd08_profile_screen.dart';
import '../rd09_comments_sheet.dart';
import '../rd09_post_card.dart';
import '../rd09_style.dart';
import '../rd10_shared_trip_screen.dart';
import 'rd06_models.dart';
import 'rd06_sheets.dart';
import 'rd06_widgets.dart';
import '../rd50/rd50_flow.dart';

Future<void> rd06OpenPlace(BuildContext context, String rawName, {String? city}) async {
  final name = Rd06Data.cleanName(rawName);
  final tour = Rd19Data.tour(name);
  if (tour != null) {
    final tourCity = city != null && city.isNotEmpty ? city : Rd19Data.cityOf(name);
    await showRd19TourSheet(
      context,
      tour: tour,
      city: tourCity.isNotEmpty ? tourCity : (Rd06Data.cityGuess(name) ?? ''),
      dayIndex: null,
    );
    return;
  }
  Rd04Event? event;
  for (final e in Rd04Data.events) {
    if (e.name == name) {
      event = e;
      break;
    }
  }
  if (event != null) {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd04EventScreen(event: event!, state: Rd04State(), onChanged: () {}),
      ),
    );
    return;
  }
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(builder: (_) => Rd06Screen(name: name, city: city)),
  );
}

String _canonicalName(Rd06Artboard? artboard, String fallback) {
  return switch (artboard) {
    Rd06Artboard.place || Rd06Artboard.checkin || Rd06Artboard.save || Rd06Artboard.rate || Rd06Artboard.publicTrips || Rd06Artboard.gone || Rd06Artboard.fix => 'Biển Mỹ Khê',
    Rd06Artboard.map || Rd06Artboard.nearby => 'Phố cổ',
    Rd06Artboard.eat => 'Mì Quảng Chú Năm',
    Rd06Artboard.stay => 'Nhà vườn An Nhiên',
    Rd06Artboard.missing || Rd06Artboard.addToTrip => 'Chùa Linh Ứng',
    null => Rd06Data.cleanName(fallback),
  };
}

class Rd06Screen extends StatefulWidget {
  const Rd06Screen({super.key, required this.name, this.city, this.artboard});

  final String name;
  final String? city;
  final Rd06Artboard? artboard;

  @override
  State<Rd06Screen> createState() => _Rd06ScreenState();
}

class _Rd06ScreenState extends State<Rd06Screen> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _mapKey = GlobalKey();
  final GlobalKey _checkinKey = GlobalKey();
  final GlobalKey _nearbyKey = GlobalKey();
  late final String _name = _canonicalName(widget.artboard, widget.name);
  bool _past = false;
  bool _mapOpen = false;

  @override
  void initState() {
    super.initState();
    _mapOpen = widget.artboard == Rd06Artboard.map;
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyArtboard());
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final past = _scroll.offset > 44;
    if (past != _past) setState(() => _past = past);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _applyArtboard() async {
    if (!mounted) return;
    switch (widget.artboard) {
      case Rd06Artboard.map:
        _scrollTo(_mapKey);
      case Rd06Artboard.checkin:
        _scrollTo(_checkinKey);
      case Rd06Artboard.nearby:
        _scrollTo(_nearbyKey);
      case Rd06Artboard.save:
        await _openSaveSheet();
      case Rd06Artboard.addToTrip:
        await _openAddTripSheet();
      case Rd06Artboard.rate:
        await _openRateSheet(4);
      case Rd06Artboard.publicTrips:
        await _openPublicTrips();
      case Rd06Artboard.gone:
        await _openGone();
      case Rd06Artboard.fix:
        await _openFix();
      case Rd06Artboard.place:
      case Rd06Artboard.eat:
      case Rd06Artboard.stay:
      case Rd06Artboard.missing:
      case null:
    }
  }

  void _scrollTo(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = key.currentContext;
      if (target == null || !mounted) return;
      Scrollable.ensureVisible(
        target,
        duration: AppMotion.base,
        curve: AppMotion.easeStandard,
        alignment: 0.05,
      );
    });
  }

  void _toast(String message, {VoidCallback? onUndo}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Expanded(child: Text(message)),
            if (onUndo != null)
              TextButton(
                onPressed: () {
                  messenger.hideCurrentSnackBar();
                  onUndo();
                },
                child: Text(L10n.undo),
              ),
          ],
        ),
      ),
    );
  }

  void _toggleSaved(String name) {
    setState(() {
      if (!Rd06Data.saved.remove(name)) Rd06Data.saved.add(name);
    });
  }

  Future<void> _openSaveSheet() async {
    final pics = Rd06Data.photosOf(_name);
    final result = await showAppSheet<String>(
      context: context,
      child: Rd06SaveSheet(
        name: _name,
        address: Rd06Data.addressOf(_name, city: widget.city),
        photo: pics.isEmpty ? null : pics.first,
        kind: Rd06Data.kindOf(_name),
        initialSaved: Rd06Data.saved.contains(_name),
        initialNote: Rd06Data.notes[_name] ?? '',
        onNoteChanged: (v) => Rd06Data.notes[_name] = v,
      ),
    );
    if (!mounted || result == null) return;
    if (result == 'saved') {
      Rd06Data.saved.add(_name);
      _refresh();
      _toast(
        L10n.rd06SavedToast,
        onUndo: () {
          Rd06Data.saved.remove(_name);
          _refresh();
        },
      );
    } else if (result == 'unsaved') {
      Rd06Data.saved.remove(_name);
      _refresh();
      _toast(
        L10n.rd06UnsavedToast,
        onUndo: () {
          Rd06Data.saved.add(_name);
          _refresh();
        },
      );
    } else if (result == 'add') {
      await _openAddTripSheet();
    }
  }

  String _tripCity(Trip trip) {
    if (trip.destinations.isNotEmpty) return trip.destinations.first.name;
    return Rd06Data.cityGuess(_name) ?? '';
  }

  String _tripStatus(Trip trip) {
    final fact = Rd06Data.factOf(_name);
    if (fact.kind == 1) {
      final options = ItineraryMockData.bedOptions(_tripCity(trip));
      final idx = options.indexWhere((o) => o.name == _name);
      if (idx >= 0 && trip.stayIndex == idx) return L10n.rd06TripBed;
    }
    for (var i = 0; i < trip.days.length; i++) {
      if (trip.days[i].stops.any((s) => s.name == _name)) {
        return L10n.rd06InDay(i + 1);
      }
    }
    if (trip.ideas.contains(_name)) return L10n.rd06Unsched;
    return '';
  }

  String _tripFar(Trip trip) {
    final geo = Rd06Data.geo[Rd06Data.cleanName(_name)];
    final city = _tripCity(trip);
    final center = Rd06Data.mid[city];
    if (geo == null || center == null) return '';
    final d = Rd06Data.distanceKm((geo.lat, geo.lng), center);
    if (d == null || d <= 60) return '';
    return L10n.rd06FarFrom(city, Rd06Data.kmLabel(d));
  }

  Future<void> _openAddTripSheet() async {
    final app = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
    final trips = app?.trips ?? const <Trip>[];
    await showAppSheet<void>(
      context: context,
      child: Rd06AddTripSheet(
        name: _name,
        trips: trips,
        statusOf: _tripStatus,
        farOf: _tripFar,
        onPick: (sheetContext, trip) {
          Navigator.of(sheetContext).pop();
          _putInTrip(trip, app);
        },
        onAiPlan: () {
          Navigator.of(context).pop();
          _toast(L10n.rd06AiPending);
        },
      ),
    );
  }

  void _putInTrip(Trip trip, AppState? app) {
    final fact = Rd06Data.factOf(_name);
    final city = _tripCity(trip);
    if (fact.kind == 1 && fact.price != null) {
      final options = ItineraryMockData.bedOptions(city);
      final idx = options.indexWhere((o) => o.name == _name);
      if (idx >= 0) {
        final old = trip.stayIndex;
        trip.stayIndex = idx;
        app?.refresh();
        _refresh();
        _toast(
          L10n.rd06BedChanged(city),
          onUndo: () {
            trip.stayIndex = old;
            app?.refresh();
            _refresh();
          },
        );
        return;
      }
    }
    final status = _tripStatus(trip);
    if (status == L10n.rd06TripBed) {
      _toast(status);
      return;
    }
    if (status.startsWith(L10n.rd06InDay(0).split('0').first)) {
      _toast(status);
      return;
    }
    if (!trip.ideas.contains(_name)) {
      trip.ideas.add(_name);
      app?.refresh();
      _toast(
        L10n.rd06AddedTo(city),
        onUndo: () {
          trip.ideas.remove(_name);
          app?.refresh();
          _refresh();
        },
      );
    } else {
      _toast(L10n.rd06AddedTo(city));
    }
    _refresh();
  }

  Future<void> _openRateSheet(int initial) async {
    final existing = Rd06Data.ratings[_name];
    final result = await showAppSheet<Rd06MyRating>(
      context: context,
      child: Rd06RateSheet(
        name: _name,
        initialValue: initial > 0 ? initial : (existing?.value ?? 0),
        initialText: existing?.text ?? '',
        hasExisting: existing != null,
      ),
    );
    if (!mounted || result == null) return;
    if (result.value == 0) {
      final old = Rd06Data.ratings.remove(_name);
      _refresh();
      _toast(
        L10n.rd06RatingDeletedToast,
        onUndo: () {
          if (old != null) Rd06Data.ratings[_name] = old;
          _refresh();
        },
      );
      return;
    }
    final had = Rd06Data.ratings.containsKey(_name);
    Rd06Data.ratings[_name] = result;
    _refresh();
    _toast(had ? L10n.rd06RatingSavedToast : L10n.rd06RatedToast);
  }

  Future<void> _openPublicTrips() async {
    final trips = Rd06Data.publicTripsOf(_name);
    await showAppSheet<void>(
      context: context,
      child: Rd06PublicTripsSheet(
        trips: trips,
        onOpen: (id, isMine) {
          if (isMine) return;
          unawaited(
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => Rd10SharedTripScreen(tripId: id, onChanged: _refresh),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openGone() async {
    final result = await showAppSheet<int>(
      context: context,
      child: Rd06GoneSheet(name: _name),
    );
    if (!mounted || result == null) return;
    Rd06Data.reported[_name] = L10n.rd06GoneReasons[result].toLowerCase();
    final entry = Rd42Store.addFix(
      name: _name,
      what: L10n.rd42GoneWhat(L10n.rd06GoneReasons[result]),
      bad: true,
    );
    Rd42Store.tab = 1;
    _refresh();
    _toast(
      L10n.rd06ReportToast,
      onUndo: () {
        Rd06Data.reported.remove(_name);
        Rd42Store.fixes.remove(entry);
        _refresh();
      },
    );
  }

  Future<void> _openFix() async {
    final result = await showAppSheet<(int, String)>(
      context: context,
      child: Rd06FixSheet(name: _name),
    );
    if (!mounted || result == null) return;
    Rd42Store.addFix(
      name: _name,
      what: L10n.rd42FixWhat(L10n.rd06FixFields[result.$1]),
      txt: result.$2,
    );
    Rd42Store.tab = 1;
    _toast(L10n.rd06EditSentToast);
  }

  Future<void> _openMenu() async {
    final result = await showAppSheet<String>(
      context: context,
      child: Rd06MenuSheet(reported: Rd06Data.reported.containsKey(_name)),
    );
    if (!mounted || result == null) return;
    if (result == 'fix') {
      await _openFix();
    } else if (result == 'gone') {
      await _openGone();
    }
  }

  void _openCheckin() {
    final geo = Rd06Data.geo[Rd06Data.cleanName(_name)];
    final place = Rd50Data.placeNamed(_name) ??
        Rd50Place(
          name: _name,
          address: Rd06Data.addressOf(_name, city: widget.city),
          lat: geo?.lat,
          lng: geo?.lng,
        );
    unawaited(Rd50Flow.open(context, args: Rd50Args(place: place)));
  }

  Widget _roundButton({required IconData icon, required String tooltip, required VoidCallback onPressed}) => Container(
        decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.card),
        child: IconButton(
          onPressed: onPressed,
          tooltip: tooltip,
          icon: Icon(icon, color: AppColors.textPrimary),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final fact = Rd06Data.factOf(_name);
    final kind = fact.kind.clamp(0, Rd06Data.kinds.length - 1);
    final pics = Rd06Data.photosOf(_name);
    final trips = Rd06Data.publicTripsOf(_name);
    final posts = Rd06Data.postsOf(_name);
    final mine = Rd06Data.ratings[_name];
    final reported = Rd06Data.reported[_name];
    final closed = Rd06Data.isClosed(_name);
    final geo = Rd06Data.geo[Rd06Data.cleanName(_name)];
    final address = Rd06Data.addressOf(_name, city: widget.city);
    final city = widget.city ?? Rd06Data.cityGuess(_name);

    final priceLabel = kind == 0 ? L10n.rd06PerPerson : kind == 1 ? L10n.rd06PerNight : L10n.rd06Ticket;
    final String priceValue;
    final bool priceMuted;
    if (fact.price == null) {
      priceValue = L10n.rd06Unknown;
      priceMuted = true;
    } else if (fact.price == 0) {
      priceValue = L10n.rd06Free;
      priceMuted = false;
    } else {
      priceValue = money(fact.price!);
      priceMuted = false;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.only(bottom: 104),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpace.s5, 92, AppSpace.s5, AppSpace.s3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _name,
                              style: AppTypography.headline.copyWith(color: AppColors.textPrimary),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppSpace.s2),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.location_on_outlined, size: 18, color: AppColors.textSecondary),
                                const SizedBox(width: AppSpace.s1),
                                Expanded(
                                  child: Text(
                                    address,
                                    style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpace.s2),
                            Row(
                              children: [
                                Expanded(child: Rd06ScoreLine(name: _name)),
                                const SizedBox(width: AppSpace.s2),
                                Rd06KindChip(kind: kind),
                              ],
                            ),
                            if (trips.isNotEmpty)
                              Material(
                                color: AppColors.background,
                                child: InkWell(
                                  onTap: _openPublicTrips,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                                      child: Row(
                                        children: [
                                          Icon(Icons.route_outlined, size: 19, color: AppColors.primary),
                                          const SizedBox(width: AppSpace.s2),
                                          Expanded(
                                            child: Text(
                                              L10n.rd06InTrips(trips.length),
                                              style: AppTypography.bodyMd.copyWith(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.w600,
                                                decoration: TextDecoration.underline,
                                              ),
                                            ),
                                          ),
                                          Icon(Icons.chevron_right, size: 14, color: AppColors.primary),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (closed || reported != null)
                        Container(
                          margin: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s4),
                          padding: const EdgeInsets.all(AppSpace.s4),
                          decoration: BoxDecoration(
                            color: AppColors.warningContainer,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.warning_amber_rounded, size: 20, color: AppColors.onWarningContainer),
                              const SizedBox(width: AppSpace.s2),
                              Expanded(
                                child: Text(
                                  reported != null ? L10n.rd06Reported(reported) : L10n.rd06Closed,
                                  style: AppTypography.bodyMd.copyWith(
                                    color: AppColors.onWarningContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      Rd06Photos(name: _name, pics: pics),
                      if (pics.isNotEmpty) const SizedBox(height: AppSpace.s2),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s1, AppSpace.s5, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (kind != 1)
                              Rd06FactRow(
                                icon: Icons.schedule_outlined,
                                label: L10n.rd06Hours,
                                value: fact.open == null
                                    ? null
                                    : '${clock(fact.open!.$1)} – ${clock(fact.open!.$2)}',
                                note: L10n.rd06HoursUnknown,
                              ),
                            if (kind > 1)
                              Rd06FactRow(
                                icon: Icons.hourglass_empty,
                                label: L10n.rd06Duration,
                                value: fact.duration == null ? null : long(fact.duration!),
                                note: L10n.rd06DurationUnknown,
                              ),
                            if (kind == 0)
                              Rd06FactRow(
                                icon: Icons.restaurant_outlined,
                                label: L10n.rd06Dish,
                                value: fact.dish ?? L10n.rd06Unknown,
                                muted: fact.dish == null || fact.dish == L10n.rd06Unknown,
                              ),
                            Rd06FactRow(
                              icon: kind > 1 ? Icons.confirmation_number_outlined : Icons.payments_outlined,
                              label: priceLabel,
                              value: priceValue,
                              muted: priceMuted,
                            ),
                            if (kind == 1)
                              Rd06FactRow(
                                icon: Icons.location_on_outlined,
                                label: L10n.rd06FromCenter,
                                value: Rd06Data.nearestCenterKm(_name) ?? L10n.rd06Unknown,
                                muted: Rd06Data.nearestCenterKm(_name) == null,
                              ),
                            const SizedBox(height: AppSpace.s1),
                            Text(
                              L10n.rd06CostNote,
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        key: _mapKey,
                        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s1, AppSpace.s5, 0),
                        child: Material(
                          color: AppColors.background,
                          child: InkWell(
                            onTap: () => setState(() => _mapOpen = !_mapOpen),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 60),
                              child: Row(
                                children: [
                                  Icon(Icons.map_outlined, size: 22, color: AppColors.primary),
                                  const SizedBox(width: AppSpace.s3),
                                  Expanded(
                                    child: Text(
                                      L10n.rd06Map,
                                      style: AppTypography.subtitle.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  AnimatedRotation(
                                    turns: _mapOpen ? 0.5 : 0,
                                    duration: AppMotion.fast,
                                    child: Icon(Icons.expand_more, size: 18, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_mapOpen)
                        geo == null
                            ? Padding(
                                padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
                                child: Text(
                                  L10n.rd06MapUnknown,
                                  style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                                ),
                              )
                            : Rd06MiniMap(
                                name: _name,
                                city: city,
                                onDirections: () => _toast(L10n.rd06DirectionsPending),
                              ),
                      if (ItineraryMockData.ratingOf(_name) != null)
                        Container(
                          margin: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, 0),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            boxShadow: AppShadows.card,
                          ),
                          child: Material(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              onTap: () => _toast(L10n.rd06ProviderPending),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              L10n.rd06ProviderTitle,
                                              style: AppTypography.bodyMd.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                                            ),
                                            const SizedBox(height: AppSpace.s1),
                                            Text(
                                              L10n.rd06ProviderSub,
                                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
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
                        ),
                      Container(
                        margin: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, 0),
                        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, AppSpace.s3),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          boxShadow: AppShadows.card,
                        ),
                        child: mine == null
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    L10n.rd06NotVisited,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: AppSpace.s2),
                                  Rd06StarPicker(value: 0, onSelect: _openRateSheet),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Rd09Style.avatar(Rd09Data.me, isMe: true),
                                      const SizedBox(width: AppSpace.s3),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              L10n.rd06MyRating,
                                              style: AppTypography.body.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                                            ),
                                            const SizedBox(height: AppSpace.s1),
                                            Rd06StarRow(value: mine.value),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: L10n.rd06EditRating,
                                        onPressed: () => _openRateSheet(mine.value),
                                        icon: Icon(Icons.edit_outlined, color: AppColors.primary),
                                      ),
                                    ],
                                  ),
                                  if (mine.text.isNotEmpty) ...[
                                    const SizedBox(height: AppSpace.s2),
                                    Text(
                                      mine.text,
                                      style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                                    ),
                                  ],
                                ],
                              ),
                      ),
                      Padding(
                        key: _checkinKey,
                        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s5, AppSpace.s5, AppSpace.s1),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                L10n.rd06CheckinHere,
                                style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: AppSpace.s3),
                            OutlinedButton.icon(
                              onPressed: _openCheckin,
                              icon: Icon(Icons.camera_alt_outlined, size: 20, color: AppColors.primary),
                              label: Text(L10n.rd06Checkin),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(AppSize.touchMin, AppSize.touchMin),
                                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                                side: BorderSide(color: AppColors.primary, width: 2),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                                foregroundColor: AppColors.primary,
                                textStyle: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (posts.isEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s2),
                          child: Text(
                            L10n.rd06NoCheckin,
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                          ),
                        )
                      else
                        for (final post in posts) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s2),
                            child: Wrap(
                              spacing: AppSpace.s4,
                              runSpacing: AppSpace.s1,
                              children: [
                                for (var i = 0; i < Rd09Data.marks.length && i < post.scores.values.length; i++)
                                  if (post.scores.values[i] > 0)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          Rd09Data.marks[i],
                                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                        ),
                                        const SizedBox(width: AppSpace.s1),
                                        Icon(Icons.star, size: 15, color: AppColors.warning),
                                        const SizedBox(width: AppSpace.s1),
                                        Text(
                                          '${post.scores.values[i]}',
                                          style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                                        ),
                                      ],
                                    ),
                              ],
                            ),
                          ),
                          Rd09PostCard(
                            post: post,
                            commentCount: Rd09Data.commentCount(post.id),
                            liked: Rd09Data.postLiked.contains(post.id),
                            saved: Rd09Data.saved.contains(post.id),
                            onOpen: () => Rd09Flow.openPost(context: context, postId: post.id, onChanged: _refresh),
                            onLike: () {
                              setState(() {
                                if (!Rd09Data.postLiked.remove(post.id)) Rd09Data.postLiked.add(post.id);
                              });
                            },
                            onComment: () => Rd09Flow.openComments(context: context, postId: post.id, onChanged: _refresh),
                            onSend: () => Rd09FlowExtra.openSend(context: context, postId: post.id),
                            onSave: () {
                              setState(() {
                                if (!Rd09Data.saved.remove(post.id)) Rd09Data.saved.add(post.id);
                              });
                            },
                            onPlace: () {},
                            onMore: () => Rd09Flow.openPostMenu(context: context, post: post, onChanged: _refresh),
                            onAuthor: () {
                              if (post.author.name != Rd09Data.me.name) {
                                Rd08Flow.open(context: context, name: post.author.name, onChanged: _refresh);
                              }
                            },
                          ),
                        ],
                      Padding(
                        key: _nearbyKey,
                        padding: EdgeInsets.zero,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Rd06NearbyRail(
                              title: L10n.rd06NearbySights,
                              items: Rd06Data.nearbyOf(_name, food: false),
                              savedOf: (n) => Rd06Data.saved.contains(n),
                              onOpen: (n) => unawaited(rd06OpenPlace(context, n)),
                              onToggleSave: _toggleSaved,
                            ),
                            Rd06NearbyRail(
                              title: L10n.rd06NearbyFood,
                              items: Rd06Data.nearbyOf(_name, food: true),
                              savedOf: (n) => Rd06Data.saved.contains(n),
                              onOpen: (n) => unawaited(rd06OpenPlace(context, n)),
                              onToggleSave: _toggleSaved,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedContainer(
              duration: AppMotion.fast,
              decoration: BoxDecoration(
                color: _past ? AppColors.background : AppColors.background.withValues(alpha: 0),
                border: _past ? Border(bottom: BorderSide(color: AppColors.border)) : null,
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s1, AppSpace.s1, AppSpace.s1),
                  child: Row(
                    children: [
                      _roundButton(
                        icon: Icons.arrow_back,
                        tooltip: L10n.rd06Back,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      Expanded(
                        child: AnimatedOpacity(
                          duration: AppMotion.fast,
                          opacity: _past ? 1 : 0,
                          child: Text(
                            _name,
                            textAlign: TextAlign.center,
                            style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      _roundButton(
                        icon: Icons.send_outlined,
                        tooltip: L10n.rd06SendToFriend,
                        onPressed: () => _toast(L10n.rd06SendPending),
                      ),
                      const SizedBox(width: AppSpace.s2),
                      _roundButton(
                        icon: Icons.navigation_outlined,
                        tooltip: L10n.rd06DirectionsLabel,
                        onPressed: () => _toast(L10n.rd06DirectionsPending),
                      ),
                      const SizedBox(width: AppSpace.s2),
                      _roundButton(
                        icon: Icons.more_horiz,
                        tooltip: L10n.rd06Options,
                        onPressed: _openMenu,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: AppSpace.s4,
            bottom: AppSpace.s5,
            child: FloatingActionButton(
              onPressed: _openSaveSheet,
              tooltip: L10n.rd06SaveOrAddLabel,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              child: const Icon(Icons.add),
            ),
          ),
        ],
      ),
    );
  }
}
