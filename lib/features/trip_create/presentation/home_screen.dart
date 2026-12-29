import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/app_state.dart';
import '../../../app/shell/app_bottom_nav.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/place_image.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/budget_sheet.dart';
import '../../assistant/presentation/assistant_screen.dart';
import '../../community/presentation/rd03_list_screen.dart';
import '../../community/presentation/rd60/rd60_explore_screen.dart';
import '../../community/data/rd10_data.dart';
import '../../community/presentation/rd10_shared_trip_screen.dart';
import '../../community/presentation/rd10_use_flow.dart';
import '../../community/presentation/rd50/rd50_flow.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../itinerary_options/presentation/options_screen.dart';
import '../../itinerary_options/presentation/pending_options_card.dart';
import '../../itinerary_options/presentation/planning_screen.dart';
import '../../itinerary_options/presentation/redo_sheet.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../profile/presentation/me_screen.dart';
import '../../profile/presentation/widgets/me_avatar.dart';
import '../../trips/presentation/rd13_log_tab.dart';
import '../../trips/presentation/trips_screen.dart';
import 'trip_info_screen.dart';

/// Trang chủ (RD-01): kể một câu để AI lên lịch, chuyến của bạn, ý tưởng,
/// lịch trình mọi người đã đi. Thanh dưới dẫn tới các mục khác.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.aiPrompt});

  final String? aiPrompt;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _text = TextEditingController();
  final _homeScroll = ScrollController();
  int _nav = 0;
  String _days = '';
  String _people = '';
  int? _budget;
  final _composerFocus = FocusNode();
  bool _composerActive = false;

  /// Đầu trang nền xanh chiếm hết phần trên; cuộn qua mốc này thì đổi màu
  /// biểu tượng thanh trạng thái như prototype (mốc 190dp).
  static const _blueUntil = 190.0;
  bool _overBlue = true;

  @override
  void initState() {
    super.initState();
    _composerFocus.addListener(_onComposerFocus);
    _homeScroll.addListener(_onScroll);
    if (widget.aiPrompt != null && widget.aiPrompt!.trim().isNotEmpty) {
      _text.text = widget.aiPrompt!;
    }
  }

  void _onScroll() {
    if (!_homeScroll.hasClients) return;
    final over = _homeScroll.offset < _blueUntil;
    if (over != _overBlue) setState(() => _overBlue = over);
  }

  void _onComposerFocus() {
    final active = _composerFocus.hasFocus;
    if (active != _composerActive) setState(() => _composerActive = active);
  }

  static const _pick = {
    'days': (L10n.homeDays, ['1 ngày', '2 ngày', '3 ngày', '4 ngày', '5 ngày', '1 tuần']),
    'people': (L10n.homePeople, ['Một mình', '2 người', 'Nhóm bạn', 'Cả nhà']),
  };

  static const _ideas = [
    ('Đà Lạt', '3 ngày, 2 người', 'dalat', 'Đà Lạt, thích cà phê và đi bộ', '3 ngày', '2 người'),
    ('Hội An', '2 ngày, một mình', 'hoianst', 'Hội An, đi chậm, ăn món địa phương', '2 ngày', 'Một mình'),
    ('Vũng Tàu', '2 ngày, cả nhà', 'vungtau', 'Vũng Tàu, có trẻ nhỏ, gần biển', '2 ngày', 'Cả nhà'),
    ('Huế', '3 ngày, nhóm bạn', 'hue', 'Huế, xem di tích và ăn vặt', '3 ngày', 'Nhóm bạn'),
  ];

  @override
  void dispose() {
    _text.dispose();
    _homeScroll.dispose();
    _composerFocus.dispose();
    super.dispose();
  }

  Future<void> _pickOption(String key) async {
    final (title, values) = _pick[key]!;
    final current = key == 'days' ? _days : _people;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _OptionSheet(title: title, values: values, current: current),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      final value = chosen == current ? '' : chosen;
      if (key == 'days') _days = value;
      if (key == 'people') _people = value;
    });
  }

  Future<void> _pickBudget() async {
    final value = await showBudgetSheet(context, initial: _budget);
    if (value == null || !mounted) return;
    setState(() => _budget = value);
  }

  int? _daysFromChip() {
    if (_days.isEmpty) return null;
    if (_days == '1 tuần') return 7;
    return int.tryParse(_days.split(' ').first);
  }

  int? _peopleFromChip() {
    if (_people.isEmpty) return null;
    return switch (_people) {
      'Một mình' => 1,
      '2 người' => 2,
      'Nhóm bạn' => 4,
      _ => 5,
    };
  }

  void _plan() {
    if (_text.text.trim().isEmpty) return;
    final state = AppScope.read(context);
    final running = state.running;
    if (running != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(L10n.planningOtherTrip)));
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanningScreen(draft: running.draft, existingJob: running)));
      _clearDraft();
      return;
    }
    final draft = TripDraft.fromPrompt(
      prompt: _text.text.trim(),
      hintDays: _daysFromChip(),
      people: _peopleFromChip(),
      budget: _budget,
    );
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanningScreen(draft: draft)));
    _clearDraft();
  }

  void _clearDraft() {
    _composerFocus.unfocus();
    setState(() {
      _text.clear();
      _days = _people = '';
      _budget = null;
    });
  }

  void _navTo(int index) {
    setState(() => _nav = index);
    final screen = switch (index) {
      1 => const Rd60ExploreScreen(),
      3 => const Rd03ListScreen(),
      4 => const MeScreen(),
      _ => null,
    };
    if (screen != null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
      setState(() => _nav = 0);
    }
  }

  void _openTrips() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TripsScreen()));
  }

  void _openNotices() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen()));
  }

  void _askAi() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AssistantScreen()));
  }

  void _openDetail(Trip trip) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItineraryScreen(trip: trip)));
  }

  void _openJob(PlanningJob job) {
    if (job.trip.idle && !job.trip.hasPlan) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => TripInfoScreen(existingTrip: job.trip)));
    } else if (job.done) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => OptionsScreen(job: job)));
    } else {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanningScreen(draft: job.draft, existingJob: job)));
    }
  }

  void _openSharedTrip(String id) {
    final offset = _homeScroll.hasClients ? _homeScroll.offset.floor() : 0;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd10SharedTripScreen(tripId: id, onChanged: () => setState(() {})),
      ),
    ).then((_) {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_homeScroll.hasClients) {
          _homeScroll.jumpTo(offset.clamp(0.0, _homeScroll.position.maxScrollExtent).toDouble());
        }
      });
    });
  }

  void _useSharedTrip(String id) {
    Rd10UseFlow.open(
      context: context,
      source: Rd10Data.list[id]!,
      onChanged: () {
        if (mounted) setState(() {});
      },
    );
  }

  final _hiddenJobs = <int>{};

  void _hideJob(PlanningJob job) => setState(() => _hiddenJobs.add(job.trip.id));

  Future<void> _redoJob(PlanningJob job) async {
    final state = AppScope.read(context);
    final running = state.running;
    if (running != null && !identical(running, job)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.planningOtherTrip)));
      return;
    }
    final result = await showRedoSheet(context, note: L10n.optionsRedoReplace);
    if (result == null || !mounted) return;
    job
      ..round += 1
      ..wishes = result
      ..done = false
      ..options = const [];
    state
      ..running = job
      ..results = null;
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanningScreen(draft: job.draft, existingJob: job)));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final trips = state.trips;
    final pending = [if (state.running != null) state.running!, if (state.results != null) state.results!];
    final darkIcons = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: (_overBlue ? SystemUiOverlayStyle.light : (darkIcons ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark))
            .copyWith(
          statusBarColor: AppOverlay.transparent,
        ),
        child: Stack(
        children: [
          ListView(
            controller: _homeScroll,
            padding: const EdgeInsets.only(bottom: AppMetrics.bottomNav + 40),
            children: [
              SizedBox(
                height: 440,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _Header(
                      name: state.me.name,
                      photo: state.me.photo,
                      onAccount: () => _navTo(4),
                      onBell: _openNotices,
                      unread: state.unreadNotices,
                    ),
                    Positioned(
                      top: 217,
                      left: 0,
                      right: 0,
                      child: _Composer(
                        controller: _text,
                        focusNode: _composerFocus,
                        active: _composerActive,
                        days: _days,
                        people: _people,
                        budget: _budget,
                        onPick: _pickOption,
                        onPickBudget: _pickBudget,
                        onPlan: _plan,
                      ),
                    ),
                    Positioned(
                      top: 108,
                      right: 35,
                      child: _AskMascot(onAsk: _askAi),
                    ),
                  ],
                ),
              ),
              if (trips.isNotEmpty || pending.isNotEmpty)
                _TripSection(
                  trips: trips,
                  pending: pending,
                  hidden: _hiddenJobs,
                  onOpenTrip: _openDetail,
                  onOpenJob: _openJob,
                  onDismissJob: _hideJob,
                  onRedoJob: _redoJob,
                  onSeeAll: _openTrips,
                ),
              const _SectionHeader(title: L10n.homeIdeas),
              SizedBox(
                height: 196,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  itemCount: _ideas.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final (name, sub, photo, prompt, days, people) = _ideas[i];
                    return _IdeaCard(
                      name: name,
                      sub: sub,
                      photo: photo,
                      onTap: () => setState(() {
                        _text.text = prompt;
                        _days = days;
                        _people = people;
                      }),
                    );
                  },
                ),
              ),
              const _SectionHeader(title: L10n.homeSharedPlans),
              _SharedPlansRail(onOpen: _openSharedTrip, onUse: _useSharedTrip),
              const SizedBox(height: 24),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AppBottomNav(
              index: _nav,
              onSelect: _navTo,
              onCreate: () => _showCreateSheet(),
            ),
          ),
        ],
      ),
      ),
    );
  }

  void _showCreateSheet() {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
            ListTile(
              leading: Icon(Icons.auto_awesome, color: AppColors.primary),
              title: const Text(L10n.tellAi),
              onTap: () {
                Navigator.pop(ctx);
                FocusScope.of(context).requestFocus(FocusNode());
              },
            ),
            ListTile(
              leading: Icon(Icons.edit_outlined, color: AppColors.primary),
              title: const Text(L10n.fillInfo),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TripInfoScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.camera_alt_outlined, color: AppColors.primary),
              title: const Text(L10n.checkin),
              onTap: () {
                Navigator.pop(ctx);
                Rd50Flow.open(context, trips: AppScope.of(context).trips);
              },
            ),
            ListTile(
              leading: Icon(Icons.key_outlined, color: AppColors.primary),
              title: const Text(L10n.joinByCode),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Rd13JoinScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.name,
    required this.photo,
    required this.onAccount,
    required this.onBell,
    this.unread = 0,
  });

  final String name;
  final String? photo;
  final VoidCallback onAccount;
  final VoidCallback onBell;
  final int unread;

  @override
  Widget build(BuildContext context) {
    final label = name.trim().isEmpty ? L10n.homeGreetingYou : '${L10n.homeGreeting} $name';
    return Container(
      height: 293,
      padding: const EdgeInsets.fromLTRB(20, 58, 8, 0),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _RoutePainter()),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        onTap: onAccount,
                        borderRadius: BorderRadius.circular(24),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.onPrimary, width: 2),
                                ),
                                child: MeAvatar(name: name, photo: photo, size: 32, showCamera: false),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.body.copyWith(fontWeight: FontWeight.w500, color: AppColors.onPrimary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onBell,
                    tooltip: L10n.noticeTitle,
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      backgroundColor: AppColors.error,
                      textColor: AppColors.background,
                      label: Text('$unread'),
                      child: Icon(Icons.notifications_none, color: AppColors.onPrimary),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 78),
                    child: Text(
                      L10n.homeQuestion,
                      style: AppTypography.display.copyWith(color: AppColors.onPrimary),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AskMascot extends StatelessWidget {
  const _AskMascot({required this.onAsk});

  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 192,
      height: 110,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 0,
            bottom: 0,
            child: IgnorePointer(child: AppMascot(size: 106)),
          ),
          Positioned(
            left: 0,
            bottom: 8,
            child: Semantics(
              button: true,
              label: L10n.homeAskAi,
              child: InkWell(
                onTap: onAsk,
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  width: 108,
                  child: Material(
                    color: AppColors.surface,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(18),
                        topRight: Radius.circular(18),
                        bottomLeft: Radius.circular(18),
                        bottomRight: Radius.circular(4),
                      ),
                    ),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: 13),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          L10n.homeAskAi,
                          maxLines: 1,
                          style: AppTypography.bodySm.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = AppColors.border.withValues(alpha: 0.8);

    // Đường nét đứt kiểu hành trình, vẽ lại path "M-10 196C60 150 96 214 168 176S236 60 372 84"
    // trên khung 360x230 của prototype.
    final sx = size.width / 360;
    final sy = size.height / 230;
    final path = Path()
      ..moveTo(-10 * sx, 196 * sy)
      ..cubicTo(60 * sx, 150 * sy, 96 * sx, 214 * sy, 168 * sx, 176 * sy)
      ..cubicTo(236 * sx, 140 * sy, 236 * sx, 60 * sy, 372 * sx, 84 * sy);

    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 1), paint);
        d += 12;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) => false;
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.focusNode,
    required this.active,
    required this.days,
    required this.people,
    required this.budget,
    required this.onPick,
    required this.onPickBudget,
    required this.onPlan,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool active;
  final String days;
  final String people;
  final int? budget;
  final ValueChanged<String> onPick;
  final VoidCallback onPickBudget;
  final VoidCallback onPlan;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.base,
      curve: AppMotion.easeStandard,
      margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(28),
          border: active ? Border.all(color: AppColors.primary, width: 2) : null,
          boxShadow: AppShadows.dialog,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              focusNode: focusNode,
              minLines: 2,
              maxLines: 3,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                hintText: L10n.homeComposerHint,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                hintStyle: TextStyle(color: AppColors.textMuted),
              ),
              style: AppTypography.bodyLg.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                _PickChip(label: days.isEmpty ? L10n.homeDays : days, on: days.isNotEmpty, onTap: () => onPick('days')),
                const SizedBox(width: 8),
                _PickChip(label: people.isEmpty ? L10n.homePeople : people, on: people.isNotEmpty, onTap: () => onPick('people')),
                const SizedBox(width: 8),
                _PickChip(label: budget == null ? L10n.homeBudget : money(budget!), on: budget != null, onTap: onPickBudget),
              ],
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, value, _) {
                final canSend = value.text.trim().isNotEmpty;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      label: canSend ? L10n.homePlan : '${L10n.homePlan}. ${L10n.homePlanHint}',
                      child: SizedBox(
                        width: double.infinity,
                        height: 54,
                      child: FilledButton.icon(
                        onPressed: canSend ? onPlan : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor: AppColors.surfaceVariant,
                          disabledForegroundColor: AppColors.textMuted,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          textStyle: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                        ),
                        icon: const Icon(Icons.auto_awesome, size: 20),
                        label: const Text(L10n.homePlan),
                      ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 23),
          ],
        ),
    );
  }
}

