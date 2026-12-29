import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../data/rd10_data.dart';
import 'rd02_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../app/app_state.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../itinerary/presentation/rd19/rd19_data.dart';
import '../../../itinerary/presentation/rd19/rd19_tour_detail.dart';
import '../../../trip_create/presentation/home_screen.dart';
import '../../data/rd02_data.dart';
import '../../data/rd04_data.dart';
import '../../data/rd08_data.dart';
import '../rd04/rd04_event_screen.dart';
import '../rd04/rd04_find_screen.dart';
import '../rd09_comments_sheet.dart';
import '../rd10_shared_trip_screen.dart';
import 'rd02_city_sheet.dart';
import 'rd02_map_view.dart';
import 'rd02_sheet.dart';

class Rd02MapScreen extends StatefulWidget {
  const Rd02MapScreen({super.key, this.state});

  final Rd02State? state;

  @override
  State<Rd02MapScreen> createState() => _Rd02MapScreenState();
}

class _Rd02MapScreenState extends State<Rd02MapScreen> {
  late final Rd02State _state = widget.state ?? Rd02State();
  final _tabs = ScrollController();
  final _tabKeys = List.generate(7, (_) => GlobalKey());
  final Rd04State _eventState = Rd04State();

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String get _fitKey => '${_state.city}:${_state.layer}:${Rd08Data.isFollowing('Thu Hà')}';

