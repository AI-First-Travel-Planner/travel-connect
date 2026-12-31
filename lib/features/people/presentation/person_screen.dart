import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_sheets.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/presentation/post_card.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/person_checkins.dart';
import '../../../core/shared/destinations/state/destination_photos_provider.dart';
import '../../../core/shared/visited_map/domain/visited_city.dart';
import '../../../core/shared/visited_map/presentation/big_map_screen.dart';
import '../../../core/shared/visited_map/presentation/visited_map.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../state/person_controller.dart';
import 'person_sheets.dart';
import 'widgets/person_city_sheet.dart';
import 'widgets/shared_trip_tile.dart';

const double _avatarSize = 100;

/// Ma trận chuyển xám, giữ nguyên độ trong suốt nên không đổ nền vuông quanh ảnh tròn.
const _grayscale = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0, //
]);

/// Trang người khác (RD-08).
class PersonScreen extends ConsumerStatefulWidget {
  const PersonScreen({super.key, required this.accountId});

  final String accountId;

  @override
  ConsumerState<PersonScreen> createState() => _PersonScreenState();
}

class _PersonScreenState extends ConsumerState<PersonScreen> {
  final _scroll = ScrollController();
  final _aboveTabs = GlobalKey();

  /// 0 tất cả, 1 check-in, 2 chuyến đi.
  int _tab = 0;

  String get _id => widget.accountId;

