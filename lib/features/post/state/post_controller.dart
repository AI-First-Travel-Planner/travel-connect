import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/domain/community_repository.dart';
import '../../../core/shared/community/state/community_providers.dart';

T _unwrap<T>(Result<T> result) => switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };

Failure? _failureOf(Result<Object?> result) => switch (result) { Ok() => null, Err(:final failure) => failure };

final postProvider = FutureProvider.autoDispose.family<FeedPost, String>(
    (ref, postId) async => _unwrap(await ref.watch(feedRepositoryProvider).fetchPost(postId)));

/// `autoDispose`: mở lại tấm thì đọc lại, thấy được chuyến đã có nơi này.
final tripsForPlaceProvider = FutureProvider.autoDispose.family<List<TripPick>, String>(
    (ref, placeId) async => _unwrap(await ref.watch(feedRepositoryProvider).fetchTripsForPlace(placeId)));

final sendTargetsProvider = FutureProvider.autoDispose<List<SendTarget>>(
    (ref) async => _unwrap(await ref.watch(feedRepositoryProvider).fetchSendTargets()));

/// Thao tác ghi của màn bài; `null` là xong.
class PostActions {
  const PostActions(this._repository);

  final FeedRepository _repository;

  Future<Failure?> addPlace({required String placeId, required String tripId}) async =>
      _failureOf(await _repository.addPlaceToTrip(placeId: placeId, tripId: tripId));

  Future<Failure?> removePlace({required String placeId, required String tripId}) async =>
      _failureOf(await _repository.removePlaceFromTrip(placeId: placeId, tripId: tripId));

  Future<Failure?> send(String postId, List<String> targetIds) async =>
      _failureOf(await _repository.sendPost(postId, targetIds));
}

final postActionsProvider = Provider<PostActions>((ref) => PostActions(ref.watch(feedRepositoryProvider)));