  void _centerTab(int index) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = _tabKeys[index].currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: 0.5,
        duration: AppMotion.base,
        curve: AppMotion.easeStandard,
      );
    });
  }

  Future<void> _openCitySheet() async {
    final previous = _state.city;
    final selected = await showRd02CitySheet(context, _state);
    if (!mounted || selected == null) return;
    final city = selected == Rd02Data.nearSignal ? Rd02Data.nearCity : selected;
    if (city == previous && selected != Rd02Data.nearSignal) return;
    if (selected == Rd02Data.nearSignal) {
      _state.allowLocation();
      _state.setMoved(false);
      _mapKey.currentState?.centerOn(Offset(980, Rd02Data.baseOf(city).yAxis));
    }
    _state.chooseCity(city, previous);
    _refresh();
  }

  Future<void> _requestLocation() async {
    if (_state.location == true) {
      _state.setMoved(false);
      _mapKey.currentState?.centerOn(Offset(980, Rd02Data.baseOf(_state.city).yAxis));
      _refresh();
      return;
    }
    final ok = await showRd02LocationDialog(context, _state);
    if (!mounted) return;
    if (ok == true) {
      _state.allowLocation();
      _state.setMoved(false);
      _mapKey.currentState?.centerOn(Offset(980, Rd02Data.baseOf(_state.city).yAxis));
      _refresh();
    } else {
      _state.denyLocation();
      _toast(L10n.rd02LocationDeniedToast);
    }
  }

  final _mapKey = GlobalKey<Rd02MapViewState>();

  void _openPin(Rd02Pin pin) {
    switch (pin.action) {
      case 'place':
        final spot = [
          ...Rd02Data.spots(_state.city, eat: false),
          ...Rd02Data.spots(_state.city, eat: true),
        ].where((x) => x.name == pin.name).firstOrNull;
        if (spot != null) _openPlace(spot);
      case 'event':
        final idx = int.tryParse(pin.actionValue ?? '');
        if (idx != null && idx < Rd04Data.events.length) {
          _openEvent(Rd04Data.events[idx]);
        }
      case 'tour':
        final tour = Rd02Data.toursOf(_state.city).where((x) => x.name == pin.actionValue).firstOrNull;
        if (tour != null) _openTour(tour);
      case 'trip':
        final card = Rd02Data.tripsOf(_state.city).where((x) => x.id == pin.actionValue).firstOrNull;
        if (card != null) _openTrip(card);
      case 'post':
        if (pin.actionValue != null) _openPost(pin.actionValue!);
    }
  }

  void _save(String name) {
    final was = _state.toggleSaved(name);
    _refresh();
    _toast(was ? L10n.rd02SavedToast(name) : L10n.rd02UnsavedToast);
  }

  Future<void> _openPlace(Rd02Spot spot) async {
    final match = Rd04Data.places
        .where((p) => p.name == spot.name || p.address == spot.address)
        .firstOrNull;
    final state = Rd04State(query: spot.name);
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd04FindScreen(state: state),
      ),
    );
    if (match != null && state.savedEvents.contains(spot.name) && !_state.saved.contains(spot.name)) {
      _state.toggleSaved(spot.name);
    }
  }

  Future<void> _openEvent(Rd04Event event) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd04EventScreen(event: event, state: _eventState, onChanged: _refresh),
      ),
    );
    _refresh();
  }

  Future<void> _openTour(Rd02Tour tour) async {
    final known = Rd19Data.tour(tour.name);
    if (known == null) {
      _toast(L10n.rd02NoTripReady);
      return;
    }
    await showRd19TourSheet(context, tour: known, city: _state.city, dayIndex: null);
    _refresh();
  }

  Future<void> _openTrip(Rd02TripCard card) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd10SharedTripScreen(tripId: card.id, onChanged: _refresh),
      ),
    );
    _refresh();
  }

  Future<void> _openPost(String postId) async {
    await Rd09Flow.openPost(context: context, postId: postId, onChanged: _refresh);
    _refresh();
  }

  Future<void> _openFind() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const Rd04FindScreen()),
    );
    _refresh();
  }

  void _openAiPlan() {
    final city = _state.city;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => HomeScreen(aiPrompt: '$city, ')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pins = Rd02Data.pinsOf(_state);
    final collapsed = Rd02Data.collapsedHeight;
    final expanded = Rd02Data.expandedHeight;
    final sheetHeight = _state.expanded ? expanded : collapsed;
    final app = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
    final trip = app?.ongoingTrip;

    return Scaffold(
      body: SafeArea(
        top: true,
        bottom: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: 0,
              left: 0,
            right: 0,
            bottom: 0,
            child: Rd02MapView(
              key: _mapKey,
              state: _state,
              pins: pins,
              fitKey: _fitKey,
              onPinTap: _openPin,
              onMoved: (v) {
                if (v != _state.moved) {
                  _state.setMoved(v);
                  _refresh();
                }
              },
            ),
          ),
          Positioned(
            top: AppSpace.s3,
            left: AppSpace.s3,
            right: AppSpace.s3,
            child: Row(
              children: [
                SizedBox(
                  width: AppSize.touchMin,
                  height: AppSize.touchMin,
                  child: AppIconButton(
                    icon: Icons.arrow_back,
                    label: L10n.back,
                    filled: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: Container(
                    height: AppSize.touchMin,
                    decoration: Rd02Widgets.surface(AppRadius.pill),
                    child: Material(
                      color: AppOverlay.transparent,
                      child: InkWell(
                        onTap: _openCitySheet,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _state.city,
                                  style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Icon(Icons.keyboard_arrow_down, color: AppColors.textPrimary),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                Container(
                  height: AppSize.touchMin,
                  decoration: Rd02Widgets.surface(AppRadius.pill),
                  child: Material(
                    color: AppOverlay.transparent,
                    child: InkWell(
                      onTap: _openFind,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                            const SizedBox(width: AppSpace.s2),
                            Text(
                              L10n.rd02SearchHint,
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: AppSpace.s3 + AppSize.touchMin + AppSpace.s2,
            left: 0,
            right: 0,
            height: AppSize.touchMin + AppSpace.s3,
            child: ListView.separated(
              controller: _tabs,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s1, AppSpace.s3, AppSpace.s2),
              itemCount: Rd02Data.layers.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
              itemBuilder: (_, i) {
                final layer = Rd02Data.layers[i];
                final selected = _state.layer == i;
                return Rd02Widgets.chip(
                  key: _tabKeys[i],
                  icon: layer.icon,
                  label: layer.label,
                  selected: selected,
                  onTap: () {
                    if (_state.layer != i) {
                      _state.selectLayer(i);
                      _state.setMoved(false);
                      _refresh();
                      _centerTab(i);
                    }
                  },
                );
              },
            ),
          ),
          if (_state.moved)
            Positioned(
              top: AppSpace.s3 + AppSize.touchMin * 2 + AppSpace.s5,
              left: 0,
              right: 0,
              child: Center(
                child: Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  elevation: AppElevation.card,
                  child: InkWell(
                    onTap: () {
                      _state.setMoved(false);
                      _refresh();
                      _toast(L10n.rd02AreaToast);
                    },
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.s5,
                        vertical: AppSpace.s3,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search, size: 18, color: AppColors.primary),
                          const SizedBox(width: AppSpace.s2),
                          Text(
                            L10n.rd02AreaSearch,
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (!_state.expanded)
            Positioned(
              right: AppSpace.s3,
              bottom: collapsed + AppSpace.s3,
              child: Semantics(
                button: true,
                label: L10n.rd02LocationLabel,
                child: Material(
                  color: AppColors.surface,
                  shape: const CircleBorder(),
                  elevation: AppElevation.card,
                  child: InkWell(
                    onTap: _requestLocation,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: AppSize.touchMin,
                      height: AppSize.touchMin,
                      child: Center(
                        child: Icon(Icons.my_location, color: AppColors.primary),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: sheetHeight,
            child: AnimatedContainer(
              duration: AppMotion.base,
              curve: AppMotion.easeStandard,
              height: sheetHeight,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
                boxShadow: AppShadows.sheet,
              ),
              child: Column(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      _state.toggleExpanded();
                      _refresh();
                    },
                    onVerticalDragEnd: (details) {
                      final v = details.primaryVelocity ?? 0;
                      if (v.abs() < 120) return;
                      final shouldExpand = v < 0;
                      if (shouldExpand != _state.expanded) {
                        _state.toggleExpanded();
                        _refresh();
                      }
                    },
                    child: Semantics(
                      button: true,
                      label: _state.expanded ? L10n.rd02Collapse : L10n.rd02Expand,
                      child: SizedBox(
                        height: 28,
                        child: Center(
                          child: Container(
                            width: 36,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.border.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: AppSpace.s6),
                      child: Rd02Sheet(
                        state: _state,
                        ongoingTrip: trip,
                        onAiPlan: _openAiPlan,
                        onOngoingTrip: () {
                          if (trip == null) return;
                          final shared = Rd10Data.list.values
                              .where((x) => x.title == trip.title)
                              .firstOrNull;
                          if (shared != null) {
                            final card = Rd02Data.tripsOf(_state.city)
                                .where((x) => x.id == shared.id)
                                .firstOrNull;
                            _openTrip(card ?? Rd02TripCard(trip: shared));
                          }
                        },
                        onFindFriends: _openFind,
                        onPost: _openPost,
                        onEvent: _openEvent,
                        onPlace: _openPlace,
                        onTour: _openTour,
                        onTrip: _openTrip,
                        onSave: _save,
                        onFilter: (i) {
                          _state.setFilter(i);
                          _refresh();
                        },
                        onLayer: (i) {
                          _state.selectLayer(i);
                          _state.setMoved(false);
                          _refresh();
                          _centerTab(i);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