  CommunityInteractionsController get _interactions => ref.read(communityInteractionsProvider.notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) dropFailedDestinationPhotos(ProviderScope.containerOf(context, listen: false));
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(personProfileProvider(_id));
    final Widget body;
    if (profile.hasValue) {
      body = _page(profile.requireValue);
    } else {
      body = Column(
        children: [
          _Header(onBack: _back),
          Expanded(
            child: profile.hasError && !profile.isLoading ? _failure(profile.error!) : const StateView.loading(),
          ),
        ],
      );
    }
    return Scaffold(body: SafeArea(child: body));
  }

  void _back() => Navigator.of(context).maybePop();

  Widget _failure(Object error) {
    final message = switch (error) {
      ApiFailure(code: 'COMMUNITY_PROFILE_NOT_FOUND', :final displayMessage) => displayMessage ?? context.l10n.personNotFound,
      UnsupportedFailure() => context.l10n.communityUnsupported,
      _ => null,
    };
    return message == null
        ? StateView.failure(error, onRetry: () => ref.invalidate(personProfileProvider(_id)))
        : StateView.empty(message: message, actionLabel: context.l10n.personBack, onAction: _back);
  }

  /// Bài còn thấy được của cả hai loại, nguồn của bản đồ đã tới. Hồ sơ riêng tư thì không có bài nào.
  List<FeedPost> _visible(
    AsyncValue<List<FeedPost>> trips,
    AsyncValue<CommunityPage<CheckinPost>> checkins,
    CommunityInteractions interactions,
  ) =>
      _privateFailure(trips, checkins) != null
          ? const []
          : personVisiblePosts([...?trips.value, ...?checkins.value?.items], interactions);

  /// Phần nào báo riêng tư cũng là cả hồ sơ riêng tư (TASK-189 §6.2).
  static ApiFailure? _privateFailure(AsyncValue<Object?> trips, AsyncValue<Object?> checkins) => [
        trips.error,
        checkins.error,
      ].whereType<ApiFailure>().where((f) => f.code == 'COMMUNITY_PROFILE_PRIVATE').firstOrNull;

  Widget _page(PersonProfile profile) {
    final interactions = ref.watch(communityInteractionsProvider);
    final posts = ref.watch(personPostsProvider(_id));
    final checkins = ref.watch(personCheckinsProvider(_id));
    final visible = _visible(posts, checkins, interactions);
    // Giữ kết quả lỗi của danh mục ảnh theo trang, như bảng tin Khám phá: cuộn thẻ chuyến ra vào khung không gọi lại.
    if (visible.any((p) => p is SharedTripPost && p.photos.isEmpty)) {
      ref.listen(destinationPhotosProvider, (_, _) {});
    }
    final cities = personVisitedCities(visible);
    final together = ref.watch(personTogetherProvider(_id)).value ?? const <TogetherTrip>[];
    final blocked = interactions.isBlocked(_id, fallback: profile.isBlocked);
    final header = _Header(
      name: profile.displayName,
      username: profile.username,
      onBack: _back,
      onMenu: (anchor) => _openMenu(anchor, profile),
    );

    if (blocked) {
      return CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: header),
          SliverFillRemaining(hasScrollBody: false, child: _Blocked(profile: profile, onUnblock: () => _unblock(profile))),
        ],
      );
    }

    final following = interactions.isFollowing(_id, fallback: profile.isFollowing);
    return CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            key: _aboveTabs,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              _Identity(profile: profile),
              if (!profile.isPrivate)
                _Counts(
                  followers: followerCountNow(profile, following: following),
                  likes: likeCountNow(profile, [...?posts.value, ...?checkins.value?.items], interactions),
                ),
              _actions(following),
              if (together.isNotEmpty) _TogetherCard(trips: together, onTap: () => _openTogether(together)),
              if (cities.isNotEmpty) ..._map(profile.displayName, cities),
            ],
          ),
        ),
        ..._postSlivers(profile, posts, checkins, visible, interactions, following),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpace.s6)),
      ],
    );
  }

  /// Bản đồ thành phố đã tới, cùng khung với Trang cá nhân (FR-T168-3).
  List<Widget> _map(String name, List<VisitedCity> cities) {
    return [
      AppSection(title: context.l10n.personVisited(cities.length)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
        child: SizedBox(
          height: 320,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            child: VisitedMap(
              cities: cities,
              onCity: _openCity,
              onOpenBig: () => Navigator.of(context).push(MaterialPageRoute<void>(
                // Bản đồ lớn là route riêng nên tự theo dõi: ẩn một bài là ghim và số đổi ngay (§6.2).
                builder: (_) => Consumer(
                  builder: (context, scope, _) {
                    final live = personVisitedCities(_visible(
                      scope.watch(personPostsProvider(_id)),
                      scope.watch(personCheckinsProvider(_id)),
                      scope.watch(communityInteractionsProvider),
                    ));
                    return BigMapScreen(
                      cities: live,
                      title: context.l10n.personMapTitle(name, live.length),
                      onCity: _openCity,
                    );
                  },
                ),
              )),
            ),
          ),
        ),
      ),
    ];
  }

  Future<void> _openCity(List<VisitedCity> group) {
    // Đọc lúc chạm: danh sách bài có thể đã đổi trong khi bản đồ lớn đang mở.
    final posts = _visible(
      ref.read(personPostsProvider(_id)),
      ref.read(personCheckinsProvider(_id)),
      ref.read(communityInteractionsProvider),
    );
    return showAppSheet<void>(
      context: context,
      child: PersonCitySheet(
        cities: group,
        trips: [for (final p in posts.whereType<SharedTripPost>()) p.trip],
        checkins: posts.whereType<CheckinPost>().toList(),
        onOpenTrip: (trip) {
          Navigator.of(context).pop();
          ref.read(communityNavigatorProvider).openSharedTrip(context, trip.id);
        },
        onOpenCheckin: (post) {
          Navigator.of(context).pop();
          ref.read(communityNavigatorProvider).openPost(context, post);
        },
      ),
    );
  }

  Widget _actions(bool following) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s4, AppSpace.s5, 0),
      child: Row(
        children: [
          Expanded(
            child: AppButton(
              key: const Key('person-follow'),
              label: following ? l10n.communityFollowing : l10n.communityFollow,
              icon: following ? AppIcons.check : AppIcons.userPlus,
              variant: following ? AppButtonVariant.tonal : AppButtonVariant.primary,
              block: true,
              onPressed: () => _follow(!following),
            ),
          ),
          const SizedBox(width: AppSpace.s2),
          Expanded(
            child: AppButton(
              label: l10n.personMessage,
              icon: AppIcons.chatCircle,
              variant: AppButtonVariant.tonal,
              block: true,
              onPressed: () => ref.read(communityNavigatorProvider).openChat(context, _id),
            ),
          ),
        ],
      ),
    );
  }

  /// Khối thay danh sách của phần chưa đọc được; `null` khi đã có danh sách. Đang thử lại thì chỉ phần đó hiện đang tải.
  Widget? _statusOf(AsyncValue<Object?> part, VoidCallback onRetry) {
    if (part.hasValue) return null;
    if (part.isLoading) return const StateView.loading();
    return switch (part.error!) {
      // Thử lại không đổi được gì khi máy chủ chưa có.
      UnsupportedFailure() => StateView.empty(message: context.l10n.communityUnsupported),
      final error => StateView.failure(error, onRetry: onRetry),
    };
  }

  /// [all] là bài đang hiện của cả hai loại, mới trước.
  List<Widget> _postSlivers(
    PersonProfile profile,
    AsyncValue<List<FeedPost>> posts,
    AsyncValue<CommunityPage<CheckinPost>> checkins,
    List<FeedPost> all,
    CommunityInteractions interactions,
    bool following,
  ) {
    final l10n = context.l10n;
    if (_privateFailure(posts, checkins) case final failure?) {
      return [SliverToBoxAdapter(child: StateView.empty(message: failure.displayMessage ?? l10n.personPrivate))];
    }
    if ([posts, checkins].any((part) => !part.hasValue && !part.hasError)) {
      return const [SliverToBoxAdapter(child: StateView.loading())];
    }
    final checkinStatus = _statusOf(checkins, () => ref.invalidate(personCheckinsProvider(_id)));
    final tripStatus = _statusOf(posts, () => ref.invalidate(personPostsProvider(_id)));
    if (all.isEmpty && checkinStatus == null && tripStatus == null) {
      return [SliverToBoxAdapter(child: _NoPosts(name: profile.displayName, following: following))];
    }
    final trips = all.whereType<SharedTripPost>().toList();
    final (statuses, shown, emptyText) = switch (_tab) {
      1 => ([?checkinStatus], all.whereType<CheckinPost>().toList(), l10n.personNoCheckins(profile.displayName)),
      2 => ([?tripStatus], trips, l10n.personNoTrips(profile.displayName)),
      // Cả hai loại trống thì đã dừng ở trên, nên ở đây trống là có phần lỗi.
      _ => ([?checkinStatus, ?tripStatus], all, ''),
    };
    return [
      PinnedHeaderSliver(
        child: _Tabs(
          labels: [
            l10n.personTabAll,
            l10n.personTabCheckins(personCheckinCount(checkins.value, interactions)),
            l10n.personTabTrips(trips.length),
          ],
          selected: _tab,
          onSelected: _selectTab,
        ),
      ),
      for (final status in statuses) SliverToBoxAdapter(child: status),
      if (shown.isEmpty && statuses.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s6, vertical: AppSpace.s6),
            child: Text(
              emptyText,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
          ),
        )
      else
        SliverList.builder(
          itemCount: shown.length,
          itemBuilder: (context, i) => KeyedSubtree(
            key: ValueKey(shown[i].id),
            child: switch (shown[i]) {
              SharedTripPost(:final trip) => SharedTripTile(
                  trip: trip,
                  onOpen: () => ref.read(communityNavigatorProvider).openSharedTrip(context, trip.id),
                ),
              final CheckinPost post => PostCard(post: post, opensAuthor: false),
            },
          ),
        ),
    ];
  }

  /// Đang cuộn sâu mà đổi thẻ thì về đầu danh sách mới.
  void _selectTab(int tab) {
    final listTop = _aboveTabs.currentContext?.size?.height;
    setState(() => _tab = tab);
    if (listTop != null && _scroll.offset > listTop) _scroll.jumpTo(listTop);
  }

  /// Một chuyến chung thì mở thẳng chuyến đó, nhiều chuyến thì mở danh sách để chọn.
  void _openTogether(List<TogetherTrip> trips) {
    final navigator = ref.read(communityNavigatorProvider);
    trips.length == 1 ? navigator.openMyTrip(context, trips.single.tripId) : navigator.openMyTrips(context);
  }

  void _fail(Failure failure) => showCommunitySnack(context, communityFailureText(context, failure));

  Future<void> _follow(bool value) async {
    final failure = await _interactions.setFollowing(_id, value);
    if (failure != null && mounted) _fail(failure);
  }

  Future<void> _openMenu(BuildContext anchor, PersonProfile profile) async {
    final interactions = ref.read(communityInteractionsProvider);
    final hidden = interactions.isAuthorHidden(_id, fallback: profile.isAuthorHidden);
    final action = await showPersonMenu(
      anchor,
      name: profile.displayName,
      blocked: interactions.isBlocked(_id, fallback: profile.isBlocked),
      authorHidden: hidden,
    );
    if (action == null || !mounted) return;
    switch (action) {
      case PersonMenuAction.invite:
        await _invite(profile.displayName);
      case PersonMenuAction.toggleHidden:
        await _setHidden(profile.displayName, !hidden);
      case PersonMenuAction.block:
        await _block(profile.displayName);
      case PersonMenuAction.report:
        await _report(profile.displayName);
    }
  }

  Future<void> _invite(String name) async {
    final choice = await showPersonInviteSheet(context, accountId: _id, name: name);
    if (choice == null || !mounted) return;
    final trip = choice.trip;
    if (trip == null) {
      await ref.read(communityNavigatorProvider).openCreateTrip(context);
      return;
    }
    // Giữ lại để Hoàn tác vẫn chạy khi đã rời trang.
    final invites = ref.read(personInvitesProvider);
    final failure = await invites.invite(_id, trip.tripId);
    if (!mounted) return;
    if (failure != null) return _fail(failure);
    showCommunitySnack(
      context,
      context.l10n.personInvited(name, trip.title),
      onUndo: () async {
        final undone = await invites.cancel(_id, trip.tripId);
        if (undone != null && mounted) _fail(undone);
      },
    );
  }

  Future<void> _setHidden(String name, bool hidden) async {
    final interactions = _interactions;
    final messenger = rootMessengerOf(context);
    final failure = await interactions.setAuthorHidden(_id, hidden);
    if (failure != null) return showCommunityFailure(messenger, failure);
    if (!mounted) return;
    showCommunitySnack(
      context,
      hidden ? context.l10n.personHidden(name) : context.l10n.personShown(name),
      onUndo: () async {
        final undone = await interactions.setAuthorHidden(_id, !hidden);
        if (undone != null) showCommunityFailure(messenger, undone);
      },
    );
  }

  Future<void> _block(String name) async {
    final l10n = context.l10n;
    final sharing = ref.read(personTogetherProvider(_id)).value?.any((t) => !t.isFinished) ?? false;
    final confirmed = await showAppDialog(
      context: context,
      title: l10n.personBlockTitle(name),
      message: [l10n.personBlockBody(name), if (sharing) l10n.personBlockKeepTrips].join(' '),
      confirm: l10n.personBlockConfirm,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    final messenger = rootMessengerOf(context);
    final failure = await _interactions.setBlocked(_id, true);
    if (failure != null) return showCommunityFailure(messenger, failure);
    if (!mounted) return;
    showCommunitySnack(context, l10n.personBlocked(name));
  }

  Future<void> _unblock(PersonProfile profile) async {
    final messenger = rootMessengerOf(context);
    final failure = await _interactions.setBlocked(_id, false);
    if (failure != null) return showCommunityFailure(messenger, failure);
    if (!mounted) return;
    reloadPerson(ref, _id);
    showCommunitySnack(context, context.l10n.personUnblocked(profile.displayName));
  }

  Future<void> _report(String name) async {
    final reason = await showReportSheet(
      context,
      title: context.l10n.personReportTitle(name),
      subtitle: context.l10n.personReportSubtitle,
    );
    if (reason == null || !mounted) return;
    final messenger = rootMessengerOf(context);
    final failure = await _interactions.report(ReportTarget.account, _id, reason);
    if (failure != null) return showCommunityFailure(messenger, failure);
    if (!mounted) return;
    showCommunitySnack(context, context.l10n.communityReportSent);
  }
}

