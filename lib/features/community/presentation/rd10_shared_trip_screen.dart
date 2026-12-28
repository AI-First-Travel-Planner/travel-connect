import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../itinerary/data/itinerary_mock_data.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../itinerary/presentation/rd56/rd56_screen.dart';
import '../../itinerary/presentation/stop_detail_screen.dart';
import '../../trips/data/rd14_data.dart';
import '../../trips/presentation/rd14_sheets.dart';
import '../data/rd08_data.dart';
import '../data/rd09_data.dart';
import '../data/rd10_data.dart';
import '../data/rd10_logic.dart';
import 'rd08_profile_screen.dart';
import 'rd09_comment_list.dart';
import 'rd09_style.dart';
import 'rd10_compact_view.dart';
import 'rd10_recap_screen.dart';
import 'rd10_sheets.dart';
import 'rd10_story_view.dart';
import 'rd10_use_flow.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/models/models.dart';
import '../../trips/presentation/rd14_style.dart';
import 'rd09_comments_sheet.dart';

class Rd10SharedTripScreen extends StatefulWidget {
  const Rd10SharedTripScreen({
    super.key,
    required this.tripId,
    required this.onChanged,
    this.onOpenStop,
    this.onOpenRd56,
    this.onOpenRd15,
  });

  final String tripId;
  final VoidCallback onChanged;
  final ValueChanged<Rd10Stop>? onOpenStop;
  final ValueChanged<int>? onOpenRd56;
  final VoidCallback? onOpenRd15;

  @override
  State<Rd10SharedTripScreen> createState() => _Rd10SharedTripScreenState();
}

class _Rd10SharedTripScreenState extends State<Rd10SharedTripScreen> {
  final _scroll = ScrollController();
  final _pics = PageController();
  final _focus = FocusNode();
  final _commentsKey = GlobalKey();
  bool _past = false;
  int _page = 0;
  bool _compact = false;
  int _scrollRestore = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _pics.addListener(_onPics);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _pics.removeListener(_onPics);
    _scroll.dispose();
    _pics.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onScroll() {
    final past = _scroll.offset > 196;
    if (past != _past) setState(() => _past = past);
  }

  void _onPics() {
    if (!_pics.hasClients || _pics.position.maxScrollExtent <= 0) return;
    final page = (_pics.offset / _pics.position.viewportDimension).round().clamp(0, _pageCount - 1);
    if (page != _page) setState(() => _page = page);
  }

  void _refresh() {
    setState(() {});
    widget.onChanged();
  }

