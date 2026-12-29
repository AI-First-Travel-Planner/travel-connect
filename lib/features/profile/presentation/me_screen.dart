import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../app/shell/app_bottom_nav.dart';
import '../../../core/data/destination_catalog.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/me_content.dart';
import '../../../core/models/me_profile.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../expenses/presentation/rd22/rd22_wallet_screen.dart';
import '../../community/presentation/rd03_list_screen.dart';
import '../../community/presentation/rd50/rd50_flow.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../trip_create/presentation/trip_info_screen.dart';
import 'big_map_screen.dart';
import 'saved_screen.dart';
import 'settings_screen.dart';
import 'sheets/city_sheet.dart';
import 'sheets/edit_sheet.dart';
import 'sheets/followers_sheet.dart';
import 'sheets/photo_sheet.dart';
import 'sheets/privacy_sheet.dart';
import 'widgets/checkin_card.dart';
import 'widgets/me_avatar.dart';
import 'widgets/trip_card.dart';
import 'widgets/visited_map.dart';

/// Trang cá nhân (RD-36): màn đầu của luồng 8 khi chạm tab Tài khoản.
///
/// Đầu màn có lối vào Đã lưu, Ví và Cài đặt; thân màn là hồ sơ của mình, bản đồ
/// thành phố đã tới, rồi bài check-in và chuyến đi theo ba tab. Các tấm sửa hồ
/// sơ, chọn ảnh đại diện, người theo dõi và thành phố mở ngay trên màn này.
/// Prototype: `spikes/design/man-36.js` (`SCREEN.me`).
class MeScreen extends StatefulWidget {
  const MeScreen({super.key, this.showNav = true});

  /// Hiện thanh điều hướng dưới của chính màn này. Khung app đã có thanh dưới
  /// thì tắt để không có hai thanh.
  final bool showNav;