/// Nút quay lại, tên lớn, @tên người dùng và nút Tuỳ chọn.
class _Header extends StatelessWidget {
  const _Header({this.name, this.username, required this.onBack, this.onMenu});

  final String? name;
  final String? username;
  final VoidCallback onBack;
  final void Function(BuildContext anchor)? onMenu;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s2, AppSpace.s2, 0),
      child: Row(
        children: [
          AppIconButton(
            key: const Key('person-back'),
            icon: AppIcons.arrowLeft,
            label: context.l10n.personBack,
            onPressed: onBack,
          ),
          const SizedBox(width: AppSpace.s1),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (name != null)
                  Text(
                    name!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.w700),
                  ),
                if (username != null)
                  Text(
                    '@$username',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
          if (onMenu != null)
            Builder(
              builder: (anchor) => AppIconButton(
                key: const Key('person-menu'),
                icon: AppIcons.dotsThree,
                label: context.l10n.communityOptions,
                onPressed: () => onMenu!(anchor),
              ),
            ),
        ],
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.profile});

  final PersonProfile profile;

  @override
  Widget build(BuildContext context) {
    final bio = profile.isPrivate ? null : profile.bio;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s4, AppSpace.s5, 0),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: AppShadows.card),
            child: CommunityAvatar(name: profile.displayName, photo: profile.avatar, size: _avatarSize),
          ),
          const SizedBox(width: AppSpace.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (bio != null && bio.isNotEmpty) Text(bio, style: AppTypography.body),
                if (profile.isPrivate)
                  Text(context.l10n.personPrivate, style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                if (profile.isFollowedBy)
                  Container(
                    margin: const EdgeInsets.only(top: AppSpace.s2),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s1),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Text(
                      context.l10n.personFollowsYou,
                      style: AppTypography.caption
                          .copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Số người theo dõi và lượt thích; số nào chưa biết thì ẩn, không hiện 0.
class _Counts extends StatelessWidget {
  const _Counts({required this.followers, required this.likes});

  final int? followers;
  final int? likes;

  @override
  Widget build(BuildContext context) {
    if (followers == null && likes == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s4, AppSpace.s5, 0),
      child: Wrap(
        spacing: AppSpace.s5,
        runSpacing: AppSpace.s1,
        children: [
          if (followers != null) _count(followers!, context.l10n.personFollowerUnit),
          if (likes != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(AppIcons.heart, size: 19, color: AppColors.textSecondary),
                const SizedBox(width: AppSpace.s1),
                Flexible(child: _count(likes!, context.l10n.personLikeUnit)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _count(int value, String unit) => Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$value',
              style: AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            TextSpan(text: ' $unit'),
          ],
        ),
        style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
      );
}

class _TogetherCard extends StatelessWidget {
  const _TogetherCard({required this.trips, required this.onTap});

  /// Gần đây trước; không rỗng.
  final List<TogetherTrip> trips;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final latest = trips.first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.lg), boxShadow: AppShadows.card),
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s3, AppSpace.s4, AppSpace.s3),
              child: Row(
                children: [
                  if (latest.cover != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: SizedBox(width: 56, height: 56, child: CommunityImage(photo: latest.cover!)),
                    ),
                    const SizedBox(width: AppSpace.s3),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          latest.isFinished ? l10n.personTogetherPast : l10n.personTogetherNow,
                          style: AppTypography.titleMd,
                        ),
                        Text(
                          trips.length > 1
                              ? l10n.personTogetherMany(trips.length, latest.title)
                              : l10n.personTogetherOne(latest.title),
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Icon(AppIcons.caretRight, size: 18, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.labels, required this.selected, required this.onSelected});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    // Ghim đầu màn nên cần nền đặc; chữ to thì vuốt ngang.
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s4, AppSpace.s5, AppSpace.s2),
        child: Row(
          children: [
            for (final (i, label) in labels.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpace.s5),
              Semantics(
                button: true,
                selected: i == selected,
                child: InkWell(
                  onTap: () => onSelected(i),
                  child: Container(
                    constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 3,
                          color: i == selected ? AppColors.textPrimary : Theme.of(context).scaffoldBackgroundColor,
                        ),
                      ),
                    ),
                    child: Text(
                      label,
                      style: AppTypography.bodyLg.copyWith(
                        fontWeight: FontWeight.w700,
                        color: i == selected ? AppColors.textPrimary : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NoPosts extends StatelessWidget {
  const _NoPosts({required this.name, required this.following});

  final String name;
  final bool following;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s6, vertical: AppSpace.s6),
      child: Column(
        children: [
          const ExcludeSemantics(child: AppMascot(size: 132)),
          const SizedBox(height: AppSpace.s4),
          Text(l10n.personEmptyTitle, textAlign: TextAlign.center, style: AppTypography.money),
          const SizedBox(height: AppSpace.s2),
          Text(
            following ? l10n.personEmptyFollowing(name) : l10n.personEmptyFollow(name),
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _Blocked extends StatelessWidget {
  const _Blocked({required this.profile, required this.onUnblock});

  final PersonProfile profile;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(AppSpace.s6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Opacity(
            opacity: 0.7,
            // Chuyển xám: người đang bị chặn. Chỉ chữ tắt, không ảnh: đã chặn thì máy chủ không trả ảnh, còn hồ sơ đọc
            // trước khi chặn vẫn giữ ảnh (BUG-040).
            child: ColorFiltered(
              colorFilter: _grayscale,
              child: CommunityAvatar(name: profile.displayName, size: _avatarSize),
            ),
          ),
          const SizedBox(height: AppSpace.s4),
          Text(l10n.personBlockedTitle(profile.displayName), textAlign: TextAlign.center, style: AppTypography.money),
          const SizedBox(height: AppSpace.s2),
          Text(
            l10n.personBlockedBody,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpace.s5),
          AppButton(label: l10n.personUnblock, variant: AppButtonVariant.tonal, onPressed: onUnblock),
        ],
      ),
    );
  }
}