  void _scrollToComments() {
    final context = _commentsKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: AppMotion.base,
        curve: AppMotion.easeStandard,
        alignment: 0,
      );
    }
    _focus.requestFocus();
  }

  Rd10Context _contextOf(BuildContext context) {
    final app = AppScope.read(context);
    final shared = Rd10Data.of(widget.tripId);
    if (shared != null) {
      return Rd10Context(
        id: widget.tripId,
        title: shared.title,
        author: shared.author,
        authorInitials: shared.authorInitials,
        authorTone: shared.authorTone,
        when: shared.when,
        people: shared.people,
        go: shared.start != null ? Rd10Logic.dateRangeOf(shared, shared.day.length) : null,
        pay: shared.cost != null ? 'Đã chi ${money(shared.cost!)}' : null,
        pics: shared.pics,
        text: shared.text,
        vi: shared.vi,
        likes: shared.likes,
        uses: Rd10Data.uses(shared),
        views: shared.views,
        days: Rd10Logic.sharedDays(shared, 1),
        bedName: (i) => Rd10Logic.bedName(shared, i),
        weekday: (d) => Rd10Logic.weekdayOf(shared, d),
        start: shared.start,
        source: shared,
      );
    }
    final tripId = int.tryParse(widget.tripId.substring(3));
    final trip = tripId == null ? null : app.trips.where((t) => t.id == tripId).firstOrNull;
    if (trip == null) {
      return Rd10Context(
        id: widget.tripId,
        title: '',
        author: L10n.rd14You,
        authorInitials: '',
        authorTone: 'c',
        when: L10n.rd14JustNow,
        people: 0,
        pics: const [],
        likes: 0,
        uses: 0,
        views: 1,
        days: const [],
        bedName: (_) => '',
        weekday: (_) => '',
      );
    }
    final show = Rd14Data.stateOf(trip).show;
    final days = [
      for (final day in trip.days)
        [
          for (final stop in day.stops)
            Rd10Stop(
              id: stop.id,
              name: stop.name,
              time: stop.time,
              length: stop.length,
              type: stop.type ?? 3,
              isFood: stop.kind == StopKind.eat,
              photo: ItineraryMockData.photoOf(stop.name) ?? Rd14Data.photoKeys[stop.name],
              address: stop.address,
              rating: ItineraryMockData.ratingOf(stop.name),
            ),
        ],
    ];
    final stops = days.expand((d) => d).toList();
    return Rd10Context(
      id: widget.tripId,
      title: Rd14Data.cityOf(trip),
      author: L10n.rd14You,
      authorInitials: '',
      authorTone: 'c',
      when: L10n.rd14JustNow,
      people: trip.people ?? 0,
      go: show.at ? Rd14Data.whenOf(trip) : null,
      pay: show.cost ? Rd14Data.costOf(trip) : null,
      pics: Rd14Data.picsOf(trip, show),
      text: trip.desc,
      vi: '',
      likes: 0,
      uses: 0,
      views: 1,
      days: days,
      bedName: (i) {
        if (i + 1 >= days.length) return '';
        final local = Rd10Data.local[Rd14Data.cityOf(trip)] ?? Rd10Data.any;
        return local.bed[i.clamp(0, local.bed.length - 1)].$1;
      },
      weekday: (d) => show.at && d < trip.days.length ? weekdayShort(trip.days[d].date) : '',
      start: show.at ? trip.start : null,
      mineTrip: trip,
      stopCount: stops.length,
      sourceTitle: trip.planName ?? Rd14Data.cityOf(trip),
    );
  }

  List<Rd09Comment> _commentsOf(String id) {
    final seed = <Rd09Comment>[];
    final source = Rd10Data.of(id);
    if (source != null) {
      for (var i = 0; i < source.say.length; i++) {
        final row = source.say[i];
        seed.add(Rd09Comment(
          key: '$id.$i',
          author: Rd09Author(row[0], row[1], row[2]),
          at: row[3],
          text: row[4],
        ));
      }
    }
    final live = [
      ...seed,
      ...Rd09Data.added[id] ?? const <Rd09Comment>[],
    ].where((c) => !Rd09Data.cut.contains(c.key) && !Rd09Data.mutedAuthors.contains(c.author.name)).toList();
    return live;
  }

  void _openStopById(Rd10Context ctx, BuildContext context, int stopId, int dayIndex) {
    final localId = stopId - dayIndex * 100 - 1;
    final day = dayIndex >= 0 && dayIndex < ctx.days.length ? ctx.days[dayIndex] : const <Rd10Stop>[];
    if (localId < 0 || localId >= day.length) return;
    _openStop(ctx, day[localId], context);
  }

  Future<void> _openMap(Rd10Context ctx, BuildContext context) async {
    final base = ctx.start ?? DateTime(2026, 11, 9);
    final planDays = [
      for (var d = 0; d < ctx.days.length; d++)
        PlanDay(
          date: base.add(Duration(days: d)),
          stops: [
            for (var i = 0; i < ctx.days[d].length; i++)
              Rd10Logic.toStop(ctx.days[d][i], id: i + d * 100 + 1)
                ..leg = i == 0 ? null : LegMode.motorbike,
          ],
        ),
    ];
    final temp = Trip(
      id: -1,
      destinations: [Destination(name: ctx.source?.city ?? Rd14Data.cityOf(ctx.mineTrip!), province: '')],
      start: base,
      end: base.add(Duration(days: ctx.days.length - 1)),
      people: ctx.people,
      days: planDays,
      stayIndex: 0,
    );
    final dayCount = ctx.days.length;
    _scrollRestore = _scroll.hasClients ? _scroll.offset.floor() : 0;
    if (widget.onOpenRd56 != null) {
      widget.onOpenRd56!(dayCount);
      return;
    }
    await Rd56Screen.open(
      context,
      args: Rd56OpenArgs(trip: temp, dayIndex: 0),
      onSeeStop: (stopId, dayIndex) => _openStopById(ctx, context, stopId, dayIndex),
    );
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scrollRestore.clamp(0.0, _scroll.position.maxScrollExtent).toDouble());
      }
      _onScroll();
      _refresh();
    });
  }

  void _hideTrip(Rd10Context ctx, BuildContext context, bool all) {
    final author = ctx.author;
    final id = ctx.id;
    if (all) {
      Rd08Data.setMuted(author, muted: true);
    } else {
      Rd10Data.hideTrip(id, undo: false);
    }
    final nav = Navigator.of(context);
    nav.maybePop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(all ? L10n.rd10HideAuthorToast(author) : L10n.rd10HideTripDone),
        action: SnackBarAction(
          label: L10n.undo,
          onPressed: () {
            if (all) {
              Rd08Data.setMuted(author, muted: false);
            } else {
              Rd10Data.hideTrip(id, undo: true);
            }
          },
        ),
      ),
    );
  }
  Future<void> _openVideo(Rd10Context ctx, BuildContext context) async {
    if (widget.onOpenRd15 != null) {
      widget.onOpenRd15!();
      return;
    }
    _scrollRestore = _scroll.hasClients ? _scroll.offset.floor() : 0;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd10RecapScreen(
          args: Rd10RecapArgs(
            title: ctx.title,
            city: ctx.source?.city ?? Rd14Data.cityOf(ctx.mineTrip!),
            days: ctx.days,
            start: ctx.start,
          ),
        ),
      ),
    );
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scrollRestore.clamp(0.0, _scroll.position.maxScrollExtent).toDouble());
      }
      _onScroll();
      _refresh();
    });
  }

  void _openStop(Rd10Context ctx, Rd10Stop stop, BuildContext context) {
    if (widget.onOpenStop != null) {
      widget.onOpenStop!(stop);
      return;
    }
    final base = ctx.start ?? DateTime(2026, 11, 9);
    final planDays = [
      for (var d = 0; d < ctx.days.length; d++)
        PlanDay(
          date: base.add(Duration(days: d)),
          stops: [
            for (var i = 0; i < ctx.days[d].length; i++)
              Rd10Logic.toStop(ctx.days[d][i], id: i + d * 100 + 1)
                ..leg = i == 0 ? null : LegMode.motorbike,
          ],
        ),
    ];
    final temp = Trip(
      id: -1,
      destinations: [Destination(name: ctx.source?.city ?? Rd14Data.cityOf(ctx.mineTrip!), province: '')],
      start: base,
      end: base.add(Duration(days: ctx.days.length - 1)),
      people: ctx.people,
      days: planDays,
      stayIndex: 0,
    );
    final dayIndex = ctx.days.indexWhere((d) => d.any((s) => s.name == stop.name));
    final stopId = dayIndex >= 0
        ? ctx.days[dayIndex].indexWhere((s) => s.name == stop.name) + dayIndex * 100 + 1
        : 1;
    _scrollRestore = _scroll.hasClients ? _scroll.offset.floor() : 0;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StopDetailScreen(
          trip: temp,
          dayIndex: dayIndex < 0 ? 0 : dayIndex,
          stopId: stopId,
          preview: true,
        ),
      ),
    ).then((_) {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.jumpTo(_scrollRestore.clamp(0.0, _scroll.position.maxScrollExtent).toDouble());
        }
        _onScroll();
        _refresh();
      });
    });
  }

  void _follow(Rd10Context ctx) {
    final name = ctx.author;
    final next = !Rd08Data.isFollowing(name);
    Rd08Data.setFollowing(name, next);
    final app = AppScope.read(context);
    if (app.me.following.contains(name) != next) app.toggleFollow(name);
    _refresh();
  }

  void _openAuthor(String name) {
    if (name == Rd09Data.me.name) return;
    Rd08Flow.open(context: context, name: name, onChanged: _refresh);
  }

  void _share(Rd10Context ctx, BuildContext context) {
    if (ctx.mineTrip != null) {
      Rd14Flow.openShare(context: context, trip: ctx.mineTrip!, onChanged: _refresh);
      return;
    }
    Rd09FlowExtra.openSend(context: context, postId: ctx.id);
  }
  Future<void> _menu(Rd10Context ctx, BuildContext context) async {
    if (ctx.mineTrip != null) {
      Rd14Flow.openPostMenu(
        context: context,
        trip: ctx.mineTrip!,
        anchor: Rd14Style.anchorOf(context),
        onChanged: _refresh,
      );
      return;
    }

    await Rd10Sheets.openMenu(
      context: context,
      trip: ctx.source!,
      onHideTrip: () {
        _hideTrip(ctx, context, false);
      },
      onHideAuthor: () {
        _hideTrip(ctx, context, true);
      },
      onReport: () async {
        final ok = await Rd10Sheets.confirmReport(context, ctx.author);
        if (ok == true && context.mounted) {
          Rd10Data.reported.add(ctx.id);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd09ReportedToast)));
          _refresh();
        }
      },
    );
  }

  void _usePlan(Rd10Context ctx, BuildContext context) {
    final trip = ctx.mineTrip;
    if (trip != null) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ItineraryScreen(trip: trip)));
      return;
    }
    Rd10UseFlow.open(context: context, source: ctx.source!, onChanged: _refresh);
  }

  Widget _roundButton({required IconData icon, required String tooltip, required VoidCallback onPressed}) =>
      Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: AppColors.surface,
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: onPressed,
            tooltip: tooltip,
            icon: Icon(icon, color: AppColors.textPrimary),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final ctx = _contextOf(context);
    final comments = _commentsOf(ctx.id);
    final liked = Rd10Data.liked.contains(ctx.id);
    final saved = Rd10Data.saved.contains(ctx.id);
    final following = Rd08Data.isFollowing(ctx.author);
    final translated = Rd10Data.translated.contains(ctx.id);
    final own = ctx.mineTrip != null;
    final pageCount = _pageCount;
    final kinds = ctx.kinds ?? Rd10Logic.kindsOf(ctx.days);
    final stopCount = ctx.stopCount ?? ctx.days.expand((d) => d).length;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.only(bottom: AppSpace.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Stack(
                        fit: StackFit.passthrough,
                        children: [
                      if (ctx.pics.isNotEmpty)
                        SizedBox(
                          height: 340,
                          child: Stack(
                            children: [
                              PageView.builder(
                                controller: _pics,
                                itemCount: pageCount,
                                onPageChanged: (i) => setState(() => _page = i),
                                itemBuilder: (_, i) => PlaceImage(
                                  name: ctx.pics[i],
                                  width: double.infinity,
                                  height: 340,
                                ),
                              ),
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          AppOverlay.scrim[1],
                                          AppOverlay.transparent,
                                        ],
                                        stops: const [0, 0.3],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (pageCount > 1)
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 124,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      for (var i = 0; i < pageCount; i++)
                                        AnimatedContainer(
                                          duration: AppMotion.fast,
                                          margin: const EdgeInsets.symmetric(horizontal: 3),
                                          width: 7,
                                          height: 7,
                                          decoration: BoxDecoration(
                                            color: i == _page
                                                ? AppColors.onPrimary
                                                : AppColors.onPrimary.withValues(alpha: 0.5),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                        ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            AppSpace.s4,
                            ctx.pics.isEmpty ? MediaQuery.paddingOf(context).top + 64 : 228,
                            AppSpace.s4,
                            0,
                          ),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s5, AppSpace.s5, 0),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppRadius.sheet),
                              boxShadow: AppShadows.card,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ctx.title,
                                  style: AppTypography.titleSm.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (ctx.go != null || ctx.pay != null) ...[
                                  const SizedBox(height: AppSpace.s1),
                                  Wrap(
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: AppSpace.s2,
                                    runSpacing: AppSpace.s1,
                                    children: [
                                      if (ctx.go != null) Text(ctx.go!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                                      if (ctx.go != null && ctx.pay != null)
                                        Container(
                                          width: 4,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: AppColors.textMuted,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      if (ctx.pay != null) Text(ctx.pay!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                                    ],
                                  ),
                                ],
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                                  child: Row(
                                    children: [
                                      _stat(L10n.dayN, '${ctx.days.length}'),
                                      const SizedBox(width: AppSpace.s6),
                                      _stat(L10n.rd10Stops, '$stopCount'),
                                      if (ctx.people > 0) ...[
                                        const SizedBox(width: AppSpace.s6),
                                        _stat(L10n.rd10People, '${ctx.people}'),
                                      ],
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: 76,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Semantics(
                                          button: true,
                                          label: ctx.author,
                                          child: Material(
                                            color: AppOverlay.transparent,
                                            child: InkWell(
                                              onTap: () => _openAuthor(ctx.author),
                                              child: Row(
                                                children: [
                                                  Rd09Style.avatar(
                                                    Rd09Author(ctx.authorInitials, ctx.authorTone, ctx.author),
                                                    size: 40,
                                                    isMe: own,
                                                  ),
                                                  const SizedBox(width: AppSpace.s3),
                                                  Expanded(
                                                    child: Column(
                                                      mainAxisSize: MainAxisSize.min,
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          ctx.author,
                                                          style: AppTypography.bodyLg.copyWith(
                                                            color: AppColors.textPrimary,
                                                            fontWeight: FontWeight.w700,
                                                          ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                        Text(
                                                          ctx.when,
                                                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                                          maxLines: 1,
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (!own) ...[
                                        const SizedBox(width: AppSpace.s2),
                                        AppButton(
                                          label: following ? L10n.rd09Following : L10n.rd09Follow,
                                          variant: following ? AppButtonVariant.tonal : AppButtonVariant.primary,
                                          onPressed: () => _follow(ctx),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpace.s2, AppSpace.s1, AppSpace.s5, 0),
                        child: Row(
                          children: [
                            Rd09Style.actionButton(
                              icon: liked ? Icons.favorite : Icons.favorite_border,
                              label: L10n.rd09Like,
                              semanticLabel: L10n.rd09Like,
                              onPressed: () {
                                if (!Rd10Data.liked.remove(ctx.id)) Rd10Data.liked.add(ctx.id);
                                if (!Rd09Data.postLiked.remove(ctx.id)) Rd09Data.postLiked.add(ctx.id);
                                _refresh();
                              },
                              selected: liked,
                              count: '${ctx.likes + (liked ? 1 : 0)}',
                            ),
                            Rd09Style.actionButton(
                              icon: Icons.chat_bubble_outline,
                              label: L10n.rd09Comment,
                              semanticLabel: '${L10n.rd09Comment}, ${comments.length}',
                              onPressed: _scrollToComments,
                              count: '${comments.length}',
                            ),
                            if (!own)
                              Rd09Style.actionButton(
                                icon: saved ? Icons.bookmark : Icons.bookmark_border,
                                label: L10n.rd09Save,
                                semanticLabel: L10n.rd09Save,
                                onPressed: () {
                                  if (!Rd10Data.saved.remove(ctx.id)) Rd10Data.saved.add(ctx.id);
                                  if (!Rd09Data.saved.remove(ctx.id)) Rd09Data.saved.add(ctx.id);
                                  _refresh();
                                },
                                selected: saved,
                                selectedColorIsError: false,
                              ),
                            const Spacer(),
                            Text(
                              '${ctx.uses} ${L10n.rd10Uses}\n${ctx.views} ${L10n.rd10Views}',
                              textAlign: TextAlign.right,
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      if (ctx.text.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
                          child: Text(
                            translated && ctx.vi.isNotEmpty ? ctx.vi : ctx.text,
                            style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                          ),
                        ),
                        if (ctx.vi.isNotEmpty && ctx.vi != ctx.text)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(AppSpace.s1, 0, AppSpace.s4, 0),
                              child: TextButton(
                                onPressed: () {
                                  if (!Rd10Data.translated.remove(ctx.id)) Rd10Data.translated.add(ctx.id);
                                  _refresh();
                                },
                                child: Text(
                                  translated ? L10n.rd10Original : L10n.rd10Translate,
                                  style: AppTypography.bodySm.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, 0),
                        child: Row(
                          children: [
                            Expanded(flex: 3,
                              child: _ActionButton(
                                label: L10n.rd10Video,
                                icon: Icons.movie_creation_outlined,
                                variant: AppButtonVariant.tonal,
                                onPressed: () => _openVideo(ctx, context),
                              ),
                            ),
                            const SizedBox(width: AppSpace.s2),
                            Expanded(flex: 3,
                              child: _ActionButton(
                                label: L10n.rd10Map,
                                icon: Icons.map_outlined,
                                variant: AppButtonVariant.tonal,
                                onPressed: () => _openMap(ctx, context),
                              ),
                            ),
                            const SizedBox(width: AppSpace.s2),
                            Expanded(flex: 4,
                              child: _ActionButton(
                                label: own ? L10n.rd10OpenPlan : L10n.rd10UsePlan,
                                icon: own ? Icons.event_note_outlined : Icons.play_arrow_rounded,
                                onPressed: () => _usePlan(ctx, context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (kinds.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s5, AppSpace.s5, 0),
                          child: Wrap(
                            spacing: AppSpace.s5,
                            runSpacing: AppSpace.s2,
                            children: [
                              for (final item in kinds)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(item.$1, size: 18, color: AppColors.primary),
                                    const SizedBox(width: AppSpace.s2),
                                    Text(
                                      '${item.$3}',
                                      style: AppTypography.bodyLg.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpace.s1),
                                    Text(
                                      item.$2,
                                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, 0),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpace.s1),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _ModeTab(
                                  label: L10n.rd10Story,
                                  selected: !_compact,
                                  onTap: () => setState(() => _compact = false),
                                ),
                              ),
                              Expanded(
                                child: _ModeTab(
                                  label: L10n.rd10Brief,
                                  selected: _compact,
                                  onTap: () => setState(() => _compact = true),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_compact)
                        Rd10CompactView(
                          trip: ctx.compactSource,
                          days: ctx.days,
                          onStop: (stop) => _openStop(ctx, stop, context),
                        )
                      else
                        Rd10StoryView(
                          trip: ctx.compactSource,
                          days: ctx.days,
                          onStop: (stop) => _openStop(ctx, stop, context),
                        ),
                      Padding(
                        key: _commentsKey,
                        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s6, AppSpace.s5, AppSpace.s1),
                        child: Text(
                          L10n.rd09CommentsTitle,
                          style: AppTypography.titleSm.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (comments.isEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s1, AppSpace.s5, AppSpace.s4),
                          child: Text(
                            L10n.rd10NoComments,
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.s5, 0, AppSpace.s2, AppSpace.s4),
                          child: Rd09CommentList(
                            comments: comments,
                            onAuthor: _openAuthor,
                            onReply: (c) {
                              final d = Rd09Data.draftOf(ctx.id);
                              Rd09Data.setDraft(
                                ctx.id,
                                text: d.text,
                                replyTo: c.replyTo ?? c.key,
                                replyName: c.mine ? L10n.rd09YourComment : c.author.name,
                              );
                              _refresh();
                              _focus.requestFocus();
                            },
                            onDelete: (c) {
                              Rd09Data.cut.add(c.key);
                              Rd09Flow.hideRepliesOf(c.key);
                              _refresh();
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd09DeletedToast)));
                            },
                            onReport: (c) => Rd09Flow.openReport(context: context, comment: c, onChanged: _refresh),
                            onLike: (c) {
                              if (!Rd09Data.liked.remove(c.key)) Rd09Data.liked.add(c.key);
                              _refresh();
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Rd09CommentComposer(
                postId: ctx.id,
                onChanged: _refresh,
                focusNode: _focus,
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
                color: _past ? AppColors.background : AppOverlay.transparent,
                border: _past ? Border(bottom: BorderSide(color: AppColors.surfaceVariant)) : null,
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s1, AppSpace.s1, AppSpace.s1),
                  child: Row(
                    children: [
                      _roundButton(
                        icon: Icons.arrow_back,
                        tooltip: L10n.back,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      Expanded(
                        child: AnimatedOpacity(
                          duration: AppMotion.fast,
                          opacity: _past ? 1 : 0,
                          child: Text(
                            ctx.title,
                            style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      _roundButton(
                        icon: Icons.share_outlined,
                        tooltip: L10n.rd10Share,
                        onPressed: () => _share(ctx, context),
                      ),
                      _roundButton(
                        icon: Icons.more_horiz,
                        tooltip: L10n.rd09Options,
                        onPressed: () => _menu(ctx, context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  int get _pageCount {
    final shared = Rd10Data.of(widget.tripId);
    if (shared != null) return shared.pics.length;
    final id = int.tryParse(widget.tripId.substring(3));
    final trip = id == null ? null : AppScope.read(context).trips.where((t) => t.id == id).firstOrNull;
    if (trip == null) return 0;
    return Rd14Data.picsOf(trip, Rd14Data.stateOf(trip).show).length;
  }

  Widget _stat(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          Text(
            value,
            style: AppTypography.numeralMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
          ),
        ],
      );
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: selected ? AppColors.surface : AppOverlay.transparent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: Container(
              height: AppSize.touchMin,
              alignment: Alignment.center,
              decoration: selected
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      boxShadow: AppShadows.card,
                    )
                  : null,
              child: Text(
                label,
                style: AppTypography.bodyMd.copyWith(
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      );
}

class Rd10Context {
  Rd10Context({
    required this.id,
    required this.title,
    required this.author,
    required this.authorInitials,
    required this.authorTone,
    required this.when,
    required this.people,
    required this.pics,
    required this.likes,
    required this.uses,
    required this.views,
    required this.days,
    required this.bedName,
    required this.weekday,
    this.go,
    this.pay,
    this.text = '',
    this.vi = '',
    this.start,
    this.source,
    this.mineTrip,
    this.kinds,
    this.stopCount,
    this.sourceTitle = '',
  });

  final String id;
  final String title;
  final String author;
  final String authorInitials;
  final String authorTone;
  final String when;
  final int people;
  final List<String> pics;
  final int likes;
  final int uses;
  final int views;
  final List<List<Rd10Stop>> days;
  final String Function(int) bedName;
  final String Function(int) weekday;
  final String? go;
  final String? pay;
  final String text;
  final String vi;
  final DateTime? start;
  final Rd10SharedTrip? source;
  final Trip? mineTrip;
  final List<(IconData, String, int)>? kinds;
  final int? stopCount;
  final String sourceTitle;
}

extension on Rd10Context {
  Rd10SharedTrip get compactSource => source ?? Rd10SharedTrip(
        id: id,
        city: mineTrip?.destinations.isNotEmpty == true ? mineTrip!.destinations.first.name : '',
        title: title,
        authorInitials: authorInitials,
        authorTone: authorTone,
        author: author,
        when: when,
        people: people,
        pics: const [],
        likes: likes,
        uses: uses,
        views: views,
        day: const [],
        start: start,
      );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final tonal = variant == AppButtonVariant.tonal;
    final color = tonal ? AppColors.onPrimaryContainer : AppColors.onPrimary;
    return Semantics(
      button: true,
      child: Material(
        color: tonal ? AppColors.primaryContainer : AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Container(
            height: AppSize.touchMin,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 20, color: color),
                  const SizedBox(width: AppSpace.s1),
                  Text(label, maxLines: 1, style: AppTypography.label.copyWith(color: color)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}