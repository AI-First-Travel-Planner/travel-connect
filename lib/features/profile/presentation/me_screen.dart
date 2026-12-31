import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app.dart' show AppTripSource;
import '../../../../app/app_state.dart';
import '../../../../app/launch_store.dart';
import '../../../../app/shell/app_tab_bar.dart';
import '../../../../app/shell/ask_la_ca_button.dart';
import '../../../../core/data/destination_catalog.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/domain/community_repository.dart' show FollowListKind;
import '../../../../core/shared/community/presentation/post_card.dart';
import '../../../../core/shared/community/state/community_interactions.dart';
import '../../../../core/shared/community/state/community_providers.dart';
import '../../../../core/shared/community/state/person_checkins.dart';
import '../../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../../core/shared/trip_list/state/trip_list_controller.dart';
import '../../../../core/shared/trip_members/domain/trip_access.dart';
import '../../../../core/shared/visited_map/domain/visited_city.dart';
import '../../../../core/shared/visited_map/presentation/big_map_screen.dart';
import '../../../../core/shared/visited_map/presentation/visited_map.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_mascot.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/state_view.dart';
import '../../share/domain/trip_share.dart';
import '../../share/presentation/share_trip_sheet.dart';
import '../../share/state/my_trip_shares_provider.dart';
import '../domain/my_profile.dart';
import '../state/avatar_controller.dart';
import '../state/my_profile_controller.dart';
import 'saved_screen.dart';
import 'settings_screen.dart';
import 'sheets/city_sheet.dart';
import 'sheets/edit_sheet.dart';
import 'sheets/followers_sheet.dart';
import 'sheets/photo_sheet.dart';
import 'widgets/me_avatar.dart';
import 'widgets/trip_card.dart';

/// Trang cá nhân (RD-36): màn đầu của luồng 8 khi chạm tab Tài khoản.
///
/// Đầu màn có lối vào Đã lưu, Ví và Cài đặt; thân màn là hồ sơ của mình, bản đồ
/// thành phố đã tới, rồi bài check-in và chuyến đi theo ba tab. Các tấm sửa hồ
/// sơ, chọn ảnh đại diện và thành phố mở ngay trên màn này.
///
/// Tên, tên người dùng, giới thiệu, số theo dõi, ảnh đại diện đọc từ máy chủ (`community-api.md`
/// v0.2, TASK-016, 169); chuyến đi, mức ai xem được (TASK-172) và bài check-in (TASK-189) cũng vậy.
/// Prototype: `spikes/design/man-36.js` (`SCREEN.me`).
class MeScreen extends ConsumerStatefulWidget {
  const MeScreen({super.key, this.showNav = true});

  /// Hiện thanh điều hướng dưới của chính màn này. Khung app đã có thanh dưới
  /// thì tắt để không có hai thanh.
  final bool showNav;