  @override
  State<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends State<MeScreen> {
  int _tab = 0;

  /// Bài đã thích / đã lưu trong phiên xem; chưa có backend cho hai hành động này.
  final Set<String> _liked = {};
  final Set<String> _savedPosts = {};

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final me = state.me;
    final checkins = state.checkins;
    final trips = state.trips.reversed.toList();
    final cities = visitedCities(state);
    final hasBio = me.bio.isNotEmpty || me.instagram.isNotEmpty || me.facebook.isNotEmpty;

    final content = ListView(
      padding: EdgeInsets.only(bottom: (widget.showNav ? AppMetrics.bottomNav : 0) + AppSpace.s5),
      children: [
        _Header(
          name: me.name,
          username: me.username,
          onSaved: () => _openSaved(context),
          onWallet: () => Rd22WalletScreen.open(context),
          onSettings: () => _openSettings(context),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              MeAvatar(photo: me.photo, onTap: () => _openPhoto(context)),
              const SizedBox(width: 18),
              Expanded(
                child: hasBio ? _Bio(me: me) : _AddBio(onTap: () => _openEdit(context)),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Row(
            children: [
              Flexible(
                child: _FollowerCount(
                  count: me.followers.length,
                  label: L10n.meFollowersUnit,
                  onTap: () => _openFollowers(context, following: false),
                ),
              ),
              const SizedBox(width: 20),
              Flexible(
                child: _FollowerCount(
                  count: me.following.length,
                  label: L10n.meFollowingUnit,
                  onTap: () => _openFollowers(context, following: true),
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
              onPressed: () => _openEdit(context),
            ),
          ),
        ),
        if (cities.isNotEmpty) ...[
          AppSection(title: L10n.meBeenTo(cities.length)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            child: SizedBox(
              height: 320,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppShadows.card,
                ),
                child: VisitedMap(
                  cities: cities,
                  onOpenBig: () => _openBigMap(context, cities),
                  onCity: (group) => _openCity(context, group, state),
                ),
              ),
            ),
          ),
        ],
        _Tabs(
          index: _tab,
          checkins: checkins.length,
          trips: trips.length,
          onSelect: (i) => setState(() => _tab = i),
        ),
        _Body(
          tab: _tab,
          checkins: checkins,
          trips: trips,
          me: me,
          liked: _liked,
          saved: _savedPosts,
          onLike: (c) => setState(() => _liked.contains(c.id) ? _liked.remove(c.id) : _liked.add(c.id)),
          onSave: (c) => setState(() => _savedPosts.contains(c.id) ? _savedPosts.remove(c.id) : _savedPosts.add(c.id)),
          onOpenTrip: (trip) => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ItineraryScreen(trip: trip)),
          ),
          onPrivacy: (trip) => _openPrivacy(context, trip),
          onCreateTrip: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const TripInfoScreen()),
          ),
          onCheckin: () {
            Navigator.of(context).pop();
            _openCheckin(context, trips);
          },
        ),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: widget.showNav
            ? Stack(
                children: [
                  Positioned.fill(child: content),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: AppBottomNav(
                      index: 4,
                      onSelect: (i) {
                        if (i == 4) return;
                        if (i == 3) {
                          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Rd03ListScreen()));
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                      onCreate: () {
                        _openCheckin(context, trips);
                      },
                    ),
                  ),
                ],
              )
            : content,
      ),
    );
  }

  /// Thành phố đã tới: điểm đến của các chuyến và thành phố của bài check-in,
  /// theo thứ tự gần đây (như `been36` của prototype).
  static List<VisitedCity> visitedCities(AppState state) {
    final map = <String, VisitedCity>{};
    void add(String name, String? photo) {
      final spot = DestinationCatalog.find(name);
      if (spot == null || !spot.hasCoords) return;
      map.putIfAbsent(
        name,
        () => VisitedCity(
          name: name,
          lat: spot.lat!,
          lng: spot.lng!,
          photo: photo ?? DestinationCatalog.coverFor(name),
        ),
      );
    }

    for (final checkin in state.checkins) {
      if (checkin.city != null) add(checkin.city!, checkin.photo);
    }
    for (final trip in state.trips.reversed) {
      for (final d in trip.destinations) {
        add(d.name, null);
      }
    }
    return map.values.toList();
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
  }

  Future<void> _openEdit(BuildContext context) async {
    final state = AppScope.read(context);
    await showAppSheet<void>(
      context: context,
      child: EditSheet(
        profile: state.me.copy(),
        onSave: (edited) {
          state.saveMe(edited);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.meProfileSaved)));
        },
      ),
    );
  }

  Future<void> _openPhoto(BuildContext context) async {
    final state = AppScope.read(context);
    await showAppSheet<void>(
      context: context,
      child: PhotoSheet(
        current: state.me.photo,
        onPick: (photo) {
          final before = state.me.photo;
          state.changeMePhoto(photo);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
              content: const Text(L10n.mePhotoChanged),
              action: SnackBarAction(label: L10n.meUndo, onPressed: () => state.changeMePhoto(before)),
            ));
        },
      ),
    );
  }

  Future<void> _openFollowers(BuildContext context, {required bool following}) async {
    final state = AppScope.read(context);
    await showAppSheet<void>(
      context: context,
      // Tấm đọc thẳng hồ sơ đang lưu: dựng lại mỗi khi theo dõi/bỏ theo dõi để
      // nhãn nút đổi ngay (như `folw36` vẽ lại tấm của prototype).
      child: AnimatedBuilder(
        animation: state,
        builder: (_, _) => FollowersSheet(
          following: following,
          profile: state.me,
          onToggle: state.toggleFollow,
        ),
      ),
    );
  }

  Future<void> _openCity(BuildContext context, List<VisitedCity> group, AppState state) async {
    final names = group.map((c) => c.name).toSet();
    await showAppSheet<void>(
      context: context,
      child: CitySheet(
        cities: group,
        trips: state.trips.where((t) => t.destinations.any((d) => names.contains(d.name))).toList(),
        checkins: state.checkins.where((c) => c.city != null && names.contains(c.city)).toList(),
        onOpenTrip: (trip) {
          Navigator.of(context).pop();
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItineraryScreen(trip: trip)));
        },
      ),
    );
  }

  Future<void> _openPrivacy(BuildContext context, Trip trip) async {
    final state = AppScope.read(context);
    await showAppSheet<void>(
      context: context,
      child: PrivacySheet(
        current: trip.see,
        city: trip.title,
        onPick: (see) => state.setTripPrivacy(trip, see),
      ),
    );
  }

  void _openBigMap(BuildContext context, List<VisitedCity> cities) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BigMapScreen(
        cities: cities,
        onCity: (group) => _openCity(context, group, AppScope.read(context)),
      ),
    ));
  }

  void _openSaved(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SavedScreen()));
  }

  void _openCheckin(BuildContext context, List<Trip> trips) {
    unawaited(Rd50Flow.open(context, trips: trips));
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

  final String name;
  final String username;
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
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineXs.copyWith(letterSpacing: -0.5),
                ),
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

