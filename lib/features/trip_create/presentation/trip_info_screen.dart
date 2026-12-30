import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/data/destination_catalog.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/models/travel_profile.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/budget_sheet.dart';
import '../../../core/widgets/place_image.dart';
import '../../../core/widgets/plan_step_banner.dart';
import '../../../core/widgets/time_wheel.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../itinerary_options/data/mock_planner.dart';
import '../../itinerary_options/presentation/options_screen.dart';
import '../../itinerary_options/presentation/planning_screen.dart';

/// Thông tin chuyến (RD-31): điểm đến theo thứ tự, ngày đi và về, ngân sách;
/// phần không bắt buộc để riêng. Dùng cho cả chuyến mới và chuyến đã có.
class TripInfoScreen extends StatefulWidget {
  const TripInfoScreen({super.key, this.existingTrip, this.initialDraft, this.onStarted});

  /// Sửa chuyến đã có: nạp lại thông tin cũ vào nháp.
  final Trip? existingTrip;

  final TripDraft? initialDraft;
  final VoidCallback? onStarted;

  @override
  State<TripInfoScreen> createState() => _TripInfoScreenState();
}

class _TripInfoScreenState extends State<TripInfoScreen> {
  late final TripDraft _draft = _fromTrip();
  late final TripDraft _was = _fromTrip();

  TripDraft _fromTrip() {
    final trip = widget.existingTrip;
    if (trip != null) return _copyOf(trip);
    return widget.initialDraft?.copy() ?? TripDraft();
  }

  static TripDraft _copyOf(Trip trip) => TripDraft(
      destinations: trip.destinations,
      start: trip.start,
      end: trip.end,
      budget: trip.budget,
      people: trip.people,
      goTime: trip.goTime,
      backTime: trip.backTime,
      likes: trip.likes,
      far: trip.far,
      near: trip.near,
    );

  static const _like = ['Ẩm thực', 'Thiên nhiên', 'Biển', 'Văn hoá – lịch sử', 'Mua sắm', 'Vui chơi giải trí', 'Chụp ảnh', 'Nghỉ dưỡng'];

  bool get _isNew => widget.existingTrip == null;

  /// Chuyến mới chưa chọn riêng thì gợi ý lấy từ hồ sơ du lịch (RD-73).
  String _fromProfile(String kind) {
    final p = AppScope.read(context).profile;
    final String text;
    if (kind == 'like') {
      final names = p.likes.map((i) => _like[i]).toList();
      text = names.isEmpty ? '' : names.take(2).join(', ') + (names.length > 2 ? ' và ${names.length - 2} mục khác' : '');
    } else {
      final names = TravelOptions.moveNames(p.far, p.near);
      text = names.isEmpty ? '' : names.take(2).join(', ') + (names.length > 2 ? ' và ${names.length - 2} mục khác' : '');
    }
    return text.isEmpty ? L10n.notChosen : L10n.fromProfile(text);
  }

  bool get _ok {
    final n = _draft.dayCount;
    final tooMany = _draft.hasDates && _draft.destinations.length > n;
    final budgetOk = widget.initialDraft != null || _draft.budget != null || widget.existingTrip != null;
    return _draft.destinations.isNotEmpty && (n > 0) && !tooMany && budgetOk;
  }

  /// Đã đổi gì so với lúc mở: nút Lưu của chuyến đã có chỉ bật khi có thay đổi
  /// (như `dirty31` của prototype).
  bool get _changed {
    final a = _draft, b = _was;
    return a.start != b.start ||
        a.end != b.end ||
        a.budget != b.budget ||
        a.people != b.people ||
        _sameSet(a.likes, b.likes) == false ||
        _sameSet(a.far, b.far) == false ||
        _sameSet(a.near, b.near) == false ||
        a.destinations.map((d) => d.name).join('|') != b.destinations.map((d) => d.name).join('|');
  }

  static bool _sameSet(Set<int> a, Set<int> b) => a.length == b.length && a.containsAll(b);

  Future<void> _openWhere() async {
    final picked = await Navigator.of(context).push<List<Destination>>(
      MaterialPageRoute(builder: (_) => WhereScreen(initial: _draft.destinations)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _draft.destinations
        ..clear()
        ..addAll(picked);
    });
  }