  @override
  ConsumerState<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends ConsumerState<MeScreen> {
  int _tab = 0;

  /// Đang mở tấm Sửa hồ sơ.
  bool _editing = false;
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _avatarSnack;
  ScaffoldMessengerState? _messenger;

  /// Nghe lệnh theo dõi, chặn mà máy chủ đã nhận để đọc lại hai số; `null` khi chưa mở tấm theo dõi lần nào.
  ProviderSubscription<int>? _followWrites;

  late final _tripsProvider = tripListControllerProvider(AppTripSource.of(AppScope.read(context)));

  @override
  void initState() {
    super.initState();
    // Trang chủ nằm dưới đang giữ danh sách cũ: mở trang thì đọc lại. Đang dựng cây nên đợi hết khung hình.
    if (ref.read(_tripsProvider.exists)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.invalidate(_tripsProvider);
      });
    }
  }

  @override
  void dispose() {
    // Cây widget đang khoá, chưa ẩn ngay được (bật trình đọc màn hình thì ẩn là dựng lại).
    WidgetsBinding.instance.addPostFrameCallback((_) => _hideAvatarSnack());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tripList = ref.watch(_tripsProvider);
    // Lần đọc gần nhất lỗi thì không dùng danh sách cũ; đổi phiên (`isReloading`) thì không giữ chuyến của người trước.
    final tripsFailure = tripList.isLoading ? null : tripList.error;
    final trips = tripList.hasError || tripList.isReloading ? null : tripList.value?.items;
    final shares = ref.watch(myTripSharesProvider);
    final levels = shares.isLoading || shares.hasError ? null : shares.value;
    final visited = [
      for (final t in trips ?? const <TripSummary>[])
        if (t.phase == TripPhase.ongoing || t.phase == TripPhase.past) t,
    ];
    final profile = ref.watch(myProfileControllerProvider);
    // Bài check-in đọc theo mã tài khoản nên chờ hồ sơ. Hồ sơ đọc lại (cùng tài khoản) thì giữ mã, không đọc lại bài.
    final accountId = profile.hasError || profile.isReloading ? null : profile.value?.accountId;
    final checkinPage = accountId == null ? null : ref.watch(personCheckinsProvider(accountId));
    final checkinPart = checkinPage ?? profile;
    final checkinsFailure = checkinPart.isLoading ? null : checkinPart.error;
    // Như phần chuyến: lỗi thì không dùng danh sách cũ. Đổi tài khoản thì đổi mã nên không giữ bài của người trước.
    final checkins = checkinPage == null || checkinPage.hasError ? null : checkinPage.value;
    final cities = visitedCities(checkins?.items ?? const [], visited);
    final avatar = ref.watch(avatarControllerProvider);
    ref.listen(avatarControllerProvider, _onAvatar);
    final loaded = profile.value;
    final name = loaded == null ? null : (loaded.displayName ?? L10n.meUnnamed);

    final content = ListView(
      padding: EdgeInsets.only(
        bottom: widget.showNav
            ? AppMetrics.bottomNav + AskLaCaButton.clearance + MediaQuery.viewPaddingOf(context).bottom
            : AppSpace.s5,
      ),
      children: [
        _Header(
          name: name,
          username: loaded?.username,
          onSaved: () => _openSaved(context),
          onWallet: () => _notBuilt(context),
          onSettings: () => _openSettings(context),
        ),
        ...profile.when(
          // Thử lại sau lỗi phải hiện đang tải, không giữ câu lỗi cũ trong lúc đọc lại.
          skipLoadingOnRefresh: false,
          data: (p) => _profileSection(context, p, avatar),
          loading: () => const [StateView.loading()],
          error: (error, _) => [
            StateView.failure(error, onRetry: () => ref.read(myProfileControllerProvider.notifier).retry()),
          ],
        ),
        if (cities.isNotEmpty) ...[
          AppSection(title: L10n.meBeenTo(cities.length)),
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
                  onOpenBig: () => _openBigMap(context, cities, visited, checkins?.items ?? const []),
                  onCity: (group) => _openCity(context, group, visited, checkins?.items ?? const []),
                ),
              ),
            ),
          ),
        ],
        _Tabs(
          index: _tab,
          checkins: checkins?.total ?? 0,
          trips: trips?.length ?? 0,
          onSelect: (i) => setState(() => _tab = i),
        ),
        // Con trực tiếp của ListView để thẻ ảnh (tới 50 bài) chỉ dựng khi cuộn tới.
        ..._posts(
          accountId: accountId,
          checkins: checkins?.items,
          checkinsFailure: checkinsFailure,
          trips: trips,
          tripsFailure: tripsFailure,
          levels: levels,
        ),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      // Thanh nổi trên nội dung; đặt ở bottomNavigationBar để không trồi lên theo bàn phím (BUG-023).
      extendBody: true,
      bottomNavigationBar: widget.showNav
          ? AppTabBar(
              index: 4,
              onSelect: (i) {
                if (i == 4) return;
                Navigator.of(context).pop();
              },
            )
          : null,
      floatingActionButton: widget.showNav ? const AskLaCaButton() : null,
      floatingActionButtonLocation: AskLaCaButton.location,
      body: SafeArea(bottom: false, child: content),
    );
  }

  /// Danh sách của thẻ đang chọn. [accountId], [checkins], [trips] là `null` khi chưa đọc được: đang tải, hoặc lỗi thì có
  /// câu lỗi đi kèm. [levels] là mức xem theo mã chuyến.
  List<Widget> _posts({
    required String? accountId,
    required List<CheckinPost>? checkins,
    required Object? checkinsFailure,
    required List<TripSummary>? trips,
    required Object? tripsFailure,
    required Map<String, ShareLevel?>? levels,
  }) {
    final checkinRows = [
      if (checkinsFailure != null)
        StateView.failure(
          checkinsFailure,
          onRetry: () => accountId == null
              ? ref.read(myProfileControllerProvider.notifier).retry()
              : ref.invalidate(personCheckinsProvider(accountId)),
        )
      else if (checkins == null)
        const StateView.loading()
      else
        for (final post in checkins) PostCard(key: ValueKey(post.id), post: post),
    ];
    final tripRows = [
      if (tripsFailure != null)
        StateView.failure(tripsFailure, onRetry: () => ref.invalidate(_tripsProvider))
      else if (trips == null)
        const StateView.loading()
      else
        for (final t in trips)
          TripCard(
            key: ValueKey(t.id),
            trip: t,
            // Chỉ Trưởng nhóm đổi được ai xem chuyến: vai trò khác không có nút.
            level: t.myRole.canManageTrip ? _levelOf(t.id, levels) : null,
            onOpen: () => _openTrip(t),
            onPrivacy: () => _openShare(t),
          ),
    ];
    Widget invite(String title) => _Empty(
          title: title,
          body: L10n.meEmptyTripsBody,
          action: L10n.homePlan,
          icon: Icons.auto_awesome,
          onTap: () => _leaveThenReload(ref.read(communityNavigatorProvider).openCreateTrip(context)),
        );
    const gap = SizedBox(height: AppSpace.s2);
    if (_tab == 1) {
      if (checkinRows.isNotEmpty) return [gap, ...checkinRows];
      return [
        _Empty(
          title: L10n.meEmptyCheckinTitle,
          body: L10n.meEmptyCheckinBody,
          action: L10n.meCheckin,
          icon: Icons.photo_camera_outlined,
          onTap: () => _leaveThenReload(openCheckinFlow(context)),
        ),
      ];
    }
    if (_tab == 2) return tripRows.isEmpty ? [invite(L10n.meEmptyTripsTitle)] : [gap, ...tripRows];
    if (checkinRows.isEmpty && tripRows.isEmpty) return [invite(L10n.meEmptyAllTitle)];
    return [
      gap,
      // Hồ sơ còn chờ hoặc lỗi thì đầu trang đã báo, không lặp ở đây.
      if (accountId != null) ...checkinRows,
      ...tripRows,
      // Chưa biết có check-in hay không nên chỉ nói về chuyến.
      if (checkinsFailure != null && tripRows.isEmpty) invite(L10n.meEmptyTripsTitle),
    ];
  }

  /// Chuyến không có trong danh sách chia sẻ là Riêng tư; `null` là chưa biết.
  static ShareLevel? _levelOf(String tripId, Map<String, ShareLevel?>? levels) => switch (levels) {
    null => null,
    final known => known.containsKey(tripId) ? known[tripId] : ShareLevel.private,
  };

  /// Thành phố đã tới: nơi của bài check-in, rồi điểm đến của [visited] (chuyến đang đi, đã đi). Nơi không có toạ độ thì
  /// bỏ qua (AC-KP-68.3); "TP.HCM" và "Hồ Chí Minh" là một, ghi theo tên gặp trước.
  static List<VisitedCity> visitedCities(List<CheckinPost> checkins, List<TripSummary> visited) {
    final map = <String, VisitedCity>{};
    void add(String name) {
      final spot = DestinationCatalog.find(name);
      if (spot == null || !spot.hasCoords) return;
      map.putIfAbsent(
        spot.name,
        () => VisitedCity(
          name: name,
          lat: spot.lat!,
          lng: spot.lng!,
          photo: DestinationCatalog.coverFor(name),
        ),
      );
    }

    for (final checkin in checkins) {
      if (checkin.place.destinationName case final city?) add(city);
    }
    for (final trip in visited) {
      for (final d in trip.destinations ?? const <TripDestinationRef>[]) {
        add(d.name);
      }
    }
    return map.values.toList();
  }

  /// Khớp thành phố theo tên trong danh mục, như [visitedCities].
  static String _cityKey(String name) => DestinationCatalog.find(name)?.name ?? name;

  void _notBuilt(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.meNotBuilt)));
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
  }

  /// Phần hồ sơ khi đã đọc xong: ảnh và giới thiệu, hai số theo dõi (ẩn khi máy chủ không trả số), nút Sửa hồ sơ.
  List<Widget> _profileSection(BuildContext context, MyProfile p, AvatarState avatar) {
    final bio = p.bio ?? '';
    final followers = p.followerCount;
    final following = p.followingCount;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            MeAvatar(
              imageUrl: p.avatar?.url,
              working: avatar is AvatarWorking ? avatar : null,
              onTap: avatarTap(ref, avatar, _openPhoto),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: bio.isNotEmpty ? _Bio(bio: bio) : _AddBio(onTap: () => _openEdit(context, p)),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: AvatarStatusLine(onPickOther: _openPhoto),
      ),
      // Hai số chỉ hiện khi có cả hai.
      if (followers != null && following != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Row(
            children: [
              Flexible(
                child: _FollowerCount(
                  count: followers,
                  label: L10n.meFollowersUnit,
                  onTap: () => _openFollowList(p.accountId, FollowListKind.followers),
                ),
              ),
              const SizedBox(width: 20),
              Flexible(
                child: _FollowerCount(
                  count: following,
                  label: L10n.meFollowingUnit,
                  onTap: () => _openFollowList(p.accountId, FollowListKind.following),
                ),
              ),
            ],
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
        child: SizedBox(
          width: double.infinity,
          child: AppButton(
            label: L10n.meEdit,
            icon: Icons.edit_outlined,
            variant: AppButtonVariant.tonal,
            onPressed: () => _openEdit(context, p),
          ),
        ),
      ),
    ];
  }

  Future<void> _openEdit(BuildContext context, MyProfile profile) async {
    final messenger = ScaffoldMessenger.of(context);
    _hideAvatarSnack();
    _editing = true;
    await showAppSheet<void>(
      context: context,
      child: EditSheet(
        profile: profile,
        onSaved: (_) => messenger.showSnackBar(const SnackBar(content: Text(L10n.meProfileSaved))),
      ),
    );
    _editing = false;
  }

  /// Tấm người theo dõi, đang theo dõi; chạm một người thì đóng tấm rồi mở RD-08. Từ lần mở đầu, máy chủ nhận lệnh theo
  /// dõi hoặc chặn nào, kể cả gửi từ RD-08, thì hai số đọc lại (TASK-183 FR-T183-6).
  Future<void> _openFollowList(String accountId, FollowListKind kind) async {
    _followWrites ??= ref.listenManual(communityInteractionsProvider.select((s) => s.followRevision), (before, now) {
      // Hết phiên thì số này về 0: không phải lệnh mới.
      if (now > (before ?? 0)) ref.read(myProfileControllerProvider.notifier).refreshCounts();
    });
    final person = await showFollowersSheet(context, accountId: accountId, kind: kind);
    if (person == null || !mounted) return;
    await ref.read(communityNavigatorProvider).openPerson(context, person);
  }

  Future<void> _openPhoto() => showPhotoSheet(context, ref);

  /// Thông báo đổi ảnh sống theo `AvatarChanged`: hết hạn hoặc bắt đầu việc ảnh khác thì ẩn. Đang mở tấm Sửa hồ sơ thì
  /// kết quả hiện trong tấm (TASK-169 §4).
  void _onAvatar(AvatarState? before, AvatarState now) {
    if (before is AvatarChanged) _hideAvatarSnack();
    if (now is! AvatarChanged || _editing) return;
    // Bỏ hẳn các thông báo khác: xếp sau chúng thì tới lượt hiện đã hết hạn hoàn tác, và `close()` chỉ ẩn được thông
    // báo đang đứng đầu.
    final messenger = ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..removeCurrentSnackBar();
    _messenger = messenger;
    final snack = _avatarSnack = messenger.showSnackBar(SnackBar(
      content: Text(now.removed ? context.l10n.avatarRemoved : L10n.mePhotoChanged),
      duration: avatarNoticeDuration,
      // Có nút thì Flutter mặc định giữ mãi.
      persist: false,
      action: SnackBarAction(label: L10n.meUndo, onPressed: ref.read(avatarControllerProvider.notifier).undo),
    ));
    snack.closed.whenComplete(() {
      if (_avatarSnack == snack) _avatarSnack = null;
    });
  }

  void _hideAvatarSnack() {
    // Cả app bị gỡ (đăng xuất, đóng app) thì messenger mất trước, không còn gì để ẩn.
    if (_messenger?.mounted ?? false) _avatarSnack?.close();
    _avatarSnack = null;
  }

  Future<void> _openCity(
    BuildContext context,
    List<VisitedCity> group,
    List<TripSummary> visited,
    List<CheckinPost> checkins,
  ) async {
    final keys = {for (final c in group) _cityKey(c.name)};
    await showAppSheet<void>(
      context: context,
      child: CitySheet(
        cities: group,
        trips: [
          for (final t in visited)
            if (t.destinations?.any((d) => keys.contains(_cityKey(d.name))) ?? false) t,
        ],
        checkins: [
          for (final c in checkins)
            if (c.place.destinationName case final city? when keys.contains(_cityKey(city))) c,
        ],
        onOpenTrip: (trip) {
          Navigator.of(context).pop();
          _openTrip(trip);
        },
        onOpenCheckin: (post) {
          Navigator.of(context).pop();
          ref.read(communityNavigatorProvider).openPost(context, post);
        },
      ),
    );
  }

  void _openTrip(TripSummary trip) =>
      _leaveThenReload(ref.read(communityNavigatorProvider).openTripSummary(context, trip));

  /// Màn vừa mở có thể sửa, xoá, tạo chuyến hoặc đổi mức xem: quay về thì đọc lại.
  Future<void> _leaveThenReload(Future<void> closed) async {
    await closed;
    // Hết phiên thì mọi màn cùng đóng: trang này còn trượt ra nhưng không phải người dùng quay lại (BUG-041).
    if (!mounted || LaunchScope.maybeOf(context)?.store.signedIn == false) return;
    ref
      ..invalidate(_tripsProvider)
      ..invalidate(myTripSharesProvider);
  }

  /// Tấm Chia sẻ chuyến đi (RD-14).
  Future<void> _openShare(TripSummary trip) async {
    final exit = await showShareTripSheet(context, trip);
    if (!mounted) return;
    ref.invalidate(myTripSharesProvider);
    if (exit != ShareSheetExit.tripGone) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.tripNotFound)));
    ref.invalidate(_tripsProvider);
  }

  void _openBigMap(
    BuildContext context,
    List<VisitedCity> cities,
    List<TripSummary> visited,
    List<CheckinPost> checkins,
  ) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BigMapScreen(
        cities: cities,
        onCity: (group) => _openCity(context, group, visited, checkins),
      ),
    ));
  }

  void _openSaved(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SavedScreen()));
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.name,
    required this.username,
    required this.onSaved,
    required this.onWallet,
    required this.onSettings,
  });

  /// `null` khi hồ sơ chưa đọc xong hoặc đọc lỗi: chưa hiện tên nào, không hiện tên mẫu.
  final String? name;

  /// `null` khi chưa đặt tên người dùng: ẩn dòng "@…".
  final String? username;
  final VoidCallback onSaved;
  final VoidCallback onWallet;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 38, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineXs.copyWith(letterSpacing: -0.5),
                ),
                if (username != null)
                  Text('@$username', style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          AppIconButton(icon: Icons.bookmark_border, label: L10n.meSaved, onPressed: onSaved),
          AppIconButton(icon: Icons.account_balance_wallet_outlined, label: L10n.meWallet, onPressed: onWallet),
          AppIconButton(icon: Icons.settings_outlined, label: L10n.meSettings, onPressed: onSettings),
        ],
      ),
    );
  }
}

