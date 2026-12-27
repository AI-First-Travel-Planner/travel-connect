import 'package:flutter/material.dart';

import '../core/l10n/l10n_context.dart';
import '../core/l10n/strings.dart';
import '../core/shared/community/domain/community_models.dart';
import '../core/shared/community/domain/community_navigator.dart';
import '../features/people/presentation/person_screen.dart';
import '../features/place/presentation/place_detail_screen.dart';
import '../features/post/presentation/post_screen.dart';
import '../features/post/presentation/post_sheets.dart';
import '../features/profile/presentation/me_screen.dart';
import '../features/shared_trip/presentation/shared_trip_screen.dart';
import '../features/trip_create/presentation/trip_info_screen.dart';
import '../features/trips/presentation/trips_screen.dart';
import 'shell/placeholder_screen.dart';

/// Nối các màn cộng đồng với nhau. Dựng xong màn nào còn chờ thì đổi dòng của màn đó ở đây.
class AppCommunityNavigator implements CommunityNavigator {
  const AppCommunityNavigator();

  Future<void> _push(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Future<void> openPost(BuildContext context, FeedPost post) => switch (post) {
        SharedTripPost() => openSharedTrip(context, post.id),
        CheckinPost() => _push(context, PostScreen(postId: post.id)),
      };

  @override
  Future<void> openComments(BuildContext context, FeedPost post) => showCommentsSheet(context, post);

  @override
  Future<void> openSend(BuildContext context, String postId) => showSendSheet(context, postId);

  @override
  Future<void> openPerson(BuildContext context, String accountId, {bool isMe = false}) =>
      _push(context, isMe ? const MeScreen() : PersonScreen(accountId: accountId));

  @override
  Future<void> openSharedTrip(BuildContext context, String sharedTripId) =>
      _push(context, SharedTripScreen(sharedTripId: sharedTripId));

  @override
  Future<void> openMyTrips(BuildContext context) => _push(context, const TripsScreen());

  // Mã chuyến của dữ liệu mẫu không có trên máy chủ nên tạm mở danh sách. Nối máy chủ xong thì đổi sang
  // `ItineraryScreen.server(tripId: tripId)`.
  @override
  Future<void> openMyTrip(BuildContext context, String tripId) => openMyTrips(context);

  @override
  Future<void> openCreateTrip(BuildContext context) => _push(context, const TripInfoScreen());

  @override
  Future<void> openPlace(BuildContext context, {required String placeId, required String name}) =>
      _push(context, PlaceDetailScreen(placeId: placeId, initialName: name));

  @override
  Future<void> openExploreMap(BuildContext context) =>
      _push(context, PlaceholderScreen(code: 'RD-02', title: context.l10n.exploreTitle));

  @override
  Future<void> openSearch(BuildContext context) =>
      _push(context, PlaceholderScreen(code: 'RD-04', title: context.l10n.exploreTitle));

  @override
  Future<void> openChat(BuildContext context, String accountId) =>
      _push(context, const PlaceholderScreen(code: 'RD-03', title: L10n.navSocial));

  @override
  Future<void> openTripVideo(BuildContext context, String sharedTripId) =>
      _push(context, PlaceholderScreen(code: 'RD-15', title: context.l10n.sharedTripTitle));

  @override
  Future<void> openTripMap(BuildContext context, String sharedTripId) =>
      _push(context, PlaceholderScreen(code: 'RD-56', title: context.l10n.sharedTripTitle));
}