  Future<void> _openOrder() async {
    final ordered = await Navigator.of(context).push<List<Destination>>(
      MaterialPageRoute(builder: (_) => DestinationOrderScreen(initial: _draft.destinations)),
    );
    if (ordered == null || !mounted) return;
    setState(() {
      _draft.destinations
        ..clear()
        ..addAll(ordered);
    });
  }

  Future<void> _openDates() async {
    final range = await showModalBottomSheet<DateTimeRange>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _DateSheet(initial: _draft.hasDates ? DateTimeRange(start: _draft.start!, end: _draft.end!) : null),
    );
    if (range == null || !mounted) return;
    setState(() {
      _draft.start = range.start;
      _draft.end = range.end;
    });
  }

  Future<void> _openTime() async {
    var go = _draft.goTime;
    var back = _draft.backTime;
    final picked = await showModalBottomSheet<(int?, int?)>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          Widget row(String label, int? value, ValueChanged<int?> set) => InkWell(
                onTap: () async {
                  final t = await showTimeWheel(
                    ctx,
                    initial: value ?? 480,
                    extraActions: value == null ? const [] : const [L10n.clearTime],
                  );
                  if (t == null) return;
                  set(t < 0 ? null : t);
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                    child: Row(
                      children: [
                        Expanded(child: Text(label, style: AppTypography.body)),
                        Text(value == null ? L10n.notChosen : clock(value), style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
                        if (value != null)
                          IconButton(
                            tooltip: L10n.delete,
                            onPressed: () => set(null),
                            icon: const Icon(Icons.close),
                          )
                        else
                          const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              );
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(L10n.goBackTime, style: AppTypography.titleMd)),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                  ],
                ),
                row(L10n.goTimeShort, go, (v) => setSheet(() => go = v)),
                row(L10n.backTimeShort, back, (v) => setSheet(() => back = v)),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                    child: AppButton(label: L10n.done, block: true, onPressed: () => Navigator.pop(ctx, (go, back))),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _draft.goTime = picked.$1;
      _draft.backTime = picked.$2;
    });
  }

  Future<void> _openBudget() async {
    final value = await showBudgetSheet(context, initial: _draft.budget);
    if (value == null || !mounted) return;
    setState(() => _draft.budget = value);
  }

  Future<void> _openPeople() async {
    final value = await _askPeople();
    if (value == null || !mounted) return;
    setState(() => _draft.people = value);
  }

  Future<int?> _askPeople() {
    var n = _draft.people ?? 2;
    return showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.85),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(L10n.people, style: AppTypography.titleMd)),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                  ],
                ),
                Flexible(
                  child: SingleChildScrollView(
                    child: Row(
                      children: [
                        const Expanded(child: Text('Số người')),
                        IconButton(
                          onPressed: n < 2 ? null : () => setSheet(() => n--),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('$n', style: AppTypography.titleLg),
                        IconButton(
                          onPressed: n > 19 ? null : () => setSheet(() => n++),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                    child: AppButton(label: L10n.done, block: true, onPressed: () => Navigator.pop(ctx, n)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openChips({required String title, required List<String> values, required Set<int> set, void Function(Set<int> picked)? onDone}) async {
    final result = await showModalBottomSheet<Set<int>>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) {
        final local = Set<int>.of(set);
        return StatefulBuilder(
          builder: (ctx, setSheet) => ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.85),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(title, style: AppTypography.titleMd)),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                    ],
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < values.length; i++)
                            AppChip(
                              label: values[i],
                              selected: local.contains(i),
                              onPressed: () => setSheet(() => local.contains(i) ? local.remove(i) : local.add(i)),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                      child: AppButton(label: L10n.done, block: true, onPressed: () => Navigator.pop(ctx, local)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (result == null || !mounted) return;
    setState(() {
      if (onDone != null) {
        onDone(result);
      } else {
        set
          ..clear()
          ..addAll(result);
      }
    });
  }

  Future<void> _openMove() async {
    final d = _draft;
    final picked = await showModalBottomSheet<(Set<int>, Set<int>)>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) {
        final far = Set<int>.of(d.far);
        final near = Set<int>.of(d.near);
        return StatefulBuilder(
          builder: (ctx, setSheet) => ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.85),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(L10n.transport, style: AppTypography.titleMd)),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                    ],
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _MoveGroup(
                            title: TravelOptions.moveFarTitle,
                            values: TravelOptions.moveFar,
                            picked: far,
                            onToggle: (i) => setSheet(() => far.contains(i) ? far.remove(i) : far.add(i)),
                          ),
                          _MoveGroup(
                            title: TravelOptions.moveNearTitle,
                            values: TravelOptions.moveNear,
                            picked: near,
                            onToggle: (i) => setSheet(() => near.contains(i) ? near.remove(i) : near.add(i)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                      child: AppButton(
                        label: L10n.done,
                        block: true,
                        onPressed: () => Navigator.pop(ctx, (Set.of(far), Set.of(near))),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (picked == null || !mounted) return;
    setState(() {
      _draft.far
        ..clear()
        ..addAll(picked.$1);
      _draft.near
        ..clear()
        ..addAll(picked.$2);
    });
  }

  void _startPlanning() async {
    final existing = widget.existingTrip;
    if (existing != null) {
      final state = AppScope.read(context);
      var pending = state.pendingFor(existing);
      if (pending != null && _changed) {
        final drop = await showAppDialog(
          context: context,
          title: L10n.dropTitle,
          message: L10n.dropBody,
          cancel: L10n.keepNoSave,
          confirm: L10n.saveAndDrop,
          destructive: true,
        );
        if (!mounted || drop != true) return;
        state.dropPending();
        pending = null;
      }
      if (!mounted) return;
      final job = pending;
      if (job != null) {
        if (job.done) {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => OptionsScreen(job: job)));
        } else {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanningScreen(draft: job.draft, existingJob: job)));
        }
        return;
      }
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItineraryScreen(trip: existing)));
      return;
    }
    final state = AppScope.read(context);
    final running = state.running;
    if (running != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(L10n.planningOtherTrip)));
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanningScreen(draft: running.draft, existingJob: running)));
      return;
    }
    widget.onStarted?.call();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => PlanningScreen(draft: _draft.copy()),
    ));
  }

  void _saveOnly() async {
    if (_hasPending) {
      final drop = await showAppDialog(
        context: context,
        title: L10n.dropTitle,
        message: L10n.dropBody,
        cancel: L10n.keepNoSave,
        confirm: L10n.saveAndDrop,
        destructive: true,
      );
      if (!mounted || drop != true) return;
      AppScope.read(context).dropPending();
    }
    if (!mounted) return;
    final existing = widget.existingTrip;
    if (existing != null) {
      AppScope.read(context).updateTrip(existing, _draft.copy());
      Navigator.of(context).pop();
      return;
    }
    AppScope.read(context).addTrip(_draft.copy());
    Navigator.of(context).pop();
  }

  bool get _mismatch {
    final trip = widget.existingTrip;
    if (trip == null || !trip.hasPlan) return false;
    final sameDates = trip.start == _draft.start && trip.end == _draft.end;
    final samePlaces = trip.destinations.map((x) => x.name).join('|') == _draft.destinations.map((x) => x.name).join('|');
    return !sameDates || !samePlaces;
  }

  bool get _hasPending {
    final trip = widget.existingTrip;
    if (trip == null) return false;
    final state = AppScope.read(context);
    return state.running?.trip.id == trip.id || state.results?.trip.id == trip.id;
  }

  Future<bool> _confirmLeave() async {
    if (!_changed) return true;
    final leave = await showAppDialog(
      context: context,
      title: L10n.leaveTitle,
      cancel: L10n.stay,
      confirm: L10n.leave,
    );
    return leave == true;
  }

  void _back() async {
    if (await _confirmLeave() && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final d = _draft;
    final n = d.dayCount;
    final tooMany = d.hasDates && d.destinations.length > n;
    final ride = MockPlanner.totalRide(d.destinations);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(_isNew ? L10n.infoNewTrip : L10n.infoTripInfo),
          leading: IconButton(onPressed: _back, icon: const Icon(Icons.arrow_back)),
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 120),
          children: [
            if (_isNew)
              const PlanStepBanner(step: 1, title: L10n.stepCheckInfo),
            if (_isNew && widget.initialDraft != null && d.destinations.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: AppBanner(tone: AppBannerTone.warning, text: L10n.addDestinationForPlan),
              ),
            if (_isNew && !d.hasDates)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  L10n.tentativeStart(dayMonthYear(TripDraft.defaultStartDate())),
                  style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                ),
              ),
            _DestinationRail(destinations: d.destinations, onTap: _openWhere),
            if (tooMany)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: AppBanner(
                  tone: AppBannerTone.warning,
                  text: '${L10n.tooManyDestinations} ($n ngày).',
                ),
              ),
            if (_mismatch)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: AppBanner(
                  tone: AppBannerTone.warning,
                  text: L10n.tripPlanMismatch,
                ),
              ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  if (d.destinations.length > 1)
                    _InfoRow(
                      icon: Icons.route,
                      title: L10n.destinationOrder,
                      value: '${L10n.travelTime} ${MockPlanner.rideText(ride)}',
                      onTap: _openOrder,
                    ),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    title: L10n.dates,
                    value: d.hasDates ? dateRange(d.start!, d.end!) : '',
                    trailing: d.hasDates ? '$n ngày' : null,
                    placeholder: L10n.chooseDates,
                    onTap: _openDates,
                  ),
                  _InfoRow(
                    icon: Icons.payments_outlined,
                    title: L10n.budgetWholeTrip,
                    value: d.budget == null ? '' : money(d.budget!),
                    placeholder: L10n.enterAmount,
                    onTap: _openBudget,
                    last: true,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Text(L10n.optional, style: AppTypography.titleSm.copyWith(color: AppColors.textSecondary)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _InfoRow(
                    icon: Icons.group_outlined,
                    title: L10n.people,
                    value: d.people == null ? '' : '${d.people} người',
                    placeholder: L10n.notChosen,
                    onTap: _openPeople,
                  ),
                  _InfoRow(
                    icon: Icons.schedule,
                    title: L10n.goBackTime,
                    value: [
                      if (d.goTime != null) '${L10n.goTimeShort} ${clock(d.goTime!)}',
                      if (d.backTime != null) '${L10n.backTimeShort} ${clock(d.backTime!)}',
                    ].join(', '),
                    placeholder: L10n.notChosen,
                    onTap: _openTime,
                  ),
                  _InfoRow(
                    icon: Icons.favorite_border,
                    title: L10n.interests,
                    value: d.likes.isEmpty ? '' : d.likes.take(2).map((i) => _like[i]).join(', ') + (d.likes.length > 2 ? ' và ${d.likes.length - 2} mục khác' : ''),
                    placeholder: _isNew ? _fromProfile('like') : L10n.notChosen,
                    onTap: () => _openChips(title: 'Bạn thích gì?', values: _like, set: d.likes),
                  ),
                  _InfoRow(
                    icon: Icons.directions_bus_outlined,
                    title: L10n.transport,
                    value: TravelOptions.moveNames(d.far, d.near).take(2).join(', '),
                    placeholder: _isNew ? _fromProfile('move') : L10n.notChosen,
                    last: true,
                    onTap: _openMove,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: AppShadows.sheet,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                label: L10n.homePlan,
                icon: Icons.auto_awesome,
                block: true,
                onPressed: _ok ? _startPlanning : null,
              ),
              if (_isNew)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: AppButton(
                    label: L10n.saveForLater,
                    variant: AppButtonVariant.text,
                    block: true,
                    onPressed: _ok ? _saveOnly : null,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: AppButton(
                    label: L10n.saveChanges,
                    variant: AppButtonVariant.text,
                    block: true,
                    onPressed: _changed ? _saveOnly : null,
                  ),
                ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _DestinationRail extends StatelessWidget {
  const _DestinationRail({required this.destinations, required this.onTap});

  final List<Destination> destinations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final one = destinations.length < 2;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SizedBox(
        height: one ? 128 : 148,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (var i = 0; i < destinations.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _DestinationCard(destination: destinations[i], index: i, showIndex: !one, onTap: onTap),
              ),
            if (destinations.length < 5)
              _AddDestination(onTap: onTap, hasAny: destinations.isNotEmpty),
          ],
        ),
      ),
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({required this.destination, required this.index, required this.showIndex, required this.onTap});

  final Destination destination;
  final int index;
  final bool showIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final photo = DestinationCatalog.coverFor(destination.name);
    return Semantics(
      button: true,
      label: 'Điểm đến ${index + 1}: ${destination.name}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: SizedBox(
          width: 124,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (photo != null)
                  PlacePhoto(name: photo)
                else
                  ColoredBox(color: AppColors.surfaceVariant, child: Center(child: Icon(Icons.place_outlined, color: AppColors.primary))),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 24, 10, 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppOverlay.transparent, AppColors.textPrimary.withValues(alpha: 0.72)],
                      ),
                    ),
                    child: Text(
                      destination.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                if (showIndex)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: AppColors.onPrimary, shape: BoxShape.circle),
                      child: Text('${index + 1}', style: AppTypography.captionSm.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddDestination extends StatelessWidget {
  const _AddDestination({required this.onTap, required this.hasAny});

  final VoidCallback onTap;
  final bool hasAny;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        width: 124,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: AppColors.primary),
            const SizedBox(height: 4),
            Text(hasAny ? L10n.addDestination : L10n.chooseDestination, textAlign: TextAlign.center, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _MoveGroup extends StatelessWidget {
  const _MoveGroup({
    required this.title,
    required this.values,
    required this.picked,
    required this.onToggle,
  });

  final String title;
  final List<String> values;
  final Set<int> picked;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: AppSpace.s1),
          Wrap(
            spacing: AppSpace.s2,
            runSpacing: AppSpace.s2,
            children: [
              for (var i = 0; i < values.length; i++)
                AppChip(label: values[i], selected: picked.contains(i), onPressed: () => onToggle(i)),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.placeholder,
    this.trailing,
    this.last = false,
  });

  final IconData icon;
  final String title;
  final String value;
  final String? placeholder;
  final String? trailing;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final has = value.isNotEmpty;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          has ? value : (placeholder ?? ''),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body.copyWith(
                            fontWeight: has ? FontWeight.w600 : FontWeight.w400,
                            color: has ? AppColors.textPrimary : AppColors.textMuted,
                          ),
                        ),
                      ),
                      if (trailing != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(trailing!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

/// Chọn điểm đến (màn con của RD-31): tìm thành phố, tỉnh; chọn theo thứ tự sẽ đi.
class WhereScreen extends StatefulWidget {
  const WhereScreen({super.key, required this.initial});

  final List<Destination> initial;

  @override
  State<WhereScreen> createState() => _WhereScreenState();
}

class _WhereScreenState extends State<WhereScreen> {
  late final List<Destination> _picked = List.of(widget.initial);
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = DestinationCatalog.search(_query);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text(L10n.whereTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              maxLength: 60,
              decoration: InputDecoration(
                counterText: '',
                hintText: L10n.whereHint,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),
          if (_picked.isNotEmpty)
            SizedBox(
              height: 56,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _picked.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final d = _picked[i];
                  return AppChip(
                    label: d.name,
                    selected: true,
                    leading: Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: Text('${i + 1}', style: AppTypography.micro.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w700)),
                    ),
                    onPressed: () => setState(() => _picked.remove(d)),
                  );
                },
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(L10n.whereRule, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              ),
            ),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off, size: 48, color: AppColors.textSecondary),
                        const SizedBox(height: 12),
                        Text(L10n.noPlace, style: AppTypography.titleMd),
                        const SizedBox(height: 4),
                        Text(L10n.noPlaceHint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const Divider(indent: 72, endIndent: 16),
                    itemBuilder: (_, i) {
                      final d = results[i];
                      final at = _picked.indexOf(d);
                      return ListTile(
                        onTap: () {
                          setState(() {
                            if (at >= 0) {
                              _picked.remove(d);
                            } else if (_picked.length < 5) {
                              _picked.add(d);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.maxDestinations)));
                            }
                          });
                        },
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(12)),
                          child: Icon(Icons.place_outlined, color: AppColors.primary),
                        ),
                        title: Text(d.name, style: AppTypography.titleMd),
                        subtitle: Text(d.province == d.name ? 'Việt Nam' : d.province, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                        trailing: at < 0
                            ? null
                            : Container(
                                width: 24,
                                height: 24,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                child: Text('${at + 1}', style: AppTypography.captionSm.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w700)),
                              ),
                        selected: at >= 0,
                        selectedTileColor: AppColors.surfaceVariant.withValues(alpha: 0.4),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: AppButton(
            label: _picked.length > 1 ? 'Chọn ${_picked.length} nơi' : L10n.done,
            block: true,
            onPressed: _picked.isEmpty ? null : () => Navigator.pop(context, _picked),
          ),
        ),
      ),
    );
  }
}

