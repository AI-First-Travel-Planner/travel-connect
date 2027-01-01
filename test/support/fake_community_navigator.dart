import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:travel_connect/core/shared/assistant_proposal/domain/partial_trip.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/planned_trip.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/domain/community_navigator.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/saved/domain/saved_models.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';

/// Ghi lại đường đi thay vì mở màn, vd `person:u-minh-anh`.
class FakeCommunityNavigator implements CommunityNavigator {
  final calls = <String>[];

  /// `placeId` của mỗi lần [openPlace], theo thứ tự.
  final placeIds = <String>[];

  /// Thông tin của mỗi lần [openPlannedTrip].
  final plans = <PlannedTrip>[];

  /// Thông tin của mỗi lần [openPartialTrip].
  final partials = <PartialTrip>[];

  /// Trả lời của [canEditSharedTrip], như cờ `SHARE_LEVELS_ENABLED`.
  bool canEdit = true;

  /// Trả lời của [canOpenTripChat], như bản có hay chưa gắn cổng trò chuyện.
  bool tripChatReady = false;

  /// Trả lời của [deleteCheckin].
  bool deletes = true;
  VoidCallback? onDelete;

  /// Màn, tấm mở từ bài chuyến đi của mình còn mở tới khi cổng này xong; `null` là đóng ngay.
  Completer<void>? ownTripGate;

  /// Chờ khi đang đổi người xem bài check-in.
  Completer<void>? audienceGate;

  Future<void> _log(String call) async => calls.add(call);

  Future<void> _own(String call) async {
    calls.add(call);
    await ownTripGate?.future;
  }

  @override
  Future<void> openPost(BuildContext context, FeedPost post) => _log('post:${post.id}');
  @override
  Future<void> openComments(BuildContext context, FeedPost post) => _log('comments:${post.id}');
  @override
  Future<void> openSend(BuildContext context, String postId) => _log('send:$postId');
  @override
  Future<void> openSendPlace(BuildContext context, SavedPlace place) => _log('send-place:${place.id}');
  @override
  Future<void> openPerson(BuildContext context, String accountId, {bool isMe = false}) =>
      _log(isMe ? 'me' : 'person:$accountId');
  @override
  Future<void> openSharedTrip(BuildContext context, String sharedTripId, {bool use = false}) =>
      _log(use ? 'use:$sharedTripId' : 'trip:$sharedTripId');
  @override
  bool canEditSharedTrip(BuildContext context) => canEdit;
  @override
  Future<void> openSharedTripEditor(BuildContext context, String sharedTripId) => _own('edit-post:$sharedTripId');
  @override
  Future<void> openSharedTripAudience(BuildContext context, String sharedTripId) => _own('audience:$sharedTripId');
  @override
  Future<void> openSharedTripItinerary(BuildContext context, String sharedTripId) => _own('itinerary:$sharedTripId');
  @override
  Future<void> openExplore(BuildContext context) => _log('explore');
  @override
  Future<void> openMyTrips(BuildContext context) => _log('my-trips');
  @override
  Future<void> openMyTrip(BuildContext context, String tripId) => _log('my-trip:$tripId');
  @override
  Future<void> openTripMembers(BuildContext context, String tripId, {String? title}) => _log('members:$tripId');
  @override
  Future<void> openJoinTrip(BuildContext context) => _log('join-trip');
  @override
  bool canOpenTripChat(BuildContext context) => tripChatReady;
  @override
  Future<void> openTripChat(BuildContext context, String tripId) => _log('trip-chat:$tripId');
  @override
  Future<void> openTripSummary(BuildContext context, TripSummary trip) => _log('trip-summary:${trip.id}');
  @override
  Future<void> openHomeWithPrompt(BuildContext context, String prompt) => _log('home:$prompt');
  @override
  Future<void> openCreateTrip(BuildContext context) => _log('create-trip');
  @override
  Future<void> openTripAssistant(BuildContext context, String tripId, {String? destinationName, String? tripName}) =>
      _log('trip-assistant:$tripId:$destinationName:$tripName');
  @override
  Future<void> openPlannedTrip(BuildContext context, PlannedTrip plan) {
    plans.add(plan);
    return _log('planned-trip');
  }

  @override
  Future<void> openPartialTrip(BuildContext context, PartialTrip trip) {
    partials.add(trip);
    return _log('partial-trip');
  }
  @override
  Future<void> openPlace(BuildContext context, {required String placeId, required String name}) {
    placeIds.add(placeId);
    return _log('place:$name');
  }
  @override
  Future<void> openExploreMap(BuildContext context) => _log('map');
  @override
  Future<void> openSearch(BuildContext context) => _log('search');
  @override
  Future<void> openChat(BuildContext context, String accountId) => _log('chat:$accountId');
  @override
  Future<void> openChats(BuildContext context) => _log('chats');
  @override
  Future<void> openFindPerson(BuildContext context) => _log('find-person');
  @override
  Future<void> openAssistant(BuildContext context) => _log('assistant');
  @override
  Future<void> openTripVideo(BuildContext context, String sharedTripId) => _log('video:$sharedTripId');
  @override
  Future<void> openTripMap(BuildContext context, String sharedTripId) => _log('trip-map:$sharedTripId');
  @override
  Future<void> openCheckin(BuildContext context, String postId) => _log('checkin:$postId');
  @override
  Future<void> openCheckinEditor(BuildContext context, CheckinPost post) => _log('edit-checkin:${post.id}');
  @override
  Future<void> changeCheckinAudience(BuildContext context, CheckinPost post) async {
    await _log('checkin-audience:${post.id}');
    await audienceGate?.future;
  }

  @override
  Future<void> attachCheckinTrip(BuildContext context, CheckinPost post) => _log('attach-trip:${post.id}');
  @override
  Future<void> detachCheckinTrip(BuildContext context, CheckinPost post) => _log('detach-trip:${post.id}');

  @override
  Future<bool> deleteCheckin(BuildContext context, CheckinPost post) async {
    await _log('delete-checkin:${post.id}');
    onDelete?.call();
    return deletes;
  }

  @override
  Future<void> openTour(BuildContext context, String tourId) => _log('tour:$tourId');
  @override
  Future<void> openEvent(BuildContext context, String eventId) => _log('event:$eventId');
  @override
  Future<void> openContribution(BuildContext context) => _log('contribution');
}

/// Gắn dữ liệu mẫu và đường đi giả cho test màn cộng đồng; truyền [repo] có `latency: Duration.zero`.
List<Override> communityOverrides(MockCommunityRepository repo, CommunityNavigator navigator) => [
      feedRepositoryProvider.overrideWithValue(repo),
      peopleRepositoryProvider.overrideWithValue(repo),
      commentRepositoryProvider.overrideWithValue(repo),
      safetyRepositoryProvider.overrideWithValue(repo),
      sharedTripRepositoryProvider.overrideWithValue(repo),
      communityNavigatorProvider.overrideWithValue(navigator),
    ];

ProviderContainer communityContainer(MockCommunityRepository repo) =>
    ProviderContainer(overrides: communityOverrides(repo, FakeCommunityNavigator()), retry: (_, _) => null);
