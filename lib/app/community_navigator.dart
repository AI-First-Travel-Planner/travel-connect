import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design_system/tokens/app_icons.dart';
import '../core/l10n/l10n_context.dart';
import '../core/l10n/strings.dart';
import '../core/shared/assistant_proposal/domain/partial_trip.dart';
import '../core/shared/assistant_proposal/domain/planned_trip.dart';
import '../core/shared/community/domain/community_models.dart';
import '../core/shared/community/domain/community_navigator.dart';
import '../core/shared/community/presentation/community_widgets.dart';
import '../core/shared/home_prompt/home_prompt_provider.dart';
import '../core/shared/saved/domain/saved_models.dart';
import '../core/shared/trip_list/domain/trip_manage.dart';
import '../core/widgets/app_widgets.dart';
import '../features/assistant/presentation/assistant_screen.dart';
import '../features/chat/domain/chat_repository.dart';
import '../features/chat/presentation/chat_list_screen.dart';
import '../features/chat/presentation/chat_thread_screen.dart';
import '../features/chat/presentation/widgets/share_sheet.dart';
import '../features/chat/state/chat_list_controller.dart';
import '../features/chat/state/chat_thread_controller.dart';
import '../features/checkin/presentation/my_checkin_actions.dart';
import '../features/explore/presentation/explore_screen.dart';
import '../features/explore_map/presentation/explore_map_screen.dart';
import '../features/itinerary/presentation/itinerary_screen.dart';
import '../features/map/presentation/trip_map_screen.dart';
import '../features/people/presentation/find_person_screen.dart';
import '../features/people/presentation/person_screen.dart';
import '../features/place/presentation/place_detail_screen.dart';
import '../features/post/presentation/post_screen.dart';
import '../features/post/presentation/post_sheets.dart';
import '../features/profile/presentation/me_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/search/state/search_controller.dart';
import '../features/share/presentation/my_post_actions.dart';
import '../features/share/state/trip_share_controller.dart';
import '../features/shared_trip/presentation/shared_trip_screen.dart';
import '../features/tour/presentation/tour_detail_screen.dart';
import '../features/trip_collab/presentation/join_trip_screen.dart';
import '../features/trip_collab/presentation/trip_members_screen.dart';
import '../features/trip_create/domain/trip_patch_builder.dart';
import '../features/trip_create/presentation/home_screen.dart';
import '../features/trip_create/presentation/trip_info_screen.dart';
import '../features/trip_recap/presentation/recap_screen.dart';
import '../features/trips/presentation/trips_screen.dart';
import 'app.dart' show AppTripSource;
import 'app_state.dart';
import 'shell/placeholder_screen.dart';
import 'trip_assistant_screen.dart';

/// Nối các màn cộng đồng với nhau. Dựng xong màn nào còn chờ thì đổi dòng của màn đó ở đây.
class AppCommunityNavigator implements CommunityNavigator {
  const AppCommunityNavigator();