/// Thứ tự điểm đến: so thứ tự đang có với đề xuất, người dùng chọn hoặc tự xếp.
class DestinationOrderScreen extends StatefulWidget {
  const DestinationOrderScreen({super.key, required this.initial});

  final List<Destination> initial;

  @override
  State<DestinationOrderScreen> createState() => _DestinationOrderScreenState();
}

class _DestinationOrderScreenState extends State<DestinationOrderScreen> {
  late final List<Destination> _list = List.of(widget.initial);
  bool _ai = false;

  /// So hai thứ tự theo từng điểm đến (Destination bằng nhau khi trùng tên).
  static bool _sameOrder(List<Destination> a, List<Destination> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final best = MockPlanner.bestOrder(_list);
    final canSuggest = MockPlanner.totalRide(_list) != null;
    final show = _ai && canSuggest ? best : _list;
    final same = _sameOrder(best, _list);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text(L10n.orderTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.md)),
              child: Row(
                children: [
                  _seg(L10n.orderCurrent, MockPlanner.rideText(MockPlanner.totalRide(_list)), 0),
                  _seg(L10n.orderAi, canSuggest ? MockPlanner.rideText(MockPlanner.totalRide(best)) : L10n.notDetermined, 1),
                ],
              ),
            ),
          ),
          Expanded(
            child: _ai && !canSuggest
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.route, size: 48, color: AppColors.textSecondary),
                          const SizedBox(height: 12),
                          Text(L10n.orderNoData, style: AppTypography.titleMd),
                          const SizedBox(height: 4),
                          Text(L10n.orderNoDataHint, textAlign: TextAlign.center, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      if (_ai && same)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, size: 18, color: AppColors.success),
                              const SizedBox(width: 6),
                              Expanded(child: Text(L10n.orderSame, style: AppTypography.bodySm)),
                            ],
                          ),
                        ),
                      for (var i = 0; i < show.length; i++) ...[
                        if (i > 0)
                          Padding(
                            padding: const EdgeInsets.only(left: 44),
                            child: Row(
                              children: [
                                Icon(Icons.arrow_downward, size: 16, color: AppColors.textSecondary),
                                const SizedBox(width: 6),
                                Text(
                                  MockPlanner.rideText(MockPlanner.ride(show[i - 1], show[i])),
                                  style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.md)),
                          child: Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle),
                                child: Text('${i + 1}', style: AppTypography.captionSm.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(show[i].name, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600))),
                              if (!_ai) ...[
                                IconButton(
                                  onPressed: i == 0 ? null : () => setState(() {
                                    final x = _list.removeAt(i);
                                    _list.insert(i - 1, x);
                                  }),
                                  icon: const Icon(Icons.keyboard_arrow_up),
                                  tooltip: 'Đưa ${show[i].name} lên',
                                ),
                                IconButton(
                                  onPressed: i == _list.length - 1 ? null : () => setState(() {
                                    final x = _list.removeAt(i);
                                    _list.insert(i + 1, x);
                                  }),
                                  icon: const Icon(Icons.keyboard_arrow_down),
                                  tooltip: 'Đưa ${show[i].name} xuống',
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(L10n.orderEstimate, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                      ),
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: AppButton(
            label: L10n.orderUse,
            block: true,
            onPressed: _sameOrder(show, widget.initial) ? null : () => Navigator.pop(context, show),
          ),
        ),
      ),
    );
  }

  Widget _seg(String label, String sub, int i) {
    final on = (_ai ? 1 : 0) == i;
    return Expanded(
      child: Material(
        color: on ? AppColors.surface : AppOverlay.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => setState(() => _ai = i == 1),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                Text(label, style: AppTypography.captionSm.copyWith(fontWeight: on ? FontWeight.w700 : FontWeight.w500, color: on ? AppColors.primary : AppColors.textSecondary)),
                Text(sub, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


class _DateSheet extends StatefulWidget {
  const _DateSheet({this.initial});

  final DateTimeRange? initial;

  @override
  State<_DateSheet> createState() => _DateSheetState();
}

class _DateSheetState extends State<_DateSheet> {
  late DateTime _month;
  DateTime? _start;
  DateTime? _end;
  bool _bad = false;

  @override
  void initState() {
    super.initState();
    _start = widget.initial?.start;
    _end = widget.initial?.end;
    final x = _start ?? _today;
    _month = DateTime(x.year, x.month);
  }

  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  int get _days => _start != null && _end != null ? _end!.difference(_start!).inDays + 1 : 0;

  void _tap(DateTime t) {
    setState(() {
      _bad = false;
      if (_start == null || _end != null || t.isBefore(_start!)) {
        _start = t;
        _end = null;
      } else if (t.difference(_start!).inDays > 13) {
        _bad = true;
      } else {
        _end = t;
      }
    });
  }

  void _shiftMonth(int by) {
    setState(() => _month = DateTime(_month.year, _month.month + by));
  }

  @override
  Widget build(BuildContext context) {
    final today = _today;
    final lead = _month.weekday % 7;
    final last = DateTime(_month.year, _month.month + 1, 0).day;
    final canBack = _month.isAfter(DateTime(today.year, today.month));
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(L10n.dates, style: AppTypography.titleMd),
                      Text(
                        _start != null && _end == null ? L10n.datePickEnd : L10n.datePickHint,
                        style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(onPressed: canBack ? () => _shiftMonth(-1) : null, icon: const Icon(Icons.chevron_left)),
                        Expanded(
                          child: Text(
                            'Tháng ${_month.month}, ${_month.year}',
                            textAlign: TextAlign.center,
                            style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(onPressed: () => _shiftMonth(1), icon: const Icon(Icons.chevron_right)),
                      ],
                    ),
                    GridView.count(
                      crossAxisCount: 7,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.2,
                      children: [
                        for (final w in const ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'])
                          Center(child: Text(w, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary))),
                        for (var i = 0; i < lead + last; i++)
                          if (i < lead)
                            const SizedBox()
                          else
                            _dayCell(DateTime(_month.year, _month.month, i - lead + 1), today),
                      ],
                    ),
                    if (_bad)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.s2),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.warning),
                            const SizedBox(width: 6),
                            Expanded(child: Text(L10n.max14Days, style: AppTypography.captionSm.copyWith(color: AppColors.warning))),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                child: AppButton(
                  label: _days > 0 ? L10n.dateChooseDays(_days) : L10n.chooseDates,
                  block: true,
                  onPressed: _days > 0 ? () => Navigator.pop(context, DateTimeRange(start: _start!, end: _end ?? _start!)) : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dayCell(DateTime t, DateTime today) {
    final past = t.isBefore(today);
    final isEnd = t == _start || t == _end;
    final inside = _start != null && _end != null && t.isAfter(_start!) && t.isBefore(_end!);
    final color = isEnd ? AppColors.onPrimary : inside ? AppColors.primary : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Semantics(
        label: 'Ngày ${t.day} tháng ${t.month} năm ${t.year}',
        button: true,
        enabled: !past,
        child: Material(
          color: isEnd ? AppColors.primary : inside ? AppColors.surfaceVariant : AppOverlay.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            onTap: past ? null : () => _tap(t),
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Center(
              child: Text(
                '${t.day}',
                style: AppTypography.bodySm.copyWith(color: past ? AppColors.textMuted : color, fontWeight: isEnd ? FontWeight.w700 : FontWeight.w500),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