class _PickChip extends StatelessWidget {
  const _PickChip({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: on ? AppColors.primaryContainer : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySm.copyWith(
                fontWeight: FontWeight.w600,
                color: on ? AppColors.onPrimaryContainer : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionSheet extends StatelessWidget {
  const _OptionSheet({required this.title, required this.values, required this.current});

  final String title;
  final List<String> values;
  final String current;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
            Row(
              children: [
                Expanded(child: Text(title, style: AppTypography.titleMd)),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: L10n.close,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final v in values)
                      ChoiceChip(
                        label: Text(v),
                        selected: v == current,
                        onSelected: (_) => Navigator.pop(context, v),
                        selectedColor: AppColors.surfaceVariant,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(color: v == current ? AppColors.primary : AppColors.border),
                        labelStyle: AppTypography.bodySm.copyWith(
                          fontWeight: v == current ? FontWeight.w600 : FontWeight.w500,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                      ),
                  ],
                ),
              ),
            ),
            SafeArea(top: false, child: const SizedBox(height: AppSpace.s4)),
          ],
        ),
      ),
    );
  }
}

class _TripSection extends StatelessWidget {
  const _TripSection({
    required this.trips,
    required this.pending,
    required this.hidden,
    required this.onOpenTrip,
    required this.onOpenJob,
    required this.onDismissJob,
    required this.onRedoJob,
    required this.onSeeAll,
  });