/// Giới thiệu ngắn. Instagram, Facebook chưa có trong contract nên chưa hiện (TASK-016 Q1).
class _Bio extends StatelessWidget {
  const _Bio({required this.bio});

  final String bio;

  @override
  Widget build(BuildContext context) {
    return Text(bio, style: AppTypography.body.copyWith(color: AppColors.textPrimary));
  }
}

class _AddBio extends StatelessWidget {
  const _AddBio({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      // Chiều cao tối thiểu 48 cho vùng chạm, không cố định: câu dài hơn một dòng phải hiện đủ.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            L10n.meAddBio,
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}

class _FollowerCount extends StatelessWidget {
  const _FollowerCount({required this.count, required this.label, required this.onTap});

  final int count;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    '$count $label',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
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

class _Tabs extends StatelessWidget {
  const _Tabs({required this.index, required this.checkins, required this.trips, required this.onSelect});

  final int index;
  final int checkins;
  final int trips;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final labels = [
      L10n.meTabAll,
      checkins > 0 ? '${L10n.meTabCheckin} $checkins' : L10n.meTabCheckin,
      trips > 0 ? '${L10n.meTabTrips} $trips' : L10n.meTabTrips,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Padding(
                padding: EdgeInsets.only(right: i == labels.length - 1 ? 0 : 22),
                child: Semantics(
                  selected: i == index,
                  button: true,
                  child: InkWell(
                    onTap: () => onSelect(i),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: i == index
                            ? Border(bottom: BorderSide(color: AppColors.textPrimary, width: 3))
                            : null,
                      ),
                      child: Text(
                        labels[i],
                        style: AppTypography.bodyLg.copyWith(
                          fontWeight: FontWeight.w700,
                          color: i == index ? AppColors.textPrimary : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({
    required this.title,
    required this.body,
    required this.action,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String body;
  final String action;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 36, 32, 0),
      child: Column(
        children: [
          const AppMascot(size: 96),
          const SizedBox(height: AppSpace.s3),
          Text(title, textAlign: TextAlign.center, style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpace.s1),
          Text(body, textAlign: TextAlign.center, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpace.s3),
          AppButton(label: action, icon: icon, onPressed: onTap),
        ],
      ),
    );
  }
}