class _Bio extends StatelessWidget {
  const _Bio({required this.me});

  final MeProfile me;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (me.bio.isNotEmpty)
          Text(me.bio, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
        if (me.instagram.isNotEmpty || me.facebook.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              children: [
                if (me.instagram.isNotEmpty)
                  IconButton(
                    onPressed: () => _open(context, L10n.meInstagram),
                    tooltip: L10n.meOpenProfileLink(L10n.meInstagram),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.camera_alt_outlined),
                    color: AppColors.primary,
                  ),
                if (me.facebook.isNotEmpty)
                  IconButton(
                    onPressed: () => _open(context, L10n.meFacebook),
                    tooltip: L10n.meOpenProfileLink(L10n.meFacebook),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.facebook),
                    color: AppColors.primary,
                  ),
              ],
            ),
          ),
      ],
    );
  }


  void _open(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L10n.meOpening(label))));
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
      child: SizedBox(
        height: 48,
        child: Text(
          L10n.meAddBio,
          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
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
    return InkWell(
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

class _Body extends StatelessWidget {
  const _Body({
    required this.tab,
    required this.checkins,
    required this.trips,
    required this.me,
    required this.liked,
    required this.saved,
    required this.onLike,
    required this.onSave,
    required this.onOpenTrip,
    required this.onPrivacy,
    required this.onCreateTrip,
    required this.onCheckin,
  });

  final int tab;
  final List<Checkin> checkins;
  final List<Trip> trips;
  final MeProfile me;
  final Set<String> liked;
  final Set<String> saved;
  final ValueChanged<Checkin> onLike;
  final ValueChanged<Checkin> onSave;
  final ValueChanged<Trip> onOpenTrip;
  final ValueChanged<Trip> onPrivacy;
  final VoidCallback onCreateTrip;
  final VoidCallback onCheckin;

  @override
  Widget build(BuildContext context) {
    final checkinCards = [
      for (final c in checkins)
        CheckinCard(
          key: ValueKey(c.id),
          checkin: c,
          avatarPhoto: me.photo,
          avatarName: me.name,
          liked: liked.contains(c.id),
          saved: saved.contains(c.id),
          onLike: () => onLike(c),
          onSave: () => onSave(c),
        ),
    ];
    final tripCards = [
      for (final t in trips) TripCard(trip: t, onOpen: () => onOpenTrip(t), onPrivacy: () => onPrivacy(t)),
    ];
    final list = switch (tab) {
      1 => checkinCards,
      2 => tripCards,
      _ => [...checkinCards, ...tripCards],
    };
    if (list.isEmpty) {
      final (title, body) = switch (tab) {
        1 => (L10n.meEmptyCheckinTitle, L10n.meEmptyCheckinBody),
        2 => (L10n.meEmptyTripsTitle, L10n.meEmptyTripsBody),
        _ => (L10n.meEmptyAllTitle, L10n.meEmptyAllBody),
      };
      return _Empty(
        title: title,
        body: body,
        action: tab == 2 ? L10n.homePlan : L10n.meCheckin,
        icon: tab == 2 ? Icons.auto_awesome : Icons.photo_camera_outlined,
        onTap: tab == 2 ? onCreateTrip : onCheckin,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s2),
      child: Column(children: list),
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