  final List<Trip> trips;
  final List<PlanningJob> pending;
  final Set<int> hidden;
  final ValueChanged<Trip> onOpenTrip;
  final ValueChanged<PlanningJob> onOpenJob;
  final ValueChanged<PlanningJob> onDismissJob;
  final ValueChanged<PlanningJob> onRedoJob;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final recent = trips.reversed.take(2).toList();
    final waiting = pending.where((j) => j.done && j.options.isNotEmpty && !hidden.contains(j.trip.id)).toList();
    final others = pending.where((j) => !waiting.contains(j)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 4),
          child: Row(
            children: [
              Expanded(child: Text(L10n.homeMyTrips, style: AppTypography.titleSm, maxLines: 1, overflow: TextOverflow.ellipsis)),
              IconButton(
                onPressed: onSeeAll,
                tooltip: '${L10n.homeSeeAll} ${L10n.homeSeeTrips}',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(Icons.arrow_forward, color: AppColors.primary),
              ),
            ],
          ),
        ),
        for (final job in waiting)
          PendingOptionsCard(
            key: ValueKey(job.trip.id),
            job: job,
            onDismiss: () => onDismissJob(job),
            onRedo: () => onRedoJob(job),
          ),
        for (final job in others)
          _JobRow(
            job: job,
            onTap: () => onOpenJob(job),
          ),
        for (final trip in recent)
          _TripRow(
            trip: trip,
            onTap: () => onOpenTrip(trip),
          ),
      ],
    );
  }
}