  Future<void> _push(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Future<void> openPost(BuildContext context, FeedPost post) => switch (post) {
        SharedTripPost() => openSharedTrip(context, post.id),
        CheckinPost() => openCheckin(context, post.id),
      };

  @override
  Future<void> openComments(BuildContext context, FeedPost post) => showCommentsSheet(context, post);

  @override
  Future<void> openSend(BuildContext context, String postId) async {
    // Bản prod chưa gắn cổng trò chuyện (TASK-135).
    if (!canOpenTripChat(context)) return showCommunitySnack(context, context.l10n.communityUnsupported);
    await showShareSheet(context, SharePost(postId));
  }

  @override
  Future<void> openSendPlace(BuildContext context, SavedPlace place) =>
      showShareSheet(context, SharePlace(place.id), place: place);

  @override
  Future<void> openPerson(BuildContext context, String accountId, {bool isMe = false}) =>
      _push(context, isMe ? const MeScreen() : PersonScreen(accountId: accountId));

  @override
  Future<void> openSharedTrip(BuildContext context, String sharedTripId, {bool use = false}) =>
      _push(context, SharedTripScreen(sharedTripId: sharedTripId, openUse: use));

  @override
  bool canEditSharedTrip(BuildContext context) => _hasPublicLevel(context);

  @override
  Future<void> openSharedTripEditor(BuildContext context, String sharedTripId) => openMyPostEditor(
        context,
        source: AppTripSource.of(AppScope.read(context)),
        sharedTripId: sharedTripId,
      );

  @override
  Future<void> openSharedTripAudience(BuildContext context, String sharedTripId) => showMyPostAudience(
        context,
        source: AppTripSource.of(AppScope.read(context)),
        sharedTripId: sharedTripId,
      );

  @override
  Future<void> openSharedTripItinerary(BuildContext context, String sharedTripId) => openMyPostTrip(
        context,
        source: AppTripSource.of(AppScope.read(context)),
        sharedTripId: sharedTripId,
        screenOf: tripSummaryScreen,
      );

  @override
  Future<void> openExplore(BuildContext context) => Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const ExploreScreen()),
        (route) => route.isFirst,
      );

  @override
  Future<void> openMyTrips(BuildContext context) => _push(context, const TripsScreen());

  @override
  Future<void> openMyTrip(BuildContext context, String tripId) =>
      _push(context, ItineraryScreen.server(tripId: tripId));

  @override
  Future<void> openTripMembers(BuildContext context, String tripId, {String? title}) =>
      _push(context, TripMembersScreen(tripId: tripId, title: title));

  @override
  Future<void> openJoinTrip(BuildContext context) => _push(context, const JoinTripScreen());

  @override
  bool canOpenTripChat(BuildContext context) =>
      ProviderScope.containerOf(context, listen: false).read(chatThreadRepositoryProvider) != null;

  @override
  Future<void> openTripChat(BuildContext context, String tripId) => _push(context, ChatThreadScreen.trip(tripId));

  @override
  Future<void> openTripSummary(BuildContext context, TripSummary trip) => _push(context, tripSummaryScreen(trip));

  @override
  Future<void> openHomeWithPrompt(BuildContext context, String prompt) async {
    ProviderScope.containerOf(context, listen: false).read(homePromptProvider.notifier).set(prompt);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Future<void> openCreateTrip(BuildContext context) => _push(context, const TripInfoScreen());

  @override
  Future<void> openTripAssistant(BuildContext context, String tripId, {String? destinationName, String? tripName}) =>
      _push(context, TripAssistantScreen(tripId: tripId, destinationName: destinationName, tripName: tripName));

  @override
  Future<void> openPlannedTrip(BuildContext context, PlannedTrip plan) =>
      _push(context, TripInfoScreen(initialDraft: draftFromPlannedTrip(plan), fromLaCa: true));

  @override
  Future<void> openPartialTrip(BuildContext context, PartialTrip trip) =>
      _push(context, TripInfoScreen(initialDraft: draftFromPartialTrip(trip)));

  @override
  Future<void> openPlace(BuildContext context, {required String placeId, required String name}) =>
      _push(context, PlaceDetailScreen(placeId: placeId, initialName: name));

  @override
  Future<void> openExploreMap(BuildContext context) =>
      _push(context, ExploreMapScreen(source: AppTripSource.of(AppScope.read(context))));

  @override
  Future<void> openSearch(BuildContext context) {
    // Bản prod chưa gắn cổng tìm nên vẫn là màn chờ (TASK-125).
    final ready = ProviderScope.containerOf(context, listen: false).read(searchRepositoryProvider) != null;
    return _push(
      context,
      ready ? const SearchScreen() : PlaceholderScreen(code: 'RD-04', title: context.l10n.exploreTitle),
    );
  }

  @override
  Future<void> openChat(BuildContext context, String accountId) {
    // Bản prod chưa gắn cổng trò chuyện nên vẫn là màn chờ (TASK-136).
    final ready = ProviderScope.containerOf(context, listen: false).read(chatThreadRepositoryProvider) != null;
    return _push(
      context,
      ready
          ? ChatThreadScreen(accountId: accountId)
          : const PlaceholderScreen(code: 'RD-03', title: L10n.navSocial),
    );
  }

  @override
  Future<void> openChats(BuildContext context) {
    // Bản prod chưa gắn cổng trò chuyện nên vẫn là màn chờ (TASK-135).
    final ready = ProviderScope.containerOf(context, listen: false).read(chatRepositoryProvider) != null;
    return _push(
      context,
      ready
          ? const ChatListScreen()
          : PlaceholderScreen(
              code: 'RD-03',
              title: L10n.navSocial,
              actions: [
                Builder(
                  builder: (context) => AppIconButton(
                    icon: AppIcons.users,
                    label: context.l10n.findPersonTitle,
                    onPressed: () => openFindPerson(context),
                  ),
                ),
              ],
            ),
    );
  }

  @override
  Future<void> openFindPerson(BuildContext context) => _push(context, const FindPersonScreen());

  @override
  Future<void> openAssistant(BuildContext context) => _push(context, const AssistantScreen());

  @override
  Future<void> openTripVideo(BuildContext context, String sharedTripId) =>
      _push(context, SharedRecapScreen(sharedTripId: sharedTripId));

  @override
  Future<void> openTripMap(BuildContext context, String sharedTripId) => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => TripMapScreen.shared(
            sharedTripId: sharedTripId,
            onOpenPlace: (placeId, name) => openPlace(context, placeId: placeId, name: name),
          ),
        ),
      );

  @override
  Future<void> openCheckin(BuildContext context, String postId) => _push(context, PostScreen(postId: postId));

  @override
  Future<void> openCheckinEditor(BuildContext context, CheckinPost post) =>
      editMyCheckin(context, post, canPostPublicly: _hasPublicLevel(context));

  @override
  Future<void> changeCheckinAudience(BuildContext context, CheckinPost post) =>
      changeMyCheckinAudience(context, post, canPostPublicly: _hasPublicLevel(context));

  @override
  Future<void> attachCheckinTrip(BuildContext context, CheckinPost post) => attachMyCheckin(context, post);

  @override
  Future<void> detachCheckinTrip(BuildContext context, CheckinPost post) => detachMyCheckin(context, post);

  @override
  Future<bool> deleteCheckin(BuildContext context, CheckinPost post) => deleteMyCheckin(context, post);

  bool _hasPublicLevel(BuildContext context) =>
      ProviderScope.containerOf(context, listen: false).read(shareLevelsEnabledProvider);

  @override
  Future<void> openTour(BuildContext context, String tourId) => _push(context, TourDetailScreen(tourId: tourId));

  @override
  Future<void> openEvent(BuildContext context, String eventId) =>
      _push(context, PlaceholderScreen(code: 'RD-25', title: context.l10n.searchType('event')));

  @override
  Future<void> openContribution(BuildContext context) =>
      _push(context, PlaceholderScreen(code: 'RD-42', title: context.l10n.searchContribute));
}
