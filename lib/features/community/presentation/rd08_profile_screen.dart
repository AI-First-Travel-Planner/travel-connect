import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../profile/presentation/big_map_screen.dart';
import '../../profile/presentation/widgets/visited_map.dart';
import '../../trips/data/rd13_data.dart';
import '../data/rd08_data.dart';
import '../data/rd09_data.dart';
import '../data/rd10_data.dart';
import 'rd03_chat_screen.dart';
import 'rd06/rd06_screen.dart';
import 'rd09_comments_sheet.dart';
import 'rd09_post_card.dart';
import 'rd09_post_screen.dart';
import 'rd09_style.dart';
import 'rd10_shared_trip_screen.dart';

class Rd08ProfileScreen extends StatefulWidget {
  const Rd08ProfileScreen({
    super.key,
    required this.name,
    required this.onChanged,
    this.initialTab,
  });

  final String name;
  final VoidCallback onChanged;
  final int? initialTab;

  @override
  State<Rd08ProfileScreen> createState() => _Rd08ProfileScreenState();
}

class _Rd08ProfileScreenState extends State<Rd08ProfileScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab ?? 0;
  }

  void _refresh() {
    setState(() {});
    widget.onChanged();
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _toggleFollow() {
    final name = widget.name;
    final next = !Rd08Data.isFollowing(name);
    Rd08Data.setFollowing(name, next);
    final app = AppScope.read(context);
    if (app.me.following.contains(name) != next) app.toggleFollow(name);
    _refresh();
  }

  void _openPost(String id) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd09PostScreen(postId: id, onChanged: _refresh),
      ),
    );
  }

  void _openTrip(String id) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd10SharedTripScreen(tripId: id, onChanged: _refresh),
      ),
    );
  }

  void _openTogether(String key) {
    final sample = Rd08Data.togetherTrip(key, widget.name);
    if (sample == null) return;
    final city = sample.destinations.first.name;
    final trip = AppScope.read(context).trips.firstWhere(
          (t) => t.destinations.any((d) => d.name == city),
          orElse: () => sample,
        );
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ItineraryScreen(trip: trip),
      ),
    );
  }

  void _openBigMap(List<VisitedCity> cities, {List<VisitedCity>? focus}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BigMapScreen(
          cities: cities,
          focus: focus,
          title: '${widget.name} · ${L10n.rd08CityCount(cities.length)}',
          onCity: _openCity,
        ),
      ),
    );
  }

  void _openPin(List<VisitedCity> all, List<VisitedCity> group) {
    _openBigMap(all, focus: group);
    _openCity(group);
  }

  void _openCity(List<VisitedCity> group) {
    final names = group.map((c) => c.name).toSet();
    final posts = Rd08Data.postsOf(widget.name)
        .where((e) => e.city != null && names.contains(e.city))
        .toList();
    final trips = Rd08Data.tripsOf(widget.name)
        .where((e) => e.cities.any(names.contains))
        .toList();
    showAppSheet<void>(
      context: context,
      child: _CitySheet(
        cities: group,
        posts: posts,
        trips: trips,
        onOpenPost: _openPost,
        onOpenTrip: _openTrip,
      ),
    );
  }

  void _chat() => Rd03Flow.openChat(context, name: widget.name, onChanged: _refresh);

  void _unblock() {
    final name = widget.name;
    Rd08Data.blocked.remove(name);
    AppScope.read(context).unblock(name);
    Rd08Data.setMuted(name, muted: false);
    _refresh();
    _toast(L10n.rd08UnblockToast(name));
  }

  Future<void> _menu() async {
    final name = widget.name;
    final muted = Rd08Data.isMuted(name);
    final blocked = Rd08Data.blocked.contains(name);
    final action = await showDialog<VoidCallback>(
      context: context,
      builder: (dialog) => SafeArea(
        child: Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s6, 68, AppSpace.s3, AppSpace.s3),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (!blocked) ...[
                    _pill(dialog, Icons.luggage_outlined, L10n.rd08InviteMenu, _openInvite),
                    _pill(
                      dialog,
                      muted ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      muted ? L10n.rd08ShowPosts(name) : L10n.rd08HidePosts(name),
                      () {
                        final next = !muted;
                        Rd08Data.setMuted(name, muted: next);
                        _refresh();
                        _toast(next ? L10n.rd08HideToast(name) : L10n.rd08ShowToast(name));
                      },
                    ),
                    _pill(dialog, Icons.block_outlined, L10n.rd08Block(name), _confirmBlock),
                  ],
                  _pill(dialog, Icons.flag_outlined, L10n.rd09Report, _openReport, danger: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (action != null && mounted) action();
  }

  Widget _pill(BuildContext dialog, IconData icon, String label, VoidCallback action, {bool danger = false}) {
    final color = danger ? AppColors.error : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s2),
      child: Semantics(
        button: true,
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.pop(dialog, action),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s1, AppSpace.s4 + 2, AppSpace.s1),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle),
                    child: Icon(icon, size: 20, color: color),
                  ),
                  const SizedBox(width: AppSpace.s3),
                  Flexible(
                    child: Text(
                      label,
                      style: AppTypography.bodyMd.copyWith(color: color, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openInvite() {
    final name = widget.name;
    final app = AppScope.read(context);
    final today = DateUtils.dateOnly(DateTime.now());
    final list = app.trips.where((t) => !t.end.isBefore(today)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    showAppSheet<void>(
      context: context,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Rd09Style.sheetHeader(
              L10n.rd08InviteTitle(name),
              subtitle: L10n.rd08InviteSub,
              onClose: () => Navigator.pop(context),
            ),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      L10n.rd09NoUpcoming,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpace.s3),
                    AppButton(
                      label: L10n.rd09PlanAi,
                      icon: Icons.auto_awesome,
                      block: true,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final trip in list) _inviteRow(name, trip),
                    const SizedBox(height: AppSpace.s2),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _inviteRow(String name, Trip trip) {
    Rd13Data.seed(trip);
    final state = Rd13Data.stateOf(trip.id);
    final joined = state.members.contains(name);
    final waiting = state.invites.any((x) => x.name == name && x.status == 'sent');
    final sub = joined
        ? L10n.rd08AlreadyJoined
        : waiting
            ? L10n.rd08InviteWaiting
            : Rd08Data.inviteDate(trip);
    return Semantics(
      button: !joined && !waiting,
      child: Material(
        color: AppOverlay.transparent,
        child: InkWell(
          onTap: joined || waiting
              ? null
              : () {
                  state.invites.removeWhere((x) => x.name == name);
                  state.invites.add(Rd13Invite(name: name, status: 'sent'));
                  Navigator.pop(context);
                  _toast(L10n.rd08InvitedToast(name, trip.title));
                },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 68),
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
                          trip.title,
                          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          sub,
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (joined || waiting)
                    Icon(Icons.check, color: AppColors.primary)
                  else
                    Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmBlock() async {
    final name = widget.name;
    final shared = Rd08Data.togetherWith(name).any((t) => !t.past);
    final ok = await showAppDialog(
      context: context,
      title: L10n.rd08BlockTitle(name),
      message: L10n.rd08BlockBody(name, shared),
      cancel: L10n.cancel,
      confirm: L10n.rd08BlockShort,
      destructive: true,
    );
    if (ok != true || !mounted) return;
    Rd08Data.blocked.add(name);
    Rd08Data.setMuted(name, muted: true);
    Rd08Data.setFollowing(name, false);
    final app = AppScope.read(context);
    if (app.me.following.remove(name)) app.refresh();
    app.block(name);
    _refresh();
    _toast(L10n.rd08BlockToast(name));
  }

  void _openReport() {
    final name = widget.name;
    final reasons = [
      L10n.rd08ReportWhy1,
      L10n.rd08ReportWhy2,
      L10n.rd08ReportWhy3,
      L10n.rd08ReportWhy4,
    ];
    showAppSheet<void>(
      context: context,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Rd09Style.sheetHeader(
              L10n.rd08ReportTitle(name),
              subtitle: L10n.rd08ReportSub,
              onClose: () => Navigator.pop(context),
            ),
            for (final reason in reasons)
              _menuRow(
                label: reason,
                onTap: () {
                  Navigator.pop(context);
                  Rd08Data.reported.add(name);
                  Rd10Data.reported.add(name);
                  _toast(L10n.rd09ReportedToast);
                },
              ),
            const SizedBox(height: AppSpace.s2),
          ],
        ),
      ),
    );
  }

  Widget _menuRow({required String label, required VoidCallback onTap}) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin + 20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(label, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                    ),
                    Icon(Icons.chevron_right, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final name = widget.name;
    final profile = Rd08Data.profileOf(name);
    final author = Rd08Data.authorOf(name) ??
        Rd09Author(profile == null ? '' : name.split(' ').map((w) => w.isEmpty ? '' : w[0]).join(), 'c', name);
    final posts = Rd08Data.postsOf(name);
    final trips = Rd08Data.tripsOf(name);
    final visited = Rd08Data.visitedCitiesOf(name);
    final together = Rd08Data.togetherWith(name);
    final likes = Rd08Data.likesOf(name);
    final following = Rd08Data.isFollowing(name);
    final blocked = Rd08Data.blocked.contains(name);

    final postEntries = <({int sort, Widget widget})>[
      for (final e in posts)
        (
          sort: e.sortKey,
          widget: Rd09PostCard(
            post: e.post,
            commentCount: Rd09Data.commentCount(e.post.id),
            liked: Rd09Data.postLiked.contains(e.post.id),
            saved: Rd09Data.saved.contains(e.post.id),
            onOpen: () => _openPost(e.post.id),
            onLike: () {
              if (!Rd09Data.postLiked.remove(e.post.id)) Rd09Data.postLiked.add(e.post.id);
              _refresh();
            },
            onComment: () => Rd09Flow.openComments(context: context, postId: e.post.id, onChanged: _refresh),
            onSend: () => Rd09FlowExtra.openSend(context: context, postId: e.post.id),
            onSave: () {
              if (!Rd09Data.saved.remove(e.post.id)) Rd09Data.saved.add(e.post.id);
              _refresh();
            },
            onPlace: () => rd06OpenPlace(context, e.post.place),
            onMore: () => Rd09Flow.openPostMenu(context: context, post: e.post, onChanged: _refresh),
            onAuthor: () {},
          ),
        ),
    ];
    final tripEntries = <({int sort, Widget widget})>[
      for (final e in trips)
        (
          sort: e.sortKey,
          widget: _sharedTripCard(e.trip),
        ),
    ];
    final all = [...postEntries, ...tripEntries]..sort((a, b) => b.sort.compareTo(a.sort));
    final allCards = all.map((e) => e.widget).toList();
    final postCards = postEntries.map((e) => e.widget).toList();
    final tripCards = tripEntries.map((e) => e.widget).toList();
    final body = switch (_tab) {
      1 => postCards,
      2 => tripCards,
      _ => allCards,
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s4, AppSpace.s1, 0),
              child: Row(
                children: [
                  _roundButton(
                    icon: Icons.arrow_back,
                    tooltip: L10n.back,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: AppSpace.s1),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (profile != null)
                          Text(
                            '@${profile.username}',
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  _roundButton(
                    icon: Icons.more_horiz,
                    tooltip: L10n.rd09Options,
                    onPressed: _menu,
                  ),
                ],
              ),
            ),
            Expanded(
              child: blocked
                  ? _BlockedState(name: name, author: author, onUnblock: _unblock)
                  : ListView(
                      padding: const EdgeInsets.only(bottom: AppSpace.s6),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s4, AppSpace.s5, 0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              DecoratedBox(
                                decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: AppShadows.card),
                                child: Rd09Style.avatar(author, size: 100),
                              ),
                              const SizedBox(width: AppSpace.s4 + 2),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (profile != null && profile.bio.isNotEmpty)
                                      Text(
                                        profile.bio,
                                        style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                                      ),
                                    if (profile != null && profile.followsMe)
                                      Padding(
                                        padding: const EdgeInsets.only(top: AppSpace.s2),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceVariant,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            L10n.rd08FollowsYou,
                                            style: AppTypography.caption.copyWith(
                                              color: AppColors.textSecondary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s4, AppSpace.s5, 0),
                          child: Wrap(
                            spacing: AppSpace.s5,
                            runSpacing: AppSpace.s1,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              RichText(
                                text: TextSpan(
                                  style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                                  children: [
                                    TextSpan(
                                      text: '${(profile?.followers ?? 0) + (following ? 1 : 0)} ',
                                      style: AppTypography.bodyLg.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(text: L10n.rd08FollowersUnit),
                                  ],
                                ),
                              ),
                              RichText(
                                text: TextSpan(
                                  style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                                  children: [
                                    WidgetSpan(
                                      alignment: PlaceholderAlignment.middle,
                                      child: Padding(
                                        padding: const EdgeInsets.only(right: 5),
                                        child: Icon(Icons.favorite_border, size: 19, color: AppColors.textSecondary),
                                      ),
                                    ),
                                    TextSpan(
                                      text: '$likes ',
                                      style: AppTypography.bodyLg.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(text: L10n.rd08LikesUnit),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s4, AppSpace.s5, 0),
                          child: Row(
                            children: [
                              Expanded(
                                child: _PillButton(
                                  label: following ? L10n.rd08Following : L10n.rd08Follow,
                                  icon: following ? Icons.check : Icons.person_add_alt,
                                  primary: !following,
                                  onTap: _toggleFollow,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _PillButton(
                                  label: L10n.rd08Chat,
                                  icon: Icons.chat_bubble_outline,
                                  onTap: _chat,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (together.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4 + 2, AppSpace.s4, 0),
                            child: _TogetherCard(item: together.first, onTap: () => _openTogether(together.first.key)),
                          ),
                        if (visited.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s6, AppSpace.s5, AppSpace.s3),
                            child: Text(
                              L10n.rd08BeenTo(visited.length),
                              style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                            child: SizedBox(
                              height: 320,
                              child: VisitedMap(
                                cities: visited,
                                zoom: 1.16,
                                offsetX: -20,
                                offsetY: -16,
                                onCity: (group) => _openPin(visited, group),
                                onOpenBig: () => _openBigMap(visited),
                              ),
                            ),
                          ),
                        ],
                        if (all.isEmpty)
                          _EmptyState(name: name, following: following)
                        else ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s6, AppSpace.s5, 0),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (var i = 0; i < 3; i++) ...[
                                    if (i > 0) const SizedBox(width: 22),
                                    _Tab(
                                      label: switch (i) {
                                        0 => L10n.rd08All,
                                        1 => L10n.rd08CheckinCount(posts.length),
                                        _ => L10n.rd08TripsCount(trips.length),
                                      },
                                      selected: _tab == i,
                                      onTap: () => setState(() => _tab = i),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpace.s2),
                          if (body.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(AppSpace.s6),
                              child: Text(
                                _tab == 1 ? L10n.rd08NoCheckins(name) : L10n.rd08NoTrips(name),
                                textAlign: TextAlign.center,
                                style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                              ),
                            )
                          else
                            Column(children: body),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sharedTripCard(Rd10SharedTrip trip) {
    final stopCount = trip.day.fold<int>(0, (n, d) => n + d.split(',').length);
    return _Rd08TripCard(
      trip: trip,
      onOpen: () => _openTrip(trip.id),
      days: trip.day.length,
      stops: stopCount,
    );
  }

  Widget _roundButton({required IconData icon, required String tooltip, required VoidCallback onPressed}) =>
      Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: AppColors.surface,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: AppSize.touchMin,
              height: AppSize.touchMin,
              child: Icon(icon, color: AppColors.textPrimary),
            ),
          ),
        ),
      );
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: IntrinsicWidth(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSize.touchMin, minWidth: AppSize.touchMin),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyLg.copyWith(
                        color: selected ? AppColors.textPrimary : AppColors.textMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 3,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.textPrimary : AppOverlay.transparent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, required this.icon, required this.onTap, this.primary = false});

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final color = primary ? AppColors.onPrimary : AppColors.onPrimaryContainer;
    return Semantics(
      button: true,
      child: Material(
        color: primary ? AppColors.primary : AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 20, color: color),
                      const SizedBox(width: AppSpace.s2),
                      Text(label, style: AppTypography.bodyMd.copyWith(color: color, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TogetherCard extends StatelessWidget {
  const _TogetherCard({required this.item, required this.onTap});

  final Rd08Together item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: '${Rd08Data.togetherTitle(item)} ${item.city}',
        child: DecoratedBox(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), boxShadow: AppShadows.card),
          child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 76),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, AppSpace.s4, 10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        width: 56,
                        height: 56,
                        child: PlaceImage(name: item.photo),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            Rd08Data.togetherTitle(item),
                            style: AppTypography.bodyLg.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            Rd08Data.togetherLabel(item),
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
          ),
        ),
      );
}

class _Rd08TripCard extends StatelessWidget {
  const _Rd08TripCard({
    required this.trip,
    required this.onOpen,
    required this.days,
    required this.stops,
  });

  final Rd10SharedTrip trip;
  final VoidCallback onOpen;
  final int days;
  final int stops;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s2),
              child: Row(
                children: [
                  Rd09Style.avatar(Rd09Author(trip.authorInitials, trip.authorTone, trip.author), size: 44),
                  const SizedBox(width: AppSpace.s2 + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          trip.author,
                          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${L10n.rd08SharedTrip} · ${trip.when}',
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), boxShadow: AppShadows.card),
              child: CustomPaint(
                foregroundPainter: _TicketPainter(line: AppColors.border, notch: AppColors.background),
                child: Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    onTap: onOpen,
                    borderRadius: BorderRadius.circular(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 136),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpace.s4 + 2, AppSpace.s3, 14, AppSpace.s3),
                        child: Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 26),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      trip.title,
                                      style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: AppSpace.s2),
                                    Wrap(
                                      spacing: AppSpace.s3,
                                      runSpacing: AppSpace.s1,
                                      children: [
                                        _stat(L10n.rd08Days, '$days'),
                                        _stat(L10n.rd10Stops, '$stops'),
                                        _stat(L10n.rd10People, '${trip.people}'),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: SizedBox(
                                width: 104,
                                height: 108,
                                child: trip.pics.isEmpty
                                    ? ColoredBox(color: AppColors.surfaceVariant)
                                    : PlaceImage(name: trip.pics.first),
                              ),
                            ),
                          ],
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

  Widget _stat(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          Text(value, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
        ],
      );
}

class _TicketPainter extends CustomPainter {
  const _TicketPainter({required this.line, required this.notch});

  final Color line;
  final Color notch;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width - 132;
    final dash = Paint()
      ..color = line
      ..strokeWidth = 2;
    for (var y = 16.0; y < size.height - 16; y += 9) {
      canvas.drawLine(Offset(x, y), Offset(x, y + 5), dash);
    }
    final hole = Paint()..color = notch;
    canvas.drawCircle(Offset(x, 0), 9, hole);
    canvas.drawCircle(Offset(x, size.height), 9, hole);
  }

  @override
  bool shouldRepaint(covariant _TicketPainter old) => old.line != line || old.notch != notch;
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.name, required this.following});

  final String name;
  final bool following;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s6, 80, AppSpace.s6, AppSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppMascot(size: 132, mood: MascotMood.hi),
            const SizedBox(height: AppSpace.s3),
            Text(
              L10n.rd08Empty,
              textAlign: TextAlign.center,
              style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpace.s2),
            Text(
              L10n.rd08NoPublic(name, following),
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
}

class _BlockedState extends StatelessWidget {
  const _BlockedState({
    required this.name,
    required this.author,
    required this.onUnblock,
  });

  final String name;
  final Rd09Author author;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle),
                child: Opacity(
                  opacity: 0.7,
                  child: ColorFiltered(
                    colorFilter: ColorFilter.mode(AppColors.textMuted, BlendMode.saturation),
                    child: Rd09Style.avatar(author, size: 100),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.s4),
              Text(
                L10n.rd08Blocked(name),
                textAlign: TextAlign.center,
                style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppSpace.s2),
              Text(
                L10n.rd08BlockedBody,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpace.s3),
              AppButton(
                label: L10n.privacyUnblock,
                variant: AppButtonVariant.tonal,
                onPressed: onUnblock,
              ),
            ],
          ),
        ),
      );
}

class _CitySheet extends StatelessWidget {
  const _CitySheet({
    required this.cities,
    required this.posts,
    required this.trips,
    required this.onOpenPost,
    required this.onOpenTrip,
  });

  final List<VisitedCity> cities;
  final List<Rd08PostEntry> posts;
  final List<Rd08TripEntry> trips;
  final ValueChanged<String> onOpenPost;
  final ValueChanged<String> onOpenTrip;

  @override
  Widget build(BuildContext context) {
    final sub = L10n.rd08TripsAndCheckins(trips.length, posts.length);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        boxShadow: AppShadows.sheet,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Rd09Style.sheetHeader(
              cities.map((c) => c.name).join(', '),
              subtitle: sub.isEmpty ? null : sub,
              onClose: () => Navigator.pop(context),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final e in trips)
                    _cityRow(
                      photo: e.trip.pics.isEmpty ? null : e.trip.pics.first,
                      title: e.trip.title,
                      sub: e.trip.when,
                      onTap: () {
                        Navigator.pop(context);
                        onOpenTrip(e.trip.id);
                      },
                    ),
                  for (final e in posts)
                    _cityRow(
                      photo: e.post.photo,
                      title: e.post.place,
                      sub: e.post.when,
                      onTap: () {
                        Navigator.pop(context);
                        onOpenPost(e.post.id);
                      },
                    ),
                  const SizedBox(height: AppSpace.s2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cityRow({
    required String? photo,
    required String title,
    required String sub,
    required VoidCallback onTap,
  }) =>
      Semantics(
        button: true,
        label: title,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin + 20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s2),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 56,
                        height: 56,
                        child: photo == null
                            ? ColoredBox(
                                color: AppColors.surfaceVariant,
                                child: Icon(Icons.place_outlined, color: AppColors.primary),
                              )
                            : PlaceImage(name: photo),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: AppTypography.bodyLg.copyWith(color: AppColors.textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            sub,
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

abstract final class Rd08Flow {
  static Future<void> open({
    required BuildContext context,
    required String name,
    int? initialTab,
    VoidCallback? onChanged,
  }) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => Rd08ProfileScreen(
            name: name,
            initialTab: initialTab,
            onChanged: onChanged ?? () {},
          ),
        ),
      );
}