class _JobRow extends StatelessWidget {
  const _JobRow({required this.job, required this.onTap});

  final PlanningJob job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final trip = job.trip;
    final label = !job.done
        ? L10n.tripWaitingAi
        : trip.hasPlan
            ? 'Đã lưu lịch trình'
            : 'Có 3 phương án, chọn một';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(12)),
                  child: Icon(job.done ? Icons.auto_awesome : Icons.hourglass_top, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.title, style: AppTypography.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TripRow extends StatelessWidget {
  const _TripRow({required this.trip, required this.onTap});

  final Trip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cover = PlaceImage.keyFor(trip.destinations.isEmpty ? 'Đà Lạt' : trip.destinations.first.name);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                PlaceImage(name: cover, width: 44, height: 44, borderRadius: 12),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.title, style: AppTypography.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(
                        '${dateRange(trip.start, trip.end)} · ${trip.dayCount} ngày',
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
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
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 44, 20, 8),
      child: Text(title, style: AppTypography.titleSm),
    );
  }
}

class _IdeaCard extends StatelessWidget {
  const _IdeaCard({required this.name, required this.sub, required this.photo, required this.onTap});

  final String name;
  final String sub;
  final String photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      height: 184,
      child: Material(
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PlaceImage(name: photo),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 36, 14, 12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: AppOverlay.scrim,
                      stops: [0, 0.5, 1],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(name, style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.onPrimary)),
                      Text(sub, style: AppTypography.caption.copyWith(color: AppColors.onPrimary)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SharedPlansRail extends StatelessWidget {
  const _SharedPlansRail({required this.onOpen, required this.onUse});

  final ValueChanged<String> onOpen;
  final ValueChanged<String> onUse;

  @override
  Widget build(BuildContext context) {
    final textPart = MediaQuery.textScalerOf(context).scale(146);
    return SizedBox(
      height: 110 + textPart,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s4, AppSpace.s3),
        itemCount: Rd10Data.homeIds.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s3),
        itemBuilder: (_, i) {
          final id = Rd10Data.homeIds[i];
          final plan = Rd10Data.list[id]!;
          final photo = plan.pics.first;
          final stops = plan.day.fold(0, (n, d) => n + d.split(', ').length);
          return Container(
            width: 236,
            padding: const EdgeInsets.all(AppSpace.s2),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => onOpen(id),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          PlaceImage(name: photo, height: 110, width: double.infinity, borderRadius: AppRadius.lg),
                          Positioned(
                            left: AppSpace.s2,
                            top: AppSpace.s2,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: AppSpace.s1),
                              decoration: BoxDecoration(color: AppColors.onPrimary.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(AppRadius.md)),
                              child: Text(
                                L10n.daysAndStops(plan.day.length, stops),
                                style: AppTypography.captionSm.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.s2),
                      Text(plan.title, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(plan.author, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => onUse(id),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.surfaceVariant,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                      minimumSize: const Size.fromHeight(AppSize.touchMin),
                    ),
                    child: const Text(L10n.homeUsePlan),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
